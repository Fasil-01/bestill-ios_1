//
//  ProfileSheetView.swift
//  bestill · Phase 2 · Profile
//
//  Mirrors the prototype's `.profile-sheet` exactly:
//
//    1. Greeting hero        — italic Cormorant 34pt "Hello, friend"
//                               with the name in brandLink
//    2. Subhead              — "member since {date}", italic 14pt ink@0.55
//    3. Sub chip row         — dark "Plus" pill + warm-glow trial pill
//    4. Streak card          — dark plum gradient inset, 58pt italic
//                               number, "days of stillness" + detail
//    5. Practice card        — warm-glow tinted card (`.practice-card`)
//                               with "your practice" kicker and three
//                               label/value rows. Hidden if no
//                               commitment / denomination / translation
//                               has been set (matches `updateProfilePractice`
//                               which sets the card hidden when sp is empty).
//    6. Saved section        — italic Cormorant section head, empty
//                               state copy or saved verse rows
//    7. Settings section     — italic 18pt label + italic 14pt ink@0.52
//                               value with chevron, in prototype's order:
//                               Theme · Notifications · Widgets ·
//                               Manage subscription · About bestill
//
//  Settings rows wire the prototype's click handlers:
//    • Theme         → opens `ThemesPickerView`
//    • Notifications → cycles off → morning → midday → evening (matches
//                      `cycleNotifications()`) and surfaces a toast
//                      (`Notifications off` / `Scheduled · Morning 7:00`)
//    • Widgets       → opens `WidgetPreviewSheet`
//    • Manage subs   → opens `ManageSubscriptionView`
//    • About bestill → opens `AboutSheetView`
//
//  Backdrop is `--paper-dark` (#EDE7DC) — the cream paper-dark sheet
//  the prototype uses, NOT a plum backdrop.
//

import SwiftUI

struct ProfileSheetView: View {
    @EnvironmentObject private var state: AppState
    @StateObject private var content = ContentService.shared
    @Environment(\.dismiss) private var dismiss

    // Sheet flags
    @State private var showSubscription = false
    @State private var showAbout = false
    @State private var showThemes = false
    @State private var showWidgets = false

    // Toast state — used by the notification cycle.
    @State private var toastMessage: String? = nil
    @State private var toastTask: Task<Void, Never>? = nil

    /// Persisted theme id. Defaults to "dawn" — the free starter the
    /// prototype pre-selects on first launch.
    @AppStorage("bestill.theme") private var themeId: String = "dawn"

    /// Cream paper-dark sheet backdrop — `--paper-dark` from prototype.
    private let paperDark = Color(red: 0xED/255, green: 0xE7/255, blue: 0xDC/255)

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    greetingHero
                        .padding(.top, 8)
                        .padding(.bottom, 14)

                    subChipRow
                        .padding(.bottom, 26)

                    streakCard
                        .padding(.bottom, 16)

                    // Practice card always shows — empty fields read
                    // as italic "not chosen" placeholders rather than
                    // hiding entirely. Premium-app heuristic: showing
                    // the structure with empty slots tells the user
                    // "here's what shapes your practice"; hiding the
                    // card hides what's even possible.
                    practiceCard
                        .padding(.bottom, 30)

                    savedSection
                        .padding(.bottom, 30)

                    settingsSection

                    Spacer().frame(height: 60)
                }
                .padding(.horizontal, 22)
            }
            .background(paperDark.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") { dismiss() }
                        .font(.brandBody(size: 16))
                        .foregroundStyle(Color.brandInk.opacity(0.65))
                }
            }
            .toolbarBackground(.hidden, for: .navigationBar)
        }
        .overlay(alignment: .bottom) {
            if let msg = toastMessage {
                ToastView(text: msg)
                    .padding(.bottom, 80)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    // Polite live-region — VoiceOver announces the
                    // toast text without interrupting the user's
                    // current focus. Without this, screen-reader
                    // users miss every notification-cycle confirm.
                    .accessibilityLabel(msg)
                    .accessibilityAddTraits(.updatesFrequently)
            }
        }
        // Symmetric in/out — easeInOut lets the toast fade out at the
        // same cadence it faded in, instead of vanishing instantly when
        // toastMessage flips back to nil.
        .animation(BrandAnimation.short, value: toastMessage)
        .sheet(isPresented: $showSubscription) {
            ManageSubscriptionView()
                .environmentObject(state)
        }
        .sheet(isPresented: $showAbout) {
            AboutSheetView()
        }
        .fullScreenCover(isPresented: $showThemes) {
            ThemesPickerView(themeId: $themeId)
                .environmentObject(state)
        }
        .fullScreenCover(isPresented: $showWidgets) {
            WidgetPreviewSheet(verse: content.currentVerse(for: state))
        }
    }

    // MARK: - Greeting + subhead

    private var greetingHero: some View {
        let head = Text("Hello, ").foregroundColor(.brandInk)
        let name = Text(state.onboarding.displayName)
            .foregroundColor(.brandLink)

        return VStack(alignment: .leading, spacing: 6) {
            (head + name)
                .font(.brandDisplay(size: 34))
                .lineSpacing(2)

            Text("member since \(memberSinceLabel)")
                .font(.brandBody(size: 14))
                .foregroundStyle(Color.brandInk.opacity(0.55))
        }
    }

    /// "today" if we don't have a recorded streak start, otherwise the
    /// streak-start date formatted "MMM d".
    private var memberSinceLabel: String {
        guard let iso = state.streak.streakStartDate else { return "today" }
        let inFmt = DateFormatter()
        inFmt.dateFormat = "yyyy-MM-dd"
        inFmt.timeZone = .current
        guard let date = inFmt.date(from: iso) else { return "today" }

        let outFmt = DateFormatter()
        outFmt.dateFormat = "MMM d"
        return outFmt.string(from: date)
    }

    // MARK: - Sub chip row

    private var subChipRow: some View {
        HStack(spacing: 10) {
            plusChip
            if state.subscription.status == .trial {
                trialChip
            }
            Spacer(minLength: 0)
        }
    }

    /// Plus / Free chip — now a button that opens the subscription
    /// management sheet. Free users see "Free" + tapping gets them to
    /// the upgrade flow; Plus users see "Plus" + tapping opens
    /// management. Premium apps make every visible plan-state surface
    /// a CTA, not informational chrome.
    private var plusChip: some View {
        Button {
            onboardingSelectionTick()
            showSubscription = true
        } label: {
            HStack(spacing: 8) {
                Circle()
                    .fill(Color.brandWarmGlow)
                    .frame(width: 6, height: 6)
                Text(plusChipLabel)
                    .font(.brandBody(size: 12.5))
                    .foregroundStyle(Color.brandCream)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 7)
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
                Capsule().strokeBorder(Color.brandWarmGlow.opacity(0.18), lineWidth: 0.5)
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(plusChipLabel) plan, manage subscription")
    }

    private var plusChipLabel: String {
        state.subscription.isPlus ? "Plus" : "Free"
    }

    /// Trial chip — now tappable into the subscription management
    /// sheet. The countdown (e.g. "2 days left") is the most
    /// time-sensitive info on the screen, so making the chip itself
    /// the way to manage the trial reduces taps from N to 1.
    private var trialChip: some View {
        Button {
            onboardingSelectionTick()
            showSubscription = true
        } label: {
            HStack(spacing: 6) {
                Text("Trial")
                    .font(.brandBody(size: 12.5))
                if let days = trialDaysRemaining, days > 0 {
                    Text("·")
                        .font(.brandBody(size: 12.5))
                        .opacity(0.5)
                    Text("\(days) days left")
                        .font(.brandBody(size: 12.5))
                }
            }
            .foregroundStyle(Color.brandLink)
            .padding(.horizontal, 14)
            .padding(.vertical, 7)
            .background(
                Capsule().fill(Color.brandWarmGlow.opacity(0.10))
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(trialAccessibilityLabel)
    }

    /// VoiceOver-readable phrasing for the trial chip — the visual
    /// text uses bullets and dot separators that don't read well
    /// aloud. Reads as one sentence: "Trial, 2 days left, manage
    /// subscription".
    private var trialAccessibilityLabel: String {
        if let days = trialDaysRemaining, days > 0 {
            return "Trial, \(days) days left, manage subscription"
        }
        return "Trial, manage subscription"
    }

    private var trialDaysRemaining: Int? {
        guard let end = state.subscription.trialEndsAt else { return nil }
        let secs = end.timeIntervalSinceNow
        return max(0, Int((secs / 86_400).rounded(.up)))
    }

    // MARK: - Streak card

    private var streakCard: some View {
        HStack(alignment: .center, spacing: 22) {
            Text("\(state.streak.current)")
                .font(.brandDisplay(size: 58))
                .foregroundStyle(Color.brandCream)
                .shadow(color: Color.brandWarmGlow.opacity(0.18), radius: 12)

            VStack(alignment: .leading, spacing: 6) {
                Text("days of stillness")
                    .font(.brandDisplay(size: 13.5))
                    .foregroundStyle(Color.brandCream.opacity(0.62))

                Text(streakDetail)
                    .font(.brandDisplay(size: 15))
                    .foregroundStyle(Color.brandCream.opacity(0.85))
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)
        }
        .padding(EdgeInsets(top: 26, leading: 24, bottom: 24, trailing: 24))
        .background(
            RoundedRectangle(cornerRadius: 22)
                .fill(
                    LinearGradient(
                        stops: [
                            .init(color: Color.brandInk,                                                 location: 0.00),
                            .init(color: Color.brandPlumDeep,                                            location: 0.60),
                            .init(color: Color(red: 0x0F/255, green: 0x0A/255, blue: 0x12/255),          location: 1.00),
                        ],
                        startPoint: UnitPoint(x: 0.15, y: 0.0),
                        endPoint:   UnitPoint(x: 0.85, y: 1.0)
                    )
                )
                // Step the shadow down from radius:18 to radius:8 so
                // the streak card sits in the same "elevated card"
                // bracket as the practice + saved-verse cards instead
                // of out-shouting them. Premium design system steps:
                //   resting (4–6) · elevated (8–12) · modal (16+).
                .shadow(color: .black.opacity(0.18), radius: 8, y: 4)
        )
    }

    private var streakDetail: String {
        let n = state.streak.current
        switch n {
        case 0:
            return "Open bestill today to begin your practice."
        case 1:
            return "You've opened bestill today. Come back tomorrow to build your practice."
        case 2...6:
            return "A new rhythm is forming. Keep going."
        case 7...13:
            return "A week of stillness. The practice is becoming yours."
        default:
            return "A steady, courageous practice."
        }
    }

    // MARK: - Practice card

    /// Mirrors the prototype's `updateProfilePractice` short-circuit: if
    /// none of goal / tradition / translation has been picked, the card
    /// is hidden entirely instead of rendered with placeholder values.
    private var hasPracticeData: Bool {
        state.onboarding.commitment != nil
            || state.onboarding.denomination != nil
            || state.onboarding.bibleTranslation != nil
    }

    private var practiceCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("your practice")
                .font(.brandDisplay(size: 14))
                .foregroundStyle(Color.brandLink)
                .padding(.bottom, 14)

            // Always render all three rows; unset fields show an
            // italic "not chosen" placeholder so the user can see
            // what shapes their practice and where to fill it in.
            practiceRow(
                label: "Goal",
                value: goalValue ?? "not chosen",
                isPlaceholder: goalValue == nil
            )
            practiceDivider
            practiceRow(
                label: "Tradition",
                value: state.onboarding.denomination != nil ? traditionValue : "not chosen",
                isPlaceholder: state.onboarding.denomination == nil
            )
            practiceDivider
            practiceRow(
                label: "Translation",
                value: state.onboarding.bibleTranslation != nil ? translationValue : "not chosen",
                isPlaceholder: state.onboarding.bibleTranslation == nil
            )
        }
        .padding(EdgeInsets(top: 20, leading: 20, bottom: 20, trailing: 20))
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.brandLink.opacity(0.05),
                            Color.brandLink.opacity(0.09),
                        ],
                        startPoint: .topLeading,
                        endPoint:   .bottomTrailing
                    )
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .strokeBorder(Color.brandLink.opacity(0.18), lineWidth: 0.5)
        )
    }

    private func practiceRow(label: String, value: String, isPlaceholder: Bool = false) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(label.uppercased())
                .font(.brandKicker(size: 9))
                .tracking(2.7)
                .foregroundStyle(Color.brandInk.opacity(0.48))
            Spacer(minLength: 12)
            Text(value)
                .font(.brandDisplay(size: 17))
                .italic(isPlaceholder)
                .foregroundStyle(
                    isPlaceholder
                        ? Color.brandInk.opacity(0.42)
                        : Color.brandInk
                )
                .multilineTextAlignment(.trailing)
        }
        .padding(.vertical, 10)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(
            isPlaceholder
                ? "\(label), not chosen"
                : "\(label), \(value)"
        )
    }

    private var practiceDivider: some View {
        Rectangle()
            .fill(Color.brandInk.opacity(0.06))
            .frame(height: 0.5)
    }

    private var goalValue: String? {
        guard let c = state.onboarding.commitment else { return nil }
        return c.label.replacingOccurrences(of: "**", with: "")
    }

    private var traditionValue: String {
        state.onboarding.denomination?.label ?? ""
    }

    private var translationValue: String {
        state.onboarding.bibleTranslation?.label ?? ""
    }

    // MARK: - Saved verses

    private var savedSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionHead("Saved")

            if state.savedVerseIDs.isEmpty {
                // Trimmed from "Nothing saved yet. Tap the heart on
                // any verse to keep it here." — the user has been in
                // the Reader and learned the heart pattern. Empty
                // states should signal absence, not re-teach.
                Text("Verses you keep will gather here.")
                    .font(.brandDisplay(size: 17))
                    .foregroundStyle(Color.brandInk.opacity(0.55))
                    .multilineTextAlignment(.leading)
                    .lineSpacing(4)
                    .padding(.vertical, 30)
            } else {
                VStack(spacing: 8) {
                    ForEach(savedVersesArray) { v in
                        savedVerseRow(v)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var savedVersesArray: [Verse] {
        content.verses.filter { state.savedVerseIDs.contains($0.id) }
    }

    private func savedVerseRow(_ v: Verse) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(v.reference)
                .font(.brandKicker(size: 10))
                .tracking(BrandTracking.reference)
                .foregroundStyle(Color.brandLink)
            Text(v.verse)
                .font(.brandDisplay(size: 17))
                .foregroundStyle(Color.brandInk.opacity(0.86))
                .lineLimit(2)
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 14).fill(Color.white.opacity(0.55))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .strokeBorder(Color.brandLink.opacity(0.22), lineWidth: 0.5)
        )
    }

    // MARK: - Settings

    private var settingsSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            sectionHead("Settings")
                .padding(.bottom, 6)

            settingsRow(label: "Theme", value: themeLabel) {
                showThemes = true
            }
            settingsDivider
            settingsRow(
                label: "Notifications",
                value: notifyLabel.uppercased(),
                style: .cycle
            ) {
                cycleNotifications()
            }
            settingsDivider
            settingsRow(label: "Widgets", value: "preview") {
                showWidgets = true
            }
            settingsDivider
            settingsRow(label: "Manage subscription", value: subscriptionLabel) {
                showSubscription = true
            }
            settingsDivider
            settingsRow(label: "About bestill", value: "") {
                showAbout = true
            }
        }
    }

    private var settingsDivider: some View {
        Rectangle()
            .fill(Color.brandInk.opacity(0.08))
            .frame(height: 0.5)
    }

    private var subscriptionLabel: String {
        switch state.subscription.tier {
        case .free: return "Free"
        case .selahPlus:
            switch state.subscription.status {
            case .trial:    return "Trial"
            case .active:   return state.subscription.planId == .yearly ? "Yearly" : "Monthly"
            case .canceled: return "Canceled"
            default:        return "Plus"
            }
        }
    }

    /// Theme value column: "Dawn", "Hush", etc. — looked up from the
    /// stored `themeId` against `Theme.all`.
    private var themeLabel: String {
        Theme.all.first(where: { $0.id == themeId })?.label ?? "Dawn"
    }

    /// Notification value column. Mirrors `applyNotifyLabel`:
    ///   off    → "Off"
    ///   moment → "Morning · 7:00" (label · clock)
    private var notifyLabel: String {
        guard let m = state.onboarding.notifyMoment, m != .off else { return "Off" }
        return "\(m.label) · \(m.time)"
    }

    private func sectionHead(_ text: String) -> some View {
        Text(text)
            .font(.brandDisplay(size: 26))
            .foregroundStyle(Color.brandInk)
    }

    /// Row affordance — controls whether the trailing edge shows a
    /// navigation chevron ("opens a sheet") or a value pill ("cycles
    /// state inline"). Premium-app convention: chevrons mean "go
    /// somewhere"; rows that mutate state in place need a different
    /// affordance so the user's mental model isn't broken when a
    /// chevron tap doesn't navigate.
    enum SettingsRowStyle {
        case navigation    // chevron at the trailing edge
        case cycle         // pill-shaped value at the trailing edge, no chevron
    }

    private func settingsRow(
        label: String,
        value: String,
        style: SettingsRowStyle = .navigation,
        action: @escaping () -> Void
    ) -> some View {
        Button {
            onboardingSelectionTick()
            action()
        } label: {
            HStack {
                Text(label)
                    .font(.brandDisplay(size: 18))
                    .foregroundStyle(Color.brandInk)
                Spacer()
                trailingAffordance(value: value, style: style)
            }
            .padding(.vertical, 16)
            .contentShape(Rectangle())
        }
        .buttonStyle(LibraryRowPressStyle())
        .accessibilityLabel(value.isEmpty ? label : "\(label), \(value)")
        .accessibilityHint(
            style == .cycle
                ? "Tap to cycle to the next value"
                : "Opens \(label.lowercased())"
        )
    }

    /// Trailing-edge content for a settings row. Navigation-style
    /// rows show plain value text + a chevron; cycle-style rows
    /// show the current value inside a pill so the gesture's
    /// "tap to change" intent is obvious without mimicking the
    /// chevron-as-push convention.
    @ViewBuilder
    private func trailingAffordance(value: String, style: SettingsRowStyle) -> some View {
        switch style {
        case .navigation:
            if !value.isEmpty {
                Text(value)
                    .font(.brandDisplay(size: 14))
                    .foregroundStyle(Color.brandInk.opacity(0.52))
            }
            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .light))
                .foregroundStyle(Color.brandInk.opacity(0.38))
                .accessibilityHidden(true)
        case .cycle:
            Text(value)
                .font(.brandKicker(size: 10))
                .tracking(BrandTracking.label)
                .foregroundStyle(Color.brandLink)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(
                    Capsule()
                        .fill(Color.brandWarmGlow.opacity(0.10))
                )
                .overlay(
                    Capsule()
                        .strokeBorder(Color.brandWarmGlow.opacity(0.28), lineWidth: 0.5)
                )
        }
    }

    // MARK: - Notifications cycle
    //
    // Mirrors the prototype's `cycleNotifications()`:
    //   off → morning → midday → evening → off …
    // Persists via `state.onboarding.notifyMoment`, reschedules the
    // local notification, and surfaces a toast.

    private func cycleNotifications() {
        let cycle: [NotifyMoment] = [.off, .morning, .midday, .evening]
        let current = state.onboarding.notifyMoment ?? .off
        let idx = cycle.firstIndex(of: current) ?? 0
        let next = cycle[(idx + 1) % cycle.count]

        state.onboarding.notifyMoment = next

        // Reschedule the local notification (or cancel if .off).
        let contentService = content
        Task {
            await NotificationsService.schedule(moment: next, with: contentService)
        }

        // Toast — matches prototype copy exactly.
        if next == .off {
            showToast("Notifications off")
        } else {
            showToast("Scheduled · \(next.label) \(next.time)")
        }
    }

    /// Show a toast for ~2.4s, replacing any in-flight one.
    private func showToast(_ text: String) {
        toastTask?.cancel()
        toastMessage = text
        toastTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: 2_400_000_000)
            if !Task.isCancelled {
                toastMessage = nil
            }
        }
    }
}

// MARK: - Toast view
//
// Small dark pill that floats above the bottom of the screen. Cream
// text, `brandInk → brandPlumDeep` gradient fill, matches the
// prototype's `.toast` rule (rgba dark, paper text).

private struct ToastView: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.brandBody(size: 14, italic: false))
            .foregroundStyle(Color.brandCream)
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

// MARK: - Theme model
//
// Mirrors the prototype's `THEMES` array. The iOS reader doesn't have
// a theme system yet, so the picker writes the selected id into
// `@AppStorage("bestill.theme")` for future reader/widgets to read.

struct Theme: Identifiable, Hashable {
    enum Tier: String { case free, premium }
    enum Scene: String, CaseIterable {
        case sunrise, dusk, stars, cathedral, desert, ocean, none

        /// Fallback gradient. Real Phase-3 themes will swap this for a
        /// rendered SVG scene; for now each scene has a representative
        /// pair of colors that gives the picker tile its identity.
        var gradientColors: [Color] {
            switch self {
            case .sunrise:
                return [Color(red: 0xE8/255, green: 0x9A/255, blue: 0x72/255),
                        Color(red: 0x2A/255, green: 0x1F/255, blue: 0x1A/255)]
            case .dusk:
                return [Color(red: 0x60/255, green: 0x3F/255, blue: 0x55/255),
                        Color(red: 0x1A/255, green: 0x12/255, blue: 0x18/255)]
            case .stars:
                return [Color(red: 0x1F/255, green: 0x1A/255, blue: 0x35/255),
                        Color(red: 0x0A/255, green: 0x07/255, blue: 0x14/255)]
            case .cathedral:
                return [Color(red: 0x4A/255, green: 0x2F/255, blue: 0x40/255),
                        Color(red: 0x12/255, green: 0x0A/255, blue: 0x16/255)]
            case .desert:
                return [Color(red: 0xC8/255, green: 0x94/255, blue: 0x70/255),
                        Color(red: 0x55/255, green: 0x33/255, blue: 0x22/255)]
            case .ocean:
                return [Color(red: 0x35/255, green: 0x55/255, blue: 0x70/255),
                        Color(red: 0x12/255, green: 0x1F/255, blue: 0x2A/255)]
            case .none:
                return [Color(red: 0x2A/255, green: 0x1F/255, blue: 0x1A/255),
                        Color(red: 0x1A/255, green: 0x12/255, blue: 0x18/255)]
            }
        }
    }

    let id: String
    let label: String
    let tier: Tier
    let scene: Scene
    let seasonal: Bool

    static let all: [Theme] = [
        // Free starters
        .init(id: "dawn",      label: "Dawn",      tier: .free,    scene: .sunrise, seasonal: false),
        .init(id: "hush",      label: "Hush",      tier: .free,    scene: .none,    seasonal: false),
        .init(id: "ink",       label: "Ink",       tier: .free,    scene: .none,    seasonal: false),
        // Premium variants
        .init(id: "storm",     label: "Storm",     tier: .premium, scene: .dusk,    seasonal: false),
        .init(id: "garden",    label: "Garden",    tier: .premium, scene: .sunrise, seasonal: false),
        .init(id: "candle",    label: "Candle",    tier: .premium, scene: .sunrise, seasonal: false),
        .init(id: "twilight",  label: "Twilight",  tier: .premium, scene: .dusk,    seasonal: false),
        .init(id: "ember",     label: "Ember",     tier: .premium, scene: .sunrise, seasonal: false),
        .init(id: "rose",      label: "Rose",      tier: .premium, scene: .sunrise, seasonal: false),
        .init(id: "monastery", label: "Monastery", tier: .premium, scene: .stars,   seasonal: false),
        // Premium · original scenes
        .init(id: "cathedral", label: "Cathedral", tier: .premium, scene: .cathedral, seasonal: false),
        .init(id: "desert",    label: "Desert",    tier: .premium, scene: .desert,    seasonal: false),
        .init(id: "ocean",     label: "Ocean",     tier: .premium, scene: .ocean,     seasonal: false),
        // Seasonal
        .init(id: "autumn",    label: "Autumn",    tier: .premium, scene: .sunrise, seasonal: true),
        .init(id: "winter",    label: "Winter",    tier: .premium, scene: .stars,   seasonal: true),
        .init(id: "snowfall",  label: "Snowfall",  tier: .premium, scene: .sunrise, seasonal: true),
        .init(id: "advent",    label: "Advent",    tier: .premium, scene: .dusk,    seasonal: true),
        .init(id: "lent",      label: "Lent",      tier: .premium, scene: .desert,  seasonal: true),
    ]
}

// MARK: - Themes picker

/// Mirrors the prototype's `#themesPicker` sheet:
///   • Close × button (top-left), "Unlock all" pill (top-right)
///   • "Themes" title (italic Cormorant)
///   • Filter pills: All · Free · Premium · Seasonal
///   • Curated mixes row (horizontal scroll of 6 mix tiles)
///   • Theme grid (3-column, "Aa" preview + label, lock badge for premium)
///
/// Tapping a free theme persists it via `@AppStorage("bestill.theme")`.
/// Tapping a premium theme bounces the user to the paywall via
/// `ManageSubscriptionView`. Tapping a mix filters the grid to the mix's
/// theme set (matches `filterByMix`).
private struct ThemesPickerView: View {
    @Binding var themeId: String
    @EnvironmentObject private var state: AppState
    @Environment(\.dismiss) private var dismiss

    @State private var filter: Filter = .all
    @State private var selectedMix: Mix? = nil
    @State private var showPaywall = false

    enum Filter: String, CaseIterable, Identifiable {
        case all, free, premium, seasonal
        var id: String { rawValue }
        var label: String { rawValue.capitalized }
    }

    /// Curated mix — a hand-picked subset of theme ids with a hero
    /// scene + optional color filter.
    struct Mix: Identifiable, Hashable {
        let id: String
        let label: String
        let themes: [String]
        let scene: Theme.Scene

        static let all: [Mix] = [
            .init(id: "popular", label: "Most popular", themes: ["dawn","hush","candle"],          scene: .sunrise),
            .init(id: "quiet",   label: "Quiet",        themes: ["hush","ink","twilight"],         scene: .stars),
            .init(id: "nature",  label: "Nature",       themes: ["dawn","garden","autumn","desert","ocean"], scene: .sunrise),
            .init(id: "sacred",  label: "Sacred",       themes: ["cathedral","monastery","candle","ember"],  scene: .cathedral),
            .init(id: "seasons", label: "Seasons",      themes: ["autumn","winter","snowfall","advent","lent"], scene: .sunrise),
            .init(id: "wild",    label: "Wild",         themes: ["storm","ocean","desert"],         scene: .dusk),
        ]
    }

    var body: some View {
        ZStack {
            Color.brandPlumDeep.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Spacer().frame(height: 80)

                    Text("Themes")
                        .font(.brandDisplay(size: 32))
                        .foregroundStyle(Color.brandCream)
                        .frame(maxWidth: .infinity)
                        .padding(.bottom, 22)

                    filterPills
                        .padding(.horizontal, 22)
                        .padding(.bottom, 26)

                    if filter == .all && selectedMix == nil {
                        mixesSection
                            .padding(.bottom, 28)
                    }

                    Text(selectedMix?.label ?? "For you")
                        .font(.brandDisplay(size: 22))
                        .foregroundStyle(Color.brandCream.opacity(0.92))
                        .padding(.horizontal, 22)
                        .padding(.bottom, 14)

                    themeGrid
                        .padding(.horizontal, 22)

                    Spacer().frame(height: 60)
                }
            }

            // Top chrome — close × and the "Unlock all" pill
            VStack {
                HStack {
                    Button {
                        onboardingSelectionTick()
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 16, weight: .regular))
                            .foregroundStyle(Color.brandCream)
                            .frame(width: 44, height: 44)
                            .background(Circle().fill(Color.white.opacity(0.08)))
                            .overlay(Circle().strokeBorder(Color.white.opacity(0.14), lineWidth: 1))
                    }
                    .accessibilityLabel("Close profile")

                    Spacer()

                    if !state.subscription.isPlus {
                        Button(action: { showPaywall = true }) {
                            HStack(spacing: 8) {
                                Circle()
                                    .fill(Color.brandWarmGlow)
                                    .frame(width: 6, height: 6)
                                Text("Unlock all")
                                    .font(.brandBody(size: 13, italic: false))
                                    .foregroundStyle(Color.brandCream)
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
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
                                Capsule().strokeBorder(Color.brandWarmGlow.opacity(0.30), lineWidth: 0.5)
                            )
                        }
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 14)

                Spacer()
            }
        }
        // Themes picker → paywall route. Mirrors the prototype's
        // `#themesPicker .tp-unlock` → `openPremium()` chain — opens the
        // trial-offer paywall, NOT the Plus management dashboard.
        .fullScreenCover(isPresented: $showPaywall) {
            PaywallSheetView()
                .environmentObject(state)
        }
    }

    // MARK: Filter pills

    private var filterPills: some View {
        HStack(spacing: 10) {
            ForEach(Filter.allCases) { f in
                Button(action: {
                    filter = f
                    selectedMix = nil
                }) {
                    Text(f.label)
                        .font(.brandBody(size: 14, italic: false))
                        .foregroundStyle(filter == f ? Color.brandCream : Color.brandCream.opacity(0.55))
                        .padding(.horizontal, 18)
                        .padding(.vertical, 9)
                        .background(
                            Capsule()
                                .fill(filter == f
                                      ? Color.brandWarmGlow.opacity(0.18)
                                      : Color.white.opacity(0.04))
                        )
                        .overlay(
                            Capsule().strokeBorder(
                                filter == f ? Color.brandWarmGlow.opacity(0.45) : Color.white.opacity(0.10),
                                lineWidth: 0.5
                            )
                        )
                }
                .buttonStyle(.plain)
            }
            Spacer(minLength: 0)
        }
    }

    // MARK: Curated mixes row

    private var mixesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Curated mixes")
                    .font(.brandDisplay(size: 22))
                    .foregroundStyle(Color.brandCream.opacity(0.92))
                Spacer()
                Text("see all")
                    .font(.brandBody(size: 13))
                    .foregroundStyle(Color.brandCream.opacity(0.55))
            }
            .padding(.horizontal, 22)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(Mix.all) { mix in
                        Button(action: {
                            selectedMix = mix
                            filter = .all
                        }) {
                            mixTile(mix)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 22)
            }
        }
    }

    private func mixTile(_ mix: Mix) -> some View {
        ZStack(alignment: .bottomLeading) {
            LinearGradient(
                colors: mix.scene.gradientColors,
                startPoint: .top,
                endPoint: .bottom
            )

            // Bottom scrim for label legibility
            LinearGradient(
                colors: [Color.black.opacity(0), Color.black.opacity(0.55)],
                startPoint: .top,
                endPoint: .bottom
            )

            VStack(alignment: .leading, spacing: 4) {
                Text("MIX")
                    .font(.brandKicker(size: 9))
                    .tracking(BrandTracking.eyebrow)
                    .foregroundStyle(Color.brandCream.opacity(0.72))
                Text(mix.label)
                    .font(.brandDisplay(size: 22))
                    .foregroundStyle(Color.brandCream)
            }
            .padding(16)
        }
        .frame(width: 220, height: 150)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(Color.white.opacity(0.10), lineWidth: 0.5)
        )
    }

    // MARK: Theme grid

    private var displayedThemes: [Theme] {
        var list = Theme.all
        if let mix = selectedMix {
            list = list.filter { mix.themes.contains($0.id) }
        }
        switch filter {
        case .all:      break
        case .free:     list = list.filter { $0.tier == .free }
        case .premium:  list = list.filter { $0.tier == .premium }
        case .seasonal: list = list.filter { $0.seasonal }
        }
        return list
    }

    private var themeGrid: some View {
        let cols = [GridItem(.flexible(), spacing: 12),
                    GridItem(.flexible(), spacing: 12),
                    GridItem(.flexible(), spacing: 12)]
        return LazyVGrid(columns: cols, spacing: 14) {
            ForEach(displayedThemes) { theme in
                Button(action: { selectTheme(theme) }) {
                    themeTile(theme)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func themeTile(_ theme: Theme) -> some View {
        let selected = themeId == theme.id
        let locked = theme.tier == .premium && !state.subscription.isPlus

        return VStack(spacing: 8) {
            ZStack {
                LinearGradient(
                    colors: theme.scene.gradientColors,
                    startPoint: .top,
                    endPoint: .bottom
                )

                Text("Aa")
                    .font(.brandDisplay(size: 32))
                    .foregroundStyle(Color.brandCream)

                // Tier badge — top-left
                VStack {
                    HStack {
                        Text(theme.tier == .free ? "Free" : (locked ? "Plus" : "Plus"))
                            .font(.brandKicker(size: 8))
                            .tracking(BrandTracking.label)
                            .foregroundStyle(Color.brandCream)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 3)
                            .background(
                                Capsule().fill(Color.black.opacity(0.45))
                            )
                        Spacer()
                    }
                    Spacer()
                }
                .padding(8)

                if selected {
                    VStack {
                        Spacer()
                        HStack {
                            Spacer()
                            Image(systemName: "checkmark")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(Color.brandInk)
                                .frame(width: 22, height: 22)
                                .background(Circle().fill(Color.brandWarmGlow))
                                .accessibilityHidden(true)   // tile carries .isSelected trait
                        }
                    }
                    .padding(8)
                }

                if locked {
                    Color.black.opacity(0.35)
                        .accessibilityHidden(true)
                    Image(systemName: "lock.fill")
                        .font(.system(size: 16, weight: .regular))
                        .foregroundStyle(Color.brandCream.opacity(0.85))
                        .accessibilityHidden(true)   // tile carries the lock state in its label
                }
            }
            .aspectRatio(0.78, contentMode: .fit)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .strokeBorder(
                        selected ? Color.brandWarmGlow : Color.white.opacity(0.10),
                        lineWidth: selected ? 1.5 : 0.5
                    )
            )

            Text(theme.label)
                .font(.brandDisplay(size: 14))
                .foregroundStyle(Color.brandCream.opacity(0.92))
        }
    }

    private func selectTheme(_ theme: Theme) {
        if theme.tier == .premium && !state.subscription.isPlus {
            showPaywall = true
            return
        }
        themeId = theme.id
    }
}

// MARK: - Widget preview sheet

/// Mirrors the prototype's `#widgetSheet`:
///   • Kicker "PIN TO HOME SCREEN"
///   • Heading "Your *widgets*"
///   • Description paragraph
///   • Three widget previews (Small 158×158, Medium 338×158, Large 338×338)
///     each labeled and rendered with today's verse/reference.
private struct WidgetPreviewSheet: View {
    let verse: Verse
    @Environment(\.dismiss) private var dismiss

    private let paperDark = Color(red: 0xED/255, green: 0xE7/255, blue: 0xDC/255)

    var body: some View {
        ZStack {
            paperDark.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Spacer().frame(height: 80)

                    introBlock
                        .padding(.horizontal, 24)
                        .padding(.bottom, 26)

                    sizeRow(label: "Small · 158 × 158") {
                        smallWidget
                            .frame(width: 158, height: 158)
                    }

                    sizeRow(label: "Medium · 338 × 158") {
                        mediumWidget
                            .frame(width: 338, height: 158)
                    }

                    sizeRow(label: "Large · 338 × 338") {
                        largeWidget
                            .frame(width: 338, height: 338)
                    }

                    Spacer().frame(height: 60)
                }
            }

            // Top chrome — close (chevron-left, the prototype uses an
            // arrow rather than ×).
            VStack {
                HStack {
                    Button {
                        onboardingSelectionTick()
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .regular))
                            .foregroundStyle(Color.brandInk)
                            .frame(width: 44, height: 44)
                            .background(Circle().fill(Color.white.opacity(0.7)))
                            .overlay(Circle().strokeBorder(Color.brandInk.opacity(0.10), lineWidth: 0.5))
                    }
                    .accessibilityLabel("Back")
                    Spacer()
                }
                .padding(.horizontal, 18)
                .padding(.top, 14)
                Spacer()
            }
        }
    }

    private var introBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("PIN TO HOME SCREEN")
                .font(.brandKicker(size: 10))
                .tracking(BrandTracking.eyebrow)
                .foregroundStyle(Color.brandLink)

            // "Your widgets" with widgets in italic — Cormorant 30pt
            (Text("Your ") + Text("widgets").italic())
                .font(.brandDisplay(size: 30, italic: false))
                .foregroundStyle(Color.brandInk)

            Text("A small doorway into stillness, on the screens you already carry. Today's verse, quietly present.")
                .font(.brandDisplay(size: 15))
                .foregroundStyle(Color.brandInk.opacity(0.62))
                .lineSpacing(3)
        }
    }

    private func sizeRow<V: View>(label: String, @ViewBuilder content: () -> V) -> some View {
        VStack(spacing: 12) {
            Text(label.uppercased())
                .font(.brandKicker(size: 9))
                .tracking(BrandTracking.eyebrow)
                .foregroundStyle(Color.brandInk.opacity(0.45))
            content()
                .clipShape(RoundedRectangle(cornerRadius: 22))
                .overlay(
                    RoundedRectangle(cornerRadius: 22)
                        .strokeBorder(Color.brandInk.opacity(0.10), lineWidth: 0.5)
                )
                .shadow(color: .black.opacity(0.18), radius: 14, y: 6)
        }
        .frame(maxWidth: .infinity)
        .padding(.bottom, 26)
    }

    // The shared backdrop the prototype uses: the sunrise scene gradient.
    private var widgetBackdrop: some View {
        LinearGradient(
            colors: Theme.Scene.sunrise.gradientColors,
            startPoint: .top,
            endPoint: .bottom
        )
    }

    private var widgetScrim: some View {
        LinearGradient(
            colors: [Color.black.opacity(0), Color.black.opacity(0.45)],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    private var smallWidget: some View {
        ZStack {
            widgetBackdrop
            widgetScrim
            VStack(alignment: .leading, spacing: 6) {
                Spacer()
                Text(verse.verse)
                    .font(.brandDisplay(size: 11))
                    .foregroundStyle(Color.brandCream)
                    .lineLimit(4)
                Text(verse.reference)
                    .font(.brandKicker(size: 8))
                    .tracking(BrandTracking.reference)
                    .foregroundStyle(Color.brandCream.opacity(0.78))
            }
            .padding(12)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
        }
    }

    private var mediumWidget: some View {
        ZStack {
            widgetBackdrop
            widgetScrim
            HStack(alignment: .center, spacing: 14) {
                VStack(alignment: .leading, spacing: 6) {
                    Spacer()
                    Text(verse.verse)
                        .font(.brandDisplay(size: 12.5))
                        .foregroundStyle(Color.brandCream)
                        .lineLimit(4)
                    Text("\(verse.reference) · \(verse.translation)")
                        .font(.brandKicker(size: 8))
                        .tracking(BrandTracking.reference)
                        .foregroundStyle(Color.brandCream.opacity(0.78))
                }
                Rectangle()
                    .fill(Color.brandCream.opacity(0.20))
                    .frame(width: 0.5)
                    .padding(.vertical, 14)
                VStack(alignment: .leading, spacing: 6) {
                    Spacer()
                    Text("today")
                        .font(.brandKicker(size: 8))
                        .tracking(BrandTracking.eyebrow)
                        .foregroundStyle(Color.brandWarmGlow)
                    Text(verse.affirmation)
                        .font(.brandDisplay(size: 12))
                        .foregroundStyle(Color.brandCream.opacity(0.92))
                        .lineLimit(5)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(14)
        }
    }

    private var largeWidget: some View {
        ZStack {
            widgetBackdrop
            widgetScrim
            VStack(alignment: .leading, spacing: 14) {
                Text("VERSE · TODAY")
                    .font(.brandKicker(size: 9))
                    .tracking(BrandTracking.eyebrow)
                    .foregroundStyle(Color.brandWarmGlow)

                Text(verse.verse)
                    .font(.brandDisplay(size: 19))
                    .foregroundStyle(Color.brandCream)
                    .lineSpacing(3)

                Text(verse.reference)
                    .font(.brandKicker(size: 10))
                    .tracking(BrandTracking.reference)
                    .foregroundStyle(Color.brandCream.opacity(0.82))

                Spacer()

                Rectangle()
                    .fill(Color.brandCream.opacity(0.20))
                    .frame(height: 0.5)

                if !verse.affirmation.isEmpty {
                    Text(verse.affirmation)
                        .font(.brandDisplay(size: 14))
                        .italic()
                        .foregroundStyle(Color.brandCream.opacity(0.78))
                        .lineSpacing(2)
                }
            }
            .padding(20)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
    }
}

#Preview {
    ProfileSheetView()
        .environmentObject({
            let s = AppState()
            s.streak.current = 7
            s.streak.best = 14
            s.subscription.tier = .selahPlus
            s.subscription.status = .trial
            s.subscription.trialEndsAt = Calendar.current.date(byAdding: .day, value: 3, to: Date())
            s.onboarding.commitment = .strong
            s.onboarding.denomination = .protestant
            s.onboarding.bibleTranslation = .niv
            return s
        }())
}
