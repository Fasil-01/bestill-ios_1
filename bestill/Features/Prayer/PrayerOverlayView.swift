//
//  PrayerOverlayView.swift
//  bestill · Phase 2 · Prayer
//
//  Full-screen takeover. The "PRAYER" eyebrow sits above the brand mark;
//  below, the prayer types itself out one character at a time
//  (~32 ms / char, 90 ms after punctuation). A blinking warm-glow caret
//  trails the typed text while the typewriter is still running, mirroring
//  the prototype's `.prayer-text::after` cursor.
//
//  Tap the text to skip the typewriter; tap Amen to seal it.
//
//  Hitting Amen :
//   1. advances the streak (if first completion of the day)
//   2. marks today's current moment as completed
//   3. bumps the position cursors so tomorrow's content is fresh
//   4. calls back into the reader so it can show the streak overlay
//

import SwiftUI

struct PrayerOverlayView: View {

    let prayer: String
    /// Called when the user taps Amen, after streak advancement.
    /// The reader uses this to dismiss the prayer + show the streak overlay.
    var onAmen: () -> Void

    @EnvironmentObject private var state: AppState
    @Environment(\.dismiss) private var dismiss

    @State private var typed: String = ""
    @State private var typewriter: Task<Void, Never>?
    @State private var caretVisible: Bool = true
    @State private var typingDone: Bool = false

    var body: some View {
        ZStack {
            // Backdrop
            Color.brandPlumDeep.ignoresSafeArea()
            Color.brandSunriseGlow.ignoresSafeArea()
                .opacity(0.7)

            VStack(spacing: 0) {
                Spacer()

                BrandMark(size: 32, breathing: true)
                    .padding(.bottom, 14)

                // Eyebrow uses cream not brandAccent — matches the
                // prototype's `.prayer-label` (cream at 0.62 opacity).
                BrandEyebrow(text: "Prayer", color: .brandCream.opacity(0.62))
                    .padding(.horizontal, 80)
                    .padding(.bottom, 38)

                // Typed prayer with a hairline caret while typing.
                // Per `.prayer-text` the body is italic Cormorant 19pt.
                // The caret per `.prayer-caret` is a 1.5pt-wide bar
                // (currentColor at 0.65 opacity) — rendered here as a
                // tall thin "|" glyph rather than the heavier ▍ block.
                ZStack(alignment: .center) {
                    (Text(typed)
                        .foregroundColor(.brandCream)
                     + Text(typingDone ? "" : "\u{2009}|")
                        .foregroundColor(.brandCream.opacity(caretVisible ? 0.65 : 0.0)))
                        .font(.brandDisplay(size: 19))
                        .multilineTextAlignment(.center)
                        .lineSpacing(8)
                        .padding(.horizontal, 38)
                        .shadow(color: .black.opacity(0.45), radius: 10, y: 1)
                }
                .frame(maxWidth: .infinity)
                .onTapGesture { skip() }

                Spacer()

                // Amen — dark glass pill with two cream hairlines
                // flanking the word, per `.amen-btn::before/after` which
                // are 16×1pt cream lines at 0.5 opacity. NOT the
                // warm-glow Pray pill (that's reserved for the reader
                // and onboarding's celebratory CTAs).
                Button(action: tapAmen) {
                    HStack(spacing: 14) {
                        Rectangle()
                            .fill(Color.brandCream.opacity(0.5))
                            .frame(width: 16, height: 1)
                        Text("Amen")
                            .font(.brandDisplay(size: 18))
                            .foregroundStyle(Color.brandCream)
                        Rectangle()
                            .fill(Color.brandCream.opacity(0.5))
                            .frame(width: 16, height: 1)
                    }
                    .padding(.horizontal, 52)
                    .padding(.vertical, 15)
                    .background(
                        Capsule().fill(Color.brandAccent.opacity(0.32))
                            .background(.ultraThinMaterial, in: Capsule())
                    )
                    .overlay(
                        Capsule().strokeBorder(Color.white.opacity(0.20), lineWidth: 1)
                    )
                    .shadow(color: .black.opacity(0.35), radius: 18, y: 4)
                }
                .padding(.bottom, 40)
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            startTypewriter()
            startCaretBlink()
        }
        .onDisappear { typewriter?.cancel() }
    }

    // MARK: - Typewriter

    private func startTypewriter() {
        typewriter?.cancel()
        typingDone = false
        typewriter = Task { @MainActor in
            typed = ""
            for ch in prayer {
                if Task.isCancelled { return }
                typed.append(ch)
                let delay: UInt64 = ch.isPunctuation ? 90_000_000 : 32_000_000
                try? await Task.sleep(nanoseconds: delay)
            }
            typingDone = true
        }
    }

    private func skip() {
        typewriter?.cancel()
        typed = prayer
        typingDone = true
    }

    /// Soft 0.95 ↔ 0.0 caret blink at ~1.1s per cycle. Stops when
    /// `typingDone` flips true.
    private func startCaretBlink() {
        withAnimation(.easeInOut(duration: 0.55).repeatForever(autoreverses: true)) {
            caretVisible.toggle()
        }
    }

    // MARK: - Amen

    private func tapAmen() {
        // Streak advancement (with grace-period forgiveness for a single
        // missed day) lives in `StreakService` so the rules are testable
        // and shared with any future completion surface.
        StreakService.recordCompletion(moment: state.currentMoment(), in: state)
        bumpContent()
        onAmen()
    }

    /// Bump position cursors so tomorrow's content is fresh.
    /// Using +1 (not +3) means the same triptych spreads across all
    /// three moments of the next day, which keeps content density
    /// reasonable for a small dataset.
    private func bumpContent() {
        state.versePos += 1
        state.quotePos += 1
        state.wordPos  += 1
    }
}

#Preview {
    PrayerOverlayView(prayer: Verse.placeholder.prayer, onAmen: {})
        .environmentObject(AppState())
}
