import Foundation
import SwiftData

enum ProjectService {
    static func createProject(title: String = "Untitled Project",
                             summary: String = "",
                             genre: String = "",
                             targetWordCount: Int = 50000,
                             in context: ModelContext) -> Project {
        let project = Project(title: title, summary: summary, genre: genre, targetWordCount: targetWordCount)
        context.insert(project)
        try? context.save()
        return project
    }

    static func updateProject(_ project: Project,
                              title: String,
                              summary: String,
                              genre: String,
                              targetWordCount: Int,
                              in context: ModelContext) {
        project.title = title
        project.summary = summary
        project.genre = genre
        project.targetWordCount = targetWordCount
        project.updatedAt = Date()
        try? context.save()
    }

    static func deleteProject(_ project: Project, in context: ModelContext) {
        // Cascade delete removes chapters, scenes, characters, locations, research notes.
        context.delete(project)
        try? context.save()
    }
}
