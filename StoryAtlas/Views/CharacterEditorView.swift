import SwiftUI
import SwiftData

struct CharacterEditorView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.modelContext) private var context
    let character: CharacterRecord

    @State private var name = ""
    @State private var role = ""
    @State private var summary = ""
    @State private var background = ""
    @State private var motivations = ""
    @State private var notes = ""

    var body: some View {
        Form {
            Section("Character") {
                TextField("Name", text: $name)
                TextField("Role", text: $role)
                TextEditor(text: $summary)
                    .frame(minHeight: 80)
            }
            Section("Background") {
                TextEditor(text: $background)
                    .frame(minHeight: 120)
            }
            Section("Motivations") {
                TextEditor(text: $motivations)
                    .frame(minHeight: 80)
            }
            Section("Notes") {
                TextEditor(text: $notes)
                    .frame(minHeight: 80)
            }
        }
        .formStyle(.grouped)
        .padding()
        .onAppear { load() }
        .onChange(of: character.id) { _, _ in load() }
        .onChange(of: name) { _, _ in save() }
        .onChange(of: role) { _, _ in save() }
        .onChange(of: summary) { _, _ in save() }
        .onChange(of: background) { _, _ in save() }
        .onChange(of: motivations) { _, _ in save() }
        .onChange(of: notes) { _, _ in save() }
    }

    private func load() {
        name = character.name
        role = character.role
        summary = character.summary
        background = character.background
        motivations = character.motivations
        notes = character.notes
    }

    private func save() {
        CharacterService.updateCharacter(character, name: name, role: role, summary: summary,
                                         background: background, motivations: motivations,
                                         notes: notes, in: context)
    }
}
