import Foundation
import SwiftData

enum ResearchNoteService {
    static func createNote(in project: Project, title: String = "Untitled Note", in context: ModelContext) -> ResearchNote {
        let note = ResearchNote(title: title, project: project)
        project.researchNotes.append(note)
        note.project = project
        project.updatedAt = Date()
        try? context.save()
        return note
    }

    static func updateNote(_ note: ResearchNote,
                          title: String? = nil,
                          body: String? = nil,
                          tags: [String]? = nil,
                          in context: ModelContext) {
        if let title { note.title = title }
        if let body { note.body = body }
        if let tags { note.tags = tags }
        note.updatedAt = Date()
        note.project?.updatedAt = Date()
        try? context.save()
    }

    static func search(_ project: Project, query: String) -> [ResearchNote] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return project.researchNotes }
        return project.researchNotes.filter { $0.title.lowercased().contains(q) || $0.body.lowercased().contains(q) }
    }

    static func filterByTag(_ notes: [ResearchNote], tag: String?) -> [ResearchNote] {
        guard let tag, !tag.isEmpty else { return notes }
        return notes.filter { $0.tags.contains(tag) }
    }

    static func addTag(_ tag: String, to note: ResearchNote, in context: ModelContext) {
        let t = tag.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !t.isEmpty, !note.tags.contains(t) else { return }
        note.tags.append(t)
        note.updatedAt = Date()
        try? context.save()
    }

    static func removeTag(_ tag: String, from note: ResearchNote, in context: ModelContext) {
        note.tags.removeAll { $0 == tag }
        note.updatedAt = Date()
        try? context.save()
    }

    static func deleteNote(_ note: ResearchNote, in context: ModelContext) {
        let project = note.project
        if let project { project.researchNotes.removeAll { $0.id == note.id } }
        context.delete(note)
        project?.updatedAt = Date()
        try? context.save()
    }

    static func allTags(_ project: Project) -> [String] {
        Array(Set(project.researchNotes.flatMap { $0.tags })).sorted()
    }
}
