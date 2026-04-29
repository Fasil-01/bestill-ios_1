//
//  VerseCardView.swift
//  bestill
//
//  The first card in the daily triptych: a Scripture verse with its
//  reference, hairline divider, "today" label, and an italic affirmation.
//
//  The card paints the prototype's `.verse-card` backdrop
//  (`linear-gradient(168deg, #3e2d32 0%, #1c1420 68%, #0d0a12 100%)`)
//  so each card in the triptych reads as its own atmospheric scene.
//
//  The verse text auto-sizes by word count. Short verses get the
//  monumental 38pt treatment; long ones drop to 32pt or 28pt so the
//  whole text stays on screen without scrolling.
//

import SwiftUI

struct VerseCardView: View {
    let verse: Verse

    var body: some View {
        ZStack {
            // Per-card backdrop — verse gradient (warm-plum top, deep ink bottom)
            Color.brandVerseGradient
                .ignoresSafeArea()

            VStack(spacing: 0) {

                Spacer().frame(height: 130)

                // Verse text — center, italic Cormorant, responsive size
                Text(verse.verse)
                    .font(.brandDisplay(size: responsiveFontSize))
                    .foregroundStyle(Color.brandCream)
                    .multilineTextAlignment(.center)
                    .lineSpacing(verse.verse.count > 120 ? 4 : 8)
                    .padding(.horizontal, 32)
                    .shadow(color: .black.opacity(0.4), radius: 16)

                Spacer().frame(height: 22)

                // Reference with thin hairline rules flanking the citation.
                // Color uses the muted `brandAccent` so it reads as quietly
                // as the prototype's `--accent` token rather than competing
                // with the verse text.
                HStack(spacing: 12) {
                    Rectangle()
                        .fill(Color.brandAccent.opacity(0.55))
                        .frame(width: 22, height: 1)
                    Text("\(verse.reference) · \(verse.translation)".uppercased())
                        .font(.brandKicker(size: 10))
                        .tracking(BrandTracking.reference)
                        .foregroundStyle(Color.brandAccent.opacity(0.95))
                    Rectangle()
                        .fill(Color.brandAccent.opacity(0.55))
                        .frame(width: 22, height: 1)
                }

                // Affirmation block — italic editorial copy with a single
                // muted hairline above and a small "today" eyebrow.
                VStack(spacing: 14) {
                    Spacer().frame(height: 24)
                    BrandHairline(width: 36, color: .brandAccent, opacity: 0.55)
                    Text("today")
                        .font(.brandBody(size: 13.5))
                        .italic()
                        .foregroundStyle(Color.brandCream.opacity(0.58))
                    // Affirmation paragraph — ROMAN Cormorant per the
                    // prototype's `.reading-text` rule. Italic is reserved
                    // for the verse itself and the "today" eyebrow above.
                    Text(verse.affirmation)
                        .font(.brandBody(size: 17, italic: false))
                        .foregroundStyle(Color.brandCream.opacity(0.78))
                        .multilineTextAlignment(.center)
                        .lineSpacing(5)
                        .padding(.horizontal, 36)
                }

                Spacer()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    /// Words ≤ 21 → 38pt. 22-29 → 32pt. 30+ → 28pt.
    /// Mirrors the prototype's `.verse-big.long` / `.very-long` classes.
    private var responsiveFontSize: CGFloat {
        let count = verse.verse.split(separator: " ").count
        switch count {
        case 0...21:  return 38
        case 22...29: return 32
        default:      return 28
        }
    }
}

#Preview {
    VerseCardView(verse: .placeholder)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.brandPlumGradient)
}
