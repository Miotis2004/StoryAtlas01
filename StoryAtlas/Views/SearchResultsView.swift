import SwiftUI
import SwiftData

struct SearchResultsView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.modelContext) private var context
    let project: Project

    private var results: [SearchResult] {
        SearchService.searchResults(for: project, searchQuery: appState.searchQuery)
    }

    private var scenes: [SearchResult] { results.filter { $0.kind == .scene } }
    private var characters: [SearchResult] { results.filter { $0.kind == .character } }
    private var locations: [SearchResult] { results.filter { $0.kind == .location } }
    private var notes: [SearchResult] { results.filter { $0.kind == .researchNote } }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("\(results.count) result\(results.count == 1 ? "" : "s") for “\(appState.searchQuery)”")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Button("Clear Search") {
                    appState.searchQuery = ""
                    appState.isSearchMode = false
                }
                .buttonStyle(.borderless)
            }
            .padding(8)
            .background(.bar)

            if results.isEmpty {
                EmptyStateView(systemImage: "magnifyingglass",
                               title: "No matches",
                               message: "No scenes, characters, locations or notes match “\(appState.searchQuery)”.")
            } else {
                List {
                    if !scenes.isEmpty {
                        Section("Scenes") {
                            ForEach(scenes) { result in
                                resultRow(result, systemImage: "doc.text") {
                                    select(result)
                                }
                            }
                        }
                    }
                    if !characters.isEmpty {
                        Section("Characters") {
                            ForEach(characters) { result in
                                resultRow(result, systemImage: "person.2") {
                                    select(result)
                                }
                            }
                        }
                    }
                    if !locations.isEmpty {
                        Section("Locations") {
                            ForEach(locations) { result in
                                resultRow(result, systemImage: "map") {
                                    select(result)
                                }
                            }
                        }
                    }
                    if !notes.isEmpty {
                        Section("Research Notes") {
                            ForEach(notes) { result in
                                resultRow(result, systemImage: "note.text") {
                                    select(result)
                                }
                            }
                        }
                    }
                }
                .listStyle(.plain)
            }
        }
    }

    private func resultRow(_ result: SearchResult, systemImage: String, action: @escaping () -> Void) -> some View {
        HStack(spacing: 10) {
            Image(systemName: systemImage)
                .foregroundStyle(.secondary)
                .frame(width: 20)
            VStack(alignment: .leading, spacing: 2) {
                Text(result.title)
                    .font(.headline)
                    .lineLimit(1)
                Text(result.subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer()
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: action)
    }

    private func select(_ result: SearchResult) {
        appState.searchQuery = ""
        appState.isSearchMode = false
        appState.section = .projects
        appState.resetSelection()
        switch result.kind {
        case .scene:
            appState.selectScene(result.scene)
            appState.section = .projects
        case .character:
            appState.section = .characters
            appState.selectCharacter(result.character?.id)
        case .location:
            appState.section = .locations
            appState.selectLocation(result.location?.id)
        case .researchNote:
            appState.section = .researchNotes
            appState.selectResearchNote(result.researchNote?.id)
        }
    }
}
