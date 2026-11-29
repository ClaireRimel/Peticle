# Peticle 🐾

**Peticle** is an iOS demo app designed to showcase the full breadth of the **App Intents** framework. Inspired by my golden retriever Alfie, the app tracks dog walks while demonstrating 30+ intents, entities, App Schemas, Live Activities, widgets, Siri integration, Focus filters, Spotlight indexing, and more.

It's the demo app of the talk **"Who Let the App Intents Out? 🐾"**.

> Almost nothing to do inside the app… and that's the point! 👏

> [!NOTE]
> **Looking for Siri AI?** The Siri AI Developer Preview work lives on the [`siri-ai`](../../tree/siri-ai) branch: tool intents (`@AppIntent(.tool)`), a generable entity, App Skills, walk notes, and "one action, one intent".
> It isn't merged into `main` on purpose: it needs **iOS 27.3** and the **Xcode 27.3 beta**, and Siri AI tools only work on a device that supports Siri AI, with a development build or internal TestFlight.
> `main` stays buildable with the released Xcode.

---

## App Intents Showcase

### Intents

| Intent | Type | Description |
|--------|------|-------------|
| `StartDogWalkIntent` | `LiveActivityIntent` | Start a walk with a goal, launches a Live Activity |
| `StartDogWalkWithDailyGoalIntent` | `LiveActivityIntent` | Start a walk using the daily walk goal |
| `StopDogWalkIntent` | `LiveActivityIntent` | Stop the current walk and save it |
| `StopAndRateWalkIntent` | `LiveActivityIntent` + `OpensIntent` | Stop the walk, then open `UpdateWalkQualityIntent` to rate it |
| `AddWalkIntent` | `PredictableIntent` | Log a quick walk with duration and quality |
| `UpdateWalkQualityIntent` | `AppIntent` | Rate an existing walk, picked by walk or by day, with disambiguation |
| `AddWalkQualityLatestActivityIntent` | `AppIntent` | Rate the last walk |
| `EditDurationIntent` | `AppIntent` | Edit a walk's duration |
| `EditDurationThenQualityIntent` | `AppIntent` | Edit a walk's duration, then its quality |
| `DeleteWalkIntent` | `DeleteIntent` | Delete walks (batch support) |
| `RateWalksIntent` | `AppIntent` | Give the same quality to several walks at once (`EntityCollection`) |
| `SeeLatestActivityIntent` | `ShowsSnippetView` | Show the last walk in a snippet, for today or another day |
| `CheckDailyGoalIntent` | `AppIntent` | Check today's walks against the daily goal |
| `SetDailyWalkGoalIntent` | `SetValueIntent` | Set the daily walk goal as a duration |
| `WalkingRecommendationIntent` | `ProgressReportingIntent` | Multi-step walk analysis with a progress bar |
| `AddDogIntent` | `AppIntent` | Add a dog |
| `RemoveDogIntent` | `DeleteIntent` | Remove dogs (batch support) |
| `ShowDogIntent` | `ShowsSnippetView` | Show a dog with its photo, asks which one when several match |
| `ShowDogOrWalkIntent` | `AppIntent` | Show a dog or a walk from a single `@UnionValue` parameter |
| `SetDogBreedIntent` | `AppIntent` | Set a dog's breed |
| `SetDogDescriptionIntent` | `AppIntent` | Add or replace a dog's description (App Shortcut fallback for the notes schema) |
| `ManageLatestWalkEntryIntent` | `ShowsSnippetView` | Show the latest walk in an interactive card: rate, adjust or delete it |
| `LatestWalkSnippetIntent` | `SnippetIntent` | Renders that card; re-run by the system after each button tap |
| `RateWalkIntent`, `AdjustWalkDurationIntent` | `AppIntent` (hidden) | The card's buttons |
| `GetLastActivityIntent` | `AppIntent` | Return the most recent walk as a value, for Shortcuts |
| `WalksTodayCountIntent` | `AppIntent` | Return today's walk count |
| `SearchWalksIntent` | `ShowInAppSearchResultsIntent` | Open the app on search results |
| `OpenEditEntryIntent` | `OpenIntent` + `URLRepresentableIntent` | Open the app to edit a walk, supports deep links |
| `TakeDogPhotoIntent` | `CameraCaptureIntent` | Camera quick action to take a dog photo |
| `OpenSecretViewWalkIntent` | `AppIntent` | Hidden intent for a secret feature |
| `DogWalkingFocus` | `SetFocusFilterIntent` | Filter walks during a Focus mode |
| `CreateNewDogWalkIntent` | `DeprecatedAppIntent` | Deprecated, migrates to `AddWalkIntent` |

### App Schemas (iOS 27)

| Schema | Intent / Entity | What it does |
|--------|-----------------|--------------|
| `.system.searchInApp` | `SearchWalksIntent` | Search walks in the app from natural language |
| `.system.open` | `OpenEditEntryIntent` | Open a walk to edit it |
| `.notes.note`, `.notes.folder`, `.notes.account` | `DogNoteEntity`, `DogsFolderEntity`, `PeticleAccountEntity` | Each dog's description is a note: one note per dog, in a single "Dogs" folder |
| `.notes.appendText` | `AppendToDogNoteIntent` | "Add 'what an amazing dog' to Alfie's note" |
| `.notes.createNote` | `CreateDogNoteIntent` | Adds to the description of the dog named in the title |
| `.notes.updateNote` | `UpdateDogNoteIntent` | A photo attached to the note becomes the dog's photo |
| — | `DeleteDogNoteIntent` | `DeleteIntent`: clears the description, the dog stays (no delete schema in `.notes`) |

### Entities

| Entity | Protocols | Properties |
|--------|-----------|------------|
| `DogEntity` | `IndexedEntity` | name, breed, dogDescription, addedDate, photo |
| `DogWalkEntryEntity` | `IndexedEntity`, `URLRepresentableEntity` | date, durationInMinutes, walkQuality, `@ComputedProperty timeAgo` |
| `DogNoteEntity` | `.notes.note` schema, `IndexedEntity` | A dog's description, shaped like a note |

### Entity Queries

| Query | Protocols | Features |
|-------|-----------|----------|
| `DogQuery` | `EnumerableEntityQuery`, `EntityStringQuery` | Natural language search by name |
| `DogWalkQuery` | `EntityPropertyQuery`, `IndexedEntityQuery` | Filterable by date, duration, quality. Sortable. Auto-generates "Find Dog Walks" in Shortcuts. Spotlight can ask for a reindex |
| `DogNoteQuery` | `EntityStringQuery`, `IndexedEntityQuery` | Finds "Alfie's note" by name |

### App Enums

| Enum | Cases |
|------|-------|
| `WalkQuality` | `.bad`, `.ok`, `.good`, `.wonderful` (with dog illustrations) |
| `Breed` | A fixed list of breeds |
| `DateSelection` | `.today`, `.yesterday` (for App Shortcut phrases, which can't carry a `Date`) |

---

## Live Activity & Dynamic Island

A full **ActivityKit** integration with 4 presentation modes:

- **Lock Screen**: Horizontal layout with timer, progress bar, and goal
- **Expanded Dynamic Island**: Icon + label, timer + goal, progress bar
- **Compact**: Dog icon (leading) + circular progress with timer (trailing)
- **Minimal**: Circular progress with dog icon

Managed by `StopwatchViewModel` with:
- State persistence across app restarts (UserDefaults)
- Halfway and goal completion notifications
- The walk keeps going past its goal and shows the overtime
- Orphaned activity cleanup
- Live Activity reconnection on relaunch

---

## Widgets (4)

| Widget | Type | Description |
|--------|------|-------------|
| `PeticleWidgetLiveActivity` | Live Activity | Timer and progress in Dynamic Island and Lock Screen |
| `PeticleQuickActionsWidget` | Interactive (`systemSmall`) | Today's walk count + Start/Stop button via App Intents |
| `PeticleFavoriteWidget` | `AppIntentConfiguration` (`systemSmall`) | Your favorite dog or walk, picked with `FavoriteConfigurationIntent` |
| `OpenSecretViewControl` | `ControlWidget` | Control Center button for a hidden feature |

The app and the widget extension share the SwiftData store and `UserDefaults` through the **App Group** `group.com.Yo.Peticle`.

---

## Siri & Shortcuts

### AppShortcutsProvider

7 App Shortcuts with phrases:
- Start a walk
- Stop a walk
- Stop and rate a walk
- Add a walk
- Update walk quality
- Manage the last walk
- Show dogs

When an App Shortcut phrase matches, it wins over Siri's own understanding. Phrases only carry `AppEnum` or `AppEntity` parameters, one per phrase, never a `Date`.

### Negative Phrases

Trained Siri to **not** activate for similar-sounding phrases like *"Walk me through"* or *"Walking directions"*.

### SiriTipViews (3)

Contextual Siri tips displayed in `AddDogView`, `DogWalkListView`, and `DogWalkEntryView`.

### Donations

Only real UI actions are donated (for example rating a walk by hand donates `UpdateWalkQualityIntent`). Siri already knows what people do through Siri and Shortcuts.

---

## Advanced Features

| Feature | Implementation |
|---------|---------------|
| **PredictableIntent** | `AddWalkIntent` with 3-level prediction configuration |
| **OpensIntent** | `StopAndRateWalkIntent` chains into `UpdateWalkQualityIntent` |
| **SetFocusFilterIntent** | `DogWalkingFocus` filters the walk list to today-only during a Focus mode |
| **EntityPropertyQuery** | `DogWalkQuery` with comparators and sorting, auto-generates Shortcuts filters |
| **@UnionValue parameter** | `ShowDogOrWalkIntent` takes a dog or a walk in one parameter (iOS 27) |
| **EntityCollection** | `RateWalksIntent` receives walk identifiers only, without loading every walk (iOS 27) |
| **URLRepresentableEntity** | Deep link support for `DogWalkEntryEntity` |
| **URLRepresentableIntent** | `OpenEditEntryIntent` supports URL-based invocation |
| **DeprecatedAppIntent** | `CreateNewDogWalkIntent` with migration to `AddWalkIntent` |
| **@ComputedProperty** | `timeAgo` on `DogWalkEntryEntity` for relative date display |
| **SnippetIntent** | `LatestWalkSnippetIntent` redraws the latest walk card in place after each button tap |
| **Spotlight Indexing** | Walks, dogs and dog notes indexed through `IndexedEntity`, kept up to date on every create, update and delete |
| **SetValueIntent** | `SetDailyWalkGoalIntent` persists the walk goal, used by `StartDogWalkIntent` |
| **ProgressReportingIntent** | `WalkingRecommendationIntent` reports 4-step analysis progress to the system |
| **CameraCaptureIntent** | `TakeDogPhotoIntent` with `AppContext` for the Camera quick action |

---

## Architecture

- **SwiftData** for persistence (`Dog`, `DogWalkEntry` models)
- **@Observable** view models (`StopwatchViewModel`, `NavigationManager`)
- **AppDependencyManager** for type-safe dependency injection across intents
- **App Group** (`group.com.Yo.Peticle`) for app-widget communication
- **Design system** in `Peticle/DesignSystem` (`PeticleTheme`, glass components), ported from the Habanera app

---

## Requirements

- iOS 27
- Xcode 27.1 or later
- English and French

For the Siri AI Developer Preview (iOS 27.3, Xcode 27.3 beta), see the [`siri-ai`](../../tree/siri-ai) branch.
