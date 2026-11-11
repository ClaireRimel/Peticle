//
//  DogWalkIntents.swift
//  Peticle
//
//  Created by Claire on 21/05/2025.
//

import AppIntents
import CoreSpotlight

/// DeprecatedAppIntent: Marks this intent as deprecated in favor of AddWalkIntent.
/// Users with existing Shortcuts using this intent will be guided to migrate.
struct CreateNewDogWalkIntent: AppIntent, DeprecatedAppIntent {
    typealias ReplacementIntent = AddWalkIntent

    static var deprecation = IntentDeprecation<AddWalkIntent>(
        replacedBy: AddWalkIntent.self
    )
    static var title: LocalizedStringResource = "Log a New Dog Walk"
    static var description = IntentDescription("Register manually a new dog walk with interaction")
    
    @Parameter(title: "Dog Walk")
    var target: DogWalkEntryEntity

    @MainActor
    func perform() async throws -> some IntentResult {
        _ = try DataModelHelper.newEntry(
            durationInMinutes: target.durationInMinutes,
            walkQuality: target.walkQuality ?? .ok
        )
        return .result()
    }
}

struct WalksTodayCountIntent: AppIntent {
    static var title: LocalizedStringResource = "How many walks have you done today?"
    static var description = IntentDescription("Return the number of walks completed today, as a number for Shortcuts. To know if the daily goal is reached, use Check Daily Walk Goal.")
    
    @MainActor
    func perform() async throws -> some ReturnsValue<Int> {
        let walksTodayCount = try await DataModelHelper.walksTodayCount()
        
        return .result(value: walksTodayCount)
    }
}
