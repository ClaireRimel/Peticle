//
//  ResetDemoDataIntent.swift
//  Peticle
//
//  Debug builds only: replaces every dog and walk with the data the talk's
//  demos need. Run it from the Shortcuts app ("Reset Demo Data") before
//  filming. Not a tool: Siri never calls it on its own.
//

#if DEBUG
import AppIntents
import CoreSpotlight
import SwiftData
import UIKit

struct ResetDemoDataIntent: AppIntent {
    static let title: LocalizedStringResource = "Reset Demo Data"
    static let description = IntentDescription(
        "Debug only. Deletes every dog and walk, then adds Alfie and the walks used in the talk's demos."
    )

    init() {}

    @MainActor
    func perform() async throws -> some ProvidesDialog {
        try await requestConfirmation(
            actionName: .continue,
            dialog: "This deletes every dog and walk, then adds the demo data. Continue?"
        )
        let counts = try DemoData.reset()
        try await DemoData.reindex()
        return .result(dialog: "Demo data ready: \(counts.dogs) dog, \(counts.walks) walks.")
    }
}

/// The data each demo relies on:
/// - "I'm taking Alfie out": one dog, Alfie, so "he" is never ambiguous.
/// - "Show my wonderful walks longer than 30 minutes last week": 6 matches
///   (the card shows 4, then "+ 2 more"), plus 3 walks the filter must skip.
/// - "Show my last walk" / "What happened on that walk?": today's latest
///   walk has a note, protected by Face ID.
/// - "Show my walks from today": 2 walks today.
/// - "Rate yesterday's walk": 1 walk yesterday.
enum DemoData {
    struct Walk {
        let daysAgo: Int
        let hour: Int
        let minutes: Int
        let quality: WalkQuality
        var note: String? = nil
    }

    static let walks: [Walk] = [
        // Last week: the 6 wonderful walks of 30+ minutes.
        Walk(daysAgo: 4, hour: 9, minutes: 45, quality: .wonderful),
        Walk(daysAgo: 5, hour: 18, minutes: 40, quality: .wonderful),
        Walk(daysAgo: 6, hour: 10, minutes: 52, quality: .wonderful, note: "Alfie swam in the lake for the first time"),
        Walk(daysAgo: 7, hour: 17, minutes: 38, quality: .wonderful),
        Walk(daysAgo: 8, hour: 11, minutes: 60, quality: .wonderful),
        Walk(daysAgo: 9, hour: 8, minutes: 33, quality: .wonderful),
        // Last week, but the filter must skip them.
        Walk(daysAgo: 5, hour: 8, minutes: 25, quality: .wonderful),
        Walk(daysAgo: 6, hour: 19, minutes: 50, quality: .good),
        Walk(daysAgo: 8, hour: 19, minutes: 20, quality: .bad),
        // Older walks, so the list isn't only last week.
        Walk(daysAgo: 15, hour: 10, minutes: 30, quality: .ok),
        Walk(daysAgo: 20, hour: 16, minutes: 42, quality: .good),
        // Yesterday.
        Walk(daysAgo: 1, hour: 18, minutes: 30, quality: .ok),
    ]

    @MainActor
    static func reset() throws -> (dogs: Int, walks: Int) {
        let context = ModelContext(DataModel.shared.modelContainer)
        try context.delete(model: DogWalkEntry.self)
        try context.delete(model: Dog.self)

        let calendar = Calendar.current
        let now = Date.now

        let alfie = Dog(
            name: "Alfie",
            imageData: UIImage(named: "Alfie Demo")?.jpegData(compressionQuality: 0.8),
            addedDate: calendar.date(byAdding: .year, value: -1, to: now) ?? now
        )
        alfie.breed = .golden
        alfie.dogDescription = "Golden retriever. Loves tennis balls, swimming and everyone he meets."
        context.insert(alfie)

        for walk in walks {
            let day = calendar.date(byAdding: .day, value: -walk.daysAgo, to: now) ?? now
            let date = calendar.date(bySettingHour: walk.hour, minute: 0, second: 0, of: day) ?? day
            context.insert(DogWalkEntry(entryDate: date, durationInMinutes: walk.minutes, walkQuality: walk.quality, note: walk.note))
        }

        // Today: 2 walks, kept before now whatever time it is.
        let startOfToday = calendar.startOfDay(for: now)
        let earlier = max(startOfToday.addingTimeInterval(5 * 60), now.addingTimeInterval(-4 * 3600))
        let latest = max(startOfToday.addingTimeInterval(10 * 60), now.addingTimeInterval(-90 * 60))
        context.insert(DogWalkEntry(entryDate: earlier, durationInMinutes: 20, walkQuality: .ok))
        context.insert(DogWalkEntry(
            entryDate: latest,
            durationInMinutes: 35,
            walkQuality: .good,
            note: "Alfie met a golden retriever puppy at the park"
        ))

        try context.save()
        DogWalkShortcutsProvider.updateAppShortcutParameters()
        return (1, walks.count + 2)
    }

    /// Spotlight and Siri must forget the old walks and dogs, then learn the new ones.
    static func reindex() async throws {
        let index = CSSearchableIndex.default()
        try await index.deleteAppEntities(ofType: DogWalkEntryEntity.self)
        try await index.deleteAppEntities(ofType: DogEntity.self)
        try await index.deleteAppEntities(ofType: DogNoteEntity.self)
        try await DataModelHelper.reindexAllWalks()
        try await DataModelHelper.reindexAllDogNotes()
        let dogs = try await MainActor.run {
            try ModelContext(DataModel.shared.modelContainer).fetch(FetchDescriptor<Dog>()).map(\.entity)
        }
        try await index.indexAppEntities(dogs)
    }
}
#endif
