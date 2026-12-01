import SwiftUI
import SwiftData

struct LocationEditorView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.modelContext) private var context
    let location: Location

    @State private var name = ""
    @State private var category = ""
    @State private var summary = ""
    @State private var atmosphereNotes = ""

    var body: some View {
        Form {
            Section("Location") {
                TextField("Name", text: $name)
                TextField("Category", text: $category)
                TextEditor(text: $summary)
                    .frame(minHeight: 100)
            }
            Section("Atmosphere & Setting") {
                TextEditor(text: $atmosphereNotes)
                    .frame(minHeight: 140)
            }
        }
        .formStyle(.grouped)
        .padding()
        .onAppear { load() }
        .onChange(of: location.id) { _, _ in load() }
        .onChange(of: name) { _, _ in save() }
        .onChange(of: category) { _, _ in save() }
        .onChange(of: summary) { _, _ in save() }
        .onChange(of: atmosphereNotes) { _, _ in save() }
    }

    private func load() {
        name = location.name
        category = location.category
        summary = location.summary
        atmosphereNotes = location.atmosphereNotes
    }

    private func save() {
        LocationService.updateLocation(location, name: name, category: category,
                                       summary: summary, atmosphereNotes: atmosphereNotes,
                                       in: context)
    }
}
