//
//  Slide18_Heart.swift
//  bestill · Onboarding · Slide 17 of 36
//
//  Multi-select chips — what's weighing on the user's heart right
//  now. Up to seven concrete options + a "Nothing specific" exclusive
//  toggle. The selection is consumed by the reader to bias content
//  selection toward the appropriate themes (anxiety → peace; doubt →
//  trust; etc.). Optional — skipping leaves the set empty and the
//  reader picks neutrally.
//

import SwiftUI

struct Slide18_Heart: View {
    @EnvironmentObject private var state: AppState

    var onBack: () -> Void
    var onSkip: () -> Void
    var onNext: () -> Void

    private var hasSelection: Bool { !state.onboarding.heart.isEmpty }

    var body: some View {
        OnboardingSlideContainer(
            step: 18,
            canSkip: true,
            hintBefore: "pick any that apply",
            hasSelection: hasSelection,
            ctaEnabled: true,         // optional — empty is acceptable
            onBack: onBack,
            onSkip: onSkip,
            onContinue: onNext
        ) {
            VStack(spacing: 22) {
                Spacer().frame(height: 16)

                BrandEyebrow(text: "What's on your heart")

                OnboardingTitle(
                    text: "What's *weighing* on you\nright now?",
                    size: 28
                )

                OnboardingSubtitle(text: "Pick any that apply — we'll meet you there.")
                    .padding(.bottom, 8)

                FlowChipGrid(
                    items:    Heart.allCases,
                    selected: state.onboarding.heart,
                    onTap:    toggle
                )
                .padding(.horizontal, 20)

                Spacer()
            }
        }
    }

    /// Heart toggle logic with the "none" exclusivity rule baked in:
    /// tapping `.none` clears every other selection and toggles
    /// `.none` on/off. Tapping any concrete option clears `.none` if
    /// it was set, then toggles the tapped option.
    private func toggle(_ heart: Heart) {
        if heart == .none {
            state.onboarding.heart = state.onboarding.heart.contains(.none)
                ? []
                : [.none]
            return
        }

        state.onboarding.heart.remove(.none)
        if state.onboarding.heart.contains(heart) {
            state.onboarding.heart.remove(heart)
        } else {
            state.onboarding.heart.insert(heart)
        }
    }
}

// MARK: ════════════════════════════════════════════════════════════════
//  FlowChipGrid — manual 3-2-2-1 chip rhythm
// ══════════════════════════════════════════════════════════════════════

/// A hand-laid chip layout that produces a 3-2-2-1 visual rhythm.
/// SwiftUI's flow layout primitives below iOS 16 are awkward for
/// chip-style content with variable widths, and the manual grouping
/// also lets us put `.none` on its own row so the exclusive option
/// reads as a separate gesture from the concrete ones.
struct FlowChipGrid: View {
    let items: [Heart]
    let selected: Set<Heart>
    let onTap: (Heart) -> Void

    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 8) {
                chip(.anxiety)
                chip(.doubt)
                chip(.loneliness)
            }
            HStack(spacing: 8) {
                chip(.depression)
                chip(.grief)
            }
            HStack(spacing: 8) {
                chip(.guilt)
                chip(.purpose)
            }
            HStack(spacing: 8) {
                chip(.none)
            }
        }
    }

    private func chip(_ heart: Heart) -> some View {
        PillChip(
            label:      heart.label,
            isSelected: selected.contains(heart),
            onTap:      { onTap(heart) }
        )
    }
}
