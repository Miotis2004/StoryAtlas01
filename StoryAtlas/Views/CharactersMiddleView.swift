import SwiftUI
import SwiftData

struct CharactersMiddleView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.modelContext) private var context
    let project: Project

    @State private var pendingDelete: CharacterRecord?
    @State private var filter = ""

    private var filtered: [CharacterRecord] {
        CharacterService.search(project, query: filter)
    }

    var body: some View {
        VStack(spacing: 0) {
            TextField("Filter by name or role", text: $filter)
                .textFieldStyle(.roundedBorder)
                .padding(8)
                .accessibilityLabel("Filter characters")
                .accessibilityHint("Filter the character list by name or role")
            if filtered.isEmpty {
                EmptyStateView(systemImage: "person.crop.circle",
                               title: filter.isEmpty ? "No characters yet" : "No matches",
                               message: filter.isEmpty
                                   ? "Create your first character to build your cast."
                                   : "No characters match \"\(filter)\".")
            } else {
                List(selection: characterSelection) {
                ForEach(filtered) { character in
                    HStack(spacing: 8) {
                        Image(systemName: "person.circle")
                            .foregroundStyle(.secondary)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(character.name)
                                .font(.headline)
                                .lineLimit(1)
                            if !character.role.isEmpty {
                                Text(character.role)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                            }
                        }
                        Spacer()
                    }
                    .tag(character.id)
                }
                }
                .listStyle(.plain)
                .accessibilityLabel("Characters")
                .accessibilityHint("List of characters in the selected project")
                .contextMenu(forSelectionType: UUID.self) { ids in
                    if let id = ids.first, let character = project.characters.first(where: { $0.id == id }) {
                        Button("Delete", role: .destructive) { pendingDelete = character }
                    }
                }
            }

            HStack {
                Button {
                    let character = CharacterService.createCharacter(in: project, in: context)
                    appState.selectCharacter(character.id)
                } label: {
                    Label("New Character", systemImage: "plus")
                }
                .accessibilityLabel("New Character")
                .accessibilityHint("Create a new character in this project")
                Spacer()
                Text("\(filtered.count) of \(project.characters.count)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(8)
            .background(.bar)
        }
        .sheet(item: $pendingDelete) { character in
            ConfirmDialog(
                title: "Delete Character",
                message: "Delete \"\(character.name)\"? It will be removed from any scenes but scenes will remain.",
                confirmLabel: "Delete"
            ) {
                deleteCharacter(character)
            }
        }
    }

    private var characterSelection: Binding<UUID?> {
        Binding(
            get: { appState.selectedCharacterID },
            set: { appState.selectCharacter($0) }
        )
    }

    private func deleteCharacter(_ character: CharacterRecord) {
        if appState.selectedCharacterID == character.id {
            appState.selectCharacter(nil)
        }
        CharacterService.deleteCharacter(character, in: context)
    }
}
