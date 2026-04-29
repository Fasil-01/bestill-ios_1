//
//  Slide15_HeardSummary.swift
//  bestill · Onboarding · Slide 15 of 36
//
//  After the three Q&A + mirror beats, a brief recap. The user's
//  three answers are quoted back as a stack of italic lines: "here
//  is what we heard from you". The intent is to confirm reception
//  before the personal-tradition questions begin on slide 16.
//

import SwiftUI

struct Slide15_HeardSummary: View {
    @EnvironmentObject private var state: AppState

    var onBack: () -> Void
    var onNext: () -> Void

    var body: some View {
        OnboardingSlideContainer(
            step: 15,
            hintAfter: "we will meet you here",
            hasSelection: true,
            onBack: onBack,
            onContinue: onNext
        ) {
            VStack(spacing: 22) {
                Spacer()

                BrandEyebrow(text: "Here's what we heard")
                    .padding(.bottom, 16)

                ForEach(quotes, id: \.self) { line in
                    quoteLine(line)
                }

                Spacer()
            }
        }
    }

    /// One italic Cormorant 19pt line, centered, with a soft black
    /// shadow so the type doesn't bleach out against the plum
    /// gradient. Padding is per-line rather than on the surrounding
    /// VStack so each entry has the same air around it regardless of
    /// how many lines exist.
    private func quoteLine(_ text: String) -> some View {
        Text(text)
            .font(.brandDisplay(size: 19))
            .foregroundStyle(Color.brandCream.opacity(0.92))
            .multilineTextAlignment(.center)
            .lineSpacing(3)
            .padding(.horizontal, 32)
            .shadow(color: .black.opacity(0.4), radius: 12)
    }

    /// Build the recap stack lazily — any unanswered question is
    /// silently skipped so the user never sees a blank line for an
    /// answer they declined to give.
    private var quotes: [String] {
        var lines: [String] = []
        if let line = q1Line { lines.append(line) }
        if let line = q2Line { lines.append(line) }
        if let line = q3Line { lines.append(line) }
        return lines
    }

    private var q1Line: String? {
        switch state.onboarding.q1 {
        case .possible: return "\u{201C}Stillness is possible.\u{201D}"
        case .rare:     return "\u{201C}Stillness is rare for me.\u{201D}"
        case .elusive:  return "\u{201C}Stillness slips away when I reach for it.\u{201D}"
        case .unknown:  return "\u{201C}I have forgotten what stillness feels like.\u{201D}"
        case .none:     return nil
        }
    }

    private var q2Line: String? {
        switch state.onboarding.q2 {
        case .daily:  return "\u{201C}I pray every day.\u{201D}"
        case .weekly: return "\u{201C}I pray when I remember, which isn't often enough.\u{201D}"
        case .rarely: return "\u{201C}Prayer has become hard to reach.\u{201D}"
        case .never:  return "\u{201C}Prayer hasn't been part of my life.\u{201D}"
        case .none:   return nil
        }
    }

    private var q3Line: String? {
        switch state.onboarding.q3 {
        case .distance:  return "\u{201C}God feels far away.\u{201D}"
        case .time:      return "\u{201C}I can't find the time.\u{201D}"
        case .scripture: return "\u{201C}Scripture is hard to understand.\u{201D}"
        case .doubt:     return "\u{201C}I'm wrestling with doubt.\u{201D}"
        case .none:      return nil
        }
    }
}
