//
//  Color+Brand.swift
//  bestill
//
//  The brand palette, lifted from the prototype's CSS custom properties.
//  Plum-deep backdrops, Warm Glow accent (#E89A72), cream editorial copy.
//
//  Token roles (matching the redesign brief):
//    • brandCoral     = #E89A72  → THE warm-response colour. Drop-caps,
//                                  affirmation prelude, signature dot,
//                                  active states. Reserved for moments of
//                                  warmth in the journey — never chrome.
//    • brandWarmGlow  = #E89A72  → legacy alias for brandCoral; kept so
//                                  existing call-sites (Pray pill, save
//                                  heart, slider progress) keep building.
//    • brandAccent    = #8A7356  → muted brown for hairlines, eyebrow text,
//                                  micro UI strokes (CSS `--accent`)
//    • brandLink      = #C89470  → "Warm Glow" — mono-caps labels, hairlines,
//                                  secondary accents (the gilded tan used
//                                  inside Pray pill bottom stop).
//    • brandCream     = #F6EADD  → primary cream — display type, brand mark
//    • brandCreamWarm = #F8EDDE  → body text on dark surfaces (slightly
//                                  warmer than Cream — reads candle-lit).
//    • brandCreamSoft = #FDF2DA  → softer cream variant (legacy onboarding)
//    • brandPlumDeep  = #1A1218  → deepest backdrop
//    • brandInk       = #2A1F1A  → secondary plum (gradient top stop)
//

import SwiftUI

extension Color {

    // MARK: - Core brand palette

    /// `#1A1218` — the deepest plum, used for the homescreen background.
    static let brandPlumDeep   = Color(red: 0x1A/255, green: 0x12/255, blue: 0x18/255)

    /// `#2A1F1A` — the secondary plum, used as ink for editorial copy
    /// and as the upper stop of the homescreen gradient.
    static let brandInk        = Color(red: 0x2A/255, green: 0x1F/255, blue: 0x1A/255)

    /// `#E89A72` — the brand's signature Warm Glow. Primary accent
    /// everywhere: Pray pill gradient, save heart, slider progress,
    /// streak badges, micro-glows.
    static let brandWarmGlow   = Color(red: 0xE8/255, green: 0x9A/255, blue: 0x72/255)

    /// `#8A7356` — the muted brown CSS `--accent` token. Used for
    /// hairlines, eyebrow text, subtle dot accents.
    static let brandAccent     = Color(red: 0x8A/255, green: 0x73/255, blue: 0x56/255)

    /// `#C89470` — the secondary tan used inside Warm Glow gradients
    /// (typically the bottom stop of the Pray pill).
    static let brandLink       = Color(red: 0xC8/255, green: 0x94/255, blue: 0x70/255)

    /// `#FDF2DA` — softer cream, used for body text and editorial copy.
    static let brandCreamSoft  = Color(red: 0xFD/255, green: 0xF2/255, blue: 0xDA/255)

    /// `#F6EADD` — the standard cream, used for display type and the
    /// brand mark fill.
    static let brandCream      = Color(red: 0xF6/255, green: 0xEA/255, blue: 0xDD/255)

    /// `#F8EDDE` — Cream Warm. Slightly warmer than `brandCream`; used
    /// for body text on dark surfaces so the reader text reads
    /// "candle-lit" rather than "print-cold". The redesign brief's
    /// fourth typography colour token.
    static let brandCreamWarm  = Color(red: 0xF8/255, green: 0xED/255, blue: 0xDE/255)

    /// `#E89A72` — Coral. THE warm-response colour. Reserved for moments
    /// of warmth in the journey: drop-caps, the affirmation prelude,
    /// the signature flourish dot, milestone numerals, and active
    /// states. Don't use coral for chrome or default UI affordances.
    /// Same hex as `brandWarmGlow` — defined explicitly so call-sites
    /// can express *intent* via the token name.
    static let brandCoral      = Color(red: 0xE8/255, green: 0x9A/255, blue: 0x72/255)

    // MARK: - Gradients (reusable)

    /// The plum gradient used as the homescreen and reader backdrop.
    /// Matches the prototype's onboarding `linear-gradient(178deg, …)`.
    static var brandPlumGradient: LinearGradient {
        LinearGradient(
            stops: [
                .init(color: brandInk,        location: 0.00),
                .init(color: Color(red: 0x22/255, green: 0x18/255, blue: 0x12/255), location: 0.55),
                .init(color: Color(red: 0x1A/255, green: 0x14/255, blue: 0x10/255), location: 1.00),
            ],
            startPoint: UnitPoint(x: 0.5, y: 0.0),
            endPoint:   UnitPoint(x: 0.5, y: 1.0)
        )
    }

    /// A subtle warm-glow radial that hangs near the top of dark screens,
    /// suggesting sunrise without ever showing a sun. Brand signature.
    static var brandSunriseGlow: RadialGradient {
        RadialGradient(
            colors: [brandWarmGlow.opacity(0.075), .clear],
            center: UnitPoint(x: 0.5, y: 0.32),
            startRadius: 20,
            endRadius: 280
        )
    }

    // MARK: - Per-card reader gradients (Hush theme from prototype)

    /// Verse card backdrop — `linear-gradient(168deg, #3e2d32 0%, #1c1420 68%, #0d0a12 100%)`
    static var brandVerseGradient: LinearGradient {
        LinearGradient(
            stops: [
                .init(color: Color(red: 0x3E/255, green: 0x2D/255, blue: 0x32/255), location: 0.00),
                .init(color: Color(red: 0x1C/255, green: 0x14/255, blue: 0x20/255), location: 0.68),
                .init(color: Color(red: 0x0D/255, green: 0x0A/255, blue: 0x12/255), location: 1.00),
            ],
            startPoint: UnitPoint(x: 0.18, y: 0.0),
            endPoint:   UnitPoint(x: 0.82, y: 1.0)
        )
    }

    /// Quote card backdrop — `linear-gradient(168deg, #332836 0%, #1a1624 68%, #0c0915 100%)`
    static var brandQuoteGradient: LinearGradient {
        LinearGradient(
            stops: [
                .init(color: Color(red: 0x33/255, green: 0x28/255, blue: 0x36/255), location: 0.00),
                .init(color: Color(red: 0x1A/255, green: 0x16/255, blue: 0x24/255), location: 0.68),
                .init(color: Color(red: 0x0C/255, green: 0x09/255, blue: 0x15/255), location: 1.00),
            ],
            startPoint: UnitPoint(x: 0.18, y: 0.0),
            endPoint:   UnitPoint(x: 0.82, y: 1.0)
        )
    }

    /// Word card backdrop — `linear-gradient(168deg, #2e2533 0%, #15101d 68%, #0a0812 100%)`
    static var brandWordGradient: LinearGradient {
        LinearGradient(
            stops: [
                .init(color: Color(red: 0x2E/255, green: 0x25/255, blue: 0x33/255), location: 0.00),
                .init(color: Color(red: 0x15/255, green: 0x10/255, blue: 0x1D/255), location: 0.68),
                .init(color: Color(red: 0x0A/255, green: 0x08/255, blue: 0x12/255), location: 1.00),
            ],
            startPoint: UnitPoint(x: 0.18, y: 0.0),
            endPoint:   UnitPoint(x: 0.82, y: 1.0)
        )
    }

    /// The Pray pill warm-glow gradient — `linear-gradient(180deg, #f6eadd 0%, #c9a67c 100%)`.
    /// Top stop: cream `#F6EADD`. Bottom stop: gilded tan `#C9A67C`.
    static var brandPrayPillGradient: LinearGradient {
        LinearGradient(
            stops: [
                .init(color: brandCream,                                         location: 0.00),
                .init(color: Color(red: 0xC9/255, green: 0xA6/255, blue: 0x7C/255), location: 1.00),
            ],
            startPoint: .top,
            endPoint:   .bottom
        )
    }

    /// The mood slider progress — `linear-gradient(90deg, #E89A72 0%, #C89470 100%)`.
    static var brandSliderGradient: LinearGradient {
        LinearGradient(
            colors: [brandWarmGlow, brandLink],
            startPoint: .leading,
            endPoint:   .trailing
        )
    }

    // MARK: - Four-station journey atmosphere

    /// The reader's tall parallax atmosphere — a single gradient layer
    /// painted behind all four stations. Each station has its own
    /// "room": warm sunrise plum (verse) → dawn-after-dawn (affirmation)
    /// → cool indigo dusk (quote) → deep prayer-night ink (prayer).
    ///
    /// Mirrors the prototype's `.journey-atmosphere` rule (180deg
    /// gradient with eight stops). Drawn full-bleed behind the reader.
    static var brandJourneyAtmosphere: LinearGradient {
        LinearGradient(
            stops: [
                // Station 1 — warm sunrise plum
                .init(color: Color(red: 0x2A/255, green: 0x1F/255, blue: 0x1A/255), location: 0.00),
                .init(color: Color(red: 0x22/255, green: 0x18/255, blue: 0x12/255), location: 0.18),
                // Station 2 — dawn-after-dawn plum
                .init(color: Color(red: 0x1F/255, green: 0x18/255, blue: 0x20/255), location: 0.28),
                .init(color: Color(red: 0x1B/255, green: 0x14/255, blue: 0x22/255), location: 0.45),
                // Station 3 — cool indigo dusk
                .init(color: Color(red: 0x1A/255, green: 0x16/255, blue: 0x26/255), location: 0.55),
                .init(color: Color(red: 0x16/255, green: 0x12/255, blue: 0x22/255), location: 0.70),
                // Station 4 — deep prayer-night ink
                .init(color: Color(red: 0x12/255, green: 0x0E/255, blue: 0x1A/255), location: 0.80),
                .init(color: Color(red: 0x0A/255, green: 0x08/255, blue: 0x10/255), location: 1.00),
            ],
            startPoint: .top,
            endPoint:   .bottom
        )
    }
}
