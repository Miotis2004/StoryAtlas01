import Foundation
import AppKit
import SwiftData

@MainActor
enum FileOperations {

    /// Export a project as a versioned JSON archive via a native Save panel.
    /// Returns the file URL written, or nil if the user cancelled.
    static func exportJSON(project: Project, appState: AppState) -> URL? {
        let data: Data
        do {
            data = try JSONExportService.export(project: project)
        } catch {
            appState.errorTitle = "JSON Export Failed"
            appState.errorMessage = "Could not build the archive: \(error.localizedDescription)"
            return nil
        }

        let panel = NSSavePanel()
        panel.title = "Export Project"
        panel.nameFieldStringValue = "\(project.title).storyatlas.json"
        panel.allowedContentTypes = [.json]
        panel.canCreateDirectories = true
        panel.isExtensionHidden = false

        guard panel.runModal() == .OK, let url = panel.url else { return nil }

        do {
            try data.write(to: url, options: .atomic)
            return url
        } catch {
            appState.errorTitle = "JSON Export Failed"
            appState.errorMessage = "Could not write the exported file: \(error.localizedDescription)"
            return nil
        }
    }

    /// Export the manuscript as a Markdown document via a native Save panel.
    static func exportMarkdown(project: Project, appState: AppState) -> URL? {
        let markdown = MarkdownExportService.export(project: project)

        let panel = NSSavePanel()
        panel.title = "Export Manuscript"
        panel.nameFieldStringValue = "\(project.title).md"
        panel.allowedContentTypes = [.plainText]
        panel.canCreateDirectories = true
        panel.isExtensionHidden = false

        guard panel.runModal() == .OK, let url = panel.url else { return nil }

        do {
            try markdown.write(to: url, atomically: true, encoding: .utf8)
            return url
        } catch {
            appState.errorTitle = "Markdown Export Failed"
            appState.errorMessage = "Could not write the exported file: \(error.localizedDescription)"
            return nil
        }
    }

    /// Import a project archive via a native Open panel.
    /// Returns the imported Project, or nil if the user cancelled or the import failed.
    static func importProject(context: ModelContext, appState: AppState) -> Project? {
        let panel = NSOpenPanel()
        panel.title = "Import Project"
        panel.allowedContentTypes = [.json]
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false

        guard panel.runModal() == .OK, let url = panel.url else { return nil }

        do {
            let data = try Data(contentsOf: url)
            let archive = try JSONImportService.validateAndParse(data: data)
            let project = try JSONImportService.importProject(archive: archive, into: context)
            try context.save()
            return project
        } catch let error as ProjectArchiveError {
            appState.errorTitle = "Import Failed"
            appState.errorMessage = error.errorDescription ?? "The archive could not be imported."
            return nil
        } catch {
            appState.errorTitle = "Import Failed"
            appState.errorMessage = "Could not read the archive: \(error.localizedDescription)"
            return nil
        }
    }
}
