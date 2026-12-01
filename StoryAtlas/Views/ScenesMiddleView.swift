import SwiftUI
import SwiftData

struct ScenesMiddleView: View {
    @Environment(AppState.self) private var appState
    @Environment(Settings.self) private var settings
    @Environment(\.modelContext) private var context
    let project: Project
    let chapter: Chapter

    @State private var pendingDelete: Scene?
    @State private var editingSceneID: UUID?
    @State private var editingTitle = ""

    private var effectiveChapter: Chapter {
        if let id = appState.sceneChapterFilterID,
           let ch = project.chapters.first(where: { $0.id == id }) {
            return ch
        }
        return chapter
    }

    private var sorted: [Scene] {
        effectiveChapter.sortedScenes.filter { scene in
            if let status = appState.sceneStatusFilter, scene.status != status { return false }
            return true
        }
    }

    private var effectiveChapterTitle: String {
        appState.sceneChapterFilterID != nil ? effectiveChapter.title : chapter.title
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(effectiveChapterTitle)
                    .font(.headline)
                    .lineLimit(1)
                Spacer()
                Button {
                    appState.sceneChapterFilterID = nil
                    appState.selectedChapterID = nil
                    appState.selectedSceneID = nil
                } label: {
                    Image(systemName: "chevron.left")
                }
                .buttonStyle(.borderless)
                .help("Back to chapters")
                .accessibilityLabel("Back to chapters")
                .accessibilityHint("Return to the chapter list")
            }
            .padding(8)
            .background(.bar)

            filterRow

            if sorted.isEmpty {
                EmptyStateView(systemImage: "list.bullet",
                               title: appState.sceneStatusFilter != nil ? "No scenes match the filter" : "No scenes yet",
                               message: appState.sceneStatusFilter != nil
                                   ? "Try a different status filter or clear it to see all scenes."
                                   : "Create a new scene to start writing this chapter.")
            } else {
                List(selection: sceneSelection) {
                    ForEach(Array(sorted.enumerated()), id: \.element.id) { index, scene in
                        SceneRow(
                            scene: scene,
                            number: index + 1,
                            isEditing: editingSceneID == scene.id,
                            editingTitle: $editingTitle,
                            onCommit: { commitRename(scene) },
                            onCancel: { editingSceneID = nil },
                            onStartRename: {
                                editingTitle = scene.title
                                editingSceneID = scene.id
                            },
                            onMoveUp: { SceneService.moveScene(scene, by: -1, in: context) },
                            onMoveDown: { SceneService.moveScene(scene, by: 1, in: context) },
                            onDuplicate: { duplicateScene(scene) },
                            onDelete: { pendingDelete = scene },
                            onMoveTo: { target in SceneService.moveScene(scene, to: target, in: context) },
                            chapters: project.sortedChapters
                        )
                        .tag(scene.id)
                    }
                }
                .listStyle(.plain)
                .accessibilityLabel("Scenes in this chapter")
                .accessibilityHint("List of scenes in the selected chapter")
            }

            HStack {
                Button {
                    let scene = SceneService.createScene(in: effectiveChapter, in: context, defaultStatus: settings.defaultSceneStatus)
                    appState.selectedChapterID = effectiveChapter.id
                    appState.selectedSceneID = scene.id
                } label: {
                    Label("New Scene", systemImage: "plus")
                }
                .accessibilityLabel("New Scene")
                .accessibilityHint("Create a new scene in this chapter")
                Spacer()
                if settings.showWordCounts {
                    Text("\(sorted.count) scene\(sorted.count == 1 ? "" : "s") · \(effectiveChapter.wordCount) words")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    Text("\(sorted.count) scene\(sorted.count == 1 ? "" : "s")")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(8)
            .background(.bar)
        }
        .sheet(item: $pendingDelete) { scene in
            ConfirmDialog(
                title: "Delete Scene",
                message: "Delete \"\(scene.title)\"? This cannot be undone.",
                confirmLabel: "Delete"
            ) {
                deleteScene(scene)
            }
        }
    }

    private var filterRow: some View {
        HStack(spacing: 8) {
            Picker("Status", selection: statusFilterBinding) {
                Text("All statuses").tag(SceneStatus?.none)
                ForEach(SceneStatus.allCases) { status in
                    Text(status.rawValue).tag(SceneStatus?.some(status))
                }
            }
            .labelsHidden()
            .frame(maxWidth: 130)
            .accessibilityLabel("Filter scenes by status")
            Picker("Chapter", selection: chapterFilterBinding) {
                Text("All chapters").tag(UUID?.none)
                ForEach(project.sortedChapters) { ch in
                    Text(ch.title).tag(UUID?.some(ch.id))
                }
            }
            .labelsHidden()
            .frame(maxWidth: 180)
            .accessibilityLabel("Filter scenes by chapter")
            Spacer()
        }
        .padding(8)
        .background(.bar)
    }

    private var statusFilterBinding: Binding<SceneStatus?> {
        Binding(
            get: { appState.sceneStatusFilter },
            set: { appState.sceneStatusFilter = $0 }
        )
    }

    private var chapterFilterBinding: Binding<UUID?> {
        Binding(
            get: { appState.sceneChapterFilterID },
            set: { appState.sceneChapterFilterID = $0 }
        )
    }

    private var sceneSelection: Binding<UUID?> {
        Binding(
            get: { appState.selectedSceneID },
            set: { newID in
                appState.selectedSceneID = newID
                if newID != nil {
                    appState.selectedChapterID = effectiveChapter.id
                }
            }
        )
    }

    private func commitRename(_ scene: Scene) {
        let title = editingTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        if !title.isEmpty && title != scene.title {
            SceneService.renameScene(scene, to: title, in: context)
        }
        editingSceneID = nil
    }

    private func duplicateScene(_ scene: Scene) {
        if let new = SceneService.duplicateScene(scene, in: context) {
            appState.selectedSceneID = new.id
        }
    }

    private func deleteScene(_ scene: Scene) {
        if appState.selectedSceneID == scene.id {
            appState.selectedSceneID = nil
        }
        SceneService.deleteScene(scene, in: context)
    }
}

private struct SceneRow: View {
    @Environment(Settings.self) private var settings
    let scene: Scene
    let number: Int
    let isEditing: Bool
    @Binding var editingTitle: String
    let onCommit: () -> Void
    let onCancel: () -> Void
    let onStartRename: () -> Void
    let onMoveUp: () -> Void
    let onMoveDown: () -> Void
    let onDuplicate: () -> Void
    let onDelete: () -> Void
    let onMoveTo: (Chapter) -> Void
    let chapters: [Chapter]

    var body: some View {
        HStack(spacing: 8) {
            Text("\(number).")
                .font(.callout.monospacedDigit())
                .foregroundStyle(.secondary)
                .frame(width: 28, alignment: .trailing)

            if isEditing {
                TextField("Scene title", text: $editingTitle, onCommit: onCommit)
                    .textFieldStyle(.roundedBorder)
                    .onExitCommand { onCancel() }
            } else {
                VStack(alignment: .leading, spacing: 2) {
                    Text(scene.title)
                        .font(.headline)
                        .lineLimit(1)
                    HStack(spacing: 6) {
                        Text(scene.status.rawValue)
                            .font(.caption2)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(.quaternary, in: Capsule())
                        if settings.showWordCounts {
                            Text("\(scene.wordCount) words")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                Spacer()
                Button(action: onMoveUp) {
                    Image(systemName: "chevron.up")
                }
                .buttonStyle(.borderless)
                .help("Move up")
                .accessibilityLabel("Move scene up")
                .accessibilityHint("Move this scene earlier in the chapter")
                Button(action: onMoveDown) {
                    Image(systemName: "chevron.down")
                }
                .buttonStyle(.borderless)
                .help("Move down")
                .accessibilityLabel("Move scene down")
                .accessibilityHint("Move this scene later in the chapter")
            }
        }
        .padding(.vertical, 4)
        .contextMenu {
            Button("Rename", action: onStartRename)
            Button("Duplicate", action: onDuplicate)
            Button("Move Up", action: onMoveUp)
            Button("Move Down", action: onMoveDown)
            Menu("Move to Chapter") {
                ForEach(chapters) { target in
                    Button(target.title) { onMoveTo(target) }
                }
            }
            Divider()
            Button("Delete", role: .destructive, action: onDelete)
        }
    }
}
