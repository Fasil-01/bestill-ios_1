//
//  Slide32_Notifications.swift
//  bestill · Onboarding · Slide 31 of 36
//
//  When shall we call on you? Above the four radio rows sits a
//  faithful iOS-style notification preview so the user sees exactly
//  what they're agreeing to: a frosted cream pill with the bestill
//  app icon, sender name, "now" timestamp, SF-style bold title, and
//  an italic Cormorant body that holds Psalm 46:10. Picking any
//  moment other than "off" fires the system notification permission
//  prompt immediately, while the user is still focused on the
//  rationale we just showed them.
//

import SwiftUI

struct Slide32_Notifications: View {
    @EnvironmentObject private var state: AppState

    var onBack: () -> Void
    var onSkip: () -> Void
    var onNext: () -> Void

    private var picked: Bool { state.onboarding.notifyMoment != nil }

    var body: some View {
        OnboardingSlideContainer(
            step: 30,
            canSkip: true,
            hintBefore: "pick one",
            hasSelection: picked,
            ctaEnabled: picked,
            onBack: onBack,
            onSkip: onSkip,
            onContinue: onNext
        ) {
            VStack(spacing: 18) {
                Spacer().frame(height: 12)

                BrandEyebrow(text: "A gentle reminder")
                OnboardingTitle(text: "When shall we *call on you*?", size: 28)
                OnboardingSubtitle(text: "One quiet notification a day. Never more.")
                    .padding(.bottom, 8)

                NotificationPreview()
                    .padding(.horizontal, 24)

                momentRows

                Spacer()
            }
        }
    }

    // MARK: Moment radio list

    private var momentRows: some View {
        VStack(spacing: 4) {
            ForEach(NotifyMoment.allCases, id: \.self) { moment in
                RadioCardLine(
                    text:       moment.label,
                    trailing:   moment.time,
                    isSelected: state.onboarding.notifyMoment == moment,
                    onTap:      { selectMoment(moment) }
                )
            }
        }
        .padding(.horizontal, 8)
        .padding(.top, 4)
    }

    /// Stash the chosen moment, then — if it's a real time-of-day —
    /// fire the system permission prompt right away. Asking later,
    /// outside of this slide, would force the user to context-switch
    /// to figure out what they were agreeing to.
    private func selectMoment(_ moment: NotifyMoment) {
        state.onboarding.notifyMoment = moment
        guard moment != .off else { return }
        Task { await NotificationsService.requestAuthorization() }
    }
}

// MARK: ════════════════════════════════════════════════════════════════
//  NotificationPreview — iOS-style frosted notification pill
// ══════════════════════════════════════════════════════════════════════

/// Mimics an iOS lock-screen notification: rounded-rect frosted-cream
/// pill, dark squircle app icon with the brand candle in coral,
/// "bestill · now" header pair, an SF-style 14pt semibold title, and
/// an italic Cormorant body line. Pops in with a small spring on
/// appear so the slide reads as alive, not pre-rendered.
private struct NotificationPreview: View {
    @State private var appeared = false

    /// Single source for the dark plum text color used three times in
    /// the header / title / body. Hoisted so it can't drift.
    private static let inkPlum = Color(red: 0x1A/255, green: 0x12/255, blue: 0x18/255)

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            iconSquircle
            textBlock
            Spacer()
        }
        .padding(12)
        .background(pillBackground)
        .shadow(color: .black.opacity(0.32), radius: 14, y: 6)
        .opacity(appeared ? 1 : 0)
        .scaleEffect(appeared ? 1 : 0.96)
        .offset(y: appeared ? 0 : -10)
        .onAppear(perform: animateIn)
    }

    // MARK: Subviews

    /// 38pt squircle with a plum gradient and a small coral candle.
    /// Visually matches what the bestill app icon will look like once
    /// installed, so the user sees the same shape twice.
    private var iconSquircle: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 9)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0x2A/255, green: 0x1F/255, blue: 0x1A/255),
                            Color(red: 0x1A/255, green: 0x12/255, blue: 0x18/255)
                        ],
                        startPoint: .topLeading,
                        endPoint:   .bottomTrailing
                    )
                )
            BrandMark(size: 22, color: Color.brandCoral)
        }
        .frame(width: 38, height: 38)
    }

    private var textBlock: some View {
        VStack(alignment: .leading, spacing: 1) {
            headerRow
            Text("A quiet word for you")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Self.inkPlum)
                .lineLimit(1)
            Text("\u{201C}Be still, and know that I am God.\u{201D}")
                .font(.brandBody(size: 14.5))
                .italic()
                .foregroundStyle(Self.inkPlum.opacity(0.82))
                .lineLimit(1)
        }
    }

    /// "bestill" semibold sender on the left, "now" timestamp on the
    /// right. Mimics the SF `.notificationCenter` style as closely as
    /// possible at preview scale.
    private var headerRow: some View {
        HStack {
            Text("bestill")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Self.inkPlum.opacity(0.7))
            Spacer()
            Text("now")
                .font(.system(size: 12))
                .foregroundStyle(Self.inkPlum.opacity(0.42))
        }
    }

    private var pillBackground: some View {
        RoundedRectangle(cornerRadius: 18)
            .fill(Color(red: 0xF8/255, green: 0xF4/255, blue: 0xEC/255).opacity(0.95))
    }

    // MARK: Animation

    /// 0.55s spring with a 0.78 damping factor — the same softness
    /// the streak overlay uses on its big appearance, slightly
    /// delayed (0.2s) so it lands after the slide transition has
    /// resolved.
    private func animateIn() {
        withAnimation(.spring(response: 0.55, dampingFraction: 0.78).delay(0.2)) {
            appeared = true
        }
    }
}
