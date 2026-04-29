//
//  Persistence.swift
//  bestill
//
//  Saves and loads `AppState.Snapshot` from a single JSON file in the
//  app's Application Support directory. Writes are coalesced upstream
//  (in `AppState.schedulePersist`) so we never thrash the disk.
//
//  Why JSON-on-disk and not SwiftData?
//  ────────────────────────────────────
//  SwiftData is iOS 17+ only, and the project targets iOS 16+. JSON is
//  also dramatically simpler to debug — you can `cat` the file from the
//  simulator and see exactly what's in there.
//
//  When the iOS deployment target moves to 17, the swap is mechanical:
//    1. Annotate `AppState` with `@Observable`
//    2. Convert the Codable structs to `@Model` classes
//    3. Replace this file with `ModelContainer.bestill` setup
//
//  The shape of the data stays identical.
//

import Foundation

enum Persistence {

    /// Where we write the state file. `applicationSupportDirectory` is the
    /// right home for app-managed data the user can't see directly. Files
    /// here are backed up to iCloud unless excluded — which we want, so
    /// streaks survive a device migration.
    private static var fileURL: URL {
        let fm = FileManager.default
        let dir = (try? fm.url(
            for: .applicationSupportDirectory,
            in:  .userDomainMask,
            appropriateFor: nil,
            create: true
        )) ?? fm.temporaryDirectory
        return dir.appendingPathComponent("bestill.state.json")
    }

    // MARK: - Save

    /// Writes the snapshot atomically. Uses `.atomic` so a crash mid-write
    /// can never leave the file half-finished.
    static func save(_ snapshot: AppState.Snapshot) {
        do {
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            let data = try encoder.encode(snapshot)
            try data.write(to: fileURL, options: [.atomic])
        } catch {
            // In production, route this to a logger. For now, print so a
            // dev sees it during simulator runs without taking down the app.
            print("[Persistence] save failed: \(error)")
        }
    }

    // MARK: - Load

    /// Returns the saved snapshot, or `nil` if there isn't one (first run)
    /// or if the file is corrupt (the app should treat this as first run).
    static func load() -> AppState.Snapshot? {
        let url = fileURL
        guard FileManager.default.fileExists(atPath: url.path) else { return nil }
        do {
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            return try decoder.decode(AppState.Snapshot.self, from: data)
        } catch {
            print("[Persistence] load failed (treating as fresh install): \(error)")
            return nil
        }
    }

    // MARK: - Reset (debug + uninstall)

    /// Wipes the state file. Used by the "delete my data" button in
    /// settings, and by debug builds.
    static func reset() {
        try? FileManager.default.removeItem(at: fileURL)
    }
}
