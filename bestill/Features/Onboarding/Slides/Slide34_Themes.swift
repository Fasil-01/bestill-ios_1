//
//  Slide34_Themes.swift
//  bestill · Onboarding · Slide 33 of 36
//
//  First-theme picker. The user chooses one of seventeen content
//  categories; the choice biases the reader's selection toward that
//  theme until the user changes it from the library. Single-select
//  by design — additional themes are added later from the library,
//  not in onboarding, so the moment of choice stays unhurried.
//
//  Visual: 3-column grid of editorial tiles inside a scroll view
//  capped at 360pt so the column doesn't push the footer off small
//  screens. Each tile carries a semibold italic label + a short
//  italic descriptor in mono caps below.
//

import SwiftUI

struct Slide34_Themes: View {
    @EnvironmentObject private var state: AppState

    /// Drives the empty-theme filter — categories with no backing verse
    /// are removed from the picker so the user can't choose a theme
    /// that lands on the placeholder. Re-evaluates whenever the
    /// content store updates.
    @StateObject private var content = ContentService.shared

    var onBack: () -> Void
    var onSkip: () -> Void
    var onNext: () -> Void

    private var picked: Bool { state.onboarding.firstCategory != nil }

    var body: some View {
        OnboardingSlideContainer(
            step: 32,
            hintBefore: "pick one",
            hasSelection: picked,
            ctaEnabled: picked,
            onBack: onBack,
            onSkip: onSkip,
            onContinue: onNext
        ) {
            VStack(spacing: 18) {
                Spacer().frame(height: 4)

                BrandEyebrow(text: "Your first theme")

                OnboardingTitle(
                    text: "Which part of the *Christian life*\nshall we begin with?",
                    size: 24
                )
                .padding(.bottom, 6)

                themeGrid

                Spacer()
            }
        }
    }

    /// 3-column grid inside a 360pt-capped scroll view. The cap
    /// keeps the footer in view on iPhone SE / 13 mini while still
    /// letting taller devices show every tile without scrolling.
    private var themeGrid: some View {
        ScrollView {
            LazyVGrid(
                columns: [
                    GridItem(.flexible(), spacing: 8),
                    GridItem(.flexible(), spacing: 8),
                    GridItem(.flexible(), spacing: 8)
                ],
                spacing: 8
            ) {
                ForEach(availableThemes, id: \.0) { (cat, descriptor) in
                    ThemeTile(
                        title:      cat.label,
                        descriptor: descriptor,
                        isSelected: state.onboarding.firstCategory == cat,
                        onTap:      { state.onboarding.firstCategory = cat }
                    )
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 8)
        }
        .frame(maxHeight: 360)
    }

    /// The catalog list filtered to themes with at least one backing
    /// verse. Removing empty themes here means the user can never
    /// pick a category that would route the reader to the placeholder
    /// verse on first launch. The full catalog is still kept in the
    /// static `themes` table so this filter re-includes categories
    /// automatically when new content lands for them.
    private var availableThemes: [(ContentCategory, String)] {
        Self.themes.filter { (cat, _) in
            content.verses.contains(where: { $0.category == cat })
        }
    }

    /// The seventeen themes paired with a one-line italic descriptor.
    /// Order is intentional — most-loved first (peace, hope, joy),
    /// more advanced toward the end (justice, trust, wonder).
    private static let themes: [(ContentCategory, String)] = [
        (.peace,     "for stillness"),
        (.hope,      "for tomorrow"),
        (.joy,       "for delight"),
        (.presence,  "for nearness"),
        (.healing,   "for wounds"),
        (.lament,    "for grief"),
        (.gratitude, "for thanks"),
        (.awe,       "for wonder"),
        (.love,      "for the heart"),
        (.mercy,     "for forgiveness"),
        (.surrender, "for letting go"),
        (.wisdom,    "for choices"),
        (.strength,  "for hard days"),
        (.hunger,    "for the soul"),
        (.justice,   "for the world"),
        (.trust,     "for the unknown"),
        (.wonder,    "for awe"),
    ]
}

// MARK: ════════════════════════════════════════════════════════════════
//  ThemeTile
// ══════════════════════════════════════════════════════════════════════

/// One grid tile. Coral fill + coral border on selection, paper-on-
/// glass otherwise. Same 0.18s easeInOut toggle as the pill chips
/// elsewhere, so the visual rhythm of multi-tile interactions is
/// uniform across the onboarding.
private struct ThemeTile: View {
    let title: String
    let descriptor: String
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: {
            onboardingSelectionTick()
            onTap()
        }) {
            VStack(spacing: 4) {
                titleLabel
                descriptorLabel
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(background)
            .overlay(borderRing)
        }
        .buttonStyle(.plain)
        .animation(.easeInOut(duration: 0.18), value: isSelected)
    }

    private var titleLabel: some View {
        Text(title)
            .font(.brandDisplaySemibold(size: 16))
            .foregroundStyle(isSelected ? Color.brandCoral : Color.brandCream)
    }

    private var descriptorLabel: some View {
        Text(descriptor)
            .font(.brandBody(size: 11))
            .italic()
            .foregroundStyle(Color.brandAccent.opacity(0.95))
            .multilineTextAlignment(.center)
    }

    private var background: some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(
                isSelected
                    ? Color.brandCoral.opacity(0.10)
                    : Color.brandCream.opacity(0.04)
            )
    }

    private var borderRing: some View {
        RoundedRectangle(cornerRadius: 12)
            .strokeBorder(
                isSelected
                    ? Color.brandCoral.opacity(0.65)
                    : Color.brandCream.opacity(0.12),
                lineWidth: 0.5
            )
    }
}
