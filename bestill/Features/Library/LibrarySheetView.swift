//
//  LibrarySheetView.swift
//  bestill · Phase 2 · Library
//
//  Slides up from the bottom of the reader on a cream `--paper-dark`
//  panel (#EDE7DC), per the prototype's `.library-panel` rule. Three
//  sections, in order:
//
//    1. Themes       — dark plum/sienna gradient tiles, 2-column grid.
//                      Each tile: icon · italic name · "N ENTRIES" mono caps.
//                      Header kicker shows "on {today's theme} today" with
//                      the active theme in warm-glow accent.
//    2. Your collection — two cream cards: Favorites (saved verses) and
//                         Your own words (journal entries). Counts read
//                         from `state.savedVerseIDs` / `state.journalEntries`,
//                         falling back to "nothing yet" when empty.
//    3. Browse all   — pill chips: All verses · Readings · Prayers · Quotes.
//
//  Tapping a theme sets `state.category` and dismisses, returning to the
//  reader with new content. Plus-locked items (none currently in the
//  prototype's library) would route to the paywall via `onPaywallRequest`.
//
//  Per `.lib-head`: section titles are 26pt Cormorant in dark plum
//  with an italic 14pt kicker to the right (dark plum at 0.48 opacity).
//

import SwiftUI
import UIKit  // UIImpactFeedbackGenerator for the heart save haptic

/// Anchored section identifiers for the library root. Used by the
/// jump-pill row at the top of the sheet to scroll directly to a
/// section without paging through the whole bookshelf. Each case
/// owns its `.anchorID` (used with `ScrollViewReader.scrollTo(_:)`)
/// and its display label.
enum LibrarySection: String, CaseIterable {
    case shelf, loop, themes, allLibrary

    var anchorID: String { "section-\(rawValue)" }

    /// Italic Cormorant label shown on the pill — short enough to fit
    /// 4-up on iPhone width without truncation, but recognisable as
    /// the section's name.
    var pillLabel: String {
        switch self {
        case .shelf:      return "Shelf"
        case .loop:       return "Loop"
        case .themes:     return "Themes"
        case .allLibrary: return "All"
        }
    }
}

/// Typed navigation routes inside the library. Each case corresponds
/// to one drilldown surface; the paths push onto a `NavigationStack`
/// so the cream paper-dark surface stays consistent throughout.
enum LibraryRoute: Hashable {
    case favorites
    case journal
    case browseVerses
    case browsePrayers
    case browseQuotes
    case browseWords
    case themeDetail(category: ContentCategory)
    case verseDetail(verseID: String)
    case quoteDetail(quoteID: String)
    case wordDetail(wordID: String)
}

struct LibrarySheetView: View {
    @EnvironmentObject private var state: AppState
    @StateObject private var content = ContentService.shared
    @Environment(\.dismiss) private var dismiss

    var onPaywallRequest: () -> Void = {}

    /// The navigation stack's path — drilldowns push onto this.
    @State private var path: [LibraryRoute] = {
        // DevTools: --demoThemeDetail<Category> pre-pushes a theme drilldown
        // (e.g. --demoThemeDetailGrace) so the new ThemeDetailView surface
        // can be screenshotted directly.
        let args = ProcessInfo.processInfo.arguments
        for cat in ContentCategory.allCases {
            if args.contains("--demoThemeDetail\(cat.rawValue.capitalized)") {
                return [.themeDetail(category: cat)]
            }
        }
        return []
    }()

    /// Cream paper-dark sheet backdrop — matches `.library-panel` /
    /// `--paper-dark` (#EDE7DC).
    private let paperDark = Color(red: 0xED/255, green: 0xE7/255, blue: 0xDC/255)

    /// SF Symbol for a given category — used by both the themes grid
    /// and the `ThemeDetailView` hero. Falls back to a generic glyph
    /// for any future categories that aren't in the table.
    static func symbol(for cat: ContentCategory) -> String {
        themes.first(where: { $0.0 == cat })?.1 ?? "circle.hexagongrid"
    }

    /// The 17 themes paired with their SF Symbol. Matches the prototype's
    /// `themesGrid` order and the icon set referenced via `<use href="#i-…">`.
    fileprivate static let themes: [(ContentCategory, String)] = [
        (.peace,     "drop.fill"),
        (.hope,      "sun.max.fill"),
        (.joy,       "music.note"),
        (.presence,  "circle.hexagongrid.fill"),
        (.healing,   "cross.case.fill"),
        (.lament,    "cloud.rain.fill"),
        (.gratitude, "heart.circle.fill"),
        (.awe,       "sparkles"),
        (.love,      "heart.fill"),
        (.mercy,     "hands.sparkles.fill"),
        (.surrender, "hand.raised.fill"),
        (.wisdom,    "lightbulb.fill"),
        (.strength,  "bolt.heart.fill"),
        (.hunger,    "leaf.fill"),
        (.justice,   "scalemass.fill"),
        (.trust,     "shield.fill"),
        (.wonder,    "star.fill"),
    ]

    var body: some View {
        NavigationStack(path: $path) {
            rootContent
                .navigationDestination(for: LibraryRoute.self) { route in
                    destination(for: route)
                }
        }
        .tint(Color.brandInk)
    }

    /// The library's home surface — "The Bookshelf".
    ///
    /// Designed as an editorial bookshelf rather than a settings page:
    /// salutation → continue card → your shelf → today's path + themes
    /// → the whole library → threshold sigil. Mirrors the home-screen
    /// widget's visual DNA in the Continue card so the transition from
    /// home screen → app reads as one continuous surface.
    private var rootContent: some View {
        ZStack(alignment: .top) {
            // Paper-dark cream surface with a sunrise halo top-center —
            // adds depth without ever painting a horizon.
            paperDark.ignoresSafeArea()
            RadialGradient(
                colors: [Color.brandCoral.opacity(0.10), .clear],
                center: UnitPoint(x: 0.5, y: 0.0),
                startRadius: 8, endRadius: 320
            )
            .ignoresSafeArea()
            .allowsHitTesting(false)

            ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Spacer().frame(height: 28)
                        .id("top")

                    // 1 ── Salutation
                    LibrarySalutation(
                        name: state.onboarding.displayName,
                        moment: state.currentMoment()
                    )
                    .padding(.bottom, 14)

                    // 1a ── Jump pills — quick access to each section
                    // without scrolling the whole bookshelf. Sits
                    // between the salutation and the Continue card so
                    // it's visible on first arrival; once the user
                    // scrolls past, they can return to the top to use
                    // it again.
                    jumpPillsRow(proxy: proxy)
                        .padding(.bottom, 18)

                    // 2 ── Continue Hero — today's curated verse, in widget chrome
                    if let v = currentVerse {
                        LibraryContinueCard(
                            verse: v,
                            momentLabel: state.currentMoment().label,
                            action: { path.append(.verseDetail(verseID: v.id)) }
                        )
                        .padding(.bottom, 32)
                    }

                    SectionDivider().padding(.bottom, 28)

                    // 3 ── Your shelf — Favorites + Your own words
                    libHead(
                        "Your shelf",
                        kicker: Text("what you keep")
                                    .foregroundStyle(Color.brandInk.opacity(0.48))
                    )
                    .id(LibrarySection.shelf.anchorID)
                    .padding(.bottom, 14)

                    HStack(spacing: 11) {
                        shelfCard(
                            title: "Favorites",
                            count: state.savedVerseIDs.count,
                            symbol: "heart.fill",
                            preview: latestFavoritePreview,
                            emptyLine: "Verses you keep / will gather here.",
                            action: { path.append(.favorites) }
                        )
                        shelfCard(
                            title: "Your own words",
                            count: state.journalEntries.count,
                            symbol: "pencil.and.outline",
                            preview: latestJournalPreview,
                            emptyLine: "What you write / waits patiently here.",
                            action: { path.append(.journal) }
                        )
                    }
                    .padding(.bottom, 36)

                    SectionDivider().padding(.bottom, 28)

                    // 3.5 ── Continue reading — picker for the post-practice
                    // contemplative loop. Auto resolves to whichever pool
                    // is largest in the current category; the others lock
                    // the loop to a single content type.
                    libHead(
                        "Continue reading",
                        kicker: Text("the loop")
                                    .foregroundStyle(Color.brandInk.opacity(0.48))
                    )
                    .id(LibrarySection.loop.anchorID)
                    .padding(.bottom, 14)

                    LoopTypePickerRow(selected: state.loopType) { picked in
                        state.loopType = picked
                        // Dismiss back to the reader so the loop picks up
                        // the new type immediately. ReaderView observes
                        // `state.loopType` and rebuilds when in loop mode;
                        // otherwise the choice is just stored as preference.
                        dismiss()
                    }
                    .padding(.bottom, 36)

                    SectionDivider().padding(.bottom, 28)

                    // 4 ── Today's path + the themes grid
                    libHead("Themes", kicker: themesKicker)
                        .id(LibrarySection.themes.anchorID)
                        .padding(.bottom, 14)

                    LazyVGrid(
                        columns: [
                            GridItem(.flexible(), spacing: 10),
                            GridItem(.flexible(), spacing: 10),
                        ],
                        spacing: 10
                    ) {
                        ForEach(Self.themes, id: \.0) { (cat, sym) in
                            themeTile(cat, symbol: sym)
                        }
                    }
                    .padding(.bottom, 12)

                    // Soft Plus footnote beneath the grid — only if
                    // there are coming-soon tiles AND the user hasn't
                    // already upgraded. The hourglass tiles already
                    // signal "more is coming"; this caption gives the
                    // upgrade pathway without being a hard gate.
                    if !state.subscription.isPlus, hasComingSoonThemes {
                        plusComingSoonFootnote
                            .padding(.bottom, 24)
                    }

                    SectionDivider().padding(.bottom, 28)

                    // 5 ── Browse the library — 2×2 rich rail
                    libHead(
                        "The whole library",
                        kicker: Text("every page")
                                    .foregroundStyle(Color.brandInk.opacity(0.48))
                    )
                    .id(LibrarySection.allLibrary.anchorID)
                    .padding(.bottom, 14)

                    LazyVGrid(
                        columns: [
                            GridItem(.flexible(), spacing: 11),
                            GridItem(.flexible(), spacing: 11),
                        ],
                        spacing: 11
                    ) {
                        browseTile(
                            title: "Verses",
                            symbol: "book.closed.fill",
                            count: content.verses.count,
                            action: { path.append(.browseVerses) }
                        )
                        browseTile(
                            title: "Words",
                            symbol: "character.book.closed.fill",
                            count: content.words.count,
                            action: { path.append(.browseWords) }
                        )
                        browseTile(
                            title: "Prayers",
                            symbol: "hands.sparkles.fill",
                            count: content.verses.count,
                            action: { path.append(.browsePrayers) }
                        )
                        browseTile(
                            title: "Quotes",
                            symbol: "quote.opening",
                            count: content.quotes.count,
                            action: { path.append(.browseQuotes) }
                        )
                    }
                    .padding(.bottom, 44)

                    // 6 ── Closing sigil — the threshold
                    ThresholdSigil()
                        .padding(.bottom, 56)
                        .id("bottom")
                }
                .padding(.horizontal, 22)
                .padding(.top, 8)
            }
            .scrollIndicators(.hidden)
#if DEBUG
            .onAppear {
                // DevTools: --demoLibraryBottom scrolls to the threshold
                // sigil so the lower sections can be screenshotted.
                // Wrapped in `#if DEBUG` so the launch-arg sniff never
                // runs in App Store builds.
                if ProcessInfo.processInfo.arguments.contains("--demoLibraryBottom") {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                        withAnimation(.easeOut(duration: 0.3)) {
                            proxy.scrollTo("bottom", anchor: .bottom)
                        }
                    }
                }
            }
#endif
            }

            // Close — cream-on-cream chip per `.library-close`.
            HStack {
                Spacer()
                Button {
                    onboardingSelectionTick()
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(Color.brandInk.opacity(0.65))
                        .frame(width: 44, height: 44)
                        .background(
                            Circle().fill(Color(red: 0xFD/255, green: 0xFB/255, blue: 0xF5/255))
                        )
                        .overlay(
                            Circle().strokeBorder(Color.brandInk.opacity(0.06), lineWidth: 0.5)
                        )
                        .shadow(color: .black.opacity(0.08), radius: 8, y: 2)
                }
                .accessibilityLabel("Close library")
            }
            .padding(.top, 12)
            .padding(.trailing, 18)
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    // MARK: - Bookshelf data helpers

    /// Today's curated verse — anchors the Continue hero.
    private var currentVerse: Verse? {
        let v = content.currentVerse(for: state)
        return v.id == "placeholder" ? nil : v
    }

    /// First saved verse (in disk order). Used for the Favorites
    /// peek-line on the shelf card.
    private var latestFavoritePreview: String? {
        guard !state.savedVerseIDs.isEmpty else { return nil }
        let saved = state.savedVerseIDs
        return content.verses.first(where: { saved.contains($0.id) })?.verse
    }

    /// Most recent journal note — used for the Journal peek-line.
    private var latestJournalPreview: String? {
        state.journalEntries.sorted { $0.createdAt > $1.createdAt }.first?.note
    }

    /// Maps a route to its drilldown view. Each leaf view manages its
    /// own header + back affordance so the cream surface stays seamless.
    @ViewBuilder
    private func destination(for route: LibraryRoute) -> some View {
        switch route {
        case .favorites:
            FavoritesListView(path: $path)
        case .journal:
            JournalListView(path: $path)
        case .browseVerses:
            BrowseListView(kind: .verses,  path: $path)
        case .browsePrayers:
            BrowseListView(kind: .prayers, path: $path)
        case .browseQuotes:
            BrowseListView(kind: .quotes,  path: $path)
        case .browseWords:
            BrowseListView(kind: .words,   path: $path)
        case .themeDetail(let cat):
            ThemeDetailView(category: cat, path: $path)
        case .verseDetail(let id):
            if let v = content.verses.first(where: { $0.id == id }) {
                VerseDetailView(verse: v, path: $path)
            } else {
                LibraryEmptyView(message: "This verse isn’t available.", path: $path)
            }
        case .quoteDetail(let id):
            if let q = content.quotes.first(where: { $0.id == id }) {
                QuoteDetailView(quote: q, path: $path)
            } else {
                LibraryEmptyView(message: "This quote isn’t available.", path: $path)
            }
        case .wordDetail(let id):
            if let w = content.words.first(where: { $0.id == id }) {
                WordDetailView(word: w, path: $path)
            } else {
                LibraryEmptyView(message: "This word isn’t available.", path: $path)
            }
        }
    }

    // MARK: - Themes kicker
    //
    // Renders "on <category> today" with the category in warm-glow tan
    // (brandLink) — mirrors the prototype's `.lib-head .accent` rule.

    @ViewBuilder
    private var themesKicker: some View {
        if let cat = state.category {
            (Text("on ")
                .foregroundColor(Color.brandInk.opacity(0.48))
             + Text(cat.label)
                .foregroundColor(Color.brandLink)
             + Text(" today")
                .foregroundColor(Color.brandInk.opacity(0.48)))
        } else {
            Text("all themes today")
                .foregroundColor(Color.brandInk.opacity(0.48))
        }
    }

    // MARK: - Section head (`.lib-head`)
    //
    // Generic over the kicker so callers can pass either a styled
    // composition (themes) or a plain Text (collection / browse).

    private func libHead<Kicker: View>(_ title: String, kicker: Kicker) -> some View {
        HStack(alignment: .lastTextBaseline) {
            Text(title)
                .font(.brandDisplay(size: 26, italic: false))
                .foregroundStyle(Color.brandInk)
            Spacer()
            kicker
                .font(.brandBody(size: 14))
        }
    }

    // MARK: - Theme tile (`.theme-tile`)
    //
    // Icon at top, name + count at bottom. Active tile gets a warm-glow
    // dot in the top-right corner per `.tile-dot`.

    // MARK: - Jump pills
    //
    // Horizontal row of four pills near the top of the library that
    // scroll directly to each section. Useful when the bookshelf
    // grows past one screen — users can jump to Themes or All
    // without paging the salutation, Continue card, and shelf.

    private func jumpPillsRow(proxy: ScrollViewProxy) -> some View {
        HStack(spacing: 8) {
            ForEach(LibrarySection.allCases, id: \.self) { section in
                jumpPill(section: section, proxy: proxy)
            }
        }
        .padding(.horizontal, 22)
    }

    private func jumpPill(section: LibrarySection, proxy: ScrollViewProxy) -> some View {
        Button {
            onboardingSelectionTick()
            withAnimation(BrandAnimation.medium) {
                proxy.scrollTo(section.anchorID, anchor: .top)
            }
        } label: {
            Text(section.pillLabel)
                .font(.brandBody(size: 13, italic: true))
                .foregroundStyle(Color.brandInk.opacity(0.78))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 9)
                .background(
                    Capsule()
                        .fill(Color.brandInk.opacity(0.05))
                )
                .overlay(
                    Capsule()
                        .strokeBorder(Color.brandInk.opacity(0.10), lineWidth: 0.5)
                )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Jump to \(section.pillLabel)")
        .accessibilityHint("Scrolls the library to the \(section.pillLabel) section")
    }

    /// `true` when at least one theme in the catalog has zero backing
    /// content. Drives the "Plus" footnote underneath the themes grid
    /// — we only surface the upgrade hint when there's actually
    /// something coming.
    private var hasComingSoonThemes: Bool {
        Self.themes.contains { (cat, _) in entryCount(for: cat) == 0 }
    }

    /// Tasteful Plus signal under the themes grid — italic Cormorant,
    /// muted ink, with a coral italic "bestill plus" callout that
    /// taps through to the paywall. No lock icon, no alarmist
    /// framing — just an editorial hint that more is on the way.
    private var plusComingSoonFootnote: some View {
        Button {
            onboardingSelectionTick()
            onPaywallRequest()
        } label: {
            (
                Text("More themes are on the way — first to arrive with ")
                    .foregroundColor(Color.brandInk.opacity(0.55))
                + Text("bestill plus")
                    .foregroundColor(Color.brandCoral)
                + Text(".")
                    .foregroundColor(Color.brandInk.opacity(0.55))
            )
            .font(.brandBody(size: 13, italic: true))
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 18)
            .padding(.vertical, 10)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("More themes are on the way. First to arrive with bestill Plus.")
        .accessibilityHint("Opens the bestill Plus paywall")
    }

    private func themeTile(_ cat: ContentCategory, symbol: String) -> some View {
        let isSelected = state.category == cat
        let count = entryCount(for: cat)
        let isComingSoon = (count == 0)

        return Button {
            // Drill into the theme so the user can browse every verse,
            // affirmation, prayer, quote and word filed under it.
            // Coming-soon themes don't drill — they're not yet
            // backed by content, so the destination would be empty.
            guard !isComingSoon else { return }
            path.append(.themeDetail(category: cat))
        } label: {
            ZStack(alignment: .topTrailing) {
                VStack(alignment: .leading, spacing: 0) {
                    // Icon — coral-tinted hourglass for coming-soon
                    // tiles, brand-cream symbol for live themes.
                    Image(systemName: isComingSoon ? "hourglass" : symbol)
                        .font(.system(size: 20, weight: .regular))
                        .foregroundStyle(
                            isComingSoon
                                ? Color.brandWarmGlow.opacity(0.78)
                                : Color.brandCream.opacity(0.92)
                        )
                        .frame(width: 26, height: 26, alignment: .leading)
                        .shadow(color: .black.opacity(0.35), radius: 4, y: 1)

                    Spacer(minLength: 0)

                    Text(cat.label)
                        .font(.brandDisplay(size: 19))
                        .foregroundStyle(
                            Color.brandCream.opacity(isComingSoon ? 0.62 : 1.0)
                        )
                        .shadow(color: .black.opacity(0.35), radius: 4, y: 1)
                    Text(isComingSoon ? "COMING SOON" : entryCountLine(count))
                        .font(.brandKicker(size: 9))
                        .tracking(BrandTracking.label)
                        .foregroundStyle(
                            isComingSoon
                                ? Color.brandWarmGlow.opacity(0.78)
                                : Color.brandCream.opacity(0.55)
                        )
                        .padding(.top, 5)
                }
                .padding(EdgeInsets(top: 18, leading: 16, bottom: 15, trailing: 16))
                .frame(maxWidth: .infinity, alignment: .leading)
                .frame(minHeight: 124, alignment: .topLeading)

                // Selected dot — warm-glow, top-right
                if isSelected {
                    Circle()
                        .fill(Color.brandLink)
                        .frame(width: 7, height: 7)
                        .shadow(color: Color.brandLink.opacity(0.55), radius: 4)
                        .padding(14)
                }
            }
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(themeTileGradient)
                    .opacity(isComingSoon ? 0.55 : 1.0)   // desaturate empty
            )
            .overlay(
                // Soft top radial — emulates `.theme-tile::before` halo
                RadialGradient(
                    colors: [Color.brandCream.opacity(0.09), .clear],
                    center: UnitPoint(x: 0.5, y: -0.2),
                    startRadius: 10,
                    endRadius: 140
                )
                .clipShape(RoundedRectangle(cornerRadius: 18))
                .allowsHitTesting(false)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .strokeBorder(
                        isSelected ? Color.brandLink.opacity(0.45) :
                        (isComingSoon ? Color.brandWarmGlow.opacity(0.20) : .clear),
                        lineWidth: 1
                    )
            )
            .shadow(color: .black.opacity(isSelected ? 0.20 : 0.10), radius: 10, y: 4)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(
            isComingSoon
                ? "\(cat.label), coming soon"
                : "\(cat.label), \(entryCountLine(count).lowercased())\(isSelected ? ", selected as today's theme" : "")"
        )
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    /// `linear-gradient(165deg, #3b2a1a 0%, #4a3528 35%, #2a1f2a 100%)`
    private var themeTileGradient: LinearGradient {
        LinearGradient(
            stops: [
                .init(color: Color(red: 0x3B/255, green: 0x2A/255, blue: 0x1A/255), location: 0.00),
                .init(color: Color(red: 0x4A/255, green: 0x35/255, blue: 0x28/255), location: 0.35),
                .init(color: Color(red: 0x2A/255, green: 0x1F/255, blue: 0x2A/255), location: 1.00),
            ],
            startPoint: UnitPoint(x: 0.18, y: 0.0),
            endPoint:   UnitPoint(x: 0.82, y: 1.0)
        )
    }

    // MARK: - Shelf card (`Your shelf` row)
    //
    // Cream-on-cream rounded card with the title in italic display,
    // count caps, and — when content exists — a single italic peek-line
    // showing the latest item, like a book spine on a shelf. When empty,
    // a two-line poem replaces the count + peek pair so the surface
    // never reads as "empty database row".

    private func shelfCard(
        title: String,
        count: Int,
        symbol: String,
        preview: String?,
        emptyLine: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .top, spacing: 8) {
                    Text(title)
                        .font(.brandDisplay(size: 20))
                        .foregroundStyle(Color.brandInk)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    Image(systemName: symbol)
                        .font(.system(size: 13, weight: .regular))
                        .foregroundStyle(Color.brandInk.opacity(0.45))
                }
                .padding(.bottom, count == 0 ? 10 : 8)

                if count == 0 {
                    Text(emptyLine)
                        .font(.brandBody(size: 13, italic: true))
                        .foregroundStyle(Color.brandInk.opacity(0.42))
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                        .multilineTextAlignment(.leading)
                } else {
                    Text(entryCountLine(count))
                        .font(.brandKicker(size: 9))
                        .tracking(BrandTracking.label)
                        .foregroundStyle(Color.brandInk.opacity(0.48))
                        .padding(.bottom, 8)

                    if let preview, !preview.isEmpty {
                        // Italic peek-line — the spine of the latest item.
                        Text(preview)
                            .font(.brandBody(size: 12, italic: true))
                            .foregroundStyle(Color.brandInk.opacity(0.55))
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                Spacer(minLength: 0)
            }
            .padding(EdgeInsets(top: 18, leading: 18, bottom: 16, trailing: 18))
            .frame(maxWidth: .infinity, minHeight: 132, alignment: .topLeading)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(
                        LinearGradient(
                            stops: [
                                .init(color: Color.brandInk.opacity(0.055), location: 0.0),
                                .init(color: Color.brandInk.opacity(0.086), location: 1.0),
                            ],
                            startPoint: UnitPoint(x: 0.2, y: 0.0),
                            endPoint:   UnitPoint(x: 0.8, y: 1.0)
                        )
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .strokeBorder(Color.brandInk.opacity(0.06), lineWidth: 0.5)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Browse tile (`The whole library` 2×2 rail)
    //
    // Replaces the older pill chips. Each tile is a small editorial
    // card: italic title, mono-caps count, and a glyph in the
    // bottom-right corner. Same paper-on-paper warmth as the shelf
    // cards but slightly squarer to read as a "category".

    private func browseTile(
        title: String,
        symbol: String,
        count: Int,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            ZStack(alignment: .bottomTrailing) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(title)
                        .font(.brandDisplay(size: 19))
                        .foregroundStyle(Color.brandInk)
                    Text(entryCountLine(count))
                        .font(.brandKicker(size: 9))
                        .tracking(BrandTracking.label)
                        .foregroundStyle(Color.brandInk.opacity(0.48))
                    Spacer(minLength: 0)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Image(systemName: symbol)
                    .font(.system(size: 18, weight: .regular))
                    .foregroundStyle(Color.brandInk.opacity(0.32))
            }
            .padding(EdgeInsets(top: 16, leading: 16, bottom: 14, trailing: 16))
            .frame(maxWidth: .infinity, minHeight: 84, alignment: .topLeading)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(Color.brandInk.opacity(0.05))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .strokeBorder(Color.brandInk.opacity(0.08), lineWidth: 0.5)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Helpers

    /// Total verses + quotes + words with this category — drives the
    /// "N ENTRIES" line on each tile.
    private func entryCount(for cat: ContentCategory) -> Int {
        content.verses.lazy.filter { $0.category == cat }.count
        + content.quotes.lazy.filter { $0.category == cat }.count
        + content.words.lazy.filter  { $0.category == cat }.count
    }

    /// Mono-caps "N ENTRIES / 1 ENTRY / NOTHING YET" string — drives both
    /// the theme-tile count line and the collection-card subtitle.
    private func entryCountLine(_ count: Int) -> String {
        switch count {
        case 0:  return "NOTHING YET"
        case 1:  return "1 ENTRY"
        default: return "\(count) ENTRIES"
        }
    }
}

// MARK: - Shared chrome
//
// All drilldowns share the cream paper-dark backdrop and a tight
// custom header — back chevron + italic title. Using a custom header
// (rather than the default nav bar) keeps the surface visually
// continuous with the library root.

private let libraryPaperDark = Color(red: 0xED/255, green: 0xE7/255, blue: 0xDC/255)

private struct LibraryHeader: View {
    let title: String
    let kicker: String?
    @Binding var path: [LibraryRoute]

    var body: some View {
        HStack(alignment: .center, spacing: 0) {
            Button {
                onboardingSelectionTick()
                if !path.isEmpty { path.removeLast() }
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 15, weight: .medium))
                    Text("Library")
                        .font(.brandBody(size: 15, italic: false))
                }
                .foregroundStyle(Color.brandInk.opacity(0.7))
                .padding(.vertical, 10)
                .padding(.trailing, 8)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Back to library")
            .accessibilityHint("Returns to the library home")

            Spacer(minLength: 8)

            // Title group, marked as a single accessibility unit + .header
            // trait so VoiceOver users can navigate by heading rather
            // than scrubbing through every label on the page.
            VStack(alignment: .trailing, spacing: 1) {
                Text(title)
                    .font(.brandDisplay(size: 22))
                    .foregroundStyle(Color.brandInk)
                if let kicker, !kicker.isEmpty {
                    Text(kicker)
                        .font(.brandKicker(size: 9))
                        .tracking(BrandTracking.label)
                        .foregroundStyle(Color.brandInk.opacity(0.42))
                }
            }
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)
        }
        .padding(.horizontal, 22)
        .padding(.top, 8)
        .padding(.bottom, 10)
    }
}

/// Cream row shell used by every list. Subtle hairline separator
/// between rows; tap action provided by the caller. Adds a soft
/// press-state scale for tactile feedback, fires a selection-tick
/// haptic on tap, and hides the decorative chevron from VoiceOver
/// so row navigation reads as one combined unit.
private struct LibraryRow<Content: View>: View {
    let action: () -> Void
    @ViewBuilder var content: () -> Content

    var body: some View {
        Button(action: {
            onboardingSelectionTick()
            action()
        }) {
            HStack(alignment: .top, spacing: 12) {
                content()
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Color.brandInk.opacity(0.32))
                    .padding(.top, 4)
                    .accessibilityHidden(true)   // decorative
            }
            .padding(.vertical, 14)
            .padding(.horizontal, 22)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(LibraryRowPressStyle())
    }
}

/// Custom button style that scales the row down by 1% on press —
/// just enough to confirm the tap landed without distracting from
/// the cream paper-dark surface. Animated with the brand's short
/// timing tier so all press feedback in the app shares one cadence.
struct LibraryRowPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.99 : 1.0)
            .animation(BrandAnimation.micro, value: configuration.isPressed)
    }
}

private struct LibraryHairline: View {
    var body: some View {
        Rectangle()
            .fill(Color.brandInk.opacity(0.06))
            .frame(height: 0.5)
            .padding(.horizontal, 22)
    }
}

/// Empty-state placeholder for any drilldown that has nothing to show.
private struct LibraryEmptyState: View {
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: 10) {
            Text(title)
                .font(.brandDisplay(size: 22))
                .foregroundStyle(Color.brandInk.opacity(0.7))
            Text(message)
                .font(.brandBody(size: 15, italic: false))
                .foregroundStyle(Color.brandInk.opacity(0.5))
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 32)
        .padding(.vertical, 60)
        .frame(maxWidth: .infinity)
    }
}

/// Fallback for a missing item (deleted content the path still references).
private struct LibraryEmptyView: View {
    let message: String
    @Binding var path: [LibraryRoute]

    var body: some View {
        ZStack {
            libraryPaperDark.ignoresSafeArea()
            VStack(spacing: 0) {
                LibraryHeader(title: "Not found", kicker: nil, path: $path)
                LibraryEmptyState(title: "Missing", message: message)
                Spacer()
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }
}

// MARK: - Favorites
//
// Saved verses, ordered by save order (Set isn't ordered, so we lift
// from `state.savedVerseIDs` via the verse list to preserve the
// curated order on disk).

private struct FavoritesListView: View {
    @EnvironmentObject private var state: AppState
    @StateObject private var content = ContentService.shared
    @Binding var path: [LibraryRoute]

    private var savedVerses: [Verse] {
        let saved = state.savedVerseIDs
        return content.verses.filter { saved.contains($0.id) }
    }

    var body: some View {
        ZStack {
            libraryPaperDark.ignoresSafeArea()
            VStack(spacing: 0) {
                LibraryHeader(
                    title: "Favorites",
                    kicker: kickerText,
                    path: $path
                )

                if savedVerses.isEmpty {
                    LibraryEmptyState(
                        title: "Nothing saved yet",
                        message: "Tap the heart on any verse to keep it here."
                    )
                    Spacer()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 0) {
                            ForEach(Array(savedVerses.enumerated()), id: \.element.id) { (idx, v) in
                                LibraryRow(action: {
                                    path.append(.verseDetail(verseID: v.id))
                                }) {
                                    VerseRowContent(verse: v)
                                }
                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                    Button(role: .destructive) {
                                        state.savedVerseIDs.remove(v.id)
                                    } label: {
                                        Label("Unsave", systemImage: "heart.slash.fill")
                                    }
                                }
                                if idx < savedVerses.count - 1 {
                                    LibraryHairline()
                                }
                            }
                        }
                        .padding(.bottom, 40)
                    }
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    private var kickerText: String {
        switch state.savedVerseIDs.count {
        case 0:  return "NOTHING SAVED"
        case 1:  return "1 SAVED"
        default: return "\(state.savedVerseIDs.count) SAVED"
        }
    }
}

/// One verse row: reference (mono caps) + verse opening, truncated.
/// Combined into one accessibility unit so VoiceOver announces it as
/// "Verse, John 3:16, For God so loved the world…" instead of three
/// fragmented announcements.
private struct VerseRowContent: View {
    let verse: Verse

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(verse.reference.uppercased())
                .font(.brandKicker(size: 9))
                .tracking(BrandTracking.label)
                .foregroundStyle(Color.brandInk.opacity(0.5))
            Text(verse.verse)
                .font(.brandDisplay(size: 17))
                .foregroundStyle(Color.brandInk)
                .multilineTextAlignment(.leading)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Verse, \(verse.reference), \(verse.verse)")
    }
}

// MARK: - Journal
//
// User's own words. Linked back to the verse that prompted them so
// the row can show both the note and the verse reference.

private struct JournalListView: View {
    @EnvironmentObject private var state: AppState
    @StateObject private var content = ContentService.shared
    @Binding var path: [LibraryRoute]

    /// Tapping a journal row used to navigate to the verse detail —
    /// useful for context, frustrating for editing. Now the row opens
    /// an edit sheet (`JournalEditSheet`) where the user can revise
    /// their note in place. The verse-detail navigation is still
    /// available as a secondary action from inside the edit sheet.
    @State private var editingEntry: JournalEntry?

    /// Newest first.
    private var entries: [JournalEntry] {
        state.journalEntries.sorted { $0.createdAt > $1.createdAt }
    }

    var body: some View {
        ZStack {
            libraryPaperDark.ignoresSafeArea()
            VStack(spacing: 0) {
                LibraryHeader(
                    title: "Your own words",
                    kicker: kickerText,
                    path: $path
                )

                if entries.isEmpty {
                    LibraryEmptyState(
                        title: "Nothing written yet",
                        message: "When you save a verse, the note you write lives here."
                    )
                    Spacer()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 0) {
                            ForEach(Array(entries.enumerated()), id: \.element.id) { (idx, entry) in
                                LibraryRow(action: {
                                    editingEntry = entry
                                }) {
                                    JournalRowContent(entry: entry, content: content)
                                }
                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                    Button(role: .destructive) {
                                        delete(entry)
                                    } label: {
                                        Label("Delete", systemImage: "trash.fill")
                                    }
                                }
                                if idx < entries.count - 1 {
                                    LibraryHairline()
                                }
                            }
                        }
                        .padding(.bottom, 40)
                    }
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .sheet(item: $editingEntry) { entry in
            JournalEditSheet(
                entry: entry,
                onOpenVerse: {
                    editingEntry = nil
                    // Allow the sheet's dismissal animation to settle
                    // before pushing the verse detail; otherwise the
                    // navigation stack pushes mid-transition and reads
                    // as a stutter.
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.32) {
                        path.append(.verseDetail(verseID: entry.verseID))
                    }
                }
            )
            .environmentObject(state)
            .presentationDetents([.medium, .large])
        }
    }

    private var kickerText: String {
        switch state.journalEntries.count {
        case 0:  return "NOTHING YET"
        case 1:  return "1 ENTRY"
        default: return "\(state.journalEntries.count) ENTRIES"
        }
    }

    private func delete(_ entry: JournalEntry) {
        state.journalEntries.removeAll { $0.id == entry.id }
    }
}

// MARK: ════════════════════════════════════════════════════════════════
//  JournalEditSheet — in-context note editor
// ══════════════════════════════════════════════════════════════════════

/// Lightweight modal for editing a journal entry's note in place.
/// Tapping a row in JournalListView opens this sheet at medium
/// detent (drag up for full); the user can revise the note and tap
/// Save without leaving the journal context. A secondary "Open
/// verse" link below the editor keeps the original "see what I was
/// reflecting on" path one tap away.
private struct JournalEditSheet: View {
    @EnvironmentObject private var state: AppState
    @StateObject private var content = ContentService.shared
    @Environment(\.dismiss) private var dismiss

    let entry: JournalEntry
    let onOpenVerse: () -> Void

    @State private var draftNote: String
    @FocusState private var noteFocused: Bool

    init(entry: JournalEntry, onOpenVerse: @escaping () -> Void) {
        self.entry = entry
        self.onOpenVerse = onOpenVerse
        _draftNote = State(initialValue: entry.note)
    }

    private static let dateFmt: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "MMM d · yyyy"
        return f
    }()

    private var verseRef: String {
        content.verses.first { $0.id == entry.verseID }?.reference ?? "Saved"
    }

    private var hasUnsavedChanges: Bool {
        draftNote.trimmingCharacters(in: .whitespacesAndNewlines)
            != entry.note.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        ZStack {
            libraryPaperDark.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                topBar
                referenceLine
                editor
                openVerseLink
                Spacer(minLength: 0)
            }
        }
        .onAppear {
            // Brief delay so the sheet's enter animation finishes
            // before the keyboard rises — same delay we use on
            // onboarding's name input for the same reason.
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                noteFocused = true
            }
        }
    }

    // MARK: Top bar

    private var topBar: some View {
        HStack {
            Button {
                onboardingSelectionTick()
                dismiss()
            } label: {
                Text("Cancel")
                    .font(.brandBody(size: 15))
                    .foregroundStyle(Color.brandInk.opacity(0.7))
            }
            .accessibilityLabel("Cancel editing")

            Spacer()

            Text("Edit note")
                .font(.brandDisplay(size: 18))
                .foregroundStyle(Color.brandInk)

            Spacer()

            Button {
                save()
            } label: {
                Text("Save")
                    .font(.brandBody(size: 15))
                    .foregroundStyle(
                        hasUnsavedChanges
                            ? Color.brandCoral
                            : Color.brandInk.opacity(0.35)
                    )
            }
            .disabled(!hasUnsavedChanges)
            .accessibilityLabel(hasUnsavedChanges ? "Save changes" : "Save changes, no changes to save")
        }
        .padding(.horizontal, 22)
        .padding(.top, 14)
        .padding(.bottom, 6)
    }

    // MARK: Reference + date line

    private var referenceLine: some View {
        HStack(spacing: 8) {
            Text(verseRef.uppercased())
                .font(.brandKicker(size: 9))
                .tracking(BrandTracking.label)
                .foregroundStyle(Color.brandInk.opacity(0.55))
            Text("·")
                .foregroundStyle(Color.brandInk.opacity(0.3))
            Text(Self.dateFmt.string(from: entry.createdAt).uppercased())
                .font(.brandKicker(size: 9))
                .tracking(BrandTracking.label)
                .foregroundStyle(Color.brandInk.opacity(0.42))
        }
        .padding(.horizontal, 22)
        .padding(.top, 8)
    }

    // MARK: Editor

    private var editor: some View {
        TextEditor(text: $draftNote)
            .font(.brandBody(size: 17, italic: false))
            .foregroundStyle(Color.brandInk)
            .focused($noteFocused)
            .scrollContentBackground(.hidden)   // let the paper-dark backdrop show
            .padding(.horizontal, 18)
            .padding(.top, 14)
            .frame(minHeight: 180)
            .accessibilityLabel("Note text")
    }

    // MARK: Open-verse footer link

    private var openVerseLink: some View {
        Button {
            onboardingSelectionTick()
            onOpenVerse()
        } label: {
            HStack(spacing: 6) {
                Image(systemName: "book")
                    .font(.system(size: 13, weight: .regular))
                Text("Open the verse")
                    .font(.brandBody(size: 14, italic: true))
            }
            .foregroundStyle(Color.brandInk.opacity(0.62))
            .padding(.horizontal, 22)
            .padding(.vertical, 10)
        }
        .accessibilityLabel("Open the verse this note was written about")
    }

    // MARK: Save

    /// Save the edit. The mutation finds the existing entry by id and
    /// replaces its note in place — preserving `createdAt` and
    /// `verseID` so sort order doesn't jump and the verse linkage
    /// stays intact. Fires a soft selection tick before dismissing
    /// so the gesture lands tactilely.
    private func save() {
        onboardingSelectionTick()
        guard let idx = state.journalEntries.firstIndex(where: { $0.id == entry.id }) else {
            dismiss()
            return
        }
        var updated = state.journalEntries[idx]
        updated.note = draftNote.trimmingCharacters(in: .whitespacesAndNewlines)
        state.journalEntries[idx] = updated
        dismiss()
    }
}

private struct JournalRowContent: View {
    let entry: JournalEntry
    let content: ContentService

    private static let dateFmt: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "MMM d · yyyy"
        return f
    }()

    private var verseRef: String {
        content.verses.first { $0.id == entry.verseID }?.reference ?? "Saved"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Text(verseRef.uppercased())
                    .font(.brandKicker(size: 9))
                    .tracking(BrandTracking.label)
                    .foregroundStyle(Color.brandInk.opacity(0.5))
                Text("·")
                    .font(.brandKicker(size: 9))
                    .foregroundStyle(Color.brandInk.opacity(0.3))
                Text(Self.dateFmt.string(from: entry.createdAt).uppercased())
                    .font(.brandKicker(size: 9))
                    .tracking(BrandTracking.label)
                    .foregroundStyle(Color.brandInk.opacity(0.4))
            }
            Text(entry.note)
                .font(.brandBody(size: 16, italic: false))
                .foregroundStyle(Color.brandInk.opacity(0.9))
                .multilineTextAlignment(.leading)
                .lineLimit(3)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(
            "Journal entry, \(verseRef), \(Self.dateFmt.string(from: entry.createdAt)), \(entry.note)"
        )
    }
}

// MARK: - Browse
//
// Generic list filtered by content kind. Verses and Prayers both
// pull from `content.verses` (a "Prayer" row surfaces the prayer
// text rather than the verse text).

private enum BrowseKind {
    case verses, prayers, quotes, words

    var title: String {
        switch self {
        case .verses:  return "All verses"
        case .prayers: return "Prayers"
        case .quotes:  return "Quotes"
        case .words:   return "Words"
        }
    }
}

private struct BrowseListView: View {
    @EnvironmentObject private var state: AppState
    @StateObject private var content = ContentService.shared
    let kind: BrowseKind
    @Binding var path: [LibraryRoute]

    var body: some View {
        ZStack {
            libraryPaperDark.ignoresSafeArea()
            VStack(spacing: 0) {
                LibraryHeader(
                    title: kind.title,
                    kicker: kickerText,
                    path: $path
                )
                ScrollView {
                    LazyVStack(spacing: 0) {
                        switch kind {
                        case .verses:  versesRows
                        case .prayers: prayersRows
                        case .quotes:  quotesRows
                        case .words:   wordsRows
                        }
                    }
                    .padding(.bottom, 40)
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    private var kickerText: String {
        let n: Int
        switch kind {
        case .verses:  n = content.verses.count
        case .prayers: n = content.verses.count   // every verse carries a prayer
        case .quotes:  n = content.quotes.count
        case .words:   n = content.words.count
        }
        return n == 1 ? "1 ENTRY" : "\(n) ENTRIES"
    }

    @ViewBuilder
    private var versesRows: some View {
        let items = content.verses
        ForEach(Array(items.enumerated()), id: \.element.id) { (idx, v) in
            LibraryRow(action: {
                path.append(.verseDetail(verseID: v.id))
            }) {
                VerseRowContent(verse: v)
            }
            if idx < items.count - 1 { LibraryHairline() }
        }
    }

    @ViewBuilder
    private var prayersRows: some View {
        let items = content.verses
        ForEach(Array(items.enumerated()), id: \.element.id) { (idx, v) in
            LibraryRow(action: {
                path.append(.verseDetail(verseID: v.id))
            }) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(v.reference.uppercased())
                        .font(.brandKicker(size: 9))
                        .tracking(BrandTracking.label)
                        .foregroundStyle(Color.brandInk.opacity(0.5))
                    Text(v.prayer)
                        .font(.brandBody(size: 16, italic: false))
                        .foregroundStyle(Color.brandInk.opacity(0.9))
                        .multilineTextAlignment(.leading)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            if idx < items.count - 1 { LibraryHairline() }
        }
    }

    @ViewBuilder
    private var quotesRows: some View {
        let items = content.quotes
        ForEach(Array(items.enumerated()), id: \.element.id) { (idx, q) in
            LibraryRow(action: {
                path.append(.quoteDetail(quoteID: q.id))
            }) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(q.author.uppercased())
                        .font(.brandKicker(size: 9))
                        .tracking(BrandTracking.label)
                        .foregroundStyle(Color.brandInk.opacity(0.5))
                    Text("“\(q.text)”")
                        .font(.brandDisplay(size: 17))
                        .foregroundStyle(Color.brandInk)
                        .multilineTextAlignment(.leading)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            if idx < items.count - 1 { LibraryHairline() }
        }
    }

    @ViewBuilder
    private var wordsRows: some View {
        let items = content.words
        ForEach(Array(items.enumerated()), id: \.element.id) { (idx, w) in
            LibraryRow(action: {
                path.append(.wordDetail(wordID: w.id))
            }) {
                HStack(alignment: .firstTextBaseline, spacing: 14) {
                    Text(w.nativeText)
                        .font(w.script == .hebrew || w.script == .aramaic
                              ? .brandHebrew(size: 22)
                              : .brandDisplay(size: 22))
                        .foregroundStyle(Color.brandInk)
                        .environment(\.layoutDirection, w.script.isRTL ? .rightToLeft : .leftToRight)
                        .frame(minWidth: 56, alignment: .leading)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(w.transliteration.uppercased())
                            .font(.brandKicker(size: 9))
                            .tracking(BrandTracking.label)
                            .foregroundStyle(Color.brandInk.opacity(0.5))
                        Text(w.meaning)
                            .font(.brandBody(size: 16, italic: false))
                            .foregroundStyle(Color.brandInk.opacity(0.9))
                            .multilineTextAlignment(.leading)
                            .lineLimit(2)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            if idx < items.count - 1 { LibraryHairline() }
        }
    }
}

// MARK: - Verse detail
//
// Shows the verse, its affirmation, the prayer, and the reflection
// question. A heart in the header toggles save state; the share
// link composes a tidy plaintext bundle.

private struct VerseDetailView: View {
    @EnvironmentObject private var state: AppState
    let verse: Verse
    @Binding var path: [LibraryRoute]

    private var isSaved: Bool {
        state.savedVerseIDs.contains(verse.id)
    }

    private var shareText: String {
        """
        \(verse.verse)
        — \(verse.reference) (\(verse.translation))

        \(verse.affirmation)

        \(verse.prayer)
        """
    }

    var body: some View {
        ZStack {
            libraryPaperDark.ignoresSafeArea()
            VStack(spacing: 0) {
                detailHeader
                ScrollView {
                    VStack(alignment: .leading, spacing: 28) {
                        // Reference + translation
                        HStack(spacing: 8) {
                            Text(verse.reference.uppercased())
                                .font(.brandKicker(size: 10))
                                .tracking(BrandTracking.reference)
                                .foregroundStyle(Color.brandInk.opacity(0.55))
                            Text("·")
                                .foregroundStyle(Color.brandInk.opacity(0.3))
                            Text(verse.translation.uppercased())
                                .font(.brandKicker(size: 10))
                                .tracking(BrandTracking.label)
                                .foregroundStyle(Color.brandInk.opacity(0.45))
                        }

                        // Verse body — italic display serif
                        Text(verse.verse)
                            .font(.brandDisplay(size: 28))
                            .foregroundStyle(Color.brandInk)
                            .lineSpacing(4)
                            .fixedSize(horizontal: false, vertical: true)

                        sectionLabel("Affirmation")
                        Text(verse.affirmation)
                            .font(.brandBody(size: 18, italic: false))
                            .foregroundStyle(Color.brandInk.opacity(0.9))
                            .lineSpacing(3)
                            .fixedSize(horizontal: false, vertical: true)

                        sectionLabel("Prayer")
                        Text(verse.prayer)
                            .font(.brandBody(size: 17, italic: false))
                            .foregroundStyle(Color.brandInk.opacity(0.88))
                            .lineSpacing(3)
                            .fixedSize(horizontal: false, vertical: true)

                        if !verse.reflection.isEmpty {
                            sectionLabel("Reflection")
                            Text(verse.reflection)
                                .font(.brandDisplay(size: 19))
                                .foregroundStyle(Color.brandInk.opacity(0.85))
                                .lineSpacing(3)
                                .fixedSize(horizontal: false, vertical: true)
                        }

                        Spacer(minLength: 60)
                    }
                    .padding(.horizontal, 22)
                    .padding(.top, 8)
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    private var detailHeader: some View {
        HStack(alignment: .center, spacing: 0) {
            Button {
                onboardingSelectionTick()
                if !path.isEmpty { path.removeLast() }
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(Color.brandInk.opacity(0.7))
                    .frame(width: 44, height: 44)         // 44pt min hit-target
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Back to library")

            Spacer()

            HStack(spacing: 10) {
                ShareLink(item: shareText) {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 16, weight: .regular))
                        .foregroundStyle(Color.brandInk.opacity(0.7))
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Share verse")

                Button(action: toggleSave) {
                    Image(systemName: isSaved ? "heart.fill" : "heart")
                        .font(.system(size: 17, weight: .regular))
                        .foregroundStyle(isSaved ? Color.brandCoral : Color.brandInk.opacity(0.7))
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                        // Tiny scale lift on every flip — gives the heart
                        // a soft "felt" beat instead of an instant swap.
                        .scaleEffect(isSaved ? 1.08 : 1.0)
                        .animation(BrandAnimation.bouncy, value: isSaved)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(isSaved ? "Unsave verse" : "Save verse")
            }
        }
        .padding(.horizontal, 14)
        .padding(.top, 6)
    }

    /// Toggles the save state, fires a medium impact haptic to confirm
    /// the gesture landed, and wraps the state mutation in a brand
    /// short animation so the heart icon's color + scale transition
    /// reads as one coherent motion.
    private func toggleSave() {
        let gen = UIImpactFeedbackGenerator(style: .medium)
        gen.prepare()
        gen.impactOccurred(intensity: 0.7)
        withAnimation(BrandAnimation.short) {
            if isSaved {
                state.savedVerseIDs.remove(verse.id)
            } else {
                state.savedVerseIDs.insert(verse.id)
            }
        }
    }

    private func sectionLabel(_ s: String) -> some View {
        Text(s.uppercased())
            .font(.brandKicker(size: 9))
            .tracking(BrandTracking.eyebrow)
            .foregroundStyle(Color.brandLink)
            .padding(.bottom, -16) // pull the next paragraph close
    }
}

// MARK: - Quote detail

private struct QuoteDetailView: View {
    let quote: Quote
    @Binding var path: [LibraryRoute]

    private var shareText: String {
        var attribution = quote.author
        if let s = quote.source { attribution += ", \(s)" }
        if let y = quote.year   { attribution += " (\(y))" }
        return "“\(quote.text)”\n— \(attribution)"
    }

    var body: some View {
        ZStack {
            libraryPaperDark.ignoresSafeArea()
            VStack(spacing: 0) {
                header
                ScrollView {
                    VStack(alignment: .leading, spacing: 26) {
                        Text(quote.author.uppercased())
                            .font(.brandKicker(size: 10))
                            .tracking(BrandTracking.reference)
                            .foregroundStyle(Color.brandInk.opacity(0.55))

                        Text("“\(quote.text)”")
                            .font(.brandDisplay(size: 26))
                            .foregroundStyle(Color.brandInk)
                            .lineSpacing(4)
                            .fixedSize(horizontal: false, vertical: true)

                        if quote.source != nil || quote.year != nil {
                            VStack(alignment: .leading, spacing: 4) {
                                if let s = quote.source {
                                    Text(s)
                                        .font(.brandBody(size: 15))
                                        .foregroundStyle(Color.brandInk.opacity(0.7))
                                }
                                if let y = quote.year {
                                    Text(y.uppercased())
                                        .font(.brandKicker(size: 9))
                                        .tracking(BrandTracking.label)
                                        .foregroundStyle(Color.brandInk.opacity(0.45))
                                }
                            }
                        }

                        Spacer(minLength: 60)
                    }
                    .padding(.horizontal, 22)
                    .padding(.top, 12)
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    private var header: some View {
        HStack(alignment: .center, spacing: 0) {
            Button {
                onboardingSelectionTick()
                if !path.isEmpty { path.removeLast() }
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(Color.brandInk.opacity(0.7))
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Back to library")

            Spacer()

            ShareLink(item: shareText) {
                Image(systemName: "square.and.arrow.up")
                    .font(.system(size: 16, weight: .regular))
                    .foregroundStyle(Color.brandInk.opacity(0.7))
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Share quote")
        }
        .padding(.horizontal, 14)
        .padding(.top, 6)
    }
}

// MARK: - Word detail

private struct WordDetailView: View {
    let word: Word
    @Binding var path: [LibraryRoute]

    private var shareText: String {
        var s = "\(word.nativeText) · \(word.transliteration)\n\(word.meaning)\n— \(word.reference)\n\n\(word.story)"
        if let n = word.nuance, !n.isEmpty {
            s += "\n\n\(n)"
        }
        return s
    }

    var body: some View {
        ZStack {
            libraryPaperDark.ignoresSafeArea()
            VStack(spacing: 0) {
                header
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        // Native script — large, RTL-aware
                        Text(word.nativeText)
                            .font(word.script == .hebrew || word.script == .aramaic
                                  ? .brandHebrew(size: 56)
                                  : .brandDisplay(size: 52, italic: false))
                            .foregroundStyle(Color.brandInk)
                            .environment(\.layoutDirection, word.script.isRTL ? .rightToLeft : .leftToRight)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        // Transliteration · meaning
                        VStack(alignment: .leading, spacing: 6) {
                            Text(word.transliteration)
                                .font(.brandDisplay(size: 22))
                                .foregroundStyle(Color.brandInk.opacity(0.85))
                            Text(word.meaning)
                                .font(.brandBody(size: 17, italic: false))
                                .foregroundStyle(Color.brandInk.opacity(0.75))
                                .fixedSize(horizontal: false, vertical: true)
                        }

                        // Reference eyebrow
                        Text(word.reference.uppercased())
                            .font(.brandKicker(size: 9))
                            .tracking(BrandTracking.reference)
                            .foregroundStyle(Color.brandLink)

                        // Story
                        Text(word.story)
                            .font(.brandBody(size: 17, italic: false))
                            .foregroundStyle(Color.brandInk.opacity(0.9))
                            .lineSpacing(4)
                            .fixedSize(horizontal: false, vertical: true)

                        if let nuance = word.nuance, !nuance.isEmpty {
                            Rectangle()
                                .fill(Color.brandInk.opacity(0.08))
                                .frame(height: 0.5)
                                .padding(.vertical, 4)
                            Text(nuance)
                                .font(.brandBody(size: 16, italic: false))
                                .foregroundStyle(Color.brandInk.opacity(0.78))
                                .lineSpacing(4)
                                .fixedSize(horizontal: false, vertical: true)
                        }

                        Spacer(minLength: 60)
                    }
                    .padding(.horizontal, 22)
                    .padding(.top, 12)
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    private var header: some View {
        HStack(alignment: .center, spacing: 0) {
            Button {
                onboardingSelectionTick()
                if !path.isEmpty { path.removeLast() }
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(Color.brandInk.opacity(0.7))
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Back to library")

            Spacer()

            Text(word.script.rawValue.uppercased())
                .font(.brandKicker(size: 9))
                .tracking(BrandTracking.label)
                .foregroundStyle(Color.brandInk.opacity(0.45))

            Spacer()

            ShareLink(item: shareText) {
                Image(systemName: "square.and.arrow.up")
                    .font(.system(size: 16, weight: .regular))
                    .foregroundStyle(Color.brandInk.opacity(0.7))
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Share word")
        }
        .padding(.horizontal, 14)
        .padding(.top, 6)
    }
}

// MARK: - Theme detail
//
// Drilldown that lists every piece of content filed under a given
// theme: verses, the affirmations attached to those verses, the
// prayers attached to those verses, related quotes, and related
// words. Each section is hidden when empty so a sparse theme reads
// as quiet rather than broken.

private struct ThemeDetailView: View {
    @EnvironmentObject private var state: AppState
    @StateObject private var content = ContentService.shared
    @Environment(\.dismiss) private var dismiss
    let category: ContentCategory
    @Binding var path: [LibraryRoute]

    private var verses: [Verse] {
        content.verses.filter { $0.category == category }
    }
    private var quotes: [Quote] {
        content.quotes.filter { $0.category == category }
    }
    private var words: [Word] {
        content.words.filter { $0.category == category }
    }

    private var totalCount: Int {
        verses.count + quotes.count + words.count
    }

    private var kicker: String {
        switch totalCount {
        case 0:  return "NOTHING YET"
        case 1:  return "1 ENTRY"
        default: return "\(totalCount) ENTRIES"
        }
    }

    var body: some View {
        ZStack {
            libraryPaperDark.ignoresSafeArea()
            VStack(spacing: 0) {
                LibraryHeader(
                    title: category.label,
                    kicker: kicker,
                    path: $path
                )

                ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        // ── Hero strip — a small dark plum tile that
                        // identifies the theme + offers "use as today's
                        // theme" as a secondary action.
                        ThemeDetailHero(
                            category: category,
                            symbol: LibrarySheetView.symbol(for: category),
                            isActive: state.category == category,
                            setActive: {
                                state.category = category
                                dismiss()
                            }
                        )
                        .padding(.horizontal, 22)
                        .padding(.top, 8)
                        .padding(.bottom, 24)

                        // ── Verses
                        if !verses.isEmpty {
                            themeSectionLabel("Verses", count: verses.count)
                            ForEach(Array(verses.enumerated()), id: \.element.id) { (idx, v) in
                                LibraryRow(action: {
                                    path.append(.verseDetail(verseID: v.id))
                                }) { VerseRowContent(verse: v) }
                                if idx < verses.count - 1 { LibraryHairline() }
                            }
                            Spacer().frame(height: 28)
                        }

                        // ── Affirmations (one per verse — surface the
                        // affirmation text with reference eyebrow).
                        if !verses.isEmpty {
                            themeSectionLabel("Affirmations", count: verses.count)
                            ForEach(Array(verses.enumerated()), id: \.element.id) { (idx, v) in
                                LibraryRow(action: {
                                    path.append(.verseDetail(verseID: v.id))
                                }) {
                                    AffirmationRowContent(verse: v)
                                }
                                if idx < verses.count - 1 { LibraryHairline() }
                            }
                            Spacer().frame(height: 28)
                        }

                        // ── Prayers (one per verse).
                        if !verses.isEmpty {
                            themeSectionLabel("Prayers", count: verses.count)
                            ForEach(Array(verses.enumerated()), id: \.element.id) { (idx, v) in
                                LibraryRow(action: {
                                    path.append(.verseDetail(verseID: v.id))
                                }) {
                                    PrayerRowContent(verse: v)
                                }
                                if idx < verses.count - 1 { LibraryHairline() }
                            }
                            Spacer().frame(height: 28)
                        }

                        // ── Quotes (filtered by category)
                        if !quotes.isEmpty {
                            themeSectionLabel("Quotes", count: quotes.count)
                            ForEach(Array(quotes.enumerated()), id: \.element.id) { (idx, q) in
                                LibraryRow(action: {
                                    path.append(.quoteDetail(quoteID: q.id))
                                }) {
                                    QuoteRowContent(quote: q)
                                }
                                if idx < quotes.count - 1 { LibraryHairline() }
                            }
                            Spacer().frame(height: 28)
                        }

                        // ── Words (filtered by category)
                        if !words.isEmpty {
                            themeSectionLabel("Words", count: words.count)
                            ForEach(Array(words.enumerated()), id: \.element.id) { (idx, w) in
                                LibraryRow(action: {
                                    path.append(.wordDetail(wordID: w.id))
                                }) {
                                    WordRowContent(word: w)
                                }
                                if idx < words.count - 1 { LibraryHairline() }
                            }
                            Spacer().frame(height: 28)
                        }

                        // Empty-state when no content of any kind
                        if totalCount == 0 {
                            LibraryEmptyState(
                                title: "Nothing here yet",
                                message: "This theme is still being gathered. Come back as the library grows."
                            )
                        }

                        Spacer(minLength: 60)
                            .id("themeBottom")
                    }
                    .padding(.bottom, 20)
                }
                .scrollIndicators(.hidden)
#if DEBUG
                .onAppear {
                    // DevTools: --demoThemeDetailScroll scrolls to the
                    // bottom so the lower sections (Affirmations / Prayers
                    // / Quotes / Words) can be screenshotted. Wrapped in
                    // `#if DEBUG` so the launch-arg sniff never runs in
                    // App Store builds.
                    if ProcessInfo.processInfo.arguments.contains("--demoThemeDetailScroll") {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                            withAnimation(.easeOut(duration: 0.35)) {
                                proxy.scrollTo("themeBottom", anchor: .bottom)
                            }
                        }
                    }
                }
#endif
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    /// Sectioned heading inside the theme detail — italic display
    /// title left, "N · TYPE" mono kicker right, with a hairline rule
    /// underneath. Mirrors the print-book "list of figures" rhythm.
    private func themeSectionLabel(_ title: String, count: Int) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .lastTextBaseline) {
                Text(title)
                    .font(.brandDisplay(size: 22))
                    .foregroundStyle(Color.brandInk)
                Spacer()
                Text(count == 1 ? "1" : "\(count)")
                    .font(.brandKicker(size: 9))
                    .tracking(BrandTracking.label)
                    .foregroundStyle(Color.brandInk.opacity(0.5))
            }
            // Decorative hairline beneath — hidden from a11y so it
            // doesn't interrupt navigation by heading.
            Rectangle()
                .fill(Color.brandInk.opacity(0.10))
                .frame(height: 0.5)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, 22)
        .padding(.top, 6)
        .padding(.bottom, 6)
        // Combined unit so VoiceOver reads "Verses, 56" once, with
        // the .isHeader trait so users navigating by heading
        // ("rotor → headings") can skip directly between sections.
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title), \(count) \(count == 1 ? "entry" : "entries")")
        .accessibilityAddTraits(.isHeader)
    }
}

/// Hero band at the top of a theme detail — large icon on a plum
/// gradient with the theme name and a "use as today's path" CTA.
private struct ThemeDetailHero: View {
    let category: ContentCategory
    let symbol: String
    let isActive: Bool
    let setActive: () -> Void

    var body: some View {
        ZStack {
            // Plum gradient surface — same family as the theme tiles
            LinearGradient(
                stops: [
                    .init(color: Color(red: 0x3B/255, green: 0x2A/255, blue: 0x1A/255), location: 0.00),
                    .init(color: Color(red: 0x4A/255, green: 0x35/255, blue: 0x28/255), location: 0.45),
                    .init(color: Color(red: 0x2A/255, green: 0x1F/255, blue: 0x2A/255), location: 1.00),
                ],
                startPoint: UnitPoint(x: 0.18, y: 0.0),
                endPoint:   UnitPoint(x: 0.82, y: 1.0)
            )
            RadialGradient(
                colors: [Color.brandCream.opacity(0.10), .clear],
                center: UnitPoint(x: 0.5, y: -0.2),
                startRadius: 10, endRadius: 180
            )

            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .top, spacing: 14) {
                    Image(systemName: symbol)
                        .font(.system(size: 26, weight: .regular))
                        .foregroundStyle(Color.brandCream.opacity(0.92))
                        .shadow(color: .black.opacity(0.35), radius: 4, y: 1)

                    VStack(alignment: .leading, spacing: 4) {
                        Text(category.label)
                            .font(.brandDisplay(size: 28))
                            .foregroundStyle(Color.brandCream)
                            .shadow(color: .black.opacity(0.35), radius: 4, y: 1)
                        Text(isActive ? "YOUR PATH TODAY" : "A PATH YOU CAN TAKE")
                            .font(.brandKicker(size: 9))
                            .tracking(BrandTracking.label)
                            .foregroundStyle(
                                isActive
                                    ? Color.brandLink
                                    : Color.brandCream.opacity(0.55)
                            )
                    }
                    Spacer()
                    if isActive {
                        Circle()
                            .fill(Color.brandLink)
                            .frame(width: 7, height: 7)
                            .shadow(color: Color.brandLink.opacity(0.55), radius: 4)
                    }
                }

                if !isActive {
                    Button(action: setActive) {
                        HStack(spacing: 8) {
                            Image(systemName: "arrow.up.right.circle")
                                .font(.system(size: 13, weight: .regular))
                            Text("Read this theme today")
                                .font(.brandBody(size: 14, italic: true))
                        }
                        .foregroundStyle(Color.brandLink)
                        .padding(.vertical, 9)
                        .padding(.horizontal, 14)
                        .background(
                            Capsule().fill(Color.brandCream.opacity(0.08))
                        )
                        .overlay(
                            Capsule().strokeBorder(Color.brandCream.opacity(0.18), lineWidth: 0.5)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(EdgeInsets(top: 18, leading: 18, bottom: 18, trailing: 18))
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .strokeBorder(Color.white.opacity(0.05), lineWidth: 0.5)
        )
        .shadow(color: .black.opacity(0.14), radius: 12, y: 6)
    }
}

/// Affirmation row — italic affirmation excerpt with a reference eyebrow.
private struct AffirmationRowContent: View {
    let verse: Verse
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(verse.reference.uppercased())
                .font(.brandKicker(size: 9))
                .tracking(BrandTracking.label)
                .foregroundStyle(Color.brandInk.opacity(0.5))
            Text(verse.affirmation)
                .font(.brandDisplay(size: 17))
                .foregroundStyle(Color.brandInk.opacity(0.92))
                .multilineTextAlignment(.leading)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Affirmation, \(verse.reference), \(verse.affirmation)")
    }
}

/// Prayer row — body-weight prayer excerpt with a reference eyebrow.
private struct PrayerRowContent: View {
    let verse: Verse
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(verse.reference.uppercased())
                .font(.brandKicker(size: 9))
                .tracking(BrandTracking.label)
                .foregroundStyle(Color.brandInk.opacity(0.5))
            Text(verse.prayer)
                .font(.brandBody(size: 16, italic: false))
                .foregroundStyle(Color.brandInk.opacity(0.9))
                .multilineTextAlignment(.leading)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Prayer, \(verse.reference), \(verse.prayer)")
    }
}

/// Quote row — author eyebrow with the quoted text in italic display.
private struct QuoteRowContent: View {
    let quote: Quote
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(quote.author.uppercased())
                .font(.brandKicker(size: 9))
                .tracking(BrandTracking.label)
                .foregroundStyle(Color.brandInk.opacity(0.5))
            Text("“\(quote.text)”")
                .font(.brandDisplay(size: 17))
                .foregroundStyle(Color.brandInk)
                .multilineTextAlignment(.leading)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Quote from \(quote.author), \(quote.text)")
    }
}

/// Word row — native script + transliteration + meaning (RTL-aware).
private struct WordRowContent: View {
    let word: Word
    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 14) {
            Text(word.nativeText)
                .font(word.script == .hebrew || word.script == .aramaic
                      ? .brandHebrew(size: 22)
                      : .brandDisplay(size: 22))
                .foregroundStyle(Color.brandInk)
                .environment(\.layoutDirection, word.script.isRTL ? .rightToLeft : .leftToRight)
                .frame(minWidth: 56, alignment: .leading)
            VStack(alignment: .leading, spacing: 4) {
                Text(word.transliteration.uppercased())
                    .font(.brandKicker(size: 9))
                    .tracking(BrandTracking.label)
                    .foregroundStyle(Color.brandInk.opacity(0.5))
                Text(word.meaning)
                    .font(.brandBody(size: 16, italic: false))
                    .foregroundStyle(Color.brandInk.opacity(0.9))
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(
            "Word, \(word.transliteration), meaning \(word.meaning)"
        )
    }
}

// MARK: - Bookshelf editorial components
//
// The four pieces that lift the Library from "settings panel" into
// "editorial bookshelf": a personal salutation, a Continue hero that
// mirrors the home-screen widget's chrome, ornamental section
// dividers, and a closing threshold sigil.

/// "Good evening, Ife." — italic display greeting + monospaced
/// time-of-day eyebrow. Sets the tone before any content lands.
private struct LibrarySalutation: View {
    let name: String
    let moment: Moment

    private var greeting: String {
        switch moment {
        case .morning: return "Good morning"
        case .midday:  return "Good afternoon"
        case .evening: return "Good evening"
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                Rectangle()
                    .fill(Color.brandCoral.opacity(0.55))
                    .frame(width: 14, height: 0.6)
                Text(moment.label.uppercased())
                    .font(.brandKicker(size: 9))
                    .tracking(BrandTracking.eyebrow)
                    .foregroundStyle(Color.brandInk.opacity(0.55))
                Rectangle()
                    .fill(Color.brandCoral.opacity(0.55))
                    .frame(width: 14, height: 0.6)
                Spacer()
            }

            // iOS 16-compatible: use `.foregroundColor` (not `.foregroundStyle`)
            // for `Text` concatenation operands.
            (Text("\(greeting), ")
                .foregroundColor(Color.brandInk.opacity(0.78))
             + Text(name)
                .foregroundColor(Color.brandInk)
             + Text(".")
                .foregroundColor(Color.brandInk.opacity(0.78)))
                .font(.brandDisplay(size: 30))
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            Text("a quiet shelf to return to.")
                .font(.brandBody(size: 14, italic: true))
                .foregroundStyle(Color.brandInk.opacity(0.5))
        }
    }
}

/// The Continue hero card — picks up today's curated verse on a
/// plum-gradient surface that mirrors the home-screen widget. The
/// visual continuity from widget → app is intentional: the user
/// taps into the same brand atmosphere they see all day on their
/// home screen.
private struct LibraryContinueCard: View {
    let verse: Verse
    let momentLabel: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack(alignment: .topTrailing) {
                // Atmosphere — same plum gradient + sunrise halo + bleed
                // as the production widget background.
                ZStack {
                    LinearGradient(
                        stops: [
                            .init(color: Color.brandInk,                                                   location: 0.00),
                            .init(color: Color(red: 0x22/255, green: 0x18/255, blue: 0x12/255), location: 0.55),
                            .init(color: Color(red: 0x14/255, green: 0x0E/255, blue: 0x12/255), location: 1.00),
                        ],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    )
                    RadialGradient(
                        colors: [Color.brandCoral.opacity(0.16), .clear],
                        center: UnitPoint(x: 0.95, y: 0.0),
                        startRadius: 6, endRadius: 220
                    )
                    RadialGradient(
                        colors: [Color.brandPlumDeep.opacity(0.85), .clear],
                        center: UnitPoint(x: 0.0, y: 1.0),
                        startRadius: 4, endRadius: 240
                    )
                }

                VStack(alignment: .leading, spacing: 16) {
                    // Continue eyebrow with sigil
                    HStack(spacing: 8) {
                        Text("CONTINUE · \(momentLabel.uppercased())")
                            .font(.system(size: 9, weight: .regular, design: .monospaced))
                            .tracking(2.0)
                            .foregroundStyle(Color.brandLink.opacity(0.85))
                        Spacer()
                        // Sigil dot
                        Circle()
                            .fill(Color.brandCoral)
                            .frame(width: 6, height: 6)
                            .shadow(color: Color.brandCoral.opacity(0.55), radius: 5)
                    }

                    // Italic verse — the page itself
                    Text(verse.verse.trimmingCharacters(in: .punctuationCharacters))
                        .font(.system(size: 19, weight: .regular, design: .serif).italic())
                        .foregroundStyle(Color.brandCreamWarm)
                        .lineSpacing(3)
                        .lineLimit(4)
                        .multilineTextAlignment(.leading)
                        .shadow(color: .black.opacity(0.5), radius: 8, y: 1)

                    // Bracket-dashed reference + "open" affordance
                    HStack(spacing: 10) {
                        Rectangle()
                            .fill(Color.brandCoral.opacity(0.55))
                            .frame(width: 16, height: 0.6)
                        Text(verse.reference.uppercased())
                            .font(.system(size: 9, weight: .regular, design: .monospaced))
                            .tracking(2.0)
                            .foregroundStyle(Color.brandCream.opacity(0.72))
                            .lineLimit(1)
                        Rectangle()
                            .fill(Color.brandCoral.opacity(0.55))
                            .frame(width: 16, height: 0.6)
                        Spacer()
                        Image(systemName: "arrow.up.right")
                            .font(.system(size: 11, weight: .regular))
                            .foregroundStyle(Color.brandCream.opacity(0.55))
                    }
                }
                .padding(EdgeInsets(top: 22, leading: 22, bottom: 22, trailing: 22))
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.06), lineWidth: 0.5)
            )
            .shadow(color: .black.opacity(0.18), radius: 16, y: 8)
        }
        .buttonStyle(.plain)
    }
}

/// A horizontal hairline with a single coral sigil dot at center —
/// the editorial "·" between movements. Replaces stark whitespace
/// between sections with a deliberate breath.
private struct SectionDivider: View {
    var body: some View {
        HStack(spacing: 12) {
            Rectangle()
                .fill(Color.brandInk.opacity(0.10))
                .frame(height: 0.5)
            Circle()
                .fill(Color.brandCoral.opacity(0.6))
                .frame(width: 4, height: 4)
                .shadow(color: Color.brandCoral.opacity(0.4), radius: 2)
            Rectangle()
                .fill(Color.brandInk.opacity(0.10))
                .frame(height: 0.5)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 6)
    }
}

/// Closing flourish — a vertical line + sigil + line + "BESTILL"
/// wordmark, signaling end-of-page like a chapter mark in a printed
/// book. Echoes the bottom of the systemLarge widget so the surface
/// closes with the same gesture the widget uses.
private struct ThresholdSigil: View {
    var body: some View {
        VStack(spacing: 14) {
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [.clear, Color.brandCoral.opacity(0.55), .clear],
                        startPoint: .leading, endPoint: .trailing
                    )
                )
                .frame(width: 50, height: 1)

            Circle()
                .fill(Color.brandCoral)
                .frame(width: 5, height: 5)
                .shadow(color: Color.brandCoral.opacity(0.55), radius: 4)

            Text("BESTILL")
                .font(.system(size: 9, weight: .regular, design: .monospaced))
                .tracking(3.6)
                .foregroundStyle(Color.brandInk.opacity(0.42))
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Continue reading · loop type picker
//
// A tight horizontal row of four chips — Auto · Verses · Affirmations
// · Voices — that locks the post-practice contemplative loop to a
// single content type. The selected chip glows in coral on a darker
// fill; the others sit on the same paper-on-paper warmth as the
// browse tiles. Tapping any chip writes through to `state.loopType`
// so the choice survives sessions; ReaderView observes the value and
// rebuilds when in loop mode.

private struct LoopTypePickerRow: View {
    let selected: LoopType
    let onPick: (LoopType) -> Void

    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 8) {
                ForEach(LoopType.allCases, id: \.self) { type in
                    LoopTypeChip(
                        label:      type.label,
                        descriptor: type.descriptor,
                        isSelected: type == selected,
                        action:     { onPick(type) }
                    )
                }
            }
            // Italic Cormorant descriptor of the currently-selected
            // chip, so the user always knows what the loop will do
            // before they enter it. Crossfades on selection change.
            Text(selected.descriptor)
                .font(.brandBody(size: 12, italic: true))
                .foregroundStyle(Color.brandInk.opacity(0.55))
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .id(selected)
                .transition(.opacity)
                .animation(BrandAnimation.short, value: selected)
        }
    }
}

private struct LoopTypeChip: View {
    let label: String
    let descriptor: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: {
            onboardingSelectionTick()
            action()
        }) {
            Text(label)
                .font(.brandBody(size: 13, italic: true))
                .foregroundStyle(
                    isSelected ? Color.brandCream : Color.brandInk.opacity(0.72)
                )
                .frame(maxWidth: .infinity)
                .padding(.vertical, 11)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(
                            isSelected
                                ? Color.brandCoral.opacity(0.85)
                                : Color.brandInk.opacity(0.05)
                        )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .strokeBorder(
                            isSelected
                                ? Color.brandCoral.opacity(0.55)
                                : Color.brandInk.opacity(0.08),
                            lineWidth: 0.5
                        )
                )
                .shadow(
                    color: isSelected
                        ? Color.brandCoral.opacity(0.35)
                        : .clear,
                    radius: 6, y: 2
                )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityHint(descriptor)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    LibrarySheetView()
        .environmentObject(AppState())
}
