//
//  GetLastActivityIntent.swift
//  Peticle
//
//  Created by Claire on 27/09/2025.
//

import AppIntents

struct GetLastActivityIntent: AppIntent {
    static var title: LocalizedStringResource = "Get the last activity"
    static var description = IntentDescription("Return the most recent walk as a value, for Shortcuts. To show it, use Show the last activity.")

    @MainActor
    func perform() async throws -> some ReturnsValue<DogWalkEntryEntity?> {
        let lastEntry = try await DataModelHelper.lastDogEntry()
        
        return .result(value: lastEntry?.entity)
    }
}

