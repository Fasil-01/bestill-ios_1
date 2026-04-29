//
//  ViewModifiers.swift
//  bestill
//
//  Reusable styling primitives. The brand has a few signature looks
//  that recur:
//    • the dark plum backdrop with sunrise glow
//    • the editorial eyebrow (mono caps + flanking hairlines)
//    • the warm-glow Pray pill
//    • the dark-glass circular icon button
//    • the 3-dot page indicator
//    • the moment selector strip
//    • the hairline divider
//

import SwiftUI

// MARK: ════════════════════════════════════════════════════════════════
//  BrandAnimation — the four duration buckets the app should animate at
//
//  Premium apps standardise their UI transition cadence so motion reads
//  as one orchestrated language across surfaces. Calm/Headspace/Linear
//  all sit between 180–250ms for routine UI transitions, with longer
//  durations reserved for entrance ceremonies and content reveal.
//
//  Pick a bucket per intent, not per "what feels right" at the call
//  site:
//
//    • .micro    (140ms easeOut)   — opacity flicks, focus underlines,
//                                   tiny state echoes
//    • .short    (200ms easeInOut) — toggles, taps, reveals, page-
//                                   advance arrow nudges
//    • .medium   (320ms easeInOut) — sheet enters, modal opens, larger
//                                   state changes that need to "settle"
//    • .long     (550ms ease)      — ceremonial arrivals (overlay
//                                   enters, mark introductions)
//
//  Spring counterparts (`.modal`, `.bouncy`) cover the cases where
//  bezier easing reads stiff — typically anything user-visible at
//  modal/scale.
// ══════════════════════════════════════════════════════════════════════

enum BrandAnimation {
    /// 140ms easeOut — fastest UI tier. Use for opacity flicks (CTA
    /// disable→enable), focus underlines, tiny state echoes that
    /// shouldn't read as "an animation" so much as a state hand-off.
    static let micro: Animation = .easeOut(duration: 0.14)

    /// 200ms easeInOut — the workhorse. Toggles, picker-row selection,
    /// disclosure expand/collapse, page-arrow nudges, toast in/out.
    /// 90% of routine UI transitions land here.
    static let short: Animation = .easeInOut(duration: 0.20)

    /// 320ms easeInOut — for state changes that need a beat to "land".
    /// Sheet contents shifting, larger reveals, content swaps that
    /// come with a transition (`.opacity.combined(with: .move)` etc).
    static let medium: Animation = .easeInOut(duration: 0.32)

    /// 550ms ease — ceremonial entrances. The streak overlay's
    /// arrival, the brand mark's first paint on a new surface, slide
    /// transitions that punctuate a section change.
    static let long: Animation = .easeInOut(duration: 0.55)

    /// Apple's modal-spring default. Use for any view that is *itself*
    /// presenting (a card popping in, a chip changing state, the
    /// commitment radio confirming). Reads as physical, not stylistic.
    static let modal: Animation = .spring(response: 0.55, dampingFraction: 0.78)

    /// A livelier spring for celebratory moments — Amen pill seal,
    /// streak number entrance, mood emoji confirmation. Slightly
    /// underdamped so it carries a small overshoot.
    static let bouncy: Animation = .spring(response: 0.40, dampingFraction: 0.65)
}

// MARK: - Brand backdrop

/// Full-bleed plum backdrop with a subtle sunrise glow at the top.
/// Used by the reader, the prayer overlay, and the streak screen.
struct BrandBackdrop: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(
                ZStack {
                    Color.brandPlumGradient
                    Color.brandSunriseGlow
                }
                .ignoresSafeArea()
            )
    }
}

extension View {
    /// Apply the dark plum backdrop with sunrise glow.
    func brandBackdrop() -> some View {
        modifier(BrandBackdrop())
    }
}

// MARK: - Eyebrow

/// The mono-caps editorial label. Hairline em-dashes flank the text.
/// Color defaults to `brandAccent` (the prototype's `--accent` token)
/// so it reads as a quiet brown rather than a bright orange.
struct BrandEyebrow: View {
    let text: String
    var color: Color = .brandAccent

    var body: some View {
        HStack(spacing: 10) {
            line
            Text(text.uppercased())
                .font(.brandKicker(size: 11))
                .tracking(BrandTracking.eyebrow)
                .padding(.trailing, 4) // optical balance for the trailing tracking
                .foregroundStyle(color)
            line
        }
        .frame(maxWidth: .infinity)
    }

    private var line: some View {
        Rectangle()
            .fill(color.opacity(0.55))
            .frame(width: 20, height: 1)
    }
}

// MARK: - Pray pill (warm-glow gradient — prototype signature)

/// The Pray pill: warm-glow gradient on cream→tan, fully rounded,
/// soft glow halo, dark plum text. Used as the primary CTA on the
/// reader and as the Amen button on the prayer overlay.
struct PrayPillButtonStyle: ButtonStyle {
    var label: String = "Pray"
    var fontSize: CGFloat = 18

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.brandDisplay(size: fontSize))
            .foregroundStyle(Color.brandPlumDeep.opacity(0.92))
            .padding(.horizontal, 36)
            .padding(.vertical, 15)
            .frame(minWidth: 110, minHeight: 52)
            .background(
                Capsule()
                    .fill(Color.brandPrayPillGradient)
            )
            .overlay(
                Capsule()
                    .strokeBorder(Color.white.opacity(0.35), lineWidth: 0.5)
            )
            .shadow(color: Color.brandWarmGlow.opacity(0.55), radius: 14, x: 0, y: 0)
            .shadow(color: .black.opacity(0.28), radius: 10, x: 0, y: 4)
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

// MARK: - Glass pill (the prototype's reader Pray button)

/// The dark-glass pill — the prototype's `.pray-btn` chrome. A small
/// `brandAccent` dot (with a faint glow) sits before the italic Cormorant
/// label. Used for the reader's Pray CTA where editorial calm matters
/// more than a celebratory CTA shout. The warm-glow `PrayPillButtonStyle`
/// is reserved for onboarding's primary CTAs (Begin, Continue,
/// Start for free) where the warm pop is appropriate.
struct GlassPillButtonStyle: ButtonStyle {
    var labelColor: Color = .brandCream
    var fontSize: CGFloat = 18
    var dotColor: Color = .brandAccent

    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 10) {
            Circle()
                .fill(dotColor.opacity(0.85))
                .frame(width: 4, height: 4)
                .shadow(color: dotColor.opacity(0.6), radius: 4)
            configuration.label
                .font(.brandDisplay(size: fontSize))
                .italic()
                .tracking(0.7) // matches prototype's letter-spacing 0.04em
                .foregroundStyle(labelColor)
        }
        .padding(.horizontal, 40)
        .padding(.vertical, 14)
        .background(
            Capsule()
                .fill(Color(red: 0x18/255, green: 0x16/255, blue: 0x1A/255).opacity(0.45))
                .background(.ultraThinMaterial, in: Capsule())
        )
        .overlay(
            Capsule()
                .strokeBorder(Color.white.opacity(0.16), lineWidth: 1)
        )
        // Inset highlight (top) + inset shadow (bottom) — mirrors the
        // prototype's two-stop inset box-shadow on `.pray-btn`.
        .overlay(
            Capsule()
                .stroke(Color.white.opacity(0.20), lineWidth: 0.5)
                .blur(radius: 0.5)
                .mask(
                    Capsule()
                        .fill(
                            LinearGradient(colors: [.white, .clear],
                                           startPoint: .top, endPoint: .center)
                        )
                )
        )
        .shadow(color: .black.opacity(0.30), radius: 16, x: 0, y: 4)
        .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
        .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

// MARK: - Journey CTA (the unified `.ob-cta` / `.amen-pill` silhouette)

/// The button silhouette every "advance" action in bestill shares:
/// onboarding's Continue/Begin and the reader's Amen pill on Station 4.
/// Same vocabulary, different placements — placement tells the user
/// the action's role (Continue points forward and out; Amen resolves
/// the journey).
///
/// Specs from the brief :
///   • background  rgba(34, 26, 34, 0.68) with backdrop blur(12) sat(140)
///   • border      0.5pt cream hairline at 12% alpha
///   • radius      18pt (NOT a full pill — that reads as a generic CTA)
///   • padding     16pt vertical · 22pt horizontal, min-height 60pt
///   • label       Cormorant italic 17pt in #F6EADD
///   • trailing →  Cormorant 22pt
///   • shadow      layered, soft-coral aura on press
///
/// Use via `.buttonStyle(JourneyCTAButtonStyle())`. The button's label
/// is whatever Text/HStack/etc the caller provides.
struct JourneyCTAButtonStyle: ButtonStyle {
    /// When true, the trailing arrow is omitted — used by the small
    /// number of CTAs that don't want the forward-arrow grammar.
    var showsArrow: Bool = true

    /// The minimum width of the pill. Amen wants 140pt; Continue
    /// generally wider. Defaults to 140pt.
    var minWidth: CGFloat = 140

    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 10) {
            configuration.label
                .font(.brandDisplay(size: 17))
                .foregroundStyle(Color.brandCream)
                .tracking(0.04) // ~0.002em at 17pt → barely there
            if showsArrow {
                Text("→")
                    .font(.brandBody(size: 22, italic: false))
                    .foregroundStyle(Color.brandCream)
                    .baselineOffset(-1) // optical centre with the italic label
                    .offset(x: configuration.isPressed ? 3 : 0)
                    .animation(.easeOut(duration: 0.25), value: configuration.isPressed)
            }
        }
        .padding(.horizontal, 22)
        .padding(.vertical, 16)
        .frame(minWidth: minWidth, minHeight: 60)
        .background(
            ZStack {
                // The dark plum-tinted glass — matches `.ob-cta` background
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Color(red: 0x22/255, green: 0x1A/255, blue: 0x22/255).opacity(0.68))
                    .background(
                        .ultraThinMaterial,
                        in: RoundedRectangle(cornerRadius: 18, style: .continuous)
                    )
            }
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(
                    configuration.isPressed
                        ? Color.brandCoral.opacity(0.25)
                        : Color.brandCream.opacity(0.12),
                    lineWidth: 0.5
                )
        )
        // Layered shadow — matches `.ob-cta` lift off the dark backdrop.
        .shadow(color: .black.opacity(0.30), radius: 1, x: 0, y: 1)
        .shadow(color: .black.opacity(0.35), radius: 22, x: 0, y: 8)
        // Pressed: a subtle coral aura bleeds in
        .shadow(
            color: configuration.isPressed
                ? Color.brandCoral.opacity(0.18)
                : .clear,
            radius: 20
        )
        .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
        .animation(.easeOut(duration: 0.22), value: configuration.isPressed)
    }
}

// MARK: - Glass circular icon button

/// The dark-glass circle used in the reader chrome (profile, premium,
/// share, heart). 44pt diameter by default; pass `large: true` for the
/// 52pt variant used on bottom action rows.
struct CircularGlassButton: View {
    let systemName: String
    var large: Bool = false
    var foreground: Color = .brandCream
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: large ? 20 : 17, weight: .regular))
                .foregroundStyle(foreground)
                .frame(width: large ? 52 : 44, height: large ? 52 : 44)
                .background(
                    Circle().fill(Color(red: 0x18/255, green: 0x16/255, blue: 0x1A/255).opacity(0.45))
                )
                .overlay(
                    Circle().strokeBorder(Color.white.opacity(0.14), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.18), radius: 6, x: 0, y: 2)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Page dot indicator (3-dot, 4pt circles)

/// Three small circles, 4pt diameter, 4pt gap. Active dot opaque,
/// inactive dots at 30% opacity. Mirrors the prototype's reader
/// page indicator above the verse/quote/word cards.
struct PageDots: View {
    let count: Int
    let active: Int
    var color: Color = .brandCream

    var body: some View {
        HStack(spacing: 5) {
            ForEach(0..<count, id: \.self) { i in
                // Active dot is a 16x4 pill; inactive dots are 4x4 circles.
                // Mirrors the prototype's `.pager-dot.active` rule.
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .fill(color.opacity(i == active ? 0.90 : 0.30))
                    .frame(width: i == active ? 16 : 4, height: 4)
            }
        }
        .animation(.easeInOut(duration: 0.22), value: active)
    }
}

// MARK: - Moment selector

/// Three subtle dot+label chips for morning/midday/evening. Tap to
/// preview a different moment without changing the system clock.
struct MomentSelector: View {
    @Binding var current: Moment
    var onPick: ((Moment) -> Void)? = nil

    var body: some View {
        HStack(spacing: 14) {
            ForEach(Moment.allCases, id: \.self) { m in
                Button {
                    current = m
                    onPick?(m)
                } label: {
                    HStack(spacing: 6) {
                        Circle()
                            .fill(m == current ? Color.brandWarmGlow : Color.brandCream.opacity(0.32))
                            .frame(width: 4, height: 4)
                            .shadow(color: m == current ? Color.brandWarmGlow.opacity(0.7) : .clear, radius: 4)
                        Text(m.label.lowercased())
                            .font(.brandKicker(size: 9))
                            .tracking(1.6)
                            .foregroundStyle(m == current ? Color.brandWarmGlow : Color.brandCream.opacity(0.45))
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .animation(.easeInOut(duration: 0.22), value: current)
    }
}

// MARK: - Hairline divider

/// A 1pt hairline. Defaults to the muted accent (`brandAccent`) so
/// it reads as quietly as the prototype's `--accent` rule.
struct BrandHairline: View {
    var width: CGFloat = 36
    var color: Color = .brandAccent
    var opacity: Double = 0.55

    var body: some View {
        Rectangle()
            .fill(color.opacity(opacity))
            .frame(width: width, height: 1)
    }
}

// MARK: - Rule + dot + rule (Word card / About sheet separator)

/// Two short rules flanking a single Warm Glow dot. The signature
/// separator under the transliteration on the Word card and inside
/// the About sheet's `raphah` block.
struct BrandRuleDotRule: View {
    var ruleWidth: CGFloat = 22
    var dotSize: CGFloat = 4
    var color: Color = .brandAccent

    var body: some View {
        HStack(spacing: 10) {
            Rectangle().fill(color.opacity(0.55)).frame(width: ruleWidth, height: 1)
            Circle()
                .fill(Color.brandWarmGlow)
                .frame(width: dotSize, height: dotSize)
                .shadow(color: Color.brandWarmGlow.opacity(0.5), radius: 4)
            Rectangle().fill(color.opacity(0.55)).frame(width: ruleWidth, height: 1)
        }
    }
}
