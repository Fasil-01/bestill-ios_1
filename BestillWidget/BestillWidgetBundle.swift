//
//  BestillWidgetBundle.swift
//  BestillWidget · Phase 3 · WidgetKit
//
//  The widget extension entry point. Single bundle exposing the
//  bestill verse widget in two sizes (small + medium).
//

import WidgetKit
import SwiftUI

@main
struct BestillWidgetBundle: WidgetBundle {
    var body: some Widget {
        BestillVerseWidget()
    }
}
