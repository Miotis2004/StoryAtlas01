# StoryAtlas

A native macOS writing studio for novels, short stories and long-form projects, built with SwiftUI and SwiftData.

## Features

- **Multi-project management** — create, edit, delete and switch between independent writing projects.
- **Chapter management** — create, rename, reorder, duplicate and delete chapters; chapter numbers are derived from saved order.
- **Scene management** — ordered scenes per chapter, with a full manuscript editor (auto-persist on every keystroke), synopsis, status (Draft / In Progress / Reviewed / Final), word count, character associations and an optional location.
- **Character library** — create, edit, search and delete characters; assign multiple characters to scenes.
- **Location library** — create, edit and delete locations; associate a location with scenes.
- **Research notes** — title, body, tags; search by title/content; filter by tag; add and remove tags.
- **Search and filtering** — search across scene titles/content, characters, locations and research notes; filter scenes by status and chapter; clear search at any time.
- **Dashboard** — total chapters/scenes/words, target word count, words remaining, progress %, scenes by status (with bars), and top 5 recently modified scenes.
- **JSON export / import** — versioned, validated project archive with identifier remapping; import always creates a new project and never overwrites unrelated data.
- **Markdown export** — full manuscript exported as readable Markdown (project title, chapter/scene headings in order, complete content).
- **Native menus and shortcuts** — File menu with New Project (Cmd+N), New Chapter (Cmd+Option+C), New Scene (Cmd+Option+S), Import/Export JSON, Export Markdown, Help with About; Settings via Cmd+,.
- **Settings** — appearance (Auto/Light/Dark), manuscript font size, default scene status, show word counts — all persisted and applied.
- **Native macOS conventions** — three-column NavigationSplitView, ConfirmDialogs for destructive operations, empty states, accessibility labels, light/dark appearance, responsive window resizing.

## Architecture

- `StoryAtlas/StoryAtlasApp.swift` — `@main` App; container creation (explicit fatalError on persistence failure); `.commands` menu bar; Settings scene.
- `StoryAtlas/Models/Models.swift` — SwiftData schema: `Project` (cascade: chapters, characters, locations, researchNotes), `Chapter` (cascade: scenes), `Scene` (characters inverse, location optional, wordCount computed), `CharacterRecord`, `Location`, `ResearchNote`, `SceneStatus`.
- `StoryAtlas/Services/` — `Persistence` (ModelContainer factory), `ProjectService`, `ChapterService`, `SceneService`, `CharacterService`, `LocationService`, `ResearchNoteService`, `SearchService`, `JSONExportService`, `JSONImportService`, `MarkdownExportService`, `FileOperations` (native Save/Open panels + error surfacing), `SettingsService` (UserDefaults-backed).
- `StoryAtlas/AppState.swift` — `@Observable` app state: sidebar section, selections, search/filter state, error surfacing; `validateSelections(against:)` guards against stale selections.
- `StoryAtlas/Views/` — three-column layout (Sidebar / Middle / Detail), per-record editors, search results, dashboard, settings.
- `StoryAtlas/Components/EmptyState.swift` — `EmptyStateView` and `ConfirmDialog`.

Persistence uses a SwiftData `ModelContainer` stored on disk; no in-memory fallback is substituted when the store cannot be opened.

## Build

The project is generated from source-tree contents by `scripts/generate_project.py` (the Xcode project is not hand-edited).

```sh
cd "/Volumes/Samsung 970 EVO Plus/Hermes Tests/StoryAtlas01"
python3 scripts/generate_project.py
xcodebuild -project StoryAtlas.xcodeproj -scheme StoryAtlas -configuration Debug -sdk macosx -derivedDataPath .hermes-derived-data CODE_SIGNING_ALLOWED=NO build
```

Open `StoryAtlas.xcodeproj` in Xcode and build the `StoryAtlas` scheme, or use the command above.

## Requirements

- macOS 27 or later
- Xcode 27 or later (Swift 6.4, MacOSX27.2 SDK)

## Known limitations

- The UI has not been exercised through automated graphical testing; functional behavior is verified by code inspection, unit-level scratch verification and build/launch smoke tests. Manual UI verification remains outstanding.
