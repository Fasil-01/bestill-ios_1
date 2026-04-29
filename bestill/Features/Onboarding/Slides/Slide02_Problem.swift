//
//  Slide02_Problem.swift
//  bestill · Onboarding · Slide 2 of 36
//
//  An honest mirror, not a sales pitch. Names the thing the user
//  already feels — stillness slipping — and stops there. The next
//  slide offers the response; this slide just sits with the question.
//

import SwiftUI

struct Slide02_Problem: View {
    var onBack: () -> Void
    var onNext: () -> Void

    var body: some View {
        OnboardingSlideContainer(
            step: 2,
            canGoBack: true,
            canSkip: false,
            hintAfter: "tap when you are ready",
            hasSelection: true,
            onBack: onBack,
            onContinue: onNext
        ) {
            VStack(spacing: 28) {
                Spacer()

                BrandEyebrow(text: "A question")

                OnboardingTitle(
                    text: "Have you felt *stillness*\nslipping from your days?",
                    size: 30
                )

                OnboardingSubtitle(
                    text: "The phone never sleeps. The mind never settles.\nIt grows harder to hear yourself think."
                )

                Spacer()
            }
        }
    }
}

#Preview {
    Slide02_Problem(onBack: {}, onNext: {})
        .background(Color.brandPlumGradient)
        .preferredColorScheme(.dark)
}
