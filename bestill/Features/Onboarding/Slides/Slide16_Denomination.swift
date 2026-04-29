//
//  Slide16_Denomination.swift
//  bestill · Onboarding · Slide 16 of 36
//
//  Tradition picker. The four-option radio rhythm appears here for
//  the last time before the heart-chips break it. Optional — the user
//  can skip and the rest of the app stays denomination-agnostic.
//
//  When the user picks a denomination, we also seed
//  `state.onboarding.bibleTranslation` to the conventional default for
//  that tradition (NIV for Protestant, NABRE for Catholic, Orthodox
//  Study for Orthodox). The dedicated translation picker no longer
//  exists in the flow, but downstream surfaces (Profile, Reader)
//  still read this value, so it has to be set somewhere — and the
//  moment of denomination choice is the natural place.
//

import SwiftUI

struct Slide16_Denomination: View {
    @EnvironmentObject private var state: AppState

    var onBack: () -> Void
    var onSkip: () -> Void
    var onNext: () -> Void

    private var picked: Bool { state.onboarding.denomination != nil }

    var body: some View {
        OnboardingSlideContainer(
            step: 17,
            canSkip: true,
            hintBefore: "pick one",
            hasSelection: picked,
            ctaEnabled: picked,
            onBack: onBack,
            onSkip: onSkip,
            onContinue: onNext
        ) {
            VStack(spacing: 22) {
                Spacer().frame(height: 32)

                BrandEyebrow(text: "One last thing")
                OnboardingTitle(text: "Which tradition is yours?", size: 28)
                    .padding(.bottom, 8)

                denominationRows

                Spacer()
            }
        }
    }

    /// Same 4pt-spaced radio stack as the age slide, capped at 320pt
    /// so the touch targets stay generous on phone widths but the
    /// labels don't sprawl on iPad-class layouts.
    private var denominationRows: some View {
        VStack(spacing: 4) {
            ForEach(Denomination.allCases, id: \.self) { denom in
                RadioCardLine(
                    text:       denom.label,
                    trailing:   nil,
                    isSelected: state.onboarding.denomination == denom,
                    onTap:      { selectDenomination(denom) }
                )
            }
        }
        .frame(maxWidth: 320)
    }

    /// Stash the denomination, then seed the conventional default
    /// Bible translation for that tradition. The translation picker
    /// slide has been removed from the flow, so this is now the
    /// single moment the value gets set during onboarding.
    private func selectDenomination(_ denom: Denomination) {
        state.onboarding.denomination = denom
        state.onboarding.bibleTranslation = BibleTranslation.defaultFor(denom)
    }
}
