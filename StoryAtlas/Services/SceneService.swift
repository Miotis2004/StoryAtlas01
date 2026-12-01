import Foundation
import SwiftData

enum SceneService {
    static func nextOrder(for scenes: [Scene]) -> Double {
        guard let maxOrder = scenes.map({ $0.order }).max() else { return 0 }
        return maxOrder + 1
    }

    static func createScene(in chapter: Chapter, in context: ModelContext, defaultStatus: SceneStatus = .draft) -> Scene {
        let scene = Scene(title: "Untitled Scene", order: nextOrder(for: chapter.scenes), chapter: chapter)
        scene.status = defaultStatus
        chapter.scenes.append(scene)
        scene.chapter = chapter
        chapter.updatedAt = Date()
        chapter.project?.updatedAt = Date()
        try? context.save()
        return scene
    }

    static func renameScene(_ scene: Scene, to title: String, in context: ModelContext) {
        scene.title = title
        scene.updatedAt = Date()
        try? context.save()
    }

    static func duplicateScene(_ scene: Scene, in context: ModelContext) -> Scene? {
        guard let chapter = scene.chapter else { return nil }
        let newScene = Scene(title: scene.title + " (Copy)",
                             order: nextOrder(for: chapter.scenes),
                             chapter: chapter)
        newScene.content = scene.content
        newScene.synopsis = scene.synopsis
        newScene.status = scene.status
        newScene.location = scene.location
        newScene.characters = scene.characters
        chapter.scenes.append(newScene)
        newScene.chapter = chapter
        chapter.updatedAt = Date()
        chapter.project?.updatedAt = Date()
        try? context.save()
        return newScene
    }

    static func deleteScene(_ scene: Scene, in context: ModelContext) {
        let chapter = scene.chapter
        context.delete(scene)
        chapter?.updatedAt = Date()
        chapter?.project?.updatedAt = Date()
        try? context.save()
    }

    static func moveScene(_ scene: Scene, by offset: Int, in context: ModelContext) {
        guard let chapter = scene.chapter else { return }
        var scenes = chapter.sortedScenes
        guard let index = scenes.firstIndex(where: { $0.id == scene.id }) else { return }
        let targetIndex = index + offset
        guard targetIndex >= 0, targetIndex < scenes.count else { return }
        let item = scenes.remove(at: index)
        scenes.insert(item, at: targetIndex)
        for (i, s) in scenes.enumerated() {
            s.order = Double(i)
        }
        chapter.updatedAt = Date()
        try? context.save()
    }

    static func moveScene(_ scene: Scene, to chapter: Chapter, in context: ModelContext) {
        guard scene.chapter?.id != chapter.id else { return }
        let oldChapter = scene.chapter
        scene.chapter = chapter
        scene.order = nextOrder(for: chapter.scenes)
        if let oldChapter {
            oldChapter.updatedAt = Date()
        }
        chapter.updatedAt = Date()
        chapter.project?.updatedAt = Date()
        try? context.save()
    }

    static func updateScene(_ scene: Scene, content: String? = nil, synopsis: String? = nil,
                            status: SceneStatus? = nil, in context: ModelContext) {
        if let content { scene.content = content }
        if let synopsis { scene.synopsis = synopsis }
        if let status { scene.status = status }
        scene.updatedAt = Date()
        scene.chapter?.updatedAt = Date()
        scene.chapter?.project?.updatedAt = Date()
        try? context.save()
    }
}
