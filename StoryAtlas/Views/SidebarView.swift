import SwiftUI
import SwiftData

struct SidebarView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.modelContext) private var context
    @Query(sort: \Project.title) private var projects: [Project]

    @State private var pendingDelete: Project?

    var body: some View {
        List {
            Section("Sections") {
                ForEach(SidebarSection.allCases) { section in
                    SidebarSectionRow(section: section)
                }
            }
            Section("Projects") {
                ForEach(projects) { project in
                    SidebarProjectRow(project: project, isSelected: isSelected(project)) {
                        selectProject(project)
                    } onDelete: {
                        pendingDelete = project
                    }
                }
                SidebarNewProjectRow(action: createProject)
            }
        }
        .listStyle(.sidebar)
        .navigationTitle("StoryAtlas")
        .safeAreaInset(edge: .bottom) {
            Text("\(projects.count) project\(projects.count == 1 ? "" : "s")")
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity)
                .padding(8)
        }
        .confirmationDialog("Delete this project?", isPresented: Binding(get: { pendingDelete != nil }, set: { if !$0 { pendingDelete = nil } })) {
            Button("Delete Project", role: .destructive) {
                if let project = pendingDelete { deleteProject(project) }
                pendingDelete = nil
            }
            Button("Cancel", role: .cancel) { pendingDelete = nil }
        } message: {
            if let project = pendingDelete {
                Text("Deleting “\(project.title)” will permanently remove its chapters, scenes, characters, locations and research notes. This cannot be undone.")
            }
        }
    }

    private func isSelected(_ project: Project) -> Bool {
        appState.selectedProjectID == project.id && appState.section == .projects
    }

    private func selectProject(_ project: Project) {
        appState.switchSection(to: .projects)
        appState.selectProject(project)
    }

    private func createProject() {
        let project = ProjectService.createProject(in: context)
        appState.switchSection(to: .projects)
        appState.selectProject(project)
    }

    private func deleteProject(_ project: Project) {
        ProjectService.deleteProject(project, in: context)
        if appState.selectedProjectID == project.id {
            appState.selectProject(nil)
        }
    }
}


private func sidebarSectionColor(isSelected: Bool) -> Color {
    isSelected ? Color.accentColor : Color.primary
}

struct SidebarSectionRow: View {
    @Environment(AppState.self) private var appState
    let section: SidebarSection

    var body: some View {
        Label(section.title, systemImage: section.systemImage)
            .contentShape(Rectangle())
            .foregroundStyle(sidebarSectionColor(isSelected: appState.section == section))
            .accessibilityLabel(section.title)
            .accessibilityHint("Show the \(section.title) section")
            .accessibilityAddTraits(appState.section == section ? .isSelected : [])
            .onTapGesture { appState.switchSection(to: section) }
    }
}

private func rowForeground(isSelected: Bool) -> Color {
    isSelected ? Color.accentColor : Color.primary
}

struct SidebarProjectRow: View {
    let project: Project
    let isSelected: Bool
    let onSelect: () -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "book")
                .foregroundStyle(.secondary)
            Text(project.title)
                .lineLimit(1)
            Spacer()
            if isSelected {
                Image(systemName: "checkmark")
                            .foregroundStyle(Color.accentColor)
                    .font(.caption)
            }
        }
        .contentShape(Rectangle())
        .foregroundStyle(rowForeground(isSelected: isSelected))
        .accessibilityLabel(project.title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .onTapGesture { onSelect() }
        .contextMenu {
            Button("Delete Project", role: .destructive, action: onDelete)
        }
    }
}

struct SidebarNewProjectRow: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label("New Project", systemImage: "plus")
        }
        .accessibilityLabel("New Project")
        .accessibilityHint("Create a new writing project")
    }
}
