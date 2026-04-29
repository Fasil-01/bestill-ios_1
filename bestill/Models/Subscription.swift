//
//  Subscription.swift
//  bestill
//
//  The user's subscription status. In production this is reconciled with
//  StoreKit on every launch; for now we model it as plain Codable state
//  so the rest of the app can be tested without StoreKit setup.
//

import Foundation

struct SubscriptionState: Codable, Hashable {

    enum Tier: String, Codable {
        case free        // verse + prayer, one moment per day, ad-free always
        case selahPlus   // all 3 moments + library + mood-aware
    }

    enum Status: String, Codable {
        case none         // free user, no trial active
        case trial        // 3-day free trial running
        case active       // paid, billing OK
        case canceled     // canceled but still inside paid period
        case expired      // past the renewal date, back to free
    }

    enum Plan: String, Codable {
        case monthly      // $4.99/month
        case yearly       // $29.99/year (= $2.50/month)
    }

    var tier: Tier = .free
    var status: Status = .none
    var planId: Plan? = nil
    var autoRenew: Bool = true
    var trialEndsAt: Date? = nil
    var expiresAt: Date? = nil

    /// Convenience: the user has Plus features (whether trial or paid).
    var isPlus: Bool {
        tier == .selahPlus && (status == .trial || status == .active || status == .canceled)
    }
}

extension SubscriptionState {
    /// The default state for a brand-new user.
    static let free = SubscriptionState()
}
