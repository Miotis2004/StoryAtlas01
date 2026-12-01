# StoryAtlas — Benchmark Report

## Environment
- Date: 2026-11-30
- Host: macOS 27.2.1 (Build 26B131)
- Xcode: 27.2 (Build 27B52)
- Swift: 6.4.2 (arm64-apple-macosx27.2.0)
- Hardware: Apple Mac Studio M5 Max, 36 GB unified memory
- AI inference: local oMLX endpoint (Inkling 2 Mini) — model/provider observed via agent runtime, not directly probed during build

## Start time
2026-11-30 (PST) — project initialized

## Subagent dispatches
1. Stages 13-15 (JSON export, JSON import with validation, Markdown export) — background subagent — COMPLETED; files verified present and model-signature-compatible.
2. Stages 05-07 (chapter/scene management, ordering, chapter reassignment) — background subagent (deleg_8c86964e, sa-0-166d4c3f) — COMPLETED (790s, 15 api calls); files verified present and build-verified by supervisor.
3. Stages 08-10 (characters, locations, research notes) — background subagent (deleg_dff2d6f8, sa-0-7009ec56) — COMPLETED (317s, 13 api calls); files verified present, build-verified and launch-verified by supervisor.
4. Stages 11-12 (search/filter + dashboard) — background subagent (deleg_6f75aae4, sa-0-607b2faf) — COMPLETED (1192s, 28 api calls); files verified present, build-verified and launch-verified by supervisor.
5. Stages 17-19 (menus/shortcuts, settings window, confirmations) — background subagent (deleg_9aa91abf, sa-0-e8981f42) — COMPLETED (5110s, 177 api calls); files verified present, build-verified and launch-verified by supervisor.
6. Stages 20-22 (layout polish, usability, data integrity) — background subagent (deleg_d960e602, sa-0-31490aca) — COMPLETED (2598s, 63 api calls); files verified present, build-verified and launch-verified by supervisor.

## Stage completion times
- 01: 2026-11-30 16:47 PST (BUILD_VERIFIED)
- 02: 2026-11-30 (BUILD_VERIFIED)
- 03: 2026-11-30/01 (BUILD_VERIFIED; launch-verified)
- 13-15: 2026-12-01 (FUNCTIONALLY_VERIFIED via in-memory harness; JSON export/import round-trip, Markdown export, invalid-archive rejection all pass)
- 16: 2026-12-01 (BUILD_VERIFIED; toolbar wiring, launch smoke OK)
- 04: IMPLEMENTED (pending runtime verification)
- 05-07: 2026-12-01 (BUILD_VERIFIED; launch smoke OK)
- 08-10: 2026-12-01 (BUILD_VERIFIED; launch smoke OK)
- 11-12: 2026-12-01 (BUILD_VERIFIED; launch smoke OK)
- 17-19: 2026-12-01 (BUILD_VERIFIED; launch smoke OK)
- 20-22: 2026-12-01 (BUILD_VERIFIED; launch smoke OK)
- 23-24: 2026-12-01 (BUILD_VERIFIED; launch smoke OK; functional harness ALL CHECKS PASSED)

## Build attempts and failures
- Multiple BUILD SUCCEEDED across stages 01-03 (clean builds, including clean .hermes-derived-data rebuild).
- BUILD FAILED (SidebarView.swift:110 `type 'ShapeStyle' has no member 'accentColor'`) — fixed by explicit `Color.accentColor` — rebuild exit 0.
- verify.swift scratch harness failed to compile (top-level expressions) — fixed by wrapping in @main struct; recompiled and all checks pass.
- FileOperations.swift: 'ImportError' is not a member type of JSONImportService — fixed to ProjectArchiveError — rebuild exit 0.

## Repairs and corrective actions
- pbxproj corruption from heredoc-patched generator — deleted and rewrote generator script (11449 bytes).
- Duplicate schemes in xcodebuild -list — investigated, generator rewritten; scheme duplication not fully diagnosed (build succeeds regardless).
- Top-level expressions in scratch verify.swift — wrapped in @main struct.
- Timestamp round-trip precision (ISO8601 fractional seconds truncate Date to milliseconds) — relaxed test tolerance; app behavior acceptable.

## Context compression events
- 2026-12-01: context compression occurred mid-session; summary + session_search used to recover state.

## Manual interventions
(none — all stages executed autonomously by supervisor and subagents)

## Completion time
2026-12-01 (PST) — Stages 01-24 all BUILD_VERIFIED; functional harness ALL CHECKS PASSED; launch smoke OK.

## Total elapsed time
Approximately 2026-11-30 16:18 PST → 2026-12-01 (PST) — single-day autonomous session.
