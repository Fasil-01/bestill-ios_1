//
//  Slide11_Q2_Prayer.swift
//  bestill · Onboarding · Slide 11 of 36
//
//  Second of three diagnostic questions: how often does the user
//  pray right now? Same four-radio layout as Q1 — the visual rhythm
//  across slides 9 / 11 / 13 is intentionally identical, so the
//  intervening mirrors (10 / 12 / 14) read as the contrast.
//

import SwiftUI

struct Slide11_Q2_Prayer: View {
    @EnvironmentObject private var state: AppState

    var onBack: () -> Void
    var onNext: () -> Void

    private var picked: Bool { state.onboarding.q2 != nil }

    var body: some View {
        OnboardingSlideContainer(
            step: 11,
            hintBefore: "pick one",
            hasSelection: picked,
            ctaEnabled: picked,
            onBack: onBack,
            onContinue: onNext
        ) {
            VStack(spacing: 22) {
                Spacer().frame(height: 16)

                BrandEyebrow(text: "Second, of three")

                OnboardingTitle(
                    text: "How often do you *pray*,\nright now?",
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
            ForEach(Q2Answer.allCases, id: \.self) { ans in
                RadioCardTitleDescriptor(
                    title:      ans.title,
                    descriptor: ans.descriptor,
                    isSelected: state.onboarding.q2 == ans,
                    onTap:      { state.onboarding.q2 = ans }
                )
            }
        }
        .padding(.horizontal, 8)
    }
}
