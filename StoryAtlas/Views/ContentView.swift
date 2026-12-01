import SwiftUI
import SwiftData

struct ContentView: View {
    let container: ModelContainer
    let appState: AppState
    let settings: Settings
    @Binding var showAbout: Bool

    var body: some View {
        NavigationSplitView {
            SidebarView()
        } content: {
            MiddleColumnView()
        } detail: {
            DetailView()
        }
        .frame(minWidth: 980, minHeight: 640)
        .modelContainer(container)
        .environment(appState)
        .environment(settings)
        .preferredColorScheme(settings.appearance.colorScheme)
        .alert(appState.errorTitle, isPresented: Binding(
            get: { appState.errorMessage != nil },
            set: { if !$0 { appState.errorMessage = nil } }
        )) {
            Button("OK") { appState.errorMessage = nil }
        } message: {
            Text(appState.errorMessage ?? "")
        }
        .sheet(isPresented: $showAbout) {
            AboutView()
        }
    }
}

struct AboutView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "books.vertical")
                .font(.system(size: 56))
                .foregroundStyle(.tint)
            Text("StoryAtlas")
                .font(.largeTitle.bold())
            Text("Version 1.0")
                .foregroundStyle(.secondary)
            Text("A native macOS writing studio for novels, short stories and long-form projects.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .frame(maxWidth: 340)
            Button("Done") { dismiss() }
                .keyboardShortcut(.defaultAction)
        }
        .padding(32)
        .frame(minWidth: 380, minHeight: 280)
    }
}
