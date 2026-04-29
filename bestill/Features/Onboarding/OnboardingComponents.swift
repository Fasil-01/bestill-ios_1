//
//  OnboardingComponents.swift
//  bestill
//
//  Shared design vocabulary for the 36-step onboarding. Everything in
//  this file is a building block — no behavior, no state ownership.
//  Slides compose these primitives and the flow controller (in
//  OnboardingFlow.swift) sequences them.
//
//  Public API contract (slides depend on these names + signatures):
//    - OnboardingHeader, OnboardingFooter, OnboardingProgressBar
//    - OnboardingTitle, OnboardingSubtitle, emphasizedText(_:)
//    - RadioCard, RadioCardTitleDescriptor, RadioCardLine
//    - PillChip
//    - MirrorGlyph (.one / .two / .three) + MirrorGlyph.view
//    - PointerDot (deprecated, retained for compat)
//    - OnboardingSlideContainer
//

import SwiftUI
import UIKit

// MARK: ════════════════════════════════════════════════════════════════
//  Selection-tick haptic
//
//  Premium apps fire a soft selection-tick on every interactive
//  element so the device feels alive in the user's hand. Defining one
//  helper here means every onboarding tap goes through the same
//  haptic vocabulary — RadioCard, PillChip, ThemeTile, the Continue
//  capsule, and the Skip label all call this.
// ══════════════════════════════════════════════════════════════════════

@MainActor
@inline(__always)
func onboardingSelectionTick() {
    let gen = UISelectionFeedbackGenerator()
    gen.prepare()
    gen.selectionChanged()
}

// MARK: ════════════════════════════════════════════════════════════════
//  Shared tokens
//  A handful of named constants the primitives reach for. Hoisting them
//  here means a typo can be fixed in one place rather than thirty-six.
// ══════════════════════════════════════════════════════════════════════

private enum OnboardingMetrics {
    static let backChipSize: CGFloat        = 36
    static let progressBarHeight: CGFloat   = 2
    static let footerCTACorner: CGFloat     = 999    // capsule
    static let radioRingDiameter: CGFloat   = 18
    static let radioFillDiameter: CGFloat   = 8
    static let radioLineWidth: CGFloat      = 1.25
    static let radioRowVPadding: CGFloat    = 16
    static let radioRowCorner: CGFloat      = 12
    static let radioRowSelectionLine: CGFloat = 1
    static let pillCorner: CGFloat          = 999    // capsule
}

private enum OnboardingPalette {
    /// The dark-glass fill used by the back chip, the CTA, and any other
    /// "sits on the plum atmosphere" surface.
    static let glassFill = Color(red: 0x18/255, green: 0x16/255, blue: 0x1A/255)

    /// Border opacities for the radio ring + row.
    static let ringActive   = Color.brandCoral
    static let ringResting  = Color.brandCream.opacity(0.32)

    /// Pill chip surface colors.
    static let pillFillResting   = Color.brandCream.opacity(0.05)
    static let pillFillActive    = Color.brandCoral.opacity(0.14)
    static let pillBorderResting = Color.brandCream.opacity(0.18)
    static let pillBorderActive  = Color.brandCoral.opacity(0.65)
}

private enum OnboardingTiming {
    static let radioToggle: Animation = .easeInOut(duration: 0.22)
    static let pillToggle:  Animation = .easeInOut(duration: 0.18)
    static let progressFill: Animation = .easeOut(duration: 0.5)
    static let hintCrossfade: Animation = .easeInOut(duration: 0.3)
}

// MARK: ════════════════════════════════════════════════════════════════
//  Slide chrome — header (back + skip)
// ══════════════════════════════════════════════════════════════════════

/// Persistent top chrome. A back chevron on the left when the user can
/// retreat, an italic-mono "SKIP" label on the right when the slide is
/// optional. When the back affordance is suppressed, an empty spacer of
/// the same size keeps the optical center stable.
struct OnboardingHeader: View {
    var canGoBack: Bool = true
    var canSkip: Bool   = true

    /// Optional step + total — when both are non-nil, a tiny mono-caps
    /// counter ("STEP 14 · OF 34") sits centred in the header so the
    /// user can see how far they've come without losing the brand's
    /// hairline-progress restraint. Centred via ZStack so it never
    /// fights with back/skip on the edges.
    var step: Int? = nil
    var totalSteps: Int? = nil

    var onBack: () -> Void = {}
    var onSkip: () -> Void = {}

    var body: some View {
        ZStack {
            stepCounter
            HStack {
                backAffordance
                Spacer()
                if canSkip {
                    Button(action: {
                        onboardingSelectionTick()
                        onSkip()
                    }) { skipLabel }
                }
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 12)
    }

    /// Centred step counter. Uses brandAccent at 0.45 + 9pt mono caps
    /// + label-tracking so it reads as quiet structural information,
    /// not a competing focal point.
    @ViewBuilder
    private var stepCounter: some View {
        if let step, let totalSteps {
            Text("STEP \(step) · OF \(totalSteps)")
                .font(.brandKicker(size: 9))
                .tracking(BrandTracking.label)
                .foregroundStyle(Color.brandAccent.opacity(0.45))
                .accessibilityLabel("Step \(step) of \(totalSteps)")
        }
    }

    @ViewBuilder
    private var backAffordance: some View {
        if canGoBack {
            Button(action: {
                onboardingSelectionTick()
                onBack()
            }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 15, weight: .regular))
                    .foregroundStyle(Color.brandCream)
                    .frame(width: OnboardingMetrics.backChipSize,
                           height: OnboardingMetrics.backChipSize)
                    .background(
                        Circle().fill(OnboardingPalette.glassFill.opacity(0.45))
                    )
                    .overlay(
                        Circle().strokeBorder(
                            Color.white.opacity(0.14),
                            lineWidth: 1
                        )
                    )
            }
        } else {
            // Reserve the same footprint so the SKIP label keeps its place.
            Color.clear.frame(width: OnboardingMetrics.backChipSize,
                              height: OnboardingMetrics.backChipSize)
        }
    }

    private var skipLabel: some View {
        Text("SKIP")
            .font(.brandKicker(size: 11))
            .tracking(BrandTracking.label)
            .foregroundStyle(Color.brandAccent.opacity(0.95))
    }
}

// MARK: ════════════════════════════════════════════════════════════════
//  Slide chrome — footer (hint + CTA)
// ══════════════════════════════════════════════════════════════════════

/// The dock at the bottom: an italic "before you've answered / once
/// you have" hint above a dark-glass capsule CTA. The hint text
/// crossfades when `hasSelection` flips so the room subtly acknowledges
/// the user's choice without celebrating.
struct OnboardingFooter: View {
    var hintBefore: String   = ""
    var hintAfter:  String   = "tap to continue"
    var hasSelection: Bool   = true
    var ctaLabel: String     = "Continue"
    var ctaEnabled: Bool     = true
    var onContinue: () -> Void

    var body: some View {
        VStack(spacing: 18) {
            hintRow
            ctaRow
        }
        .padding(.bottom, 24)
    }

    @ViewBuilder
    private var hintRow: some View {
        if !hintBefore.isEmpty || hasSelection {
            Text(hasSelection ? hintAfter : hintBefore)
                .font(.brandBody(size: 13))
                .italic()
                .foregroundStyle(Color.brandAccent.opacity(0.85))
                .frame(maxWidth: .infinity)
                .animation(OnboardingTiming.hintCrossfade, value: hasSelection)
        }
    }

    private var ctaRow: some View {
        HStack {
            Spacer()
            Button(action: {
                onboardingSelectionTick()
                onContinue()
            }) {
                HStack(spacing: 10) {
                    Text(ctaLabel)
                        .font(.brandDisplay(size: 18))
                    Image(systemName: "arrow.right")
                        .font(.system(size: 14, weight: .light))
                }
                .foregroundStyle(
                    ctaEnabled ? Color.brandCream : Color.brandCream.opacity(0.35)
                )
                .padding(.horizontal, 30)
                .padding(.vertical, 14)
                .background(
                    Capsule().fill(
                        OnboardingPalette.glassFill.opacity(ctaEnabled ? 0.48 : 0.20)
                    )
                )
                .overlay(
                    Capsule().strokeBorder(
                        Color.brandWarmGlow.opacity(ctaEnabled ? 0.45 : 0),
                        lineWidth: 1
                    )
                )
                .shadow(
                    color: Color.brandWarmGlow.opacity(ctaEnabled ? 0.22 : 0),
                    radius: 14
                )
            }
            .disabled(!ctaEnabled)
        }
        .padding(.horizontal, 24)
    }
}

// MARK: ════════════════════════════════════════════════════════════════
//  Progress bar
// ══════════════════════════════════════════════════════════════════════

/// A 2pt capsule track with a warm-glow→tan fill. The bar is paired to
/// the mood slider's gradient on purpose — the brand wants one progress
/// language across the whole app.
struct OnboardingProgressBar: View {
    let step: Int
    let total: Int

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.brandCream.opacity(0.10))
                Capsule()
                    .fill(Color.brandSliderGradient)
                    .frame(width: geo.size.width * CGFloat(step) / CGFloat(total))
            }
        }
        .frame(height: OnboardingMetrics.progressBarHeight)
        .padding(.horizontal, 8)
        .padding(.top, 6)
        .animation(OnboardingTiming.progressFill, value: step)
    }
}

// MARK: ════════════════════════════════════════════════════════════════
//  Typography — title / subtitle / emphasis parser
// ══════════════════════════════════════════════════════════════════════

/// Italic Cormorant title. Words wrapped in `*asterisks*` render in the
/// coral accent so emphasis composes inline with the regular run.
struct OnboardingTitle: View {
    let text: String
    var size: CGFloat = 30

    var body: some View {
        emphasizedText(text,
                       baseColor: Color.brandCream,
                       emphasisColor: Color.brandCoral)
            .font(.brandDisplay(size: size))
            .multilineTextAlignment(.center)
            .lineSpacing(4)
            .padding(.horizontal, 30)
    }
}

/// Italic-light caption sitting under a title.
struct OnboardingSubtitle: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.brandBody(size: 16))
            .italic()
            .foregroundStyle(Color.brandCream.opacity(0.7))
            .multilineTextAlignment(.center)
            .lineSpacing(3)
            .padding(.horizontal, 36)
    }
}

/// Walk a `*emphasis*`-marked string and weave a single concatenated
/// `Text` value where the odd-indexed segments adopt the emphasis style.
/// Lives at file scope because slides occasionally need to compose their
/// own runs with bespoke colors (e.g. a personalized name in coral).
func emphasizedText(
    _ text: String,
    baseColor: Color,
    emphasisColor: Color
) -> Text {
    let segments = text.split(separator: "*", omittingEmptySubsequences: false)
    return segments.enumerated().reduce(Text("")) { acc, pair in
        let (i, raw) = pair
        let chunk = Text(String(raw))
        if i.isMultiple(of: 2) {
            return acc + chunk.foregroundColor(baseColor)
        } else {
            return acc + chunk.foregroundColor(emphasisColor).italic()
        }
    }
}

// MARK: ════════════════════════════════════════════════════════════════
//  Radio card — single-choice rows for age, Q1/Q2/Q3, denomination,
//  notify, etc.
// ══════════════════════════════════════════════════════════════════════

/// The shared chrome behind every radio row. The label ViewBuilder lets
/// callers slot in either a single line or a title+descriptor pair. The
/// selection underline appears with a plain opacity transition so the
/// state change reads as a settling, not a flourish.
struct RadioCard<Label: View>: View {
    let isSelected: Bool
    let onTap: () -> Void
    @ViewBuilder let label: () -> Label

    var body: some View {
        Button(action: {
            onboardingSelectionTick()
            onTap()
        }) {
            HStack(spacing: 16) {
                radioDot
                    .padding(.leading, 18)
                    .padding(.trailing, 14)

                label()
                    .frame(maxWidth: .infinity, alignment: .leading)

                Spacer().frame(width: 20)
            }
            .padding(.vertical, OnboardingMetrics.radioRowVPadding)
            .background(rowBackground)
            .overlay(alignment: .bottom) { selectionUnderline }
        }
        .buttonStyle(.plain)
        .animation(OnboardingTiming.radioToggle, value: isSelected)
    }

    private var radioDot: some View {
        ZStack {
            Circle()
                .strokeBorder(
                    isSelected ? OnboardingPalette.ringActive : OnboardingPalette.ringResting,
                    lineWidth: OnboardingMetrics.radioLineWidth
                )
                .frame(
                    width: OnboardingMetrics.radioRingDiameter,
                    height: OnboardingMetrics.radioRingDiameter
                )
            if isSelected {
                Circle()
                    .fill(Color.brandCoral)
                    .frame(
                        width: OnboardingMetrics.radioFillDiameter,
                        height: OnboardingMetrics.radioFillDiameter
                    )
                    .shadow(color: Color.brandCoral.opacity(0.5), radius: 6)
            }
        }
    }

    private var rowBackground: some View {
        RoundedRectangle(cornerRadius: OnboardingMetrics.radioRowCorner)
            .fill(isSelected ? Color.brandCoral.opacity(0.10) : Color.clear)
    }

    @ViewBuilder
    private var selectionUnderline: some View {
        if isSelected {
            Rectangle()
                .fill(Color.brandCoral.opacity(0.35))
                .frame(height: OnboardingMetrics.radioRowSelectionLine)
                .padding(.horizontal, 50)
                .transition(.opacity)
        }
    }
}

/// Bold-italic title + lighter italic descriptor — the layout used by
/// the three Q&A slides.
struct RadioCardTitleDescriptor: View {
    let title: String
    let descriptor: String
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        RadioCard(isSelected: isSelected, onTap: onTap) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.brandDisplaySemibold(size: 19))
                    .foregroundStyle(isSelected ? Color.brandCoral : Color.brandCream)
                Text(descriptor)
                    .font(.brandBody(size: 14))
                    .italic()
                    .foregroundStyle(Color.brandAccent.opacity(0.95))
            }
        }
    }
}

/// Single italic line + optional trailing kicker — used by the age,
/// denomination, and notification slides.
struct RadioCardLine: View {
    let text: String
    let trailing: String?
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        RadioCard(isSelected: isSelected, onTap: onTap) {
            HStack {
                Text(text)
                    .font(.brandDisplay(size: 18))
                    .foregroundStyle(isSelected ? Color.brandCoral : Color.brandCream)
                Spacer()
                if let trailing {
                    Text(trailing)
                        .font(.brandKicker(size: 11))
                        .tracking(BrandTracking.label)
                        .foregroundStyle(Color.brandAccent.opacity(0.95))
                }
            }
        }
    }
}

// MARK: ════════════════════════════════════════════════════════════════
//  Pill chip — multi-select for the heart slide
// ══════════════════════════════════════════════════════════════════════

/// Italic Cormorant pill on a hairline border. Coral wash + soft halo
/// when active. The font weight stays the same in both states so toggling
/// reads as a tinted swap rather than a typographic event.
struct PillChip: View {
    let label: String
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: {
            onboardingSelectionTick()
            onTap()
        }) {
            Text(label)
                .font(.brandBody(size: 15.5))
                .italic()
                .foregroundStyle(isSelected ? Color.brandCream : Color.brandCream.opacity(0.74))
                .padding(.horizontal, 20)
                .padding(.vertical, 11)
                .background(
                    Capsule().fill(
                        isSelected ? OnboardingPalette.pillFillActive : OnboardingPalette.pillFillResting
                    )
                )
                .overlay(
                    Capsule().strokeBorder(
                        isSelected ? OnboardingPalette.pillBorderActive : OnboardingPalette.pillBorderResting,
                        lineWidth: 0.5
                    )
                )
                .shadow(color: Color.brandCoral.opacity(isSelected ? 0.18 : 0), radius: 8)
        }
        .buttonStyle(.plain)
        .animation(OnboardingTiming.pillToggle, value: isSelected)
    }
}

// MARK: ════════════════════════════════════════════════════════════════
//  Mirror glyph — the dot-language that links slides 10 / 12 / 14
// ══════════════════════════════════════════════════════════════════════

/// Each mirror beat carries a small dot diagram that complicates as the
/// dialogue unfolds: a single point becomes two-in-conversation, then a
/// triangle of three voices. The shape changes; the dot vocabulary stays.
enum MirrorGlyph {
    case one, two, three
}

extension MirrorGlyph {
    @ViewBuilder
    var view: some View {
        switch self {
        case .one:   MirrorGlyphOne()
        case .two:   MirrorGlyphTwo()
        case .three: MirrorGlyphThree()
        }
    }
}

/// A single coral pinpoint, halo'd. Used on the first mirror.
private struct MirrorGlyphOne: View {
    var body: some View {
        coralDot
            .frame(height: 12)
    }

    fileprivate var coralDot: some View {
        Circle()
            .fill(Color.brandCoral)
            .frame(width: 6, height: 6)
            .shadow(color: Color.brandCoral.opacity(0.5), radius: 6)
    }
}

/// Dot — hairline — dot. Two voices in conversation, used on mirror two.
private struct MirrorGlyphTwo: View {
    var body: some View {
        HStack(spacing: 0) {
            dot
            Rectangle()
                .fill(Color.brandCoral.opacity(0.45))
                .frame(width: 16, height: 1)
                .padding(.horizontal, 6)
            dot
        }
        .frame(height: 12)
    }

    private var dot: some View {
        Circle()
            .fill(Color.brandCoral)
            .frame(width: 6, height: 6)
            .shadow(color: Color.brandCoral.opacity(0.5), radius: 6)
    }
}

/// Top dot above two bottom dots — a triangular formation. The third
/// mirror's monumental dialogue glyph.
private struct MirrorGlyphThree: View {
    var body: some View {
        VStack(spacing: 6) {
            dot
            HStack(spacing: 14) {
                dot
                dot
            }
        }
        .frame(height: 22)
    }

    private var dot: some View {
        Circle()
            .fill(Color.brandCoral)
            .frame(width: 6, height: 6)
            .shadow(color: Color.brandCoral.opacity(0.5), radius: 6)
    }
}

// MARK: ════════════════════════════════════════════════════════════════
//  Pointer dot — legacy
// ══════════════════════════════════════════════════════════════════════

/// A breathing coral pinpoint left over from an earlier prototype. New
/// slides should not use it — radio rings carry the affordance now.
struct PointerDot: View {
    @State private var phase: CGFloat = 0

    var body: some View {
        Circle()
            .fill(Color.brandCoral)
            .frame(width: 8, height: 8)
            .shadow(color: Color.brandCoral.opacity(0.65), radius: 6)
            .scaleEffect(1 + phase * 0.3)
            .opacity(0.8 + phase * 0.2)
            .onAppear {
                withAnimation(.easeInOut(duration: 1.1).repeatForever(autoreverses: true)) {
                    phase = 1
                }
            }
    }
}

// MARK: ════════════════════════════════════════════════════════════════
//  Slide container — progress bar + header + content + footer
// ══════════════════════════════════════════════════════════════════════

/// The standard four-row layout most slides inherit. Slide 1 (welcome),
/// 7 (Hebrew bombshell), 31 (snapshot), and 36 (paywall) opt out and
/// render bespoke layouts.
struct OnboardingSlideContainer<Content: View>: View {
    var step: Int
    var totalSteps: Int = 34
    var canGoBack: Bool = true
    var canSkip: Bool   = false
    var hintBefore: String = ""
    var hintAfter: String  = "tap to continue"
    var hasSelection: Bool = true
    var ctaLabel: String   = "Continue"
    var ctaEnabled: Bool   = true
    var onBack: () -> Void
    var onSkip: () -> Void = {}
    var onContinue: () -> Void
    @ViewBuilder var content: () -> Content

    var body: some View {
        VStack(spacing: 0) {
            OnboardingProgressBar(step: step, total: totalSteps)
                .padding(.horizontal, 16)

            OnboardingHeader(
                canGoBack:  canGoBack,
                canSkip:    canSkip,
                step:       step,
                totalSteps: totalSteps,
                onBack:     onBack,
                onSkip:     onSkip
            )

            content()
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            OnboardingFooter(
                hintBefore: hintBefore,
                hintAfter:  hintAfter,
                hasSelection: hasSelection,
                ctaLabel:   ctaLabel,
                ctaEnabled: ctaEnabled,
                onContinue: onContinue
            )
        }
    }
}
