//
//  Slide20_PracticeShape.swift
//  bestill · Onboarding · Slide 19 of 36
//
//  A miniature 4-bar growth chart. Days 1, 7, 14, and 30 — the first
//  three bars sit in dim cream, the last one rises in a cream→warm-
//  glow gradient with a soft halo so the eye lands on the future
//  state. Underneath, the editorial framing reads: "'Be still, and
//  know.' Psalm 46:10 / gives us four words. / The quiet does the
//  rest." — the third line lifts to brighter cream so it carries
//  the closing weight.
//

import SwiftUI

struct Slide20_PracticeShape: View {
    var onBack: () -> Void
    var onNext: () -> Void

    var body: some View {
        OnboardingSlideContainer(
            step: 20,
            hintAfter: "we will be here",
            hasSelection: true,
            onBack: onBack,
            onContinue: onNext
        ) {
            VStack(spacing: 26) {
                Spacer().frame(height: 16)

                BrandEyebrow(text: "The shape of a practice")

                OnboardingTitle(
                    text: "A quiet thing grows slowly,\nand then all at once.",
                    size: 26
                )

                growthChart
                editorialFraming

                Spacer()
            }
        }
    }

    // MARK: Chart

    /// Four bars, growing 24 → 56 → 92 → 156 in height. Only the
    /// final bar carries the gradient + halo; the rest sit dim so
    /// the visual reads as anticipation, not status.
    private var growthChart: some View {
        HStack(alignment: .bottom, spacing: 22) {
            growthBar(label: "DAY 1",  height: 24,  isLast: false)
            growthBar(label: "DAY 7",  height: 56,  isLast: false)
            growthBar(label: "DAY 14", height: 92,  isLast: false)
            growthBar(label: "DAY 30", height: 156, isLast: true)
        }
        .padding(.top, 24)
        .padding(.horizontal, 28)
    }

    private func growthBar(label: String, height: CGFloat, isLast: Bool) -> some View {
        VStack(spacing: 10) {
            barShape(height: height, isLast: isLast)
            barLabel(label)
        }
    }

    @ViewBuilder
    private func barShape(height: CGFloat, isLast: Bool) -> some View {
        let style: AnyShapeStyle = isLast
            ? AnyShapeStyle(
                LinearGradient(
                    colors: [Color.brandCream, Color.brandWarmGlow],
                    startPoint: .top, endPoint: .bottom
                )
            )
            : AnyShapeStyle(Color.brandCream.opacity(0.16))

        RoundedRectangle(cornerRadius: 4)
            .fill(style)
            .frame(width: 30, height: height)
            .shadow(
                color: isLast ? Color.brandWarmGlow.opacity(0.3) : .clear,
                radius: 12
            )
    }

    private func barLabel(_ label: String) -> some View {
        Text(label)
            .font(.brandKicker(size: 9))
            .tracking(1.2)
            .foregroundStyle(Color.brandAccent.opacity(0.95))
    }

    // MARK: Editorial framing

    /// Three italic lines centered beneath the chart. The third line
    /// lifts to brighter cream (0.95 vs 0.7 default) so it functions
    /// as the closing beat, not just the third item.
    private var editorialFraming: some View {
        VStack(spacing: 6) {
            Text("\u{201C}Be still, and know.\u{201D} Psalm 46:10")
            Text("gives us four words.")
            Text("The quiet does the rest.")
                .foregroundStyle(Color.brandCream.opacity(0.95))
        }
        .font(.brandBody(size: 15))
        .italic()
        .foregroundStyle(Color.brandCream.opacity(0.7))
        .multilineTextAlignment(.center)
        .padding(.horizontal, 32)
        .padding(.top, 18)
    }
}
