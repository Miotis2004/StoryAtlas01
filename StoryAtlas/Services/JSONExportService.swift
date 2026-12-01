import Foundation

enum JSONExportError: LocalizedError {
    case sceneMissingChapter(UUID)

    var errorDescription: String? {
        switch self {
        case .sceneMissingChapter(let id):
            return "Scene \(id) is missing a chapter and cannot be exported."
        }
    }
}

// MARK: - JSON export service

enum JSONExportService {
    /// Produce a versioned, self-describing JSON archive of the given project.
    /// The archive contains every record and every relationship needed to reconstruct it.
    static func export(project: Project) throws -> Data {
        let chapters = project.sortedChapters.map { chapter in
            ChapterArchive(
                id: chapter.id,
                title: chapter.title,
                order: chapter.order,
                createdAt: chapter.createdAt,
                updatedAt: chapter.updatedAt
            )
        }

        let scenes = try project.sortedChapters
            .flatMap { $0.sortedScenes }
            .map { scene -> SceneArchive in
                guard let chapter = scene.chapter else {
                    throw JSONExportError.sceneMissingChapter(scene.id)
                }
                return SceneArchive(
                    id: scene.id,
                    chapterId: chapter.id,
                    title: scene.title,
                    content: scene.content,
                    synopsis: scene.synopsis,
                    order: scene.order,
                    createdAt: scene.createdAt,
                    updatedAt: scene.updatedAt,
                    status: scene.status.rawValue,
                    characterIds: scene.characters.map { $0.id },
                    locationId: scene.location?.id
                )
            }

        let characters = project.characters.map { character in
            CharacterArchive(
                id: character.id,
                name: character.name,
                role: character.role,
                summary: character.summary,
                background: character.background,
                motivations: character.motivations,
                notes: character.notes
            )
        }

        let locations = project.locations.map { location in
            LocationArchive(
                id: location.id,
                name: location.name,
                category: location.category,
                summary: location.summary,
                atmosphereNotes: location.atmosphereNotes
            )
        }

        let notes = project.researchNotes.map { note in
            ResearchNoteArchive(
                id: note.id,
                title: note.title,
                body: note.body,
                tags: note.tags,
                createdAt: note.createdAt,
                updatedAt: note.updatedAt
            )
        }

        let archive = ProjectArchive(
            format: "storyatlas-project",
            version: 1,
            project: ProjectMeta(
                id: project.id,
                title: project.title,
                summary: project.summary,
                genre: project.genre,
                targetWordCount: project.targetWordCount,
                createdAt: project.createdAt,
                updatedAt: project.updatedAt
            ),
            chapters: chapters,
            scenes: scenes,
            characters: characters,
            locations: locations,
            researchNotes: notes
        )

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        return try encoder.encode(archive)
    }
}
