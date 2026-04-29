//
//  Slide25_26_BeforeWeContinue.swift
//  bestill · Onboarding · Slides 24–25 of 36
//
//  Two transition beats between the first-practice walkthrough and
//  the personalized summary that follows.
//
//    Slide 25 · A simple yes-or-skip check — does this rhythm feel
//               right? The CTA label changes to "Yes, this is right"
//               so the affirmation is the gesture itself.
//    Slide 26 · A 2.7-second "personalizing" beat. Three cycling
//               status lines, each held for 0.9s, with the CTA only
//               unlocking when the last line is on screen so the
//               user can't tap past the moment. Back is suppressed
//               here — it would let the user re-enter mid-cycle, and
//               that mode has no meaningful state.
//

import SwiftUI

// MARK: ════════════════════════════════════════════════════════════════
//  Slide 25 · Before we go on
// ══════════════════════════════════════════════════════════════════════

struct Slide25_BeforeWeContinue: View {
    var onBack: () -> Void
    var onNext: () -> Void
    var onSkip: () -> Void

    var body: some View {
        OnboardingSlideContainer(
            step: 23,
            canSkip: true,
            ctaLabel: "Yes, this is right",
            onBack: onBack,
            onSkip: onSkip,
            onContinue: onNext
        ) {
            VStack(spacing: 24) {
                Spacer()

                BrandEyebrow(text: "Before we go on")

                OnboardingTitle(
                    text: "Does this feel *right* to you?",
                    size: 30
                )

                rhythmCaption

                Spacer()
            }
        }
    }

    /// Two-line italic body: "Five minutes a moment — three moments a
    /// day. / Not a lot. Quietly faithful." Same muted-cream weight
    /// as the body copy on slide 8 so the visual rhythm of "soft
    /// transition slide" carries across.
    private var rhythmCaption: some View {
        Text("Five minutes a moment — three moments a day.\nNot a lot. Quietly faithful.")
            .font(.brandBody(size: 15))
            .italic()
            .foregroundStyle(Color.brandCream.opacity(0.7))
            .multilineTextAlignment(.center)
            .lineSpacing(3)
            .padding(.horizontal, 32)
            .padding(.top, 8)
    }
}

// MARK: ════════════════════════════════════════════════════════════════
//  Slide 26 · Personalizing
// ══════════════════════════════════════════════════════════════════════

/// A premium personalization ceremony. A ceremonial sigil drifts in
/// slow continuous rotation while a coral arc draws around it in
/// **nine** movements; three macro phase-dots light at acts 1/2/3
/// boundaries (phases 3, 6, 9) and start breathing; a luminous radial
/// backing pulses with the candle's breath behind the brand mark;
/// nine personalized status lines crossfade beneath, **each weaving
/// the user's actual answers into the copy**; haptics land in lockstep
/// with each phase; on completion three concentric halos pulse outward
/// in 200ms staggers, a soft aftershock haptic confirms the seal, and
/// a mono-caps summary line ("1000 VERSES · 1026 QUOTES · READY")
/// fades in.
///
/// Story arc, three acts × three phases each:
///
///   Act 1 · Reading you      (phases 1–3 · macro dot 1 lights at 3)
///       1. "Reading {name}'s answers…"
///       2. "Hearing what's heaviest…"
///       3. "Listening to your heart…"
///   Act 2 · Pairing authors  (phases 4–6 · macro dot 2 lights at 6)
///       4. "Choosing quotes from {denomination} authors…"
///       5. "Aligning your first theme — {firstCategory}…"
///       6. "Tuning the rhythm — morning, midday, evening…"
///   Act 3 · Sealing it       (phases 7–9 · macro dot 3 lights at 9)
///       7. "Walking with {commitment}…"
///       8. "Sealing your first prayer…"
///       9. "{name}, your practice is ready…"
///
/// Best-practice loader pillars in play:
///   • Continuous motion — 120s/rev sigil drift + 4.8s breath cycle
///     never let the system feel stalled.
///   • Layered atmosphere — luminous radial backing + double-shadow
///     halo on the arc.
///   • Personal copy — every line names something the user actually
///     told us; the practice is being built around them.
///   • Three-act narrative — 9 phases grouped into 3 macro acts via
///     the dot ring.
///   • Spring physics on phase advancement.
///   • Tactile harmony — selection ticks, medium impact + soft
///     aftershock, all `prepare()`'d.
///   • Closing flourish — three sequential halos + summary line.
///
/// Total runtime: ~14.2s of staged ceremony + ~1.4s halo settle ≈ 16s.
struct Slide26_Personalizing: View {
    @EnvironmentObject private var state: AppState

    /// Drives the closing summary line — pulls live verse + quote
    /// counts from the catalog so the numbers always reflect what's
    /// actually shipped, not a hardcoded value.
    @StateObject private var content = ContentService.shared

    /// When the system reports Reduce Motion enabled, the loader
    /// suppresses every continuous animation (sigil drift, luminous
    /// breath, dot heartbeat). The discrete tick events — phase
    /// advances, halo blooms, haptics — still fire so the ceremony
    /// still has structure; only the unprompted recurring motion is
    /// silenced.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var onBack: () -> Void
    var onNext: () -> Void

    /// 0 = anchor (mark alone, ring track only), 1…9 = phase index.
    /// `phase == 9` means "ready".
    @State private var phase: Int = 0

    /// Brief upward kindle on the brand mark on each tick. Toggled
    /// 0 → 1 → 0 around each haptic so the candle "wick brightens".
    @State private var markPulse: CGFloat = 0

    /// Drives the three concentric closing halos.
    @State private var celebrationPulse: CGFloat = 0

    /// Continuous slow rotation of the sigil system (120s per
    /// revolution). 16-second ceremony ≈ 48° rotation — noticeable
    /// but not disorienting.
    @State private var sigilRotation: Double = 0

    /// Continuous luminous-backing breath cycle (4.8s, autoreverses).
    @State private var luminousBreath: CGFloat = 0

    /// Guards `startCycling()` so a re-render doesn't double-schedule.
    @State private var hasStarted = false

    /// 1.7s per phase × 8 inter-phase pauses + 0.6s anchor + 1.4s
    /// halo settle ≈ 16s total runtime.
    private static let phaseInterval: UInt64 = 1_700_000_000   // 1.7s
    private static let initialDelay:  UInt64 =   600_000_000   // 0.6s

    /// Total phases. Drives `isReady` and `personalizedMessages.count`.
    private static let totalPhases = 9

    private var isReady: Bool {
        phase >= Self.totalPhases
    }

    /// The nine status lines, woven with the user's onboarding
    /// answers. Each lookup falls back to a brand-aligned generic
    /// if the user skipped that question — so a fully-skipped flow
    /// still reads as a coherent ceremony, just less specific.
    private var personalizedMessages: [String] {
        let onboarding = state.onboarding
        let name = onboarding.displayName
        return [
            "Reading \(name)'s answers…",
            "Hearing what's heaviest…",
            "Listening to your heart…",
            "Choosing quotes from \(denominationAuthorsPhrase(onboarding.denomination)) authors…",
            "Aligning your first theme — \(themePhrase(onboarding.firstCategory))…",
            "Tuning the rhythm — morning, midday, evening…",
            "Walking with \(commitmentPhrase(onboarding.commitment))…",
            "Sealing your first prayer…",
            "\(name), your practice is ready…",
        ]
    }

    /// Adjective form of the denomination — slots into "Choosing
    /// quotes from {…} authors" without rephrasing. Skip-state and
    /// "Other / just Christian" both fall back to "Christian" so
    /// the line stays grammatical for any user.
    private func denominationAuthorsPhrase(_ denom: Denomination?) -> String {
        switch denom {
        case .catholic:   return "Catholic"
        case .protestant: return "Protestant"
        case .orthodox:   return "Orthodox"
        case .other, .none: return "Christian"
        }
    }

    /// The capitalised category label, or a soft fallback when the
    /// user skipped the theme picker.
    private func themePhrase(_ category: ContentCategory?) -> String {
        category?.label ?? "your path forward"
    }

    /// Slots into "Walking with {…}". For each commitment level we
    /// lift the keyword so the line scans like a vow rather than a
    /// label. Skip-state defaults to "you, faithfully" so the line
    /// stays warm even with no commitment recorded.
    private func commitmentPhrase(_ commitment: Commitment?) -> String {
        switch commitment {
        case .extreme:  return "your extreme commitment"
        case .strong:   return "your strong commitment"
        case .moderate: return "your moderate commitment"
        case .trying:   return "you, just trying"
        case .none:     return "you, faithfully"
        }
    }

    var body: some View {
        OnboardingSlideContainer(
            step: 24,
            canGoBack: false,
            canSkip: false,
            hintAfter: isReady ? "your practice is ready" : "",
            hasSelection: isReady,
            ctaLabel: "See it",
            ctaEnabled: isReady,
            onBack: onBack,
            onContinue: onNext
        ) {
            VStack(spacing: 24) {
                Spacer()

                sigilStack
                    .padding(.bottom, 4)

                BrandEyebrow(text: "Personalizing")
                buildingTitle
                statusLine
                summaryLine

                Spacer()
            }
            .onAppear(perform: startCycling)
        }
    }

    // MARK: Sigil composition
    //
    // Back to front:
    //   1. Three concentric celebration halos (only visible after
    //      completion; their per-halo `.animation` delays stagger
    //      them outward).
    //   2. Luminous radial backing behind the mark, breathing.
    //   3. The sigil ring (track + arc + phase dots), continuously
    //      rotating in place.
    //   4. The brand mark with kindle pulses + halo growth.

    private var sigilStack: some View {
        ZStack {
            celebrationHalos
            luminousBacking
            PersonalizingSigil(phase: phase, isReady: isReady)
                .rotationEffect(.degrees(sigilRotation))
            kindlingMark
        }
        .frame(width: 140, height: 140)
    }

    // MARK: Brand mark + luminous backing

    /// The brand mark with a kindle pulse on each tick. Halo grows
    /// brighter as phases complete, peaking on the ninth tick — the
    /// candle is being lit from inside. Halo math normalises against
    /// `totalPhases` so the curve from "barely lit" → "fully lit"
    /// scales smoothly across all nine phases instead of saturating
    /// after the first three.
    private var kindlingMark: some View {
        let phaseProgress = Double(phase) / Double(Self.totalPhases)
        return BrandMark(size: 56, breathing: true)
            .scaleEffect(1 + markPulse * 0.05)
            .shadow(
                color: Color.brandCoral.opacity(
                    0.22 + phaseProgress * 0.50 + Double(luminousBreath) * 0.06
                ),
                radius: 16
            )
            .shadow(
                color: Color.brandWarmGlow.opacity(0.18 + phaseProgress * 0.34),
                radius: 30
            )
    }

    /// Soft radial gradient behind the mark that breathes (4.8s
    /// cycle). Adds atmospheric depth — the mark sits inside a
    /// halo of warmth, not on a flat plate. Blurred to keep the
    /// edge soft.
    private var luminousBacking: some View {
        Circle()
            .fill(
                RadialGradient(
                    colors: [
                        Color.brandCoral.opacity(0.16 + Double(luminousBreath) * 0.10),
                        Color.brandCoral.opacity(0.04),
                        Color.clear
                    ],
                    center: .center,
                    startRadius: 4,
                    endRadius: 70
                )
            )
            .frame(width: 130, height: 130)
            .blur(radius: 8)
            .allowsHitTesting(false)
    }

    // MARK: Closing halos
    //
    // Three concentric coral rings that scale outward and fade in
    // sequence on completion (0ms / 200ms / 400ms delays). Together
    // they read as a single closing breath that lingers after the
    // medium-impact haptic — the visual aftershock that mirrors the
    // soft aftershock haptic.

    private var celebrationHalos: some View {
        ZStack {
            ForEach(0..<3, id: \.self) { i in
                celebrationHalo(index: i)
            }
        }
    }

    private func celebrationHalo(index: Int) -> some View {
        let delay = Double(index) * 0.20
        return Circle()
            .stroke(
                Color.brandCoral.opacity(0.55 - Double(index) * 0.10),
                lineWidth: 1
            )
            .frame(width: 96, height: 96)
            .scaleEffect(1 + celebrationPulse * 0.95)
            .opacity(isReady ? Double(1 - celebrationPulse) : 0)
            .blur(radius: 1.5)
            .animation(.easeOut(duration: 1.1).delay(delay), value: celebrationPulse)
            .allowsHitTesting(false)
    }

    private var buildingTitle: some View {
        (
            Text("Building ")
                .foregroundColor(Color.brandCream)
            + Text("your")
                .foregroundColor(Color.brandCoral)
            + Text(" practice…")
                .foregroundColor(Color.brandCream)
        )
        .font(.brandDisplay(size: 28))
    }

    /// Status line below the title. Crossfades + slides up gently
    /// each phase. A faint reserved-space empty string holds the
    /// vertical layout stable before the first phase fires.
    private var statusLine: some View {
        Group {
            if phase > 0 {
                let messages = personalizedMessages
                let idx = min(phase - 1, messages.count - 1)
                Text(messages[idx])
                    .id(phase)                       // forces transition
                    .transition(
                        .opacity.combined(with: .move(edge: .bottom))
                    )
            } else {
                Text(" ")                            // reserves vertical space
            }
        }
        .font(.brandBody(size: 14))
        .italic()
        .foregroundStyle(Color.brandAccent.opacity(0.95))
        .padding(.top, 4)
    }

    /// Mono-caps catalog summary that fades in only when the
    /// ceremony resolves. Pulls live counts from `ContentService`
    /// so the numerals always reflect the actual ship catalog
    /// rather than a hardcoded value. Reserved-space empty Text
    /// keeps the layout stable before completion.
    private var summaryLine: some View {
        Group {
            if isReady {
                Text("\(content.verses.count) VERSES  ·  \(content.quotes.count) QUOTES  ·  READY")
                    .font(.brandKicker(size: 10))
                    .tracking(BrandTracking.label)
                    .foregroundStyle(Color.brandCoral.opacity(0.85))
                    .shadow(color: Color.brandCoral.opacity(0.45), radius: 6)
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
            } else {
                Text(" ")
                    .font(.brandKicker(size: 10))
            }
        }
        .padding(.top, 6)
    }

    // MARK: Phase choreography
    //
    // One Task drives the entire ceremony so the View body stays free
    // of timing state. Each phase fires a haptic, kicks the mark's
    // kindle pulse, and animates the sigil's `phase` forward. The
    // haptic + visual happen in the same MainActor run so they land
    // in lockstep.

    private func startCycling() {
        guard !hasStarted else { return }
        hasStarted = true

        // Continuous animations kick off immediately, regardless of
        // phase progression. They give the loader its "alive between
        // ticks" feel — the single biggest premium-loader pillar.
        startContinuousAnimations()

        Task {
            // Anchor beat — let the page settle before anything moves.
            try? await Task.sleep(nanoseconds: Self.initialDelay)
            await MainActor.run { fireAnchorHaptic() }

            for i in 1...Self.totalPhases {
                let isFinal = i == Self.totalPhases

                await MainActor.run {
                    fireTickHaptic(isFinal: isFinal)
                    advancePhase(to: i, isFinal: isFinal)
                    pulseMark()
                }

                // Pause between ticks, but not after the final one —
                // the celebration halos handle the closing breath.
                if !isFinal {
                    try? await Task.sleep(nanoseconds: Self.phaseInterval)
                }
            }

            // Soft aftershock haptic, 240ms after the medium impact.
            // Pairs with the second halo blooming outward — gives the
            // closing moment a two-beat resolution rather than a
            // single tap.
            try? await Task.sleep(nanoseconds: 240_000_000)
            await MainActor.run { fireAftershockHaptic() }
        }
    }

    /// Kick off the two `repeatForever` animations: a 120-second slow
    /// rotation of the entire sigil and a 4.8-second breath cycle on
    /// the luminous backing. Both run in the background regardless
    /// of phase progression, so the system feels alive even during
    /// the inter-phase pauses.
    ///
    /// Skipped entirely when Reduce Motion is on — the rotation and
    /// the breath are unprompted recurring motion, which is exactly
    /// what vestibular-sensitive users need silenced.
    private func startContinuousAnimations() {
        guard !reduceMotion else { return }
        withAnimation(.linear(duration: 120).repeatForever(autoreverses: false)) {
            sigilRotation = 360
        }
        withAnimation(.easeInOut(duration: 4.8).repeatForever(autoreverses: true)) {
            luminousBreath = 1
        }
    }

    // MARK: Haptics

    /// A barely-there soft impact when the ceremony begins — anchors
    /// the user's attention without announcing anything yet.
    private func fireAnchorHaptic() {
        let gen = UIImpactFeedbackGenerator(style: .soft)
        gen.prepare()
        gen.impactOccurred(intensity: 0.4)
    }

    /// Selection-tick on intermediate phases (the same haptic vocab
    /// iOS uses for picker-wheel detents — minimal, clearly a "click
    /// forward"); medium impact on the final phase to signal "done".
    private func fireTickHaptic(isFinal: Bool) {
        if isFinal {
            let gen = UIImpactFeedbackGenerator(style: .medium)
            gen.prepare()
            gen.impactOccurred(intensity: 0.7)
        } else {
            let gen = UISelectionFeedbackGenerator()
            gen.prepare()
            gen.selectionChanged()
        }
    }

    /// A barely-there soft impact 240ms after the final medium
    /// impact. Pairs with the second halo's outward bloom so the
    /// closing moment carries a "tap … resonance" rhythm instead of
    /// a single dead-stop.
    private func fireAftershockHaptic() {
        let gen = UIImpactFeedbackGenerator(style: .soft)
        gen.prepare()
        gen.impactOccurred(intensity: 0.35)
    }

    // MARK: Visual choreography

    /// Bumps `phase` forward with spring physics (response 0.55,
    /// dampingFraction 0.78 — Apple's default modal spring) and, on
    /// the final tick, kicks off the closing halos' outward breaths.
    /// The arc itself uses a similar spring inside `PersonalizingSigil`
    /// so the two motions land in sync.
    private func advancePhase(to index: Int, isFinal: Bool) {
        withAnimation(.spring(response: 0.55, dampingFraction: 0.78)) {
            phase = index
        }
        if isFinal {
            withAnimation(.linear(duration: 0.001)) {
                celebrationPulse = 1   // per-halo modifiers carry the actual easing
            }
        }
    }

    /// Sub-second up-and-back kindle on the brand mark — adds a
    /// subtle "wick brightens" cue that the haptic isn't loose.
    private func pulseMark() {
        withAnimation(.easeOut(duration: 0.18)) {
            markPulse = 1
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
            withAnimation(.easeIn(duration: 0.32)) {
                markPulse = 0
            }
        }
    }
}

// MARK: ════════════════════════════════════════════════════════════════
//  PersonalizingSigil — the ring + arc + phase dots
// ══════════════════════════════════════════════════════════════════════

/// A 96pt-diameter ceremonial ring with a three-movement progress
/// arc. Premium-loader pillars realised here:
///
///   • Track       — barely-there cream hairline, always present.
///   • Progress arc — coral hairline that draws clockwise from
///                    12 o'clock with **spring physics** and
///                    **double-shadow depth** (close coral halo +
///                    far warm-glow halo) so it reads as
///                    candle-lit illumination, not a UI pixel.
///   • Phase dots  — three 6pt coral pinpoints at the segment
///                   boundaries. Each lights when its phase fires
///                   *and starts breathing* (1.6s scale 1.0→1.10→1.0
///                   repeating) so the ring keeps a heartbeat after
///                   the ticks have stopped.
///   • On completion, the lineWidth thickens slightly for visual
///     "fullness" and the halo intensifies.
///
/// The view is wrapped in a continuously-rotating frame upstream
/// (`.rotationEffect(.degrees(sigilRotation))` in the slide), so the
/// whole sigil drifts at 3°/s without any work here.
private struct PersonalizingSigil: View {
    let phase: Int                       // 0…totalPhases (default 9)
    let isReady: Bool                    // true once phase == totalPhases

    /// Total phases drives the arc fill granularity. 9 phases means
    /// the arc grows by 1/9 each tick — small visible increments,
    /// not big jumps.
    var totalPhases: Int = 9

    /// Number of macro phase-dots on the ring. The arc fills
    /// continuously over `totalPhases` ticks, but the dots only
    /// light at the macro-act boundaries (e.g. phases 3, 6, 9 for
    /// a 9-phase / 3-act ceremony). Reads as a three-act narrative
    /// rather than nine equal steps.
    var macroDotCount: Int = 3

    private let ringDiameter: CGFloat = 96
    private let baseLineWidth:    CGFloat = 1.5

    /// Fraction of the ring filled, with spring-driven animation.
    private var progress: CGFloat {
        CGFloat(phase) / CGFloat(totalPhases)
    }

    /// Phases per macro act (e.g. 9 / 3 = 3 phases per act).
    private var phasesPerMacro: Int {
        max(1, totalPhases / macroDotCount)
    }

    /// Slight visual thickening on completion so the closed circle
    /// reads as "fuller" than the in-progress arc. 0.5pt difference
    /// is enough to register without looking like a different element.
    private var lineWidth: CGFloat {
        isReady ? baseLineWidth + 0.5 : baseLineWidth
    }

    var body: some View {
        ZStack {
            track
            arc
            phaseDots
        }
    }

    /// Cream hairline track — sits always, regardless of phase.
    private var track: some View {
        Circle()
            .stroke(Color.brandCream.opacity(0.12), lineWidth: baseLineWidth)
            .frame(width: ringDiameter, height: ringDiameter)
    }

    /// Coral progress arc with **two halos** — a tight inner coral
    /// glow plus a far warm-glow bloom — so the arc reads as
    /// candle-lit illumination layered onto the page rather than a
    /// flat stroke. Spring physics on the trim so the draw lands
    /// with weight.
    private var arc: some View {
        Circle()
            .trim(from: 0, to: progress)
            .stroke(
                Color.brandCoral.opacity(0.92),
                style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
            )
            .rotationEffect(.degrees(-90))
            .frame(width: ringDiameter, height: ringDiameter)
            // Tight halo — gives the stroke physical presence.
            .shadow(color: Color.brandCoral.opacity(0.65), radius: 5)
            // Wide bloom — adds atmospheric warmth + feels lit.
            .shadow(color: Color.brandWarmGlow.opacity(0.32), radius: 18)
            .animation(.spring(response: 0.7, dampingFraction: 0.85), value: progress)
            .animation(.easeInOut(duration: 0.4), value: isReady)
    }

    /// Macro phase dots — one per act, positioned at the END of
    /// each act's arc segment. With 3 macros over a 9-phase ring,
    /// dots sit at 4 o'clock (after act 1), 8 o'clock (after act 2),
    /// and 12 o'clock (after act 3, the closed circle).
    ///
    /// Each dot lights when its act's last phase completes (at
    /// phase 3, 6, 9 for a 9/3 ceremony) and then **starts
    /// breathing** — the ring keeps a soft heartbeat through the
    /// inter-phase pauses rather than going static at each tick.
    private var phaseDots: some View {
        ForEach(0..<macroDotCount, id: \.self) { macroIdx in
            let angleDeg = Double(macroIdx + 1) * (360.0 / Double(macroDotCount))
            // Lights only when this macro-act's last phase has fired.
            let threshold = (macroIdx + 1) * phasesPerMacro
            let lit = phase >= threshold

            BreathingPhaseDot(lit: lit)
                .offset(Self.dotOffset(angleDeg: angleDeg, radius: ringDiameter / 2))
                .animation(.easeInOut(duration: 0.4), value: phase)
        }
    }

    /// Polar → cartesian offset, with 0° at the top of the ring and
    /// angles increasing clockwise (matching the arc's drawing
    /// direction).
    private static func dotOffset(angleDeg: Double, radius: CGFloat) -> CGSize {
        let rad = angleDeg * .pi / 180
        return CGSize(
            width:  radius * sin(rad),
            height: -radius * cos(rad)
        )
    }
}

// MARK: ════════════════════════════════════════════════════════════════
//  BreathingPhaseDot — lit/unlit dot with a soft heartbeat
// ══════════════════════════════════════════════════════════════════════

/// A single phase dot. Two states:
///
///   • Unlit — dim 6pt cream pinpoint, no halo, no motion.
///   • Lit — coral, halo, and a 1.6s autoreversing scale 1.0→1.10
///           breath cycle. Started exactly once when the dot
///           transitions from unlit → lit; never restarts.
///
/// The breathing is what separates a premium loader from a static
/// progress ring: even during the 1.2s pause between haptic ticks,
/// the lit dots keep pulsing so the eye never finds the system idle.
private struct BreathingPhaseDot: View {
    let lit: Bool

    @State private var breath: CGFloat = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Circle()
            .fill(lit ? Color.brandCoral : Color.brandCream.opacity(0.25))
            .frame(width: 6, height: 6)
            .scaleEffect(lit ? (1 + breath * 0.10) : 1)
            .shadow(
                color: lit ? Color.brandCoral.opacity(0.7) : .clear,
                radius: 6
            )
            .onChange(of: lit) { newValue in
                // Reduce Motion: lit dots stay static-coral with halo,
                // no heartbeat. The lit/unlit colour change still
                // happens, just without the recurring scale pulse.
                guard newValue, !reduceMotion else { return }
                withAnimation(
                    .easeInOut(duration: 1.6).repeatForever(autoreverses: true)
                ) {
                    breath = 1
                }
            }
    }
}
