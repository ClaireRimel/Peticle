//
//  PeticleIntentsTests.swift
//  PeticleUITests
//
//  AppIntentsTesting (iOS 27): runs Peticle's real intents out of process,
//  the way Siri and Shortcuts do. No mocks, and no import of the app's code:
//  intents, entities and enums are found by name through the bundle ID.
//

import AppIntentsTesting
import XCTest

final class PeticleIntentsTests: XCTestCase {
    private let peticle = IntentDefinitions(bundleIdentifier: "com.Yo.Peticle")

    /// Launching once installs the app on the simulator and registers its
    /// App Intents metadata with the system.
    @MainActor
    override func setUp() async throws {
        continueAfterFailure = false
        XCUIApplication().launch()
    }

    private func quality(_ rawValue: String) -> AnyAppEnum {
        peticle.enums["WalkQuality"].makeCase(rawValue)
    }

    /// Log a walk, then chain into "Get the last activity", like Shortcuts.
    func testALoggedWalkIsTheLastActivity() async throws {
        try await peticle.intents["AddWalkIntent"]
            .makeIntent(duration: 37, walkQuality: quality("good"))
            .run()

        let result = try await peticle.intents["GetLastActivityIntent"].makeIntent().run()

        let minutes = try await result.value.Duration.get(as: Int.self)
        XCTAssertEqual(minutes, 37)
    }

    /// The generable entity: build the WalkFilter Siri would fill from
    /// "my wonderful walks longer than 40 minutes", and run Find Walks.
    func testFindWalksUsesTheGenerableFilter() async throws {
        try await peticle.intents["AddWalkIntent"]
            .makeIntent(duration: 41, walkQuality: quality("wonderful"))
            .run()

        let filter = peticle.transientEntities["WalkFilter"]
            .makeEntity(minimumMinutes: 40, quality: quality("wonderful"))
        let result = try await peticle.intents["FindWalksIntent"].makeIntent(filter: filter).run()

        // Most recent first: the walk just logged.
        let minutes = try await result.value[0].Duration.get(as: Int.self)
        XCTAssertEqual(minutes, 41)
    }

    /// The Spotlight regression test: walks saved by an intent were once
    /// never indexed. A new walk must show up in a Spotlight search.
    func testANewWalkIsInSpotlight() async throws {
        let walks = peticle.entities["DogWalkEntryEntity"]
        let before = try await walks.spotlightQuery("walk").count

        try await peticle.intents["AddWalkIntent"]
            .makeIntent(duration: 23, walkQuality: quality("ok"))
            .run()

        // Indexing is asynchronous: give Spotlight a few seconds.
        var after = before
        for _ in 0..<10 where after == before {
            try await Task.sleep(for: .seconds(1))
            after = try await walks.spotlightQuery("walk").count
        }
        XCTAssertEqual(after, before + 1)
    }
}
