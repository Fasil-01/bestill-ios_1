//
//  StreakOverlayView.swift
//  bestill · Phase 2 · Streak
//
//  Appears after the user taps Amen on the prayer overlay. Shows the
//  current streak number + an editorial message that varies based on
//  the streak length (Day 1 / first week / first month / longer).
//
//  Auto-dismisses after 3.5 s, or manually via a tap-to-dismiss
//  gesture so impatient users aren't trapped.
//

import SwiftUI

struct StreakOverlayView: View {
    @EnvironmentObject private var state: AppState
    var onDismiss: () -> Void

    @State private var appeared = false

    /// Drives the closing animation. Set true on tap (or auto-
    /// dismiss); the VStack opacity + scale ride this back down to
    /// 0 over 200ms before `onDismiss()` is called. Without it the
    /// overlay vanishes instantly when dismissed — asymmetric to
    /// the spring entrance.
    @State private var leaving = false

    var body: some View {
        ZStack {
            // Backdrop — slightly darker than the reader, with sunrise glow
            Color.brandPlumDeep.ignoresSafeArea()
                .opacity(0.94)
            Color.brandSunriseGlow.ignoresSafeArea()
                .opacity(0.7)

            VStack(spacing: 10) {
                Spacer()

                // Brand mark, breathing
                BrandMark(size: 48, breathing: true)
                    .padding(.bottom, 28)

                // "DAYS WITH GOD" eyebrow — cream at 0.58 per
                // `.streak-overlay-label` (not brand-accent).
                BrandEyebrow(text: "Days with God", color: .brandCream.opacity(0.58))
                    .padding(.horizontal, 60)
                    .padding(.bottom, 28)

                // The streak number — 120pt per `.streak-overlay-num`,
                // with a cream→gilded-tan vertical gradient applied via
                // a mask so the glyph itself carries the warm gradient
                // (matches the CSS `-webkit-background-clip: text`).
                // Drop-shadow is the prototype's gold halo
                // rgba(200, 160, 100, 0.28).
                Text("\(state.streak.current)")
                    .font(.brandDisplaySemibold(size: 120, italic: false))
                    .foregroundStyle(.clear)
                    .overlay(
                        LinearGradient(
                            colors: [
                                Color.brandCream,
                                Color(red: 0xC9/255, green: 0xA6/255, blue: 0x7C/255)
                            ],
                            startPoint: .top,
                            endPoint:   .bottom
                        )
                        .mask(
                            Text("\(state.streak.current)")
                                .font(.brandDisplaySemibold(size: 120, italic: false))
                        )
                    )
                    .shadow(color: Color(red: 0xC8/255, green: 0xA0/255, blue: 0x64/255).opacity(0.28),
                            radius: 30, y: 2)
                    .padding(.bottom, 30)

                // Editorial message — italic Cormorant 18pt cream per
                // `.streak-overlay-msg` (was 22pt — too heavy for the
                // whisper tone the prototype calls for).
                Text(message)
                    .font(.brandDisplay(size: 18))
                    .foregroundStyle(Color.brandCream)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 36)
                    .lineSpacing(4)
                    .shadow(color: .black.opacity(0.45), radius: 10, y: 1)

                Spacer()

                // Tap to dismiss hint — muted accent brown, italic
                Text("tap anywhere to continue")
                    .font(.brandBody(size: 12))
                    .italic()
                    .foregroundStyle(Color.brandAccent.opacity(0.85))
                    .padding(.bottom, 36)
            }
            .opacity(leaving ? 0 : (appeared ? 1 : 0))
            .scaleEffect(leaving ? 0.94 : (appeared ? 1 : 0.94))
        }
        .preferredColorScheme(.dark)
        .contentShape(Rectangle())
        .onTapGesture { dismissWithAnimation() }
        .onAppear {
            withAnimation(BrandAnimation.long) {
                appeared = true
            }
            // Auto-dismiss after 3.5s as a fallback
            Task {
                try? await Task.sleep(nanoseconds: 3_500_000_000)
                if !Task.isCancelled {
                    await MainActor.run { dismissWithAnimation() }
                }
            }
        }
    }

    /// Mirrors the entrance — opacity to 0 + scale to 0.94 over the
    /// short tier, then the parent's `onDismiss()` fires after the
    /// transition has fully landed. Without this two-step the overlay
    /// vanished instantly even though the entrance was a 550ms spring.
    private func dismissWithAnimation() {
        guard !leaving else { return }
        withAnimation(BrandAnimation.short) {
            leaving = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.20) {
            onDismiss()
        }
    }

    /// The streak's editorial message scales with the milestone.
    private var message: String {
        let n = state.streak.current
        switch n {
        case 1:
            return "You've begun.\nThat is the hardest day."
        case 2:
            return "Twice now.\nA habit is forming."
        case 3...6:
            return "\(n) days, \(state.onboarding.displayName).\nThe ground is being laid."
        case 7:
            return "A week.\nThe rhythm is yours now."
        case 8...13:
            return "\(n) days.\nSomething steady is being built."
        case 14:
            return "Two weeks.\nThe quiet is becoming home."
        case 15...29:
            return "\(n) days.\nA practice — not a performance."
        case 30:
            return "Thirty days.\nThis is the shape of a life."
        case 31...49:
            return "\(n) days,\nfaithfully kept."
        case 50:
            return "Fifty.\nA quiet, courageous thing."
        case 51...99:
            return "\(n) days of practice.\nThe quiet runs deep."
        case 100:
            return "One hundred.\nA prayer life made real."
        case 101...:
            return "\(n) days.\nThe practice is the prayer."
        default:
            return "Day \(n)."
        }
    }
}

#Preview {
    StreakOverlayView(onDismiss: {})
        .environmentObject({
            let s = AppState()
            s.streak.current = 7
            return s
        }())
}
