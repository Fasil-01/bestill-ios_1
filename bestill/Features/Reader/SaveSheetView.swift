//
//  SaveSheetView.swift
//  bestill · Phase 3 · Reader
//
//  Heart-tap on a verse opens this sheet. Lets the user add a short
//  note (becomes a `JournalEntry`) before saving. Saves are persisted
//  to disk via `AppState`, surviving across launches.
//
//  Backdrop matches the prototype's `.journal-sheet .library-panel`
//  rule — a vertical cream paper gradient (#FAF2DF → #F0E3C9), NOT
//  the plum reader backdrop. Section heads + verse copy sit in dark
//  ink; the note field uses an inset paper card; Save uses the warm-
//  glow Pray pill (the prototype's `.journal-save` is also a Warm Glow
//  CTA).
//

import SwiftUI

struct SaveSheetView: View {
    let verse: Verse

    @EnvironmentObject private var state: AppState
    @Environment(\.dismiss) private var dismiss

    @State private var note: String = ""
    @FocusState private var noteFocused: Bool

    private var alreadySaved: Bool {
        state.savedVerseIDs.contains(verse.id)
    }

    /// Cream paper gradient — `linear-gradient(180deg, #faf2df 0%, #f0e3c9 100%)`.
    private var paperGradient: LinearGradient {
        LinearGradient(
            stops: [
                .init(color: Color(red: 0xFA/255, green: 0xF2/255, blue: 0xDF/255), location: 0.0),
                .init(color: Color(red: 0xF0/255, green: 0xE3/255, blue: 0xC9/255), location: 1.0),
            ],
            startPoint: .top,
            endPoint:   .bottom
        )
    }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            paperGradient.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 18) {

                Spacer().frame(height: 18)

                // Eyebrow — dark ink at 0.62 instead of brand cream so it
                // reads on the cream paper.
                BrandEyebrow(text: "Keep this verse",
                             color: .brandInk.opacity(0.62))

                // Reference — small mono caps in brandLink (warm tan)
                Text(verse.reference)
                    .font(.brandKicker(size: 11))
                    .tracking(BrandTracking.reference)
                    .foregroundStyle(Color.brandLink)
                    .padding(.top, 2)

                // Verse text — italic Cormorant in dark ink on paper
                Text(verse.verse)
                    .font(.brandDisplay(size: 22))
                    .foregroundStyle(Color.brandInk)
                    .lineSpacing(3)
                    .padding(.top, 2)

                BrandHairline(width: 64, color: .brandInk, opacity: 0.20)
                    .padding(.vertical, 4)

                // Note field — paper-on-paper inset card
                VStack(alignment: .leading, spacing: 8) {
                    Text("A NOTE FOR LATER")
                        .font(.brandKicker(size: 10))
                        .tracking(BrandTracking.label)
                        .foregroundStyle(Color.brandLink.opacity(0.85))

                    TextEditor(text: $note)
                        .font(.brandBody(size: 16))
                        .italic()
                        .foregroundStyle(Color.brandInk)
                        .scrollContentBackground(.hidden)
                        .focused($noteFocused)
                        .frame(minHeight: 90, maxHeight: 140)
                        .padding(8)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.white.opacity(0.55))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .strokeBorder(Color.brandInk.opacity(0.10), lineWidth: 0.5)
                        )
                        .overlay(alignment: .topLeading) {
                            if note.isEmpty {
                                Text("a thought, a question, a thanks…")
                                    .font(.brandBody(size: 14))
                                    .italic()
                                    .foregroundStyle(Color.brandInk.opacity(0.32))
                                    .padding(.leading, 14)
                                    .padding(.top, 16)
                                    .allowsHitTesting(false)
                            }
                        }
                }

                Spacer()

                // Footer — share circle + Save pill (warm-glow CTA per
                // `.journal-save`).
                HStack(spacing: 14) {
                    ShareLink(
                        item: shareText,
                        subject: Text(verse.reference)
                    ) {
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: 17, weight: .regular))
                            .foregroundStyle(Color.brandInk.opacity(0.78))
                            .frame(width: 52, height: 52)
                            .background(
                                Circle().fill(Color(red: 0xFD/255,
                                                    green: 0xFB/255,
                                                    blue: 0xF5/255))
                            )
                            .overlay(
                                Circle().strokeBorder(Color.brandInk.opacity(0.08), lineWidth: 0.5)
                            )
                            .shadow(color: .black.opacity(0.06), radius: 6, y: 2)
                    }

                    // Save — primary warm-glow Pray pill
                    Button(action: save) {
                        Text(alreadySaved ? "Already saved" : "Save")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(PrayPillButtonStyle(label: "Save", fontSize: 18))
                    .disabled(alreadySaved)
                    .opacity(alreadySaved ? 0.55 : 1)
                }
                .padding(.bottom, 24)
            }
            .padding(.horizontal, 22)

            // Close — cream-on-cream chip matching `.library-close`
            Button(action: { dismiss() }) {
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
            .padding(.top, 12)
            .padding(.trailing, 16)
        }
    }

    /// The text the share sheet sends. Keeps it editorial — verse,
    /// reference, then a brand sign-off.
    private var shareText: String {
        """
        \"\(verse.verse)\"

        — \(verse.reference)

        from bestill — a quiet place each day
        """
    }

    private func save() {
        // Add the verse ID to the saved set
        state.savedVerseIDs.insert(verse.id)

        // If the user wrote a note, persist it as a JournalEntry
        let trimmed = note.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty {
            let entry = JournalEntry(
                verseID: verse.id,
                note: trimmed,
                moodAtTime: state.activeMood?.mood
            )
            state.journalEntries.append(entry)
        }

        dismiss()
    }
}

#Preview {
    SaveSheetView(verse: .placeholder)
        .environmentObject(AppState())
}
