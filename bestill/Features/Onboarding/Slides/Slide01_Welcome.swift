//
//  Slide01_Welcome.swift
//  bestill · Onboarding · Slide 1 of 36
//
//  The first thing a new user sees: the breathing brand mark, the
//  italic wordmark in warm-glow coral, and a Pray-pill "Begin" CTA.
//  Slide 1 is the only slide that uses the heavy Pray pill — every
//  other step uses the dark-glass Continue capsule, so this CTA reads
//  as the threshold rather than just another button.
//

import SwiftUI

struct Slide01_Welcome: View {
    var onNext: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            mark
            eyebrow
            wordmark
            promise

            Spacer()

            footerHint
            primaryCTA
        }
    }

    // MARK: Sections

    private var mark: some View {
        BrandMark(size: 96, breathing: true)
            .padding(.bottom, 28)
    }

    private var eyebrow: some View {
        BrandEyebrow(text: "A quiet place each day")
            .padding(.horizontal, 60)
            .padding(.bottom, 18)
    }

    /// Italic Cormorant in warm-glow coral with a soft halo — the
    /// canonical brand wordmark. The shadow sits at radius 18 so it
    /// reads as candle-lit type, not neon.
    private var wordmark: some View {
        Text("bestill")
            .font(.brandDisplay(size: 72))
            .italic()
            .foregroundStyle(Color.brandWarmGlow)
            .shadow(color: Color.brandWarmGlow.opacity(0.32), radius: 18)
            .padding(.bottom, 18)
    }

    /// Two-line promise. The first line is the editorial italic; the
    /// second drops to body weight so the eye lands on the rhythm
    /// ("four moments, three times a day") rather than the catalog
    /// detail.
    private var promise: some View {
        VStack(spacing: 6) {
            Text("Four moments, three times a day.")
                .font(.brandDisplay(size: 18))
                .italic()
            Text("A verse. An affirmation. A quote. A prayer.")
                .font(.brandBody(size: 15))
        }
        .foregroundStyle(Color.brandCream.opacity(0.85))
        .multilineTextAlignment(.center)
        .padding(.horizontal, 30)
    }

    private var footerHint: some View {
        Text("tap to begin · take your time")
            .font(.brandBody(size: 13))
            .italic()
            .foregroundStyle(Color.brandAccent.opacity(0.75))
            .padding(.bottom, 22)
    }

    private var primaryCTA: some View {
        Button(action: onNext) {
            Text("Begin")
        }
        .buttonStyle(PrayPillButtonStyle(label: "Begin", fontSize: 18))
        .padding(.bottom, 32)
    }
}

#Preview {
    Slide01_Welcome(onNext: {})
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.brandPlumGradient)
        .preferredColorScheme(.dark)
}
