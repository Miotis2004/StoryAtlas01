import Foundation

// MARK: - Markdown export service

enum MarkdownExportService {
    /// Produce a readable Markdown document for the given project,
    /// reflecting actual stored data (ordering, statuses, manuscript content).
    static func export(project: Project) -> String {
        var lines: [String] = []

        lines.append("# \(project.title)")
        lines.append("")
        lines.append("Genre: \(project.genre.isEmpty ? "—" : project.genre)  ")
        lines.append("Target word count: \(project.targetWordCount)  ")
        lines.append("Words written: \(project.totalWords)  ")
        lines.append("Created: \(isoDate(project.createdAt))  ")
        lines.append("Updated: \(isoDate(project.updatedAt))")
        lines.append("")

        if !project.summary.isEmpty {
            lines.append("> \(project.summary)")
            lines.append("")
        }

        let chapters = project.sortedChapters
        for (chapterIndex, chapter) in chapters.enumerated() {
            let chapterNumber = chapterIndex + 1
            lines.append("## \(chapterNumber). \(chapter.title)")
            lines.append("")
            lines.append("_Chapter \(chapterNumber) — \(chapter.sceneCount) scene(s), \(chapter.wordCount) word(s)_")
            lines.append("")

            let scenes = chapter.sortedScenes
            for (sceneIndex, scene) in scenes.enumerated() {
                let sceneNumber = sceneIndex + 1
                lines.append("### \(chapterNumber).\(sceneNumber) \(scene.title)")
                lines.append("")
                lines.append("Status: \(scene.status.rawValue)  ")
                lines.append("Words: \(scene.wordCount)  ")
                if !scene.synopsis.isEmpty {
                    lines.append("Synopsis: \(scene.synopsis)")
                }
                if !scene.characters.isEmpty {
                    lines.append("Characters: \(scene.characters.map { $0.name }.joined(separator: ", "))")
                }
                if let location = scene.location {
                    lines.append("Location: \(location.name)")
                }
                lines.append("")
                if !scene.content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    lines.append(scene.content)
                } else {
                    lines.append("_(empty)_")
                }
                lines.append("")
            }

            if scenes.isEmpty {
                lines.append("_(no scenes)_")
                lines.append("")
            }
        }

        if chapters.isEmpty {
            lines.append("_No chapters yet._")
            lines.append("")
        }

        return lines.joined(separator: "\n")
    }

    private static func isoDate(_ date: Date) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withFullDate]
        return formatter.string(from: date)
    }
}
