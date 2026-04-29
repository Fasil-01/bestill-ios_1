//
//  ShareImageService.swift
//  bestill
//
//  Renders a SwiftUI shareable card to a 1080×1920 PNG on disk and
//  returns the file URL — handed straight to UIActivityViewController.
//
//  We render at native size with `scale = 1.0` because each share-card
//  view declares its own absolute frame at 1080×1920 (Stories / Reels /
//  TikTok aspect). Doubling via `scale = 2.0` would output 2160×3840,
//  which sociaol uploaders compress aggressively for diminishing return.
//

import SwiftUI
import UIKit

enum ShareImageService {

    /// Render the view to a temp PNG and return its URL. Returns nil if
    /// the renderer or PNG-encoding fails — caller should fall back to
    /// text share rather than presenting an empty activity sheet.
    @MainActor
    static func renderToURL<V: View>(_ view: V) -> URL? {
        let renderer = ImageRenderer(content: view)
        renderer.scale = 1.0
        guard let uiImage = renderer.uiImage else { return nil }
        guard let data = uiImage.pngData() else { return nil }

        let filename = "bestill-share-\(UUID().uuidString.prefix(8)).png"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(filename)
        do {
            try data.write(to: url, options: .atomic)
            return url
        } catch {
            return nil
        }
    }
}

/// Bridge UIActivityViewController into SwiftUI. Used by the reader's
/// share button to present an activity sheet with either an image URL
/// (default) or a formatted text payload (long-press).
struct ShareActivitySheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        let vc = UIActivityViewController(activityItems: items, applicationActivities: nil)
        // Exclude activities that don't make sense for a verse / quote
        // (e.g. assigning to a contact, printing) so the sheet stays
        // focused on social and messaging.
        vc.excludedActivityTypes = [
            .assignToContact, .print, .openInIBooks,
            .addToReadingList, .markupAsPDF
        ]
        return vc
    }

    func updateUIViewController(_ vc: UIActivityViewController, context: Context) {}
}
