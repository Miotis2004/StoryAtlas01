import Foundation
import SwiftData

// MARK: - Archive format

/// Versioned JSON archive mirroring the on-disk project.
/// All identifiers are stable UUIDs; relationships are expressed as ID references.
struct ProjectArchive: Codable {
    var format: String
    var version: Int
    var project: ProjectMeta
    var chapters: [ChapterArchive]
    var scenes: [SceneArchive]
    var characters: [CharacterArchive]
    var locations: [LocationArchive]
    var researchNotes: [ResearchNoteArchive]
}

struct ProjectMeta: Codable {
    var id: UUID
    var title: String
    var summary: String
    var genre: String
    var targetWordCount: Int
    var createdAt: Date
    var updatedAt: Date
}

struct ChapterArchive: Codable {
    var id: UUID
    var title: String
    var order: Double
    var createdAt: Date
    var updatedAt: Date
}

struct SceneArchive: Codable {
    var id: UUID
    var chapterId: UUID
    var title: String
    var content: String
    var synopsis: String
    var order: Double
    var createdAt: Date
    var updatedAt: Date
    var status: String
    var characterIds: [UUID]
    var locationId: UUID?
}

struct CharacterArchive: Codable {
    var id: UUID
    var name: String
    var role: String
    var summary: String
    var background: String
    var motivations: String
    var notes: String
}

struct LocationArchive: Codable {
    var id: UUID
    var name: String
    var category: String
    var summary: String
    var atmosphereNotes: String
}

struct ResearchNoteArchive: Codable {
    var id: UUID
    var title: String
    var body: String
    var tags: [String]
    var createdAt: Date
    var updatedAt: Date
}

// MARK: - Errors

enum ProjectArchiveError: LocalizedError {
    case unsupportedFormat(String)
    case unsupportedVersion(Int)
    case invalidProject(String)
    case invalidChapter(String)
    case invalidScene(String)
    case invalidCharacter(String)
    case invalidLocation(String)
    case invalidResearchNote(String)
    case duplicateIdentifier(String, UUID)
    case missingReference(String, UUID)
    case inconsistentRelationship(String)

    var errorDescription: String? {
        switch self {
        case .unsupportedFormat(let format):
            return "Unsupported archive format '\(format)'. Expected 'storyatlas-project'."
        case .unsupportedVersion(let version):
            return "Unsupported archive version \(version). Only version 1 is supported."
        case .invalidProject(let reason):
            return "Invalid project metadata: \(reason)"
        case .invalidChapter(let reason):
            return "Invalid chapter: \(reason)"
        case .invalidScene(let reason):
            return "Invalid scene: \(reason)"
        case .invalidCharacter(let reason):
            return "Invalid character: \(reason)"
        case .invalidLocation(let reason):
            return "Invalid location: \(reason)"
        case .invalidResearchNote(let reason):
            return "Invalid research note: \(reason)"
        case .duplicateIdentifier(let kind, let id):
            return "Duplicate \(kind) identifier \(id)."
        case .missingReference(let kind, let id):
            return "Referenced \(kind) \(id) does not exist in the archive."
        case .inconsistentRelationship(let reason):
            return "Inconsistent relationship: \(reason)"
        }
    }
}

// MARK: - Validation

enum ProjectArchiveValidator {
    static let supportedFormat = "storyatlas-project"
    static let supportedVersion = 1

    static func validate(_ archive: ProjectArchive) throws {
        // 1. Version/format gate
        guard archive.format == supportedFormat else {
            throw ProjectArchiveError.unsupportedFormat(archive.format)
        }
        guard archive.version == supportedVersion else {
            throw ProjectArchiveError.unsupportedVersion(archive.version)
        }

        // 2. Project metadata
        guard !archive.project.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw ProjectArchiveError.invalidProject("title is required")
        }
        guard archive.project.targetWordCount >= 0 else {
            throw ProjectArchiveError.invalidProject("targetWordCount must be >= 0")
        }

        // 3. Uniqueness of identifiers
        try ensureUnique(archive.chapters.map { $0.id }, kind: "chapter")
        try ensureUnique(archive.scenes.map { $0.id }, kind: "scene")
        try ensureUnique(archive.characters.map { $0.id }, kind: "character")
        try ensureUnique(archive.locations.map { $0.id }, kind: "location")
        try ensureUnique(archive.researchNotes.map { $0.id }, kind: "research note")

        // 4. Chapters
        for chapter in archive.chapters {
            guard !chapter.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                throw ProjectArchiveError.invalidChapter("chapter \(chapter.id) has an empty title")
            }
        }

        // 5. Characters / locations / notes basic field validation
        for character in archive.characters {
            guard !character.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                throw ProjectArchiveError.invalidCharacter("character \(character.id) has an empty name")
            }
        }
        for location in archive.locations {
            guard !location.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                throw ProjectArchiveError.invalidLocation("location \(location.id) has an empty name")
            }
        }
        for note in archive.researchNotes {
            guard !note.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                throw ProjectArchiveError.invalidResearchNote("note \(note.id) has an empty title")
            }
        }

        // 6. Index sets for reference checks
        let chapterIds = Set(archive.chapters.map { $0.id })
        let characterIds = Set(archive.characters.map { $0.id })
        let locationIds = Set(archive.locations.map { $0.id })

        // 7. Scenes: chapter reference, status, characters, location
        for scene in archive.scenes {
            guard chapterIds.contains(scene.chapterId) else {
                throw ProjectArchiveError.missingReference("chapter", scene.chapterId)
            }
            guard SceneStatus(rawValue: scene.status) != nil else {
                throw ProjectArchiveError.invalidScene("scene \(scene.id) has unknown status '\(scene.status)'")
            }
            var seenCharacterIds = Set<UUID>()
            for characterId in scene.characterIds {
                guard characterIds.contains(characterId) else {
                    throw ProjectArchiveError.missingReference("character", characterId)
                }
                guard seenCharacterIds.insert(characterId).inserted else {
                    throw ProjectArchiveError.inconsistentRelationship("scene \(scene.id) lists character \(characterId) more than once")
                }
            }
            if let locationId = scene.locationId {
                guard locationIds.contains(locationId) else {
                    throw ProjectArchiveError.missingReference("location", locationId)
                }
            }
        }

        // 8. Scene titles may be empty only if synopsis/content absent is not enforced;
        //    we only require the scene to have a non-empty title.
        for scene in archive.scenes {
            guard !scene.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                throw ProjectArchiveError.invalidScene("scene \(scene.id) has an empty title")
            }
        }
    }

    private static func ensureUnique(_ ids: [UUID], kind: String) throws {
        var seen = Set<UUID>()
        for id in ids {
            guard seen.insert(id).inserted else {
                throw ProjectArchiveError.duplicateIdentifier(kind, id)
            }
        }
    }
}

// MARK: - Import service

enum JSONImportService {
    /// Decode and fully validate the archive. Throws BEFORE any persistent changes.
    static func validateAndParse(data: Data) throws -> ProjectArchive {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let archive = try decoder.decode(ProjectArchive.self, from: data)
        try ProjectArchiveValidator.validate(archive)
        return archive
    }

    /// Create a NEW Project in `context` from the archive. Never overwrites existing projects.
    /// Re-maps all identifiers (new UUIDs) and preserves every relationship.
    static func importProject(archive: ProjectArchive, into context: ModelContext) throws -> Project {
        // Re-validate defensively — no persistent changes may happen before this passes.
        try ProjectArchiveValidator.validate(archive)

        // ID remapping maps old -> new UUID.
        let newProjectId = UUID()
        let chapterIdMap: [UUID: UUID] = Dictionary(uniqueKeysWithValues: archive.chapters.map { ($0.id, UUID()) })
        let sceneIdMap: [UUID: UUID] = Dictionary(uniqueKeysWithValues: archive.scenes.map { ($0.id, UUID()) })
        let characterIdMap: [UUID: UUID] = Dictionary(uniqueKeysWithValues: archive.characters.map { ($0.id, UUID()) })
        let locationIdMap: [UUID: UUID] = Dictionary(uniqueKeysWithValues: archive.locations.map { ($0.id, UUID()) })
        let noteIdMap: [UUID: UUID] = Dictionary(uniqueKeysWithValues: archive.researchNotes.map { ($0.id, UUID()) })

        // New project shell
        let newProject = Project(
            title: archive.project.title,
            summary: archive.project.summary,
            genre: archive.project.genre,
            targetWordCount: archive.project.targetWordCount
        )
        newProject.id = newProjectId
        newProject.createdAt = archive.project.createdAt
        newProject.updatedAt = archive.project.updatedAt
        newProject.chapters = []
        newProject.characters = []
        newProject.locations = []
        newProject.researchNotes = []
        context.insert(newProject)

        // Chapters (in archive order, then re-sorted by order)
        var newChapters: [Chapter] = []
        for chapterArchive in archive.chapters.sorted(by: { $0.order < $1.order }) {
            let newChapter = Chapter(title: chapterArchive.title, order: chapterArchive.order, project: newProject)
            newChapter.id = chapterIdMap[chapterArchive.id]!
            newChapter.createdAt = chapterArchive.createdAt
            newChapter.updatedAt = chapterArchive.updatedAt
            newChapter.scenes = []
            newProject.chapters.append(newChapter)
            context.insert(newChapter)
            newChapters.append(newChapter)
        }
        let chapterById = Dictionary(uniqueKeysWithValues: zip(archive.chapters.map { $0.id }, newChapters))

        // Scenes
        var newSceneByOldId: [UUID: Scene] = [:]
        for sceneArchive in archive.scenes.sorted(by: { $0.order < $1.order }) {
            guard let newChapter = chapterById[sceneArchive.chapterId] else {
                throw ProjectArchiveError.missingReference("chapter", sceneArchive.chapterId)
            }
            let newScene = Scene(title: sceneArchive.title, order: sceneArchive.order, chapter: newChapter)
            newScene.id = sceneIdMap[sceneArchive.id]!
            newScene.content = sceneArchive.content
            newScene.synopsis = sceneArchive.synopsis
            newScene.createdAt = sceneArchive.createdAt
            newScene.updatedAt = sceneArchive.updatedAt
            newScene.status = SceneStatus(rawValue: sceneArchive.status) ?? .draft
            newScene.characters = []
            newScene.location = nil
            newChapter.scenes.append(newScene)
            context.insert(newScene)
            newSceneByOldId[sceneArchive.id] = newScene
        }

        // Characters
        var newCharacterByOldId: [UUID: CharacterRecord] = [:]
        for characterArchive in archive.characters {
            let newCharacter = CharacterRecord(name: characterArchive.name, project: newProject)
            newCharacter.id = characterIdMap[characterArchive.id]!
            newCharacter.role = characterArchive.role
            newCharacter.summary = characterArchive.summary
            newCharacter.background = characterArchive.background
            newCharacter.motivations = characterArchive.motivations
            newCharacter.notes = characterArchive.notes
            newCharacter.scenes = []
            newProject.characters.append(newCharacter)
            context.insert(newCharacter)
            newCharacterByOldId[characterArchive.id] = newCharacter
        }

        // Locations
        var newLocationByOldId: [UUID: Location] = [:]
        for locationArchive in archive.locations {
            let newLocation = Location(name: locationArchive.name, project: newProject)
            newLocation.id = locationIdMap[locationArchive.id]!
            newLocation.category = locationArchive.category
            newLocation.summary = locationArchive.summary
            newLocation.atmosphereNotes = locationArchive.atmosphereNotes
            newProject.locations.append(newLocation)
            context.insert(newLocation)
            newLocationByOldId[locationArchive.id] = newLocation
        }

        // Research notes
        for noteArchive in archive.researchNotes {
            let newNote = ResearchNote(title: noteArchive.title, project: newProject)
            newNote.id = noteIdMap[noteArchive.id]!
            newNote.body = noteArchive.body
            newNote.tags = noteArchive.tags
            newNote.createdAt = noteArchive.createdAt
            newNote.updatedAt = noteArchive.updatedAt
            newProject.researchNotes.append(newNote)
            context.insert(newNote)
        }

        // Wire scene relationships now that every referenced object exists
        for sceneArchive in archive.scenes {
            guard let newScene = newSceneByOldId[sceneArchive.id] else { continue }
            var chars: [CharacterRecord] = []
            for oldCharacterId in sceneArchive.characterIds {
                guard let newCharacter = newCharacterByOldId[oldCharacterId] else {
                    throw ProjectArchiveError.missingReference("character", oldCharacterId)
                }
                chars.append(newCharacter)
            }
            newScene.characters = chars
            if let oldLocationId = sceneArchive.locationId {
                guard let newLocation = newLocationByOldId[oldLocationId] else {
                    throw ProjectArchiveError.missingReference("location", oldLocationId)
                }
                newScene.location = newLocation
            }
        }

        // Scene order within chapter: the archive scene list is sorted by order globally;
        // re-sort each chapter's scenes by order to be safe.
        for chapter in newProject.chapters {
            let ordered = chapter.scenes.sorted(by: { $0.order < $1.order })
            chapter.scenes = ordered
        }

        try context.save()
        return newProject
    }
}
