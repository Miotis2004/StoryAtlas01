import Foundation
import SwiftData

enum SceneStatus: String, Codable, CaseIterable, Identifiable {
    case draft = "Draft"
    case inProgress = "In Progress"
    case reviewed = "Reviewed"
    case `final` = "Final"

    var id: String { rawValue }
}

@Model
final class Project {
    var id: UUID
    var title: String
    var summary: String
    var genre: String
    var targetWordCount: Int
    var createdAt: Date
    var updatedAt: Date
    @Relationship(deleteRule: .cascade, inverse: \Chapter.project)
    var chapters: [Chapter]
    @Relationship(deleteRule: .cascade, inverse: \CharacterRecord.project)
    var characters: [CharacterRecord]
    @Relationship(deleteRule: .cascade, inverse: \Location.project)
    var locations: [Location]
    @Relationship(deleteRule: .cascade, inverse: \ResearchNote.project)
    var researchNotes: [ResearchNote]

    init(
        title: String = "Untitled Project",
        summary: String = "",
        genre: String = "",
        targetWordCount: Int = 50000
    ) {
        self.id = UUID()
        self.title = title
        self.summary = summary
        self.genre = genre
        self.targetWordCount = targetWordCount
        self.createdAt = Date()
        self.updatedAt = Date()
        self.chapters = []
        self.characters = []
        self.locations = []
        self.researchNotes = []
    }

    var sortedChapters: [Chapter] {
        chapters.sorted { $0.order < $1.order }
    }

    var totalScenes: Int {
        chapters.reduce(0) { $0 + $1.scenes.count }
    }

    var totalWords: Int {
        chapters.reduce(0) { $0 + $1.wordCount }
    }

    var statusCounts: [SceneStatus: Int] {
        var counts: [SceneStatus: Int] = [:]
        for chapter in chapters {
            for scene in chapter.scenes {
                counts[scene.status, default: 0] += 1
            }
        }
        return counts
    }

    var recentlyModifiedScenes: [Scene] {
        chapters
            .flatMap { $0.scenes }
            .sorted { $0.updatedAt > $1.updatedAt }
            .prefix(5)
            .map { $0 }
    }
}

@Model
final class Chapter {
    var id: UUID
    var title: String
    var order: Double
    var createdAt: Date
    var updatedAt: Date
    var project: Project?
    @Relationship(deleteRule: .cascade, inverse: \Scene.chapter)
    var scenes: [Scene]

    init(title: String = "Untitled Chapter", order: Double = 0, project: Project? = nil) {
        self.id = UUID()
        self.title = title
        self.order = order
        self.createdAt = Date()
        self.updatedAt = Date()
        self.project = project
        self.scenes = []
    }

    var sortedScenes: [Scene] {
        scenes.sorted { $0.order < $1.order }
    }

    var wordCount: Int {
        scenes.reduce(0) { $0 + $1.wordCount }
    }

    var sceneCount: Int { scenes.count }
}

@Model
final class Scene {
    var id: UUID
    var title: String
    var content: String
    var synopsis: String
    var order: Double
    var createdAt: Date
    var updatedAt: Date
    var status: SceneStatus
    var chapter: Chapter?
    @Relationship(inverse: \CharacterRecord.scenes)
    var characters: [CharacterRecord]
    var location: Location?

    init(title: String = "Untitled Scene", order: Double = 0, chapter: Chapter? = nil) {
        self.id = UUID()
        self.title = title
        self.content = ""
        self.synopsis = ""
        self.order = order
        self.createdAt = Date()
        self.updatedAt = Date()
        self.status = .draft
        self.chapter = chapter
        self.characters = []
        self.location = nil
    }

    var wordCount: Int {
        let trimmed = content.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return 0 }
        return trimmed.split(whereSeparator: { $0 == " " || $0 == "\n" || $0 == "\t" || $0 == "\r" }).count
    }
}

@Model
final class CharacterRecord {
    var id: UUID
    var name: String
    var role: String
    var summary: String
    var background: String
    var motivations: String
    var notes: String
    var project: Project?
    @Relationship
    var scenes: [Scene]

    init(name: String = "Untitled Character", project: Project? = nil) {
        self.id = UUID()
        self.name = name
        self.role = ""
        self.summary = ""
        self.background = ""
        self.motivations = ""
        self.notes = ""
        self.project = project
        self.scenes = []
    }
}

@Model
final class Location {
    var id: UUID
    var name: String
    var category: String
    var summary: String
    var atmosphereNotes: String
    var project: Project?

    init(name: String = "Untitled Location", project: Project? = nil) {
        self.id = UUID()
        self.name = name
        self.category = ""
        self.summary = ""
        self.atmosphereNotes = ""
        self.project = project
    }
}

@Model
final class ResearchNote {
    var id: UUID
    var title: String
    var body: String
    var tags: [String]
    var createdAt: Date
    var updatedAt: Date
    var project: Project?

    init(title: String = "Untitled Note", project: Project? = nil) {
        self.id = UUID()
        self.title = title
        self.body = ""
        self.tags = []
        self.createdAt = Date()
        self.updatedAt = Date()
        self.project = project
    }
}
