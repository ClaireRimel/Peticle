//
//  DogEntity.swift
//  Peticle
//
//  Created by Claire on 07/09/2025.
//

import AppIntents
import CoreSpotlight
import WidgetKit
import SwiftUI
import SwiftData

#if canImport(UIKit)
import UIKit
#endif

/// A SwiftData entity representing a dog, used in app integration and App Intents
struct DogEntity: IndexedEntity, Identifiable {

    static var typeDisplayRepresentation = TypeDisplayRepresentation(name: "Dog")

    /// The default query used to fetch dogs, for use with App Intents
    static let defaultQuery = DogQuery()

    /// Provides a display name for this dog, shown in Shortcuts or Siri
    var displayRepresentation: DisplayRepresentation {
        #if canImport(UIKit)
        if let imageData, !imageData.isEmpty,
           let image = UIImage(data: imageData),
           let thumbnail = image.preparingThumbnail(of: CGSize(width: 200, height: 200)),
           let normalizedData = thumbnail.jpegData(compressionQuality: 0.8) {
            return DisplayRepresentation(
                title: "\(name)",
                image: .init(data: normalizedData)
            )
        }
        #elseif canImport(AppKit)
        if let imageData, !imageData.isEmpty {
            return DisplayRepresentation(
                title: "\(name)",
                image: .init(data: imageData)
            )
        }
        #endif
        return DisplayRepresentation(title: "\(name)")
    }


    let id: UUID

    /// Siri AI (iOS 27.3): app bookkeeping. `.internal` keeps it inside the
    /// app: never seen by Siri nor Spotlight.
    @Property(title: "Added on", description: "When the dog was added to the app", visibility: .internal)
    var addedDate: Date

    @Property(title: "Name", description: "The dog's name, e.g. Alfie")
    var name: String
    @Property(title: "Breed", description: "The dog's breed")
    var breed: Breed?
    /// Siri AI (iOS 27.3): the photo, name and breed show on a locked
    /// iPhone; the description is personal, so Siri asks for Face ID first.
    @Property(
        title: "Description",
        description: "A free text about the dog: character, habits, what it loves",
        authenticationPolicy: .requiresAuthentication
    )
    var dogDescription: String?
    var imageData: Data?

    init(_ dog: Dog) {
        id = dog.dogID
        addedDate = dog.addedDate
        imageData = dog.imageData
        name = dog.name
        breed = dog.breed
        dogDescription = dog.dogDescription
    }
}

extension DogEntity {
    /// A Spotlight compatible attribute set used for indexing this dog
    var attributeSet: CSSearchableItemAttributeSet {
        let attributeSet = defaultAttributeSet
        attributeSet.title = name
        attributeSet.contentDescription = dogDescription ?? breed?.localizedName
        attributeSet.keywords = [name, "dog", "pet"] + [breed?.localizedName].compactMap { $0 }

        return attributeSet
    }
}

/// A query that supports App Intents like Siri and Shortcuts, used to fetch or suggest dogs
/// IMPORTANT: DogEntity must be created in the same scope as the ModelContext
/// so that SwiftData binary data (imageData) is still accessible when copied.
struct DogQuery: EntityQuery {
    @MainActor
    /// Returns the list of dogs matching the given identifiers
    func entities(for identifiers: [DogEntity.ID]) async throws -> [DogEntity] {
        let modelContext = ModelContext(DataModel.shared.modelContainer)
        let allDogs = try modelContext.fetch(FetchDescriptor<Dog>())
        return allDogs
            .filter { identifiers.contains($0.dogID) }
            .map { DogEntity($0) }
    }

    @MainActor
    /// Returns a list of suggested dogs, limited to recent items
    func suggestedEntities() async throws -> [DogEntity] {
        let modelContext = ModelContext(DataModel.shared.modelContainer)
        let dogs = try modelContext.fetch(FetchDescriptor<Dog>())
        return dogs.map { DogEntity($0) }
    }
}

/// EnumerableEntityQuery: A specialization that lets the system enumerate all dogs
extension DogQuery: EnumerableEntityQuery {
    func allEntities() async throws -> [DogEntity] {
        let modelContext = ModelContext(DataModel.shared.modelContainer)
        let dogs = try modelContext.fetch(FetchDescriptor<Dog>())
        return dogs.map { DogEntity($0) }
    }
}

/// EntityStringQuery: Enables natural language search for dogs by name from Siri and Shortcuts
extension DogQuery: EntityStringQuery {
    @MainActor
    func entities(matching string: String) async throws -> [DogEntity] {
        let modelContext = ModelContext(DataModel.shared.modelContainer)
        let allDogs = try modelContext.fetch(FetchDescriptor<Dog>())
        return allDogs
            .filter { $0.name.localizedCaseInsensitiveContains(string) }
            .map { DogEntity($0) }
    }
}
