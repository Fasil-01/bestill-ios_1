//
//  LibraryMix.swift
//  bestill · Phase 2 · Library
//
//  The 6 curated mixes. Unlike themes (a single category), a mix is a
//  hand-picked sequence that walks you through several categories in
//  a specific order. Free users get the first; Plus unlocks the rest.
//

import Foundation

struct LibraryMix: Identifiable, Hashable {
    let id: String
    let title: String
    let subtitle: String
    /// The sequence of categories this mix walks through.
    let categories: [ContentCategory]
    /// True if this mix is part of the free tier.
    let isFree: Bool

    static let all: [LibraryMix] = [
        LibraryMix(
            id: "morning-calm",
            title: "Morning Calm",
            subtitle: "Seven days of stillness, to begin the day.",
            categories: [.peace, .presence, .gratitude, .peace, .hope, .presence, .peace],
            isFree: true
        ),
        LibraryMix(
            id: "evening-anchor",
            title: "Evening Anchor",
            subtitle: "Seven nights of release, to end the day.",
            categories: [.surrender, .peace, .trust, .mercy, .presence, .peace, .surrender],
            isFree: false
        ),
        LibraryMix(
            id: "lent",
            title: "Lent",
            subtitle: "Forty days, the season of self-examination.",
            categories: [.lament, .mercy, .surrender, .peace, .hope],
            isFree: false
        ),
        LibraryMix(
            id: "advent",
            title: "Advent",
            subtitle: "Twenty-eight days of waiting and wonder.",
            categories: [.hope, .awe, .wonder, .joy, .presence],
            isFree: false
        ),
        LibraryMix(
            id: "grief",
            title: "Grief",
            subtitle: "Twenty-one days for a season of loss.",
            categories: [.lament, .mercy, .presence, .peace, .hope, .healing, .trust],
            isFree: false
        ),
        LibraryMix(
            id: "wedding",
            title: "Wedding",
            subtitle: "Seven days for two who are becoming one.",
            categories: [.love, .joy, .gratitude, .presence, .love, .wonder, .love],
            isFree: false
        ),
    ]
}
