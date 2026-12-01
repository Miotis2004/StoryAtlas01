import Foundation
import SwiftData

enum PersistenceError: Error, LocalizedError {
    case containerCreationFailed(underlying: Error)

    var errorDescription: String? {
        switch self {
        case .containerCreationFailed(let underlying):
            return "Could not create the persistence store: \(underlying.localizedDescription)"
        }
    }
}

enum Persistence {
    static let schema = Schema([
        Project.self,
        Chapter.self,
        Scene.self,
        CharacterRecord.self,
        Location.self,
        ResearchNote.self
    ])

    static func makeContainer() throws -> ModelContainer {
        let configuration = ModelConfiguration(
            isStoredInMemoryOnly: false,
            allowsSave: true
        )
        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            throw PersistenceError.containerCreationFailed(underlying: error)
        }
    }
}
