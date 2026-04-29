//
//  Slide30_CommitmentMirror.swift
//  bestill · Onboarding · Slide 29 of 36
//
//  The fourth and final mirror — the journey's end-of-dialogue beat.
//  No glyph this time: the conversation has resolved. A 44pt italic
//  Cormorant `mirror` line responds to the user's commitment level,
//  followed by a 30pt breathing space and a softer 16pt italic
//  caption. Heavy 24pt-radius shadow on the title so the line lands
//  with weight. Standard "Continue" CTA, since the next slide
//  begins the closing summary chapter.
//

import SwiftUI

struct Slide30_CommitmentMirror: View {
    @EnvironmentObject private var state: AppState

    var onBack: () -> Void
    var onNext: () -> Void

    var body: some View {
        OnboardingSlideContainer(
            step: 28,
            ctaLabel: "Continue",
            onBack: onBack,
            onContinue: onNext
        ) {
            VStack(spacing: 26) {
                Spacer()

                receivedEyebrow
                mirrorTitle

                Spacer().frame(height: 30)

                captionLine

                Spacer()
            }
        }
    }

    /// Same coral-at-80% eyebrow as the three earlier mirrors — the
    /// shared visual signature of "we received what you gave us".
    private var receivedEyebrow: some View {
        BrandEyebrow(text: "— Received —", color: Color.brandCoral.opacity(0.8))
            .padding(.bottom, 16)
    }

    private var mirrorTitle: some View {
        Text(state.onboarding.commitment?.mirror ?? "—")
            .font(.brandDisplay(size: 44))
            .foregroundStyle(Color.brandCream)
            .multilineTextAlignment(.center)
            .lineSpacing(0)
            .padding(.horizontal, 28)
            .shadow(color: .black.opacity(0.5), radius: 24)
    }

    private var captionLine: some View {
        Text(state.onboarding.commitment?.caption ?? "")
            .font(.brandBody(size: 16))
            .italic()
            .foregroundStyle(Color.brandCream.opacity(0.62))
            .multilineTextAlignment(.center)
            .padding(.horizontal, 40)
    }
}
