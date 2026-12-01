import SwiftUI
import SwiftData

struct DashboardView: View {
    @Environment(AppState.self) private var appState
    @Environment(Settings.self) private var settings
    let project: Project?

    private var allScenes: [Scene] {
        project?.chapters.flatMap { $0.scenes } ?? []
    }

    private var statusCounts: [SceneStatus: Int] {
        var counts: [SceneStatus: Int] = [:]
        for scene in allScenes {
            counts[scene.status, default: 0] += 1
        }
        return counts
    }

    private var maxStatusCount: Int {
        max(1, statusCounts.values.max() ?? 0)
    }

    var body: some View {
        Group {
            if let project {
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        Text(project.title)
                            .font(.largeTitle.bold())
                        Text(project.genre.isEmpty ? "No genre" : project.genre)
                            .foregroundStyle(.secondary)

                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 4), spacing: 12) {
                            StatCard(title: "Chapters", value: "\(project.sortedChapters.count)")
                            StatCard(title: "Scenes", value: "\(project.totalScenes)")
                            if settings.showWordCounts {
                                StatCard(title: "Words", value: "\(project.totalWords)")
                            }
                            StatCard(title: "Target", value: "\(project.targetWordCount)")
                        }

                        HStack(spacing: 12) {
                            if settings.showWordCounts {
                                StatCard(title: "Words Remaining", value: "\(max(0, project.targetWordCount - project.totalWords))")
                            }
                            StatCard(title: "Progress", value: "\(project.targetWordCount > 0 ? Int(Double(project.totalWords) / Double(project.targetWordCount) * 100) : 0)%")
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Scenes by Status")
                                .font(.headline)
                            ForEach(SceneStatus.allCases) { status in
                                let count = statusCounts[status] ?? 0
                                HStack(spacing: 8) {
                                    Text(status.rawValue)
                                        .frame(width: 80, alignment: .leading)
                                    GeometryReader { geo in
                                        let frac = Double(count) / Double(maxStatusCount)
                                        RoundedRectangle(cornerRadius: 4)
                                            .fill(Color.accentColor.opacity(0.75))
                                            .frame(width: max(4, geo.size.width * frac))
                                    }
                                    .frame(height: 16)
                                    Text("\(count)")
                                        .frame(width: 24, alignment: .trailing)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                        .padding()
                        .background(.quaternary, in: RoundedRectangle(cornerRadius: 10))

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Recently Modified Scenes")
                                .font(.headline)
                            let recent = allScenes.sorted { $0.updatedAt > $1.updatedAt }.prefix(5)
                            if recent.isEmpty {
                                Text("No scenes yet.")
                                    .foregroundStyle(.secondary)
                            } else {
                                ForEach(Array(recent), id: \.id) { scene in
                                    HStack {
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(scene.title)
                                                .font(.body)
                                                .lineLimit(1)
                                            Text(scene.chapter?.title ?? "")
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                        }
                                        Spacer()
                                        Text(scene.status.rawValue)
                                            .font(.caption2)
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background(.quaternary, in: Capsule())
                                        if settings.showWordCounts {
                                            Text("\(scene.wordCount) words")
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                                .frame(width: 80, alignment: .trailing)
                                        }
                                    }
                                    .padding(.vertical, 4)
                                    .contentShape(Rectangle())
                                    .onTapGesture {
                                        appState.section = .projects
                                        appState.selectScene(scene)
                                    }
                                }
                            }
                        }
                        .padding()
                        .background(.quaternary, in: RoundedRectangle(cornerRadius: 10))
                    }
                    .padding(24)
                }
            } else {
                EmptyStateView(systemImage: "chart.bar.doc.horizontal",
                               title: "No project selected",
                               message: "Select or create a project from the sidebar to view its dashboard.")
            }
        }
        .navigationTitle("Dashboard")
    }
}

private struct StatCard: View {
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.title2.bold())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.quaternary, in: RoundedRectangle(cornerRadius: 10))
    }
}
