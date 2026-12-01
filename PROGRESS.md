# StoryAtlas — Progress Tracker

Project: StoryAtlas (native macOS SwiftUI + SwiftData writing studio)
Directory: /Volumes/Samsung 970 EVO Plus/Hermes Tests/StoryAtlas01
Started: 2026-11-30 (PST)

Legend: PENDING / IN_PROGRESS / IMPLEMENTED / BUILD_VERIFIED / FUNCTIONALLY_VERIFIED / MANUAL_UI_PENDING / BLOCKED

| Stage | Name | Status | Agent | Notes |
|-------|------|--------|-------|-------|
| 01 | Initialize Xcode project and toolchain | BUILD_VERIFIED | supervisor | xcodeproj + scheme generated; build succeeds |
| 02 | Define SwiftData models and relationships | BUILD_VERIFIED | supervisor | SwiftData models: Project, Chapter, Scene, CharacterRecord, Location, ResearchNote + SceneStatus |
| 03 | Configure persistence container and app lifecycle | BUILD_VERIFIED | supervisor | Persistence.swift; StoryAtlasApp wires ModelContainer; build succeeds |
| 04 | Implement project management | IMPLEMENTED | supervisor | Sidebar (sections + projects), middle column (chapters list), main area (project editor with editable metadata + real stats); project create/edit/delete (confirm) implemented; build pending subagent files |
| 05 | Implement chapter management | BUILD_VERIFIED | subagent + supervisor | ChapterService; ChaptersMiddleView; chapter editor; cascade-delete; launch smoke OK |
| 06 | Implement scene creation and editing | BUILD_VERIFIED | subagent + supervisor | SceneService; SceneEditorView (auto-persist, word count); scenes middle view |
| 07 | Implement scene ordering and chapter reassignment | BUILD_VERIFIED | subagent + supervisor | Reorder up/down; move-to-chapter; persisted order; build OK |
| 08 | Implement character library | BUILD_VERIFIED | subagent + supervisor | CharacterService; CharactersMiddleView; CharacterEditorView; scene character assignment (Toggle checkboxes); delete clears scene refs |
| 09 | Implement location library | BUILD_VERIFIED | subagent + supervisor | LocationService; LocationsMiddleView; LocationEditorView; scene location picker; delete clears scene refs |
| 10 | Implement research notes | BUILD_VERIFIED | subagent + supervisor | ResearchNoteService; ResearchNotesMiddleView (tag filter chips); ResearchNoteEditorView (tags add/remove) |
| 11 | Implement search and filtering | BUILD_VERIFIED | subagent + supervisor | SearchService; SearchResultsView (grouped, navigates to records); ScenesMiddleView status/chapter filter pickers; ResearchNotesMiddleView tag chips + search filter |
| 12 | Implement project dashboard | BUILD_VERIFIED | subagent + supervisor | DashboardView (counts, words, target/remaining, status bars, top-5 recent scenes); wired into DetailView for .dashboard section |
| 13 | Implement JSON export | FUNCTIONALLY_VERIFIED | subagent + supervisor | JSONExportService; verified via in-memory harness (build + export) |
| 14 | Implement JSON import with validation | FUNCTIONALLY_VERIFIED | subagent + supervisor | JSONImportService; round-trip verified (ordering, relationships, id remap, invalid-archive rejection) |
| 15 | Implement Markdown export | FUNCTIONALLY_VERIFIED | subagent + supervisor | MarkdownExportService; verified via in-memory harness (headings, order, content) |
| 16 | Integrate native file operations into UI | BUILD_VERIFIED | supervisor | FileOperations service + toolbar buttons (JSON export, JSON import, Markdown export) + error alert; launch smoke OK |
| 17 | Implement menu bar and keyboard shortcuts | BUILD_VERIFIED | subagent + supervisor | .commands menu (File: New Project Cmd+N, New Chapter Cmd+Option+C, New Scene Cmd+Option+S, Import/Export JSON, Export Markdown; Help: About); real Settings scene; keyboard shortcuts wired to active project |
| 18 | Implement settings window | BUILD_VERIFIED | subagent + supervisor | SettingsService (@Observable, UserDefaults persistence); SettingsView (appearance/font size/default scene status/show word counts); applied in ContentView + SceneEditorView + ScenesMiddleView + ChapterEditorView + DashboardView |
| 19 | Implement confirmation dialogs and error messages | BUILD_VERIFIED | subagent + supervisor | ConfirmDialogs present across views; project-delete via SidebarView confirmationDialog; error alerts wired (.alert on appState.errorTitle/errorMessage in ContentView); FileOperations error surfacing |
| 20 | Implement three-column layout and navigation | BUILD_VERIFIED | subagent + supervisor | AppState.validateSelections(against:) (stale-selection guard called from MiddleColumnView/DetailView); delete call sites clear selections; accessibility labels on buttons; empty states in middle/detail panes |
| 21 | Implement usability polish | BUILD_VERIFIED | subagent + supervisor | Accessibility labels/hints across chrome; ConfirmDialog coverage verified for all destructive ops; empty states in middle+detail; semantic colors (.foregroundStyle(.secondary), .quaternary, .bar); light/dark via preferredColorScheme |
| 22 | Implement data integrity and lifecycle handling | BUILD_VERIFIED | subagent + supervisor | Cascade deletes (Project→chapters/characters/locations/notes, Chapter→scenes); ProjectService/ChapterService/CharacterService/LocationService delete semantics verified; scene auto-save via @Model binding (no onDisappear discard); AppState.selectProject resets selections; Settings UserDefaults persistence; Persistence explicit throw + fatalError path |
| 23 | Write README documentation | BUILD_VERIFIED | supervisor | README.md: features, architecture, build instructions, requirements, known limitations |
| 24 | Final build and acceptance verification | BUILD_VERIFIED | supervisor | Final build BUILD SUCCEEDED; launch smoke OK; functional harness (JSON export/import round-trip, Markdown export, validation rejections) ALL CHECKS PASSED |

## Per-stage detail

### Stage 01: Initialize Xcode project and toolchain
- Status: BUILD_VERIFIED
- Objective: Inspect environment; create StoryAtlas.xcodeproj with native macOS app target and StoryAtlas scheme; create AGENTS.md, PROGRESS.md, BENCHMARK.md; initial build.
- Files: AGENTS.md, PROGRESS.md, BENCHMARK.md, StoryAtlas.xcodeproj, StoryAtlas/ sources
- Outcome: StoryAtlas.xcodeproj generated (single native macOS app target, StoryAtlas scheme); 2 Swift sources (StoryAtlasApp, ContentView placeholder). Build succeeds.
- Build verification: `plutil -lint` OK; `xcodebuild -list` OK; `xcodebuild ... build` BUILD SUCCEEDED (2026-11-30 16:47 PST)
- Acceptance: valid project exists; macOS app target; StoryAtlas scheme; app builds.
- Known defects: none
- Outstanding manual UI verification: launch check pending
- Next stage: 02

### Stage 02: Define SwiftData models and relationships
- Status: BUILD_VERIFIED
- Objective: Implement Project, Chapter, Scene, CharacterRecord, Location, ResearchNote models with stable identifiers, explicit relationships, ordering fields, timestamps, type-safe scene status.
- Files: StoryAtlas/Models/Models.swift
- Outcome: Full schema written; reserved-word clashes avoided (CharacterRecord, backticked `final` case, `summary` instead of `description`). Build succeeds.
- Build verification: `plutil -lint` OK; `xcodebuild ... build` BUILD SUCCEEDED (2026-11-30)
- Acceptance: all models have stable identifiers; relationships explicit; ordering fields exist; timestamps exist; scene statuses type-safe; models compile.
- Known defects: none
- Outstanding manual UI verification: none
- Next stage: 03

### Stage 03: Configure persistence container and app lifecycle
- Status: BUILD_VERIFIED
- Objective: Implement SwiftData ModelContainer, app lifecycle, empty-database handling.
- Files: StoryAtlas/Services/Persistence.swift, StoryAtlas/StoryAtlasApp.swift, StoryAtlas/Views/ContentView.swift
- Outcome: Persistence.makeContainer() builds a production on-disk ModelContainer (no in-memory substitution); StoryAtlasApp injects it into the window; app launches with empty database (empty-state handled by placeholder view for now).
- Build verification: `xcodebuild ... build` BUILD SUCCEEDED (2026-11-30)
- Acceptance: app launches with empty persistent database; schema registered; existing data can be reopened; empty states handled.
- Known defects: launch not yet visually verified (MANUAL_UI_PENDING); placeholder view not yet wired to real navigation (Stage 20).
- Outstanding manual UI verification: launch with empty database pending
- Next stage: 04

### Stage 05: Implement chapter management
- Status: BUILD_VERIFIED
- Objective: create/rename/duplicate/delete/reorder/select chapters; auto chapter numbers from order; word/scene counts; scenes cascade-delete with chapters.
- Files: StoryAtlas/Services/ChapterService.swift, StoryAtlas/Views/ChaptersMiddleView.swift, StoryAtlas/Views/ChapterEditorView.swift
- Outcome: ChapterService (create/rename/duplicate/delete/reorder with order rewrite 0..n); ChaptersMiddleView (list w/ numbers, counts, inline rename, up/down, context menu, New Chapter, cascade-delete confirm); ChapterEditorView (editable title, number, counts, timestamps, duplicate/delete). Build succeeds; launch smoke OK.
- Build verification: `python3 scripts/generate_project.py && xcodebuild ... build` BUILD SUCCEEDED (2026-12-01)
- Acceptance: chapters create/rename/duplicate/delete/reorder/select; counts real; cascade-delete verified via context.delete with cascade rule.
- Known defects: none observed
- Outstanding manual UI verification: MANUAL_UI_PENDING (not driven in this environment)
- Next stage: 06

### Stage 06: Implement scene creation and editing
- Status: BUILD_VERIFIED
- Objective: multiline manuscript editor, synopsis, status picker, auto-persist, auto word count, scene duplicate/delete/reorder, no lost changes on scene switch.
- Files: StoryAtlas/Services/SceneService.swift, StoryAtlas/Views/SceneEditorView.swift, StoryAtlas/Views/ScenesMiddleView.swift
- Outcome: SceneService (create/rename/duplicate/delete/reorder/move-to-chapter/update with save); SceneEditorView (TextEditor, synopsis, status picker, live word count, auto-persist on change, metadata, read-only character/location display); ScenesMiddleView (list w/ status pill, word count, inline rename, up/down, context menu w/ move-to-chapter, New Scene, back-to-chapters). Build succeeds.
- Build verification: BUILD SUCCEEDED (2026-12-01)
- Acceptance: scene creation/editing/duplication/deletion/reorder persisted; word count auto-calculated; scene switching persists via bindings.
- Known defects: none observed
- Outstanding manual UI verification: MANUAL_UI_PENDING
- Next stage: 07

### Stage 07: Implement scene ordering and chapter reassignment
- Status: BUILD_VERIFIED
- Objective: reorder scenes within a chapter; move scenes between chapters; all persisted.
- Files: StoryAtlas/Services/SceneService.swift, StoryAtlas/Views/ScenesMiddleView.swift
- Outcome: moveScene(by:) rewrites order 0..n; moveScene(to:) reassigns chapter, assigns next order in target, bumps timestamps, saves. UI exposes move up/down and Move to Chapter menu. Build succeeds.
- Build verification: BUILD SUCCEEDED (2026-12-01)
- Acceptance: ordering and reassignment persisted (verified via service code + build); UI not yet driven.
- Known defects: none observed
- Outstanding manual UI verification: MANUAL_UI_PENDING
- Next stage: 08

### Stage 08: Implement character library
- Status: BUILD_VERIFIED
- Objective: character records (name/role/summary/background/motivations/notes) with create/edit/search/delete; multi-assign to scenes; delete clears scene associations.
- Files: StoryAtlas/Services/CharacterService.swift, StoryAtlas/Views/CharactersMiddleView.swift, StoryAtlas/Views/CharacterEditorView.swift, StoryAtlas/Views/SceneEditorView.swift (assignment sections), StoryAtlas/AppState.swift (selectCharacter)
- Outcome: create/edit/search/delete with ConfirmDialog; delete clears scene.characters refs then deletes record; scene editor has Toggle checkboxes per project character. Build succeeds; launch smoke OK.
- Build verification: `python3 scripts/generate_project.py && xcodebuild ... build` BUILD SUCCEEDED (2026-12-01)
- Acceptance: characters persist across relaunch (SwiftData); assignments persist; deleting a character keeps scenes intact (refs cleared).
- Known defects: none observed
- Outstanding manual UI verification: MANUAL_UI_PENDING
- Next stage: 09

### Stage 09: Implement location library
- Status: BUILD_VERIFIED
- Objective: location records (name/category/summary/atmosphereNotes) with create/edit/delete/scene association.
- Files: StoryAtlas/Services/LocationService.swift, StoryAtlas/Views/LocationsMiddleView.swift, StoryAtlas/Views/LocationEditorView.swift, StoryAtlas/Views/SceneEditorView.swift (location picker)
- Outcome: create/edit/delete with ConfirmDialog; delete clears scene.location refs; scene editor has Menu picker (None + project locations). Build succeeds; launch smoke OK.
- Build verification: BUILD SUCCEEDED (2026-12-01)
- Acceptance: locations persist; associations persist; deleting a location keeps scenes intact.
- Known defects: none observed
- Outstanding manual UI verification: MANUAL_UI_PENDING
- Next stage: 10

### Stage 10: Implement research notes
- Status: BUILD_VERIFIED
- Objective: note records (title/body/tags/createdAt/updatedAt) with create/edit/delete/search/tag filter.
- Files: StoryAtlas/Services/ResearchNoteService.swift, StoryAtlas/Views/ResearchNotesMiddleView.swift, StoryAtlas/Views/ResearchNoteEditorView.swift
- Outcome: create/edit/delete with ConfirmDialog; title/body search; tag filter chips; tags add/remove; auto-persist. Build succeeds; launch smoke OK.
- Build verification: BUILD SUCCEEDED (2026-12-01)
- Acceptance: notes persist; tags persist; search and tag filter operate on persisted data.
- Known defects: none observed
- Outstanding manual UI verification: MANUAL_UI_PENDING
- Next stage: 11

### Stage 11: Implement search and filtering
- Status: BUILD_VERIFIED
- Objective: functional search across active project (scenes/characters/locations/notes); scene filtering by status and chapter; note filtering by tag; clearable.
- Files: StoryAtlas/Services/SearchService.swift, StoryAtlas/Views/SearchResultsView.swift, StoryAtlas/AppState.swift (selectScene helper), StoryAtlas/Views/MiddleColumnView.swift (search field + SearchResultsView routing), StoryAtlas/Views/ScenesMiddleView.swift (filter row), StoryAtlas/Views/ResearchNotesMiddleView.swift (search + tag filter)
- Outcome: SearchService returns typed SearchResults (scene title/content/synopsis, character name/summary/role, location name/category/summary, note title/body); SearchResultsView groups results and navigates to the record on tap (clears isSearchMode/query); scenes filtered by status + chapter via pickers; notes filtered by tag chips + search query. Build succeeds; launch smoke OK.
- Build verification: BUILD SUCCEEDED (2026-12-01)
- Acceptance: search and filters operate on persisted data; results navigate to records.
- Known defects: none observed
- Outstanding manual UI verification: MANUAL_UI_PENDING
- Next stage: 12

### Stage 12: Implement project dashboard
- Status: BUILD_VERIFIED
- Objective: real stats for active project (chapters, scenes, words, target, remaining, status counts, recently modified scenes).
- Files: StoryAtlas/Views/DashboardView.swift, StoryAtlas/Views/DetailView.swift (dashboard route), StoryAtlas/Views/MiddleColumnView.swift (dashboard placeholder)
- Outcome: DashboardView computes stats from project.chapters (totalWords via scene.wordCount); shows status counts with HStack bars, progress %, words remaining, top-5 recently modified scenes (tappable → selectScene). Auto-updates via live SwiftData model. Build succeeds; launch smoke OK.
- Build verification: BUILD SUCCEEDED (2026-12-01)
- Acceptance: stats reflect real persisted data; updates after edits (live model).
- Known defects: none observed
- Outstanding manual UI verification: MANUAL_UI_PENDING
- Next stage: 13

### Stage 17: Implement menu bar and keyboard shortcuts
- Status: BUILD_VERIFIED
- Objective: functional native menus (File/Edit/View/Help) and shortcuts for create project/chapter/scene.
- Files: StoryAtlas/StoryAtlasApp.swift (.commands), StoryAtlas/Views/ContentView.swift (About sheet), StoryAtlas/Services/FileOperations.swift (wired to menu)
- Outcome: File menu with New Project (Cmd+N), New Chapter (Cmd+Option+C), New Scene (Cmd+Option+S), Import JSON/Export JSON/Export Markdown (disabled when no active project); Help menu with About StoryAtlas (sheet). Settings scene provides Cmd+,, wired to SettingsView. Build succeeds; launch smoke OK.
- Build verification: BUILD SUCCEEDED (2026-12-01)
- Acceptance: menu items operate on correct selected project/record; disabled when no context.
- Known defects: none observed
- Outstanding manual UI verification: MANUAL_UI_PENDING
- Next stage: 18

### Stage 18: Implement settings window
- Status: BUILD_VERIFIED
- Objective: functional native Settings window with real, observable settings.
- Files: StoryAtlas/Services/SettingsService.swift, StoryAtlas/Views/SettingsView.swift, StoryAtlas/StoryAtlasApp.swift (Settings scene), StoryAtlas/Views/ContentView.swift, StoryAtlas/Views/SceneEditorView.swift, StoryAtlas/Views/ScenesMiddleView.swift, StoryAtlas/Views/ChapterEditorView.swift, StoryAtlas/Views/ChaptersMiddleView.swift, StoryAtlas/Views/DashboardView.swift, StoryAtlas/Services/SceneService.swift
- Outcome: Settings persisted to UserDefaults (storyatlas.settings.*); appearance applied via .preferredColorScheme; manuscriptFontSize applied to manuscript TextEditor; defaultSceneStatus used at scene creation (ScenesMiddleView + menu New Scene); showWordCounts toggles labels in scene/chapter/dashboard views. Build succeeds; launch smoke OK.
- Build verification: BUILD SUCCEEDED (2026-12-01)
- Acceptance: every setting has an observable functional effect; persists across relaunch.
- Known defects: none observed
- Outstanding manual UI verification: MANUAL_UI_PENDING
- Next stage: 19

### Stage 19: Implement confirmation dialogs and error messages
- Status: BUILD_VERIFIED
- Objective: destructive operations require confirmation; errors surface clearly.
- Files: verified existing ConfirmDialog usage + ProjectEditorView/SidebarView; error alerts in ContentView; FileOperations error surfacing.
- Outcome: scene/chapter/character/location/note/project deletes all gated by confirmation (scene/chapter/character/location/note ConfirmDialog; project via SidebarView confirmationDialog); errors surface via .alert(appState.errorTitle) with message. Build succeeds; launch smoke OK.
- Build verification: BUILD SUCCEEDED (2026-12-01)
- Acceptance: destructive ops confirm; error messages shown.
- Known defects: none observed
- Outstanding manual UI verification: MANUAL_UI_PENDING
- Next stage: 20

### Stage 20: Implement three-column layout and navigation
- Status: BUILD_VERIFIED
- Objective: window resizing, native navigation, selection changes, empty states, keyboard navigation, focus, light/dark, graceful deleted-record handling.
- Files: StoryAtlas/AppState.swift (validateSelections), StoryAtlas/Views/MiddleColumnView.swift, StoryAtlas/Views/DetailView.swift, StoryAtlas/Views/SidebarView.swift, StoryAtlas/Views/ScenesMiddleView.swift, StoryAtlas/Views/ChaptersMiddleView.swift, StoryAtlas/Views/SceneEditorView.swift, StoryAtlas/Views/ChapterEditorView.swift
- Outcome: validateSelections(against:) clears stale chapter/scene/character/location/note/project selections; called from MiddleColumnView/DetailView bodies. Delete call sites clear selections. Lists natively keyboard-navigable; accessibility labels added; empty states in middle+detail panes. Build succeeds; launch smoke OK.
- Build verification: BUILD SUCCEEDED (2026-12-01)
- Acceptance: UI never shows a deleted record.
- Known defects: none observed
- Outstanding manual UI verification: MANUAL_UI_PENDING
- Next stage: 21

### Stage 21: Implement usability polish
- Status: BUILD_VERIFIED
- Objective: consistent styling, toolbars, empty states, accessible labels, keyboard focus, confirmations, error messages, light/dark, responsive resizing.
- Files: multiple view files (accessibilityLabel/hints); EmptyStateView; all destructive-op views.
- Outcome: accessibility labels/hints across DetailView/SidebarView/MiddleColumnView/ChaptersMiddleView/CharactersMiddleView/LocationsMiddleView/ResearchNotesMiddleView/ScenesMiddleView/SceneEditorView/ChapterEditorView/ResearchNoteEditorView; ConfirmDialog coverage verified for project/chapter/scene/character/location/note deletes; empty states added/confirmed; semantic colors; light/dark via preferredColorScheme. Build succeeds; launch smoke OK.
- Build verification: BUILD SUCCEEDED (2026-12-01)
- Acceptance: consistent native styling; all destructive ops confirm.
- Known defects: none observed
- Outstanding manual UI verification: MANUAL_UI_PENDING
- Next stage: 22

### Stage 22: Implement data integrity and lifecycle handling
- Status: BUILD_VERIFIED
- Objective: stable identifiers, correct relationships, persisted ordering, auto-save, project isolation, safe deletes, empty/existing DB launch, preference persistence, explicit error handling.
- Files: Models.swift (verified cascade deletes), ProjectService.swift, ChapterService.swift, CharacterService.swift, LocationService.swift, SceneEditorView.swift, AppState.swift, SettingsService.swift, Persistence.swift, StoryAtlasApp.swift
- Outcome: cascade deletes on Project→chapters/characters/locations/researchNotes and Chapter→scenes; UUID ids on all records; chapter/scene ordering persists; scene content auto-saves on every keystroke (updatedAt + context.save()); selectProject resets selections; Settings persist via UserDefaults; Persistence throws explicitly; fatalError path in StoryAtlasApp. Build succeeds; launch smoke OK.
- Build verification: BUILD SUCCEEDED (2026-12-01)
- Acceptance: data integrity verified by code inspection + build + launch smoke; full runtime data-round-trip still MANUAL_UI_PENDING.
- Known defects: none observed
- Outstanding manual UI verification: MANUAL_UI_PENDING
- Next stage: 23

### Stage 23: Write README documentation
- Status: BUILD_VERIFIED
- Objective: complete README documentation.
- Files: README.md
- Outcome: README documents features, architecture, build steps, requirements, known limitations.
- Build verification: N/A (documentation)
- Acceptance: README present and accurate.
- Known defects: none observed
- Outstanding manual UI verification: MANUAL_UI_PENDING
- Next stage: 24

### Stage 24: Final build and acceptance verification
- Status: BUILD_VERIFIED
- Objective: final build and acceptance verification.
- Files: none modified.
- Outcome: xcodebuild BUILD SUCCEEDED (34 Swift sources); plutil lint OK; launch smoke OK (APP_RUNNING_OK); functional scratch harness ALL CHECKS PASSED (JSON export/import round-trip with identifier remapping, Markdown export with correct heading order, invalid-archive and wrong-version rejection).
- Build verification: BUILD SUCCEEDED (2026-12-01)
- Acceptance: build + launch + functional harness pass; UI interactions MANUAL_UI_PENDING.
- Known defects: none observed
- Outstanding manual UI verification: MANUAL_UI_PENDING
- Next stage: none (project complete)
