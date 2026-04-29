//
//  StoreKitService.swift
//  bestill · Phase 3 · StoreKit
//
//  Wraps StoreKit 2 for the bestill Plus subscription. Two products :
//
//    com.bestill.plus.monthly  → $4.99/month
//    com.bestill.plus.yearly   → $29.99/year (= $2.50/month)
//
//  Both yearly is configured with a 3-day free trial introductory offer
//  in App Store Connect.
//
//  This service is the single place that talks to StoreKit. It :
//   1. Loads products at launch
//   2. Subscribes to `Transaction.updates` to catch outside-app purchases
//   3. Reconciles `state.subscription` from `Transaction.currentEntitlements`
//
//  In a sandbox environment, products will only resolve when the bundle
//  ID is configured in App Store Connect. For local testing without
//  that setup, we fall back to a `.storekit` configuration file (Xcode →
//  Product → Scheme → Edit Scheme → Run → Options → StoreKit Configuration).
//

import Foundation
import StoreKit

@MainActor
final class StoreKitService: ObservableObject {

    static let shared = StoreKitService()

    // MARK: - Product IDs

    static let monthlyID = "com.bestill.plus.monthly"
    static let yearlyID  = "com.bestill.plus.yearly"

    // MARK: - Published state

    /// Resolved Product objects keyed by id. Empty until `load()` succeeds.
    @Published private(set) var products: [String: Product] = [:]
    @Published private(set) var isLoading = false
    @Published private(set) var lastError: String? = nil

    private var transactionListener: Task<Void, Never>?

    private init() {
        // Listen for transactions that arrive outside the purchase flow
        // (eg. subscription auto-renewals, family sharing updates).
        transactionListener = listenForTransactions()
    }

    deinit {
        transactionListener?.cancel()
    }

    // MARK: - Loading

    /// Call once at app launch (typically from `AppState.boot()`).
    /// Loads both products and reconciles current entitlements.
    func boot(applyTo state: AppState) async {
        await load()
        await reconcileEntitlements(into: state)
    }

    func load() async {
        isLoading = true
        defer { isLoading = false }
        do {
            let result = try await Product.products(for: [Self.monthlyID, Self.yearlyID])
            products = Dictionary(uniqueKeysWithValues: result.map { ($0.id, $0) })
            lastError = nil
        } catch {
            lastError = error.localizedDescription
            print("[StoreKit] load products failed: \(error)")
        }
    }

    // MARK: - Purchase

    enum PurchaseResult {
        case success
        case userCancelled
        case pending
        case failed(String)
    }

    /// Initiates a purchase. The system handles confirmation UI.
    /// Returns when the system has finished — successful, cancelled, or
    /// pending (eg. ask-to-buy children's accounts).
    func purchase(planID: String, into state: AppState) async -> PurchaseResult {
        guard let product = products[planID] else {
            return .failed("Plan not loaded — try again in a moment.")
        }
        do {
            let purchase = try await product.purchase()
            switch purchase {
            case .success(let verification):
                // Verify cryptographic signature
                let transaction = try checkVerified(verification)
                await transaction.finish()
                await reconcileEntitlements(into: state)
                return .success
            case .userCancelled:
                return .userCancelled
            case .pending:
                return .pending
            @unknown default:
                return .failed("Unknown purchase result.")
            }
        } catch {
            return .failed(error.localizedDescription)
        }
    }

    /// Restore previous purchases — surfaced from the manage-subscription
    /// screen for users who reinstalled or switched devices.
    func restore(into state: AppState) async {
        try? await AppStore.sync()
        await reconcileEntitlements(into: state)
    }

    // MARK: - Entitlement reconciliation

    /// Walk every active entitlement and update `state.subscription` to
    /// reflect what the user is actually entitled to right now.
    func reconcileEntitlements(into state: AppState) async {
        var hasMonthly = false
        var hasYearly  = false
        var trialActive = false
        var expiresAt: Date? = nil

        for await result in Transaction.currentEntitlements {
            guard case .verified(let t) = result else { continue }

            switch t.productID {
            case Self.monthlyID:
                hasMonthly = true
            case Self.yearlyID:
                hasYearly = true
            default:
                continue
            }

            // Trial?
            if t.offerType == .introductory {
                trialActive = true
            }
            // Expiration date — used for "renewing on" copy
            if let exp = t.expirationDate {
                expiresAt = exp
            }
        }

        if hasMonthly || hasYearly {
            state.subscription.tier = .selahPlus
            state.subscription.status = trialActive ? .trial : .active
            state.subscription.planId = hasYearly ? .yearly : .monthly
            state.subscription.expiresAt = expiresAt
            if trialActive {
                state.subscription.trialEndsAt = expiresAt
            }
        } else {
            // No active entitlement — fall back to free.
            // We don't reset .canceled / .expired because the user might
            // still be inside a paid period the system already reported.
            if state.subscription.status == .trial || state.subscription.status == .active {
                state.subscription.tier = .free
                state.subscription.status = .expired
            }
        }
    }

    // MARK: - Private

    private func listenForTransactions() -> Task<Void, Never> {
        return Task.detached {
            for await update in Transaction.updates {
                if case .verified(let t) = update {
                    await t.finish()
                }
            }
        }
    }

    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .verified(let value): return value
        case .unverified(_, let err): throw err
        }
    }
}
