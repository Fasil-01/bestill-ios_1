//
//  WidgetPreviewView.swift
//  bestill · DevTools
//
//  Renders the home-screen widget at exact iPhone widget dimensions
//  inside the main app so we can verify the design without needing
//  the Widget Extension target wired up. The chrome and tokens here
//  mirror `BestillWidget/BestillVerseWidget.swift` 1:1 — when the
//  extension target is eventually added, the views can either be
//  shared via a small Swift package or kept duplicated (the widget
//  extension can't import the app target directly).
//
//  Mounted from `RootView` when launched with `--widgetPreview`.
//
//  iPhone 16 Pro point dimensions (per Apple HIG):
//    • systemSmall  158×158
//    • systemMedium 338×158
//    • systemLarge  338×354
//
//  These are the canonical dimensions WidgetKit lays out against, so
//  what you see here is byte-for-byte what the home screen will show.
//

import SwiftUI

struct WidgetPreviewView: View {
    @EnvironmentObject private var state: AppState
    @StateObject private var content = ContentService.shared

    /// Resolve a verse for the preview — prefer today's curated pick.
    private var verse: Verse {
        let v = content.currentVerse(for: state)
        return v.id == "placeholder" ? Verse.placeholder : v
    }

    private var moment: Moment { state.currentMoment() }

    var body: some View {
        ZStack {
            // Editorial dark canvas behind the widget chips so the
            // shadows + halo read like they would on a wallpaper.
            Color.brandPlumDeep.ignoresSafeArea()

            VStack(spacing: 22) {
                Text("WIDGET PREVIEW")
                    .font(.brandKicker(size: 9))
                    .tracking(BrandTracking.eyebrow)
                    .foregroundStyle(Color.brandLink.opacity(0.7))

                ScrollView {
                    VStack(spacing: 28) {

                        Group {
                            sizeLabel("SMALL · 158×158")
                            WidgetSurface(family: .small) {
                                WidgetSmallView(verse: verse, moment: moment)
                            }
                        }

                        Group {
                            sizeLabel("MEDIUM · 338×158")
                            WidgetSurface(family: .medium) {
                                WidgetMediumView(verse: verse, moment: moment)
                            }
                        }

                        Group {
                            sizeLabel("LARGE · 338×354")
                            WidgetSurface(family: .large) {
                                WidgetLargeView(verse: verse, moment: moment)
                            }
                        }

                        Spacer(minLength: 40)
                    }
                    .padding(.top, 12)
                    .padding(.horizontal, 16)
                }
            }
            .padding(.top, 60)
        }
    }

    private func sizeLabel(_ s: String) -> some View {
        Text(s)
            .font(.brandKicker(size: 8))
            .tracking(BrandTracking.label)
            .foregroundStyle(Color.brandAccent.opacity(0.85))
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Widget surface (rounded-rect frame at exact dimensions)
//
// Wraps the widget content in the same 22pt-corner rounded rect iOS
// uses for home-screen widgets, with a subtle shadow so the chip
// reads as floating off the wallpaper.

private enum PreviewWidgetFamily {
    case small, medium, large

    var size: CGSize {
        switch self {
        case .small:  return CGSize(width: 158, height: 158)
        case .medium: return CGSize(width: 338, height: 158)
        case .large:  return CGSize(width: 338, height: 354)
        }
    }
}

private struct WidgetSurface<Content: View>: View {
    let family: PreviewWidgetFamily
    @ViewBuilder var content: () -> Content

    var body: some View {
        ZStack {
            // The widget's atmosphere — same gradient + halo + bleed
            // as the production widget background modifier.
            Color.brandInk
            LinearGradient(
                stops: [
                    .init(color: Color.brandInk,                                                   location: 0.00),
                    .init(color: Color(red: 0x22/255, green: 0x18/255, blue: 0x12/255), location: 0.55),
                    .init(color: Color(red: 0x14/255, green: 0x0E/255, blue: 0x12/255), location: 1.00),
                ],
                startPoint: .topLeading,
                endPoint:   .bottomTrailing
            )
            RadialGradient(
                colors: [Color.brandCoral.opacity(0.13), .clear],
                center: UnitPoint(x: 0.95, y: 0.0),
                startRadius: 6, endRadius: 180
            )
            RadialGradient(
                colors: [Color.brandPlumDeep.opacity(0.85), .clear],
                center: UnitPoint(x: 0.0, y: 1.0),
                startRadius: 4, endRadius: 220
            )

            content()
                .padding(family == .small ? 14 : 18)
        }
        .frame(width: family.size.width, height: family.size.height)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(Color.white.opacity(0.04), lineWidth: 0.5)
        )
        .shadow(color: .black.opacity(0.55), radius: 18, y: 10)
    }
}

// MARK: - Brand bits (mirroring the widget exactly)

private struct WidgetMomentEyebrow: View {
    let moment: Moment
    var withDashes: Bool = false
    var fontSize: CGFloat = 7
    var tracking: CGFloat = 2.0

    var body: some View {
        HStack(spacing: 6) {
            if withDashes {
                Rectangle()
                    .fill(Color.brandLink.opacity(0.55))
                    .frame(width: 12, height: 0.5)
            }
            Text(moment.label.uppercased())
                .font(.system(size: fontSize, weight: .regular, design: .monospaced))
                .tracking(tracking)
                .foregroundStyle(Color.brandLink.opacity(0.85))
            if withDashes {
                Rectangle()
                    .fill(Color.brandLink.opacity(0.55))
                    .frame(width: 12, height: 0.5)
            }
        }
    }
}

private struct WidgetBracketedReference: View {
    let reference: String
    let dashWidth: CGFloat
    let fontSize: CGFloat
    let tracking: CGFloat

    var body: some View {
        HStack(spacing: 8) {
            Rectangle()
                .fill(Color.brandCoral.opacity(0.50))
                .frame(width: dashWidth, height: 0.6)
            Text(reference.uppercased())
                .font(.system(size: fontSize, weight: .regular, design: .monospaced))
                .tracking(tracking)
                .foregroundStyle(Color.brandCream.opacity(0.72))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Rectangle()
                .fill(Color.brandCoral.opacity(0.50))
                .frame(width: dashWidth, height: 0.6)
        }
    }
}

private struct WidgetSigilDot: View {
    var size: CGFloat = 5
    var opacity: Double = 1.0
    var body: some View {
        Circle()
            .fill(Color.brandCoral)
            .frame(width: size, height: size)
            .shadow(color: Color.brandCoral.opacity(0.55 * opacity), radius: size * 0.9)
            .opacity(opacity)
    }
}

// MARK: - Small (158×158)

private struct WidgetSmallView: View {
    let verse: Verse
    let moment: Moment

    /// Prefer the brand-stripped short text for the widget body so it
    /// fits the small chip without orphaned punctuation. Falls back to
    /// the full verse if the loader couldn't surface a `shortText`.
    private var bodyText: String {
        // Strip trailing punctuation to keep the small chip clean.
        verse.verse.trimmingCharacters(in: .punctuationCharacters)
    }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            VStack(alignment: .leading, spacing: 0) {
                WidgetMomentEyebrow(moment: moment)
                    .padding(.bottom, 8)

                Text(bodyText)
                    .font(.system(.subheadline, design: .serif).italic())
                    .foregroundStyle(Color.brandCreamWarm)
                    .lineSpacing(2)
                    .lineLimit(5)
                    .minimumScaleFactor(0.85)
                    .multilineTextAlignment(.leading)
                    .shadow(color: .black.opacity(0.5), radius: 6, y: 1)

                Spacer(minLength: 6)

                HStack(spacing: 6) {
                    Rectangle()
                        .fill(Color.brandCoral.opacity(0.55))
                        .frame(width: 12, height: 0.6)
                    Text(verse.reference.uppercased())
                        .font(.system(size: 8, weight: .regular, design: .monospaced))
                        .tracking(1.4)
                        .foregroundStyle(Color.brandCream.opacity(0.65))
                        .lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)

            WidgetSigilDot(size: 5)
        }
    }
}

// MARK: - Medium (338×158)

private struct WidgetMediumView: View {
    let verse: Verse
    let moment: Moment

    private var bodyText: String {
        verse.verse.trimmingCharacters(in: .punctuationCharacters)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                WidgetMomentEyebrow(moment: moment)
                Spacer()
                WidgetSigilDot(size: 5)
            }
            .padding(.bottom, 12)

            Text(bodyText)
                .font(.system(size: 17, weight: .regular, design: .serif).italic())
                .foregroundStyle(Color.brandCreamWarm)
                .lineSpacing(3)
                .lineLimit(4)
                .multilineTextAlignment(.leading)
                .shadow(color: .black.opacity(0.5), radius: 8, y: 1)
                .frame(maxWidth: .infinity, alignment: .leading)

            Spacer(minLength: 8)

            WidgetBracketedReference(
                reference: verse.reference,
                dashWidth: 14,
                fontSize: 9,
                tracking: 2.0
            )
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

// MARK: - Large (338×354)

private struct WidgetLargeView: View {
    let verse: Verse
    let moment: Moment

    var body: some View {
        VStack(spacing: 0) {

            WidgetMomentEyebrow(moment: moment, withDashes: true)
                .padding(.top, 4)
                .frame(maxWidth: .infinity, alignment: .center)

            Spacer(minLength: 14)

            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [.clear, Color.brandCoral.opacity(0.55), .clear],
                        startPoint: .leading, endPoint: .trailing
                    )
                )
                .frame(width: 36, height: 1)
                .padding(.bottom, 18)

            Text(verse.verse.trimmingCharacters(in: .punctuationCharacters))
                .font(.system(size: 22, weight: .regular, design: .serif).italic())
                .foregroundStyle(Color.brandCreamWarm)
                .lineSpacing(5)
                .lineLimit(8)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.85)
                .shadow(color: .black.opacity(0.55), radius: 16, y: 2)
                .padding(.horizontal, 6)

            WidgetBracketedReference(
                reference: verse.reference,
                dashWidth: 22,
                fontSize: 10,
                tracking: 2.4
            )
            .padding(.top, 18)

            Spacer(minLength: 12)

            Rectangle()
                .fill(Color.brandCream.opacity(0.10))
                .frame(height: 0.5)
                .padding(.horizontal, 24)
                .padding(.bottom, 10)

            Text(truncated(verse.affirmation, max: 90))
                .font(.system(size: 12, weight: .regular, design: .serif).italic())
                .foregroundStyle(Color.brandCream.opacity(0.65))
                .lineSpacing(2)
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 18)

            Spacer(minLength: 8)

            HStack(spacing: 8) {
                Text("BESTILL")
                    .font(.system(size: 8, weight: .regular, design: .monospaced))
                    .tracking(3.2)
                    .foregroundStyle(Color.brandLink.opacity(0.55))
                WidgetSigilDot(size: 4, opacity: 0.85)
            }
        }
        .padding(.horizontal, 4)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func truncated(_ s: String, max: Int) -> String {
        if s.count <= max { return s }
        let idx = s.index(s.startIndex, offsetBy: max)
        return s[..<idx] + "…"
    }
}

#Preview {
    WidgetPreviewView()
        .environmentObject(AppState())
}
