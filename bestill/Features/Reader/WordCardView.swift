//
//  WordCardView.swift
//  bestill
//
//  The third card in the daily triptych: a Hebrew, Aramaic, or Greek
//  word. The native script is the focal element; below it sit the
//  transliteration, a rule+dot+rule separator (brand signature), the
//  meaning (italic Cormorant, NOT mono caps — per `.word-meaning-big`),
//  the Scripture reference (mono caps — `.word-ref-big`), a hairline,
//  the story (ROMAN Cormorant per `.word-story-big`), and an optional
//  nuance paragraph (italic Cormorant — `.word-nuance-big`).
//

import SwiftUI

struct WordCardView: View {
    let word: Word

    var body: some View {
        ZStack {
            // Per-card backdrop — word gradient (cool plum, deepest of the
            // three). Mirrors the prototype's `.word-card` linear-gradient.
            Color.brandWordGradient
                .ignoresSafeArea()

            VStack(spacing: 0) {

                Spacer().frame(height: 110)

                // Native script — large, the focal element
                Text(word.nativeText)
                    .font(.brandHebrew(size: word.script == .greek ? 76 : 84))
                    .foregroundStyle(Color.brandCream)
                    .multilineTextAlignment(.center)
                    .lineSpacing(2)
                    .environment(\.layoutDirection, word.script.isRTL ? .rightToLeft : .leftToRight)
                    .shadow(color: .black.opacity(0.5), radius: 24)

                Spacer().frame(height: 24)

                // Transliteration — italic Cormorant
                Text(word.transliteration)
                    .font(.brandDisplay(size: 28))
                    .italic()
                    .foregroundStyle(Color.brandCream.opacity(0.92))

                // Rule + dot + rule separator — the brand's signature
                // divider under the transliteration. Two short hairlines
                // flanking a single Warm Glow dot.
                BrandRuleDotRule()
                    .padding(.vertical, 18)

                // Meaning — italic Cormorant 19pt cream@0.92 per
                // `.word-meaning-big`. Lowercase, NOT mono caps.
                Text(word.meaning)
                    .font(.brandDisplay(size: 19))
                    .italic()
                    .foregroundStyle(Color.brandCream.opacity(0.92))
                    .multilineTextAlignment(.center)
                    .lineSpacing(2)
                    .padding(.horizontal, 32)

                // Reference — IBM Plex Mono caps with wide tracking,
                // per `.word-ref-big`. e.g. "PSALM 46:10 · HEBREW".
                Text(referenceLine)
                    .font(.brandKicker(size: 9))
                    .tracking(BrandTracking.reference)
                    .foregroundStyle(Color.brandCream.opacity(0.46))
                    .multilineTextAlignment(.center)
                    .padding(.top, 22)

                // Hairline — `.reader-hairline` between ref + story
                BrandHairline(width: 32, color: .brandCream, opacity: 0.20)
                    .padding(.vertical, 18)

                // Story paragraph — ROMAN Cormorant per the prototype's
                // `.word-story-big` rule. Italic is reserved for the
                // transliteration, meaning, and nuance below.
                Text(word.story)
                    .font(.brandBody(size: 16.5, italic: false))
                    .foregroundStyle(Color.brandCream.opacity(0.86))
                    .multilineTextAlignment(.center)
                    .lineSpacing(5)
                    .padding(.horizontal, 36)

                // Optional nuance — italic Cormorant 14.5pt cream@0.56
                // per `.word-nuance-big`. The marginalia paragraph.
                if let nuance = word.nuance, !nuance.isEmpty {
                    Text(nuance)
                        .font(.brandBody(size: 14.5))
                        .italic()
                        .foregroundStyle(Color.brandCream.opacity(0.56))
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                        .padding(.horizontal, 36)
                        .padding(.top, 18)
                }

                Spacer()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    /// e.g. "PSALM 46:10 · HEBREW" — the prototype's `wordRef` text.
    private var referenceLine: String {
        let scriptName: String
        switch word.script {
        case .hebrew:  scriptName = "HEBREW"
        case .aramaic: scriptName = "ARAMAIC"
        case .greek:   scriptName = "GREEK"
        }
        return "\(word.reference.uppercased()) · \(scriptName)"
    }
}

#Preview {
    WordCardView(word: .placeholder)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.brandPlumGradient)
}
