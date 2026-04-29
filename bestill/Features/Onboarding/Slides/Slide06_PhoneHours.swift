//
//  Slide06_PhoneHours.swift
//  bestill · Onboarding · Slide 6 of 36
//
//  Self-reported phone hours per day, sliding from 0 to 12. The number
//  rolls live above the track. Slide 7 reads this back to the user as
//  part of the "looking for stillness inside a phone-saturated life"
//  reflection.
//
//  The slider is hand-built. SwiftUI's stock `Slider` doesn't expose
//  enough hooks to re-skin the track + thumb in one passthrough, so a
//  capsule track + coral fill + white-squircle thumb is composed from
//  primitives. Tap-anywhere-to-jump and continuous drag both work
//  because the gesture sits on the whole row.
//

import SwiftUI

// MARK: ════════════════════════════════════════════════════════════════
//  The slide
// ══════════════════════════════════════════════════════════════════════

struct Slide06_PhoneHours: View {
    @EnvironmentObject private var state: AppState

    var onBack: () -> Void
    var onSkip: () -> Void
    var onNext: () -> Void

    private var hours: Double {
        Double(state.onboarding.phoneHours ?? 4)
    }

    var body: some View {
        OnboardingSlideContainer(
            step: 7,
            canSkip: true,
            hintAfter: "tap to continue",
            hasSelection: state.onboarding.phoneHours != nil,
            ctaEnabled: true,
            onBack: onBack,
            onSkip: onSkip,
            onContinue: onNext
        ) {
            VStack(spacing: 26) {
                Spacer()

                OnboardingTitle(
                    text: "How many hours a day are\nyou on your phone?",
                    size: 28
                )

                OnboardingSubtitle(text: "Honest estimate — just us here.")

                readout
                slider

                Spacer()
            }
            .onAppear { seedDefaultIfNeeded() }
        }
    }

    /// Big italic display number + small mono-caps unit, baseline-aligned
    /// so the unit reads as a footnote rather than competing with the
    /// number.
    private var readout: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text("\(Int(hours))")
                .font(.brandDisplay(size: 56))
                .foregroundStyle(Color.brandCream)
            Text("HRS/DAY")
                .font(.brandKicker(size: 11))
                .tracking(BrandTracking.label)
                .foregroundStyle(Color.brandAccent.opacity(0.95))
        }
        .padding(.top, 14)
    }

    private var slider: some View {
        CoralSlider(
            value: Binding(
                get: { hours },
                set: { state.onboarding.phoneHours = Int($0.rounded()) }
            ),
            range: 0...12
        )
        .padding(.horizontal, 32)
        .padding(.top, 4)
    }

    /// Default to 4 hours so the readout doesn't show "0" before the
    /// user has touched the track. 4 is roughly the median.
    private func seedDefaultIfNeeded() {
        if state.onboarding.phoneHours == nil {
            state.onboarding.phoneHours = 4
        }
    }
}

// MARK: ════════════════════════════════════════════════════════════════
//  CoralSlider — a hand-built track + fill + squircle thumb
// ══════════════════════════════════════════════════════════════════════

/// A single-thumb slider styled in the brand's vocabulary: dim cream
/// track, coral fill from the leading edge to the thumb, white squircle
/// thumb with a coral hairline border. Tapping the track jumps the
/// thumb; dragging keeps the value in sync continuously.
struct CoralSlider: View {
    @Binding var value: Double
    var range: ClosedRange<Double>

    // Hardcoded sizing — the slider only ever appears at this scale
    // (slide 6) so there's no need to parameterise.
    private let trackHeight: CGFloat = 6
    private let thumbSize: CGFloat   = 26

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                trackAndFill(width: geo.size.width)
                thumb(at: thumbX(in: geo.size.width))
            }
            .contentShape(Rectangle())
            .gesture(dragGesture(width: geo.size.width))
        }
        .frame(height: thumbSize)
    }

    // MARK: Subviews

    private func trackAndFill(width: CGFloat) -> some View {
        ZStack(alignment: .leading) {
            Capsule()
                .fill(Color.brandCream.opacity(0.12))
                .frame(height: trackHeight)
            Capsule()
                .fill(Color.brandCoral.opacity(0.85))
                .frame(width: max(thumbSize / 2, width * pct), height: trackHeight)
                .shadow(color: Color.brandCoral.opacity(0.18), radius: 10)
        }
        .frame(height: thumbSize)
    }

    private func thumb(at x: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(Color.white)
            .frame(width: thumbSize, height: thumbSize)
            .shadow(color: .black.opacity(0.32), radius: 6, y: 2)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .strokeBorder(Color.brandCoral.opacity(0.35), lineWidth: 0.5)
            )
            .offset(x: x)
    }

    // MARK: Gesture + math

    /// Live drag binding. `minimumDistance: 0` makes a tap on the track
    /// behave like a one-shot jump.
    private func dragGesture(width: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { g in
                let raw = g.location.x / width
                let clamped = min(1, max(0, raw))
                value = range.lowerBound + clamped * span
            }
    }

    private var pct: CGFloat {
        CGFloat((value - range.lowerBound) / span)
    }

    private var span: Double {
        range.upperBound - range.lowerBound
    }

    private func thumbX(in width: CGFloat) -> CGFloat {
        max(0, min(width - thumbSize, (width - thumbSize) * pct))
    }
}

#Preview {
    Slide06_PhoneHours(onBack: {}, onSkip: {}, onNext: {})
        .environmentObject(AppState())
        .background(Color.brandPlumGradient)
        .preferredColorScheme(.dark)
}
