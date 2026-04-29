//
//  Slide08_Bridge.swift
//  bestill · Onboarding · Slide 8 of 36
//
//  The handshake before the diagnostic begins. Addresses the user by
//  name (the only line where the name itself sits in coral, not the
//  surrounding copy) and frames what's coming as a building, not an
//  interview: "Let us build a practice together."
//

import SwiftUI

struct Slide08_Bridge: View {
    @EnvironmentObject private var state: AppState

    var onBack: () -> Void
    var onNext: () -> Void

    var body: some View {
        OnboardingSlideContainer(
            step: 8,
            ctaLabel: "Begin",
            onBack: onBack,
            onContinue: onNext
        ) {
            VStack(spacing: 26) {
                Spacer()

                BrandEyebrow(text: "So we begin")
                personalizedTitle
                rhythmCouplet

                Spacer()
            }
        }
    }

    /// "Five minutes is enough, {name}." — name typed in coral as a
    /// single concatenated `Text` so the line still wraps as one block
    /// of italic Cormorant.
    private var personalizedTitle: some View {
        (
            Text("Five minutes is enough,\n")
                .foregroundColor(Color.brandCream)
            + Text(state.onboarding.displayName)
                .foregroundColor(Color.brandCoral)
            + Text(".")
                .foregroundColor(Color.brandCream)
        )
        .font(.brandDisplay(size: 32))
        .multilineTextAlignment(.center)
        .lineSpacing(6)
        .padding(.horizontal, 30)
    }

    /// Two short italic lines that name the cadence: "one breath at a
    /// time" + the verb "build". Centred, muted cream so they whisper
    /// under the title.
    private var rhythmCouplet: some View {
        VStack(spacing: 4) {
            Text("One breath at a time.")
            Text("Let us build a practice together.")
        }
        .font(.brandBody(size: 16))
        .italic()
        .foregroundStyle(Color.brandCream.opacity(0.7))
        .multilineTextAlignment(.center)
    }
}

#Preview {
    Slide08_Bridge(onBack: {}, onNext: {})
        .environmentObject({
            let s = AppState()
            s.onboarding.name = "Sarah"
            return s
        }())
        .background(Color.brandPlumGradient)
        .preferredColorScheme(.dark)
}
