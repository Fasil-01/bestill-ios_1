//
//  Slide24_YouDidIt.swift
//  bestill · Onboarding · Slide 23 of 36
//
//  The user just sealed their first Amen. This slide marks the
//  milestone with deliberate restraint — the brand mark breathing
//  above an italic "Day 1, {name}." title in which the numeral 1
//  is set 56pt warm-glow and the user's name in coral. A short
//  hairline separates the title from a two-line caption ("This is
//  how a practice begins. / One Amen at a time.") so the page reads
//  as a colophon rather than a celebration.
//

import SwiftUI

struct Slide24_YouDidIt: View {
    @EnvironmentObject private var state: AppState

    var onBack: () -> Void
    var onNext: () -> Void

    var body: some View {
        OnboardingSlideContainer(
            step: 22,
            ctaLabel: "Continue",
            onBack: onBack,
            onContinue: onNext
        ) {
            VStack(spacing: 26) {
                Spacer()

                BrandMark(size: 64, breathing: true)
                    .padding(.bottom, 12)

                BrandEyebrow(text: "You did it")

                titleLine
                BrandHairline(width: 64)
                caption

                Spacer()
            }
        }
    }

    /// "Day **1**, {name}." rendered as a single concatenated `Text` so
    /// the line stays a single italic Cormorant block. The numeral is
    /// lifted to 56pt warm-glow and the user's name to coral; the
    /// surrounding "Day", commas, and period sit in muted/full cream.
    private var titleLine: some View {
        (
            Text("Day ")
                .foregroundColor(Color.brandCream.opacity(0.7))
            + Text("1")
                .font(.brandDisplay(size: 56))
                .foregroundColor(Color.brandWarmGlow)
            + Text(", ")
                .foregroundColor(Color.brandCream.opacity(0.7))
            + Text(state.onboarding.displayName)
                .foregroundColor(Color.brandCoral)
            + Text(".")
                .foregroundColor(Color.brandCream)
        )
        .font(.brandDisplay(size: 30))
        .multilineTextAlignment(.center)
    }

    private var caption: some View {
        Text("This is how a practice begins.\nOne Amen at a time.")
            .font(.brandBody(size: 16))
            .italic()
            .foregroundStyle(Color.brandCream.opacity(0.78))
            .multilineTextAlignment(.center)
            .lineSpacing(3)
            .padding(.horizontal, 36)
    }
}
