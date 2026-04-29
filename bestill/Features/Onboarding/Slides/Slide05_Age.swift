//
//  Slide05_Age.swift
//  bestill · Onboarding · Slide 5 of 36
//
//  Age range — five radio rows. The choice tunes copy across the rest
//  of the app ("speak to you, not past you"). Optional; the user can
//  skip it without consequence to the flow.
//

import SwiftUI

struct Slide05_Age: View {
    @EnvironmentObject private var state: AppState

    var onBack: () -> Void
    var onSkip: () -> Void
    var onNext: () -> Void

    private var picked: Bool {
        state.onboarding.ageRange != nil
    }

    var body: some View {
        OnboardingSlideContainer(
            step: 5,
            canSkip: true,
            hintBefore: "pick one",
            hasSelection: picked,
            ctaEnabled: picked,
            onBack: onBack,
            onSkip: onSkip,
            onContinue: onNext
        ) {
            VStack(spacing: 22) {
                Spacer().frame(height: 20)

                BrandEyebrow(text: "A few words about you")
                OnboardingTitle(text: "How *old* are you?", size: 30)
                OnboardingSubtitle(text: "So we can speak to you, not past you.")
                    .padding(.bottom, 12)

                ageOptions

                Spacer()
            }
        }
    }

    /// Five radio rows, capped at a 300pt column so the touch targets
    /// stay generous on small screens but the row text doesn't sprawl
    /// across an iPad-class width.
    private var ageOptions: some View {
        VStack(spacing: 4) {
            ForEach(AgeRange.allCases, id: \.self) { range in
                RadioCardLine(
                    text:       range.label,
                    trailing:   nil,
                    isSelected: state.onboarding.ageRange == range,
                    onTap:      { state.onboarding.ageRange = range }
                )
            }
        }
        .frame(maxWidth: 300)
    }
}

#Preview {
    Slide05_Age(onBack: {}, onSkip: {}, onNext: {})
        .environmentObject(AppState())
        .background(Color.brandPlumGradient)
        .preferredColorScheme(.dark)
}
