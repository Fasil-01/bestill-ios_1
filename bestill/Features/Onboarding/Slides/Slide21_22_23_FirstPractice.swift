//
//  Slide21_22_23_FirstPractice.swift
//  bestill · Onboarding · Slide 20 of 34 (the first practice)
//
//  A single onboarding slide that stages the actual reader journey —
//  vertical-paged through verse, affirmation, voice, and prayer
//  stations using the same rotation-trick TabView the live reader
//  uses. The user experiences the four-station rhythm exactly as
//  it will appear post-onboarding, complete with journey spine,
//  premium-finish overlay, station crossfade backdrops, and the
//  swipe coach on Station 1. Tapping Amen on Station 4 advances
//  the onboarding flow to the celebration slide that follows.
//
//  No onboarding chrome is shown here on purpose — no progress bar,
//  no eyebrow, no Continue capsule — because the practice is meant
//  to read as a preview of the real journey, not a tutorial card.
//  The only escape hatch is a small back chip in the top-left,
//  matching the rest of onboarding's header style, so the user can
//  return to the prior slide (Practice Shape) if they need to.
//

import SwiftUI
import UIKit

// MARK: ════════════════════════════════════════════════════════════════
//  Slide 21 · The first practice (vertical journey, step 20 of 34)
// ══════════════════════════════════════════════════════════════════════

struct Slide21_FirstPractice: View {
    @EnvironmentObject private var state: AppState
    @StateObject private var content = ContentService.shared

    var onBack: () -> Void
    var onNext: () -> Void

    /// 0…3 — the active station inside the practice journey. Mirrors
    /// the live reader's `stationIndex`.
    @State private var stationIndex: Int = 0

    private let stationCount = 4

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // ── Per-station backdrop ──
                // Same warm-plum → indigo crossfade vocabulary the
                // live reader uses, so the practice doesn't feel like
                // a separate room. Animation duration matches the
                // reader (0.55s ease-in-out).
                practiceBackdrop(for: stationIndex)
                    .ignoresSafeArea()
                    .animation(.easeInOut(duration: 0.55), value: stationIndex)

                // ── Premium photographic finish ──
                PremiumOverlay()
                    .ignoresSafeArea()
                    .allowsHitTesting(false)

                // ── Coral journey-spine (golden-ratio inverse, 38.2%)
                JourneySpine()
                    .allowsHitTesting(false)

                // ── The four stations, vertically paged ──
                verticalPager(size: geo.size)

                // ── Top progress hairline (4 segments) ──
                JourneyProgressHairline(
                    stationIndex: stationIndex,
                    stationCount: stationCount
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .padding(.horizontal, 86)
                .padding(.top, geo.safeAreaInsets.top + 26)

                // ── Back chip (top-left) — escape hatch ──
                // Matches the OnboardingHeader's back chip exactly so
                // the affordance feels continuous with the rest of
                // onboarding even though the chrome is otherwise
                // suppressed.
                backChip
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .padding(.leading, 22)
                    .padding(.top, geo.safeAreaInsets.top + 14)

                // ── Swipe coach on Station 1 ──
                // Always visible during the onboarding practice — this
                // is the moment the gesture is taught. Once the user
                // advances past Station 1, the persisted flag fires
                // (in `onChange(of: stationIndex)` below), so the
                // coach won't appear again in the live reader.
                if stationIndex == 0 {
                    JourneySwipeCoach()
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                        .padding(.bottom, geo.safeAreaInsets.bottom + 56)
                        .transition(.opacity)
                        .allowsHitTesting(false)
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    // MARK: Vertical pager (rotation-trick, identical to the reader)

    @ViewBuilder
    private func verticalPager(size: CGSize) -> some View {
        TabView(selection: $stationIndex) {
            ForEach(0..<stationCount, id: \.self) { i in
                practiceStation(at: i)
                    .frame(width: size.width, height: size.height)
                    .rotationEffect(.degrees(-90))
                    .tag(i)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .frame(width: size.height, height: size.width)
        .rotationEffect(.degrees(90))
        .position(x: size.width / 2, y: size.height / 2)
        .onChange(of: stationIndex) { newIndex in
            // Soft haptic on each crossing.
            let gen = UIImpactFeedbackGenerator(style: .soft)
            gen.prepare()
            gen.impactOccurred(intensity: 0.6)

            // First time the user advances past Station 1, persist the
            // swipe-coach-shown flag so the live reader doesn't show
            // the coach again. The teaching moment is the onboarding
            // practice; the live reader is where the gesture lives.
            if newIndex > 0 && !state.onboarding.swipeCoachShown {
                withAnimation(.easeInOut(duration: 0.45)) {
                    state.onboarding.swipeCoachShown = true
                }
            }
        }
    }

    // MARK: Station picker
    //
    // Reuses the four real station views (`VerseStationView`,
    // `AffirmationStationView`, `QuoteStationView`,
    // `PrayerStationView`) from the live reader. They take the same
    // models and render identically — the only difference here is
    // the source verse/quote (a fixed onboarding pairing, below) and
    // the Amen handler, which advances the onboarding flow instead
    // of opening the streak overlay.

    @ViewBuilder
    private func practiceStation(at index: Int) -> some View {
        switch index {
        case 0:
            VerseStationView(verse: practiceVerse, hideDownCue: true)
        case 1:
            AffirmationStationView(verse: practiceVerse)
                .id(practiceVerse.id)   // re-trigger arrival animations
        case 2:
            QuoteStationView(quote: practiceQuote)
        case 3:
            PrayerStationView(
                prayer: practiceVerse.prayer,
                onAmen: handleAmen
            )
        default:
            Color.clear
        }
    }

    // MARK: Back chip

    private var backChip: some View {
        Button(action: onBack) {
            Image(systemName: "chevron.left")
                .font(.system(size: 15, weight: .regular))
                .foregroundStyle(Color.brandCream)
                .frame(width: 36, height: 36)
                .background(
                    Circle().fill(Color(red: 0x18/255,
                                        green: 0x16/255,
                                        blue: 0x1A/255).opacity(0.45))
                )
                .overlay(
                    Circle().strokeBorder(Color.white.opacity(0.14), lineWidth: 1)
                )
        }
    }

    // MARK: Amen handler
    //
    // The live reader's PrayerStationView fires a medium haptic on
    // tap; we keep that here because the gesture should feel the
    // same whether the user is in onboarding or post-onboarding. The
    // 0.35s pause before advancing matches what the reader uses
    // before the streak overlay so the haptic registers cleanly.

    private func handleAmen() {
        let gen = UIImpactFeedbackGenerator(style: .medium)
        gen.prepare()
        gen.impactOccurred(intensity: 0.85)

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
            onNext()
        }
    }

    // MARK: Practice content sourcing

    /// Use the verse the catalog explicitly tagged for onboarding
    /// (Psalm 46:10), falling back to the placeholder which carries
    /// the same text and brand-aligned prayer/affirmation. The fall-
    /// back keeps the slide functional even if the bundled JSON
    /// fails to decode for some reason.
    private var practiceVerse: Verse {
        content.verses.first(where: { $0.isOnboardingVerse }) ?? .placeholder
    }

    /// First quote in the catalog — the user will meet a different
    /// one each day in the live reader; here we only need a
    /// representative voice from the tradition. Falls back to
    /// Augustine's "restless heart" placeholder if the catalog is
    /// empty.
    private var practiceQuote: Quote {
        content.quotes.first ?? .placeholder
    }

    // MARK: Backdrop atmospheres
    //
    // Lifted from the live reader's `stationBackdrop(for:)`. Kept
    // inline rather than extracted to a shared helper because the
    // reader's version is private and the gradients are short
    // enough that two copies are easier to maintain than a public
    // dependency that crosses files.

    @ViewBuilder
    private func practiceBackdrop(for index: Int) -> some View {
        switch index {
        case 0:
            ZStack {
                LinearGradient(
                    stops: [
                        .init(color: Color(red: 0x2A/255, green: 0x1F/255, blue: 0x1A/255), location: 0),
                        .init(color: Color(red: 0x22/255, green: 0x18/255, blue: 0x12/255), location: 1),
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
        case 1:
            ZStack {
                LinearGradient(
                    stops: [
                        .init(color: Color(red: 0x1F/255, green: 0x18/255, blue: 0x20/255), location: 0),
                        .init(color: Color(red: 0x1B/255, green: 0x14/255, blue: 0x22/255), location: 1),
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
        case 2:
            ZStack {
                LinearGradient(
                    stops: [
                        .init(color: Color(red: 0x1A/255, green: 0x16/255, blue: 0x26/255), location: 0),
                        .init(color: Color(red: 0x16/255, green: 0x12/255, blue: 0x22/255), location: 1),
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
        case 3:
            ZStack {
                LinearGradient(
                    stops: [
                        .init(color: Color(red: 0x12/255, green: 0x0E/255, blue: 0x1A/255), location: 0),
                        .init(color: Color(red: 0x0A/255, green: 0x08/255, blue: 0x10/255), location: 1),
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
}
