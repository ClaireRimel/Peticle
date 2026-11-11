//
//  FindWalksIntent.swift
//  Peticle
//
//  Siri AI Developer Preview (iOS 27.3).
//

import AppIntents
import CoreTransferable
import Foundation

/// Siri AI: a generable, transient entity. It doesn't exist in the database:
/// it describes a request. Siri fills it straight from what the person says
/// ("my wonderful walks longer than 30 minutes last week"), without calling
/// a query, then passes it to FindWalksIntent.
@AppEntity(.generable)
struct WalkFilter: TransientAppEntity {
    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Walk Filter"

    @Property(title: "Minimum duration", description: "Only walks at least this long, in minutes")
    var minimumMinutes: Int?

    @Property(title: "Quality", description: "Only walks rated this way: bad, ok, good or wonderful")
    var quality: WalkQuality?

    @Property(title: "From", description: "Start of the period to search, e.g. the first day of last week")
    var from: Date?

    @Property(title: "To", description: "End of the period to search. Leave empty for now.")
    var to: Date?

    var displayRepresentation: DisplayRepresentation {
        var parts: [String] = []
        if let quality { parts.append(quality.localizedName()) }
        if let minimumMinutes { parts.append("≥ \(minimumMinutes) min") }
        if let from { parts.append("since \(from.formatted(date: .abbreviated, time: .omitted))") }
        return DisplayRepresentation(stringLiteral: parts.isEmpty ? "All walks" : parts.joined(separator: " · "))
    }

    init() {}

    func matches(_ walk: DogWalkEntry) -> Bool {
        if let minimumMinutes, walk.durationInMinutes < minimumMinutes { return false }
        if let quality, walk.walkQuality != quality { return false }
        if let from, walk.entryDate < from { return false }
        if let to, walk.entryDate > to { return false }
        return true
    }
}

/// Siri AI tool: "Show my wonderful walks longer than 30 minutes last week
/// in Peticle". Returns the walks, so Siri can chain another tool on them
/// ("…and rate the last one good").
@AppIntent(.tool)
struct FindWalksIntent: AppIntent {
    static let title: LocalizedStringResource = "Find Walks"
    static let description = IntentDescription(
        "Find recorded walks by duration, quality and period. Returns the matching walks, most recent first."
    )

    @Parameter(title: "Filter", description: "What to look for: minimum duration, quality and period")
    var filter: WalkFilter

    init() {}

    @MainActor
    func perform() async throws -> some ReturnsValue<[DogWalkEntryEntity]> & ProvidesDialog {
        let walks = try await DataModelHelper.allDogWalkEntries()
            .filter { self.filter.matches($0) }
            .sorted { $0.entryDate > $1.entryDate }
            .map(\.entity)

        let dialog: IntentDialog = switch walks.count {
        case 0: "No walk matches."
        case 1: "I found 1 walk."
        default: "I found \(walks.count) walks."
        }
        return .result(value: walks, dialog: dialog)
    }
}

// MARK: - Transferable

/// Siri AI: a walk can travel to another app.
/// "Send my last walk to Nicolas in Messages" → Siri gets the walk from
/// Peticle, finds Nicolas in Contacts, and hands this text to Messages.
extension DogWalkEntryEntity: Transferable {
    static var transferRepresentation: some TransferRepresentation {
        ProxyRepresentation(exporting: \.shareText)
    }

    var shareText: String {
        let quality = walkQuality?.localizedName() ?? WalkQuality.ok.localizedName()
        return "🐕 \(durationInMinutes) min walk, \(date.formatted(date: .abbreviated, time: .shortened)): \(quality)"
    }
}
