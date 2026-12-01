import SwiftUI
import SwiftData

struct SceneEditorView: View {
    @Environment(AppState.self) private var appState
    @Environment(Settings.self) private var settings
    @Environment(\.modelContext) private var context
    let scene: Scene

    private func binding(get: @escaping () -> String, set: @escaping (String) -> Void) -> Binding<String> {
        Binding(get: get, set: set)
    }

    var body: some View {
        Form {
            Section("Scene") {
                TextField("Title", text: Binding(
                    get: { scene.title },
                    set: { scene.title = $0; scene.updatedAt = Date(); try? context.save() }
                ))
                Picker("Status", selection: Binding(
                    get: { scene.status },
                    set: { scene.status = $0; scene.updatedAt = Date(); try? context.save() }
                )) {
                    ForEach(SceneStatus.allCases, id: \.self) { status in
                        Text(status.rawValue).tag(status)
                    }
                }
                if settings.showWordCounts {
                    LabeledContent("Words", value: "\(scene.wordCount)")
                }
            }
            Section("Synopsis") {
                TextField("Synopsis (optional)", text: Binding(
                    get: { scene.synopsis },
                    set: { scene.synopsis = $0; scene.updatedAt = Date(); try? context.save() }
                ), axis: .vertical)
                    .lineLimit(2...4)
            }
            Section("Manuscript") {
                TextEditor(text: Binding(
                    get: { scene.content },
                    set: { scene.content = $0; scene.updatedAt = Date(); try? context.save() }
                ))
                .font(.system(size: CGFloat(settings.manuscriptFontSize)))
                .accessibilityLabel("Manuscript")
                .accessibilityHint("The scene manuscript body; edits save automatically")
                .frame(minHeight: 240)
            }
            Section("Characters") {
                if let project = scene.chapter?.project, !project.characters.isEmpty {
                    ForEach(project.characters) { character in
                        Toggle(character.name, isOn: Binding(
                            get: { scene.characters.contains(where: { $0.id == character.id }) },
                            set: { isOn in
                                if isOn {
                                    CharacterService.assignCharacter(character, to: scene, in: context)
                                } else {
                                    CharacterService.removeCharacter(character, from: scene, in: context)
                                }
                            }
                        ))
                        .toggleStyle(.checkbox)
                        if !character.role.isEmpty {
                            Text(character.role)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                } else {
                    Text("No characters in this project yet")
                        .foregroundStyle(.secondary)
                }
            }
            Section("Location") {
                if let project = scene.chapter?.project {
                    Picker("Location", selection: Binding(
                        get: { scene.location?.id },
                        set: { id in
                            if let id, let location = project.locations.first(where: { $0.id == id }) {
                                scene.location = location
                            } else {
                                scene.location = nil
                            }
                            scene.updatedAt = Date()
                            try? context.save()
                        }
                    )) {
                        Text("None").tag(UUID?.none)
                        ForEach(project.locations) { location in
                            Text(location.name).tag(Optional(location.id))
                        }
                    }
                    .pickerStyle(.menu)
                    if let location = scene.location, !location.category.isEmpty {
                        Text(location.category)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                } else {
                    Text("No location assigned")
                        .foregroundStyle(.secondary)
                }
            }
            Section("Metadata") {
                LabeledContent("Created", value: scene.createdAt.formatted(date: .abbreviated, time: .shortened))
                LabeledContent("Modified", value: scene.updatedAt.formatted(date: .abbreviated, time: .shortened))
            }
        }
        .formStyle(.grouped)
        .padding()
    }
}
