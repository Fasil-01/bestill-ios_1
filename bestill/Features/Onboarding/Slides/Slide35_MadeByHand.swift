//
//  Slide35_MadeByHand.swift
//  bestill · Onboarding · Slide 34 of 36
//
//  The credibility beat before the paywall. Establishes that the
//  catalog was curated by hand, not by an algorithm, by surfacing
//  three artifacts:
//
//    • two stat cards — 1000 verses (each w/ prayer + affirmation),
//      1026 quotes from Christian authors
//    • a wide "one person, by hand" card
//    • a founding-principle quote in its own card
//
//  The visual chrome is uniform across the four cards (rounded 14,
//  cream 0.04 fill, cream 0.14 border) so the page reads as a four-
//  panel typeset block rather than a row of separate chips.
//

import SwiftUI

struct Slide35_MadeByHand: View {
    var onBack: () -> Void
    var onNext: () -> Void

    var body: some View {
        OnboardingSlideContainer(
            step: 33,
            ctaLabel: "Continue",
            onBack: onBack,
            onContinue: onNext
        ) {
            VStack(spacing: 14) {
                Spacer().frame(height: 8)

                BrandEyebrow(text: "Made by hand")

                OnboardingTitle(
                    text: "A quiet thing,\n*made without haste.*",
                    size: 26
                )
                .padding(.bottom, 12)

                statRow
                onePersonCard
                principleCard

                Spacer()
            }
        }
    }

    // MARK: Sections

    /// The two top stat cards. 1000 scripture verses (each bundled
    /// with its own affirmation + typewritten prayer) and 1026 quotes
    /// from Christian authors. Concrete numerals carry weight, so the
    /// value sits at 36pt display and the label drops to 9pt mono caps
    /// with 1.6 tracking.
    private var statRow: some View {
        HStack(spacing: 10) {
            StatCard(
                value: "1000",
                label: "SCRIPTURE VERSES, EACH WITH PRAYER + AFFIRMATION"
            )
            StatCard(
                value: "1026",
                label: "QUOTES FROM CHRISTIAN AUTHORS"
            )
        }
        .padding(.horizontal, 16)
    }

    /// The wide card. Two-line italic display "one\nperson" on the
    /// left, a mono-caps subtitle on the right that names the choice
    /// — "curated by hand, not by an algorithm".
    private var onePersonCard: some View {
        HStack(spacing: 14) {
            Text("one\nperson")
                .font(.brandDisplay(size: 26))
                .foregroundStyle(Color.brandCream)
                .multilineTextAlignment(.center)
                .lineSpacing(1)
            Text("CURATED BY HAND — NOT BY AN ALGORITHM")
                .font(.brandKicker(size: 9.5))
                .tracking(1.6)
                .foregroundStyle(Color.brandAccent.opacity(0.95))
                .multilineTextAlignment(.leading)
        }
        .padding(.vertical, 18)
        .padding(.horizontal, 22)
        .frame(maxWidth: .infinity)
        .background(cardBackground)
        .overlay(cardBorder)
        .padding(.horizontal, 16)
    }

    /// The closing card. A founding-principle pull quote followed by
    /// a small kicker ("bestill · founding principle") that signs it.
    private var principleCard: some View {
        VStack(spacing: 8) {
            Text("\u{201C}The app is not a performance of stillness. It is a small doorway into it.\u{201D}")
                .font(.brandBody(size: 14))
                .italic()
                .foregroundStyle(Color.brandCream.opacity(0.78))
                .multilineTextAlignment(.center)
                .lineSpacing(3)

            BrandEyebrow(text: "bestill · founding principle")
        }
        .padding(.vertical, 14)
        .padding(.horizontal, 18)
        .frame(maxWidth: .infinity)
        .background(cardBackground)
        .overlay(cardBorder)
        .padding(.horizontal, 16)
    }

    // MARK: Shared chrome

    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: 14)
            .fill(Color.brandCream.opacity(0.04))
    }

    private var cardBorder: some View {
        RoundedRectangle(cornerRadius: 14)
            .strokeBorder(Color.brandCream.opacity(0.14), lineWidth: 1)
    }
}

// MARK: ════════════════════════════════════════════════════════════════
//  StatCard
// ══════════════════════════════════════════════════════════════════════

/// One of the two top stat cards. Numeral on top, mono-caps label
/// below. Kept as a private struct so the layout is testable and
/// the row can stay declarative.
private struct StatCard: View {
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 6) {
            Text(value)
                .font(.brandDisplay(size: 36))
                .foregroundStyle(Color.brandCream)
            Text(label)
                .font(.brandKicker(size: 9))
                .tracking(1.6)
                .foregroundStyle(Color.brandAccent.opacity(0.95))
                .multilineTextAlignment(.center)
                .lineSpacing(2)
        }
        .padding(.vertical, 14)
        .padding(.horizontal, 12)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.brandCream.opacity(0.04))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .strokeBorder(Color.brandCream.opacity(0.14), lineWidth: 1)
        )
    }
}
