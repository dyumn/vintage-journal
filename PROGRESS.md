# PROGRESS — Vintage Journal (Flutter, Windows + Android)

Plan: `JOURNAL_APP_MASTER_PLAN.md` · **Phase 3.6 complete** (2026-12-31) · Next: **Phase 4** (`phase-4-calendar-shelf`)
SDK: Flutter 3.41.4 stable / Dart 3.11.1 · Package `vintage_journal` · Org `com.vintagejournal` (placeholder — change before release)

## Status by phase
| Phase | State | Gate result |
| :--- | :--- | :--- |
| 0 Scaffolding & vintage design system | done | analyze clean, Light/Dark × 4 presets confirmed in Chrome by the owner |
| 1 Local DB, models & repositories | done | **CRUD, soft-delete, seed and FTS5 unit tests pass** — analyze clean, web build still compiles |
| 2 Adaptive shell & timeline feed | done | **shell, timeline (Classic/Axis), search overlay, card actions and desktop shortcuts pass** — 53/53 tests, analyze clean |
| 3 Rich editor, media & templates | done | **editor create/edit, metadata pickers, template handoff and Inspiration multi-select pass** — 58/58 tests, analyze clean |
| 3.5 Desktop UX, web preview & vintage polish | done | **3-pane Home, folio editor, compact pickers and mobile bottom bar pass** — 61/61 tests, analyze clean |
| 3.6 shadcn_ui integration & vintage polish | done | **vintage ShadTheme in Light/Dark, desktop editor pickers and Home/Profile polish pass** — 67/67 tests, analyze clean |
| 4 Calendar, Shelf & Book Spread | next | — |

## Phase 1 deliverables (`lib/core/db`, `lib/core/storage`; hand-written files < 300 lines, largest 187)
```
lib/core/db/
  app_database.dart (+ generated .g.dart)   @DriftDatabase, schemaVersion 1, creates the FTS5 index, PRAGMA foreign_keys = ON
  tables/         notebooks, entries, entry_media, entry_comments, moods, tags (+ entry_tags), templates (+ inspirationCategory), app_settings — plan §4 1:1
  converters.dart          DateConverter: entry_date stored as yyyy-MM-dd (zone-safe); helpers dateKey() / monthDayKey()
  entry_search_index.dart  FTS5 statements (external-content table + insert/update/delete triggers) and entrySearchQuery() sanitizer
  database_connection.dart -> _native.dart (NativeDatabase.createInBackground) | _stub.dart (web: UnsupportedError)
  repositories/            EntryRepository, NotebookRepository, MoodRepository, TagRepository, TemplateRepository, SettingsRepository
  seed/                    seed_moods, seed_templates, seed_inspiration, seed_data (seedDatabase(): fills only empty tables, idempotent)
  database_providers.dart  appDatabaseProvider + entry/notebook/mood/tag/template/settings *RepositoryProvider (FutureProviders)
lib/core/storage/
  media_storage.dart       MediaStorage: <app_data>/media/{photos,thumbs,audio,video}/<id>.<ext> path helper (pure Dart)
  app_paths.dart -> _io.dart (path_provider) | _stub.dart (web)
  storage_providers.dart   appDataPathProvider, mediaStorageProvider (creates the four folders)
test/core/db/      seed_test, entry_repository_test, repositories_test, database_providers_test (+ test_support.dart)
test/core/storage/ media_storage_test.dart
```
- Using it: `final repo = await ref.watch(entryRepositoryProvider.future);` then `repo.watchActive()`, `repo.search(text)`, … (streams). Repositories only need an `AppDatabase`, so tests run them on `AppDatabase(NativeDatabase.memory())`.
- Seed content: notebook "Ordinary wonders" (2026 — 2030, slate cloth); moods Joy 100, Satisfied 85, Not bad 70, So-so 55, Depressed 40, Sad 30, Unhappy 20, Angry 10 with pastel hex colors (ids 1-8); templates ids 1-4 as one-insert-per-line Quill Deltas; Inspiration stored as `templates` rows 101-105 with `category == inspirationCategory` and `{"prompts": [...]}` in `content_delta_json` (read with `TemplateRepository.promptsOf`).
- Recycle Bin: `moveToRecycleBin` / `restoreFromRecycleBin` / `purge` (cascades comments, media, tags) / `emptyRecycleBin`. Trashed entries are excluded from `watchActive` and `search`.
- Deleting a notebook unassigns its entries (`notebookId = null`); deleting a mood clears it from entries; deleting a tag removes its links.
- Theme persistence is available (`SettingsRepository.readThemeSettings / writeThemeSettings / watchThemeSettings`, key `theme.settings`) and wired so the saved theme loads on startup (Phase 2).

## Phase 2 deliverables (`lib/core/navigation`, `lib/features/shell`, `lib/features/timeline`)
- Adaptive shell: 5-slot mobile bottom bar with raised `+`, desktop `NavigationRail` with `+ New Entry`, branch navigation and `Ctrl+K` search / `Ctrl+N` new entry shortcuts.
- Timeline feed: greeting header, backfill strip, month dividers, Classic cards and Axis timeline tiles, favorite toggle, comment sheet, move-notebook / Recycle Bin overflow menu.
- Search overlay: FTS5 results, mood/tag/notebook filter chips, empty states, close-to-dismiss.
- Theme settings load from `SettingsRepository` at startup; Timeline Style/settings providers added for the feed. Tests cover shell, timeline, search and theme persistence.

## Phase 3 deliverables (`lib/features/editor`, `lib/features/templates`)
- Rich entry editor (`EntryEditorScreen`) with `flutter_quill` body, optional title, date/mood header, metadata pills (Weather, Tags, Notebook, Location), 7-tool formatting/media toolbar and Save / Ctrl+S.
- `EntrySaveService` creates/updates entries with Delta + plain body, tag links and media rows; edit flow loads the existing entry (title/body/tags/media) before saving.
- Template handoff accepts both Quill Delta shapes (`{"ops": [...]}` maps and bare lists); Templates and Inspiration tabs load their catalog directly and pass prefilled Delta or prompt lines into the editor.
- Tests cover create/save, edit, weather/tag/location pickers, template Use prefill, and Inspiration multi-select → editor (`test/features/editor/phase3_editor_test.dart`).

## Phase 3.5 deliverables (`lib/core/preview`, `lib/features/shell`, `lib/features/timeline`, `lib/features/editor`)
- Web preview fallback: store interfaces in `lib/core/db/repositories/journal_stores.dart` implemented by both the Drift repositories and seeded in-memory preview stores under `lib/core/preview/`. `main.dart` overrides all six repository providers when `kIsWeb`, so the browser preview runs a full seeded journal (entries, moods, tags, notebooks, templates/inspiration, settings) without native SQLite.
- Vintage radii tokens in `layout_tokens.dart`: `16` outer folio sheets/dialogs, `12` inner cards/photo frames/fields, `999` pills/buttons/mood chips/backfill tags; theme cards, buttons, chips and inputs aligned to them.
- Adaptive shell (`adaptive_shell.dart`): `<720` unchanged 5-slot mobile bottom bar (Diary, Calendar, raised `+`, Review, Profile); `720–1099` existing rail; `>=1100` 3-pane desktop Home with a 220px cloth spine (title, nav, Light/Dark toggle, `< 2026 >` year switcher, dotted Jan–Dec jumper), a centered 760px folio sheet (notebook label, Search `Ctrl+K`, serif date hero, `+ Write today's entry`, today's cards + recent timeline, `"How are you feeling?"` 8 pastel mood pills) and a 280px companion rail (memory card, On This Day / italic quote, `"A few days to return to"` backfill pills).
- Entry Editor on `>=720`: centered 780px folio sheet (16px radius, hairline border, canvas margins), top bar with Back, title/date-time, Mood/Notebook pills, overflow and Save, plus a floating 7-icon toolbar capped to the folio width. Metadata and formatting pickers open as compact 420px centered dialogs on desktop and stay as bottom sheets on mobile.
- Tests added: `test/features/shell/desktop_ux_test.dart` (3-pane `1440x900` Home, `390x844` 5-slot bottom bar, `1440x900` editor folio/toolbar/picker width).
- Known limitation: web media capture/playback depends on browser plugins and may be unavailable in preview; text, metadata, tags, search, templates and save all work in memory.

## Phase 3.6 deliverables (`lib/core/theme`, `lib/features/editor`, `lib/features/timeline`, `lib/features/settings`)
- Added `shadcn_ui ^0.59.0` without downgrading pinned packages; Material and `flutter_quill` stay intact, with `MaterialApp.router`'s builder wrapping the app in `ShadTheme`.
- `buildShadTheme()` maps the exact Parchment/Obsidian tokens into `ShadColorScheme` and `ShadTextTheme` (14 px radius; active serif display/body/label families from `themeSettingsProvider`), updating live for Light/Dark and all four font presets.
- Desktop editor (`>= 720 px`): Mood, Weather, Tags, Notebook, Text Style and Paper Tint pickers (plus location, media, lists and alignment) open as compact 420 px `ShadDialog`s with hairline borders, soft shadow, outside-tap and Escape dismissal. Mobile keeps bottom sheets and the inline mood strip. Centered 780 px folio, metadata pills, floating 7-icon toolbar and Save pill refined.
- Desktop Home (`>= 1100 px`): 3-pane spacing and oversized antique date hero refined; today's cards, pastel mood strip and companion rail adopt `ShadCard`/`ShadBadge` surfaces in both modes. Profile uses `ShadCard` sections and a segmented Classic/Axis control; footer now reads `Vintage Journal`. Mobile 5-slot bottom bar unchanged.
- Tests added: `test/features/shell/shad_theme_test.dart` — Light/Dark token mapping, serif preset updates, and all six desktop editor pickers opening at `<= 420 px` and dismissing cleanly via Escape or outside tap.

## Phase 0 recap
`lib/core/theme/` — design tokens (`vintage_colors.dart`), 7 book-cloth swatches (`book_cloth.dart`), 4 font presets (`font_preset.dart`), `buildAppTheme()` / `buildTextTheme()`, `VintageLabel`, `ReadingWidth` 680-720 px, `AppBreakpoint.expandedMin` = 720 px, Riverpod `themeSettingsProvider` / `appThemeDataProvider`. 5 bundled font families (IM Fell English + SC, Baskervville, Sorts Mill Goudy, Old Standard TT). Demo home: `lib/features/settings/presentation/theme_preview_screen.dart` (to be replaced by the shell in Phase 2).

## Database schema version
`schemaVersion = 1`. No `onUpgrade` step exists yet; add one in `app_database.dart` whenever a table changes.

## Verification
- `flutter analyze`: No issues found. · `flutter test`: 67/67. · `flutter build web`: OK (web stubs compile).
- Native SQLite ran on the Windows host test runner (in-memory and file-based through the background isolate); FTS5 is enabled in the bundled library. Device builds remain unverified (no toolchains, by instruction).

## Dependencies
Added in Phase 1: `path ^1.9.1`, `path_provider ^2.1.6` (resolve `<app_data>` on Windows / Android).
Added in Phase 3.6: `shadcn_ui ^0.59.0` (selective components; no existing pins downgraded).
Capped by the SDK (loosen after `flutter upgrade`): flutter_riverpod 3.0.0 · drift / drift_dev 2.34.4 / 2.34.0 · flutter_quill 9.2.3 · flutter_secure_storage ^10.3.4 · printing 5.14.0.

## Known issues / risks
1. Flutter 3.41.4 is behind current (see caps above).
2. `sqlite3 3.5.2` bundles SQLite through build hooks (the old `sqlite3_flutter_libs` is an end-of-life stub); confirm it loads in the first Windows and Android release build.
3. `just_audio 0.10.6`: verify Windows support before Phase 3.
4. Plugin minimum-SDK requirements are unverified (no Android SDK on this machine).
5. Native targets have never been built here: Windows needs the "Desktop development with C++" workload, Android needs SDK + JDK.

## Exact next step — Phase 4: Calendar, Shelf & Book Spread (branch `phase-4-calendar-shelf`)
Goal (plan §5 / §3.2-2): Dual Calendar (Photo ↔ Mood mode toggle + Jump to Today), Multi-Year Day View (`2026` / `2025` / `2024` stack), **The Shelf** cloth notebook covers, 2-tab **New Notebook Builder** (Cover + Pages live preview), and Two-Page Book Reading Mode. Gate: calendar toggle, multi-year view, and custom notebook creation work smoothly.

1. Inspect the Phase 4 stubs/screens under `lib/features/calendar`, `lib/features/shelf` (if present), `lib/core/navigation/app_router.dart`, and the `notebooks` / `entries` repositories.
2. Calendar: photo/date and mood modes, month grid + selected-day detail, Jump-to-Today, and the multi-year day stack.
3. Shelf & notebooks: cloth cover cards from `book_cloth.dart`, New Notebook Builder tabs with live cover/pages preview, persisted through `NotebookRepository`.
4. Reading mode: two-page spread for a selected entry/day with page-turn styling.
5. Tests — calendar mode toggle, multi-year day view, notebook creation, and reading mode; keep `flutter analyze` clean and the full suite passing.

Read next session: `PROGRESS.md`, `JOURNAL_APP_MASTER_PLAN.md`, `lib/core/theme/book_cloth.dart`, `lib/core/db/repositories/notebook_repository.dart`, `lib/features/calendar/presentation/calendar_screen.dart`, `lib/features/shelf/` (if present).
