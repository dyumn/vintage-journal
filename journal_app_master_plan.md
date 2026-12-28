# Vintage Journal App — Master Build Plan (Windows + Android)

**Target Platforms:** Windows Desktop + Android (Single Codebase)  
**Execution Engines:** GLM 5.4 (**103M token budget** — primary build) → GLM 5.3 (**5M token budget** — post-build QA, polish & release)  
**Product Formula:** Reference #1 (*Your Diary*) feature skeleton + Reference #2 (*Literary 5-Year Diary*) visual elegance & UX gems + Obsidian dark-mode reading ergonomics + 4-font antique print typography.

---

## 1. Product Vision & Design System

### 1.1 Aesthetic Identity
Replace bubbly/handwritten diary styling with a calm, tactile, literary book aesthetic that feels equally natural on a 24-inch Windows monitor and an Android phone.

| Token | Light Mode (Parchment) | Dark Mode (Obsidian Matte) | Usage |
| :--- | :--- | :--- | :--- |
| `bgCanvas` | `#F5F1E6` | `#171719` | Primary app background (subtle paper grain optional) |
| `bgSurface` | `#FDFBF7` | `#1E1E20` | Entry cards, sheets, calendar container |
| `bgElevated` | `#EFE9DA` | `#26262A` | Pills, chips, hover states, secondary panels |
| `borderHairline` | `#E4DCC8` | `#2E2E34` | Card outlines, multi-year dividers, list separators |
| `inkPrimary` | `#1E252B` | `#E4E2DD` | Entry body, headings, dates |
| `inkSecondary` | `#63696F` | `#9A9891` | Metadata, weekdays, captions, placeholders |
| `accentPrimary` | `#4E6E5D` (Sage) | `#7EA38F` (Muted Sage) | Primary CTA (`+`, `Save`), active toggles, streak fill |
| `accentBookCloth` | Slate `#4E7496`, Olive `#647247`, Espresso `#5C4332`, Oxblood `#6B3636`, Charcoal `#2C2B29`, Rose `#D9B6B6`, Cream `#ECE7DB` | Same swatches | Notebook covers & shelf customization |

### 1.2 Offline 4-Font Vintage Typography Kit
Bundle all 4 open-source Google Fonts directly inside `assets/fonts/` (regular + italic + bold weights where available) so offline rendering is identical on Windows and Android.

| Theme Preset | Display / Covers / Dates | Entry Body | Small Labels / Eyebrows |
| :--- | :--- | :--- | :--- |
| **1. Antique Press** *(Default)* | `IM Fell English` | `Baskervville` | `IM Fell English SC` |
| **2. 19th-Century Print** | `Old Standard TT` | `Old Standard TT` | `Old Standard TT` (uppercase tracked) |
| **3. Warm Bookshop** | `Sorts Mill Goudy` | `Sorts Mill Goudy` | `Sorts Mill Goudy` |
| **4. Full Heirloom** | `IM Fell English` | `IM Fell English` | `IM Fell English SC` |

*Readability Rule:* On Windows desktop, constrain the entry editor and reader to a centered **680px–720px (~65–70 characters)** column with generous margins matching Obsidian reading comfort.

---

## 2. Recommended Tech Stack (Single Codebase)

**Framework:** **Flutter (Dart 3.x)** — best single-codebase fit for Windows + Android when custom tactile UI (cloth covers, two-page book spreads, Polaroid grids, custom 3×3 pattern lock, smooth animations, and pixel-accurate vintage fonts) is central.

| Layer | Package / Tool | Rationale |
| :--- | :--- | :--- |
| **State Management** | `flutter_riverpod` | Modular, testable, low boilerplate for LLM-generated code |
| **Navigation** | `go_router` | Clean deep linking across mobile bottom bar & desktop rail |
| **Local Database** | `drift` (SQLite + FTS5) | Fast relational queries, full-text search, type-safe migrations on Windows & Android |
| **Rich Text Editor** | `flutter_quill` (JSON Delta) | Bold, italic, underline, font size, text color, highlight, lists, inline embeds |
| **Charts & Analytics** | `fl_chart` | Mood trend line chart, Mood Score bar, Weather/Mood frequency bars |
| **PDF Generation** | `pdf` + `printing` | Offline print-ready pagination embedding the bundled vintage `.ttf` fonts + photos |
| **Biometrics & Lock** | `local_auth` + `flutter_secure_storage` | Android Fingerprint/Face + Windows Hello + secure hashed PIN/Pattern |
| **Media & EXIF** | `image_picker`, `exif`, `record`, `just_audio`, `video_player` | Photos, EXIF date recognition, voice memos, video playback |
| **Backup & Cloud Sync** | `archive` (`.zip`) + `googleapis` (Google Drive) | Portable local `.zip` backups + optional Drive sync (zero-account local mode works first) |

---

## 3. Navigation Shell & Complete Feature Map

### 3.1 Adaptive Shell
- **Android (`< 720px`):** 5-slot bottom navigation bar — **`Diary`**, **`Calendar`**, raised center **`+` FAB**, **`Review`**, **`Profile`**.
- **Windows Desktop (`>= 720px`):** Collapsible left navigation rail with prominent top **`+ New Entry`** button, the 4 primary views below, **`The Shelf`** quick-switcher, and keyboard shortcuts (`Ctrl+N` new entry, `Ctrl+K` search, `Ctrl+S` save, `Ctrl+1..4` tabs).

### 3.2 Screen & Feature Inventory

1. **Tab 1 — Diary (Timeline Feed)**
   - **Header:** Dynamic time-of-day greeting (`Good morning / afternoon / evening` + icon), **Search** (FTS5 instant search by text, tag, mood, notebook, date), and **Diary Templates** icon (stacked layers).
   - **Feed:** Month dividers (`DEC 2026`), switchable **Classic** (date inside card) or **Axis** (left vertical dotted timeline with mood nodes) layout.
   - **Entry Cards:** Day + weekday, mood badge, title, body preview (configurable max lines), photo grid, favorite heart, inline comment/addendum preview, and `...` menu (pin, move notebook, export single PDF, delete to Recycle Bin).
   - **Gentle Backfill Strip (from Ref #2):** Optional collapsible `"A few days to return to"` row of missed recent day pills (`Sat 19`, `Fri 18`, `Thu 17`…) with *"Blank days are welcome here."*

2. **Tab 2 — Calendar (Dual-Mode + Multi-Year Day View)**
   - **Header:** Selected date (`Dec 27 2026`), **Mode Toggle** (Photo/Date Calendar ↔ Mood Calendar with toast confirmation), and **Jump-to-Today** button.
   - **Grid:** 7-column monthly view honoring `Start of the Week`. Photo mode displays day thumbnails; Mood mode displays color-coded circular mood faces.
   - **Multi-Year Day Drawer/View (from Ref #2):** Tapping any date shows entries written on that calendar day across years (`2026`, `2025`, `2024`…) stacked cleanly on one page with hairline dividers.

3. **Center `+` Action — Rich Entry Editor**
   - **Top Bar:** Back (`←`) + sage **`Save`** pill (with optional `Save Animation`).
   - **Date & Mood Header:** Large day number + weekday + `YYYY.MM` (tappable date picker) + circular Mood selector.
   - **Canvas:** Optional `Title` field (`Show Title Input` toggle) + rich text body respecting `First-Line Indent`, `Paragraph Spacing`, and paper tint.
   - **Metadata Strip:** 4 inline pills — **`Weather`**, **`Tags`**, **`Notebook`**, **`Add location`**.
   - **Formatting & Media Toolbar (7 tools):** Text Style (`A`: bold/italic/underline/size/color/highlight), Paper Background, Lists, Media (Photo/Video/Gallery shortcut + EXIF Date Recognition prompt), Voice/Audio recorder, Insert Timestamp, Indent/Alignment.

4. **Diary Templates & Inspiration (from Timeline Header)**
   - **`Templates` sub-tab:** `+ New template` custom builder + 4 built-in illustrated cards (*Four-panel diary*, *3-2-1 Journal*, *Three-line diary*, *Daily Log*), each with `Use` and `ⓘ` preview.
   - **`Inspiration` sub-tab:** 5 categories (`Study`, `Work`, `Life`, `Emotions`, `Sports`), 8–9 multi-select reflection prompts per category, sticky footer with `Selected topics (N)` + **`Ready, going to write in my diary`** CTA that pre-fills a new entry.

5. **Tab 4 — Review (Analytics, Gallery & Throwbacks — Zero Paywalls)**
   - **2×2 Stats Card:** Total Diaries, Total Characters, Total Photos, Total Days.
   - **Streak Card:** `Consecutive days` 7-day mini strip + `Max consecutive days`.
   - **Gallery Card:** Shortcut to **Life in Pictures** — pinned Polaroid photo wall grouped by month with dates and tap-to-open-entry.
   - **Mood Changes Card:** Trend line chart (`Last 7 / 30 / 90 days`), numeric **Mood Score** bar, and delta vs. previous period.
   - **On This Day Card:** Throwback quote card for the same date in previous years.
   - **Weather & Mood Summary:** Toggleable icon bar breakdown across selectable windows.

6. **Tab 5 — Profile, The Shelf & Settings**
   - **Profile Card:** Avatar badge, display name, edit profile (no premium upsells or ad sections).
   - **The Shelf & Notebook Builder (Ref #1 + Ref #2):** Cloth/leather vertical covers with serif monogram, title, year span (`2023 — 2027`), days written, plus a 2-tab live preview builder:
     - `Cover`: Leather/Cloth swatches, Design/Year stamp, Imprint color, Clasp button, Stitching.
     - `Pages`: Paper color (`Hint of warmth`, `Natural white`, `Pure white`), Title alignment, Body alignment, Paragraph spacing, `Start each entry on a new page` toggle, and **Two-Page Book Spread** reading mode.
   - **Core Management:** Account (optional Google Sign-In + offline local mode), Tags manager, Moods manager (8 defaults: *Joy, Satisfied, Not bad, So-so, Depressed, Sad, Unhappy, Angry* + add/edit/delete/drag-reorder), App Lock (Biometrics / 3×3 Pattern / Passcode), Data Backup/Restore (`.zip` backup, `.txt`, print-ready `PDF`, Google Drive Auto Sync), Recycle Bin (soft-delete restore/purge).
   - **Customization:** Theme Design (Light/Dark + 4 Vintage Font Presets), Timeline Style (`Classic`/`Axis`, font size, alignment, max lines, character/line/paragraph spacing, show pictures/action bar/comments, background, card opacity), Diary Page Style (`Title alignment`, `Show Title Input`, `First-Line Indent`, `Paragraph Spacing`, `Image & Text Style`, `Picture Ratio`), Common Settings (`Start of Week`, `Direct Edit`, `Save Animation`, `Open gallery directly`, `Date Recognition`, `Original Image`, `Labs`).

---

## 4. Local-First Data Schema (`drift` SQLite)

Store all text and metadata in a single SQLite file (`journal.db`) and binary assets in `<app_data>/media/{photos,thumbs,audio,video}/<uuid>.<ext>`.

| Table | Key Columns | Purpose |
| :--- | :--- | :--- |
| `notebooks` | `id`, `name`, `cover_style_json`, `page_style_json`, `year_range`, `sort_order`, `created_at` | Stores Shelf notebooks & Cover/Page builder settings |
| `entries` | `id`, `notebook_id`, `entry_date`, `title`, `body_delta_json`, `body_plain`, `mood_id`, `weather_code`, `location_text`, `paper_theme`, `is_favorite`, `created_at`, `updated_at`, `deleted_at` | Core diary entries (`deleted_at` powers Recycle Bin; `body_plain` feeds FTS5 search) |
| `entry_media` | `id`, `entry_id`, `type` (`photo`/`video`/`audio`), `local_path`, `thumb_path`, `exif_taken_at`, `is_original`, `sort_order` | Links media attachments & powers Polaroid Gallery / Photo Calendar |
| `entry_comments` | `id`, `entry_id`, `body`, `created_at` | Timestamped follow-up notes/addendums shown under cards |
| `moods` | `id`, `label`, `icon_key`, `color_hex`, `score_value` (1–100), `sort_order`, `is_default` | Custom & default moods + numeric weight for Mood Score graph |
| `tags` & `entry_tags` | `id`, `name`, `color_hex` / `entry_id`, `tag_id` | Many-to-many tagging & filtering |
| `templates` | `id`, `name`, `description`, `category`, `content_delta_json`, `is_builtin` | Custom + built-in diary templates |
| `app_settings` | `key`, `value_json` | All Timeline Style, Diary Page Style, Theme, Font, Lock & Common Settings |

---

## 5. Dual-Model Token Budget & Execution Roadmap

### 5.1 Token Allocation Plan
- **GLM 5.4 (`103M tokens`):** Primary architect & full-stack builder for **Phases 0–6** (~84M planned + ~19M safety buffer for refactoring and cross-platform debugging).
- **GLM 5.3 (`5M tokens`):** Strictly reserved for **Phase 7** after GLM 5.4 completes feature work—used only for focused test hardening, diff-level bug fixes, Windows/Android edge-case polish, and release packaging.

| Phase | Model | Token Budget | Deliverables & Exit Gate |
| :--- | :--- | :--- | :--- |
| **Phase 0:** Scaffolding & Vintage Design System | GLM 5.4 | 6M | Flutter project (`windows` + `android`), folder structure, bundled 4-font kit, Light Parchment & Obsidian Dark themes, typography presets, `PROGRESS.md`. *Gate:* App launches cleanly on Windows & Android with live font/theme switcher. |
| **Phase 1:** Local DB, Models & Repositories | GLM 5.4 | 10M | `drift` schema + FTS5 index, seed data (8 moods, 4 built-in templates, 5 Inspiration categories), Riverpod providers, media file storage helper. *Gate:* CRUD + FTS5 unit tests pass. |
| **Phase 2:** Adaptive Shell & Timeline Feed | GLM 5.4 | 12M | 5-slot Android bottom bar + Windows left rail, Diary Timeline (`Classic` & `Axis` styles), month headers, card actions (favorite, comment modal, overflow), search overlay, `"A few days to return to"` backfill strip. *Gate:* Full feed & search working with mock/real entries. |
| **Phase 3:** Rich Editor, Media & Templates | GLM 5.4 | 18M | Full Entry Editor (`flutter_quill`), 7-tool bottom toolbar, Weather/Tags/Notebook/Location pickers, image compression + EXIF Date Recognition prompt, audio recorder/player, `Diary Templates` + `Inspiration` multi-select prompt builder. *Gate:* Create, format, attach photo/audio, and save entry end-to-end. |
| **Phase 4:** Calendar, Shelf & Book Spread | GLM 5.4 | 14M | Dual Calendar (Photo ↔ Mood toggle + jump to today), Multi-Year Day View (`2026`/`2025`/`2024` stack), **The Shelf** cloth covers, 2-tab **New Notebook Builder** (Cover + Pages live preview), Two-Page Book Reading Mode. *Gate:* Calendar toggle, multi-year view, and custom notebook creation work smoothly. |
| **Phase 5:** Review Analytics, Gallery & Customization | GLM 5.4 | 12M | Review tab (2×2 stats, streaks, Mood Changes chart + score, On This Day, Weather/Mood summary), Polaroid **Life in Pictures** gallery, Moods Manager (drag reorder + CRUD), Timeline Style / Diary Page Style / Common Settings / Recycle Bin. *Gate:* Every settings toggle updates live UI immediately. |
| **Phase 6:** Privacy Lock, Export & Drive Sync | GLM 5.4 | 12M | App Lock (3×3 Pattern canvas, PIN, Windows Hello / Android Biometrics), print-ready **PDF Export** (bundled vintage fonts + photos), `.txt` export, `.zip` backup/restore, optional Google Drive Auto Sync, plus **`HANDOFF_TO_5_3.md`**. *Gate:* Full feature freeze; backup/restore round-trip verified. |
| **Buffer (Phases 0–6)** | GLM 5.4 | 19M | Reserved for multi-file refactors, platform plugin conflicts (Windows vs. Android), and visual polish before handoff. |
| **Phase 7A:** Automated Tests & Static Analysis | GLM 5.3 | 1.5M | Run `flutter analyze`, fix warnings, add targeted unit/widget tests for DB migrations, streak math, Mood Score, and export. |
| **Phase 7B:** Surgical Bug Fixes & Platform Polish | GLM 5.3 | 2.0M | Diff-only fixes for Windows DPI/window resizing, keyboard shortcuts, Android keyboard insets, and dark-mode contrast checks. |
| **Phase 7C:** Release Packaging & Docs | GLM 5.3 | 1.5M | Android release APK/AAB signing setup, Windows installer (`msix` / Inno Setup script), final `README.md` & `CHANGELOG.md`. |

---

## 6. Token-Conservation Rules (Critical for 103M + 5M)

Follow these rules in every session so you never burn tokens on repeated context or runaway rewrites:

1. **Fresh Session Per Phase:** Start a new chat session for each phase (or sub-module). Never let a single thread grow past ~60k–80k tokens.
2. **Maintain `PROGRESS.md` (< 120 lines):** At the end of every phase, have GLM 5.4 update `PROGRESS.md` with: completed files, database schema version, known bugs, and the exact next task. Feed only `PROGRESS.md` + `JOURNAL_APP_MASTER_PLAN.md` + the 3–5 files needed for the current phase.
3. **Clean Feature-First Directory Layout:** Keep files small (< 300 lines each) under `lib/core/` (`theme`, `db`, `storage`) and `lib/features/` (`timeline`, `editor`, `calendar`, `shelf`, `templates`, `review`, `gallery`, `settings`, `security`, `export`) so models only read the exact feature folder they are editing.
4. **Gate Every Phase with CLI Checks:** Run `flutter analyze` and `flutter test` locally after each phase and paste **only the error lines** (never full build logs) back to the model.
5. **Protect GLM 5.3's 5M Budget:** Before switching from GLM 5.4 to GLM 5.3, have GLM 5.4 generate `HANDOFF_TO_5_3.md` listing the exact remaining bug list, file paths, and line numbers. Restrict GLM 5.3 to **small, targeted patches**—no architecture changes or full-file rewrites.

---

## 7. Ready-to-Use Starter Prompts

### Prompt 1 — Kick off Phase 0 with GLM 5.4
```text
You are the lead Flutter architect building our local-first vintage journal app for Windows Desktop and Android.
Read JOURNAL_APP_MASTER_PLAN.md carefully.

Start with Phase 0 ONLY:
1. Define the feature-first folder structure under lib/core/ and lib/features/.
2. Write pubspec.yaml with all required dependencies and asset declarations for the 4 bundled Google Fonts (IM Fell English, Baskervville, Sorts Mill Goudy, Old Standard TT).
3. Implement lib/core/theme/ with:
   - Light Mode (Parchment) and Dark Mode (Obsidian Matte) ThemeData
   - All 4 vintage font presets (Antique Press default, 19th-Century Print, Warm Bookshop, Full Heirloom)
   - Book-cloth color swatches
4. Build a minimal demo home screen that lets me test switching Light/Dark mode and all 4 font presets live on Windows and Android.
5. Create PROGRESS.md summarizing what was created and the exact next step for Phase 1.

Keep every file modular (< 300 lines) and ensure zero flutter analyze warnings.
```

### Prompt 2 — Handoff Prompt for GLM 5.3 (Phase 7)
```text
You are executing Phase 7 (Final QA, Surgical Bug Fixes & Release Packaging) within a strict 5M token budget.
Read HANDOFF_TO_5_3.md and PROGRESS.md first.

Rules:
- Do NOT refactor architecture or rewrite working modules.
- Read only the specific files referenced in each issue.
- Output minimal, exact diffs or targeted file edits.
- Work through items in order: (7A) flutter analyze + missing unit tests -> (7B) listed Windows/Android UI bugs -> (7C) Android AAB + Windows installer packaging scripts.

Confirm the first 3 issues from HANDOFF_TO_5_3.md and fix them now.
```
