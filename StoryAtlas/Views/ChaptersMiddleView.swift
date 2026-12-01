import SwiftUI
import SwiftData

struct ChaptersMiddleView: View {
    @Environment(AppState.self) private var appState
    @Environment(Settings.self) private var settings
    @Environment(\.modelContext) private var context
    let project: Project

    @State private var pendingDelete: Chapter?
    @State private var editingChapterID: UUID?
    @State private var editingTitle = ""

    private var sorted: [Chapter] { project.sortedChapters }

    var body: some View {
        VStack(spacing: 0) {
            if sorted.isEmpty {
                EmptyStateView(systemImage: "list.bullet",
                               title: "No chapters yet",
                               message: "Create your first chapter to start outlining the project.")
            } else {
                List(selection: chapterSelection) {
                    ForEach(Array(sorted.enumerated()), id: \.element.id) { index, chapter in
                        ChapterRow(
                            chapter: chapter,
                            number: index + 1,
                            isEditing: editingChapterID == chapter.id,
                            editingTitle: $editingTitle,
                            onCommit: { commitRename(chapter) },
                            onCancel: { editingChapterID = nil },
                            onStartRename: {
                                editingTitle = chapter.title
                                editingChapterID = chapter.id
                            },
                            onMoveUp: { ChapterService.moveChapter(chapter, by: -1, in: context) },
                            onMoveDown: { ChapterService.moveChapter(chapter, by: 1, in: context) },
                            onDuplicate: { duplicateChapter(chapter) },
                            onDelete: { pendingDelete = chapter }
                        )
                        .tag(chapter.id)
                    }
                }
                .listStyle(.plain)
                .accessibilityLabel("Chapters")
                .accessibilityHint("List of chapters in the selected project")
            }

            HStack {
                Button {
                    let chapter = ChapterService.createChapter(in: project, in: context)
                    appState.selectedChapterID = chapter.id
                    appState.selectedSceneID = nil
                } label: {
                    Label("New Chapter", systemImage: "plus")
                }
                .accessibilityLabel("New Chapter")
                .accessibilityHint("Create a new chapter in this project")
                Spacer()
                if settings.showWordCounts {
                    Text("\(sorted.count) chapter\(sorted.count == 1 ? "" : "s") · \(project.totalWords) words")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    Text("\(sorted.count) chapter\(sorted.count == 1 ? "" : "s")")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(8)
            .background(.bar)
        }
        .sheet(item: $pendingDelete) { chapter in
            ConfirmDialog(
                title: "Delete Chapter",
                message: "Delete \"\(chapter.title)\" and all of its scenes? This cannot be undone.",
                confirmLabel: "Delete"
            ) {
                deleteChapter(chapter)
            }
        }
    }

    private var chapterSelection: Binding<UUID?> {
        Binding(
            get: { appState.selectedChapterID },
            set: { newID in
                appState.selectedChapterID = newID
                appState.selectedSceneID = nil
            }
        )
    }

    private func commitRename(_ chapter: Chapter) {
        let title = editingTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        if !title.isEmpty && title != chapter.title {
            ChapterService.renameChapter(chapter, to: title, in: context)
        }
        editingChapterID = nil
    }

    private func duplicateChapter(_ chapter: Chapter) {
        if let new = ChapterService.duplicateChapter(chapter, in: context) {
            appState.selectedChapterID = new.id
            appState.selectedSceneID = nil
        }
    }

    private func deleteChapter(_ chapter: Chapter) {
        if appState.selectedChapterID == chapter.id {
            appState.selectedChapterID = nil
            appState.selectedSceneID = nil
        }
        ChapterService.deleteChapter(chapter, in: context)
    }
}

private struct ChapterRow: View {
    @Environment(Settings.self) private var settings
    let chapter: Chapter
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

    var body: some View {
        HStack(spacing: 8) {
            Text("\(number).")
                .font(.callout.monospacedDigit())
                .foregroundStyle(.secondary)
                .frame(width: 28, alignment: .trailing)

            if isEditing {
                TextField("Chapter title", text: $editingTitle, onCommit: onCommit)
                    .textFieldStyle(.roundedBorder)
                    .onExitCommand { onCancel() }
            } else {
                VStack(alignment: .leading, spacing: 2) {
                    Text(chapter.title)
                        .font(.headline)
                        .lineLimit(1)
                    if settings.showWordCounts {
                        Text("\(chapter.sceneCount) scene\(chapter.sceneCount == 1 ? "" : "s") · \(chapter.wordCount) words")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    } else {
                        Text("\(chapter.sceneCount) scene\(chapter.sceneCount == 1 ? "" : "s")")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer()
                Button(action: onMoveUp) {
                    Image(systemName: "chevron.up")
                }
                .buttonStyle(.borderless)
                .help("Move up")
                .accessibilityLabel("Move chapter up")
                .accessibilityHint("Move this chapter earlier in the project")
                Button(action: onMoveDown) {
                    Image(systemName: "chevron.down")
                }
                .buttonStyle(.borderless)
                .help("Move down")
                .accessibilityLabel("Move chapter down")
                .accessibilityHint("Move this chapter later in the project")
            }
        }
        .padding(.vertical, 4)
        .contextMenu {
            Button("Rename", action: onStartRename)
            Button("Duplicate", action: onDuplicate)
            Button("Move Up", action: onMoveUp)
            Button("Move Down", action: onMoveDown)
            Divider()
            Button("Delete", role: .destructive, action: onDelete)
        }
    }
}
