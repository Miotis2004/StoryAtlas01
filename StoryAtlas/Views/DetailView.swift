import SwiftUI
import SwiftData

struct DetailView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.modelContext) private var context
    @Query private var projects: [Project]

    private var activeProject: Project? {
        guard let id = appState.selectedProjectID else { return nil }
        return projects.first(where: { $0.id == id })
    }

    private var selectedScene: Scene? {
        guard let project = activeProject, let id = appState.selectedSceneID else { return nil }
        return project.chapters.flatMap { $0.scenes }.first(where: { $0.id == id })
    }

    private var selectedCharacter: CharacterRecord? {
        guard let project = activeProject, let id = appState.selectedCharacterID else { return nil }
        return project.characters.first(where: { $0.id == id })
    }

    private var selectedLocation: Location? {
        guard let project = activeProject, let id = appState.selectedLocationID else { return nil }
        return project.locations.first(where: { $0.id == id })
    }

    private var selectedResearchNote: ResearchNote? {
        guard let project = activeProject, let id = appState.selectedResearchNoteID else { return nil }
        return project.researchNotes.first(where: { $0.id == id })
    }

    private var selectedChapter: Chapter? {
        guard let project = activeProject, let id = appState.selectedChapterID else { return nil }
        return project.chapters.first(where: { $0.id == id })
    }

    var body: some View {
        appState.validateSelections(against: activeProject)
        return Group {
            switch appState.section {
            case .projects:
                if let scene = selectedScene {
                    SceneEditorView(scene: scene)
                } else if let chapter = selectedChapter, let project = activeProject {
                    ChapterEditorView(project: project, chapter: chapter)
                } else {
                    ProjectEditorView(project: activeProject)
                }
            case .dashboard:
                DashboardView(project: activeProject)
            case .characters:
                if let character = selectedCharacter {
                    CharacterEditorView(character: character)
                } else {
                    EmptyStateView(systemImage: "person.2",
                                   title: "Select a character",
                                   message: "Choose a character from the list or create a new one.")
                }
            case .locations:
                if let location = selectedLocation {
                    LocationEditorView(location: location)
                } else {
                    EmptyStateView(systemImage: "map",
                                   title: "Select a location",
                                   message: "Choose a location from the list or create a new one.")
                }
            case .researchNotes:
                if let note = selectedResearchNote {
                    ResearchNoteEditorView(note: note)
                } else {
                    EmptyStateView(systemImage: "note.text",
                                   title: "Select a note",
                                   message: "Choose a research note from the list or create a new one.")
                }
            }
        }
        .navigationTitle(appState.section.title)
        .toolbar {
            ToolbarItemGroup(placement: .primaryAction) {
                Button {
                    guard let project = activeProject else { return }
                    FileOperations.exportJSON(project: project, appState: appState)
                } label: {
                    Label("Export JSON", systemImage: "square.and.arrow.up")
                }
                .disabled(activeProject == nil)
                .help("Export project as JSON")
                .accessibilityLabel("Export project as JSON")
                .accessibilityHint("Save the active project to a JSON file")

                Button {
                    guard let project = activeProject else { return }
                    FileOperations.exportMarkdown(project: project, appState: appState)
                } label: {
                    Label("Export Markdown", systemImage: "doc.text")
                }
                .disabled(activeProject == nil)
                .help("Export manuscript as Markdown")
                .accessibilityLabel("Export manuscript as Markdown")
                .accessibilityHint("Save the active project manuscript to a Markdown file")

                Button {
                    guard let imported = FileOperations.importProject(context: context, appState: appState) else { return }
                    appState.selectProject(imported)
                } label: {
                    Label("Import JSON", systemImage: "square.and.arrow.down")
                }
                .help("Import project from JSON")
                .accessibilityLabel("Import project from JSON")
                .accessibilityHint("Load a project from a JSON file")
            }
        }
    }
}

struct ProjectEditorView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.modelContext) private var context
    let project: Project?

    @State private var title = ""
    @State private var summary = ""
    @State private var genre = ""
    @State private var targetWordCount = 50000

    var body: some View {
        Group {
            if let project {
                Form {
                    Section("Project") {
                        TextField("Title", text: $title)
                        TextField("Genre", text: $genre)
                        TextField("Target word count", value: $targetWordCount, format: .number)
                        TextEditor(text: $summary)
                            .frame(minHeight: 120)
                    }
                    Section("Statistics") {
                        LabeledContent("Chapters", value: "\(project.sortedChapters.count)")
                        LabeledContent("Scenes", value: "\(project.totalScenes)")
                        LabeledContent("Words", value: "\(project.totalWords)")
                        LabeledContent("Target words", value: "\(project.targetWordCount)")
                        LabeledContent("Words remaining", value: "\(max(0, project.targetWordCount - project.totalWords))")
                    }
                }
                .formStyle(.grouped)
                .padding()
                .onAppear { load(from: project) }
                .onChange(of: project.id) { _, _ in load(from: project) }
                .onChange(of: title) { _, _ in save(project) }
                .onChange(of: summary) { _, _ in save(project) }
                .onChange(of: genre) { _, _ in save(project) }
                .onChange(of: targetWordCount) { _, _ in save(project) }
            } else {
                EmptyStateView(systemImage: "books.vertical",
                               title: "No project selected",
                               message: "Select or create a project from the sidebar.")
            }
        }
    }

    private func load(from project: Project) {
        title = project.title
        summary = project.summary
        genre = project.genre
        targetWordCount = project.targetWordCount
    }

    private func save(_ project: Project) {
        ProjectService.updateProject(project,
                                     title: title,
                                     summary: summary,
                                     genre: genre,
                                     targetWordCount: targetWordCount,
                                     in: context)
    }
}
