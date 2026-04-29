//
//  Slide12_Mirror2.swift
//  bestill · Onboarding · Slide 12 of 36
//
//  Second mirror — Resonance. The dialogue glyph evolves from the
//  single dot of Mirror 1 into a dot–line–dot ("two voices in
//  conversation"). Layout abandons the centered symmetry of Mirror 1
//  for a journal-margin feel: hanging coral quotation mark on the
//  left, left-aligned quote, hairline that fades to transparent on
//  the right edge, and a coral-tinted "— Then," prefix on the caption
//  so it reads as our response, not the user's own thought.
//

import SwiftUI

struct Slide12_Mirror2: View {
    @EnvironmentObject private var state: AppState

    var onBack: () -> Void
    var onNext: () -> Void

    var body: some View {
        OnboardingSlideContainer(
            step: 12,
            hintAfter: "stay a moment",
            hasSelection: true,
            onBack: onBack,
            onContinue: onNext
        ) {
            VStack(alignment: .leading, spacing: 22) {
                Spacer()

                centeredGlyph
                centeredEyebrow

                hangingQuote
                quoteBody
                fadingRule
                respondingCaption

                Spacer()
            }
        }
    }

    // MARK: Sections

    /// The dot-line-dot glyph is centered above the journal-style
    /// content even though the rest of the layout is left-aligned —
    /// the glyph is meta, the body is the testimony.
    private var centeredGlyph: some View {
        MirrorGlyph.two.view
            .frame(maxWidth: .infinity)
    }

    private var centeredEyebrow: some View {
        BrandEyebrow(text: "— And also —", color: Color.brandCoral.opacity(0.8))
            .frame(maxWidth: .infinity)
            .padding(.bottom, 6)
    }

    /// 60pt coral-at-50% opening curl that hangs off the start of the
    /// quote, the way an editor's pull-quote does on a magazine page.
    private var hangingQuote: some View {
        Text("\u{201C}")
            .font(.brandDisplay(size: 60))
            .foregroundStyle(Color.brandCoral.opacity(0.5))
            .padding(.leading, 24)
    }

    private var quoteBody: some View {
        Text(quote)
            .font(.brandDisplay(size: 30))
            .foregroundStyle(Color.brandCream)
            .multilineTextAlignment(.leading)
            .lineSpacing(4)
            .padding(.horizontal, 28)
            .shadow(color: .black.opacity(0.42), radius: 16)
    }

    /// Hairline that fades from coral on the left to transparent on
    /// the right — the visual signature that the page is open at
    /// the margin, not bordered.
    private var fadingRule: some View {
        LinearGradient(
            colors: [
                Color.brandCoral.opacity(0.5),
                Color.brandCoral.opacity(0.1),
                Color.clear
            ],
            startPoint: .leading,
            endPoint:   .trailing
        )
        .frame(height: 1)
        .padding(.horizontal, 28)
    }

    /// "— Then," in coral, then the response phrase in muted cream. A
    /// single HStack so the dash sits inline with the text.
    private var respondingCaption: some View {
        HStack(spacing: 6) {
            Text("— Then,")
                .foregroundStyle(Color.brandCoral)
            Text(caption)
                .foregroundStyle(Color.brandCream.opacity(0.7))
        }
        .font(.brandBody(size: 16))
        .italic()
        .multilineTextAlignment(.leading)
        .padding(.horizontal, 28)
    }

    // MARK: Q2 → quote / caption mapping

    private var quote: String {
        switch state.onboarding.q2 {
        case .daily:  return "\u{201C}I pray every day — but sometimes it's mechanical.\u{201D}"
        case .weekly: return "\u{201C}I pray when I remember, which isn't often enough.\u{201D}"
        case .rarely: return "\u{201C}Prayer has become hard to reach.\u{201D}"
        case .never:  return "\u{201C}Prayer hasn't been part of my life.\u{201D}"
        case .none:   return "—"
        }
    }

    private var caption: String {
        switch state.onboarding.q2 {
        case .daily:  return "bestill will deepen what you already do."
        case .weekly: return "bestill will help you find it every day."
        case .rarely: return "bestill will bring it within reach — five minutes at a time."
        case .never:  return "bestill starts gently. No expertise needed."
        case .none:   return ""
        }
    }
}
