import SwiftUI
import SwiftData

struct ChapterEditorView: View {
    @Environment(AppState.self) private var appState
    @Environment(Settings.self) private var settings
    @Environment(\.modelContext) private var context
    let project: Project
    let chapter: Chapter

    @State private var pendingDelete = false

    private var number: Int {
        let sorted = project.sortedChapters
        guard let index = sorted.firstIndex(where: { $0.id == chapter.id }) else { return 0 }
        return index + 1
    }

    var body: some View {
        Form {
            Section("Chapter") {
                TextField("Title", text: Binding(
                    get: { chapter.title },
                    set: { chapter.title = $0; chapter.updatedAt = Date(); try? context.save() }
                ))
                LabeledContent("Number", value: "\(number)")
                LabeledContent("Scenes", value: "\(chapter.sceneCount)")
                if settings.showWordCounts {
                    LabeledContent("Words", value: "\(chapter.wordCount)")
                }
            }
            Section("Metadata") {
                LabeledContent("Created", value: chapter.createdAt.formatted(date: .abbreviated, time: .shortened))
                LabeledContent("Modified", value: chapter.updatedAt.formatted(date: .abbreviated, time: .shortened))
            }
            Section {
                HStack {
                    Button("Duplicate Chapter") {
                        if let new = ChapterService.duplicateChapter(chapter, in: context) {
                            appState.selectedChapterID = new.id
                            appState.selectedSceneID = nil
                        }
                    }
                    .accessibilityLabel("Duplicate Chapter")
                    .accessibilityHint("Create a copy of this chapter with its scenes")
                    Button("Delete Chapter", role: .destructive) {
                        pendingDelete = true
                    }
                    .accessibilityLabel("Delete Chapter")
                    .accessibilityHint("Delete this chapter and all its scenes")
                }
            }
        }
        .formStyle(.grouped)
        .padding()
        .sheet(isPresented: $pendingDelete) {
            ConfirmDialog(
                title: "Delete Chapter",
                message: "Delete \"\(chapter.title)\" and all of its scenes? This cannot be undone.",
                confirmLabel: "Delete"
            ) {
                if appState.selectedChapterID == chapter.id {
                    appState.selectedChapterID = nil
                    appState.selectedSceneID = nil
                }
                ChapterService.deleteChapter(chapter, in: context)
            }
        }
    }
}
