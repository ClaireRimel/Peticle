//
//  AddWalkNoteIntent.swift
//  Peticle
//
//  Siri AI Developer Preview (iOS 27.3).
//

import AppIntents
import SwiftData
import os

/// Siri AI tool: "We're back, it was wonderful, he met a new friend".
/// After stopping and rating the walk, the walk-session skill sends
/// "he met a new friend" here: it ends up in the walk's note.
@AppIntent(.tool)
struct AddWalkNoteIntent: AppIntent {
    static let title: LocalizedStringResource = "Add Walk Note"
    static let description = IntentDescription(
        "Add something that happened on a recorded walk to that walk's note. Doesn't change the walk's duration or quality."
    )

    @Parameter(title: "Walk", description: "The recorded walk to add the note to. Leave empty for the most recent walk.")
    var walk: DogWalkEntryEntity?

    @Parameter(title: "Note", description: "What happened on the walk, e.g. Alfie met a new friend")
    var text: String

    /// It returns the walk with its note: same protection as the note itself.
    static let authenticationPolicy: IntentAuthenticationPolicy = .requiresAuthentication

    init() {}

    @MainActor
    func perform() async throws -> some ReturnsValue<DogWalkEntryEntity> & ProvidesDialog {
        print("🛠️ Siri tool: add walk note, walk: \(walk?.id.uuidString ?? "most recent"), text: \(text)")
        walkNoteLog.info("Add walk note: \(text, privacy: .public), walk: \(walk?.id.uuidString ?? "most recent", privacy: .public)")
        let updated = try DataModelHelper.appendNote(text, toWalk: walk?.id)
        return .result(value: updated, dialog: "Added to the walk's note.")
    }
}

/// Shows in Xcode's console when Siri really calls the walk note tool.
private let walkNoteLog = Logger(subsystem: "Peticle", category: "WalkNote")

extension DataModelHelper {
    /// Adds a line to a walk's note. No id: the most recent walk.
    @MainActor
    static func appendNote(_ text: String, toWalk id: UUID?) throws -> DogWalkEntryEntity {
        let modelContext = ModelContext(DataModel.shared.modelContainer)
        var descriptor: FetchDescriptor<DogWalkEntry>
        if let id {
            descriptor = FetchDescriptor(predicate: #Predicate { $0.dogWalkID == id })
        } else {
            descriptor = FetchDescriptor(sortBy: [SortDescriptor(\.entryDate, order: .reverse)])
        }
        descriptor.fetchLimit = 1

        guard let entry = try modelContext.fetch(descriptor).first else {
            walkNoteLog.error("No walk to add the note to")
            throw IntentError.noEntity
        }

        if let current = entry.note, !current.isEmpty {
            entry.note = current + "\n" + text
        } else {
            entry.note = text
        }
        try modelContext.save()

        let entity = entry.entity
        index([entity])
        return entity
    }
}
