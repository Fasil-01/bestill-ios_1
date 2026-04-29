//
//  ShareableCards.swift
//  bestill · Phase 2 · Share
//
//  Three off-screen 1080×1920 SwiftUI views, one per shareable journey
//  station. Rendered to PNG by `ShareImageService` and handed to the
//  iOS share sheet. Per the product brief these cards are content-only
//  — no bestill wordmark, no tagline, no app footer. Just the verse /
//  affirmation / quote on the brand surface, like a typeset page.
//
//  Each card mirrors the on-screen station's atmosphere (dark plum
//  gradient + sunrise halo for verse / affirmation, cream paper for
//  quote) so a screenshot and a generated card are visually adjacent.
//

import SwiftUI

/// 9:16 export size — Instagram / TikTok / Reels native.
private let kShareImageSize = CGSize(width: 1080, height: 1920)

// MARK: - Verse

/// Dark plum surface with sunrise glow. Verse in italic Cormorant
/// centered; reference in bracket-dashed mono caps below.
struct VerseShareCard: View {
    let verse: String
    let reference: String

    var body: some View {
        ZStack {
            // Plum gradient — top is the warm "ember" tone, bottom is
            // the deep ink; mirrors the reader's verse-station backdrop.
            LinearGradient(
                stops: [
                    .init(color: Color(red: 0x2A/255, green: 0x1F/255, blue: 0x1A/255), location: 0.0),
                    .init(color: Color(red: 0x1A/255, green: 0x12/255, blue: 0x18/255), location: 1.0),
                ],
                startPoint: .top, endPoint: .bottom
            )

            // Sunrise halo at the top — soft, off-center, wide.
            RadialGradient(
                colors: [
                    Color.brandWarmGlow.opacity(0.32),
                    Color.brandWarmGlow.opacity(0.10),
                    .clear
                ],
                center: UnitPoint(x: 0.50, y: 0.18),
                startRadius: 80,
                endRadius: 720
            )
            .blur(radius: 40)

            // Composition: anchor the verse block at ~58% down the
            // canvas so it sits clear of Stories' top status overlay
            // and well clear of the bottom "Send" controls (which
            // typically eat the lower 250px in the IG preview).
            VStack(spacing: 64) {
                Spacer().frame(height: kShareImageSize.height * 0.32)

                Text(verse)
                    .font(.brandDisplay(size: 86))
                    .foregroundStyle(Color.brandCream)
                    .multilineTextAlignment(.center)
                    .lineSpacing(16)
                    .padding(.horizontal, 110)
                    .fixedSize(horizontal: false, vertical: true)

                // Bracket-dashed reference, brandWarmGlow tinted.
                HStack(spacing: 22) {
                    Rectangle()
                        .fill(Color.brandWarmGlow.opacity(0.55))
                        .frame(width: 56, height: 1.4)
                    Text(reference)
                        .font(.brandKicker(size: 26))
                        .tracking(BrandTracking.label)
                        .foregroundStyle(Color.brandWarmGlow.opacity(0.92))
                    Rectangle()
                        .fill(Color.brandWarmGlow.opacity(0.55))
                        .frame(width: 56, height: 1.4)
                }

                Spacer()
            }
        }
        .frame(width: kShareImageSize.width, height: kShareImageSize.height)
    }
}

// MARK: - Affirmation

/// Plum surface with sunrise halo, italic affirmation centered with
/// the brand's signature rule-dot-rule flourish above it. Affirmations
/// are first-person ("I am held…") and the layout invites them to feel
/// like a personal vow — so the rule-dot-rule sits right on top.
struct AffirmationShareCard: View {
    let affirmation: String

    var body: some View {
        ZStack {
            LinearGradient(
                stops: [
                    .init(color: Color(red: 0x2A/255, green: 0x1F/255, blue: 0x1A/255), location: 0.0),
                    .init(color: Color(red: 0x18/255, green: 0x12/255, blue: 0x16/255), location: 1.0),
                ],
                startPoint: .top, endPoint: .bottom
            )

            // Tighter halo, lower in the frame so it cradles the text.
            RadialGradient(
                colors: [
                    Color.brandWarmGlow.opacity(0.30),
                    Color.brandWarmGlow.opacity(0.08),
                    .clear
                ],
                center: UnitPoint(x: 0.50, y: 0.50),
                startRadius: 60,
                endRadius: 580
            )
            .blur(radius: 35)

            VStack(spacing: 56) {
                Spacer().frame(height: kShareImageSize.height * 0.34)

                // Rule · dot · rule signature flourish.
                HStack(spacing: 18) {
                    Rectangle()
                        .fill(Color.brandWarmGlow.opacity(0.45))
                        .frame(width: 88, height: 1.2)
                    Circle()
                        .fill(Color.brandWarmGlow.opacity(0.78))
                        .frame(width: 6, height: 6)
                    Rectangle()
                        .fill(Color.brandWarmGlow.opacity(0.45))
                        .frame(width: 88, height: 1.2)
                }

                Text(affirmation)
                    .font(.brandBody(size: 76))
                    .italic()
                    .foregroundStyle(Color.brandCream.opacity(0.96))
                    .multilineTextAlignment(.center)
                    .lineSpacing(18)
                    .padding(.horizontal, 130)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer()
            }
        }
        .frame(width: kShareImageSize.width, height: kShareImageSize.height)
    }
}

// MARK: - Quote

/// Cream paper surface — the quote is the only station with a light
/// backdrop on the live journey, so the share card mirrors that.
/// Large opening curly-quote in dark plum, italic Cormorant body,
/// author + era below in mono caps.
struct QuoteShareCard: View {
    let text: String
    let author: String
    let era: String?

    var body: some View {
        ZStack {
            // Paper gradient — warm cream → soft cream.
            LinearGradient(
                stops: [
                    .init(color: Color(red: 0xFA/255, green: 0xF2/255, blue: 0xDF/255), location: 0.0),
                    .init(color: Color(red: 0xF0/255, green: 0xE3/255, blue: 0xC9/255), location: 1.0),
                ],
                startPoint: .top, endPoint: .bottom
            )

            // Composition: opening quote sits in the upper-third,
            // body + attribution centered vertically, leaving the
            // bottom 25% as breathing room for IG Stories' overlays.
            VStack(alignment: .leading, spacing: 60) {
                Spacer().frame(height: kShareImageSize.height * 0.18)

                // Oversized opening quote — decorative, bleeds slightly
                // off the leading edge to feel like a printed initial.
                Text("\u{201C}")
                    .font(.brandDisplay(size: 360))
                    .foregroundStyle(Color.brandInk.opacity(0.18))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.leading, 90)
                    .offset(y: 90)

                Text(text)
                    .font(.brandDisplay(size: 78))
                    .foregroundStyle(Color.brandInk.opacity(0.92))
                    .multilineTextAlignment(.leading)
                    .lineSpacing(16)
                    .padding(.horizontal, 110)
                    .fixedSize(horizontal: false, vertical: true)

                // Attribution — em-dash + author in semibold roman, era
                // in mono caps below.
                VStack(alignment: .leading, spacing: 14) {
                    HStack(spacing: 22) {
                        Rectangle()
                            .fill(Color.brandLink.opacity(0.55))
                            .frame(width: 52, height: 1.4)
                        Text(author)
                            .font(.brandDisplaySemibold(size: 36, italic: false))
                            .foregroundStyle(Color.brandLink)
                    }
                    if let era, !era.isEmpty {
                        Text(era.uppercased())
                            .font(.brandKicker(size: 20))
                            .tracking(BrandTracking.label)
                            .foregroundStyle(Color.brandInk.opacity(0.50))
                            .padding(.leading, 74)
                    }
                }
                .padding(.horizontal, 110)

                Spacer()
            }
        }
        .frame(width: kShareImageSize.width, height: kShareImageSize.height)
    }
}
