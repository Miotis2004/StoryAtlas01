import Foundation
import SwiftData

enum LocationService {
    static func createLocation(in project: Project, name: String = "Untitled Location", in context: ModelContext) -> Location {
        let location = Location(name: name, project: project)
        project.locations.append(location)
        location.project = project
        project.updatedAt = Date()
        try? context.save()
        return location
    }

    static func updateLocation(_ location: Location,
                              name: String? = nil,
                              category: String? = nil,
                              summary: String? = nil,
                              atmosphereNotes: String? = nil,
                              in context: ModelContext) {
        if let name { location.name = name }
        if let category { location.category = category }
        if let summary { location.summary = summary }
        if let atmosphereNotes { location.atmosphereNotes = atmosphereNotes }
        location.project?.updatedAt = Date()
        try? context.save()
    }

    static func search(_ project: Project, query: String) -> [Location] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return project.locations }
        return project.locations.filter { $0.name.lowercased().contains(q) || $0.category.lowercased().contains(q) }
    }

    static func deleteLocation(_ location: Location, in context: ModelContext) {
        let project = location.project
        // Clear scene references before deleting the location record.
        for scene in project?.chapters.flatMap({ $0.scenes }) ?? [] where scene.location?.id == location.id {
            scene.location = nil
            scene.updatedAt = Date()
        }
        if let project { project.locations.removeAll { $0.id == location.id } }
        context.delete(location)
        project?.updatedAt = Date()
        try? context.save()
    }
}
