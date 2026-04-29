//
//  Slide09_Q1_Stillness.swift
//  bestill · Onboarding · Slide 9 of 36
//
//  First of three diagnostic questions: what does stillness *feel*
//  like to the user? Four radio rows with title + descriptor. The
//  answer is reflected back to the user on slide 10's mirror beat,
//  so phrasing here matters — every option is rendered as
//  first-person testimony rather than a feature label.
//

import SwiftUI

struct Slide09_Q1_Stillness: View {
    @EnvironmentObject private var state: AppState

    var onBack: () -> Void
    var onNext: () -> Void

    private var picked: Bool { state.onboarding.q1 != nil }

    var body: some View {
        OnboardingSlideContainer(
            step: 9,
            canSkip: false,
            hintBefore: "pick one",
            hasSelection: picked,
            ctaEnabled: picked,
            onBack: onBack,
            onContinue: onNext
        ) {
            VStack(spacing: 22) {
                Spacer().frame(height: 16)

                BrandEyebrow(text: "First, of three")

                OnboardingTitle(
                    text: "What does *stillness*\nfeel like to you?",
                    size: 30
                )
                .padding(.bottom, 12)

                answerStack

                Spacer()
            }
        }
    }

    private var answerStack: some View {
        VStack(spacing: 4) {
            ForEach(Q1Answer.allCases, id: \.self) { ans in
                RadioCardTitleDescriptor(
                    title:      ans.title,
                    descriptor: ans.descriptor,
                    isSelected: state.onboarding.q1 == ans,
                    onTap:      { state.onboarding.q1 = ans }
                )
            }
        }
        .padding(.horizontal, 8)
    }
}

#Preview {
    Slide09_Q1_Stillness(onBack: {}, onNext: {})
        .environmentObject(AppState())
        .background(Color.brandPlumGradient)
        .preferredColorScheme(.dark)
}
