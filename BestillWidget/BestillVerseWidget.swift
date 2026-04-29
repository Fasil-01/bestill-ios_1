//
//  BestillVerseWidget.swift
//  BestillWidget · WidgetKit
//
//  A page torn from the prayer book.
//
//  ## Design intent
//
//  The widget is brand-faithful in three ways:
//
//   1. **Plum atmosphere.** Same gradient family the reader uses, with
//      a sunrise halo top-trailing — the brand's "candle-lit, never
//      sun-lit" signature. OLED-edge bleed at the bottom-left adds
//      depth without ever painting a horizon.
//
//   2. **Bracket-dashed reference.** The signature framing gesture from
//      Station 1 (the verse station). Coral hairlines flank the mono-caps
//      reference, replacing what would have been a bottom-aligned label
//      with an editorial flourish.
//
//   3. **Sigil dot.** A single warm-glow point with a soft coral halo,
//      lit only at the active moment of the day (morning/midday/evening).
//      The widget's "today" mark.
//
//  ## Families supported
//
//   • `.systemSmall`         — eyebrow · italic verse · bracket-dashed reference · sigil
//   • `.systemMedium`        — same plus signature flourish hairline + breathing room
//   • `.systemLarge`         — full editorial spread with affirmation excerpt
//   • `.accessoryRectangular`— lock-screen italic verse + mono reference
//   • `.accessoryInline`     — single-line "verse — reference"
//   • `.accessoryCircular`   — day-of-month numeral inside hairline ring
//
//  ## Data
//
//  Reads the bundled `verses.json` (v2 schema) directly. Picks one verse
//  per day-of-year; refreshes three times daily at the moment boundaries
//  so the widget feels like a curated page rather than a random pull.
//  Prefers `source.shortText` (drops trailing punctuation, fits the
//  card edge) over `translations[default]`.
//

import WidgetKit
import SwiftUI

// MARK: - Brand tokens
//
// The widget extension can't import the app's `Color+Brand.swift`,
// so we duplicate just the tokens the widget renders. Keep in sync.

enum WidgetBrand {
    /// `#E89A72` — the brand's signature Warm Glow / Coral.
    static let coral    = Color(red: 0xE8/255, green: 0x9A/255, blue: 0x72/255)
    /// `#C89470` — the secondary tan, used for hairlines + mono caps.
    static let tan      = Color(red: 0xC8/255, green: 0x94/255, blue: 0x70/255)
    /// `#8A7356` — the muted CSS `--accent` brown, for eyebrow text.
    static let accent   = Color(red: 0x8A/255, green: 0x73/255, blue: 0x56/255)
    /// `#F6EADD` — primary cream, for display type.
    static let cream    = Color(red: 0xF6/255, green: 0xEA/255, blue: 0xDD/255)
    /// `#F8EDDE` — Cream Warm, body text on dark surfaces.
    static let creamWarm = Color(red: 0xF8/255, green: 0xED/255, blue: 0xDE/255)
    /// `#2A1F1A` — secondary plum (gradient top stop).
    static let ink      = Color(red: 0x2A/255, green: 0x1F/255, blue: 0x1A/255)
    /// `#1A1218` — deepest plum (gradient bottom stop).
    static let plumDeep = Color(red: 0x1A/255, green: 0x12/255, blue: 0x18/255)

    /// The reader's atmosphere, scaled to widget dimensions.
    static var plumGradient: LinearGradient {
        LinearGradient(
            stops: [
                .init(color: ink,                                                 location: 0.00),
                .init(color: Color(red: 0x22/255, green: 0x18/255, blue: 0x12/255), location: 0.55),
                .init(color: Color(red: 0x14/255, green: 0x0E/255, blue: 0x12/255), location: 1.00),
            ],
            startPoint: .topLeading,
            endPoint:   .bottomTrailing
        )
    }
}

// MARK: - Moment of day

/// Mirrors `Moment` from the main app. Duplicated to keep the widget
/// extension dependency-light.
enum WidgetMoment: String {
    case morning, midday, evening

    static func current(at date: Date = Date()) -> WidgetMoment {
        let hour = Calendar.current.component(.hour, from: date)
        switch hour {
        case 0..<12:  return .morning
        case 12..<18: return .midday
        default:      return .evening
        }
    }

    var label: String {
        switch self {
        case .morning: return "MORNING"
        case .midday:  return "MIDDAY"
        case .evening: return "EVENING"
        }
    }
}

// MARK: - Widget definition

struct BestillVerseWidget: Widget {
    let kind = "BestillVerseWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: VerseProvider()) { entry in
            VerseWidgetView(entry: entry)
                .modifier(WidgetBackgroundModifier(family: nil))
        }
        .configurationDisplayName("bestill")
        .description("A page from your prayer book, on your home screen.")
        .supportedFamilies([
            .systemSmall, .systemMedium, .systemLarge,
            .accessoryRectangular, .accessoryInline, .accessoryCircular
        ])
    }
}

/// Wraps the iOS 17+ `containerBackground` modifier in an availability
/// check. Pre-17 widgets paint the gradient as a normal background.
/// Lock-screen accessory families opt out — they're rendered against
/// the system's own surface and adding a custom background breaks them.
private struct WidgetBackgroundModifier: ViewModifier {
    let family: WidgetFamily?

    func body(content: Content) -> some View {
        if #available(iOS 17, *) {
            content.containerBackground(for: .widget) {
                ZStack {
                    WidgetBrand.plumGradient
                    // Sunrise halo — top-right, never reads as sun
                    RadialGradient(
                        colors: [WidgetBrand.coral.opacity(0.13), .clear],
                        center: UnitPoint(x: 0.95, y: 0.0),
                        startRadius: 6,
                        endRadius: 180
                    )
                    // OLED-edge bleed bottom-left
                    RadialGradient(
                        colors: [WidgetBrand.plumDeep.opacity(0.85), .clear],
                        center: UnitPoint(x: 0.0, y: 1.0),
                        startRadius: 4,
                        endRadius: 220
                    )
                }
            }
        } else {
            content
                .background(WidgetBrand.plumGradient)
                .background(
                    RadialGradient(
                        colors: [WidgetBrand.coral.opacity(0.13), .clear],
                        center: UnitPoint(x: 0.95, y: 0.0),
                        startRadius: 6, endRadius: 180
                    )
                )
        }
    }
}

// MARK: - Timeline provider

struct VerseEntry: TimelineEntry {
    let date: Date
    let verse: String
    let reference: String
    /// Optional first-person affirmation, used by the large family.
    let affirmation: String
    /// The moment this entry is "of" — drives the eyebrow.
    let moment: WidgetMoment
}

struct VerseProvider: TimelineProvider {

    func placeholder(in context: Context) -> VerseEntry {
        VerseEntry(
            date: Date(),
            verse: "Be still, and know that I am God",
            reference: "Psalm 46:10",
            affirmation: "Right now, I stop trying to fix everything.",
            moment: WidgetMoment.current()
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (VerseEntry) -> Void) {
        completion(currentEntry())
    }

    /// Build a 24-hour timeline with one entry per moment so the widget
    /// rotates through the day's three triptychs at 7am / 12pm / 8pm,
    /// then renews tomorrow morning.
    func getTimeline(in context: Context, completion: @escaping (Timeline<VerseEntry>) -> Void) {
        let now = Date()
        let cal = Calendar.current
        let today = cal.startOfDay(for: now)

        let refreshHours: [(Int, WidgetMoment)] = [
            (7,  .morning), (12, .midday), (20, .evening)
        ]

        var entries: [VerseEntry] = [currentEntry()]
        for (hour, moment) in refreshHours {
            if let date = cal.date(byAdding: .hour, value: hour, to: today),
               date > now {
                entries.append(entry(at: date, moment: moment))
            }
        }
        // Tomorrow morning so the widget stays alive past midnight.
        if let tomorrow = cal.date(byAdding: .day, value: 1, to: today),
           let tomorrowMorning = cal.date(byAdding: .hour, value: 7, to: tomorrow) {
            entries.append(entry(at: tomorrowMorning, moment: .morning))
        }

        completion(Timeline(entries: entries, policy: .atEnd))
    }

    private func currentEntry() -> VerseEntry {
        entry(at: Date(), moment: WidgetMoment.current())
    }

    private func entry(at date: Date, moment: WidgetMoment) -> VerseEntry {
        let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: date) ?? 1
        let pick = pickVerse(at: dayOfYear - 1 + moment.offset)
        return VerseEntry(
            date: date,
            verse: pick.verse,
            reference: pick.reference,
            affirmation: pick.affirmation,
            moment: moment
        )
    }

    /// Reads the bundled `verses.json` (v2 schema) and returns the
    /// `index`-th entry's `shortText` (preferred) or default-translation
    /// body, plus reference + affirmation. Falls back gracefully so a
    /// missing/changed JSON never empties the widget.
    private func pickVerse(at index: Int) -> (verse: String, reference: String, affirmation: String) {
        guard let url = Bundle.main.url(forResource: "verses", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let arr = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]],
              !arr.isEmpty
        else {
            return ("Be still, and know that I am God",
                    "Psalm 46:10",
                    "Right now, I stop trying to fix everything.")
        }
        let item = arr[((index % arr.count) + arr.count) % arr.count]

        // v2 shape: source.{reference, defaultTranslation, translations, shortText}
        if let source = item["source"] as? [String: Any] {
            let reference = (source["reference"] as? String) ?? "Psalm 46:10"
            let shortText = (source["shortText"] as? String)
            let defaultTranslation = (source["defaultTranslation"] as? String) ?? "NIV"
            let translations = (source["translations"] as? [String: String]) ?? [:]
            let body = shortText
                ?? translations[defaultTranslation]
                ?? translations.values.first
                ?? "Be still, and know that I am God"
            let affirmation = ((item["body"] as? [String: Any])?["affirmation"] as? String)
                ?? "Right now, I stop trying to fix everything."
            return (body, reference, affirmation)
        }

        // Legacy v1 shape: flat `verse` + `reference` + `affirmation`
        let verse       = (item["verse"]       as? String) ?? "Be still, and know that I am God"
        let reference   = (item["reference"]   as? String) ?? "Psalm 46:10"
        let affirmation = (item["affirmation"] as? String) ?? "Right now, I stop trying to fix everything."
        return (verse, reference, affirmation)
    }
}

// Per-moment cursor offset so morning/midday/evening on the same day
// don't show identical text. Mirrors the app's `Moment.offset`.
private extension WidgetMoment {
    var offset: Int {
        switch self {
        case .morning: return 0
        case .midday:  return 1
        case .evening: return 2
        }
    }
}

// MARK: - View root

struct VerseWidgetView: View {
    let entry: VerseEntry
    @Environment(\.widgetFamily) var family

    var body: some View {
        switch family {
        case .systemSmall:           SmallView(entry: entry)
        case .systemMedium:          MediumView(entry: entry)
        case .systemLarge:           LargeView(entry: entry)
        case .accessoryRectangular:  AccessoryRectangularView(entry: entry)
        case .accessoryInline:       AccessoryInlineView(entry: entry)
        case .accessoryCircular:     AccessoryCircularView(entry: entry)
        @unknown default:            SmallView(entry: entry)
        }
    }
}

// MARK: - Shared chrome bits

/// The brand's bracket-dashed reference, sized for the requested family.
/// `— PSALM 46:10 —` with hairlines flanking, mono caps centre.
private struct BracketedReference: View {
    let reference: String
    let dashWidth: CGFloat
    let fontSize: CGFloat
    let tracking: CGFloat

    var body: some View {
        HStack(spacing: 8) {
            Rectangle()
                .fill(WidgetBrand.coral.opacity(0.50))
                .frame(width: dashWidth, height: 0.6)
            Text(reference.uppercased())
                .font(.system(size: fontSize, weight: .regular, design: .monospaced))
                .tracking(tracking)
                .foregroundStyle(WidgetBrand.cream.opacity(0.72))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Rectangle()
                .fill(WidgetBrand.coral.opacity(0.50))
                .frame(width: dashWidth, height: 0.6)
        }
    }
}

/// The "today" sigil — a single warm-glow point with a soft halo.
/// Lit-coral when active, muted when not (we always treat the entry's
/// moment as active, but the helper accepts an alpha for symmetry).
private struct SigilDot: View {
    var size: CGFloat = 5
    var opacity: Double = 1.0
    var body: some View {
        Circle()
            .fill(WidgetBrand.coral)
            .frame(width: size, height: size)
            .shadow(color: WidgetBrand.coral.opacity(0.55 * opacity), radius: size * 0.9)
            .opacity(opacity)
    }
}

/// One-line micro eyebrow used by all home-screen sizes:
/// `— MORNING —` style, mono caps, tan accent.
private struct MomentEyebrow: View {
    let moment: WidgetMoment
    var fontSize: CGFloat = 7
    var tracking: CGFloat = 2.0
    var withDashes: Bool = false

    var body: some View {
        HStack(spacing: 6) {
            if withDashes {
                Rectangle()
                    .fill(WidgetBrand.tan.opacity(0.55))
                    .frame(width: 12, height: 0.5)
            }
            Text(moment.label)
                .font(.system(size: fontSize, weight: .regular, design: .monospaced))
                .tracking(tracking)
                .foregroundStyle(WidgetBrand.tan.opacity(0.85))
            if withDashes {
                Rectangle()
                    .fill(WidgetBrand.tan.opacity(0.55))
                    .frame(width: 12, height: 0.5)
            }
        }
    }
}

// MARK: - .systemSmall

private struct SmallView: View {
    let entry: VerseEntry

    var body: some View {
        ZStack(alignment: .topTrailing) {
            VStack(alignment: .leading, spacing: 0) {
                MomentEyebrow(moment: entry.moment)
                    .padding(.bottom, 8)

                Text(entry.verse)
                    .font(.system(.subheadline, design: .serif).italic())
                    .foregroundStyle(WidgetBrand.creamWarm)
                    .lineSpacing(2)
                    .lineLimit(5)
                    .minimumScaleFactor(0.85)
                    .multilineTextAlignment(.leading)
                    .shadow(color: .black.opacity(0.5), radius: 6, y: 1)

                Spacer(minLength: 6)

                HStack(spacing: 6) {
                    Rectangle()
                        .fill(WidgetBrand.coral.opacity(0.55))
                        .frame(width: 12, height: 0.6)
                    Text(entry.reference.uppercased())
                        .font(.system(size: 8, weight: .regular, design: .monospaced))
                        .tracking(1.4)
                        .foregroundStyle(WidgetBrand.cream.opacity(0.65))
                        .lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)

            // Sigil — top-right, the "today" mark.
            SigilDot(size: 5)
        }
    }
}

// MARK: - .systemMedium

private struct MediumView: View {
    let entry: VerseEntry

    var body: some View {
        ZStack(alignment: .topTrailing) {
            VStack(alignment: .leading, spacing: 0) {

                // Eyebrow + sigil row
                HStack {
                    MomentEyebrow(moment: entry.moment)
                    Spacer()
                    SigilDot(size: 5)
                }
                .padding(.bottom, 12)

                // Verse — italic Cormorant body, generous leading
                Text(entry.verse)
                    .font(.system(size: 17, weight: .regular, design: .serif).italic())
                    .foregroundStyle(WidgetBrand.creamWarm)
                    .lineSpacing(3)
                    .lineLimit(4)
                    .multilineTextAlignment(.leading)
                    .shadow(color: .black.opacity(0.5), radius: 8, y: 1)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Spacer(minLength: 8)

                // Bracket-dashed reference
                BracketedReference(
                    reference: entry.reference,
                    dashWidth: 14,
                    fontSize: 9,
                    tracking: 2.0
                )
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
}

// MARK: - .systemLarge

private struct LargeView: View {
    let entry: VerseEntry

    var body: some View {
        VStack(spacing: 0) {

            // ── Top eyebrow row ──
            MomentEyebrow(moment: entry.moment, withDashes: true)
                .padding(.top, 4)
                .frame(maxWidth: .infinity, alignment: .center)

            Spacer(minLength: 14)

            // ── Signature flourish hairline ──
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [.clear, WidgetBrand.coral.opacity(0.55), .clear],
                        startPoint: .leading, endPoint: .trailing
                    )
                )
                .frame(width: 36, height: 1)
                .padding(.bottom, 18)

            // ── Verse — the hero ──
            Text(entry.verse)
                .font(.system(size: 22, weight: .regular, design: .serif).italic())
                .foregroundStyle(WidgetBrand.creamWarm)
                .lineSpacing(5)
                .lineLimit(8)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.85)
                .shadow(color: .black.opacity(0.55), radius: 16, y: 2)
                .padding(.horizontal, 6)

            // ── Bracket-dashed reference ──
            BracketedReference(
                reference: entry.reference,
                dashWidth: 22,
                fontSize: 10,
                tracking: 2.4
            )
            .padding(.top, 18)

            Spacer(minLength: 12)

            // ── Hairline divider ──
            Rectangle()
                .fill(WidgetBrand.cream.opacity(0.10))
                .frame(height: 0.5)
                .padding(.horizontal, 24)
                .padding(.bottom, 10)

            // ── Affirmation excerpt — the user's voice ──
            Text(truncated(entry.affirmation, max: 90))
                .font(.system(size: 12, weight: .regular, design: .serif).italic())
                .foregroundStyle(WidgetBrand.cream.opacity(0.65))
                .lineSpacing(2)
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 18)

            Spacer(minLength: 8)

            // ── Wordmark + sigil ──
            HStack(spacing: 8) {
                Text("BESTILL")
                    .font(.system(size: 8, weight: .regular, design: .monospaced))
                    .tracking(3.2)
                    .foregroundStyle(WidgetBrand.tan.opacity(0.55))
                SigilDot(size: 4, opacity: 0.85)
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

// MARK: - Lock-screen accessories
//
// Lock-screen widgets render in a desaturated tint mode. They must NOT
// paint their own backgrounds — the system tints the foreground over
// the wallpaper. We keep these views token-aware (italic serif, mono
// caps reference) so the brand voice carries through.

private struct AccessoryRectangularView: View {
    let entry: VerseEntry
    var body: some View {
        Group {
            if #available(iOS 17, *) {
                content.containerBackground(for: .widget) { Color.clear }
            } else {
                content
            }
        }
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(entry.verse)
                .font(.system(.callout, design: .serif).italic())
                .lineLimit(2)
                .minimumScaleFactor(0.8)
            Text(entry.reference.uppercased())
                .font(.system(size: 9, weight: .regular, design: .monospaced))
                .tracking(1.4)
                .opacity(0.7)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct AccessoryInlineView: View {
    let entry: VerseEntry
    var body: some View {
        // Inline widgets are single-line system-styled by iOS. Use the
        // shortest possible string that still names the source.
        Text("\(entry.verse) — \(entry.reference)")
    }
}

private struct AccessoryCircularView: View {
    let entry: VerseEntry

    private var dayOfMonth: Int {
        Calendar.current.component(.day, from: entry.date)
    }

    var body: some View {
        Group {
            if #available(iOS 17, *) {
                content.containerBackground(for: .widget) { Color.clear }
            } else {
                content
            }
        }
    }

    private var content: some View {
        ZStack {
            Circle()
                .strokeBorder(.foreground.opacity(0.35), lineWidth: 0.7)
            VStack(spacing: -1) {
                Text("\(dayOfMonth)")
                    .font(.system(size: 22, weight: .regular, design: .serif).italic())
                Text(entry.moment.label.prefix(3))
                    .font(.system(size: 7, weight: .regular, design: .monospaced))
                    .tracking(1.0)
                    .opacity(0.8)
            }
        }
    }
}
