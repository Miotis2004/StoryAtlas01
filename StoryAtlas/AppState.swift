import Foundation
import SwiftData
import Observation

enum SidebarSection: String, CaseIterable, Identifiable {
    case projects
    case dashboard
    case characters
    case locations
    case researchNotes

    var id: String { rawValue }

    var title: String {
        switch self {
        case .projects: return "Projects"
        case .dashboard: return "Dashboard"
        case .characters: return "Characters"
        case .locations: return "Locations"
        case .researchNotes: return "Research Notes"
        }
    }

    var systemImage: String {
        switch self {
        case .projects: return "books.vertical"
        case .dashboard: return "chart.bar.doc.horizontal"
        case .characters: return "person.2"
        case .locations: return "map"
        case .researchNotes: return "note.text"
        }
    }
}

@Observable
final class AppState {
    var section: SidebarSection = .projects
    var selectedProjectID: UUID?
    var selectedChapterID: UUID?
    var selectedSceneID: UUID?
    var selectedCharacterID: UUID?
    var selectedLocationID: UUID?
    var selectedResearchNoteID: UUID?
    var searchQuery: String = ""
    var sceneStatusFilter: SceneStatus? = nil
    var sceneChapterFilterID: UUID? = nil
    var researchNoteTagFilter: String? = nil
    var isSearchMode: Bool = false
    var errorTitle: String = "Error"
    var errorMessage: String? = nil

    func resetSelection() {
        selectedChapterID = nil
        selectedSceneID = nil
        selectedCharacterID = nil
        selectedLocationID = nil
        selectedResearchNoteID = nil
    }

    func selectScene(_ scene: Scene?) {
        selectedSceneID = scene?.id
        selectedChapterID = scene?.chapter?.id
        selectedCharacterID = nil
        selectedLocationID = nil
        selectedResearchNoteID = nil
    }

    func selectProject(_ project: Project?) {
        selectedProjectID = project?.id
        resetSelection()
    }

    func selectCharacter(_ id: UUID?) {
        selectedCharacterID = id
        selectedLocationID = nil
        selectedResearchNoteID = nil
    }

    func selectLocation(_ id: UUID?) {
        selectedLocationID = id
        selectedCharacterID = nil
        selectedResearchNoteID = nil
    }

    func selectResearchNote(_ id: UUID?) {
        selectedResearchNoteID = id
        selectedCharacterID = nil
        selectedLocationID = nil
    }

    func switchSection(to section: SidebarSection) {
        self.section = section
        resetSelection()
        isSearchMode = false
        searchQuery = ""
        sceneStatusFilter = nil
        sceneChapterFilterID = nil
        researchNoteTagFilter = nil
    }

    /// Clears any selection that points at a record that no longer exists in the given project.
    /// Idempotent: a no-op when every selection is valid. Call from view bodies as a cheap guard.
    func validateSelections(against project: Project?) {
        if let id = selectedChapterID, project?.chapters.contains(where: { $0.id == id }) != true {
            selectedChapterID = nil
        }
        if let id = selectedSceneID, project?.chapters.flatMap(\.scenes).contains(where: { $0.id == id }) != true {
            selectedSceneID = nil
        }
        if let id = selectedCharacterID, project?.characters.contains(where: { $0.id == id }) != true {
            selectedCharacterID = nil
        }
        if let id = selectedLocationID, project?.locations.contains(where: { $0.id == id }) != true {
            selectedLocationID = nil
        }
        if let id = selectedResearchNoteID, project?.researchNotes.contains(where: { $0.id == id }) != true {
            selectedResearchNoteID = nil
        }
        if selectedProjectID != nil && project == nil {
            // The selected project was deleted (or never existed): reset everything.
            selectedProjectID = nil
            resetSelection()
        }
    }
}
