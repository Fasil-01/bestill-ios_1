//
//  ReaderView.swift
//  bestill · The four-station journey
//
//  The reader is a vertical journey through four stations, each
//  filling the screen, snap-paged like the chapters of a hand-bound
//  prayer book. The user descends through them in roughly five
//  minutes — the only time-in-app the brand wants.
//
//    Station 1 · Verse        — Scripture alone. God speaks.
//    Station 2 · Affirmation  — The user's first-person YES, set as
//                               a vow on a vellum sheet (illuminated
//                               drop-cap, "— I say —" prelude,
//                               signature flourish, date stamp).
//    Station 3 · Quote        — A voice from the tradition.
//                               Editorial spread with oversized
//                               ghost quotation marks.
//    Station 4 · Prayer       — The brand mark, the prayer body,
//                               the Amen pill. The journey resolves
//                               here. Amen → prayer overlay → streak
//                               overlay → reader rewinds to Station 1.
//
//  Persistent app chrome :
//    Top-left  profile        | Top-right  crown
//    Top-center 4 page dots
//    Bottom-left library      | Bottom-right themes
//    Bottom-center share·heart row (Stations 1–3 only — Station 4
//      keeps its page still so the Amen pill stands alone)
//
//  iOS-16 implementation note: SwiftUI's `TabView(.page)` is
//  horizontal-only on iOS 16. We achieve vertical paging by rotating
//  the TabView 90° and counter-rotating each station, a pattern that
//  preserves snap-paging gestures (a swipe-up on screen ↦ a
//  swipe-left in TabView's rotated frame ↦ "advance" forward).
//

import SwiftUI
import UIKit  // UIImpactFeedbackGenerator for premium haptics

struct ReaderView: View {

    @EnvironmentObject private var state: AppState
    @StateObject private var content = ContentService.shared

    /// 0…3 — which of the four stations is on screen.
    @State private var stationIndex: Int = 0

    /// Once the day's first practice is sealed (streak overlay dismissed),
    /// the journey hands off to the contemplative loop — a single-type
    /// infinite vertical scroll. The four-station UI is hidden until the
    /// next session begins.
    @State private var inLoopMode: Bool = false

    // Sheet flags
    @State private var showProfile = false
    /// DevTools: launching with `--demoLibrary` auto-opens the library
    /// sheet so the redesign can be screenshotted without taps.
    @State private var showLibrary = ProcessInfo.processInfo.arguments.contains("--demoLibrary")
    @State private var showSave = false
    @State private var showMoodCheckIn = false
    @State private var showPaywall = false

    // Full-screen overlays
    @State private var showStreak = false

    // Share — `centeredGlassRow` populates `shareItems` per station
    // (image URL by default, formatted text on long-press) and presents
    // the system activity sheet. Cleared on dismiss.
    @State private var shareItems: [Any] = []
    @State private var showShare = false

    private let stationCount = 4

    var body: some View {
        GeometryReader { geo in
            ZStack {
                if inLoopMode {
                    LoopReaderView(
                        onProfileTap: { showProfile = true },
                        onLibraryTap: { showLibrary = true },
                        onPaywallTap: { showPaywall = true },
                        onSaveTap:    { showSave = true },
                        onExit:       { exitLoopMode() }
                    )
                    .environmentObject(state)
                    .transition(.opacity)
                } else {
                    journeyBody(geo: geo)
                        .transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.45), value: inLoopMode)
        }
        // Sheets
        .sheet(isPresented: $showProfile) {
            ProfileSheetView()
                .environmentObject(state)
        }
        .sheet(isPresented: $showLibrary) {
            LibrarySheetView { showPaywall = true }
                .environmentObject(state)
        }
        .sheet(isPresented: $showSave) {
            SaveSheetView(verse: content.currentVerse(for: state))
                .environmentObject(state)
                .presentationDetents([.medium, .large])
        }
        .fullScreenCover(isPresented: $showMoodCheckIn) {
            MoodCheckInView()
                .environmentObject(state)
        }
        // Station 4's Amen tap goes straight to the streak overlay —
        // the typewriter prayer overlay used to sit between them but
        // duplicated the prayer the user just read on Station 4, so
        // it was removed. The Amen pill on Station 4 is now the
        // journey's single seal.
        .fullScreenCover(isPresented: $showStreak) {
            StreakOverlayView(onDismiss: {
                showStreak = false
                // Day's first practice is sealed — hand off to the
                // contemplative loop instead of rewinding to Station 1.
                // The journey resolves here; reading begins. The four-
                // station UI returns at the next session boot.
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
                    withAnimation(.easeInOut(duration: 0.6)) {
                        stationIndex = 0       // reset for the next session
                        inLoopMode = true
                    }
                }
            })
            .environmentObject(state)
        }
        .fullScreenCover(isPresented: $showPaywall) {
            PaywallSheetView()
                .environmentObject(state)
        }
        .onAppear {
            triggerMoodCheckInIfNeeded()
        }
    }

    // MARK: - Journey body (the four-station UI)
    //
    // Extracted from `body` so the loop-mode branch can sit beside it
    // without indenting every line one extra level. Pure composition —
    // no behavior change from before the loop feature was added.

    @ViewBuilder
    private func journeyBody(geo: GeometryProxy) -> some View {
        ZStack {
            // ── Full-bleed atmosphere, painted per station ──
            stationBackdrop(for: stationIndex)
                .ignoresSafeArea()
                .animation(.easeInOut(duration: 0.55), value: stationIndex)

            // ── Premium photographic finish — film grain + corner
            //    vignette. Sits above the atmosphere so its OLED-
            //    edge bleed and 35-mm grain texture read on every
            //    backdrop. Below the spine and text so chrome stays
            //    crisp.
            PremiumOverlay()
                .ignoresSafeArea()
                .allowsHitTesting(false)

            // ── The coral journey-spine (golden-ratio inverse, 38.2%) ──
            JourneySpine()
                .allowsHitTesting(false)

            // ── The four stations, vertically paged ──
            verticalPager(size: geo.size)

            // ── Top chrome — kept deliberately recessive ──
            CircularGlassButton(systemName: "person") {
                showProfile = true
            }
            .opacity(0.78)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .padding(.leading, 22)
            .padding(.top, geo.safeAreaInsets.top + 14)

            CircularGlassButton(systemName: "crown.fill", large: true) {
                showPaywall = true
            }
            .opacity(0.78)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
            .padding(.trailing, 22)
            .padding(.top, geo.safeAreaInsets.top + 14)

            // ── Top progress hairline ──
            JourneyProgressHairline(
                stationIndex: stationIndex,
                stationCount: stationCount
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .padding(.horizontal, 86)
            .padding(.top, geo.safeAreaInsets.top + 26)

            // ── Bottom corner — single library glyph ──
            CircularGlassButton(systemName: "books.vertical.fill") {
                showLibrary = true
            }
            .opacity(0.72)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
            .padding(.leading, 22)
            .padding(.bottom, geo.safeAreaInsets.bottom + 22)

            // ── Bottom-centered share / heart row ──
            // Hidden on the prayer station so it doesn't compete
            // with the Amen pill (the journey's resolution).
            if stationIndex != 3 {
                centeredGlassRow
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                    .padding(.bottom, geo.safeAreaInsets.bottom + 110)
                    .transition(.opacity)
            }

            // ── First-launch swipe coach ──
            // Shown only on Station 1, only the first time. Replaces
            // the verse station's built-in "scroll" down-cue so the
            // bottom doesn't carry two affordances at once. Auto-
            // dismisses (and persists) the moment the user advances.
            if stationIndex == 0 && !state.onboarding.swipeCoachShown {
                JourneySwipeCoach()
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                    .padding(.bottom, geo.safeAreaInsets.bottom + 56)
                    .transition(.opacity)
                    .allowsHitTesting(false)
            }
        }
        .animation(.easeInOut(duration: 0.25), value: stationIndex == 3)
        .animation(.easeInOut(duration: 0.45), value: state.onboarding.swipeCoachShown)
    }

    // MARK: - Vertical pager (iOS 16 rotation trick)
    //
    // SwiftUI's `TabView(.page)` is horizontal on iOS 16. Rotating the
    // outer TabView 90° clockwise and counter-rotating each station
    // converts it into a vertical pager : an upward swipe (forward
    // motion in our reading) becomes a left-swipe inside TabView,
    // which advances `selection` to the next tag. The frame swap
    // (`width = geo.size.height` and vice-versa) is necessary so the
    // rotated TabView fills the screen instead of being clipped.

    @ViewBuilder
    private func verticalPager(size: CGSize) -> some View {
        TabView(selection: $stationIndex) {
            ForEach(0..<stationCount, id: \.self) { i in
                stationView(at: i)
                    .frame(width: size.width, height: size.height)
                    .rotationEffect(.degrees(-90))
                    .tag(i)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .frame(width: size.height, height: size.width)
        .rotationEffect(.degrees(90))
        .position(x: size.width / 2, y: size.height / 2)
        // ── Premium haptics on station change ──
        // A soft pulse confirms each crossing without interrupting the
        // breath. Apple's reading apps use `.soft` here; anything heavier
        // reads like a notification.
        .onChange(of: stationIndex) { newIndex in
            let gen = UIImpactFeedbackGenerator(style: .soft)
            gen.prepare()
            gen.impactOccurred(intensity: 0.6)

            // First time the user advances past Station 1, mark the
            // swipe coach as seen so it never appears again. Persisted
            // through `OnboardingState.swipeCoachShown`.
            if newIndex > 0 && !state.onboarding.swipeCoachShown {
                withAnimation(.easeInOut(duration: 0.45)) {
                    state.onboarding.swipeCoachShown = true
                }
            }
        }
    }

    /// Advance the journey one station forward — bound to the down-
    /// cue tap so users who try to tap (rather than swipe) get the
    /// journey moving. `TabView(.page)` animates programmatic
    /// selection changes natively, so no `withAnimation` wrapper is
    /// needed. No-op on Station 4 — the prayer station's only
    /// forward action is the Amen pill, and there's no Station 5.
    private func advanceStation() {
        guard stationIndex < stationCount - 1 else { return }
        stationIndex += 1
    }

    /// Hand control back from the loop to the four-station journey.
    /// Wired to the loop's completion pill — the day's practice is
    /// already sealed, so returning to the journey reads as free
    /// re-reading rather than starting a new ritual.
    private func exitLoopMode() {
        withAnimation(BrandAnimation.medium) {
            stationIndex = 0
            inLoopMode = false
        }
    }

    @ViewBuilder
    private func stationView(at index: Int) -> some View {
        switch index {
        case 0:
            VerseStationView(
                verse: content.currentVerse(for: state),
                hideDownCue: !state.onboarding.swipeCoachShown,
                onTapDownCue: advanceStation
            )
        case 1:
            AffirmationStationView(
                verse: content.currentVerse(for: state),
                onTapDownCue: advanceStation
            )
            .id(content.currentVerse(for: state).id) // re-trigger arrive on verse change
        case 2:
            QuoteStationView(
                quote: content.currentQuote(for: state),
                onTapDownCue: advanceStation
            )
        case 3:
            PrayerStationView(
                prayer: content.currentVerse(for: state).prayer,
                onAmen: {
                    // Amen is the journey's resolution — a fuller
                    // medium haptic (rigid feels notification-y, soft
                    // gets lost) confirms the seal in the user's hand.
                    let gen = UIImpactFeedbackGenerator(style: .medium)
                    gen.prepare()
                    gen.impactOccurred(intensity: 0.85)
                    // Brief pause so the haptic registers before the
                    // streak overlay swaps the screen out — the same
                    // 0.35s beat the old typewriter overlay used to
                    // give before fading to streak.
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                        showStreak = true
                    }
                }
            )
        default:
            Color.clear
        }
    }

    // MARK: - Per-station backdrop atmosphere
    //
    // The four "rooms" of the journey, expressed as four distinct
    // gradients. We crossfade between them as the user scrolls, so
    // the room-change is *felt* rather than literally animated. Per
    // principle 2.1 "Restraint over decoration" — the atmosphere
    // sets the tone; the typography does the work.

    @ViewBuilder
    private func stationBackdrop(for index: Int) -> some View {
        switch index {
        case 0: // Verse — warm sunrise plum
            ZStack {
                LinearGradient(
                    stops: [
                        .init(color: Color(red: 0x2A/255, green: 0x1F/255, blue: 0x1A/255), location: 0.0),
                        .init(color: Color(red: 0x22/255, green: 0x18/255, blue: 0x12/255), location: 1.0),
                    ],
                    startPoint: .top, endPoint: .bottom
                )
                RadialGradient(
                    colors: [Color.brandCoral.opacity(0.32), .clear],
                    center: UnitPoint(x: 0.5, y: 0.16),
                    startRadius: 30, endRadius: 320
                )
                .blur(radius: 40)
                .opacity(0.65)
            }
        case 1: // Affirmation — dawn-after-dawn plum
            ZStack {
                LinearGradient(
                    stops: [
                        .init(color: Color(red: 0x1F/255, green: 0x18/255, blue: 0x20/255), location: 0.0),
                        .init(color: Color(red: 0x1B/255, green: 0x14/255, blue: 0x22/255), location: 1.0),
                    ],
                    startPoint: .top, endPoint: .bottom
                )
                RadialGradient(
                    colors: [Color.brandLink.opacity(0.22), .clear],
                    center: UnitPoint(x: 0.5, y: 0.20),
                    startRadius: 20, endRadius: 290
                )
                .blur(radius: 40)
                .opacity(0.55)
            }
        case 2: // Quote — cool indigo dusk
            ZStack {
                LinearGradient(
                    stops: [
                        .init(color: Color(red: 0x1A/255, green: 0x16/255, blue: 0x26/255), location: 0.0),
                        .init(color: Color(red: 0x16/255, green: 0x12/255, blue: 0x22/255), location: 1.0),
                    ],
                    startPoint: .top, endPoint: .bottom
                )
                RadialGradient(
                    colors: [Color(red: 150/255, green: 130/255, blue: 180/255).opacity(0.16), .clear],
                    center: UnitPoint(x: 0.5, y: 0.18),
                    startRadius: 30, endRadius: 300
                )
                .blur(radius: 40)
            }
        case 3: // Prayer — deep prayer-night ink
            ZStack {
                LinearGradient(
                    stops: [
                        .init(color: Color(red: 0x12/255, green: 0x0E/255, blue: 0x1A/255), location: 0.0),
                        .init(color: Color(red: 0x0A/255, green: 0x08/255, blue: 0x10/255), location: 1.0),
                    ],
                    startPoint: .top, endPoint: .bottom
                )
                RadialGradient(
                    colors: [Color.brandCream.opacity(0.12), .clear],
                    center: UnitPoint(x: 0.5, y: 0.10),
                    startRadius: 20, endRadius: 280
                )
                .blur(radius: 50)
            }
        default:
            Color.brandPlumDeep
        }
    }

    // MARK: - Centered share / heart row

    private var centeredGlassRow: some View {
        HStack(spacing: 32) {
            // Tap → branded image share. Long-press (0.45s) → text share.
            // The text path is intentionally a hidden affordance so the
            // primary share preserves the brand aesthetic on social.
            Button {
                presentShare(asImage: true)
            } label: {
                Image(systemName: "square.and.arrow.up")
                    .font(.system(size: 17, weight: .regular))
                    .foregroundStyle(Color.brandCream)
                    .frame(width: 44, height: 44)
                    .background(
                        Circle().fill(Color(red: 0x18/255,
                                            green: 0x16/255,
                                            blue: 0x1A/255).opacity(0.45))
                    )
                    .overlay(
                        Circle().strokeBorder(Color.white.opacity(0.14), lineWidth: 1)
                    )
                    .shadow(color: .black.opacity(0.18), radius: 6, y: 2)
            }
            .simultaneousGesture(
                LongPressGesture(minimumDuration: 0.45)
                    .onEnded { _ in presentShare(asImage: false) }
            )
            .accessibilityLabel("Share")
            .accessibilityHint("Tap to share as image. Long-press for text.")

            CircularGlassButton(systemName: heartIconName) {
                showSave = true
            }
        }
        .sheet(isPresented: $showShare, onDismiss: { shareItems = [] }) {
            ShareActivitySheet(items: shareItems)
                .ignoresSafeArea()
        }
    }

    /// Build the activity-sheet payload for the active station and
    /// present the share sheet. Image rendering is synchronous via
    /// `ImageRenderer` — at 1080×1920 it lands in well under 100ms on
    /// modern hardware, so the user doesn't feel a hitch.
    private func presentShare(asImage: Bool) {
        if !asImage {
            shareItems = [shareText]
            showShare = true
            return
        }

        let v = content.currentVerse(for: state)
        let url: URL?
        switch stationIndex {
        case 0:
            url = ShareImageService.renderToURL(
                VerseShareCard(verse: v.verse, reference: v.reference)
            )
        case 1:
            url = ShareImageService.renderToURL(
                AffirmationShareCard(affirmation: v.affirmation)
            )
        case 2:
            let q = content.currentQuote(for: state)
            url = ShareImageService.renderToURL(
                QuoteShareCard(text: q.text, author: q.author, era: q.year)
            )
        default:
            url = nil
        }

        // Fall back to text if rendering or PNG-encoding failed — better
        // a working text share than an empty activity sheet.
        shareItems = url.map { [$0 as Any] } ?? [shareText]
        showShare = true
    }

    // MARK: - Helpers

    private var heartIconName: String {
        let id = content.currentVerse(for: state).id
        return state.savedVerseIDs.contains(id) ? "heart.fill" : "heart"
    }

    private var shareText: String {
        let v = content.currentVerse(for: state)
        return """
        \"\(v.verse)\"

        — \(v.reference)

        from bestill — a quiet place each day
        """
    }

    private func triggerMoodCheckInIfNeeded() {
        let today = AppState.todayKey()
        let moment = state.currentMoment()
        let key = moment.rawValue
        let alreadyCheckedIn = state.moodCheckins[today]?[key] != nil
        if !alreadyCheckedIn {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                showMoodCheckIn = true
            }
        }
    }
}

// MARK: ════════════════════════════════════════════════════════════
//        STATION 1 · VERSE
//  Scripture alone. The verse breathes on its own page so the eye
//  rests on it before moving on. Italic Cormorant 38pt, hairline
//  flourish above, mono reference below with bracket dashes.
// ═══════════════════════════════════════════════════════════════

struct VerseStationView: View {
    let verse: Verse

    /// When the journey is showing its first-launch swipe coach at
    /// the bottom of Station 1, suppress the built-in "scroll"
    /// down-cue so the two affordances don't stack on top of each
    /// other. The coach replaces the cue while it's visible; once
    /// dismissed, the cue returns for every subsequent visit.
    var hideDownCue: Bool = false

    /// Optional tap handler on the down cue — when provided, tapping
    /// the cue advances the journey one station forward (in addition
    /// to the existing swipe-up gesture). Premium-app heuristic: any
    /// visible "scroll" hint should also be tappable.
    var onTapDownCue: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: 0) {
            // Top hairline — the editorial framing element
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [.clear, Color.brandCoral.opacity(0.45), .clear],
                        startPoint: .leading, endPoint: .trailing
                    )
                )
                .frame(width: 32, height: 1)
                .padding(.bottom, 38)

            // The verse itself
            Text(verse.verse)
                .font(.brandDisplay(size: verseFontSize))
                .foregroundStyle(Color.brandCreamWarm)
                .multilineTextAlignment(.center)
                .lineSpacing(verseFontSize * 0.28)
                .tracking(-0.6)
                .frame(maxWidth: 340)
                .shadow(color: .black.opacity(0.45), radius: 32, y: 2)

            // Reference — bracket dashes flanking mono caps
            HStack(spacing: 12) {
                Rectangle()
                    .fill(Color.brandCoral.opacity(0.50))
                    .frame(width: 22, height: 1)
                Text(verse.reference.uppercased())
                    .font(.brandKicker(size: 10))
                    .tracking(BrandTracking.eyebrow)
                    .foregroundStyle(Color.brandCream.opacity(0.72))
                Rectangle()
                    .fill(Color.brandCoral.opacity(0.50))
                    .frame(width: 22, height: 1)
            }
            .padding(.top, 32)
        }
        .padding(.horizontal, 34)
        .padding(.bottom, 80) // optical centre, leaves room for journey-down cue
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .overlay(
            Group {
                if !hideDownCue {
                    JourneyDownCue(label: "tap or swipe", onTap: onTapDownCue)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                        .padding(.bottom, 60)
                }
            }
        )
    }

    /// Auto-shrink the verse text for long passages — matches the
    /// prototype's `.verse-big`, `.verse-big.long`, `.verse-big.very-long`.
    /// Bumped one stop heavier than the original web spec so the
    /// editorial weight reads "premium hardcover" rather than "card UI"
    /// on phone-sized screens.
    private var verseFontSize: CGFloat {
        let words = verse.verse.split(separator: " ").count
        switch words {
        case 0..<14:  return 46   // Be still, and know that I am God.
        case 14..<28: return 40
        case 28..<40: return 34
        default:      return 28
        }
    }
}

// MARK: ════════════════════════════════════════════════════════════
//        STATION 2 · AFFIRMATION (the vow page)
//  The only station where the words come from the user. Treated
//  as a vow inscribed onto a vellum sheet — faint warm-cream
//  vignette, deckled coral edges. Above the text: the "— I say —"
//  prelude in coral italic. The first letter of the affirmation
//  is rendered as an illuminated drop-cap with a warm-glow halo.
//  Below: a coral signature flourish (line · dot · line) and the
//  date in mono with the year in Roman numerals.
// ═══════════════════════════════════════════════════════════════

struct AffirmationStationView: View {
    let verse: Verse

    /// Tap-to-advance handler on the down cue. See VerseStationView.
    var onTapDownCue: (() -> Void)? = nil

    @State private var preludeArrived = false
    @State private var textArrived    = false
    @State private var sigArrived     = false
    @State private var stampArrived   = false

    /// MON · 27 APR · MMXXVI
    private var dateStamp: String {
        let now = Date()
        let cal = Calendar.current
        // Brief calls for "MON · 27 APR · MMXXVI" — `shortWeekdaySymbols`
        // returns 3-letter forms ("Mon"). `veryShort` returns single-letter
        // forms ("M") which collapses MON/TUE/THU into ambiguous M/T/T.
        let weekday = cal.shortWeekdaySymbols[cal.component(.weekday, from: now) - 1].uppercased()
        let day  = cal.component(.day,   from: now)
        let month = cal.shortMonthSymbols[cal.component(.month, from: now) - 1].uppercased()
        let year = cal.component(.year, from: now)
        return "\(weekday) · \(day) \(month) · \(romanize(year))"
    }

    var body: some View {
        ZStack {
            // The vellum sheet — barely-there warm-cream vignette
            VellumSheet()
                .allowsHitTesting(false)

            VStack(spacing: 0) {
                Spacer(minLength: 0)

                // — I say —
                preludeView
                    .opacity(preludeArrived ? 1 : 0)
                    .offset(y: preludeArrived ? 0 : -4)
                    .animation(.easeOut(duration: 1.1).delay(0.20), value: preludeArrived)
                    .padding(.bottom, 32)

                // Affirmation text with illuminated drop-cap
                affirmationText
                    .frame(maxWidth: 320)
                    .opacity(textArrived ? 1 : 0)
                    .offset(y: textArrived ? 0 : 8)
                    .blur(radius: textArrived ? 0 : 2)
                    .animation(.spring(response: 1.1, dampingFraction: 0.85).delay(0.45), value: textArrived)

                // Signature flourish · coral hairline · dot · hairline
                signatureFlourish
                    .padding(.top, 36)
                    .opacity(sigArrived ? 1 : 0)
                    .scaleEffect(sigArrived ? 1.0 : 0.85)
                    .animation(.spring(response: 0.9, dampingFraction: 0.6).delay(1.10), value: sigArrived)

                // Date stamp · MON · 27 APR · MMXXVI
                Text(dateStamp)
                    .font(.brandKicker(size: 9))
                    .tracking(BrandTracking.reference)
                    .foregroundStyle(Color.brandCoral.opacity(0.55))
                    .padding(.top, 12)
                    .opacity(stampArrived ? 1 : 0)
                    .animation(.easeOut(duration: 0.9).delay(1.30), value: stampArrived)

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 34)
            .padding(.vertical, 80)
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            JourneyDownCue(label: nil, onTap: onTapDownCue)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                .padding(.bottom, 60)
        }
        .onAppear {
            preludeArrived = true
            textArrived    = true
            sigArrived     = true
            stampArrived   = true
        }
    }

    // — I say —
    private var preludeView: some View {
        HStack(spacing: 14) {
            Text("\u{2014}")
                .font(.brandDisplay(size: 17))
                .foregroundStyle(Color.brandCoral.opacity(0.55))
                .tracking(-0.34)
            Text("I say")
                .font(.brandDisplay(size: 17))
                .foregroundStyle(Color.brandCoral.opacity(0.78))
                .tracking(1.36)
                .padding(.horizontal, 2)
            Text("\u{2014}")
                .font(.brandDisplay(size: 17))
                .foregroundStyle(Color.brandCoral.opacity(0.55))
                .tracking(-0.34)
        }
        .shadow(color: .black.opacity(0.45), radius: 6, y: 1)
    }

    // The affirmation itself, with an illuminated drop-cap. Two Text
    // views joined through a `+` operator so the cap sits inline
    // with the body, scaled 1.55× and tinted Coral. A soft coral halo
    // sits behind the run via twin shadows — the lifted reading is
    // "candle-lit page", not "neon glow". The trick is a third stacked
    // shadow at very low alpha and large radius, which mimics the
    // wash of warm light spreading from an illumination on vellum.
    @ViewBuilder
    private var affirmationText: some View {
        let raw = verse.affirmation.trimmingCharacters(in: .whitespacesAndNewlines)
        let firstChar = raw.first.map { String($0) } ?? ""
        let rest = String(raw.dropFirst())

        (
            Text(firstChar)
                .font(.brandDisplay(size: 22 * 1.55))
                .foregroundColor(Color.brandCoral.opacity(0.96))
            +
            Text(rest)
                .font(.brandDisplay(size: 22))
                .foregroundColor(Color.brandCreamWarm.opacity(0.94))
        )
        .multilineTextAlignment(.center)
        .lineSpacing(22 * 0.7)
        .tracking(0.11)
        // Drop-cap halo — three stacked shadows, only the coral two
        // tint the glow; the black layer sits the run on the page.
        .shadow(color: Color.brandCoral.opacity(0.22), radius: 28)
        .shadow(color: Color.brandCoral.opacity(0.10), radius: 56)
        .shadow(color: .black.opacity(0.40), radius: 18, y: 1)
    }

    private var signatureFlourish: some View {
        HStack(spacing: 10) {
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [.clear, Color.brandCoral.opacity(0.6), Color.brandCoral.opacity(0.6)],
                        startPoint: .leading, endPoint: .trailing
                    )
                )
                .frame(width: 28, height: 1)

            Circle()
                .fill(Color.brandCoral.opacity(0.85))
                .frame(width: 5, height: 5)
                .shadow(color: Color.brandCoral.opacity(0.45), radius: 8)
                .shadow(color: Color.brandCoral.opacity(0.18), radius: 16)

            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [Color.brandCoral.opacity(0.6), Color.brandCoral.opacity(0.6), .clear],
                        startPoint: .leading, endPoint: .trailing
                    )
                )
                .frame(width: 28, height: 1)
        }
    }

    /// Convert an integer to Roman numerals. Brand voice rule —
    /// the year on the date stamp is always Roman.
    private func romanize(_ value: Int) -> String {
        let map: [(Int, String)] = [
            (1000,"M"),(900,"CM"),(500,"D"),(400,"CD"),
            (100,"C"),(90,"XC"),(50,"L"),(40,"XL"),
            (10,"X"),(9,"IX"),(5,"V"),(4,"IV"),(1,"I")
        ]
        var n = value
        var out = ""
        for (v, s) in map {
            while n >= v { out += s; n -= v }
        }
        return out
    }
}

// The faint warm-cream vellum vignette behind the affirmation. Top
// and bottom edges carry barely-visible coral hairlines that fade
// edges-to-center, suggesting deckled (hand-cut) paper.
struct VellumSheet: View {
    var body: some View {
        GeometryReader { geo in
            let sheetW = min(geo.size.width * 0.86, 360)
            let sheetH = geo.size.height * 0.6

            ZStack {
                // The faint warm tint
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(
                        RadialGradient(
                            colors: [
                                Color.brandCreamWarm.opacity(0.045),
                                Color.brandCoral.opacity(0.025),
                                .clear
                            ],
                            center: .center,
                            startRadius: 20,
                            endRadius: max(sheetW, sheetH) / 1.6
                        )
                    )
                    .frame(width: sheetW, height: sheetH)

                // Top deckle hairline
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [
                                .clear,
                                Color.brandCoral.opacity(0.32),
                                Color.brandCoral.opacity(0.32),
                                .clear
                            ],
                            startPoint: .leading, endPoint: .trailing
                        )
                    )
                    .frame(width: sheetW * 0.72, height: 1)
                    .offset(y: -sheetH / 2)

                // Bottom deckle hairline
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [
                                .clear,
                                Color.brandCoral.opacity(0.32),
                                Color.brandCoral.opacity(0.32),
                                .clear
                            ],
                            startPoint: .leading, endPoint: .trailing
                        )
                    )
                    .frame(width: sheetW * 0.72, height: 1)
                    .offset(y: sheetH / 2)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

// MARK: ════════════════════════════════════════════════════════════
//        STATION 3 · QUOTE (editorial spread)
//  Oversized ghost quotation marks bookend the body — opening top,
//  closing bottom-right. Italic Cormorant body, italic byline
//  flanked by hairlines, mono era beneath.
// ═══════════════════════════════════════════════════════════════

struct QuoteStationView: View {
    let quote: Quote

    /// Tap-to-advance handler on the down cue. See VerseStationView.
    var onTapDownCue: (() -> Void)? = nil

    /// Combine `year` and `source` into the editorial caption beneath
    /// the byline. Drops to nil if neither is present so we don't
    /// render a stray dot.
    private var composedEra: String? {
        let parts = [quote.year, quote.source].compactMap { $0?.isEmpty == false ? $0 : nil }
        guard !parts.isEmpty else { return nil }
        return parts.joined(separator: " · ")
    }

    var body: some View {
        ZStack {
            // Opening ghost quote — top-left, large enough to read as
            // an editorial mark not a glitch. Anchored top-leading so
            // the curl of the glyph hangs into the upper margin like
            // a pull-quote on a magazine spread.
            Text("\u{201C}")
                .font(.brandDisplaySemibold(size: 360, italic: false))
                .foregroundStyle(Color.brandCoral.opacity(0.13))
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .padding(.leading, -8)
                .padding(.top, 60)
                .allowsHitTesting(false)
                .blur(radius: 0.6)
                .shadow(color: Color.brandCoral.opacity(0.05), radius: 18)

            // Closing ghost quote — bottom-right, slightly smaller so
            // the eye lands on the byline rather than the mark.
            Text("\u{201D}")
                .font(.brandDisplaySemibold(size: 280, italic: false))
                .foregroundStyle(Color.brandCoral.opacity(0.10))
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                .padding(.trailing, -6)
                .padding(.bottom, 140)
                .allowsHitTesting(false)
                .blur(radius: 0.6)

            VStack(spacing: 56) {
                // Quote body
                Text(quote.text)
                    .font(.brandDisplay(size: 30))
                    .foregroundStyle(Color.brandCreamWarm)
                    .multilineTextAlignment(.center)
                    .lineSpacing(30 * 0.34)
                    .tracking(-0.22)
                    .frame(maxWidth: 320)
                    .shadow(color: .black.opacity(0.50), radius: 32, y: 2)

                // Byline + era — author flanked by hairlines, year/source below
                VStack(spacing: 12) {
                    HStack(spacing: 14) {
                        Rectangle()
                            .fill(Color.brandCoral.opacity(0.42))
                            .frame(width: 22, height: 1)
                        Text(quote.author)
                            .font(.brandDisplay(size: 17))
                            .foregroundStyle(Color.brandCream.opacity(0.88))
                            .tracking(0.22)
                        Rectangle()
                            .fill(Color.brandCoral.opacity(0.42))
                            .frame(width: 22, height: 1)
                    }
                    if let era = composedEra {
                        Text(era.uppercased())
                            .font(.brandKicker(size: 8.5))
                            .tracking(BrandTracking.eyebrow)
                            .foregroundStyle(Color.brandCoral.opacity(0.62))
                    }
                }
            }
            .padding(.horizontal, 34)
            .padding(.bottom, 80)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .overlay(
            JourneyDownCue(label: nil, onTap: onTapDownCue)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                .padding(.bottom, 60)
        )
    }
}

// MARK: ════════════════════════════════════════════════════════════
//        STATION 4 · PRAYER (the resolution)
//  Brand mark + "prayer" mono label + the prayer body + Amen pill.
//  This station carries the journey's resolution. Tapping Amen
//  opens the prayer typewriter overlay; on Amen there → streak
//  completion → reader rewinds to Station 1.
// ═══════════════════════════════════════════════════════════════

struct PrayerStationView: View {
    let prayer: String
    var onAmen: () -> Void

    @State private var markScale: CGFloat = 1.0
    @State private var auraBreath: CGFloat = 0

    /// Strip the trailing "Amen" (with optional period) from the body.
    /// The Amen pill IS the resolution — having the word also live
    /// inside the prayer text doubles the seal and reads as filler.
    /// We're only adjusting the *display*; the data model and the
    /// share sheet still see the full prayer.
    private var displayedPrayer: String {
        var s = prayer.trimmingCharacters(in: .whitespacesAndNewlines)
        // Remove trailing "Amen", "Amen.", "Amen!", " Amen.", etc.
        let suffixes = [" Amen.", " Amen!", " Amen", "Amen.", "Amen!", "Amen"]
        for suffix in suffixes {
            if s.hasSuffix(suffix) {
                s.removeLast(suffix.count)
                break
            }
        }
        // If a sentence ends mid-thought after stripping, drop a
        // dangling em-dash / comma so the line resolves cleanly.
        s = s.trimmingCharacters(in: .whitespacesAndNewlines)
        while let last = s.last, "—,;:-".contains(last) {
            s.removeLast()
            s = s.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        return s
    }

    var body: some View {
        ZStack {
            // ── Sunrise aura behind the candle mark ──
            // A soft warm-glow radial that sits behind the brand mark
            // and breathes with it. The candle reads as the *source*
            // of the page's warmth, not just a decoration sitting on
            // top of it. Radius animates with the markScale so the
            // light breathes too.
            RadialGradient(
                colors: [
                    Color.brandCoral.opacity(0.16 + auraBreath * 0.05),
                    Color.brandCoral.opacity(0.04),
                    .clear
                ],
                center: UnitPoint(x: 0.5, y: 0.18),
                startRadius: 8,
                endRadius: 220 + auraBreath * 18
            )
            .blendMode(.plusLighter)
            .allowsHitTesting(false)
            .onAppear {
                withAnimation(.easeInOut(duration: 4.2).repeatForever(autoreverses: true)) {
                    auraBreath = 1
                }
            }

            VStack(spacing: 0) {
                // 100pt clears the safe-area + page-dots row that sits
                // at the top of the parent ReaderView ZStack, so the
                // candle mark doesn't collide with them.
                Spacer().frame(height: 100)

                // The brand mark — a small candle at the top of the
                // station with a subtle drop-shadow halo.
                BrandMark(size: 30, color: .brandCream)
                    .scaleEffect(markScale)
                    .shadow(color: Color.brandCoral.opacity(0.32), radius: 14)
                    .shadow(color: Color.brandCreamWarm.opacity(0.18), radius: 22)
                    .onAppear {
                        withAnimation(.easeInOut(duration: 3.6).repeatForever(autoreverses: true)) {
                            markScale = 1.04
                        }
                    }

                // · PRAYER · — chapter-heading mono caps with dots
                HStack(spacing: 10) {
                    Text("·").foregroundStyle(Color.brandCoral.opacity(0.55))
                    Text("PRAYER")
                        .font(.brandKicker(size: 9))
                        .tracking(BrandTracking.eyebrow)
                        .foregroundStyle(Color.brandCoral.opacity(0.78))
                    Text("·").foregroundStyle(Color.brandCoral.opacity(0.55))
                }
                .padding(.top, 16)
                .shadow(color: .black.opacity(0.4), radius: 4, y: 1)

                // Prayer body — italic Cormorant 21pt with an
                // illuminated coral drop-cap (1.55× scale + halo,
                // matching the affirmation station's vow rhythm).
                // No ScrollView: prayers are short by content design
                // (≤45 words), and a scroll affordance on the
                // resolution page would invite friction the brand
                // can't afford here. If a curated prayer ever
                // breaches the cap the catalog gets shortened, not
                // the chrome.
                let body = displayedPrayer
                let firstChar = body.first.map { String($0) } ?? ""
                let rest = String(body.dropFirst())
                (
                    Text(firstChar)
                        .font(.brandDisplay(size: 21 * 1.55))
                        .foregroundColor(Color.brandCoral.opacity(0.95))
                    +
                    Text(rest)
                        .font(.brandDisplay(size: 21))
                        .foregroundColor(Color.brandCreamWarm.opacity(0.94))
                )
                .multilineTextAlignment(.center)
                .lineSpacing(21 * 0.55)
                .tracking(0.06)
                .frame(maxWidth: 320)
                .padding(.top, 38)
                // Drop-cap halo — same recipe as the affirmation, so
                // both user-vow + spoken-prayer pages share one
                // illuminated-manuscript vocabulary.
                .shadow(color: Color.brandCoral.opacity(0.20), radius: 28)
                .shadow(color: Color.brandCoral.opacity(0.08), radius: 56)
                .shadow(color: .black.opacity(0.45), radius: 22, y: 1)

                // Coral signature flourish (line · dot · line) bridges
                // the prayer body to the Amen pill. Without it, the
                // resolution button reads as floating chrome; with
                // it, the body and the seal become one composed unit.
                HStack(spacing: 10) {
                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [.clear, Color.brandCoral.opacity(0.55)],
                                startPoint: .leading, endPoint: .trailing
                            )
                        )
                        .frame(width: 28, height: 1)

                    Circle()
                        .fill(Color.brandCoral.opacity(0.85))
                        .frame(width: 4.5, height: 4.5)
                        .shadow(color: Color.brandCoral.opacity(0.45), radius: 8)

                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [Color.brandCoral.opacity(0.55), .clear],
                                startPoint: .leading, endPoint: .trailing
                            )
                        )
                        .frame(width: 28, height: 1)
                }
                .padding(.top, 38)

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 34)

            // The Amen pill — anchored bottom-center per the brief,
            // floating slightly higher than the very edge so it
            // visually relates to the body it seals rather than the
            // chrome rail at the home bar. A soft coral wash sits
            // beneath it so the seal looks lit-from-above on tap.
            Button(action: onAmen) {
                Text("Amen")
            }
            .buttonStyle(JourneyCTAButtonStyle(minWidth: 148))
            .background(
                Circle()
                    .fill(Color.brandCoral.opacity(0.10))
                    .frame(width: 220, height: 220)
                    .blur(radius: 40)
                    .offset(y: 6)
                    .allowsHitTesting(false)
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            .padding(.bottom, 56)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Journey scaffolding (spine + down-cue)

/// A single coral hairline running the full vertical length of the
/// journey, just left of center (golden-ratio inverse, 38.2%). The
/// thread that holds the four hours together as one breath. Pulses
/// imperceptibly at 7 seconds.
struct JourneySpine: View {
    @State private var phase: CGFloat = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { geo in
            Rectangle()
                .fill(
                    LinearGradient(
                        stops: [
                            .init(color: .clear,                         location: 0.00),
                            .init(color: Color.brandCoral.opacity(0.05), location: 0.04),
                            .init(color: Color.brandCoral.opacity(0.18), location: 0.12),
                            .init(color: Color.brandCoral.opacity(0.20), location: 0.50),
                            .init(color: Color.brandCoral.opacity(0.18), location: 0.88),
                            .init(color: Color.brandCoral.opacity(0.05), location: 0.96),
                            .init(color: .clear,                         location: 1.00),
                        ],
                        startPoint: .top, endPoint: .bottom
                    )
                )
                .frame(width: 1, height: geo.size.height)
                .position(x: geo.size.width * 0.382, y: geo.size.height / 2)
                .opacity(0.55 + phase * 0.40)
                .onAppear {
                    // Reduce Motion suppresses the 7s pulse — the spine
                    // holds at full resting opacity (0.95) instead.
                    guard !reduceMotion else {
                        phase = 1
                        return
                    }
                    withAnimation(.easeInOut(duration: 7).repeatForever(autoreverses: true)) {
                        phase = 1
                    }
                }
        }
    }
}

/// First-launch gesture coach — a small upward chevron with a
/// breathing translation, an italic "swipe up to begin" caption, and
/// a brief warm-glow halo behind. Shown once at the bottom of the
/// very first journey's Station 1; dismissed (and persisted via
/// `state.onboarding.swipeCoachShown`) the moment the user advances.
///
/// Three deliberate restraints keep it brand-aligned:
///   • The chevron is the brand's warm-glow coral, not a system blue.
///   • The motion is a 6pt translation, not a 12pt arc — it nudges,
///     it doesn't beg.
///   • The caption is italic Cormorant, lower-case, with the same
///     tracking as the existing JourneyDownCue. So when the coach
///     fades out, the next visit's cue feels like a quieter sibling
///     of the same affordance, not a different language.
struct JourneySwipeCoach: View {
    @State private var bob: CGFloat = 0     // 0…1 bob phase
    @State private var arrived = false      // entrance fade

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 10) {
            chevron
            label
        }
        .opacity(arrived ? 1 : 0)
        .onAppear(perform: animateIn)
    }

    /// 14pt warm-glow chevron with a soft halo — small enough to
    /// register as a hint, not as a button. Translates upward by
    /// 6pt on each breath cycle so the eye learns the gesture
    /// direction before the user has touched the screen.
    private var chevron: some View {
        Image(systemName: "chevron.up")
            .font(.system(size: 14, weight: .light))
            .foregroundStyle(Color.brandWarmGlow.opacity(0.85))
            .shadow(color: Color.brandWarmGlow.opacity(0.45), radius: 8)
            .offset(y: -bob * 6)
    }

    private var label: some View {
        Text("swipe up to begin")
            .font(.brandBody(size: 13))
            .italic()
            .tracking(0.2)
            .foregroundStyle(Color.brandAccent.opacity(0.85))
    }

    /// Fade in after a 1.4s read-the-verse beat, then start the bob.
    /// The delay matters — without it the coach pops in mid-transition
    /// and reads as chrome rather than invitation. Reduce Motion
    /// suppresses the bob; the chevron + label still appear (the
    /// gesture cue stays informative) but the recurring 1.6s offset
    /// is dropped.
    private func animateIn() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
            withAnimation(.easeOut(duration: 0.55)) {
                arrived = true
            }
            guard !reduceMotion else { return }
            withAnimation(
                .easeInOut(duration: 1.6).repeatForever(autoreverses: true)
            ) {
                bob = 1
            }
        }
    }
}

/// The downward cue at the bottom of each station — a 1pt cream
/// hairline that fades to invisible, optionally with a "scroll"
/// caption beneath. Tells the user the journey continues. Hidden
/// on Station 4 (no down-cue — the journey ends at Amen).
struct JourneyDownCue: View {
    var label: String?

    /// Optional tap-to-advance handler. When provided, the cue
    /// becomes a 44×44 tap target — the gesture cue + an actual
    /// gesture, in one. Premium-app heuristic: any visible "scroll"
    /// hint should be tappable (users will try it). When `onTap` is
    /// nil the cue is decorative-only, matching the prior behavior.
    var onTap: (() -> Void)? = nil

    @State private var breath: CGFloat = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Group {
            if let onTap {
                Button {
                    onboardingSelectionTick()
                    onTap()
                } label: {
                    cueShape
                }
                .buttonStyle(.plain)
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
                .accessibilityLabel(
                    label.map { "Continue · \($0)" } ?? "Continue"
                )
                .accessibilityAddTraits(.isButton)
            } else {
                cueShape
            }
        }
        .opacity(0.40 + breath * 0.30)
        .offset(y: breath * 6)
        .onAppear {
            // Reduce Motion suppresses the 3.4s breath cycle — the
            // cue holds at full opacity (0.70) and 0pt offset.
            guard !reduceMotion else {
                breath = 1
                return
            }
            withAnimation(.easeInOut(duration: 3.4).repeatForever(autoreverses: true)) {
                breath = 1
            }
        }
    }

    /// The visual hairline + optional caption. Extracted so the
    /// tappable + decorative branches both render the same shape.
    private var cueShape: some View {
        VStack(spacing: 14) {
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [
                            .clear,
                            Color.brandCream.opacity(0.55),
                            .clear
                        ],
                        startPoint: .top, endPoint: .bottom
                    )
                )
                .frame(width: 1, height: 36)

            if let label {
                Text(label.uppercased())
                    .font(.brandKicker(size: 9))
                    .tracking(1.62)
                    .foregroundStyle(Color.brandCream.opacity(0.45))
            }
        }
    }
}

// MARK: ════════════════════════════════════════════════════════════
//        PREMIUM CHROME · JourneyProgressHairline + PremiumOverlay
//  Two ambient layers introduced in the premium pass to lift the
//  reader from "well-built UI" into "editorial object". Both are
//  decorative — they paint pixels, never intercept input.
// ═══════════════════════════════════════════════════════════════

/// A 0.5pt cream-tinted track with a coral-tinted progress fill that
/// advances 25 / 50 / 75 / 100 % across the four stations. Replaces
/// PageDots: the eye reads it as the spine of a hardcover instead of
/// pagination chrome. The fill is animated so the line *grows* into
/// place rather than snapping.
struct JourneyProgressHairline: View {
    let stationIndex: Int
    let stationCount: Int

    private var progress: CGFloat {
        guard stationCount > 1 else { return 1 }
        // 0-indexed station → fraction 0.25 / 0.50 / 0.75 / 1.00
        return CGFloat(stationIndex + 1) / CGFloat(stationCount)
    }

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                // Base track — barely-there cream hairline
                Capsule()
                    .fill(Color.brandCream.opacity(0.10))
                    .frame(height: 0.5)

                // Progress fill — coral with a soft glow
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.brandCoral.opacity(0.55),
                                Color.brandCoral.opacity(0.95),
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: max(0, geo.size.width * progress), height: 1)
                    .shadow(color: Color.brandCoral.opacity(0.45), radius: 4)
                    .animation(
                        .spring(response: 0.55, dampingFraction: 0.85),
                        value: progress
                    )
            }
        }
        .frame(height: 1)
    }
}

/// The premium photographic finish layer.
///
///   • A radial vignette darkens the four corners (OLED edge bleed).
///     This pulls the eye into the editorial centre and gives the
///     dark backdrop physical weight.
///   • A 35-mm grain texture sits over the gradient. Without grain
///     the dark plum atmosphere can band on OLED screens; with it,
///     the surface reads "developed photograph" instead of "RGB
///     gradient". Drawn deterministically into a Canvas so it bakes
///     once and doesn't shimmer between frames.
///
/// Both layers are .allowsHitTesting(false) and decorate — they
/// never block input.
struct PremiumOverlay: View {
    var body: some View {
        ZStack {
            // ── Vignette · radial dark wash from corners inward ──
            // Centred bright window of 0% darkening, ramping to ~28%
            // at the corners. Tone is a true black-purple so it
            // marries the brand atmosphere instead of muddying it.
            RadialGradient(
                stops: [
                    .init(color: .clear,                              location: 0.45),
                    .init(color: Color.black.opacity(0.16),           location: 0.85),
                    .init(color: Color.black.opacity(0.34),           location: 1.00),
                ],
                center: .center,
                startRadius: 80,
                endRadius: 720
            )
            .blendMode(.multiply)

            // ── Top edge bleed · matches OLED spec sheets, makes
            //    the status-bar area dissolve into the page so the
            //    eye doesn't catch a horizon line.
            LinearGradient(
                colors: [Color.black.opacity(0.42), .clear],
                startPoint: .top,
                endPoint:   .center
            )
            .frame(maxHeight: 220)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .blendMode(.multiply)

            // ── Bottom edge bleed · same intention at the home bar.
            LinearGradient(
                colors: [.clear, Color.black.opacity(0.36)],
                startPoint: .center,
                endPoint:   .bottom
            )
            .frame(maxHeight: 200)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            .blendMode(.multiply)

            // ── 35-mm grain · ~3,000 sub-pixel dots on a 400×800
            //    canvas, blended .softLight at low alpha. A fixed
            //    SeededGenerator keeps the pattern stable so the
            //    grain never animates between redraws (would read
            //    as TV static instead of film).
            Canvas { ctx, size in
                var rng = LCG(seed: 0x00_BE_57_11)
                let count = Int(size.width * size.height / 900)
                for _ in 0..<count {
                    let x = CGFloat(rng.next01()) * size.width
                    let y = CGFloat(rng.next01()) * size.height
                    let r = 0.32 + CGFloat(rng.next01()) * 0.55
                    let a = 0.020 + Double(rng.next01()) * 0.045
                    let isWarm = rng.next01() < 0.35
                    let dot = Color(
                        white: isWarm ? 0.92 : 0.06
                    ).opacity(a)
                    ctx.fill(
                        Path(ellipseIn: CGRect(x: x, y: y, width: r, height: r)),
                        with: .color(dot)
                    )
                }
            }
            .blendMode(.softLight)
            .opacity(0.85)
            .drawingGroup() // bake the grain so it never re-rolls
        }
    }
}

/// Tiny linear-congruential PRNG. We don't need cryptographic quality —
/// only a deterministic stream of `[0,1)` floats so the grain pattern
/// looks identical every redraw (no shimmer between frames).
private struct LCG {
    var state: UInt64
    init(seed: UInt64) { self.state = seed | 1 }
    mutating func nextRaw() -> UInt64 {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        return state
    }
    mutating func next01() -> Double {
        // Take the high 53 bits → IEEE 754 double in [0,1).
        Double(nextRaw() >> 11) / Double(1 << 53)
    }
}

// MARK: ════════════════════════════════════════════════════════════
//        LOOP MODE · the contemplative scroll
//
//  After the day's first practice is sealed, the four-station journey
//  hands off to this view: a single-content-type infinite vertical
//  scroll. Pure reading — no prayer station, no Amen, no journey
//  structure. Just verses (or affirmations, or quotes) one after the
//  other, each full-viewport-tall, snap-paged like the journey.
//
//  Content type is chosen via the Library's "Continue reading"
//  picker. Auto resolves to whichever pool is largest in the user's
//  current category, so the loop adapts to the catalog. Changing the
//  type rebuilds the loop and scrolls to the top.
// ═══════════════════════════════════════════════════════════════

/// One renderable card inside the loop. Wraps the underlying content
/// model so the same TabView can hold heterogeneous types when needed
/// (Auto resolves to a single type on entry, but the enum keeps the
/// door open for a future "mixed" mode without changing the call-site).
private enum LoopCard: Identifiable, Hashable {
    case verse(Verse)
    case affirmation(Verse)
    case voice(Quote)

    var id: String {
        switch self {
        case .verse(let v):       return "v-\(v.id)"
        case .affirmation(let v): return "a-\(v.id)"
        case .voice(let q):       return "q-\(q.id)"
        }
    }
}

struct LoopReaderView: View {
    @EnvironmentObject private var state: AppState
    @StateObject private var content = ContentService.shared

    var onProfileTap: () -> Void = {}
    var onLibraryTap: () -> Void = {}
    var onPaywallTap: () -> Void = {}
    var onSaveTap:    () -> Void = {}

    /// Exit the loop and hand control back to the four-station journey.
    /// Wired by `ReaderView` to flip `inLoopMode` back to `false`.
    /// Surfaced in the UI as a "completion pill" that appears after
    /// the user has read enough cards to feel meaningful.
    var onExit: () -> Void = {}

    /// The materialised loop sequence. Rebuilt whenever the loop type
    /// changes, or the category does. Long enough that a casual reader
    /// won't reach the end in one sitting; if they do, `appendIfNearEnd`
    /// extends it on the fly.
    @State private var cards: [LoopCard] = []
    @State private var index: Int = 0

    /// Cycle a pool to a comfortable length so snap-scrolling feels
    /// "endless" without a literal infinite-scroll machine. 80 is
    /// roughly an hour of slow contemplative scrolling — enough that
    /// any further extension is academic.
    private let initialLength = 80

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Loop atmosphere — a single, deeper plum that doesn't
                // shift per card. The journey's per-station crossfades
                // would be jittery here; the loop wants one steady
                // room to read in.
                loopBackdrop
                    .ignoresSafeArea()

                PremiumOverlay()
                    .ignoresSafeArea()
                    .allowsHitTesting(false)

                if cards.isEmpty {
                    // Defensive: if the catalog is somehow empty in this
                    // category, drop a soft placeholder so the screen
                    // doesn't read as broken.
                    Text("Stay still.")
                        .font(.brandDisplay(size: 28))
                        .foregroundStyle(Color.brandCreamWarm.opacity(0.6))
                } else {
                    verticalLoopPager(size: geo.size)
                }

                // ── Profile (top-left) ──
                CircularGlassButton(systemName: "person", action: onProfileTap)
                    .opacity(0.78)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .padding(.leading, 22)
                    .padding(.top, geo.safeAreaInsets.top + 14)

                // ── Crown (top-right) — paywall stays reachable ──
                CircularGlassButton(systemName: "crown.fill", large: true, action: onPaywallTap)
                    .opacity(0.78)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                    .padding(.trailing, 22)
                    .padding(.top, geo.safeAreaInsets.top + 14)

                // ── Library (bottom-left) — re-entry to the picker ──
                CircularGlassButton(systemName: "books.vertical.fill", action: onLibraryTap)
                    .opacity(0.72)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
                    .padding(.leading, 22)
                    .padding(.bottom, geo.safeAreaInsets.bottom + 22)

                // ── Bottom-centered share / heart row ──
                // The loop is contemplative reading — saving a verse
                // you encounter is the same gesture as on the journey,
                // so the same row lives here. Only meaningful for verse
                // and affirmation cards (both backed by the Verse
                // model); voices show share alone.
                loopActionRow
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                    .padding(.bottom, geo.safeAreaInsets.bottom + 110)

                // ── Completion pill (top-centre) ──
                // Premium-app heuristic: long scroll surfaces should
                // surface a soft "you're done" affordance once the
                // user has had enough. Appears after card 5 (one
                // meaningful session's worth of reading), centred
                // between the profile and crown chips so it can't
                // overlap them. Tapping returns to the journey.
                completionPill
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                    .padding(.top, geo.safeAreaInsets.top + 18)
                    .animation(BrandAnimation.medium, value: index >= 5)
            }
        }
        .onAppear { rebuild(scrollToTop: true) }
        // Rebuild when the user picks a new loop type from the library.
        .onChange(of: state.loopType) { _ in
            rebuild(scrollToTop: true)
        }
        // Rebuild when the category changes — content pool changes too.
        .onChange(of: state.category) { _ in
            rebuild(scrollToTop: true)
        }
        // Soft haptic on each crossing — same vocabulary as the journey,
        // intensity lifted slightly because the loop has no other beats.
        .onChange(of: index) { newIndex in
            let gen = UIImpactFeedbackGenerator(style: .soft)
            gen.prepare()
            gen.impactOccurred(intensity: 0.55)
            appendIfNearEnd(currentIndex: newIndex)
        }
    }

    // MARK: - Loop bottom row (share + heart)
    //
    // MARK: - Completion pill
    //
    // A small dark-glass capsule at the top of the loop that says
    // "today's stillness is sealed". Tapping returns the user to the
    // four-station journey (the day's practice has already been
    // completed, so the journey reads as "free reading" not "another
    // ritual"). Appears only after the user has paged through 5+
    // cards — the loop's first beats stay uninterrupted.

    @ViewBuilder
    private var completionPill: some View {
        if index >= 5 {
            Button(action: onExit) {
                HStack(spacing: 8) {
                    Text("Today's stillness is sealed")
                        .font(.brandBody(size: 13))
                        .italic()
                    Image(systemName: "chevron.down")
                        .font(.system(size: 10, weight: .light))
                }
                .foregroundStyle(Color.brandCream.opacity(0.85))
                .padding(.horizontal, 16)
                .padding(.vertical, 9)
                .background(
                    Capsule()
                        .fill(Color(red: 0x18/255, green: 0x16/255, blue: 0x1A/255).opacity(0.65))
                )
                .overlay(
                    Capsule()
                        .strokeBorder(Color.brandWarmGlow.opacity(0.35), lineWidth: 0.5)
                )
                .shadow(color: Color.brandWarmGlow.opacity(0.18), radius: 10)
            }
            .buttonStyle(.plain)
            .transition(.opacity.combined(with: .move(edge: .top)))
            .accessibilityLabel("Today's stillness is sealed. Exit to the journey.")
        }
    }

    // Same vocabulary as the journey's `centeredGlassRow`, but the
    // share text and heart-state are derived from whichever card is
    // currently on screen (verse / affirmation / voice).

    @ViewBuilder
    private var loopActionRow: some View {
        let card = currentCard
        HStack(spacing: 32) {
            ShareLink(item: shareText(for: card),
                      subject: Text(shareSubject(for: card))) {
                Image(systemName: "square.and.arrow.up")
                    .font(.system(size: 17, weight: .regular))
                    .foregroundStyle(Color.brandCream)
                    .frame(width: 44, height: 44)
                    .background(
                        Circle().fill(Color(red: 0x18/255,
                                            green: 0x16/255,
                                            blue: 0x1A/255).opacity(0.45))
                    )
                    .overlay(
                        Circle().strokeBorder(Color.white.opacity(0.14), lineWidth: 1)
                    )
                    .shadow(color: .black.opacity(0.18), radius: 6, y: 2)
            }

            // Heart only for verse-backed cards. Quotes don't live in
            // the saved-verses set, so the heart is hidden on .voice.
            if savableVerseID(for: card) != nil {
                CircularGlassButton(systemName: heartIconName(for: card)) {
                    onSaveTap()
                }
            }
        }
    }

    private var currentCard: LoopCard? {
        guard !cards.isEmpty, index < cards.count else { return nil }
        return cards[index]
    }

    private func savableVerseID(for card: LoopCard?) -> String? {
        switch card {
        case .verse(let v), .affirmation(let v): return v.id
        case .voice, .none: return nil
        }
    }

    private func heartIconName(for card: LoopCard?) -> String {
        guard let id = savableVerseID(for: card) else { return "heart" }
        return state.savedVerseIDs.contains(id) ? "heart.fill" : "heart"
    }

    private func shareText(for card: LoopCard?) -> String {
        switch card {
        case .verse(let v):
            return "\"\(v.verse)\"\n\n— \(v.reference)\n\nfrom bestill — a quiet place each day"
        case .affirmation(let v):
            return "— I say —\n\n\(v.affirmation)\n\nfrom bestill — a quiet place each day"
        case .voice(let q):
            return "\"\(q.text)\"\n\n— \(q.author)\n\nfrom bestill — a quiet place each day"
        case .none:
            return "from bestill — a quiet place each day"
        }
    }

    private func shareSubject(for card: LoopCard?) -> String {
        switch card {
        case .verse(let v), .affirmation(let v): return v.reference
        case .voice(let q): return q.author
        case .none: return "bestill"
        }
    }

    // MARK: - Vertical pager (same rotation trick as the journey)

    @ViewBuilder
    private func verticalLoopPager(size: CGSize) -> some View {
        TabView(selection: $index) {
            ForEach(Array(cards.enumerated()), id: \.offset) { (i, card) in
                loopCardView(card)
                    .frame(width: size.width, height: size.height)
                    .rotationEffect(.degrees(-90))
                    .tag(i)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .frame(width: size.height, height: size.width)
        .rotationEffect(.degrees(90))
        .position(x: size.width / 2, y: size.height / 2)
    }

    @ViewBuilder
    private func loopCardView(_ card: LoopCard) -> some View {
        switch card {
        case .verse(let v):
            VerseStationView(verse: v)
        case .affirmation(let v):
            AffirmationStationView(verse: v)
                .id(v.id) // re-trigger arrive animation per card
        case .voice(let q):
            QuoteStationView(quote: q)
        }
    }

    // MARK: - Backdrop
    //
    // One deep plum room, with the same coral sunrise halo near the
    // top edge that anchors the journey. Steady — no per-card shifts.

    private var loopBackdrop: some View {
        ZStack {
            LinearGradient(
                stops: [
                    .init(color: Color(red: 0x1F/255, green: 0x18/255, blue: 0x18/255), location: 0.0),
                    .init(color: Color(red: 0x14/255, green: 0x10/255, blue: 0x14/255), location: 1.0),
                ],
                startPoint: .top, endPoint: .bottom
            )
            RadialGradient(
                colors: [Color.brandCoral.opacity(0.22), .clear],
                center: UnitPoint(x: 0.5, y: 0.18),
                startRadius: 30, endRadius: 320
            )
            .blur(radius: 40)
            .opacity(0.55)
        }
    }

    // MARK: - Sequence building

    /// Resolve `state.loopType` to a concrete card-producing closure
    /// over the filtered pool, then materialise `initialLength` cards.
    private func rebuild(scrollToTop: Bool) {
        let resolved = resolveType(state.loopType)
        cards = makeCards(for: resolved, length: initialLength)
        if scrollToTop { index = 0 }
    }

    /// Auto picks whichever pool has the most entries in the current
    /// category — verses for most catalogs, but the rule lets the
    /// catalog editors shift the default by adjusting counts alone.
    private func resolveType(_ requested: LoopType) -> LoopType {
        guard requested == .auto else { return requested }

        let v = poolCount(.verses)
        let a = poolCount(.affirmations)
        let q = poolCount(.voices)
        let max = Swift.max(v, Swift.max(a, q))
        if max == 0 { return .verses } // empty catalog → safe default
        if v == max { return .verses }
        if a == max { return .affirmations }
        return .voices
    }

    private func poolCount(_ type: LoopType) -> Int {
        switch type {
        case .auto, .verses, .affirmations:
            // Both verses and affirmations live on the Verse model;
            // affirmations only count if the string is non-empty.
            let pool = filteredVerses
            if type == .affirmations {
                return pool.filter { !$0.affirmation.trimmingCharacters(in: .whitespaces).isEmpty }.count
            }
            return pool.count
        case .voices:
            return filteredQuotes.count
        }
    }

    private var filteredVerses: [Verse] {
        guard let cat = state.category else { return content.verses }
        let m = content.verses.filter { $0.category == cat }
        return m.isEmpty ? content.verses : m
    }

    private var filteredQuotes: [Quote] {
        guard let cat = state.category else { return content.quotes }
        let m = content.quotes.filter { $0.category == cat }
        return m.isEmpty ? content.quotes : m
    }

    /// Build a sequence of `length` cards by cycling the appropriate
    /// pool. Resolved type is guaranteed non-`.auto` here.
    private func makeCards(for type: LoopType, length: Int) -> [LoopCard] {
        switch type {
        case .auto, .verses:
            let pool = filteredVerses
            guard !pool.isEmpty else { return [] }
            return (0..<length).map { .verse(pool[$0 % pool.count]) }
        case .affirmations:
            let pool = filteredVerses.filter {
                !$0.affirmation.trimmingCharacters(in: .whitespaces).isEmpty
            }
            guard !pool.isEmpty else { return [] }
            return (0..<length).map { .affirmation(pool[$0 % pool.count]) }
        case .voices:
            let pool = filteredQuotes
            guard !pool.isEmpty else { return [] }
            return (0..<length).map { .voice(pool[$0 % pool.count]) }
        }
    }

    /// Extends the loop when the user nears the bottom so the scroll
    /// stays "endless" without ever pre-allocating a giant array.
    private func appendIfNearEnd(currentIndex: Int) {
        guard currentIndex >= cards.count - 8 else { return }
        let resolved = resolveType(state.loopType)
        let more = makeCards(for: resolved, length: initialLength)
        cards.append(contentsOf: more)
    }
}

#Preview {
    ReaderView()
        .environmentObject(AppState())
}
