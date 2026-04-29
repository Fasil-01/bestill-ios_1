//
//  Font+Brand.swift
//  bestill
//
//  The bestill type system uses three families:
//
//    • Cormorant Garamond — display serif, italic-first; the editorial voice
//    • IBM Plex Mono     — monospaced caps for kickers, bylines, timers
//    • Frank Ruhl Libre  — Hebrew display, used on the Word card
//
//  All three ship as `.ttf` in `Resources/`. They must also be declared
//  in `Info.plist` under `UIAppFonts` for SwiftUI to find them.
//
//  Until the .ttf files are added to the Xcode target, this file falls
//  back gracefully to system fonts so the project still builds.
//
//  Dynamic Type
//  ────────────
//  Every brand font binds to a `Font.TextStyle` via `relativeTo:` so
//  the user's accessibility text-size preference scales the brand
//  voice the same way it scales system fonts. We pick the text style
//  by intent, not by raw point size:
//
//    • brandDisplay   ≥ 30pt → relative to .largeTitle (less aggressive
//                              scaling to keep ceremonial type from
//                              dwarfing layouts at "Larger Accessibility
//                              Sizes")
//    • brandDisplay   < 30pt → relative to .body (full body scaling)
//    • brandDisplaySemibold   → same conditional as brandDisplay
//    • brandBody              → relative to .body (the default scaling
//                              the user expects on body text)
//    • brandKicker            → relative to .caption2 (mono caps;
//                              already small, scales gently)
//    • brandHebrew            → relative to .largeTitle (display
//                              element, kept conservative)
//

import SwiftUI

extension Font {

    // MARK: - Display (Cormorant Garamond)

    /// The editorial voice — italic serif, generous size, used everywhere
    /// the brand wants to "speak" rather than "label". Scales with the
    /// user's Dynamic Type preference relative to `.largeTitle` (sizes
    /// ≥ 30pt) or `.body` (smaller display sizes).
    static func brandDisplay(size: CGFloat, italic: Bool = true) -> Font {
        let name = italic ? "CormorantGaramond-MediumItalic" : "CormorantGaramond-Medium"
        let style: Font.TextStyle = size >= 30 ? .largeTitle : .body
        if UIFont(name: name, size: size) != nil {
            return .custom(name, size: size, relativeTo: style)
        }
        // Fallback: system serif italic. Visually similar enough to keep
        // the layout from collapsing while the .ttf is being added.
        return italic
            ? .system(size: size, weight: .medium, design: .serif).italic()
            : .system(size: size, weight: .medium, design: .serif)
    }

    /// A bold variant used sparingly for in-line emphasis (`<em>`).
    /// Defaults to italic; pass `italic: false` for the semibold roman
    /// variant — used by the reader's quote card per the prototype's
    /// `.quote-big` rule (font-weight 600, non-italic).
    static func brandDisplaySemibold(size: CGFloat, italic: Bool = true) -> Font {
        let name = italic ? "CormorantGaramond-SemiBoldItalic" : "CormorantGaramond-SemiBold"
        let style: Font.TextStyle = size >= 30 ? .largeTitle : .body
        if UIFont(name: name, size: size) != nil {
            return .custom(name, size: size, relativeTo: style)
        }
        let base = Font.system(size: size, weight: .semibold, design: .serif)
        return italic ? base.italic() : base
    }

    // MARK: - Body (Cormorant body weight)

    /// Body Cormorant, lighter weight than display. Used for affirmations,
    /// captions, and reflective sub-text. Defaults to italic (the brand's
    /// editorial voice); pass `italic: false` for roman body — used by the
    /// reader's `.reading-text` and `.word-story-big` paragraphs per the
    /// prototype, where italic is reserved for the verse / quote / word
    /// itself rather than the supporting prose.
    static func brandBody(size: CGFloat, italic: Bool = true) -> Font {
        let name = italic ? "CormorantGaramond-Italic" : "CormorantGaramond-Regular"
        if UIFont(name: name, size: size) != nil {
            return .custom(name, size: size, relativeTo: .body)
        }
        let base = Font.system(size: size, weight: .regular, design: .serif)
        return italic ? base.italic() : base
    }

    // MARK: - Kicker (IBM Plex Mono caps)

    /// The mono caps used for "— A QUIET PLACE EACH DAY —" eyebrows,
    /// timer readouts, and verse references. Always upper-cased and
    /// letter-spaced (apply via `.tracking()` at the call site). Scales
    /// gently with Dynamic Type via `.caption2` so the kickers don't
    /// outgrow surrounding display copy at large text settings.
    static func brandKicker(size: CGFloat) -> Font {
        let name = "IBMPlexMono-Regular"
        if UIFont(name: name, size: size) != nil {
            return .custom(name, size: size, relativeTo: .caption2)
        }
        return .system(size: size, weight: .regular, design: .monospaced)
    }

    // MARK: - Hebrew (Frank Ruhl Libre)

    /// The Hebrew display font used on the Word card. Right-to-left
    /// rendering is handled automatically by the system once the
    /// string is recognised as Hebrew. Scales relative to `.largeTitle`
    /// to keep proportions on accessibility text sizes.
    static func brandHebrew(size: CGFloat) -> Font {
        let name = "FrankRuhlLibre-Medium"
        if UIFont(name: name, size: size) != nil {
            return .custom(name, size: size, relativeTo: .largeTitle)
        }
        return .system(size: size, weight: .medium, design: .serif)
    }
}

// MARK: - Tracking constants

/// Letter-spacing values used by kicker text. Apply with `.tracking()`.
/// These mirror the CSS `letter-spacing` values from the prototype.
enum BrandTracking {
    /// 0.42em equivalent at 10pt — used for full-width eyebrows.
    static let eyebrow: CGFloat = 4.2
    /// 0.32em equivalent — used for verse references.
    static let reference: CGFloat = 3.2
    /// 0.20em equivalent — used inside small mono labels.
    static let label: CGFloat = 2.0
}
