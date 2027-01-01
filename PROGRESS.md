# PROGRESS — Vintage Journal (Flutter, Windows + Android)

Plan: `JOURNAL_APP_MASTER_PLAN.md` · **Phase 3.8 complete** (2027-01-01) · Next: **Phase 4** (`phase-4-calendar-shelf`)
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
| 3.7 Tactile polish: illustrations, textures, mood symbols & micro-motion | done | **UX audit polish, editor Zen/autosave/shortcuts, shared folios and textures pass** — 78/78 tests, analyze clean |
| 3.8 Frosted glass surfaces | done | **VintageGlassSurface + FrostedFadeEdge pass in Light/Dark; wired into toolbar, top bar, pickers, mobile nav, spine and timeline** — 83/83 tests, analyze clean |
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

## Phase 3.7 deliverables (`assets/illustrations`, `lib/core/theme`, `lib/core/widgets`, `lib/features/editor`, `lib/features/timeline`, `lib/features/shell`)
- Registered `assets/illustrations/` in `pubspec.yaml`; added `lib/core/theme/vintage_textures.dart` with `VintageIllustrations` paths, zero-lag `PaperGrainOverlay` (3.5% deterministic grain), `LinenSpineSurface` (linen weave + 7px hinge shadow), `VNotchBookmarkRibbon` (sage `#4E6E5D` / `#7EA38F`) and `BotanicalIllustration` (Light `BlendMode.multiply`; Dark luminance-invert warm parchment `#E4E2DD` at 15%, with `errorBuilder` fallback). Applied grain to the outer desktop canvas, Home folio and editor folio; sprig sits beside the date hero; the companion card switches `quiet_moment_window.png` / `_dark.png` via a 240ms `AnimatedSwitcher` inside a 12px `ClipRRect`; ginkgo tucks into empty states; ribbon hangs on the On-this-day card.
- Editor title is now borderless (`border` / `enabledBorder` / `focusedBorder`: `InputBorder.none`, zero padding). Added `lib/core/theme/mood_symbols.dart` mapping all 8 moods to distinct Lucide symbols (`sun`, `sparkles`, `leaf`, `cloud`, `moon`, `cloudRain`, `cloudFog`, `flame`) with individual pastel tints across desktop Home pills, entry badges and the mood picker/mobile strip.
- Micro-motion: `MaterialApp.router` theme transition 240ms `easeOutCubic`; desktop pickers enter with 180ms fade + 0.96→1.0 scale + 6px rise; 150ms hover states on entry cards, mood/backfill pills and spine nav items (cards lift 2px); 180ms tab fade on desktop.
- Tests added: `test/features/editor/tactile_polish_test.dart` (distinct mood symbols, borderless title, textures/illustrations in Light & Dark).
- UX audit polish (branch `phase-3.7-tactile-polish`):
  - Shared `DesktopFolioScaffold` (`lib/core/widgets/desktop_folio_scaffold.dart`): centered elevated folio (`maxWidth 820`, 16px radius, hairline border, soft shadow, `PaperGrainOverlay`) on desktop `>= 720px`, comfortable full-width padding on mobile. Profile and the Calendar/Review stubs now use it so no screen stretches across 1920px.
  - Desktop Home: new `DesktopDailyPrompt` rotates one of 8 calm literary prompts with a shuffle icon; tapping the prompt opens a new entry pre-seeded with it. Below mood check-in, the non-today list is no longer capped at 6 entries and is labelled `Earlier this month` (or `Recent entries` / selected month) with a gentle empty state.
  - Typography: added `lib/core/theme/ui_text.dart` (`uiLabelStyle`) using the preset's readable body serif in sentence case for mood pills, metadata chips, backfill dates, timestamps, secondary buttons and navigation labels; titles/dates/quotes/prose keep the antique display faces and `AppTheme` preset labels stay unchanged for theme tests.
  - Editor: single Mood control inside the folio (`EditorMoodControl`) with an 8-symbol inline row that collapses into a clickable pastel pill; removed duplicated Mood pills from the top bar and old mobile selector. Auto-focus on new entries (title if empty, otherwise body), live word count + save state footer (`EditorStatusFooter`), 2s debounced silent autosave for existing entries, and Zen mode (`LucideIcons.maximize2`/`minimize2`, tooltip `Zen mode`) that fades/collapses metadata and formatting toolbar. Editor split into `part` files to stay under 300 lines.
  - Botanicals: Light mode applies a levels matrix (near-white >245 to pure white) plus radial-edge `ShaderMask` and multiplies against `bgCanvas` (`#F5F1E6`) so no square halo shows; extracted to `botanical_illustration.dart` part.
  - Shortcuts: desktop `Ctrl+Shift+D` toggles Light/Dark alongside `Ctrl+N`, `Ctrl+S`, `Ctrl+K`, `Ctrl+1..4`; compact pickers pull focus and guarantee Escape dismissal even with editor autofocus.
  - Tests added: `test/features/shell/ux_audit_polish_test.dart` (Profile folio width, earlier entries + prompt shuffle, editor word count/single mood/Zen toggle, `Ctrl+Shift+D` theme toggle).

## Phase 3.8 deliverables (`lib/core/theme`, `lib/features/editor`, `lib/features/shell`, `lib/features/timeline`)
- Added `lib/core/theme/vintage_glass.dart`: `VintageGlassSurface` (BackdropFilter blur + warm sheen gradient + hairline edge + soft shadow, default tint `#FDFBF7` in Light Parchment and `#1E1E20` in Obsidian Dark, animatable tint/border) and `FrostedFadeEdge` (subtle `bgCanvas` fade strip for sticky header backing and toolbar footings).
- Wired glass surfaces into: desktop/mobile `EditorToolbar` (frosted pill + fade edge), `EditorTopBar` (fade backing), `picker_layout.dart` (frosted bottom sheets, transparent `ShadDialog` shell with glass content, frosted `CalendarDatePicker` date dialog with Cancel/OK), `AdaptiveShell` + `AppBottomBar` (frosted mobile 5-slot bottom nav), `SpineNavItem` (frosted active/hover pills), and mobile `TimelineScreen` (fade behind header).
- Tests added: `test/core/theme/vintage_glass_test.dart` — Light/Dark glass tint, blur, clip radius, custom tint/opacity/padding, and both fade directions.
- Verification: `flutter analyze` clean; `flutter test --no-pub -r compact` 83/83 passing. All touched/new files stay under 300 lines.

## Phase 0 recap
`lib/core/theme/` — design tokens (`vintage_colors.dart`), 7 book-cloth swatches (`book_cloth.dart`), 4 font presets (`font_preset.dart`), `buildAppTheme()` / `buildTextTheme()`, `VintageLabel`, `ReadingWidth` 680-720 px, `AppBreakpoint.expandedMin` = 720 px, Riverpod `themeSettingsProvider` / `appThemeDataProvider`. 5 bundled font families (IM Fell English + SC, Baskervville, Sorts Mill Goudy, Old Standard TT). Demo home: `lib/features/settings/presentation/theme_preview_screen.dart` (to be replaced by the shell in Phase 2).

## Database schema version
`schemaVersion = 1`. No `onUpgrade` step exists yet; add one in `app_database.dart` whenever a table changes.

## Verification
- `flutter analyze`: No issues found. · `flutter test --no-pub -r compact`: 83/83. · `flutter build web`: OK (web stubs compile).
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
