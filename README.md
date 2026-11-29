# Peticle 🐾

**Peticle** is an iOS demo app designed to showcase the full breadth of the **App Intents** framework. Inspired by my golden retriever Alfie, the app tracks dog walks while demonstrating 30+ intents, entities, Siri AI tools and skills, App Schemas, Live Activities, widgets, Focus filters, Spotlight indexing, and more.

It's the demo app of the talk **"Who Let the App Intents Out? 🐾"**.

> Almost nothing to do inside the app… and that's the point! 👏

---

## Siri AI Developer Preview (iOS 27.3)

Peticle has no matching App Schema domain (there is no `.dog`), so its actions reach Siri AI as **tools**: Siri reads their titles and descriptions and calls them from natural language, with no App Shortcut phrase.

- **Tool intents**: `@AppIntent(.tool)` on 15 intents (see the table below). Every tool, parameter and entity property has a `description` Siri reads to pick and fill it.
- **One action, one intent**: duplicates were removed so Siri doesn't hesitate between two similar intents (`StartDogWalkWithDailyGoalIntent`, `StopAndRateWalkIntent`, `EditDurationThenQualityIntent`, `AddWalkQualityLatestActivityIntent`).
- **Generable entity**: `WalkFilter` (`@AppEntity(.generable)`, `TransientAppEntity`) is filled by Siri straight from the request, for `FindWalksIntent`.
- **Chaining**: `FindWalksIntent` returns the walks, so Siri can act on them next ("…and rate the last one good").
- **Snippets**: `FindWalksIntent` shows every walk found in one card. `DogWalkEntryEntity` is also a `SnippetRepresentableEntity` (`CardSnippet`), so Siri can show any walk as a card.
- **Transferable**: `DogWalkEntryEntity` exports a text, so a walk can be sent to another app ("Send my last walk to Nicolas in Messages").
- **App Skills**: `Peticle/Skills.skillsbundle` teaches Siri how to chain the tools:

| Skill | What it covers |
|-------|----------------|
| `walk-session` | Start a walk, then stop, rate and add a note in one sentence |
| `daily-check-in` | "How is my dog doing today": daily goal progress, whether to walk now, starting or logging a walk |
| `review-walks` | Find past walks by duration, quality or period, then show, rate, adjust, share or delete them |

### Demo phrases

| Feature | Phrase |
|---------|--------|
| Tools | "Start a 45-minute walk in Peticle", then "Stop the walk" during the Live Activity |
| Generable entity | "Show my wonderful walks longer than 30 minutes last week in Peticle", then "and rate the last one good" |
| App Skill | "I'm taking Alfie out", then "We're back, it was wonderful, he met a new friend" (stop, rate, add a walk note) |

### Testing

- Siri AI tools work only on a device that supports Siri AI, with a development build or internal TestFlight (not the App Store or external TestFlight).
- **Siri Integration Advisor** (Xcode 27.3): pick **Peticle.app** in its target menu, not the widget extension, to see every tool.
- `AddWalkNoteIntent` logs to the console (`Peticle` / `WalkNote`), to check that Siri really calls it.

---

## App Intents Showcase

### Intents

| Intent | Type | Description |
|--------|------|-------------|
| `StartDogWalkIntent` | `LiveActivityIntent` + tool | Start a walk with an optional goal (daily goal otherwise), launches a Live Activity |
| `StopDogWalkIntent` | `LiveActivityIntent` + tool | Stop the current walk and save it |
| `AddWalkIntent` | `PredictableIntent` + tool | Log a quick walk with duration and quality |
| `UpdateWalkQualityIntent` | `AppIntent` + tool | Rate an existing walk, picked by walk or by day, with disambiguation |
| `AddWalkNoteIntent` | `AppIntent` + tool | Add what happened on a walk to its note (latest walk by default) |
| `EditDurationIntent` | `AppIntent` + tool | Edit a walk's duration |
| `DeleteWalkIntent` | `DeleteIntent` + tool | Delete walks (batch support) |
| `FindWalksIntent` | `AppIntent` + tool | Find walks by duration, quality and period with a generable `WalkFilter` |
| `RateWalksIntent` | `AppIntent` + tool | Give the same quality to several walks at once (`EntityCollection`) |
| `SeeLatestActivityIntent` | `ShowsSnippetView` + tool | Show the last walk in a snippet, for today or another day |
| `CheckDailyGoalIntent` | `AppIntent` + tool | Check today's walks against the daily goal |
| `SetDailyWalkGoalIntent` | `SetValueIntent` + tool | Set the daily walk goal as a duration |
| `WalkingRecommendationIntent` | `ProgressReportingIntent` + tool | Multi-step walk analysis with a progress bar |
| `AddDogIntent` | `AppIntent` + tool | Add a dog |
| `RemoveDogIntent` | `DeleteIntent` + tool | Remove dogs (batch support) |
| `ShowDogIntent` | `ShowsSnippetView` | Show a dog with its photo in a snippet |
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
| `DogWalkEntryEntity` | `IndexedEntity`, `URLRepresentableEntity`, `SnippetRepresentableEntity`, `Transferable` | date, durationInMinutes, walkQuality, note, `@ComputedProperty timeAgo` |
| `WalkFilter` | `@AppEntity(.generable)`, `TransientAppEntity` | minimumMinutes, quality, from, to |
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

6 App Shortcuts with phrases:
- Start a walk
- Stop a walk
- Add a walk
- Update walk quality
- Manage the last walk
- Show dogs

When an App Shortcut phrase matches, it wins over Siri AI's own understanding. Phrases only carry `AppEnum` or `AppEntity` parameters, one per phrase, never a `Date`.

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

- iOS 27.3 (Siri AI Developer Preview)
- Xcode 27.3 beta
- English only
