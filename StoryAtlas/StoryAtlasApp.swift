import SwiftUI
import SwiftData

@main
struct StoryAtlasApp: App {
    let container: ModelContainer
    let modelContext: ModelContext
    @State private var appState = AppState()
    @State private var settings = Settings.load()
    @State private var showAbout = false

    init() {
        do {
            let container = try Persistence.makeContainer()
            self.container = container
            self.modelContext = ModelContext(container)
        } catch {
            // Explicit failure: never silently substitute an in-memory container.
            fatalError("StoryAtlas could not open its persistence store. Quitting. Details: \(error.localizedDescription)")
        }
    }

    private func activeProject() -> Project? {
        guard let id = appState.selectedProjectID else { return nil }
        let descriptor = FetchDescriptor<Project>()
        return (try? modelContext.fetch(descriptor))?.first { $0.id == id }
    }

    private func activeChapter(in project: Project) -> Chapter? {
        if let id = appState.selectedChapterID,
           let chapter = project.chapters.first(where: { $0.id == id }) {
            return chapter
        }
        return project.sortedChapters.first
    }

    var body: some SwiftUI.Scene {
        WindowGroup {
            ContentView(container: container,
                        appState: appState,
                        settings: settings,
                        showAbout: $showAbout)
        }
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("New Project") {
                    let project = ProjectService.createProject(in: modelContext)
                    appState.switchSection(to: .projects)
                    appState.selectProject(project)
                }
                .keyboardShortcut("n", modifiers: [.command])

                Button("New Chapter") {
                    guard let project = activeProject(), let chapter = activeChapter(in: project) else { return }
                    let newChapter = ChapterService.createChapter(in: project, in: modelContext)
                    appState.switchSection(to: .projects)
                    appState.selectProject(project)
                    appState.selectedChapterID = newChapter.id
                    appState.selectedSceneID = nil
                }
                .keyboardShortcut("c", modifiers: [.command, .option])
                .disabled(activeProject() == nil)

                Button("New Scene") {
                    guard let project = activeProject(), let chapter = activeChapter(in: project) else { return }
                    let scene = SceneService.createScene(in: chapter, in: modelContext, defaultStatus: settings.defaultSceneStatus)
                    appState.switchSection(to: .projects)
                    appState.selectProject(project)
                    appState.selectedChapterID = chapter.id
                    appState.selectedSceneID = scene.id
                }
                .keyboardShortcut("s", modifiers: [.command, .option])
                .disabled(activeProject() == nil)
            }

            CommandGroup(replacing: .importExport) {
                Button("Import JSON…") {
                    guard let imported = FileOperations.importProject(context: modelContext, appState: appState) else { return }
                    appState.switchSection(to: .projects)
                    appState.selectProject(imported)
                }

                Button("Export JSON…") {
                    guard let project = activeProject() else { return }
                    FileOperations.exportJSON(project: project, appState: appState)
                }
                .disabled(activeProject() == nil)

                Button("Export Markdown…") {
                    guard let project = activeProject() else { return }
                    FileOperations.exportMarkdown(project: project, appState: appState)
                }
                .disabled(activeProject() == nil)
            }

            CommandGroup(replacing: .help) {
                Button("About StoryAtlas") { showAbout = true }
            }

        }
        SwiftUI.Settings {
            SettingsView()
                .environment(settings)
                .environment(appState)
        }
    }
}
