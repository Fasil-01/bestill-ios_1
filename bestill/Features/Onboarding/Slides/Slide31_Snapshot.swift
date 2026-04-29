//
//  Slide31_Snapshot.swift
//  bestill · Onboarding · Slide 30 of 36
//
//  A "portrait of you" — distills everything the user has shared
//  into a 3-line italic mirror. The most personal slide in the entire
//  flow before the practical setup chapter (notifications, widget,
//  themes) takes over. Lines one and two reflect Q2 and Q3 with a
//  coral-emphasized phrase pulled from each answer; line three
//  promises a 30-day horizon, with "30 days" lifted to coral
//  semibold so the eye lands on the timeframe.
//

import SwiftUI

struct Slide31_Snapshot: View {
    @EnvironmentObject private var state: AppState

    var onBack: () -> Void
    var onNext: () -> Void

    var body: some View {
        OnboardingSlideContainer(
            step: 29,
            ctaLabel: "Continue",
            onBack: onBack,
            onContinue: onNext
        ) {
            VStack(alignment: .leading, spacing: 26) {
                Spacer()

                BrandEyebrow(text: "A portrait of you")
                    .frame(maxWidth: .infinity)

                personalKicker
                BrandHairline(width: 32)
                    .padding(.horizontal, 26)

                portraitLines

                Spacer()
            }
        }
    }

    // MARK: Header

    /// "{NAME} · YOUR PRACTICE" in mono caps, brand-accent at 0.95.
    /// Sits as the section's de-facto title — quieter than a normal
    /// `OnboardingTitle`, which would compete with the three coral-
    /// emphasized portrait lines below.
    private var personalKicker: some View {
        Text("\(state.onboarding.displayName.uppercased()) · YOUR PRACTICE")
            .font(.brandKicker(size: 11))
            .tracking(BrandTracking.reference)
            .foregroundStyle(Color.brandAccent.opacity(0.95))
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 26)
    }

    // MARK: The three portrait lines

    private var portraitLines: some View {
        VStack(alignment: .leading, spacing: 18) {
            snapshotLine(prefix: "Today, prayer for you is",      emphasis: prayerPhrase)
            snapshotLine(prefix: "What's hardest right now is",   emphasis: hardestPhrase)
            thirtyDaysLine
        }
        .padding(.horizontal, 26)
    }

    /// "{prefix} **{emphasis}**." rendered as a single concatenated
    /// `Text`. The prefix and trailing period sit at 72% cream; the
    /// emphasized phrase lifts to coral semibold 18pt.
    private func snapshotLine(prefix: String, emphasis: String) -> some View {
        HStack(alignment: .firstTextBaseline) {
            (
                Text(prefix + " ")
                    .foregroundColor(Color.brandCream.opacity(0.72))
                + Text(emphasis)
                    .foregroundColor(Color.brandCoral)
                    .font(.brandDisplaySemibold(size: 18))
                + Text(".")
                    .foregroundColor(Color.brandCream.opacity(0.72))
            )
            .font(.brandBody(size: 17))
            .italic()
            .lineSpacing(3)
        }
    }

    /// The closing line: "In **30 days**, you will have built a quiet
    /// rhythm that meets you where you are." Same coral-semibold beat
    /// as the first two lines but the emphasis sits on a timeframe
    /// rather than a phrase.
    private var thirtyDaysLine: some View {
        HStack(alignment: .firstTextBaseline) {
            (
                Text("In ")
                    .foregroundColor(Color.brandCream.opacity(0.72))
                + Text("30 days")
                    .foregroundColor(Color.brandCoral)
                    .font(.brandDisplaySemibold(size: 18))
                + Text(", you will have built a quiet rhythm that meets you where you are.")
                    .foregroundColor(Color.brandCream.opacity(0.72))
            )
            .font(.brandBody(size: 17))
            .italic()
            .lineSpacing(3)
        }
    }

    // MARK: Q2/Q3 → emphasized phrase

    private var prayerPhrase: String {
        switch state.onboarding.q2 {
        case .daily:  return "something you already do"
        case .weekly: return "something you reach for occasionally"
        case .rarely: return "something you miss"
        case .never:  return "something new"
        case .none:   return "beginning"
        }
    }

    private var hardestPhrase: String {
        switch state.onboarding.q3 {
        case .distance:  return "the distance"
        case .time:      return "the lack of time"
        case .scripture: return "understanding Scripture"
        case .doubt:     return "doubt"
        case .none:      return "what is hardest"
        }
    }
}
