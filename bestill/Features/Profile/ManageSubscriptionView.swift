//
//  ManageSubscriptionView.swift
//  bestill · Phase 3 · Subscription
//
//  Reachable from Profile → Manage subscription. Mirrors the prototype's
//  `manageSubsSheet` structure (`.ms-sheet`, `.ms-hero`, `.ms-plan-card`,
//  `.ms-switch`, `.ms-actions`, `.ms-faq`, `.ms-danger`, `.ms-footer`).
//
//  Backdrop is the cream `--paper-dark` (#EDE7DC) inherited from
//  `.library-panel` — NOT the plum reader gradient. Headings sit in dark
//  ink with brandLink emphasis per `.ms-title em`.
//
//  The seven sections, in order :
//    1. Hero          — eyebrow + italic title + caption
//    2. Plan card     — current plan name, status pill, price, meta rows
//    3. Switch plan   — Monthly / Yearly toggle cards (Plus only)
//    4. Manage        — App Store / Restore / Contact support
//    5. FAQ           — 5 expandable questions
//    6. Danger zone   — Cancel subscription (with confirm dialog)
//    7. Footer        — Terms · Privacy
//

import SwiftUI
import StoreKit

struct ManageSubscriptionView: View {
    @EnvironmentObject private var state: AppState
    @StateObject private var store = StoreKitService.shared
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL

    @State private var purchasing = false
    @State private var showSystemManage = false
    @State private var showCancelConfirm = false
    @State private var expandedFAQ: Int? = nil
    @State private var toastText: String? = nil
    @State private var toastTask: Task<Void, Never>? = nil

    /// Cream `--paper-dark` (#EDE7DC) — inherits from `.library-panel`.
    private let paperDark = Color(red: 0xED/255, green: 0xE7/255, blue: 0xDC/255)

    var body: some View {
        ZStack(alignment: .top) {
            paperDark.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    Spacer().frame(height: 36)

                    hero
                    planCard
                    if state.subscription.isPlus {
                        switchPlanSection
                    } else {
                        upgradeSection
                    }
                    manageActions
                    faqSection
                    if showsDangerZone {
                        dangerZone
                    }
                    footer

                    Spacer().frame(height: 60)
                }
                .padding(.horizontal, 22)
            }
            .scrollDismissesKeyboard(.interactively)

            // Cream-on-cream close chip per `.library-close`
            HStack {
                Spacer()
                Button {
                    onboardingSelectionTick()
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(Color.brandInk.opacity(0.65))
                        .frame(width: 44, height: 44)
                        .background(
                            Circle().fill(Color(red: 0xFD/255, green: 0xFB/255, blue: 0xF5/255))
                        )
                        .overlay(
                            Circle().strokeBorder(Color.brandInk.opacity(0.06), lineWidth: 0.5)
                        )
                        .shadow(color: .black.opacity(0.08), radius: 8, y: 2)
                }
                .accessibilityLabel("Close subscription")
            }
            .padding(.top, 12)
            .padding(.trailing, 16)

            // Toast — fades in/out over the sheet
            if let toastText {
                MSToast(text: toastText)
                    .padding(.top, 80)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .animation(BrandAnimation.short, value: toastText)
        .manageSubscriptionsSheet(isPresented: $showSystemManage)
        .confirmationDialog(
            cancelDialogTitle,
            isPresented: $showCancelConfirm,
            titleVisibility: .visible
        ) {
            Button(cancelDialogConfirmLabel, role: .destructive) {
                executeCancel()
            }
            Button("Keep subscription", role: .cancel) {}
        } message: {
            Text(cancelDialogMessage)
        }
        .task { await store.load() }
    }

    // MARK: 1 — Hero
    //
    // Eyebrow + italic Cormorant title with brandLink emphasis on a
    // single phrase. Mirrors `.ms-hero` / `.ms-title em` / `.ms-caption`.

    private var hero: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                BrandEyebrow(text: heroEyebrow, color: .brandLink.opacity(0.85))
                    .frame(width: 220)
                Spacer()
            }
            (Text("You are on ")
                .font(.brandDisplay(size: 30))
                .foregroundColor(Color.brandInk)
             + Text(heroTitleAccent)
                .font(.brandDisplay(size: 30))
                .foregroundColor(Color.brandLink)
            )
            .lineSpacing(2)

            Text(heroCaption)
                .font(.brandBody(size: 14))
                .italic()
                .foregroundStyle(Color.brandInk.opacity(0.55))
                .lineSpacing(2)
        }
    }

    private var heroEyebrow: String {
        state.subscription.isPlus ? "your subscription" : "free plan"
    }

    /// The brandLink-tinted phrase appended to "You are on ".
    private var heroTitleAccent: String {
        state.subscription.isPlus ? "bestill Plus." : "bestill."
    }

    private var heroCaption: String {
        if !state.subscription.isPlus {
            return "Open the whole library and all three moments with Plus."
        }
        if state.subscription.status == .trial {
            return "Your trial is running. Quiet access, no surprises."
        }
        if state.subscription.status == .canceled {
            return "Your subscription is canceled but still active until the renewal date."
        }
        return "Thank you for keeping the practice quiet."
    }

    // MARK: 2 — Plan card
    //
    // Warm cream gradient (#FFF8EC → #F4E0BA), 18pt rounded, with a
    // soft warm shadow and a subtle inner border. Top row is the plan
    // name + status pill; below sits a price line; then 3 meta rows.

    private var planCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                Text(planName)
                    .font(.brandDisplaySemibold(size: 22, italic: false))
                    .foregroundStyle(Color.brandInk)
                Spacer()
                statusPill
            }

            Text(planPriceLine)
                .font(.brandBody(size: 14))
                .italic()
                .foregroundStyle(Color.brandInk.opacity(0.62))

            // Full-width hairline under the price line — uses Rectangle
            // directly because BrandHairline takes a fixed width.
            Rectangle()
                .fill(Color.brandLink.opacity(0.18))
                .frame(height: 0.5)
                .padding(.vertical, 4)

            VStack(spacing: 10) {
                metaRow(label: "STATUS",      value: planStatusValue)
                metaRow(label: planRenewLabel, value: planRenewValue)
                metaRow(label: "AUTO-RENEW",  value: state.subscription.autoRenew ? "On" : "Off")
            }
        }
        .padding(.vertical, 20)
        .padding(.horizontal, 22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(
                    LinearGradient(
                        stops: [
                            .init(color: Color(red: 0xFF/255, green: 0xF8/255, blue: 0xEC/255), location: 0.0),
                            .init(color: Color(red: 0xF4/255, green: 0xE0/255, blue: 0xBA/255), location: 1.0),
                        ],
                        startPoint: UnitPoint(x: 0.0, y: 0.0),
                        endPoint:   UnitPoint(x: 0.85, y: 1.0)
                    )
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .strokeBorder(Color.brandLink.opacity(0.16), lineWidth: 0.5)
        )
        .shadow(color: Color.brandLink.opacity(0.18), radius: 18, y: 8)
    }

    private var statusPill: some View {
        Text(statusPillLabel)
            .font(.brandKicker(size: 9))
            .tracking(BrandTracking.label)
            .foregroundStyle(statusPillFg)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(
                Capsule().fill(statusPillBg)
            )
            .overlay(
                Capsule().strokeBorder(statusPillFg.opacity(0.32), lineWidth: 0.5)
            )
    }

    private var statusPillLabel: String {
        if !state.subscription.isPlus { return "FREE" }
        switch state.subscription.status {
        case .trial:    return "TRIAL"
        case .active:   return "ACTIVE"
        case .canceled: return "CANCELED"
        case .expired:  return "EXPIRED"
        case .none:     return "PLUS"
        }
    }

    private var statusPillFg: Color {
        if !state.subscription.isPlus { return Color.brandInk.opacity(0.55) }
        switch state.subscription.status {
        case .canceled, .expired: return Color(red: 0xB4/255, green: 0x52/255, blue: 0x3E/255)
        default:                  return Color.brandLink
        }
    }

    private var statusPillBg: Color {
        statusPillFg.opacity(0.12)
    }

    private var planName: String {
        if !state.subscription.isPlus { return "Free" }
        switch state.subscription.planId {
        case .yearly:  return "Yearly"
        case .monthly: return "Monthly"
        case .none:    return "Plus"
        }
    }

    private var planPriceLine: String {
        if !state.subscription.isPlus {
            return "One verse, quote, and word each morning."
        }
        switch state.subscription.planId {
        case .yearly:
            let price = store.products[StoreKitService.yearlyID]?.displayPrice ?? "$29.99"
            return "\(price) per year · about $2.50 per month"
        case .monthly:
            let price = store.products[StoreKitService.monthlyID]?.displayPrice ?? "$4.99"
            return "\(price) per month"
        case .none:
            return "All three moments. The mood-aware library."
        }
    }

    private var planStatusValue: String {
        if !state.subscription.isPlus { return "Free tier" }
        switch state.subscription.status {
        case .trial:    return "Trial · 3 days free"
        case .active:   return "Active"
        case .canceled: return "Canceled · access until renewal"
        case .expired:  return "Expired"
        case .none:     return "Plus"
        }
    }

    private var planRenewLabel: String {
        if state.subscription.status == .trial    { return "TRIAL ENDS" }
        if state.subscription.status == .canceled { return "ACCESS ENDS" }
        return "RENEWS"
    }

    private var planRenewValue: String {
        let date = state.subscription.trialEndsAt ?? state.subscription.expiresAt
        guard let date else { return "—" }
        return Self.dateFormatter.string(from: date)
    }

    private func metaRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.brandKicker(size: 10))
                .tracking(BrandTracking.label)
                .foregroundStyle(Color.brandInk.opacity(0.42))
            Spacer()
            Text(value)
                .font(.brandBody(size: 14))
                .italic()
                .foregroundStyle(Color.brandInk.opacity(0.85))
        }
    }

    private static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .medium
        return f
    }()

    // MARK: 3 — Switch plan (Plus only)
    //
    // Two side-by-side cards: Monthly $4.99/mo, Yearly $29.99/yr with
    // "Save 50%" tag and "$2.50 per month" detail. The user's current
    // plan reads as the active card.

    private var switchPlanSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionLabel("Switch plan")

            HStack(spacing: 12) {
                planTile(
                    plan: .monthly,
                    title: "Monthly",
                    price: store.products[StoreKitService.monthlyID]?.displayPrice ?? "$4.99",
                    period: "per month",
                    detail: nil,
                    tag: nil
                )
                planTile(
                    plan: .yearly,
                    title: "Yearly",
                    price: store.products[StoreKitService.yearlyID]?.displayPrice ?? "$29.99",
                    period: "per year",
                    detail: "$2.50 per month",
                    tag: "Save 50%"
                )
            }
        }
    }

    @ViewBuilder
    private func planTile(
        plan: SubscriptionState.Plan,
        title: String,
        price: String,
        period: String,
        detail: String?,
        tag: String?
    ) -> some View {
        // "Current" only applies to a paying Plus user — a free user
        // browsing the upgrade tiles has no current plan to highlight.
        let isActive = state.subscription.isPlus && state.subscription.planId == plan

        Button(action: { switchSubsPlan(to: plan) }) {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(title)
                        .font(.brandDisplaySemibold(size: 15, italic: false))
                        .foregroundStyle(Color.brandInk)
                    Spacer()
                    if let tag {
                        Text(tag.uppercased())
                            .font(.brandKicker(size: 8))
                            .tracking(BrandTracking.label)
                            .foregroundStyle(Color.brandLink)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(Capsule().fill(Color.brandLink.opacity(0.13)))
                    }
                }

                Text(price)
                    .font(.brandDisplay(size: 22, italic: false))
                    .foregroundStyle(Color.brandInk)

                Text(period)
                    .font(.brandKicker(size: 9))
                    .tracking(BrandTracking.label)
                    .foregroundStyle(Color.brandInk.opacity(0.46))

                if let detail {
                    Text(detail)
                        .font(.brandBody(size: 12))
                        .italic()
                        .foregroundStyle(Color.brandInk.opacity(0.55))
                        .padding(.top, 2)
                } else {
                    // Reserve the same vertical space so the two tiles
                    // line up regardless of whether yearly's "$2.50/mo"
                    // detail line is present.
                    Text(" ")
                        .font(.brandBody(size: 12))
                        .padding(.top, 2)
                }

                if isActive {
                    HStack(spacing: 4) {
                        Image(systemName: "checkmark")
                            .font(.system(size: 10, weight: .semibold))
                        Text("Current")
                            .font(.brandKicker(size: 9))
                            .tracking(BrandTracking.label)
                    }
                    .foregroundStyle(Color.brandLink)
                    .padding(.top, 2)
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(isActive ? Color.brandLink.opacity(0.07) : Color.white.opacity(0.55))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .strokeBorder(
                        isActive ? Color.brandLink.opacity(0.55) : Color.brandInk.opacity(0.10),
                        lineWidth: isActive ? 1.2 : 0.6
                    )
            )
        }
        .buttonStyle(.plain)
        .disabled(isActive || purchasing)
    }

    // MARK: — Upgrade (free user) — replaces switch-plan card

    private var upgradeSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionLabel("Choose a plan")

            HStack(spacing: 12) {
                planTile(
                    plan: .monthly,
                    title: "Monthly",
                    price: store.products[StoreKitService.monthlyID]?.displayPrice ?? "$4.99",
                    period: "per month",
                    detail: nil,
                    tag: nil
                )
                planTile(
                    plan: .yearly,
                    title: "Yearly",
                    price: store.products[StoreKitService.yearlyID]?.displayPrice ?? "$29.99",
                    period: "per year",
                    detail: "$2.50 per month",
                    tag: "Save 50%"
                )
            }

            Button {
                Task { await purchase(productID: StoreKitService.yearlyID) }
            } label: {
                HStack(spacing: 8) {
                    if purchasing {
                        ProgressView()
                            .progressViewStyle(.circular)
                            .tint(Color.brandPlumDeep)
                    }
                    Text(trialLabel)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                }
            }
            .buttonStyle(PrayPillButtonStyle(label: trialLabel, fontSize: 15))
            .disabled(purchasing)
            .padding(.top, 4)
        }
    }

    private var trialLabel: String {
        let price = store.products[StoreKitService.yearlyID]?.displayPrice ?? "$29.99"
        return "Start 3-day free trial — then \(price)/year"
    }

    // MARK: 4 — Manage actions
    //
    // Three rows in a hairline-divided cream tile: Manage in App Store,
    // Restore purchases, Contact support. Mirrors `.ms-actions` rows.

    private var manageActions: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionLabel("Manage")

            VStack(spacing: 0) {
                actionRow(
                    icon: "arrow.up.right.square",
                    title: "Manage in App Store",
                    subtitle: "Change plan or payment method",
                    showsDivider: true
                ) { showSystemManage = true }

                actionRow(
                    icon: "arrow.clockwise",
                    title: "Restore purchases",
                    subtitle: "If you already paid on another device",
                    showsDivider: true
                ) {
                    Task { await restorePurchases() }
                }

                actionRow(
                    icon: "envelope",
                    title: "Contact support",
                    subtitle: "help@bestill.app",
                    showsDivider: false
                ) {
                    if let url = URL(string: "mailto:help@bestill.app?subject=bestill%20Plus%20support") {
                        openURL(url)
                    }
                }
            }
            .padding(.vertical, 4)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white.opacity(0.55))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .strokeBorder(Color.brandInk.opacity(0.08), lineWidth: 0.5)
            )
        }
    }

    @ViewBuilder
    private func actionRow(
        icon: String,
        title: String,
        subtitle: String,
        showsDivider: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button {
            onboardingSelectionTick()
            action()
        } label: {
            VStack(spacing: 0) {
                HStack(spacing: 14) {
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .regular))
                        .foregroundStyle(Color.brandLink)
                        .frame(width: 22)
                        .accessibilityHidden(true)   // title carries the meaning
                    VStack(alignment: .leading, spacing: 2) {
                        Text(title)
                            .font(.brandDisplaySemibold(size: 15, italic: false))
                            .foregroundStyle(Color.brandInk)
                        Text(subtitle)
                            .font(.brandBody(size: 12.5))
                            .italic()
                            .foregroundStyle(Color.brandInk.opacity(0.55))
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Color.brandInk.opacity(0.35))
                        .accessibilityHidden(true)   // decorative
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)

                if showsDivider {
                    Rectangle()
                        .fill(Color.brandInk.opacity(0.08))
                        .frame(height: 0.5)
                        .padding(.leading, 52)
                        .accessibilityHidden(true)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title), \(subtitle)")
    }

    // MARK: 5 — FAQ

    private var faqSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionLabel("Frequently asked")

            VStack(spacing: 0) {
                ForEach(Array(Self.faq.enumerated()), id: \.offset) { idx, item in
                    faqRow(index: idx, question: item.q, answer: item.a)
                    if idx < Self.faq.count - 1 {
                        Rectangle()
                            .fill(Color.brandInk.opacity(0.08))
                            .frame(height: 0.5)
                            .padding(.horizontal, 16)
                    }
                }
            }
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white.opacity(0.55))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .strokeBorder(Color.brandInk.opacity(0.08), lineWidth: 0.5)
            )
        }
    }

    @ViewBuilder
    private func faqRow(index: Int, question: String, answer: String) -> some View {
        let isOpen = expandedFAQ == index
        VStack(alignment: .leading, spacing: 10) {
            Button {
                onboardingSelectionTick()
                withAnimation(BrandAnimation.short) {
                    expandedFAQ = isOpen ? nil : index
                }
            } label: {
                HStack {
                    // Bold the most-meaningful keyword in each question
                    // ("charged", "switch", "cancel", etc.) so the row
                    // is scannable. Falls back to plain text if no
                    // keyword is recognised.
                    faqQuestionText(question)
                        .multilineTextAlignment(.leading)
                    Spacer()
                    Image(systemName: isOpen ? "minus" : "plus")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(Color.brandLink)
                        .accessibilityHidden(true)   // expanded trait carries the meaning
                }
            }
            .buttonStyle(.plain)
            .accessibilityLabel(question)
            .accessibilityHint(isOpen ? "Tap to collapse the answer" : "Tap to read the answer")
            .accessibilityAddTraits(.isButton)

            if isOpen {
                Text(answer)
                    .font(.brandBody(size: 14))
                    .italic()
                    .foregroundStyle(Color.brandInk.opacity(0.72))
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }

    /// Build a Text run with the recognised keyword bolded. The
    /// brand voice keeps the rest in regular weight + plum-deep ink
    /// so the keyword carries the scan, not the entire question.
    private func faqQuestionText(_ question: String) -> Text {
        let keywords = ["charged", "switch", "cancel", "Plus", "trial", "refund"]
        for word in keywords where question.lowercased().contains(word.lowercased()) {
            // Find the substring case-insensitively, split, rejoin.
            if let range = question.range(of: word, options: .caseInsensitive) {
                let before = String(question[..<range.lowerBound])
                let match  = String(question[range])
                let after  = String(question[range.upperBound...])
                return Text(before)
                    .font(.brandDisplaySemibold(size: 14.5, italic: false))
                    .foregroundColor(Color.brandInk)
                    + Text(match)
                        .font(.brandDisplaySemibold(size: 14.5, italic: false))
                        .foregroundColor(Color.brandCoral)
                    + Text(after)
                        .font(.brandDisplaySemibold(size: 14.5, italic: false))
                        .foregroundColor(Color.brandInk)
            }
        }
        return Text(question)
            .font(.brandDisplaySemibold(size: 14.5, italic: false))
            .foregroundColor(Color.brandInk)
    }

    private static let faq: [(q: String, a: String)] = [
        (
            "When am I charged?",
            "If you start a free trial, your card isn't charged until the trial ends. Otherwise, you're charged when you subscribe and again at each renewal."
        ),
        (
            "How do I cancel?",
            "Open Manage in App Store, choose your plan, and tap Cancel Subscription. You'll keep access until the end of the current billing period."
        ),
        (
            "Can I switch plans?",
            "Yes — switch between Monthly and Yearly any time. Apple prorates the difference automatically."
        ),
        (
            "What happens if I cancel?",
            "Your access continues until the renewal date you already paid for. After that, your library returns to the free tier — your saved verses stay with you."
        ),
        (
            "How is my privacy handled?",
            "bestill never shares your reading or mood data. Subscriptions are managed by Apple — we only see whether your subscription is active."
        ),
    ]

    // MARK: 6 — Danger zone (cancel)

    private var showsDangerZone: Bool {
        state.subscription.isPlus &&
        state.subscription.status != .canceled &&
        state.subscription.status != .expired
    }

    private var dangerZone: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionLabel("Cancel")

            Button {
                showCancelConfirm = true
            } label: {
                Text(cancelButtonLabel)
                    .font(.brandDisplaySemibold(size: 14, italic: false))
                    .foregroundStyle(Color(red: 0xB4/255, green: 0x52/255, blue: 0x3E/255))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        Capsule().fill(Color(red: 0xB4/255, green: 0x52/255, blue: 0x3E/255).opacity(0.08))
                    )
                    .overlay(
                        Capsule().strokeBorder(Color(red: 0xB4/255, green: 0x52/255, blue: 0x3E/255).opacity(0.35), lineWidth: 0.8)
                    )
            }
            .buttonStyle(.plain)

            Text(cancelHint)
                .font(.brandBody(size: 12.5))
                .italic()
                .foregroundStyle(Color.brandInk.opacity(0.55))
                .lineSpacing(2)
        }
    }

    private var cancelButtonLabel: String {
        state.subscription.status == .trial ? "Cancel free trial" : "Cancel subscription"
    }

    private var cancelHint: String {
        if state.subscription.status == .trial {
            return "You won't be charged. Your access ends when the trial would have ended."
        }
        return "Your access continues until the end of the period you already paid for."
    }

    private var cancelDialogTitle: String {
        state.subscription.status == .trial ? "Cancel free trial?" : "Cancel subscription?"
    }

    private var cancelDialogMessage: String {
        if state.subscription.status == .trial {
            return "You won't be charged. Access ends on \(planRenewValue)."
        }
        return "Your access continues until \(planRenewValue). After that, you'll return to the free tier."
    }

    private var cancelDialogConfirmLabel: String {
        state.subscription.status == .trial ? "Cancel trial" : "Cancel subscription"
    }

    // MARK: 7 — Footer

    private var footer: some View {
        HStack(spacing: 18) {
            Spacer()
            Button("Terms") {
                if let url = URL(string: "https://bestill.app/terms") { openURL(url) }
            }
            .font(.brandBody(size: 12))
            .italic()
            .foregroundStyle(Color.brandInk.opacity(0.55))

            Text("·")
                .font(.brandBody(size: 12))
                .foregroundStyle(Color.brandInk.opacity(0.35))

            Button("Privacy") {
                if let url = URL(string: "https://bestill.app/privacy") { openURL(url) }
            }
            .font(.brandBody(size: 12))
            .italic()
            .foregroundStyle(Color.brandInk.opacity(0.55))
            Spacer()
        }
        .padding(.top, 8)
    }

    // MARK: - Section label helper

    private func sectionLabel(_ text: String) -> some View {
        Text(text.uppercased())
            .font(.brandKicker(size: 10))
            .tracking(BrandTracking.label)
            .foregroundStyle(Color.brandInk.opacity(0.42))
    }

    // MARK: - Actions / handlers

    /// Mirrors the prototype's `switchSubsPlan(plan)`. For a paying user
    /// we update the local state and toast — the actual plan change
    /// happens in App Store via the system manage-subs sheet.
    private func switchSubsPlan(to plan: SubscriptionState.Plan) {
        guard state.subscription.isPlus,
              state.subscription.planId != plan else { return }
        state.subscription.planId = plan
        showToast(plan == .yearly
                  ? "Switched to Yearly. Confirm in App Store."
                  : "Switched to Monthly. Confirm in App Store.")
    }

    private func purchase(productID: String) async {
        purchasing = true
        defer { purchasing = false }
        let result = await store.purchase(planID: productID, into: state)
        switch result {
        case .success:
            showToast("Welcome to bestill Plus.")
        case .userCancelled:
            break
        case .pending:
            showToast("Your purchase is pending approval.")
        case .failed(let why):
            showToast(why)
        }
    }

    private func restorePurchases() async {
        showToast("Checking for purchases…")
        let wasPlusBefore = state.subscription.isPlus
        await store.restore(into: state)
        if state.subscription.isPlus, !wasPlusBefore {
            showToast("Welcome back to bestill Plus.")
        } else if !state.subscription.isPlus {
            showToast("No previous purchases found.")
        } else {
            showToast("Subscription restored.")
        }
    }

    /// Mirrors the prototype's `executeCancelSubs`. The actual cancel
    /// happens in App Store; here we mark the local state as canceled
    /// so the UI reflects it immediately.
    private func executeCancel() {
        state.subscription.status = .canceled
        state.subscription.autoRenew = false
        showToast("Subscription canceled. Access continues until the renewal date.")
        // Open the system sheet so the cancellation is real, not just local.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            showSystemManage = true
        }
    }

    private func showToast(_ text: String) {
        toastTask?.cancel()
        toastText = text
        toastTask = Task {
            try? await Task.sleep(nanoseconds: 2_400_000_000)
            if !Task.isCancelled {
                await MainActor.run { toastText = nil }
            }
        }
    }
}

// MARK: - Toast (local to this view)
//
// A second copy of the dark-glass capsule used in ProfileSheetView. We
// keep it private to this file rather than promoting the other one to
// internal, so adding new files (and touching project.pbxproj) isn't
// required.

private struct MSToast: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.brandBody(size: 14, italic: false))
            .foregroundStyle(Color.brandCream)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 18)
            .padding(.vertical, 11)
            .background(
                Capsule().fill(
                    LinearGradient(
                        colors: [Color.brandInk, Color.brandPlumDeep],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            )
            .overlay(
                Capsule().strokeBorder(Color.brandWarmGlow.opacity(0.20), lineWidth: 0.5)
            )
            .shadow(color: .black.opacity(0.25), radius: 14, y: 6)
    }
}

#Preview {
    ManageSubscriptionView()
        .environmentObject(AppState())
}

// MARK: - PaywallSheetView
//
// Mirrors the prototype's `#premiumSheet` (`.premium-sheet`). This is
// the trial-offer paywall that appears when a free user taps the crown
// in the top-right of the reader, or the "Unlock all" CTA in the
// themes picker. Distinct from `ManageSubscriptionView` (which is the
// Plus-user dashboard).
//
// Sections, in order :
//   1. eyebrow "bestill · plus"
//   2. italic title "We will remind you / before your trial ends."
//   3. caption — "Nothing will be charged today. Quiet access, with no
//      surprises."
//   4. timeline — 3 steps (Today / In 2 days / In 3 days)
//   5. price line — "$2.50/month, billed yearly as $29.99"
//   6. mono-caps reassurance "CANCEL ANYTIME · 3 DAYS FREE"
//   7. primary CTA — "Start for free" (warm-glow Pray pill)
//   8. footer — "Continue free" / Restore / Terms / Privacy
//
// Backdrop is the dark plum gradient (NOT cream paper-dark) — this is
// a CTA sheet, not an inventory sheet, so it inherits the reader's
// onboarding-style chrome.
//

struct PaywallSheetView: View {
    @EnvironmentObject private var state: AppState
    @StateObject private var store = StoreKitService.shared
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL

    @State private var purchasing = false
    @State private var alertMessage: String? = nil

    var body: some View {
        ZStack(alignment: .top) {
            // Dark plum backdrop with sunrise glow — matches the
            // reader's overall chrome for a coherent dark CTA sheet.
            ZStack {
                Color.brandPlumGradient
                Color.brandSunriseGlow
            }
            .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 0) {
                    Spacer().frame(height: 56)

                    BrandEyebrow(text: "bestill · plus", color: .brandWarmGlow.opacity(0.85))
                        .frame(width: 220)

                    Text("We will remind you\nbefore your trial ends.")
                        .font(.brandDisplay(size: 28))
                        .italic()
                        .foregroundStyle(Color.brandCream)
                        .multilineTextAlignment(.center)
                        .lineSpacing(3)
                        .padding(.horizontal, 30)
                        .padding(.top, 22)

                    Text("Nothing will be charged today.\nQuiet access, with no surprises.")
                        .font(.brandBody(size: 15))
                        .italic()
                        .foregroundStyle(Color.brandCream.opacity(0.78))
                        .multilineTextAlignment(.center)
                        .padding(.top, 12)
                        .padding(.horizontal, 36)

                    Spacer().frame(height: 30)

                    // Vertical timeline
                    VStack(alignment: .leading, spacing: 22) {
                        timelineStep(
                            icon: "lock.open.fill",
                            title: "Today",
                            body: "Full access — all three moments, every verse, every word. Completely free.",
                            connector: true
                        )
                        timelineStep(
                            icon: "bell.fill",
                            title: "In 2 days",
                            body: "A gentle reminder before your trial ends.",
                            connector: true
                        )
                        timelineStep(
                            icon: "sparkles",
                            title: "In 3 days",
                            body: "Your practice continues at \(yearlyPriceLabel)/year, unless you cancel before.",
                            connector: false
                        )
                    }
                    .padding(.horizontal, 30)

                    Spacer().frame(height: 28)

                    // Price line
                    Group {
                        Text(monthlyEquivalentLabel)
                            .foregroundColor(Color.brandWarmGlow)
                        + Text("/month, billed yearly as ")
                            .foregroundColor(Color.brandCream.opacity(0.78))
                        + Text(yearlyPriceLabel)
                            .foregroundColor(Color.brandWarmGlow)
                    }
                    .font(.brandDisplay(size: 18))
                    .multilineTextAlignment(.center)

                    Text("CANCEL ANYTIME · 3 DAYS FREE")
                        .font(.brandKicker(size: 10))
                        .tracking(BrandTracking.label)
                        .foregroundStyle(Color.brandCream.opacity(0.55))
                        .padding(.top, 6)

                    // Primary CTA — Pray-pill warm-glow.
                    Button { Task { await startTrial() } } label: {
                        HStack(spacing: 8) {
                            if purchasing {
                                ProgressView()
                                    .progressViewStyle(.circular)
                                    .tint(Color.brandPlumDeep)
                            }
                            Text("Start for free")
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .buttonStyle(PrayPillButtonStyle(label: "Start for free", fontSize: 17))
                    .padding(.horizontal, 30)
                    .padding(.top, 22)
                    .disabled(purchasing)

                    // Continue free — quiet escape hatch
                    Button { dismiss() } label: {
                        Text("Continue free")
                            .font(.brandBody(size: 14))
                            .italic()
                            .foregroundStyle(Color.brandCream.opacity(0.62))
                            .padding(.vertical, 14)
                    }
                    .buttonStyle(.plain)

                    // Restore + Terms + Privacy
                    HStack(spacing: 16) {
                        Button("Restore") {
                            Task { await store.restore(into: state) }
                        }
                        Text("·").foregroundStyle(Color.brandCream.opacity(0.32))
                        Button("Terms") {
                            if let url = URL(string: "https://bestill.app/terms") { openURL(url) }
                        }
                        Text("·").foregroundStyle(Color.brandCream.opacity(0.32))
                        Button("Privacy") {
                            if let url = URL(string: "https://bestill.app/privacy") { openURL(url) }
                        }
                    }
                    .font(.brandBody(size: 12))
                    .italic()
                    .foregroundStyle(Color.brandCream.opacity(0.55))
                    .padding(.top, 4)
                    .padding(.bottom, 36)
                }
                .frame(maxWidth: .infinity)
            }

            // Close chip — dark-glass to match the reader's chrome.
            HStack {
                Spacer()
                Button {
                    onboardingSelectionTick()
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(Color.brandCream.opacity(0.85))
                        .frame(width: 44, height: 44)
                        .background(
                            Circle().fill(Color.brandPlumDeep.opacity(0.55))
                        )
                        .overlay(
                            Circle().strokeBorder(Color.brandCream.opacity(0.14), lineWidth: 0.5)
                        )
                        .shadow(color: .black.opacity(0.25), radius: 8, y: 2)
                }
                .accessibilityLabel("Close paywall")
            }
            .padding(.top, 12)
            .padding(.trailing, 16)
        }
        .alert(
            "Subscription",
            isPresented: Binding(
                get: { alertMessage != nil },
                set: { if !$0 { alertMessage = nil } }
            )
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            if let m = alertMessage { Text(m) }
        }
        .task { await store.load() }
    }

    // MARK: - Helpers

    private var yearlyPriceLabel: String {
        store.products[StoreKitService.yearlyID]?.displayPrice ?? "$29.99"
    }

    /// Approximate monthly equivalent of the yearly plan, formatted to
    /// two decimals. Falls back to "$2.50" if the product hasn't loaded
    /// yet, matching the prototype's hardcoded copy.
    private var monthlyEquivalentLabel: String {
        guard let p = store.products[StoreKitService.yearlyID] else { return "$2.50" }
        let monthly = NSDecimalNumber(decimal: p.price).doubleValue / 12.0
        let symbol = p.priceFormatStyle.locale.currencySymbol ?? "$"
        return String(format: "%@%.2f", symbol, monthly)
    }

    private func startTrial() async {
        purchasing = true
        defer { purchasing = false }
        let result = await store.purchase(planID: StoreKitService.yearlyID, into: state)
        switch result {
        case .success:
            dismiss()
        case .userCancelled:
            break
        case .pending:
            alertMessage = "Your purchase is pending approval."
        case .failed(let why):
            alertMessage = why
        }
    }

    private func timelineStep(icon: String, title: String, body: String, connector: Bool) -> some View {
        HStack(alignment: .top, spacing: 14) {
            VStack(spacing: 0) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color.brandWarmGlow, Color.brandCoral],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 38, height: 38)
                    Image(systemName: icon)
                        .font(.system(size: 14, weight: .light))
                        .foregroundStyle(Color.brandPlumDeep)
                }
                .shadow(color: Color.brandWarmGlow.opacity(0.4), radius: 10)
                .accessibilityHidden(true)   // title carries the meaning

                if connector {
                    Rectangle()
                        .fill(Color.brandWarmGlow.opacity(0.3))
                        .frame(width: 1, height: 36)
                        .accessibilityHidden(true)
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.brandDisplaySemibold(size: 18))
                    .foregroundStyle(Color.brandCream)
                Text(body)
                    .font(.brandBody(size: 14.5))
                    .italic()
                    .foregroundStyle(Color.brandCream.opacity(0.7))
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.top, 4)
            .accessibilityElement(children: .combine)
            .accessibilityLabel("\(title), \(body)")

            Spacer()
        }
    }
}
