import Foundation
import SwiftData

enum CharacterService {
    static func createCharacter(in project: Project, name: String = "Untitled Character", in context: ModelContext) -> CharacterRecord {
        let character = CharacterRecord(name: name, project: project)
        project.characters.append(character)
        character.project = project
        project.updatedAt = Date()
        try? context.save()
        return character
    }

    static func updateCharacter(_ character: CharacterRecord,
                               name: String? = nil,
                               role: String? = nil,
                               summary: String? = nil,
                               background: String? = nil,
                               motivations: String? = nil,
                               notes: String? = nil,
                               in context: ModelContext) {
        if let name { character.name = name }
        if let role { character.role = role }
        if let summary { character.summary = summary }
        if let background { character.background = background }
        if let motivations { character.motivations = motivations }
        if let notes { character.notes = notes }
        character.project?.updatedAt = Date()
        try? context.save()
    }

    static func search(_ project: Project, query: String) -> [CharacterRecord] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return project.characters }
        return project.characters.filter { $0.name.lowercased().contains(q) || $0.role.lowercased().contains(q) }
    }

    static func deleteCharacter(_ character: CharacterRecord, in context: ModelContext) {
        let project = character.project
        // Clear scene associations before deleting the character record.
        for scene in character.scenes {
            scene.characters.removeAll { $0.id == character.id }
            scene.updatedAt = Date()
        }
        if let project { project.characters.removeAll { $0.id == character.id } }
        context.delete(character)
        project?.updatedAt = Date()
        try? context.save()
    }

    static func assignCharacter(_ character: CharacterRecord, to scene: Scene, in context: ModelContext) {
        guard !scene.characters.contains(where: { $0.id == character.id }) else { return }
        scene.characters.append(character)
        scene.updatedAt = Date()
        try? context.save()
    }

    static func removeCharacter(_ character: CharacterRecord, from scene: Scene, in context: ModelContext) {
        scene.characters.removeAll { $0.id == character.id }
        scene.updatedAt = Date()
        try? context.save()
    }
}
