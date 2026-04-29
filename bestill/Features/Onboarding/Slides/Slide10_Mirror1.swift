//
//  Slide10_Mirror1.swift
//  bestill · Onboarding · Slide 10 of 36
//
//  First mirror — Reflection. The user's Q1 answer is quoted back at
//  them in italic, framed by oversized ghost quotation marks (220pt,
//  coral at 7% opacity, anchored top-left and bottom-right). A single
//  coral dot floats above the eyebrow as the dialogue glyph: the
//  conversation is just beginning.
//

import SwiftUI

struct Slide10_Mirror1: View {
    @EnvironmentObject private var state: AppState

    var onBack: () -> Void
    var onNext: () -> Void

    var body: some View {
        OnboardingSlideContainer(
            step: 10,
            canSkip: false,
            hintAfter: "breathe · then continue",
            hasSelection: true,
            onBack: onBack,
            onContinue: onNext
        ) {
            ZStack {
                ghostQuotes
                centerStack
            }
        }
    }

    // MARK: Layers

    /// Two oversized 220pt ghost quotation marks — opening top-left,
    /// closing bottom-right. Anchored via offsets inside a frame-filling
    /// GeometryReader so the layout doesn't shift on different heights.
    /// Set to allowsHitTesting(false) so they never intercept the
    /// paging gesture.
    private var ghostQuotes: some View {
        GeometryReader { _ in
            Text("\u{201C}")
                .font(.brandDisplay(size: 220, italic: false))
                .foregroundStyle(Color.brandCoral.opacity(0.07))
                .offset(x: 30, y: 80)

            Text("\u{201D}")
                .font(.brandDisplay(size: 220, italic: false))
                .foregroundStyle(Color.brandCoral.opacity(0.07))
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                .offset(x: -30, y: -100)
        }
        .allowsHitTesting(false)
    }

    /// Glyph + eyebrow + quote + hairline + caption, vertically
    /// centered. The hairline (BrandHairline width 64) divides the
    /// user's voice from our response.
    private var centerStack: some View {
        VStack(spacing: 26) {
            Spacer()

            MirrorGlyph.one.view

            BrandEyebrow(text: "— You said —", color: Color.brandCoral.opacity(0.8))
                .padding(.bottom, 8)

            Text(quote)
                .font(.brandDisplay(size: 38))
                .foregroundStyle(Color.brandCream)
                .multilineTextAlignment(.center)
                .lineSpacing(4)
                .padding(.horizontal, 32)
                .shadow(color: .black.opacity(0.4), radius: 16)

            BrandHairline(width: 64)

            Text(caption)
                .font(.brandBody(size: 16))
                .italic()
                .foregroundStyle(Color.brandCream.opacity(0.66))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)

            Spacer()
        }
    }

    // MARK: Q1 → quote / caption mapping

    private var quote: String {
        switch state.onboarding.q1 {
        case .possible: return "\u{201C}I know it when I find it.\u{201D}"
        case .rare:     return "\u{201C}Only on the good days.\u{201D}"
        case .elusive:  return "\u{201C}Stillness slips away when I reach for it.\u{201D}"
        case .unknown:  return "\u{201C}I have forgotten what it feels like.\u{201D}"
        case .none:     return "—"
        }
    }

    private var caption: String {
        switch state.onboarding.q1 {
        case .possible: return "We will help it become daily."
        case .rare:     return "Every day can have a little of it."
        case .elusive:  return "It comes more easily when you don't chase it."
        case .unknown:  return "Five minutes a day is how you remember."
        case .none:     return ""
        }
    }
}

#Preview {
    Slide10_Mirror1(onBack: {}, onNext: {})
        .environmentObject({
            let s = AppState()
            s.onboarding.q1 = .elusive
            return s
        }())
        .background(Color.brandPlumGradient)
        .preferredColorScheme(.dark)
}
