//
//  OnboardingFlow.swift
//  bestill
//
//  The 36-step controller. Owns the step counter, the brand backdrop,
//  the slide-to-slide transition, and the trio of navigation actions
//  every slide receives — back / skip / next. A user who bails mid-flow
//  resumes on the same step thanks to `state.onboarding.lastSeenStep`.
//
//  Slides themselves are passive: they render content and call the
//  callbacks here. All routing logic lives in `currentSlide`.
//

import SwiftUI

struct OnboardingFlow: View {

    // MARK: Configuration

    /// Total step count, matched to the slide enum below.
    private static let totalSteps = 34

    /// Slide-to-slide transition: trailing-in + leading-out feels like
    /// turning a page rightward, leftward when going back.
    private static let pageTransition: AnyTransition = .asymmetric(
        insertion: .opacity.combined(with: .move(edge: .trailing)),
        removal:   .opacity.combined(with: .move(edge: .leading))
    )

    private static let pageAnimation: Animation = .easeInOut(duration: 0.4)

    // MARK: Dependencies

    @EnvironmentObject private var state: AppState

    // MARK: Local state

    @State private var step: Int = 1

    // MARK: Body

    var body: some View {
        ZStack {
            backdrop
            currentSlide
                .id(step)
                .transition(Self.pageTransition)
        }
        .preferredColorScheme(.dark)
        .onAppear(perform: resumeIfMidFlow)
    }

    // MARK: Backdrop
    //
    // The plum gradient sits below the sunrise-glow radial. Both layers
    // are full-bleed so every slide inherits the same atmosphere
    // without having to think about it.

    private var backdrop: some View {
        ZStack {
            Color.brandPlumGradient
            Color.brandSunriseGlow
        }
        .ignoresSafeArea()
    }

    // MARK: Routing
    //
    // One switch, one case per step. The cases are kept terse — the
    // controller is opinionated about what callbacks each slide gets,
    // and slides shouldn't be free to invent new ones.

    @ViewBuilder
    private var currentSlide: some View {
        switch step {

        // ── Welcome / problem / solution ─────────────────────────
        case 1:  Slide01_Welcome(onNext: next)
        case 2:  Slide02_Problem(onBack: back, onNext: next)
        case 3:  Slide03_Solution(onBack: back, onNext: next)

        // ── Personal facts (skippable) ───────────────────────────
        case 4:  Slide04_Name(onBack: back, onSkip: skip, onNext: next)
        case 5:  Slide05_Age(onBack: back, onSkip: skip, onNext: next)
        case 6:  Slide_Sex(onBack: back, onSkip: skip, onNext: next)
        case 7:  Slide06_PhoneHours(onBack: back, onSkip: skip, onNext: next)

        // ── Bridge (sets up the Q&A diagnostic) ──────────────────
        case 8:  Slide08_Bridge(onBack: back, onNext: next)

        // ── Three-question dialogue with mirrors ─────────────────
        case 9:  Slide09_Q1_Stillness(onBack: back, onNext: next)
        case 10: Slide10_Mirror1(onBack: back, onNext: next)
        case 11: Slide11_Q2_Prayer(onBack: back, onNext: next)
        case 12: Slide12_Mirror2(onBack: back, onNext: next)
        case 13: Slide13_Q3_Hardest(onBack: back, onNext: next)
        case 14: Slide14_Mirror3(onBack: back, onNext: next)
        case 15: Slide15_HeardSummary(onBack: back, onNext: next)

        // ── Hebrew bombshell — lands as response, not setup ──────
        case 16: Slide07_HebrewBombshell(onBack: back, onNext: next)

        // ── Tradition + heart ────────────────────────────────────
        case 17: Slide16_Denomination(onBack: back, onSkip: skip, onNext: next)
        case 18: Slide18_Heart(onBack: back, onSkip: skip, onNext: next)
        case 19: Slide19_HeartMirror(onBack: back, onNext: next)

        // ── Practice shape + the first practice (vertical journey) ─
        case 20: Slide20_PracticeShape(onBack: back, onNext: next)
        case 21: Slide21_FirstPractice(onBack: back, onNext: next)
        case 22: Slide24_YouDidIt(onBack: back, onNext: next)

        // ── Transition + personalization beat ────────────────────
        case 23: Slide25_BeforeWeContinue(onBack: back, onNext: next, onSkip: skip)
        case 24: Slide26_Personalizing(onBack: back, onNext: next)

        // ── Today / thirty days / commitment ─────────────────────
        case 25: Slide27_TodayPath(onBack: back, onNext: next)
        case 26: Slide28_ThirtyDaysPath(onBack: back, onNext: next)
        case 27: Slide29_Commitment(onBack: back, onNext: next)
        case 28: Slide30_CommitmentMirror(onBack: back, onNext: next)

        // ── Snapshot + reminders + widget + theme ────────────────
        case 29: Slide31_Snapshot(onBack: back, onNext: next)
        case 30: Slide32_Notifications(onBack: back, onSkip: skip, onNext: next)
        case 31: Slide33_WidgetInstall(onBack: back, onSkip: skip, onNext: next)
        case 32: Slide34_Themes(onBack: back, onSkip: skip, onNext: next)

        // ── Closing chapter + paywall ────────────────────────────
        case 33: Slide35_MadeByHand(onBack: back, onNext: next)
        case 34: Slide36_Paywall(onBack: back, onComplete: complete)

        default: EmptyView()
        }
    }

    // MARK: Navigation actions

    private func next() {
        if step >= Self.totalSteps {
            complete(false)
        } else {
            advance(to: step + 1)
        }
    }

    private func back() {
        guard step > 1 else { return }
        advance(to: step - 1)
    }

    /// Skipping is deliberately the same gesture as next — leaving the
    /// answer at `nil` lets downstream slides apply sensible defaults.
    private func skip() { next() }

    private func advance(to newStep: Int) {
        withAnimation(Self.pageAnimation) {
            step = newStep
            state.onboarding.lastSeenStep = newStep
        }
    }

    // MARK: Resume

    /// Pick up where the user left off, but only if they're past the
    /// welcome card. Resuming on Slide 1 is a no-op anyway and risks
    /// looking like the app got stuck on a fresh install.
    private func resumeIfMidFlow() {
        let last = state.onboarding.lastSeenStep
        if last > 1 && last <= Self.totalSteps {
            step = last
        }
    }

    // MARK: Completion

    /// Final hand-off. If the user opted into a trial, prime the
    /// subscription record so the rest of the app behaves as Plus from
    /// first launch. Either way, mark onboarding as done — the root
    /// view is watching that flag and will swap to the reader.
    private func complete(_ startedTrial: Bool) {
        if startedTrial {
            state.subscription.tier        = .selahPlus
            state.subscription.status      = .trial
            state.subscription.planId      = .yearly
            state.subscription.trialEndsAt = Calendar.current.date(
                byAdding: .day, value: 3, to: Date()
            )
        }

        // Synthesize a mood from the user's heart selections and write
        // it as today's check-in for the current moment. The reader's
        // `triggerMoodCheckInIfNeeded` will see the entry as already
        // done and skip the "How are you feeling…" full-screen cover —
        // we already learned the user's feeling during onboarding.
        recordOnboardingMood()

        state.onboarding.completed = true
    }

    /// Map the user's heart selections (Slide 18) to a `Mood`, then
    /// record it as today's check-in for whatever moment the user
    /// happens to finish onboarding in. Heaviest-takes-priority — if
    /// the user selected multiple, the deepest one wins.
    ///
    /// Deliberately does **not** invoke `MoodService.apply(_:_:to:)`
    /// because that helper would re-route `state.category` based on
    /// the synthesized mood, overwriting the `firstCategory` the user
    /// just chose on Slide 33. On day 1, the user's deliberate theme
    /// pick takes precedence; subsequent moments use the standard
    /// mood-routed selection.
    private func recordOnboardingMood() {
        let mood = synthesizeMoodFromHeart()
        let moment = state.currentMoment()
        let entry = ActiveMood(moment: moment, mood: mood, recordedAt: Date())

        state.activeMood = entry

        let today = AppState.todayKey()
        var byDay = state.moodCheckins[today] ?? [:]
        byDay[moment.rawValue] = entry
        state.moodCheckins[today] = byDay
    }

    /// Mood synthesis from `OnboardingState.heart` (Slide 18). The
    /// mapping is deliberately conservative — we'd rather under-
    /// classify than label a user as "terrible" when they only
    /// flagged anxiety. Empty heart, "none", and the lighter
    /// struggles all settle to `.okay` (the brand's neutral default).
    ///
    ///   • depression  → terrible
    ///   • grief, guilt → bad
    ///   • anything else (anxiety, loneliness, doubt, purpose, none,
    ///     or empty selection) → okay
    private func synthesizeMoodFromHeart() -> Mood {
        let heart = state.onboarding.heart
        if heart.contains(.depression) { return .terrible }
        if heart.contains(.grief) || heart.contains(.guilt) { return .bad }
        return .okay
    }
}

#Preview {
    OnboardingFlow()
        .environmentObject(AppState())
}
