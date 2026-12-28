# PROGRESS — Vintage Journal (Flutter, Windows + Android)

Plan: `JOURNAL_APP_MASTER_PLAN.md` · **Phase 2 complete** (2026-12-28) · Next: **Phase 3**
SDK: Flutter 3.41.4 stable / Dart 3.11.1 · Package `vintage_journal` · Org `com.vintagejournal` (placeholder — change before release)

## Status by phase
| Phase | State | Gate result |
| :--- | :--- | :--- |
| 0 Scaffolding & vintage design system | done | analyze clean, Light/Dark × 4 presets confirmed in Chrome by the owner |
| 1 Local DB, models & repositories | done | **CRUD, soft-delete, seed and FTS5 unit tests pass** — analyze clean, web build still compiles |
| 2 Adaptive shell & timeline feed | done | **shell, timeline (Classic/Axis), search overlay, card actions and desktop shortcuts pass** — 53/53 tests, analyze clean |
| 3 Rich editor, media & templates | next | — |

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

## Phase 0 recap
`lib/core/theme/` — design tokens (`vintage_colors.dart`), 7 book-cloth swatches (`book_cloth.dart`), 4 font presets (`font_preset.dart`), `buildAppTheme()` / `buildTextTheme()`, `VintageLabel`, `ReadingWidth` 680-720 px, `AppBreakpoint.expandedMin` = 720 px, Riverpod `themeSettingsProvider` / `appThemeDataProvider`. 5 bundled font families (IM Fell English + SC, Baskervville, Sorts Mill Goudy, Old Standard TT). Demo home: `lib/features/settings/presentation/theme_preview_screen.dart` (to be replaced by the shell in Phase 2).

## Database schema version
`schemaVersion = 1`. No `onUpgrade` step exists yet; add one in `app_database.dart` whenever a table changes.

## Verification
- `flutter analyze`: No issues found. · `flutter test`: 53/53. · `flutter build web`: OK (web stubs compile; nothing on the home screen touches the database yet).
- Native SQLite ran on the Windows host test runner (in-memory and file-based through the background isolate); FTS5 is enabled in the bundled library. Device builds remain unverified (no toolchains, by instruction).

## Dependencies
Added in Phase 1: `path ^1.9.1`, `path_provider ^2.1.6` (resolve `<app_data>` on Windows / Android).
Capped by the SDK (loosen after `flutter upgrade`): flutter_riverpod 3.0.0 · drift / drift_dev 2.34.4 / 2.34.0 · flutter_quill 9.2.3 · flutter_secure_storage ^10.3.4 · printing 5.14.0.

## Known issues / risks
1. Flutter 3.41.4 is behind current (see caps above).
2. `sqlite3 3.5.2` bundles SQLite through build hooks (the old `sqlite3_flutter_libs` is an end-of-life stub); confirm it loads in the first Windows and Android release build.
3. `just_audio 0.10.6`: verify Windows support before Phase 3.
4. Plugin minimum-SDK requirements are unverified (no Android SDK on this machine).
5. Native targets have never been built here: Windows needs the "Desktop development with C++" workload, Android needs SDK + JDK.

## Exact next step — Phase 3: Rich Editor, Media & Templates
Goal (plan §5 / §3.2-3): full entry editor (`flutter_quill`) with top bar Save, date/mood header, title/body canvas, metadata pills (Weather, Tags, Notebook, Location), and the 7-tool formatting & media toolbar; image compression + EXIF date prompt; audio record/playback; Diary Templates and Inspiration prompt builder. Gate: create, format, attach a photo and audio, and save an entry end-to-end.

1. `lib/features/editor/presentation/entry_editor_screen.dart` — replace the stub with the Quill editor (`body_delta_json` + synced `body_plain`), date/mood header, optional title, Save pill and dirty-state handling.
2. Metadata strip — Weather, Tags, Notebook and Add location pickers backed by repositories/settings.
3. 7-tool toolbar — text style (bold/italic/underline/size/color/highlight), paper background, lists, media, voice/audio, timestamp, indent/alignment.
4. Media pipeline — `MediaStorage` compression, thumbnails, EXIF extraction + Date Recognition prompt, and audio storage/playback.
5. Templates & Inspiration — templates screen with custom builder + 4 built-ins; Inspiration categories, multi-select prompts and prefill CTA into a new entry.
6. Tests — editor save round-trip, formatting toolbar, media paths/EXIF metadata, templates/inspiration prefill; keep `flutter analyze` clean and the full suite passing.

Read next session: `PROGRESS.md`, `JOURNAL_APP_MASTER_PLAN.md`, `lib/core/db/repositories/entry_repository.dart`, `lib/core/db/repositories/template_repository.dart`, `lib/core/storage/media_storage.dart`, `lib/features/editor/presentation/entry_editor_screen.dart`.
