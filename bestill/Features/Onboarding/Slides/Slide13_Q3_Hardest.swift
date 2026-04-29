//
//  Slide13_Q3_Hardest.swift
//  bestill · Onboarding · Slide 13 of 36
//
//  Final question — what's hardest in the user's faith right now?
//  Same Q1/Q2 four-radio template, deliberately so. The visual
//  rhythm is steady; only the content evolves toward the heaviest
//  topic, which the next mirror (Slide 14) gives the most monumental
//  treatment.
//

import SwiftUI

struct Slide13_Q3_Hardest: View {
    @EnvironmentObject private var state: AppState

    var onBack: () -> Void
    var onNext: () -> Void

    private var picked: Bool { state.onboarding.q3 != nil }

    var body: some View {
        OnboardingSlideContainer(
            step: 13,
            hintBefore: "pick one",
            hasSelection: picked,
            ctaEnabled: picked,
            onBack: onBack,
            onContinue: onNext
        ) {
            VStack(spacing: 22) {
                Spacer().frame(height: 16)

                BrandEyebrow(text: "And last")

                OnboardingTitle(
                    text: "What is *hardest*\nin your faith right now?",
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
            ForEach(Q3Answer.allCases, id: \.self) { ans in
                RadioCardTitleDescriptor(
                    title:      ans.title,
                    descriptor: ans.descriptor,
                    isSelected: state.onboarding.q3 == ans,
                    onTap:      { state.onboarding.q3 = ans }
                )
            }
        }
        .padding(.horizontal, 8)
    }
}
