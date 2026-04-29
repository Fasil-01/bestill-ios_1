//
//  bestillApp.swift
//  bestill
//
//  Created by the bestill team.
//  A quiet place each day.
//

import SwiftUI

@main
struct bestillApp: App {

    /// The single source of truth for the running app.
    /// Persisted to disk via `Persistence.swift`.
    @StateObject private var state = AppState.load()

    /// Forces dark mode app-wide. The brand is built around plum gradients
    /// and warm-glow glass; light mode would break the editorial feel.
    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(state)
                .preferredColorScheme(.dark)
                .tint(.brandWarmGlow)
                .onAppear {
                    state.boot()
                    // DevTools: --demoLibrary / --demoReader skip
                    // onboarding so the redesigned surfaces can be
                    // screenshotted directly.
                    let args = ProcessInfo.processInfo.arguments
                    if args.contains("--demoLibrary") || args.contains("--demoReader") {
                        if !state.onboarding.completed {
                            state.onboarding.completed = true
                            if state.onboarding.name == nil { state.onboarding.name = "Ife" }
                        }
                    }

                    // DevTools: --captureShareCards renders the three
                    // shareable cards (Verse / Affirmation / Quote) at
                    // 1080×1920 to NSTemporaryDirectory so they can be
                    // pulled via `xcrun simctl get_app_container … data`
                    // without driving the share button manually.
                    #if DEBUG
                    if args.contains("--captureShareCards") {
                        Task { @MainActor in
                            captureShareCardsToTemp()
                        }
                    }
                    #endif
                }
        }
    }
}

#if DEBUG
/// DevTools helper that renders all three shareable cards to fixed
/// filenames in NSTemporaryDirectory so a host script can pull them.
@MainActor
private func captureShareCardsToTemp() {
    let tmp = FileManager.default.temporaryDirectory

    let verse = VerseShareCard(
        verse: "You will keep in perfect peace those whose minds are fixed on you.",
        reference: "Isaiah 26:3"
    )
    let aff = AffirmationShareCard(
        affirmation: "I am held in perfect peace when I fix my mind on God."
    )
    let quote = QuoteShareCard(
        text: "You have made us for yourself, and our heart is restless until it rests in you.",
        author: "Augustine of Hippo",
        era: "Fourth century"
    )

    let pairs: [(any View, String)] = [
        (verse, "share-verse.png"),
        (aff,   "share-affirmation.png"),
        (quote, "share-quote.png"),
    ]

    for (view, name) in pairs {
        // Each card already declares its own 1080×1920 frame internally.
        if let url = ShareImageService.renderToURL(AnyView(view)) {
            let dest = tmp.appendingPathComponent(name)
            try? FileManager.default.removeItem(at: dest)
            try? FileManager.default.moveItem(at: url, to: dest)
        }
    }
}
#endif

/// The root chooses between onboarding and the reader based on saved state.
struct RootView: View {
    @EnvironmentObject private var state: AppState

    /// DevTools flag: launch with `--widgetPreview` to render the home-screen
    /// widget design inside the app (since the Widget Extension target isn't
    /// wired up in the project yet). See `WidgetPreviewView.swift`.
    private var widgetPreviewMode: Bool {
        ProcessInfo.processInfo.arguments.contains("--widgetPreview")
    }

    var body: some View {
        ZStack {
            if widgetPreviewMode {
                WidgetPreviewView()
            } else if state.onboarding.completed {
                ReaderView()
            } else {
                OnboardingFlow()
            }
        }
        .animation(.easeInOut(duration: 0.4), value: state.onboarding.completed)
    }
}
