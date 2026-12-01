import SwiftUI
import SwiftData

struct MiddleColumnView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.modelContext) private var context
    @Query private var projects: [Project]

    private var activeProject: Project? {
        guard let id = appState.selectedProjectID else { return nil }
        return projects.first(where: { $0.id == id })
    }

    private var selectedChapter: Chapter? {
        guard let project = activeProject, let id = appState.selectedChapterID else { return nil }
        return project.chapters.first(where: { $0.id == id })
    }

    private var selectedScene: Scene? {
        guard let project = activeProject, let id = appState.selectedSceneID else { return nil }
        return project.chapters.flatMap { $0.scenes }.first(where: { $0.id == id })
    }

    var body: some View {
        appState.validateSelections(against: activeProject)
        return VStack(spacing: 0) {
            if appState.section == .projects {
                searchField
            }
            Group {
                switch appState.section {
            case .projects:
                projectsSection
            case .dashboard:
                EmptyStateView(systemImage: "chart.bar.doc.horizontal",
                               title: "Dashboard",
                               message: "View dashboard statistics in the detail pane.")
            case .characters:
                if let project = activeProject {
                    CharactersMiddleView(project: project)
                } else {
                    EmptyStateView(systemImage: "person.2", title: "No project selected", message: "Select or create a project from the sidebar to get started.")
                }
            case .locations:
                if let project = activeProject {
                    LocationsMiddleView(project: project)
                } else {
                    EmptyStateView(systemImage: "map", title: "No project selected", message: "Select or create a project from the sidebar to get started.")
                }
            case .researchNotes:
                if let project = activeProject {
                    ResearchNotesMiddleView(project: project)
                } else {
                    EmptyStateView(systemImage: "note.text", title: "No project selected", message: "Select or create a project from the sidebar to get started.")
                }
                }
            }
        }
        .navigationTitle(appState.section.title)
    }

    private var searchField: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
            TextField("Search scenes, characters, locations, notes…", text: searchQueryBinding)
                .textFieldStyle(.plain)
                .accessibilityLabel("Search project")
                .accessibilityHint("Search scenes, characters, locations and research notes")
            if !appState.searchQuery.isEmpty {
                Button {
                    appState.searchQuery = ""
                    appState.isSearchMode = false
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.borderless)
                .help("Clear search")
                .accessibilityLabel("Clear search")
                .accessibilityHint("Clear the search query")
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(.bar)
        .overlay(alignment: .bottom) {
            Rectangle().fill(Color.secondary.opacity(0.15)).frame(height: 0.5)
        }
    }

    private var searchQueryBinding: Binding<String> {
        Binding(
            get: { appState.searchQuery },
            set: { newValue in
                appState.searchQuery = newValue
                appState.isSearchMode = !newValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            }
        )
    }

    @ViewBuilder
    private var projectsSection: some View {
        if let project = activeProject {
            if appState.isSearchMode && !appState.searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                SearchResultsView(project: project)
            } else {
                projectViews(project: project)
            }
        } else {
            EmptyStateView(systemImage: "books.vertical",
                           title: "No project selected",
                           message: "Select or create a project from the sidebar to get started.")
        }
    }

    @ViewBuilder
    private func projectViews(project: Project) -> some View {
        if let scene = selectedScene, let chapter = scene.chapter {
            ScenesMiddleView(project: project, chapter: chapter)
        } else if let chapter = selectedChapter {
            ScenesMiddleView(project: project, chapter: chapter)
        } else {
            ChaptersMiddleView(project: project)
        }
    }

}
