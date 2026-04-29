//
//  BrandMark.swift
//  bestill
//
//  The bestill brand mark, redrawn to match the app icon: two cream
//  rounded pills standing side-by-side, each tilted slightly toward
//  the centre, with a single circular cutout — the left pill has its
//  notch near the top, the right pill near the bottom. The mark reads
//  as a paired set of quotation marks — a quiet pause inside a speech.
//
//  Recreated as filled SwiftUI shapes (not strokes) so it scales crisply
//  from the 22pt notification icon to the 104pt onboarding hero, and
//  the breathing animation (subtle scale + opacity) still matches the
//  prototype's `.brand-mark` keyframes.
//

import SwiftUI

struct BrandMark: View {
    var size: CGFloat = 32
    var color: Color = .brandCream
    var breathing: Bool = false

    @State private var phase: CGFloat = 0

    /// When the system reports Reduce Motion enabled, the breath
    /// cycle is suppressed entirely — the mark renders at its
    /// resting scale/opacity and stays there. This is mark-wide,
    /// not call-site-controlled, because every breathing instance
    /// of the mark in the app should respect the same preference.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            // Two pills sit nearly upright, side-by-side with a small
            // gap. Each leans only ~2° toward the centre — just enough
            // to give the mark its subtle dynamic feel without crossing.
            // Pill width is 20% of the icon, so half-width = 10%.
            // Offset of 12% leaves a clean ~4% gap between the inner
            // edges of the two pills.

            // Left pill — cutout near the top
            PillWithCutout(cutoutAtTop: true)
                .fill(color.opacity(0.94), style: FillStyle(eoFill: true))
                .frame(width: size * 0.20, height: size * 0.62)
                .rotationEffect(.degrees(-2.5))
                .offset(x: -size * 0.12)

            // Right pill — cutout near the bottom
            PillWithCutout(cutoutAtTop: false)
                .fill(color.opacity(0.94), style: FillStyle(eoFill: true))
                .frame(width: size * 0.20, height: size * 0.62)
                .rotationEffect(.degrees(2.5))
                .offset(x: size * 0.12)
        }
        .frame(width: size, height: size)
        .scaleEffect(breathing ? (1.0 + phase * 0.055) : 1.0)
        .opacity(breathing ? (0.78 + phase * 0.22) : 0.94)
        .shadow(color: .black.opacity(0.18), radius: size * 0.04, y: size * 0.012)
        .onAppear {
            guard breathing, !reduceMotion else { return }
            // 4.8s breathing matches the prototype's `.brand-mark` keyframes
            // (`animation: breathe 4.8s ease-in-out infinite`). Suppressed
            // when Reduce Motion is on — the mark holds at resting scale.
            withAnimation(.easeInOut(duration: 4.8).repeatForever(autoreverses: true)) {
                phase = 1
            }
        }
    }
}

/// One pill of the mark: a vertical capsule with a single circular
/// cutout near one end. Drawn with the even-odd fill rule so the
/// cutout punches a hole in the capsule.
private struct PillWithCutout: Shape {
    var cutoutAtTop: Bool

    func path(in rect: CGRect) -> Path {
        var p = Path()
        let w = rect.width
        let h = rect.height
        let r = w / 2  // capsule corner radius = half-width

        // Capsule body
        p.addRoundedRect(
            in: rect,
            cornerSize: CGSize(width: r, height: r)
        )

        // Cutout circle — diameter ~52% of pill width, sits near one
        // end of the pill (at top for the left pill, bottom for the
        // right pill).
        let d = w * 0.52
        let inset = w * 0.22  // distance from the rounded end
        let y = cutoutAtTop ? inset : (h - inset - d)
        let x = (w - d) / 2
        p.addEllipse(in: CGRect(x: x, y: y, width: d, height: d))

        return p
    }
}

#Preview {
    VStack(spacing: 32) {
        BrandMark(size: 200, breathing: true)
        BrandMark(size: 104, breathing: true)
        BrandMark(size: 48)
        BrandMark(size: 24, color: .brandWarmGlow)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.brandPlumDeep)
}
