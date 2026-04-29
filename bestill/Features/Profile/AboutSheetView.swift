//
//  AboutSheetView.swift
//  bestill · Phase 2 · About
//
//  An editorial "about" page. Tells the brand story in long-form
//  italic Cormorant. Reachable from Profile → About bestill.
//
//  Backdrop: a cream paper gradient that lives only in the top 40%
//  of the viewport so the bottom of the page reads as solid paper
//  (not faded). The wordmark sits inside a tighter sunrise-glow halo
//  (12pt blur, was 20pt) so the warmth registers as a focal point
//  rather than a printed gradient. Body copy stays dark ink on paper.
//

import SwiftUI

struct AboutSheetView: View {
    @Environment(\.dismiss) private var dismiss

    /// Paper gradient confined to the top 40% of the viewport. The
    /// remaining 60% is solid `#F0E3C9` so the bottom of the page
    /// doesn't fade into nothing — premium app pages keep their
    /// surface coherent edge-to-edge.
    private var paperGradient: LinearGradient {
        LinearGradient(
            stops: [
                .init(color: Color(red: 0xFA/255, green: 0xF2/255, blue: 0xDF/255), location: 0.0),
                .init(color: Color(red: 0xF0/255, green: 0xE3/255, blue: 0xC9/255), location: 0.40),
                .init(color: Color(red: 0xF0/255, green: 0xE3/255, blue: 0xC9/255), location: 1.0),
            ],
            startPoint: .top,
            endPoint:   .bottom
        )
    }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            paperGradient.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {

                    Spacer().frame(height: 48)

                    // Hero — brand mark + italic wordmark + tagline,
                    // centered. The mark sits inside a tighter warm
                    // halo (12pt blur, was 20pt) so the warmth registers
                    // visibly rather than dispersing into the page.
                    ZStack {
                        RadialGradient(
                            colors: [Color.brandWarmGlow.opacity(0.32), .clear],
                            center: .center,
                            startRadius: 10,
                            endRadius: 130
                        )
                        .frame(width: 280, height: 280)
                        .blur(radius: 12)
                        .accessibilityHidden(true)   // decorative

                        VStack(spacing: 14) {
                            BrandMark(size: 72, breathing: false)
                                .accessibilityHidden(true)

                            Text("bestill")
                                .font(.brandDisplay(size: 44))
                                .foregroundStyle(Color.brandLink)
                                .accessibilityLabel("bestill")
                                .accessibilityAddTraits(.isHeader)

                            Text("A quiet place each day.")
                                .font(.brandBody(size: 16))
                                .italic()
                                .foregroundStyle(Color.brandInk.opacity(0.62))
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.bottom, 8)

                    // Rule + dot + rule — the brand's signature divider.
                    BrandRuleDotRule()
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .accessibilityHidden(true)

                    // Section: What it is
                    sectionHeading("What it is")

                    paragraph(
                        "bestill is a Christian devotional app built around radical quiet. Three times a day, it gives you a verse from Scripture, an affirmation in your voice, a quote from a Christian author — joined by a prayer."
                    )

                    // Section: The name
                    sectionHeading("The name")
                        .padding(.top, 6)

                    paragraph(
                        "The name comes from Psalm 46:10 — \u{201C}Be still, and know that I am God.\u{201D} The Hebrew word translated \u{201C}be still\u{201D} is רָפָה (raphah). It doesn't mean silent. It means to loosen, to let go, to release your grip."
                    )

                    // Section: What it is not
                    sectionHeading("What it is not")
                        .padding(.top, 6)

                    paragraph(
                        "It isn't a feed. It isn't a streak game pretending to be devotional. It has no advertising, no engagement metrics on display, no algorithmic feed. The team behind it doesn't think your prayer life should look like TikTok."
                    )

                    BrandHairline(width: 32, color: .brandInk, opacity: 0.20)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .accessibilityHidden(true)

                    // Pull quote — italic Cormorant in dark ink at 0.78
                    Text("\u{201C}The app is not a performance of stillness. It is a small doorway into it.\u{201D}")
                        .font(.brandDisplay(size: 18))
                        .foregroundStyle(Color.brandInk.opacity(0.78))
                        .multilineTextAlignment(.center)
                        .lineSpacing(3)

                    BrandEyebrow(text: "bestill · founding principle",
                                 color: .brandInk.opacity(0.55))
                        .padding(.horizontal, 30)
                        .padding(.top, 4)

                    Spacer().frame(height: 80)
                }
                .padding(.horizontal, 28)
            }

            // Cream-on-cream close chip per `.about-sheet .library-close`
            Button {
                onboardingSelectionTick()
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Color.brandInk.opacity(0.65))
                    .frame(width: 44, height: 44)
                    .background(
                        Circle().fill(Color(red: 0xFD/255, green: 0xFB/255, blue: 0xF5/255))
                    )
                    .overlay(
                        Circle().strokeBorder(Color.brandInk.opacity(0.06), lineWidth: 0.5)
                    )
                    .shadow(color: .black.opacity(0.08), radius: 8, y: 2)
            }
            .accessibilityLabel("Close about")
            .padding(.top, 12)
            .padding(.trailing, 16)
        }
    }

    /// Italic Cormorant heading between paragraphs — gives the page
    /// a rhythm of three movements rather than reading as one wall
    /// of text. Marked as a heading so VoiceOver users can navigate
    /// section-by-section.
    private func sectionHeading(_ text: String) -> some View {
        Text(text)
            .font(.brandDisplay(size: 20))
            .foregroundStyle(Color.brandInk.opacity(0.85))
            .accessibilityAddTraits(.isHeader)
    }

    /// Body paragraph — italic Cormorant 16pt in dark ink on paper.
    private func paragraph(_ text: String) -> some View {
        Text(text)
            .font(.brandBody(size: 16))
            .italic()
            .foregroundStyle(Color.brandInk.opacity(0.82))
            .lineSpacing(5)
            .fixedSize(horizontal: false, vertical: true)
    }
}

#Preview {
    AboutSheetView()
}
