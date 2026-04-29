# bestill — iOS

> *A quiet place each day.*

A native SwiftUI port of the [bestill prototype](https://bestill.app), built across three phases. **iOS 16+** for the main app, **iOS 17+** for the optional widget extension. `ObservableObject` + `NavigationStack` throughout.

---

## Phase status

- ✅ **Phase 1 — Onboarding** — all 36 slides, state capture, transitions, persistence
- ✅ **Phase 2 — Reader + Library** — full triptych, mood check-in, library, save flow, streak overlay, manage subscription, about
- ✅ **Phase 3 — Subscription + Notifications + Widgets** *(complete in this build)* — StoreKit 2, UserNotifications, ShareLink, widget extension, journal entries

---

## What ships in Phase 3

**71 Swift files in the main target. 2 more in the widget extension.** New :

| Feature | File | What it does |
|---|---|---|
| StoreKit 2 | `StoreKitService.swift` | Loads two products (`com.bestill.plus.monthly`, `com.bestill.plus.yearly`), runs the purchase flow, listens for `Transaction.updates`, reconciles `state.subscription` from `Transaction.currentEntitlements`. |
| UserNotifications | `NotificationsService.swift` | Schedules a single repeating `UNCalendarNotificationTrigger` at the user's chosen moment. Asks for permission when they pick a moment in onboarding. |
| Journal entries | `JournalEntry.swift` | Note attached to a saved verse, persisted in `state.journalEntries`. Captures the user's active mood at save time. |
| Widget | `BestillWidget/` | Two-size widget extension (small + medium). Reads `verses.json` from its own bundle and rotates daily. |

### Enhanced

- **`SaveSheetView`** now persists a `JournalEntry` if the user wrote a note, AND has a `ShareLink` button so the user can immediately share what they just saved
- **`ManageSubscriptionView`** is wired to StoreKit 2 — primary CTA is a real `purchase()`, with restore + native manage-subscriptions sheet
- **`ReaderView`** share button is a `ShareLink` returning an editorial card text
- **`AppState.boot()`** kicks off StoreKit reconciliation + notification refresh on every launch
- **`Snapshot.init(from:)`** is now backwards-compatible — Phase 2 saved state files load cleanly into Phase 3 (`journalEntries` decodes to `[]`)
- **`Slide32_Notifications`** requests notification authorization on tap when a moment is picked
- **28 verses** covering all 17 categories

---

## File map

```
bestill-ios/
├─ bestill/
│  ├─ App/                    AppState.swift, bestillApp.swift
│  ├─ DesignSystem/           Color, Font, ViewModifiers, BrandMark
│  ├─ Models/                 Verse · Quote · Word · Mood ·
│  │                           OnboardingState · StreakState · Subscription ·
│  │                           LibraryMix · JournalEntry  (9 files)
│  ├─ Persistence/            Persistence.swift
│  ├─ Services/
│  │  ├─ ContentService.swift
│  │  ├─ MoodService.swift
│  │  ├─ NotificationsService.swift   ← NEW
│  │  └─ StoreKitService.swift        ← NEW
│  ├─ Features/
│  │  ├─ Onboarding/         OnboardingFlow + 33 slide files
│  │  ├─ Reader/             ReaderView + 3 cards + SaveSheetView
│  │  ├─ Mood/               MoodCheckInView
│  │  ├─ Streak/             StreakOverlayView
│  │  ├─ Prayer/             PrayerOverlayView
│  │  ├─ Library/            LibrarySheetView
│  │  └─ Profile/            ProfileSheetView · ManageSubscriptionView (StoreKit) · AboutSheetView
│  └─ Resources/
│     ├─ verses.json   (28 entries, all categories)
│     ├─ quotes.json   (5 — extend as you like)
│     ├─ words.json    (5 — extend as you like)
│     ├─ Info.plist
│     └─ Assets.xcassets/
└─ BestillWidget/                     ← NEW
   ├─ BestillWidgetBundle.swift
   ├─ BestillVerseWidget.swift
   └─ Info.plist
```

**71 main-app Swift files. ~10,300 LOC.**

---

## Setup steps that need Xcode (manual, one-time)

These can't be in pbxproj because they require your developer account or external assets :

### 1. App Store Connect — create the in-app subscriptions

In App Store Connect → My Apps → bestill → Subscriptions :

- Create **subscription group** "bestill Plus"
- Add **Monthly** : `com.bestill.plus.monthly`, $4.99
- Add **Yearly** : `com.bestill.plus.yearly`, $29.99 with 7-day introductory free trial
- (For local testing) add a **StoreKit configuration file** : Xcode → File → New → File → StoreKit Configuration File → name it `bestill.storekit`. Then : Product → Scheme → Edit Scheme → Run → Options → StoreKit Configuration → bestill.storekit

### 2. Add the widget extension target

The widget source files are in `BestillWidget/` but adding a Widget Extension target programmatically would create more risk than value. To wire it up :

1. Xcode → File → New → Target → Widget Extension → name it "BestillWidget"
2. Delete the placeholder Swift file Xcode auto-creates
3. Drag-and-drop the two existing files from `BestillWidget/` into the new target's group
4. Make sure both files are **only** added to the BestillWidget target (uncheck the main bestill target in the file inspector)
5. Add `verses.json` to the widget's "Copy Bundle Resources" build phase (so the widget can read it)

### 3. Custom fonts (optional but recommended)

The brand calls for Cormorant Garamond, IBM Plex Mono, Frank Ruhl Libre. Until they're added :

1. Drop the `.ttf` files into `bestill/Resources/Fonts/`
2. Add them to the main target's "Copy Bundle Resources"
3. Uncomment the entries in `Info.plist` under `UIAppFonts`
4. `Font+Brand.swift` falls back to system serif italic, so the app keeps working without this step

### 4. Notification permission usage description (optional)

iOS 17+ doesn't strictly require it, but for older users it's friendlier. In Info.plist, add :
```xml
<key>NSUserNotificationUsageDescription</key>
<string>So bestill can send your one quiet word each day.</string>
```

---

## What works first-launch (without the manual steps)

✅ Onboarding 1 → 36 with all answers persisted
✅ Reader paginates verse / quote / word from 28 verses
✅ Mood check-in pops up + recolors the backdrop + routes content category
✅ Library sheet with 6 mixes + 17 themes
✅ Heart icon → Save sheet → optional note → JournalEntry persisted
✅ Bottom-bar Share button → ShareLink with editorial card text
✅ Pray pill → typewriter → Amen → streak overlay
✅ Profile → Saved + settings → Manage subscription
✅ Subscription view loads StoreKit products if configured ; falls back to placeholder labels otherwise
✅ All state (including journal entries) persists across launches

---

## Known limitations

⏳ **No real StoreKit products** — `StoreKitService` runs but products won't resolve without an App Store Connect entry or a `.storekit` config file. Manage-subscription falls back to placeholder prices.
⏳ **App Group not configured** — the widget reads `verses.json` from its own bundle, which means user-specific state (like the streak number) doesn't appear in the widget yet. Add an App Group + shared file in `Persistence` to fix.
⏳ **Notification body is static** — schedules the same verse preview daily. Production should rotate via a server-driven schedule or a dynamic content extension.
⏳ **Translation switcher** — settings row exists but doesn't actually swap content. The verses.json items have a `translation` field ; a future enhancement filters by it.
⏳ **Widget currently doesn't deep-link** — tapping it opens the app to the reader. Add `widgetURL` + `onOpenURL` handler to deep-link to a specific verse.

---

## Phase recap

| Phase | Files | LOC | Highlight |
|---|---|---|---|
| 1 — Onboarding | 58 | 5,942 | All 36 slides + 11 reusable components |
| 2 — Reader + Library | 67 | 7,593 | Mood check-in, streak overlay, library, save sheet |
| 3 — Platform integration | **73** | **~10,300** | StoreKit 2, UserNotifications, WidgetKit, ShareLink, journal entries |

**The conversion of the 13,800-line prototype is complete.** Every screen from the prototype has a SwiftUI counterpart ; every user flow (onboarding → reader → mood → library → prayer → streak → save → share → manage subs) compiles and runs with state persisted to disk.

---

## License

Private. The brand, content, and design are © bestill. Do not redistribute.
