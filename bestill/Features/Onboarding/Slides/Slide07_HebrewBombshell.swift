//
//  Slide07_HebrewBombshell.swift
//  bestill · Onboarding · Slide 7 of 36
//
//  The first emotional reframe. The slide reveals that רָפָה (raphah)
//  — the verb under "be still" in Psalm 46:10 — does not actually
//  mean "silent". It means to release. This is the moment the brand
//  stops introducing itself and starts giving the user something they
//  didn't already know.
//
//  Personalized eyebrow up top (the user's name in caps). Hebrew at
//  96pt is the slide's load-bearing element; transliteration sits
//  beneath in italic Cormorant; rule-dot-rule divider; meaning in
//  mono caps; finally an italic two-line reframe paragraph with
//  selective emphasis on the key phrases.
//

import SwiftUI

struct Slide07_HebrewBombshell: View {
    @EnvironmentObject private var state: AppState

    var onBack: () -> Void
    var onNext: () -> Void

    var body: some View {
        OnboardingSlideContainer(
            step: 16,
            canSkip: false,
            hintAfter: "let the word settle · then continue",
            hasSelection: true,
            ctaLabel: "I see it",
            onBack: onBack,
            onContinue: onNext
        ) {
            VStack(spacing: 0) {
                Spacer()
                personalizedEyebrow
                hebrewWord
                transliteration
                BrandRuleDotRule().padding(.top, 16)
                meaningCaps
                reframeParagraph
                Spacer()
            }
        }
    }

    // MARK: Sections

    /// Caps-locked personalized lead-in. The user's name is uppercased
    /// to match the kicker treatment that flanks it.
    private var personalizedEyebrow: some View {
        BrandEyebrow(
            text: "\(state.onboarding.displayName.uppercased()), the word inside \"be still\""
        )
        .padding(.bottom, 40)
    }

    /// The 96pt focal element. Heavy black shadow grounds the script
    /// against the plum atmosphere — without it the glyphs read as
    /// floating decoration.
    private var hebrewWord: some View {
        Text("רָפָה")
            .font(.brandHebrew(size: 96))
            .foregroundStyle(Color.brandCream)
            .shadow(color: .black.opacity(0.5), radius: 20)
            .padding(.bottom, 18)
    }

    private var transliteration: some View {
        Text("raphah")
            .font(.brandDisplay(size: 32))
            .italic()
            .foregroundStyle(Color.brandCream.opacity(0.94))
    }

    private var meaningCaps: some View {
        Text("TO LOOSEN · TO LET GO · TO SINK")
            .font(.brandKicker(size: 9.5))
            .tracking(2.6)
            .foregroundStyle(Color.brandAccent.opacity(0.95))
            .padding(.top, 14)
            .padding(.bottom, 36)
    }

    /// The reframe — three concatenated runs in line one (selective
    /// foreground colors so "be still" pops in cream against the
    /// 0.78-opacity body), and a second line in full cream weight so
    /// "It means to release your grip" reads as the answer.
    private var reframeParagraph: some View {
        VStack(spacing: 4) {
            (
                Text("In Psalm 46:10, ")
                    .foregroundColor(Color.brandCream.opacity(0.78))
                + Text("\u{201C}be still\u{201D}")
                    .foregroundColor(Color.brandCream)
                + Text(" does not mean silent.")
                    .foregroundColor(Color.brandCream.opacity(0.78))
            )

            Text("It means to release your grip.")
                .foregroundColor(Color.brandCream)
        }
        .font(.brandBody(size: 17))
        .italic()
        .multilineTextAlignment(.center)
        .lineSpacing(5)
        .padding(.horizontal, 36)
    }
}

#Preview {
    Slide07_HebrewBombshell(onBack: {}, onNext: {})
        .environmentObject({
            let s = AppState()
            s.onboarding.name = "Sarah"
            return s
        }())
        .background(Color.brandPlumGradient)
        .preferredColorScheme(.dark)
}
