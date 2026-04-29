//
//  Slide29_Commitment.swift
//  bestill · Onboarding · Slide 28 of 36
//
//  Commitment radio. Different shape from the earlier radio slides
//  on purpose: each row is wider, the label is centered between two
//  spacers (radio left, balancing spacer right), and the label uses
//  `**double-star**` markers so a single keyword in each option can
//  carry semibold weight. The user's commitment level decides Slide
//  30's mirror response and the post-onboarding reminder cadence.
//

import SwiftUI

struct Slide29_Commitment: View {
    @EnvironmentObject private var state: AppState

    var onBack: () -> Void
    var onNext: () -> Void

    private var picked: Bool { state.onboarding.commitment != nil }

    var body: some View {
        OnboardingSlideContainer(
            step: 27,
            hintBefore: "pick one",
            hasSelection: picked,
            ctaEnabled: picked,
            onBack: onBack,
            onContinue: onNext
        ) {
            VStack(spacing: 22) {
                Spacer().frame(height: 16)

                BrandEyebrow(text: "Before we continue")
                personalizedTitle

                commitmentList

                Spacer()
            }
        }
    }

    // MARK: Title

    /// "{name}, how deeply\nshall we walk this?" — the user's name in
    /// coral, the question in cream. Italic Cormorant 28pt.
    private var personalizedTitle: some View {
        (
            Text(state.onboarding.displayName)
                .foregroundColor(Color.brandCoral)
            + Text(", how deeply\nshall we walk this?")
                .foregroundColor(Color.brandCream)
        )
        .font(.brandDisplay(size: 28))
        .multilineTextAlignment(.center)
        .padding(.horizontal, 24)
        .padding(.bottom, 14)
    }

    // MARK: Option list

    private var commitmentList: some View {
        VStack(spacing: 4) {
            ForEach(Commitment.allCases, id: \.self) { c in
                commitmentRow(c)
            }
        }
        .padding(.horizontal, 16)
    }

    /// One commitment row. Radio on the left, italic label centered,
    /// balancing spacer on the right so the label sits visually
    /// centered despite the radio shifting it leftward.
    private func commitmentRow(_ c: Commitment) -> some View {
        let isSelected = state.onboarding.commitment == c
        return Button {
            state.onboarding.commitment = c
        } label: {
            HStack(spacing: 14) {
                radioDot(isSelected: isSelected)
                    .padding(.leading, 16)

                Spacer()

                emphasizedBold(c.label, selected: isSelected)
                    .font(.brandDisplay(size: 18))

                Spacer()

                // Balances the 18pt-radio + 16pt-leading on the left
                // so the label looks centered relative to the row.
                Spacer().frame(width: 36)
            }
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Color.brandCoral.opacity(0.10) : Color.clear)
            )
        }
        .buttonStyle(.plain)
        .animation(.easeInOut(duration: 0.22), value: isSelected)
    }

    /// Same 18pt ring + 8pt fill + 6pt halo as the shared `RadioCard`,
    /// inlined here because this slide's row has a different
    /// horizontal layout that doesn't fit the shared component.
    private func radioDot(isSelected: Bool) -> some View {
        ZStack {
            Circle()
                .strokeBorder(
                    isSelected ? Color.brandCoral : Color.brandCream.opacity(0.32),
                    lineWidth: 1.25
                )
                .frame(width: 18, height: 18)
            if isSelected {
                Circle()
                    .fill(Color.brandCoral)
                    .frame(width: 8, height: 8)
                    .shadow(color: Color.brandCoral.opacity(0.5), radius: 6)
            }
        }
    }

    /// Parse a `**bolded** rest-of-line` markup into one concatenated
    /// `Text`. Bold parts adopt `brandDisplaySemibold` and the
    /// selected/resting tint; non-bold parts sit at 85% of the same
    /// tint so the line reads as a single italic phrase with a tonal
    /// shift, not a font swap.
    private func emphasizedBold(_ markup: String, selected: Bool) -> Text {
        let baseColor = selected ? Color.brandCoral : Color.brandCream
        let segments = markup.components(separatedBy: "**")
        return segments.enumerated().reduce(Text("")) { acc, pair in
            let (i, raw) = pair
            let chunk = Text(raw)
            if i.isMultiple(of: 2) {
                return acc + chunk.foregroundColor(baseColor.opacity(0.85))
            } else {
                return acc + chunk
                    .font(.brandDisplaySemibold(size: 18))
                    .foregroundColor(baseColor)
            }
        }
    }
}
