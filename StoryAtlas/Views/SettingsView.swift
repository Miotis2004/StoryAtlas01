import SwiftUI

struct SettingsView: View {
    @Environment(Settings.self) private var settings
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Form {
            Section("Appearance") {
                Picker("Theme", selection: Binding(
                    get: { settings.appearance },
                    set: { settings.appearance = $0 }
                )) {
                    ForEach(Settings.Appearance.allCases) { appearance in
                        Text(appearance.title).tag(appearance)
                    }
                }
                .pickerStyle(.segmented)
            }

            Section("Manuscript") {
                Stepper("Font Size: \(settings.manuscriptFontSize) pt",
                        value: Binding(
                            get: { settings.manuscriptFontSize },
                            set: { settings.manuscriptFontSize = $0 }
                        ),
                        in: 12...24)
                Toggle("Show Word Counts", isOn: Binding(
                    get: { settings.showWordCounts },
                    set: { settings.showWordCounts = $0 }
                ))
            }

            Section("New Scenes") {
                Picker("Default Status", selection: Binding(
                    get: { settings.defaultSceneStatus },
                    set: { settings.defaultSceneStatus = $0 }
                )) {
                    ForEach(SceneStatus.allCases) { status in
                        Text(status.rawValue).tag(status)
                    }
                }
                .pickerStyle(.menu)
            }
        }
        .formStyle(.grouped)
        .padding()
        .frame(minWidth: 440, minHeight: 320)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Done") { dismiss() }
                    .keyboardShortcut(.defaultAction)
            }
        }
    }
}
