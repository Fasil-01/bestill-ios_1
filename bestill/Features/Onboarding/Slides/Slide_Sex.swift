//
//  Slide_Sex.swift
//  bestill · Onboarding · Slide 6 of 34
//
//  Sex picker — two radio rows. Tunes pronoun-bearing copy and the
//  pastoral voice across the rest of the app. Optional; the user can
//  skip without consequence to the flow.
//
//  Sits between Age (slide 5) and Phone Hours (slide 7) — together
//  they form the demographic chapter that follows the user's name.
//
//  File-named without a numeric prefix because inserting a slide at
//  step 6 collides with the existing `Slide06_PhoneHours.swift`. The
//  struct's runtime step is 6; the filename is just a label.
//

import SwiftUI

struct Slide_Sex: View {
    @EnvironmentObject private var state: AppState

    var onBack: () -> Void
    var onSkip: () -> Void
    var onNext: () -> Void

    private var picked: Bool {
        state.onboarding.sex != nil
    }

    var body: some View {
        OnboardingSlideContainer(
            step: 6,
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

                BrandEyebrow(text: "Your sex")
                OnboardingTitle(text: "Are you *male* or *female*?", size: 30)
                OnboardingSubtitle(text: "So we can speak to you with care.")
                    .padding(.bottom, 12)

                sexOptions

                Spacer()
            }
        }
    }

    /// Two 4pt-spaced radio rows, capped at 300pt to match the age
    /// slide's column width — the demographic chapter reads as one
    /// visual rhythm across slides 5/6/7.
    private var sexOptions: some View {
        VStack(spacing: 4) {
            ForEach(Sex.allCases, id: \.self) { sex in
                RadioCardLine(
                    text:       sex.label,
                    trailing:   nil,
                    isSelected: state.onboarding.sex == sex,
                    onTap:      { state.onboarding.sex = sex }
                )
            }
        }
        .frame(maxWidth: 300)
    }
}

#Preview {
    Slide_Sex(onBack: {}, onSkip: {}, onNext: {})
        .environmentObject(AppState())
        .background(Color.brandPlumGradient)
        .preferredColorScheme(.dark)
}
