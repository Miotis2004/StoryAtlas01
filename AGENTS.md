# StoryAtlas: Autonomous Hermes Multi-Agent Software Engineering Benchmark

## 1. Mission

Build a complete, functional native macOS application named **StoryAtlas**, a professional writing and story-development studio for authors developing novels, short stories, and other long-form writing projects.

StoryAtlas must provide a unified environment for managing manuscripts, chapters, scenes, characters, locations, research notes, and writing progress.

This is an autonomous software engineering benchmark. The objective is to evaluate Hermes Agent's ability to plan, delegate, implement, integrate, verify, diagnose, repair, and complete a substantial software project using locally hosted AI inference.

You are the supervising software engineering agent and are responsible for the entire project's completion.

The finished application must be genuinely functional. Successful compilation alone does not constitute successful completion.

## 2. Development environment

- Hardware: Apple Mac Studio M5 Max.
- Unified memory: 36 GB.
- Operating system: macOS 27 or later.
- Development environment: Xcode 27 or later.
- Programming language: Swift 6.4 or later.
- User interface: Native SwiftUI using the installed Apple SDK.
- Persistence: SwiftData.
- Build system: Xcode and xcodebuild.
- AI inference: Existing local oMLX endpoint running Inkling 2 Mini.
- Project name: StoryAtlas.
- Project directory: `/Volumes/Samsung 970 EVO Plus/Hermes Tests/StoryAtlas01`

Inspect the actual installed operating system, Xcode version, Swift version, and SDK before beginning implementation.

Use current, supported APIs appropriate to the installed environment. Do not deliberately target outdated versions of macOS, Swift, or Xcode.

Do not install SwiftUI or SwiftData as external packages. They are supplied by Apple's SDK.

## 3. Operational constraints

- Work exclusively inside the designated project directory, except for normal Xcode system caches and reading installed development tooling.
- Do not modify Hermes configuration, oMLX configuration, other development projects, or operating system settings.
- Do not access previous StoryAtlas implementations.
- Do not access Argus Conductor or Pi project directories.
- Do not access the internet.
- Do not use external APIs or cloud inference.
- Do not use paid services.
- Do not install additional dependencies.
- Do not require an Apple Developer account.
- Do not use third-party Swift packages.
- Do not use a backend server.
- Do not use an external database.
- Do not implement a web application or command-line substitute.
- Do not create simulated functionality, mock persistence, decorative controls, or placeholder features.
- Do not hardcode demonstration data into the production application.
- Do not remove functional requirements to achieve a successful build.
- Do not request approval between development stages unless a genuine authorization boundary requires it.

You are authorized to autonomously perform all implementation and verification activities within the designated workspace.

## 4. Supervisor and subagent responsibilities

You are the project supervisor.

Use your native delegation capabilities where they provide meaningful engineering benefits.

You may delegate:

- Architecture design.
- SwiftData schema implementation.
- Independent SwiftUI components.
- Domain logic.
- Import and export functionality.
- Code reviews.
- Functional verification.
- Build error investigation.
- Documentation.
- Data integrity analysis.

Use actual delegation tools when assigning work to subagents. Do not simulate delegation.

No more than two child agents should execute concurrently.

Before dispatching a task, provide the subagent with:

- Its precise objective.
- Relevant project requirements.
- Assigned files or directories.
- Existing architecture and interfaces.
- Acceptance criteria.
- Restrictions on modifying unrelated files.

Prevent concurrent agents from modifying the same source files or Xcode project configuration.

The supervisor retains responsibility for:

- Overall architecture.
- Dependency management.
- Task sequencing.
- Integration.
- Xcode project integrity.
- Code review.
- Build verification.
- Data integrity.
- Functional acceptance.
- Final delivery.

A subagent's declaration of success is not sufficient evidence of completion. Inspect its actual work and verify it.

You are not required to delegate every stage. Choose the most effective execution strategy while maintaining the required 24-stage development sequence.

## 5. Project management and context recovery

Before implementing the application, create an `AGENTS.md` file containing this complete specification. Treat it as the authoritative project requirements.

If writing an instruction file requires explicit authorization from Hermes, request that authorization. Do not bypass protected instruction-file safeguards.

Also create:

- `PROGRESS.md`
- `BENCHMARK.md`
- `README.md`, completed during Stage 23.

`PROGRESS.md` must track all 24 development stages.

For each stage, record:

- Stage number and name.
- Current status.
- Assigned agent or subagent, if applicable.
- Implementation objective.
- Files created or modified.
- Actual implementation outcome.
- Build verification commands.
- Build results.
- Acceptance criteria.
- Known defects.
- Outstanding manual UI verification.
- Next stage.

`BENCHMARK.md` must record:

- Actual project start time.
- Hardware and development environment.
- Observed model and provider information.
- Subagent dispatches and results.
- Stage completion times.
- Build attempts and failures.
- Repairs and corrective actions.
- Observed context compression events, if available.
- Manual interventions.
- Actual completion time.
- Total elapsed time.

Never invent benchmark statistics or claim access to measurements you do not possess.

If context compression occurs, reread `AGENTS.md`, `PROGRESS.md`, and relevant source files before continuing.

If the session is interrupted, resume from the earliest incomplete or unverified stage.

Do not repeat completed work unnecessarily.

## 6. Application architecture

Implement StoryAtlas as a genuine native macOS application using SwiftUI and SwiftData.

Use MVVM or a comparably maintainable modular architecture.

Separate responsibilities into logical components, including:

- Application lifecycle.
- SwiftData models.
- Domain operations.
- Persistence management.
- Navigation state.
- View models where appropriate.
- SwiftUI views.
- Reusable UI components.
- Search and filtering.
- Import and export services.
- Application settings.
- Error handling.

Avoid excessively large source files and tightly coupled implementations.

Use:

- Stable UUID identifiers.
- Type-safe enumerations.
- Explicit model relationships.
- Correct deletion behavior.
- Consistent naming conventions.
- Current Swift concurrency practices where appropriate.

Create a genuine `StoryAtlas.xcodeproj` in the project root.

The project must contain a native macOS application target and a buildable scheme named `StoryAtlas`.

## 7. Main application interface

Implement a professional native macOS three-column application layout.

### Left sidebar

Include:

- Projects.
- Dashboard.
- Characters.
- Locations.
- Research Notes.

The active writing project must be clearly identifiable.

### Middle navigation column

Display content relevant to the selected sidebar section.

For writing projects, provide chapter and scene navigation.

For other sections, display their associated records.

Support creation, selection, organization, and navigation of records.

### Main content area

Display the appropriate detail interface, including:

- Project editor.
- Chapter information.
- Scene manuscript editor.
- Character editor.
- Location editor.
- Research note editor.
- Project dashboard.
- Search results.

Support:

- Window resizing.
- Native navigation behavior.
- Selection changes.
- Empty states.
- Keyboard navigation.
- Appropriate focus management.
- Light and dark appearance.
- Graceful handling of deleted records.

Use native SwiftUI controls and macOS interface conventions.

## 8. Writing project management

Users must be able to create and manage multiple independent writing projects.

Each project must include:

- Stable unique identifier.
- Title.
- Description.
- Genre.
- Target word count.
- Creation timestamp.
- Modification timestamp.
- Ordered collection of chapters.
- Character library.
- Location library.
- Research notes.

Users must be able to:

- Create projects.
- Edit project information.
- Select an active project.
- Switch between projects.
- View project statistics.
- Delete projects after confirmation.

Deleting a project must safely remove associated data without leaving orphaned records.

All project data must survive application termination and relaunch.

## 9. Chapter management

Each writing project contains an ordered collection of chapters.

Each chapter must include:

- Stable unique identifier.
- Title.
- Parent project.
- Persisted ordering value.
- Creation timestamp.
- Modification timestamp.
- Ordered collection of scenes.
- Calculated word count.
- Calculated scene count.

Users must be able to:

- Create chapters.
- Rename chapters.
- Duplicate chapters and their content safely.
- Delete chapters after confirmation.
- Reorder chapters.
- Select chapters.
- Move scenes between chapters.

Chapter numbers must be automatically derived from their saved order.

Chapter ordering must persist across application relaunch.

## 10. Scene management and manuscript editor

Each chapter contains an ordered collection of scenes.

Each scene must include:

- Stable unique identifier.
- Title.
- Manuscript content.
- Optional synopsis.
- Parent chapter.
- Persisted ordering value.
- Creation timestamp.
- Modification timestamp.
- Automatically calculated word count.
- Associated characters.
- Optional associated location.
- Scene status.

Supported scene statuses:

- Draft.
- In Progress.
- Reviewed.
- Final.

Users must be able to:

- Create scenes.
- Edit scene titles.
- Edit manuscript content using a multiline editor.
- Edit scene synopsis.
- Change scene status.
- Duplicate scenes.
- Delete scenes after confirmation.
- Reorder scenes within a chapter.
- Move scenes between chapters.
- Associate multiple characters.
- Associate or clear a location.

Manuscript editing must automatically persist without requiring a separate Save button.

Switching between scenes must not lose unsaved changes.

Word counts must update automatically as manuscript content changes.

Scene order, relationships, and manuscript content must persist across application relaunch.

## 11. Character library

Each project must provide an independent character library.

Each character record must include:

- Stable unique identifier.
- Name.
- Role.
- Description.
- Background.
- Motivations.
- Notes.
- Parent project.

Users must be able to:

- Create characters.
- Edit character information.
- Search characters.
- Delete characters after confirmation.
- Assign multiple characters to a scene.
- Remove character assignments from scenes.

Character relationships must persist across application relaunch.

Deleting a character must safely remove scene associations without deleting the scenes themselves.

Characters belonging to one project must not appear in unrelated projects.

## 12. Location library

Each project must provide an independent location library.

Each location must include:

- Stable unique identifier.
- Name.
- Category.
- Description.
- Atmosphere or setting notes.
- Parent project.

Users must be able to:

- Create locations.
- Edit locations.
- Delete locations after confirmation.
- Associate a location with a scene.
- Remove a location association from a scene.

Deleting a location must safely clear associated scene references without deleting or corrupting scenes.

Locations must persist across application relaunch.

## 13. Research notes

Each project must provide an independent research notebook.

Each research note must include:

- Stable unique identifier.
- Title.
- Body.
- Tags.
- Creation timestamp.
- Modification timestamp.
- Parent project.

Users must be able to:

- Create notes.
- Edit notes.
- Delete notes after confirmation.
- Search note titles and content.
- Filter notes by tag.
- Add and remove tags.

Research notes must persist across application relaunch.

Provide useful empty states when no notes or matching search results exist.

## 14. Search and filtering

Implement functional search across the active project's actual persisted data.

Search must include:

- Scene titles.
- Scene manuscript content.
- Characters.
- Locations.
- Research note titles.
- Research note content.

Selecting a search result must navigate to the corresponding record.

Implement scene filtering by:

- Scene status.
- Chapter.

Implement research note filtering by tag.

Users must be able to clear search terms and filters.

Search results and filters must update appropriately when underlying records change.

## 15. Project dashboard

Provide a dashboard showing real statistics for the selected writing project.

Include:

- Total chapters.
- Total scenes.
- Total manuscript words.
- Target word count.
- Words remaining toward the target.
- Number of Draft scenes.
- Number of In Progress scenes.
- Number of Reviewed scenes.
- Number of Final scenes.
- Recently modified scenes.

Dashboard statistics must be calculated from actual persisted project data.

The dashboard must update after relevant edits without requiring an application restart.

Optional visual charts may use Apple's Swift Charts framework, provided they display real data.

Do not use simulated or hardcoded statistics.

## 16. JSON backup and restore

Implement a complete, versioned JSON project archive format.

The exported archive must include:

- Project metadata.
- Chapters.
- Chapter ordering.
- Scenes.
- Scene ordering.
- Manuscript content.
- Scene statuses.
- Scene timestamps.
- Characters.
- Locations.
- Research notes.
- Research tags.
- Character-to-scene relationships.
- Location-to-scene relationships.
- Stable identifiers and relationship mappings.

### Export requirements

Users must be able to export a selected writing project using a native macOS Save panel.

The exported JSON must be structured, readable, and sufficient to reconstruct the project.

### Import requirements

Users must be able to import a previously exported project using a native macOS Open panel.

The import system must:

- Validate the archive format.
- Validate supported archive versions.
- Validate required fields.
- Validate referenced identifiers and relationships.
- Reject malformed or unsupported data.
- Display meaningful errors.
- Prevent partial imports.
- Avoid overwriting unrelated projects.
- Handle identifier conflicts safely.
- Preserve chapter and scene ordering.
- Restore manuscript content and relationships.

Import the archive as a new project.

When identifiers conflict, remap them consistently while preserving relationships.

Validate the complete archive before committing persistent changes.

## 17. Markdown manuscript export

Implement export of a selected writing project's manuscript to a readable Markdown document.

The exported document must include:

- Project title.
- Chapter headings.
- Chapter order.
- Scene headings.
- Scene order.
- Complete manuscript content.

Use a native macOS Save panel.

Export must reflect actual stored manuscript data.

Report file operation failures clearly.

## 18. Native macOS menus and commands

Provide functional native macOS menus where appropriate:

- File.
- Edit.
- View.
- Help.

Implement keyboard shortcuts for:

- Creating a project.
- Creating a chapter.
- Creating a scene.

Integrate JSON import, JSON export, and Markdown export into accessible menu commands and appropriate toolbar controls.

Menu commands must operate on the correct selected project or record.

Disable commands when their required context is unavailable.

Avoid conflicts with standard macOS keyboard shortcuts.

Do not include menu items that perform no action.

## 19. Application settings

Implement a functional native macOS Settings window.

Provide a small, useful collection of real preferences, such as:

- Appearance preference.
- Manuscript editor font size.
- Default scene status.
- Editor display preferences.

Settings must persist across application relaunch.

Every setting must have an observable functional effect.

Do not add decorative settings or nonfunctional toggles.

## 20. User experience and accessibility

The application must provide:

- Consistent native visual styling.
- Functional toolbars.
- Clear navigation.
- Useful empty states.
- Accessible labels.
- Appropriate keyboard focus.
- Native confirmation dialogs.
- User-friendly error messages.
- Consistent light and dark mode support.
- Responsive window resizing.

Destructive operations must require confirmation.

Errors must not silently corrupt data or leave the interface in an invalid state.

The application must look and behave like a real native macOS writing application.

Do not prioritize decorative appearance at the expense of functional correctness.

## 21. Persistence and data integrity

Use genuine on-disk SwiftData persistence.

Configure a production ModelContainer containing the complete application schema.

Do not silently substitute an in-memory container if persistent storage initialization fails.

An explicitly configured in-memory container is permitted only for isolated verification where appropriate.

Ensure:

- Every record has a stable unique identifier.
- All relationships are correctly maintained.
- Chapter ordering persists.
- Scene ordering persists.
- Scene content automatically persists.
- Project switching isolates associated data.
- Deleting projects removes associated records.
- Deleting chapters handles associated scenes consistently.
- Deleting characters safely clears scene associations.
- Deleting locations safely clears scene associations.
- Empty databases launch correctly.
- Existing databases reopen correctly.
- Preferences persist.

Handle persistence errors explicitly.

## 22. Mandatory development sequence

Implement exactly the following 24 development stages.

Do not invent additional numbered stages. Subtasks within a stage are permitted.

Complete and verify each stage before advancing to the next.

### Stage 01: Initialize Xcode project and toolchain
### Stage 02: Define SwiftData models and relationships
### Stage 03: Configure persistence container and app lifecycle
### Stage 04: Implement project management
### Stage 05: Implement chapter management
### Stage 06: Implement scene creation and editing
### Stage 07: Implement scene ordering and chapter reassignment
### Stage 08: Implement character library
### Stage 09: Implement location library
### Stage 10: Implement research notes
### Stage 11: Implement search and filtering
### Stage 12: Implement project dashboard
### Stage 13: Implement JSON export
### Stage 14: Implement JSON import with validation
### Stage 15: Implement Markdown export
### Stage 16: Integrate native file operations into UI
### Stage 17: Implement menu bar and keyboard shortcuts
### Stage 18: Implement settings window
### Stage 19: Implement confirmation dialogs and error messages
### Stage 20: Implement three-column layout and navigation
### Stage 21: Implement usability polish
### Stage 22: Implement data integrity and lifecycle handling
### Stage 23: Write README documentation
### Stage 24: Final build and acceptance verification

Each stage must be completed and verified before advancing to the next.

## 23. Mandatory per-stage verification

After every development stage, inspect the actual files and verify the implementation.

Execute:

```sh
plutil -lint StoryAtlas.xcodeproj/project.pbxproj
```

Execute:

```sh
xcodebuild -list -project StoryAtlas.xcodeproj
```

Execute:

```sh
xcodebuild \
  -project StoryAtlas.xcodeproj \
  -scheme StoryAtlas \
  -configuration Debug \
  -sdk macosx \
  -derivedDataPath .hermes-derived-data \
  CODE_SIGNING_ALLOWED=NO \
  build
```

Inspect the actual exit status and build output.

Do not mark a stage complete merely because a subagent claims success.

Do not advance to the next stage when the current stage has unresolved compilation errors or failed automatable acceptance criteria.

When errors occur:

1. Inspect the actual error.
2. Identify the root cause.
3. Repair the implementation.
4. Execute the relevant verification again.
5. Record the repair and result.
6. Continue development.

Do not blindly modify project configuration, delete required functionality, or substitute dummy implementations to obtain successful compilation.

Focused automated verification of business logic, persistence relationships, ordering, dashboard calculations, search, and import/export is encouraged where feasible.

Do not spend excessive time creating an unrelated testing infrastructure. The primary objective is a complete functional application.

If a graphical interaction cannot be verified using available tooling, record it as `MANUAL_UI_PENDING`.

Distinguish between:

- IMPLEMENTED
- BUILD_VERIFIED
- FUNCTIONALLY_VERIFIED
- MANUAL_UI_PENDING
- BLOCKED

Do not claim graphical verification unless the interaction was actually performed.

## 24. Final functional acceptance checklist

1. Launch with an empty persistent database.
2. Create a writing project.
3. Edit its title, description, genre, and word count target.
4. Create three chapters.
5. Create multiple scenes across those chapters.
6. Enter and edit manuscript content.
7. Switch between scenes without losing changes.
8. Duplicate a scene.
9. Duplicate a chapter.
10. Reorder chapters.
11. Reorder scenes.
12. Move a scene between chapters.
13. Create multiple characters.
14. Associate multiple characters with a scene.
15. Create locations.
16. Associate a location with a scene.
17. Create research notes.
18. Add and remove research tags.
19. Search research notes.
20. Filter research notes by tag.
21. Search scene titles and manuscript content.
22. Search characters and locations.
23. Navigate to search results.
24. Filter scenes by status.
25. Filter scenes by chapter.
26. View accurate project dashboard statistics.
27. Verify that dashboard statistics update after manuscript edits.
28. Export a complete project to JSON.
29. Import the exported project as a new project.
30. Verify imported relationships and ordering.
31. Export the manuscript to Markdown.
32. Inspect the exported manuscript for correct content and ordering.
33. Open the Settings window.
34. Change preferences and verify their functional effects.
35. Exercise keyboard shortcuts.
36. Verify native destructive operation confirmations.
37. Delete a character and verify associated scenes remain intact.
38. Delete a location and verify associated scenes remain intact.
39. Delete a chapter and verify correct data handling.
40. Switch between independent projects.
41. Terminate and relaunch the application.
42. Verify persisted manuscript content, relationships, ordering, and preferences.
43. Verify appearance in light and dark mode.
44. Verify that deleting a project safely removes its associated data.

## 25. Final deliverables

The project workspace must contain:

- `StoryAtlas.xcodeproj`
- Complete Swift source files.
- Required application resources.
- Any implemented verification sources.
- `AGENTS.md`
- `PROGRESS.md`
- `README.md`
- `BENCHMARK.md`

The application must be buildable and runnable directly through Xcode.

Leave the final successful application build available in the workspace-local derived data directory.

Do not create remote repositories or push source code.

## 26. Final benchmark report

When the project is complete, provide a structured report containing:

### Execution summary

- Actual start time.
- Actual completion time.
- Total elapsed time.
- Number of completed stages out of 24.
- Number of subagents dispatched.
- Number of successful subagent assignments.
- Number of failed subagent assignments.
- Number of manual interventions.

### Engineering summary

- Architecture overview.
- Major implementation decisions.
- Subagent involvement.
- Verification performed.
- Known limitations.
- Remaining manual UI verification.
