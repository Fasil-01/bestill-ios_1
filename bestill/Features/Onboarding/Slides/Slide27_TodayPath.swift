//
//  Slide27_TodayPath.swift
//  bestill · Onboarding · Slide 26 of 36
//
//  "Today" — mirrors the user's current state by reflecting their
//  Q1 (stillness) and Q2 (prayer) answers as two `now`-dotted path
//  rows. Slide 28 then overlays the same layout with `30d` warm-glow
//  dots, so the two slides read as one before/after diptych.
//

import SwiftUI

struct Slide27_TodayPath: View {
    @EnvironmentObject private var state: AppState

    var onBack: () -> Void
    var onNext: () -> Void

    var body: some View {
        OnboardingSlideContainer(
            step: 25,
            ctaLabel: "See where you are going",
            onBack: onBack,
            onContinue: onNext
        ) {
            VStack(spacing: 22) {
                Spacer()

                BrandEyebrow(text: "Where you are")
                heading

                pathRow(label: "PRAYER",    value: prayerLine)
                pathRow(label: "STILLNESS", value: stillnessLine)

                Spacer()
            }
            .padding(.horizontal, 22)
        }
    }

    private var heading: some View {
        Text("Today")
            .font(.brandDisplay(size: 32))
            .foregroundStyle(Color.brandCoral)
            .padding(.bottom, 12)
    }

    /// One row in the "where you are" diptych. A 44×44 cream-on-glass
    /// `now` chip on the left, a label-and-value VStack in the middle,
    /// the whole thing in a paper-on-glass rounded rectangle.
    private func pathRow(label: String, value: String) -> some View {
        HStack(spacing: 14) {
            nowChip
            rowText(label: label, value: value)
            Spacer()
        }
        .padding(.vertical, 14)
        .padding(.horizontal, 18)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.brandCream.opacity(0.04))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .strokeBorder(Color.brandCream.opacity(0.15), lineWidth: 1)
        )
    }

    /// 44pt circular chip, cream-tinted glass with a hairline border.
    /// "now" in the brand kicker reads like a stamp on a journal page.
    private var nowChip: some View {
        Text("now")
            .font(.brandKicker(size: 9))
            .tracking(1.4)
            .foregroundStyle(Color.brandCream.opacity(0.85))
            .frame(width: 44, height: 44)
            .background(
                Circle().fill(Color.brandCream.opacity(0.08))
            )
            .overlay(
                Circle().strokeBorder(Color.brandCream.opacity(0.32), lineWidth: 1)
            )
    }

    private func rowText(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.brandKicker(size: 10))
                .tracking(BrandTracking.label)
                .foregroundStyle(Color.brandAccent.opacity(0.95))
            Text(value)
                .font(.brandBody(size: 16))
                .italic()
                .foregroundStyle(Color.brandCream)
        }
    }

    // MARK: Q1/Q2 → row line

    private var prayerLine: String {
        switch state.onboarding.q2 {
        case .daily:  return "Daily, but sometimes mechanical"
        case .weekly: return "Occasional — when I remember"
        case .rarely: return "Rare — mostly in hard times"
        case .never:  return "Not really part of my life"
        case .none:   return "—"
        }
    }

    private var stillnessLine: String {
        switch state.onboarding.q1 {
        case .possible: return "Possible when you look"
        case .rare:     return "Rare — only on good days"
        case .elusive:  return "Slips away when you reach"
        case .unknown:  return "Forgotten"
        case .none:     return "—"
        }
    }
}
