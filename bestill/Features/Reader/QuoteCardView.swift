//
//  QuoteCardView.swift
//  bestill
//
//  The second card in the daily triptych: a quotation from the
//  tradition. Anchored by an oversized 280pt quotation-mark glyph at
//  4-5% opacity sitting behind the text — the brand's signature for
//  this card type, so we keep the same look here.
//

import SwiftUI

struct QuoteCardView: View {
    let quote: Quote

    var body: some View {
        ZStack {
            // Per-card backdrop — quote gradient (slate-violet plum).
            Color.brandQuoteGradient
                .ignoresSafeArea()

            // Decorative oversized quotation mark — sits at the top-left
            // behind the copy at very low opacity, mirroring the prototype's
            // `.quote-card::before` glyph.
            // Ghost quotation mark — sits behind the text at very low
            // opacity. Color is cream (not warm-glow) per the prototype's
            // `.quote-card::before` rule which uses rgba(246,234,221,0.035)
            // — a neutral ghost rather than an orange tint.
            Text("\u{201C}") // left double quote
                .font(.brandDisplay(size: 280, italic: false))
                .foregroundStyle(Color.brandCream.opacity(0.035))
                .offset(x: -70, y: -120)

            VStack(spacing: 0) {
                Spacer().frame(height: 130)

                // Quote — SEMIBOLD ROMAN Cormorant per the prototype's
                // `.quote-big` rule (font-weight 600, non-italic). Italic
                // is reserved for the verse and the author byline below.
                Text(quote.text)
                    .font(.brandDisplaySemibold(size: responsiveFontSize, italic: false))
                    .foregroundStyle(Color.brandCream)
                    .multilineTextAlignment(.center)
                    .lineSpacing(quote.text.count > 120 ? 4 : 8)
                    .padding(.horizontal, 36)
                    .shadow(color: .black.opacity(0.4), radius: 16)

                Spacer().frame(height: 40)

                // Author — italic Cormorant per `.quote-attr-big` (500 wt,
                // 17px, color rgba(246,234,221,0.82)). No leading em-dash —
                // the prototype renders the author name on its own.
                Text(quote.author)
                    .font(.brandBody(size: 17))
                    .foregroundStyle(Color.brandCream.opacity(0.82))

                // Era — mono caps per `.quote-era-big` (9px tracked, muted
                // cream). Hidden when no year is provided.
                if let year = quote.year, !year.isEmpty {
                    Text(year.uppercased())
                        .font(.brandKicker(size: 9))
                        .tracking(BrandTracking.eyebrow)
                        .foregroundStyle(Color.brandCream.opacity(0.46))
                        .padding(.top, 14)
                }

                Spacer()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var responsiveFontSize: CGFloat {
        let count = quote.text.split(separator: " ").count
        switch count {
        case 0...18:  return 36
        case 19...28: return 30
        default:      return 26
        }
    }
}

#Preview {
    QuoteCardView(quote: .placeholder)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.brandPlumGradient)
}
