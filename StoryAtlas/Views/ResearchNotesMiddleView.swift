import SwiftUI
import SwiftData

struct ResearchNotesMiddleView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.modelContext) private var context
    let project: Project

    @State private var pendingDelete: ResearchNote?

    private var filterText: Binding<String> {
        Binding(
            get: { appState.searchQuery },
            set: { appState.searchQuery = $0 }
        )
    }

    private var allTags: [String] { ResearchNoteService.allTags(project) }

    private var filteredNotes: [ResearchNote] {
        let searched = ResearchNoteService.search(project, query: appState.searchQuery)
        return ResearchNoteService.filterByTag(searched, tag: appState.researchNoteTagFilter)
    }

    var body: some View {
        VStack(spacing: 0) {
            TextField("Search titles and content", text: filterText)
                .textFieldStyle(.roundedBorder)
                .padding(8)
                .accessibilityLabel("Search research notes")
                .accessibilityHint("Search note titles and content")
            if !allTags.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        TagChip(label: "All", isActive: appState.researchNoteTagFilter == nil) {
                            appState.researchNoteTagFilter = nil
                        }
                        .accessibilityLabel("Filter: All tags")
                        .accessibilityHint("Show all notes regardless of tag")
                        ForEach(allTags, id: \.self) { tag in
                            TagChip(label: tag, isActive: appState.researchNoteTagFilter == tag) {
                                appState.researchNoteTagFilter = (appState.researchNoteTagFilter == tag) ? nil : tag
                            }
                            .accessibilityLabel("Filter by tag: \(tag)")
                            .accessibilityHint("Show only notes tagged \(tag)")
                        }
                    }
                    .padding(.horizontal, 8)
                }
                .padding(.bottom, 4)
            }
            if filteredNotes.isEmpty {
                EmptyStateView(systemImage: "note.text",
                               title: allTags.isEmpty && appState.searchQuery.isEmpty ? "No notes yet" : "No matches",
                               message: allTags.isEmpty && appState.searchQuery.isEmpty
                                   ? "Create your first research note to capture ideas and references."
                                   : "No notes match the current search or tag filter.")
            } else {
                List(selection: noteSelection) {
                    ForEach(filteredNotes) { note in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(note.title)
                                .font(.headline)
                                .lineLimit(1)
                            if !note.tags.isEmpty {
                                HStack(spacing: 4) {
                                    ForEach(note.tags, id: \.self) { tag in
                                        Text(tag)
                                            .font(.caption2)
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background(.quaternary, in: Capsule())
                                    }
                                }
                            }
                        }
                        .tag(note.id)
                    }
                }
                .listStyle(.plain)
                .accessibilityLabel("Research notes")
                .accessibilityHint("List of research notes in the selected project")
                .contextMenu(forSelectionType: UUID.self) { ids in
                    if let id = ids.first, let note = project.researchNotes.first(where: { $0.id == id }) {
                        Button("Delete", role: .destructive) { pendingDelete = note }
                    }
                }
            }

            HStack {
                Button {
                    let note = ResearchNoteService.createNote(in: project, in: context)
                    appState.selectResearchNote(note.id)
                } label: {
                    Label("New Note", systemImage: "plus")
                }
                .accessibilityLabel("New Note")
                .accessibilityHint("Create a new research note in this project")
                Spacer()
                Text("\(filteredNotes.count) of \(project.researchNotes.count)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(8)
            .background(.bar)
        }
        .sheet(item: $pendingDelete) { note in
            ConfirmDialog(
                title: "Delete Note",
                message: "Delete \"\(note.title)\"? This cannot be undone.",
                confirmLabel: "Delete"
            ) {
                deleteNote(note)
            }
        }
    }

    private var noteSelection: Binding<UUID?> {
        Binding(
            get: { appState.selectedResearchNoteID },
            set: { appState.selectResearchNote($0) }
        )
    }

    private func deleteNote(_ note: ResearchNote) {
        if appState.selectedResearchNoteID == note.id {
            appState.selectResearchNote(nil)
        }
        ResearchNoteService.deleteNote(note, in: context)
    }
}

private struct TagChip: View {
    let label: String
    let isActive: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.caption)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(isActive ? Color.accentColor : Color.gray.opacity(0.2), in: Capsule())
                .foregroundStyle(isActive ? Color.white : Color.primary)
        }
        .buttonStyle(.plain)
    }
}
