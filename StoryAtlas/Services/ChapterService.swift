import Foundation
import SwiftData

enum ChapterService {
    static func nextOrder(for chapters: [Chapter]) -> Double {
        guard let maxOrder = chapters.map({ $0.order }).max() else { return 0 }
        return maxOrder + 1
    }

    static func renumber(_ chapters: [Chapter], in context: ModelContext) {
        let sorted = chapters.sorted { $0.order < $1.order }
        for (index, chapter) in sorted.enumerated() {
            chapter.order = Double(index)
        }
        try? context.save()
    }

    static func createChapter(in project: Project, in context: ModelContext) -> Chapter {
        let chapter = Chapter(title: "Untitled Chapter", order: nextOrder(for: project.chapters), project: project)
        project.chapters.append(chapter)
        chapter.project = project
        project.updatedAt = Date()
        try? context.save()
        return chapter
    }

    static func renameChapter(_ chapter: Chapter, to title: String, in context: ModelContext) {
        chapter.title = title
        chapter.updatedAt = Date()
        try? context.save()
    }

    static func duplicateChapter(_ chapter: Chapter, in context: ModelContext) -> Chapter? {
        guard let project = chapter.project else { return nil }
        let newChapter = Chapter(title: chapter.title + " (Copy)",
                                 order: nextOrder(for: project.chapters),
                                 project: project)
        project.chapters.append(newChapter)
        newChapter.project = project
        for scene in chapter.sortedScenes {
            let newScene = Scene(title: scene.title, order: scene.order, chapter: newChapter)
            newScene.content = scene.content
            newScene.synopsis = scene.synopsis
            newScene.status = scene.status
            newScene.location = scene.location
            newScene.characters = scene.characters
            newChapter.scenes.append(newScene)
            newScene.chapter = newChapter
        }
        // Renumber scenes in the duplicated chapter
        for (index, scene) in newChapter.sortedScenes.enumerated() {
            scene.order = Double(index)
        }
        project.updatedAt = Date()
        try? context.save()
        return newChapter
    }

    static func deleteChapter(_ chapter: Chapter, in context: ModelContext) {
        context.delete(chapter)
        try? context.save()
    }

    static func moveChapter(_ chapter: Chapter, by offset: Int, in context: ModelContext) {
        guard let project = chapter.project else { return }
        var chapters = project.sortedChapters
        guard let index = chapters.firstIndex(where: { $0.id == chapter.id }) else { return }
        let targetIndex = index + offset
        guard targetIndex >= 0, targetIndex < chapters.count else { return }
        let item = chapters.remove(at: index)
        chapters.insert(item, at: targetIndex)
        for (i, ch) in chapters.enumerated() {
            ch.order = Double(i)
        }
        project.updatedAt = Date()
        try? context.save()
    }
}
