//
//  Slide19_HeartMirror.swift
//  bestill · Onboarding · Slide 18 of 36
//
//  A brief mirror beat after the heart-chips. Confirms reception of
//  what the user shared without trying to solve it. Glyph + eyebrow
//  ("Received") + headline + hairline + caption — the same vertical
//  rhythm as the three Q&A mirrors but with the headline composed
//  from the user's own selections so the line literally names what
//  they marked.
//

import SwiftUI

struct Slide19_HeartMirror: View {
    @EnvironmentObject private var state: AppState

    var onBack: () -> Void
    var onNext: () -> Void

    var body: some View {
        OnboardingSlideContainer(
            step: 19,
            hintAfter: "we hear you",
            hasSelection: true,
            onBack: onBack,
            onContinue: onNext
        ) {
            VStack(spacing: 28) {
                Spacer()

                MirrorGlyph.three.view
                BrandEyebrow(text: "— Received —", color: Color.brandCoral.opacity(0.8))

                OnboardingTitle(text: headline, size: 30)
                    .padding(.horizontal, 12)

                BrandHairline(width: 60)
                    .padding(.vertical, 4)

                Text(caption)
                    .font(.brandBody(size: 15))
                    .italic()
                    .foregroundStyle(Color.brandCream.opacity(0.6))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 36)

                Spacer()
            }
        }
    }

    // MARK: Headline / caption derivation

    /// `OnboardingTitle` uses `*emphasis*` markers to render coral
    /// runs inside the cream sentence. When concrete weights are
    /// selected, the list itself is wrapped in markers so the user's
    /// own words show in coral.
    private var headline: String {
        if isEmptyOrNoneOnly {
            return "Whatever is weighing on you,\n*we will meet it.*"
        }
        return "We hear *\(heartList)*."
    }

    private var caption: String {
        if isEmptyOrNoneOnly {
            return "The quiet you carry inside is honest enough."
        }
        return "These are not small things. The first reading will speak to them."
    }

    /// Treat both `[]` and `[.none]` as the same empty-or-deferred
    /// case — the user has signaled "nothing specific" either way.
    private var isEmptyOrNoneOnly: Bool {
        let h = state.onboarding.heart
        return h.isEmpty || h == [.none]
    }

    /// Comma-and-Oxford concatenation of the lower-cased labels:
    /// 1 → "anxiety"
    /// 2 → "anxiety and grief"
    /// 3+ → "anxiety, grief, and doubt"
    private var heartList: String {
        let labels = state.onboarding.heart
            .filter { $0 != .none }
            .map(\.label)
            .map { $0.lowercased() }

        switch labels.count {
        case 0: return ""
        case 1: return labels[0]
        case 2: return labels.joined(separator: " and ")
        default:
            return labels.dropLast().joined(separator: ", ")
                + ", and "
                + (labels.last ?? "")
        }
    }
}
