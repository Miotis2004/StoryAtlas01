import SwiftUI
import SwiftData

struct ResearchNoteEditorView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.modelContext) private var context
    let note: ResearchNote

    @State private var title = ""
    @State private var bodyText = ""
    @State private var tags: [String] = []
    @State private var newTag = ""

    var body: some View {
        Form {
            Section("Note") {
                TextField("Title", text: $title)
                TextEditor(text: $bodyText)
                    .frame(minHeight: 180)
            }
            Section("Tags") {
                if tags.isEmpty {
                    Text("No tags")
                        .foregroundStyle(.secondary)
                } else {
                    FlowLayout(spacing: 6) {
                        ForEach(tags, id: \.self) { tag in
                            TagPill(tag: tag) {
                                ResearchNoteService.removeTag(tag, from: note, in: context)
                                tags = note.tags
                            }
                        }
                    }
                }
                HStack {
                    TextField("Add tag", text: $newTag)
                        .textFieldStyle(.roundedBorder)
                        .onSubmit { addTag() }
                    Button("Add") { addTag() }
                        .disabled(newTag.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        .accessibilityLabel("Add tag")
                        .accessibilityHint("Add the tag typed in the field")
                }
            }
            Section("Metadata") {
                LabeledContent("Created", value: note.createdAt.formatted(date: .abbreviated, time: .shortened))
                LabeledContent("Modified", value: note.updatedAt.formatted(date: .abbreviated, time: .shortened))
            }
        }
        .formStyle(.grouped)
        .padding()
        .onAppear { load() }
        .onChange(of: note.id) { _, _ in load() }
        .onChange(of: title) { _, _ in save() }
        .onChange(of: bodyText) { _, _ in save() }
    }

    private func load() {
        title = note.title
        bodyText = note.body
        tags = note.tags
        newTag = ""
    }

    private func save() {
        ResearchNoteService.updateNote(note, title: title, body: bodyText, tags: tags, in: context)
    }

    private func addTag() {
        let t = newTag.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !t.isEmpty else { return }
        ResearchNoteService.addTag(t, to: note, in: context)
        tags = note.tags
        newTag = ""
    }
}

private struct TagPill: View {
    let tag: String
    let onRemove: () -> Void

    var body: some View {
        HStack(spacing: 4) {
            Text(tag)
                .font(.caption)
            Button(action: onRemove) {
                Image(systemName: "xmark")
                    .font(.caption2)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Remove tag \(tag)")
            .accessibilityHint("Remove this tag from the note")
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 3)
        .background(.quaternary, in: Capsule())
    }
}

private struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        var height: CGFloat = 0
        var width: CGFloat = 0
        var lineHeight: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if width + size.width + spacing > (proposal.width ?? .infinity) {
                height += lineHeight + spacing
                width = 0
                lineHeight = 0
            }
            width += size.width + spacing
            lineHeight = max(lineHeight, size.height)
        }
        height += lineHeight
        return CGSize(width: min(width, proposal.width ?? width), height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        var y = bounds.minY
        var lineHeight: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > bounds.maxX {
                x = bounds.minX
                y += lineHeight + spacing
                lineHeight = 0
            }
            subview.place(at: CGPoint(x: x, y: y), anchor: .topLeading, proposal: .unspecified)
            x += size.width + spacing
            lineHeight = max(lineHeight, size.height)
        }
    }
}
