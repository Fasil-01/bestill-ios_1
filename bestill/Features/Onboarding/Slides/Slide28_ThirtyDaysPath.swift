//
//  Slide28_ThirtyDaysPath.swift
//  bestill · Onboarding · Slide 27 of 36
//
//  The "where you are going" half of the diptych. Same row + chip
//  layout as Slide 27, but the chip is a warm-glow filled disc with a
//  blurred halo border so the eye can immediately tell future from
//  present. Two static promise rows ("PRACTICE" / "INNER LIFE") since
//  the destination doesn't depend on the user's prior answers —
//  everyone arrives in the same direction.
//

import SwiftUI

struct Slide28_ThirtyDaysPath: View {
    var onBack: () -> Void
    var onNext: () -> Void

    var body: some View {
        OnboardingSlideContainer(
            step: 26,
            ctaLabel: "Keep going",
            onBack: onBack,
            onContinue: onNext
        ) {
            VStack(spacing: 22) {
                Spacer()

                BrandEyebrow(text: "Where you will be")
                heading

                pathRow(
                    label: "PRACTICE",
                    value: "A daily rhythm — morning, midday, evening."
                )
                pathRow(
                    label: "INNER LIFE",
                    value: "A way to return, every day, to what matters."
                )

                Spacer()
            }
            .padding(.horizontal, 22)
        }
    }

    private var heading: some View {
        Text("In thirty days")
            .font(.brandDisplay(size: 32))
            .foregroundStyle(Color.brandCoral)
            .padding(.bottom, 12)
    }

    /// Identical container chrome to slide 27 (rounded 14, cream 0.04
    /// fill, cream 0.15 border) — the difference is the chip on the
    /// left, which switches from cream-on-glass to filled warm-glow.
    private func pathRow(label: String, value: String) -> some View {
        HStack(spacing: 14) {
            futureChip
            rowText(label: label, value: value)
            Spacer()
        }
        .padding(.vertical, 14)
        .padding(.horizontal, 18)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.brandCream.opacity(0.04))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .strokeBorder(Color.brandCream.opacity(0.15), lineWidth: 1)
        )
    }

    /// Filled warm-glow disc with a blurred-stroke halo and a soft
    /// drop shadow. "30d" reads in plum-deep on the gold so the chip
    /// feels lit from inside.
    private var futureChip: some View {
        Text("30d")
            .font(.brandKicker(size: 9))
            .tracking(1.0)
            .foregroundStyle(Color.brandPlumDeep)
            .frame(width: 44, height: 44)
            .background(Circle().fill(Color.brandWarmGlow))
            .overlay(
                Circle()
                    .strokeBorder(Color.brandWarmGlow.opacity(0.5), lineWidth: 2)
                    .blur(radius: 4)
            )
            .shadow(color: Color.brandWarmGlow.opacity(0.4), radius: 12)
    }

    private func rowText(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.brandKicker(size: 10))
                .tracking(BrandTracking.label)
                .foregroundStyle(Color.brandAccent.opacity(0.95))
            Text(value)
                .font(.brandBody(size: 16))
                .italic()
                .foregroundStyle(Color.brandCream)
                .lineSpacing(2)
        }
    }
}
