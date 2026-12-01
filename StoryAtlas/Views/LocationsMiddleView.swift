import SwiftUI
import SwiftData

struct LocationsMiddleView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.modelContext) private var context
    let project: Project

    @State private var pendingDelete: Location?

    var body: some View {
        VStack(spacing: 0) {
            if project.locations.isEmpty {
                EmptyStateView(systemImage: "mappin.and.ellipse",
                               title: "No locations yet",
                               message: "Create your first location to anchor scenes in place.")
            } else {
                List(selection: locationSelection) {
                    ForEach(project.locations) { location in
                        HStack(spacing: 8) {
                            Image(systemName: "mappin.and.ellipse")
                                .foregroundStyle(.secondary)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(location.name)
                                    .font(.headline)
                                    .lineLimit(1)
                                if !location.category.isEmpty {
                                    Text(location.category)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(1)
                                }
                            }
                            Spacer()
                        }
                        .tag(location.id)
                    }
                }
                .listStyle(.plain)
                .accessibilityLabel("Locations")
                .accessibilityHint("List of locations in the selected project")
                .contextMenu(forSelectionType: UUID.self) { ids in
                    if let id = ids.first, let location = project.locations.first(where: { $0.id == id }) {
                        Button("Delete", role: .destructive) { pendingDelete = location }
                    }
                }
            }

            HStack {
                Button {
                    let location = LocationService.createLocation(in: project, in: context)
                    appState.selectLocation(location.id)
                } label: {
                    Label("New Location", systemImage: "plus")
                }
                .accessibilityLabel("New Location")
                .accessibilityHint("Create a new location in this project")
                Spacer()
                Text("\(project.locations.count) location\(project.locations.count == 1 ? "" : "s")")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(8)
            .background(.bar)
        }
        .sheet(item: $pendingDelete) { location in
            ConfirmDialog(
                title: "Delete Location",
                message: "Delete \"\(location.name)\"? Scenes using it will have their location cleared.",
                confirmLabel: "Delete"
            ) {
                deleteLocation(location)
            }
        }
    }

    private var locationSelection: Binding<UUID?> {
        Binding(
            get: { appState.selectedLocationID },
            set: { appState.selectLocation($0) }
        )
    }

    private func deleteLocation(_ location: Location) {
        if appState.selectedLocationID == location.id {
            appState.selectLocation(nil)
        }
        LocationService.deleteLocation(location, in: context)
    }
}
