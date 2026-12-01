import Foundation

struct SearchResult: Identifiable {
    enum Kind: String {
        case scene, character, location, researchNote
    }
    let id: UUID
    let kind: Kind
    let title: String
    let subtitle: String
    let scene: Scene?
    let character: CharacterRecord?
    let location: Location?
    let researchNote: ResearchNote?

    init(id: UUID, kind: Kind, title: String, subtitle: String,
         scene: Scene? = nil, character: CharacterRecord? = nil,
         location: Location? = nil, researchNote: ResearchNote? = nil) {
        self.id = id
        self.kind = kind
        self.title = title
        self.subtitle = subtitle
        self.scene = scene
        self.character = character
        self.location = location
        self.researchNote = researchNote
    }
}

enum SearchService {
    static func searchResults(for project: Project, searchQuery: String) -> [SearchResult] {
        let q = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return [] }

        var results: [SearchResult] = []

        for chapter in project.sortedChapters {
            for scene in chapter.scenes {
                if scene.title.lowercased().contains(q) || scene.content.lowercased().contains(q) || scene.synopsis.lowercased().contains(q) {
                    results.append(SearchResult(
                        id: scene.id,
                        kind: .scene,
                        title: scene.title,
                        subtitle: "\(chapter.title) · \(scene.status.rawValue) · \(scene.wordCount) words",
                        scene: scene
                    ))
                }
            }
        }

        for character in project.characters {
            if character.name.lowercased().contains(q)
                || character.summary.lowercased().contains(q)
                || character.role.lowercased().contains(q) {
                results.append(SearchResult(
                    id: character.id,
                    kind: .character,
                    title: character.name,
                    subtitle: character.role.isEmpty ? character.summary : character.role,
                    character: character
                ))
            }
        }

        for location in project.locations {
            if location.name.lowercased().contains(q)
                || location.category.lowercased().contains(q)
                || location.summary.lowercased().contains(q) {
                results.append(SearchResult(
                    id: location.id,
                    kind: .location,
                    title: location.name,
                    subtitle: location.category.isEmpty ? location.summary : location.category,
                    location: location
                ))
            }
        }

        for note in project.researchNotes {
            if note.title.lowercased().contains(q) || note.body.lowercased().contains(q) {
                results.append(SearchResult(
                    id: note.id,
                    kind: .researchNote,
                    title: note.title,
                    subtitle: note.tags.isEmpty ? "Research note" : note.tags.joined(separator: ", "),
                    researchNote: note
                ))
            }
        }

        return results
    }

    static func scenesFiltered(for project: Project, statusFilter: SceneStatus?, chapterFilterID: UUID?) -> [Scene] {
        var scenes: [Scene] = []
        for chapter in project.sortedChapters {
            if let chapterFilterID, chapter.id != chapterFilterID { continue }
            for scene in chapter.sortedScenes {
                if let statusFilter, scene.status != statusFilter { continue }
                scenes.append(scene)
            }
        }
        return scenes
    }

    static func notesFiltered(for project: Project, tag: String?, searchQuery: String) -> [ResearchNote] {
        var notes = project.researchNotes
        let q = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if !q.isEmpty {
            notes = notes.filter { $0.title.lowercased().contains(q) || $0.body.lowercased().contains(q) }
        }
        if let tag, !tag.isEmpty {
            notes = notes.filter { $0.tags.contains(tag) }
        }
        return notes
    }
}
