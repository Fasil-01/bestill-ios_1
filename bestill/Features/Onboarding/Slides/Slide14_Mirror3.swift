//
//  Slide14_Mirror3.swift
//  bestill · Onboarding · Slide 14 of 36
//
//  Third mirror — Recognition. The dialogue glyph completes its
//  evolution: from one dot, to two-in-conversation, to a triangle of
//  three voices. The visual treatment is the most monumental of the
//  three mirrors because Q3 is the heaviest topic — distance, time,
//  scripture, doubt. The quote sits at 44pt italic with a 24pt-radius
//  shadow; below it a vertical hairline acts as a fermata of silence;
//  the caption beneath is whispered (cream at 0.5).
//

import SwiftUI

struct Slide14_Mirror3: View {
    @EnvironmentObject private var state: AppState

    var onBack: () -> Void
    var onNext: () -> Void

    var body: some View {
        OnboardingSlideContainer(
            step: 14,
            hintAfter: "you have been heard",
            hasSelection: true,
            onBack: onBack,
            onContinue: onNext
        ) {
            VStack(spacing: 28) {
                Spacer()

                MirrorGlyph.three.view
                BrandEyebrow(text: "— The weight —", color: Color.brandCoral.opacity(0.8))
                quoteBody
                fermata
                whisperedCaption

                Spacer()
            }
        }
    }

    // MARK: Sections

    private var quoteBody: some View {
        Text(quote)
            .font(.brandDisplay(size: 44))
            .foregroundStyle(Color.brandCream)
            .multilineTextAlignment(.center)
            .lineSpacing(2)
            .padding(.horizontal, 28)
            .shadow(color: .black.opacity(0.5), radius: 24)
    }

    /// 1pt × 36pt vertical line, top fades from 65% coral down to
    /// fully transparent at the bottom — visually a held breath
    /// between the user's voice and our answer.
    private var fermata: some View {
        Rectangle()
            .fill(
                LinearGradient(
                    colors: [
                        Color.brandCoral.opacity(0.65),
                        Color.brandCoral.opacity(0.0)
                    ],
                    startPoint: .top,
                    endPoint:   .bottom
                )
            )
            .frame(width: 1, height: 36)
    }

    private var whisperedCaption: some View {
        Text(caption)
            .font(.brandBody(size: 14.5))
            .italic()
            .foregroundStyle(Color.brandCream.opacity(0.5))
            .multilineTextAlignment(.center)
            .padding(.horizontal, 50)
    }

    // MARK: Q3 → quote / caption mapping

    private var quote: String {
        switch state.onboarding.q3 {
        case .distance:  return "\u{201C}God feels far away.\u{201D}"
        case .time:      return "\u{201C}I can't find the time.\u{201D}"
        case .scripture: return "\u{201C}Scripture is hard to understand.\u{201D}"
        case .doubt:     return "\u{201C}I'm wrestling with doubt.\u{201D}"
        case .none:      return "—"
        }
    }

    private var caption: String {
        switch state.onboarding.q3 {
        case .distance:  return "The quiet is where God grows near."
        case .time:      return "Five minutes is enough. Start there."
        case .scripture: return "We'll give you the word — and what it meant."
        case .doubt:     return "Doubt is not the end of faith. It's often a beginning."
        case .none:      return ""
        }
    }
}
