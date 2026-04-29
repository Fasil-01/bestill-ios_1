//
//  Slide33_WidgetInstall.swift
//  bestill · Onboarding · Slide 32 of 36
//
//  How to add the bestill widget to the home screen. Two side-by-side
//  miniature previews above a 3-step instruction list. The previews
//  are intentionally sized to roughly match the iOS widget gallery
//  small/medium proportions (88×88 and 184×88) so the user already
//  recognises which size each line of the instructions refers to.
//
//  Steps are numbered with lowercase Roman numerals (i, ii, iii) — a
//  deliberate editorial choice that matches the brand's typographic
//  habits elsewhere (the affirmation date stamp uses MMXXVI for the
//  year). The action verb at the head of each line ("Long-press",
//  "Tap the +", "Search bestill") sits in coral semibold; the rest
//  of the sentence in muted cream italic.
//

import SwiftUI

struct Slide33_WidgetInstall: View {
    var onBack: () -> Void
    var onSkip: () -> Void
    var onNext: () -> Void

    var body: some View {
        OnboardingSlideContainer(
            step: 31,
            canSkip: true,
            ctaLabel: "Continue",
            onBack: onBack,
            onSkip: onSkip,
            onContinue: onNext
        ) {
            VStack(spacing: 22) {
                Spacer().frame(height: 8)

                BrandEyebrow(text: "A small doorway")

                OnboardingTitle(
                    text: "Carry the *quiet*\non your home screen.",
                    size: 26
                )

                OnboardingSubtitle(text: "Pin a widget. See today's verse without opening the app.")
                    .padding(.bottom, 10)

                widgetGallery
                instructions

                Spacer()
            }
        }
    }

    // MARK: Widget gallery

    /// Small + medium preview side by side. The iOS gallery shows
    /// these dimensions in roughly this ratio, so the user sees
    /// shapes they'll recognise.
    private var widgetGallery: some View {
        HStack(spacing: 10) {
            MiniWidgetPreview(width: 88,  height: 88, layout: .small)
            MiniWidgetPreview(width: 184, height: 88, layout: .medium)
        }
    }

    // MARK: Instructions

    /// Three numbered steps using lowercase Roman numerals. The
    /// numeral column is fixed-width and trailing-aligned so the
    /// action verbs line up regardless of numeral length (i / ii /
    /// iii).
    private var instructions: some View {
        VStack(alignment: .leading, spacing: 14) {
            instructionStep(numeral: "i.",   action: "Long-press",     rest: " your home screen.")
            instructionStep(numeral: "ii.",  action: "Tap the +",      rest: " in the top-left.")
            instructionStep(numeral: "iii.", action: "Search bestill", rest: " and add your size.")
        }
        .padding(.horizontal, 32)
        .padding(.top, 14)
    }

    private func instructionStep(numeral: String, action: String, rest: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            numeralColumn(numeral)
            stepCopy(action: action, rest: rest)
            Spacer()
        }
    }

    private func numeralColumn(_ numeral: String) -> some View {
        Text(numeral)
            .font(.brandDisplay(size: 18))
            .foregroundStyle(Color.brandCoral)
            .frame(width: 28, alignment: .trailing)
    }

    /// Coral-semibold action + muted-cream-italic rest, concatenated
    /// into one `Text` so the line breaks naturally as a single phrase
    /// rather than as two separate runs.
    private func stepCopy(action: String, rest: String) -> Text {
        Text(action)
            .font(.brandDisplaySemibold(size: 16))
            .foregroundColor(Color.brandCoral)
        + Text(rest)
            .font(.brandBody(size: 16))
            .italic()
            .foregroundColor(Color.brandCream.opacity(0.78))
    }
}

// MARK: ════════════════════════════════════════════════════════════════
//  Mini widget preview
// ══════════════════════════════════════════════════════════════════════

/// One of the two miniature widget previews shown on Slide 33. Carries
/// its own layout state — small or medium — and renders accordingly.
/// The plum gradient + black-rimmed shadow match the appearance of
/// the actual home-screen widget at this scale.
private struct MiniWidgetPreview: View {
    enum Layout { case small, medium }

    let width: CGFloat
    let height: CGFloat
    let layout: Layout

    var body: some View {
        ZStack(alignment: .topLeading) {
            backgroundCanvas
            content
        }
        .frame(width: width, height: height)
        .shadow(color: .black.opacity(0.4), radius: 8, y: 3)
    }

    /// Three-stop plum gradient: warm at top, deep purple-black at
    /// the bottom. Matches the home-screen widget appearance.
    private var backgroundCanvas: some View {
        RoundedRectangle(cornerRadius: 14)
            .fill(
                LinearGradient(
                    stops: [
                        .init(color: Color(red: 0x2A/255, green: 0x1F/255, blue: 0x1A/255), location: 0.0),
                        .init(color: Color(red: 0x1A/255, green: 0x12/255, blue: 0x18/255), location: 0.7),
                        .init(color: Color(red: 0x0F/255, green: 0x0A/255, blue: 0x0D/255), location: 1.0),
                    ],
                    startPoint: .top, endPoint: .bottom
                )
            )
    }

    @ViewBuilder
    private var content: some View {
        switch layout {
        case .small:  smallContent
        case .medium: mediumContent
        }
    }

    /// 2-line italic verse + a short reference. The content is
    /// truncated relative to the medium variant so it fits the 88×88
    /// footprint without wrapping awkwardly.
    private var smallContent: some View {
        VStack(alignment: .leading) {
            Spacer()
            Text("Be still,\nand know.")
                .font(.brandBody(size: 11))
                .italic()
                .foregroundStyle(Color.brandCream)
                .lineSpacing(1)
            Text("— PS 46:10")
                .font(.brandKicker(size: 6.5))
                .tracking(1.0)
                .foregroundStyle(Color.brandAccent.opacity(0.95))
                .padding(.top, 4)
        }
        .padding(10)
    }

    /// Two columns. Left: the verse + reference. Right: a "today"
    /// label + coral dot + a short affirmation. Mirrors the layout
    /// of the real `systemMedium` widget.
    private var mediumContent: some View {
        HStack(alignment: .top, spacing: 8) {
            mediumLeftColumn
            mediumRightColumn
        }
        .padding(10)
    }

    private var mediumLeftColumn: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("Be still, and\nknow that I am\nGod.")
                .font(.brandBody(size: 9.5))
                .italic()
                .foregroundStyle(Color.brandCream)
                .lineSpacing(1)
            Spacer()
            Text("— PSALM 46:10")
                .font(.brandKicker(size: 6))
                .tracking(1.0)
                .foregroundStyle(Color.brandAccent.opacity(0.95))
        }
    }

    private var mediumRightColumn: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("today")
                .font(.brandKicker(size: 6))
                .tracking(0.8)
                .foregroundStyle(Color.brandAccent.opacity(0.95))
            Circle()
                .fill(Color.brandWarmGlow)
                .frame(width: 3, height: 3)
            Text("I release my grip.\nHe holds the day.")
                .font(.brandBody(size: 8.5))
                .italic()
                .foregroundStyle(Color.brandCream.opacity(0.85))
                .lineSpacing(1)
        }
    }
}
