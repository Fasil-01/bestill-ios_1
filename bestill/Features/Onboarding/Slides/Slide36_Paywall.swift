//
//  Slide36_Paywall.swift
//  bestill · Onboarding · Slide 36 of 36 (the final slide)
//
//  The trial offer. A 3-step timeline (today / 2 days / 3 days)
//  above a clear price line, the warm-glow "Start for free" Pray
//  pill, and a quiet "Continue free" text link beneath. Tapping
//  either CTA completes onboarding; only "Start for free" reports
//  `startedTrial = true` so the controller can prime the user's
//  subscription record before handing over to the reader.
//
//  Custom layout — does not use `OnboardingSlideContainer`. The
//  paywall has its own footer (price + reassurance + two CTAs) and
//  shouldn't render the container's standard hint + Continue capsule
//  at the bottom.
//

import SwiftUI

struct Slide36_Paywall: View {
    @EnvironmentObject private var state: AppState

    var onBack: () -> Void

    /// Called when the user taps either CTA. `startedTrial` is true
    /// for "Start for free", false for "Continue free".
    var onComplete: (_ startedTrial: Bool) -> Void

    var body: some View {
        VStack(spacing: 0) {
            OnboardingProgressBar(step: 34, total: 34)
                .padding(.horizontal, 16)

            OnboardingHeader(
                canGoBack:  true,
                canSkip:    false,
                step:       34,
                totalSteps: 34,
                onBack:     onBack
            )

            paywallBody
        }
    }

    // MARK: Paywall body

    private var paywallBody: some View {
        VStack(spacing: 0) {
            Spacer().frame(height: 12)

            BrandEyebrow(text: "bestill · plus")
                .padding(.horizontal, 80)

            heroTitle
            reassuranceCaption

            Spacer().frame(height: 28)

            timeline
                .padding(.horizontal, 30)

            Spacer()

            priceLine
            reassuranceKicker
            primaryCTA
            secondaryCTA
        }
    }

    // MARK: Top copy

    private var heroTitle: some View {
        Text("We will remind you\nbefore your trial ends.")
            .font(.brandDisplay(size: 28))
            .italic()
            .foregroundStyle(Color.brandCream)
            .multilineTextAlignment(.center)
            .lineSpacing(3)
            .padding(.horizontal, 30)
            .padding(.top, 22)
    }

    private var reassuranceCaption: some View {
        Text("Nothing will be charged today.\nQuiet access, with no surprises.")
            .font(.brandBody(size: 15))
            .italic()
            .foregroundStyle(Color.brandAccent.opacity(0.95))
            .multilineTextAlignment(.center)
            .padding(.top, 12)
            .padding(.horizontal, 36)
    }

    // MARK: Timeline
    //
    // Three steps, the first two with a connector hairline beneath
    // the icon disc so the trio reads as a single sequence rather
    // than three independent rows.

    private var timeline: some View {
        VStack(alignment: .leading, spacing: 22) {
            TimelineStep(
                icon:      "lock.open.fill",
                title:     "Today",
                text:      "Full access — all three moments, every verse, every word. Completely free.",
                connector: true
            )
            TimelineStep(
                icon:      "bell.fill",
                title:     "In 2 days",
                text:      "A gentle reminder before your trial ends.",
                connector: true
            )
            TimelineStep(
                icon:      "sparkles",
                title:     "In 3 days",
                text:      "Your practice continues at $29.99/year, unless you cancel before.",
                connector: false
            )
        }
    }

    // MARK: Price + reassurance

    /// "$2.50/month, billed yearly as $29.99" with both numerals in
    /// warm-glow so the eye lands on what the user will be charged
    /// rather than on the surrounding marketing copy.
    private var priceLine: some View {
        Group {
            Text("$2.50")
                .foregroundColor(Color.brandWarmGlow)
            + Text("/month, billed yearly as ")
                .foregroundColor(Color.brandCream.opacity(0.78))
            + Text("$29.99")
                .foregroundColor(Color.brandWarmGlow)
        }
        .font(.brandDisplay(size: 18))
        .multilineTextAlignment(.center)
    }

    private var reassuranceKicker: some View {
        Text("CANCEL ANYTIME · 3 DAYS FREE")
            .font(.brandKicker(size: 10))
            .tracking(BrandTracking.label)
            .foregroundStyle(Color.brandAccent.opacity(0.95))
            .padding(.top, 6)
    }

    // MARK: CTAs

    /// Warm-glow Pray pill, full-width inside 30pt horizontal gutters.
    /// The most important conversion in the entire app uses the
    /// brand's canonical primary action chrome — same affordance the
    /// user met on Slide 1's "Begin".
    private var primaryCTA: some View {
        Button {
            onComplete(true)
        } label: {
            Text("Start for free")
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(PrayPillButtonStyle(label: "Start for free", fontSize: 17))
        .padding(.horizontal, 30)
        .padding(.top, 18)
    }

    /// Quiet escape hatch. Italic 14pt brandAccent at 0.95, plain
    /// button style — deliberately subordinate to the Pray pill
    /// above without hiding the option.
    private var secondaryCTA: some View {
        Button {
            onComplete(false)
        } label: {
            Text("Continue free")
                .font(.brandBody(size: 14))
                .italic()
                .foregroundStyle(Color.brandAccent.opacity(0.95))
                .padding(.vertical, 14)
        }
        .buttonStyle(.plain)
    }
}

// MARK: ════════════════════════════════════════════════════════════════
//  TimelineStep
// ══════════════════════════════════════════════════════════════════════

/// One row in the trial-timeline trio. Coral→warm-glow gradient disc
/// with an SF icon at 14pt light, optionally followed by a 1pt
/// connector line that reaches down to the next disc. The text
/// column carries an 18pt semibold title and a 14.5pt italic body
/// at 70% cream, with `.fixedSize` so longer bodies wrap rather
/// than truncate.
private struct TimelineStep: View {
    let icon: String
    let title: String
    let text: String
    let connector: Bool

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            iconColumn
            textColumn
            Spacer()
        }
    }

    private var iconColumn: some View {
        VStack(spacing: 0) {
            iconDisc
            if connector { connectorLine }
        }
    }

    private var iconDisc: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color.brandWarmGlow, Color.brandCoral],
                        startPoint: .topLeading,
                        endPoint:   .bottomTrailing
                    )
                )
                .frame(width: 38, height: 38)
            Image(systemName: icon)
                .font(.system(size: 14, weight: .light))
                .foregroundStyle(Color.brandPlumDeep)
        }
        .shadow(color: Color.brandWarmGlow.opacity(0.4), radius: 10)
    }

    private var connectorLine: some View {
        Rectangle()
            .fill(Color.brandWarmGlow.opacity(0.3))
            .frame(width: 1, height: 36)
    }

    private var textColumn: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.brandDisplaySemibold(size: 18))
                .foregroundStyle(Color.brandCream)
            Text(text)
                .font(.brandBody(size: 14.5))
                .italic()
                .foregroundStyle(Color.brandCream.opacity(0.7))
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, 4)
    }
}
