# CLAUDE.md

This file is the authoritative reference for working on KwikLook. Keep it current: when
something here turns out wrong or a new pitfall is found, update it in the same change.
Detail lives in `docs/`, read when needed: keep this file short, it is loaded every session.

## Project Overview

**KwikLook** shows a quick preview of the file selected in Dolphin when you press Space, for KDE Plasma 6 users (like Quick Look on macOS). Wayland only: X11 sessions aren't a target (decided 2026-11-26); don't spend effort on X11 paths.

**Goal:** look at a file without opening an application: instant, keyboard-driven, looking like a native Breeze window. Done means the common types (pictures, text, PDF, media, office files) preview well and the Dolphin hook survives Dolphin updates.
**Philosophy:** Simplicity and native Plasma behaviour. Every feature must justify its existence.
**Stack:** C++20, Qt 6, KDE Frameworks 6, Kirigami (+ Kirigami Addons if used), QML, CMake with
ECM. Project version `0.9.0` (single source: `project(... VERSION ...)` in `CMakeLists.txt`).
**App ID:** `io.github.strandzen.KwikLook` (desktop file, metainfo, D-Bus names). Never `org.kde.*`.
**Licence:** GPL-2.0-or-later (decided 2026-11-28, like Dolphin; releases up to 0.8.2 were GPL-3.0-or-later), except the Dolphin hook: `src/dolphin/`, `tests/dolphin/`, `tst_dolphinsymbols`, `tst_hookguard` and the hook's plugin JSON stay GPL-3.0-or-later (KDEGlance-based). New files: GPL-2.0-or-later, in those places GPL-3.0-or-later. Code shared with the hook (`src/core/openkey.h`, `dbusnames.h`) may go into it as GPL-2.0-or-later; never the other way. Texts in `LICENSES/`.
**Credit:** the Dolphin hook is based on KDEGlance (`comp/KDEGlance`, GPL-3.0-or-later,
https://github.com/AlexGraveler/KDEGlance). Ported files keep KDEGlance's
`SPDX-FileCopyrightText` line next to ours; the README's Credits section names it.

Planned work lives in [Todo.md](Todo.md); user-visible changes in [CHANGELOG.md](CHANGELOG.md).
Reference projects to compare against live in [comp/](comp/README.md).

---

## Working rules (for Claude)

- **Ask, don't guess.** The user prefers too many questions over too few. When a choice is the
  user's (UX, scope, wording, what to remove, defaults), ask before acting. When asking, give a
  recommendation and say why.
- **Verify APIs, don't guess them.** Check Qt/KF6/Kirigami names against the installed headers and
  QML modules (`/usr/include/qt6`, `/usr/include/KF6`, `/usr/lib/qt6/qml`) before using them.
  Several pitfalls came from plausible-looking APIs that don't exist or behave differently.
- **Measure before optimising, test before claiming.** Time the slow path, reproduce the bug,
  then fix. Say what was verified and how, and what wasn't.
- **Never touch the user's real setup while testing.** See Safety below and Verification.
- **Commits:** Conventional Commits (`feat:`, `fix:`, `docs:`, `chore:`, `refactor:`, `test:`).
  Commit and push only when the user asks. Git identity: `strandzen <strandzen@gmail.com>`.
- **Todo.md:** open tasks are grouped by priority (High / Medium / Low), not feature area. When
  adding a task, ask which priority (or section) it belongs in. When a task is done, move it to
  `Done.md` (“Completed”, grouped by feature area) instead of marking it done in place. Both are
  local only (not in git).
- **CHANGELOG.md:** add a line under `## [Unreleased]` for every user-visible change, written for
  users (what changed for them), not for developers.
- **comp/:** reference projects, read-only and not committed. See [comp/README.md](comp/README.md).
- **Writing style:** in `README.md`, no em dashes (—); use regular dashes (-). User-facing text
  (UI strings, README, notifications) in plain language: say what happens, not how it's built.
  UI strings use typographic quotes (“Applications”).

### Safety

This is the user's daily machine (KDE Plasma on Wayland). Nothing here may cost them their
session, their files or their accounts.

- **Session-critical processes:** never restart, kill or replace KWin
  (`plasma-kwin_wayland.service`, `kwin_wayland --replace`): it can hard-lock the session.
  Code that runs inside KWin (effects, scripts) only reloads on log out / log in; say so and
  let the user do it. Restarting plasmashell (`systemctl --user restart plasma-plasmashell`)
  is safer but still closes open popups and widgets: ask first.
- **Root and system files:** no `sudo` (installs, `/usr`, `/etc`, system services) unless the
  user asks for that step. Never write to `/etc` or system config; ship a snippet or file and let
  the user enable it. Installing goes through the package manager or `cmake --install`, when asked.
- **The user's own files and settings:** don't edit dotfiles or other apps' config. Tests and
  experiments use QStandardPaths test mode, a throwaway `HOME`, a private D-Bus session and a
  nested compositor. Before deleting or overwriting anything outside the build directory, look at
  it; user files go to the Trash. Never use a bare file name with APIs that resolve it into
  standard folders (`KDesktopFile`, `KSharedConfig`): use absolute scratch paths.
- **Screen and privacy:** screenshots only of the nested session (private bus); if a capture turns
  out to show the real desktop, delete it unseen and say so.
- **Running untrusted code:** don't execute downloaded binaries, AppImages or install scripts
  unless the user asked; test with stand-ins (a fake script, a local file) instead.
- **Outward-facing actions:** pushing, tagging, releases, package uploads (AUR), issue or PR
  comments and anything else others can see happen only when the user asks, each time.
- **Git:** no force-push, history rewrite, `reset --hard`, branch or tag deletion unless asked.
  Rewriting published history breaks tarball checksums and other people's clones.
- **Secrets:** never put tokens, passwords or keys in the repository, logs or commit messages. If
  a step needs one (an SSH key passphrase, a login), the user runs that step.
- **Network:** don't hammer external services in loops (APIs have rate limits); cache what's
  fetched while testing.
- **Background processes:** stop what you started (test daemons, nested sessions, watchers);
  never kill processes you didn't start.

### Behavioral principles (from Karpathy's observations on LLM coding)

1. **Think before coding.** State assumptions. If there are several interpretations, surface them;
   if something is unclear, stop and ask. Push back when a simpler approach exists.
2. **Simplicity first.** Minimum code that solves the problem. No speculative features,
   abstractions for single use, or configurability nobody asked for.
3. **Surgical changes.** Touch only what the request needs. Match the existing style. Mention
   unrelated dead code instead of deleting it; remove only what your change made unused.
4. **Goal-driven execution.** Turn tasks into verifiable goals; for multi-step work, state a short
   plan with how each step is checked. Loop until verified.

---

## Build Commands

```bash
# Configure + build (dev: Debug, exports compile_commands.json)
cmake --preset dev
cmake --build --preset dev

# Tests
ctest --test-dir build/dev --output-on-failure

# Install
sudo cmake --install build/dev

# Release build
cmake --preset release && cmake --build --preset release

# CI: .github/workflows/ci.yml builds (release + dev) and runs ctest in an Arch container
# on every push and weekly (Mondays: tst_dolphinsymbols against the newest Dolphin, Dolphin
# installed there and KWIKLOOK_REQUIRE_DOLPHIN=1; plus, weekly or by hand only,
# tests/dolphin/check-dolphin-api.py against Dolphin's development branch); only the smoke tests
# (tst_qmlsmoke_*) get one retry, for the known Qt 6.12 crash; crash reports: KCrash in main.cpp, bug form in .github/ISSUE_TEMPLATE/

# Stress tests (stress/README.md): sanitizer build + fast switching in a nested session,
# and libFuzzer targets for the parsers (clang)
cmake --preset asan && cmake --build --preset asan && stress/run-nested.sh switching.sh 30
cmake --preset fuzz && cmake --build --preset fuzz && stress/fuzz/run.sh 600

# Clean rebuild
rm -rf build/ && cmake --preset dev && cmake --build --preset dev

# Lint / syntax-check QML (qmllint knows the module when given the build dir)
qmllint -I build/dev/src qml/<File>.qml
QT_QPA_PLATFORM=offscreen QML_IMPORT_PATH=build/dev/src timeout 5 qml6 qml/<File>.qml; echo $?
#   124 = ran until the timeout (fine), 2 = real error. A Page/Item root reports "Did not load
#   any objects" (2) without being wrong. Syntax only: still test live.
```

**When releasing:** follow [docs/releasing.md](docs/releasing.md) (version, changelog, metainfo, tag, PKGBUILD, AUR).

---

## Repository Layout

| Path | Contents |
|------|----------|
| `src/core/` | Pure C++ logic, no Qt Quick |
| `src/gui/` | Qt Quick backend classes (models, windows) |
| `src/dolphin/` | The Dolphin hook plugin (runs inside Dolphin; Qt Widgets, no QML) |
| `src/previewaction/` | “Preview” in the context menu of files (a KIO file-item action plugin; also loaded by plasmashell) |
| `src/sandbox/` | `kwiklook-sandbox`: runs converters locked down (Landlock + seccomp; no Qt) |
| `src/cards/` | `kwiklook-cards.so`: contacts and events as cards; the only code linked against KContacts / KCalendarCore (both optional) |
| `src/archive/` | `kwiklook-archive`: lists an archive, or hands over a book's files (`--files`), with libarchive, run in `kwiklook-sandbox` (no Qt) |
| `qml/` | All QML files (top level, wired in with `qt_add_qml_module`) |
| `stress/` | Stress tests: `switching.sh` (run by `run-nested.sh` in a nested session), `fuzz/` (libFuzzer targets, `run.sh`); reports in `stress/reports/` (not in git) |
| `tests/` | Unit tests (`tst_*.cpp`), QML smoke tests (`tst_qmlsmoke_<topic>.cpp`: window, pictures, text, pdf, media, fonts; shared helpers in `qmlsmoke.h` (`MainWindow::open()`) and `testfiles.h` (`writeFile()`, for every test); each class gets a fresh viewer, so a test can't lean on what the one before it left: wait for the file's own state, not a view type the previous file may have had too); `tests/dolphin/` the hook against KDEGlance's mock Dolphin; `run-with-bus.sh` runs a test on a private bus with scratch XDG folders (state too; extra arguments = test functions: the hook test's `-garbage` / `-crashed` runs) |
| `data/` | Desktop file, metainfo, icons, notifyrc, D-Bus service files; `kwin/` the KWin script |
| `po/` | `Messages.sh` (extracts the strings; no template or translations yet: run it to make `kwiklook.pot`); reviewed translations would go in `po/<lang>/` |
| `packaging/arch/` | PKGBUILD |
| `docs/` | Detail for working on the code: architecture, pitfalls, manual checklist, releasing |
| `comp/` | Reference projects (read-only, gitignored) |

## Architecture

Every class and QML file, the D-Bus interface and the Dolphin hook in detail:
[docs/architecture.md](docs/architecture.md). Look up the entry of what you change there (grep the
class or file name) and keep it current.

- **One background process**, `kwiklook`, owns `io.github.strandzen.KwikLook` on the session bus
  and stays when its window closes; started by D-Bus (`--service`). After 15 idle minutes it
  restarts itself to free memory.
- **`Viewer`** (`src/gui/viewer.*`) holds the file list and the current file, is the D-Bus object
  (`/Viewer`, described by hand in `data/io.github.strandzen.KwikLook.Viewer.xml`) and the QML
  singleton. File details (`FileInfo::read()`) are read off the main thread; a generation counter
  drops late ones; a switch changes everything in one step (`showCurrent()`).
- **`viewFor()`** (`src/core/fileinfo.*`) picks the QML view; `qml/Main.qml` loads it and owns the
  frame, the keys, zoom and search (a view takes part by having `zoomBy()`, `findNext()`,
  `sidebarAvailable`, `bottomBarHeight`, `ready`).
- **Converters and archive readers are locked in**: LibreOffice and `kwiklook-archive` (archives, books) run only
  through `SandboxRun` → `kwiklook-sandbox` (Landlock + seccomp). No sandbox: no preview, never
  unsandboxed. QML loads nothing from the network (`OfflineNetworkFactory`).
- **The Dolphin hook** (`src/dolphin/`) runs inside Dolphin and calls private functions looked up by
  name (`dolphinsymbols.h`); `selfCheck()` and `HookGuard` turn it off when they misbehave. It must
  never block or crash Dolphin. “Preview” in context menus: `src/previewaction/`.
- **Window placement**: a KWin script (`data/kwin/kwiklook-placement.js`) loaded at runtime asks
  `Viewer::Placement()`.

---

## Key Conventions

### Threading
- Blocking work (file parsing, hashing, scanning, process runs) goes through `QtConcurrent::run`
  and returns via `QFutureWatcher::finished` on the main thread.
- Never touch model data from worker threads. A generation counter drops results from work
  started before a refresh.
- Large lists (thousands of rows): filter/sort/merge off the main thread; no per-row lookups
  (theme icons, regexes, scans of another list) in a loop. Use hashes.

### Files and settings
- User files are moved to the Trash (`KIO::trash()` / `QFile::moveToTrash()`), never removed.
  Connect `KJob::result()` before `start()`.
- Settings through KConfig XT (`.kcfg` + `.kcfgc`); a QML singleton wraps it. Several processes
  (app, daemon, tray widget) mean several caches: re-read with `reparseConfiguration()` /
  `load()` and tell the others over D-Bus.
- Per-item data keyed by something stable (file name, id), and kept in its own config group.

### QML and UI
- Stock Kirigami controls and theme colours only; no custom palettes or borders. Every window:
  `Kirigami.Theme.colorSet: Kirigami.Theme.Window` + `Kirigami.Theme.inherit: false`.
- Keep it quiet: dim secondary text (`Kirigami.Theme.disabledTextColor`), one metadata line
  instead of chips, a primary action plus a `⋯` menu, passive notifications or
  `Kirigami.InlineMessage` instead of dialogs. Modals only for destructive or blocking choices.
- Master-detail pages: a View-coloured list pane, a centred details column capped in width,
  "About" and "Details" sections (`Kirigami.ListSectionHeader` + key/value `GridLayout`).
- Animated show/hide: `visible: opacity > 0` + `Behavior on opacity`.
- Use one bulk `itemData(row)` call for a detail pane instead of many per-role reads.
- Visual rules (decided 2026-11-24, the visual review in Todo.md):
  - One surface per job: content (text, pages, pictures, lists of the file's contents) on the
    View colour; panels around it (sidebars, the info panel, edit bars) on the Window colour,
    with a `Kirigami.Separator` between.
  - Every panel has a heading row with a separator under it.
  - List rows span the panel's whole width; indentation goes inside the row, and the
    highlight fills the row.
  - Floating labels (zoom, position, page number) share one look and fade the same way. Position and zoom share one box in the bottom-right corner, its corners nested in the window's (decided 2026-11-25).
  - Nothing flashes: the old view stays until the new one is ready; busy indicators only
    after about 300 ms.
  - Secondary information (sizes, dates, counts) dimmed, everywhere.

### i18n
- QML `i18n()` / `i18np()` / `i18nc()`; C++ `i18n()` from KI18n. Pass arguments to `i18n()`
  itself (`i18n("Got %1", n)`), never `i18n("Got %1").arg(n)`.
- New source files with strings go into `po/Messages.sh`.
- Unreviewed machine drafts stay out of `po/`: fuzzy entries are never shown at runtime.

### D-Bus
- Names derive from the app ID (`io.github.strandzen.KwikLook.<Part>`). Service files use the
  section name `[D-BUS Service]` exactly.

---

## Verification

1. Build with zero errors, `ctest` all green.
2. QML: `qmllint` on every changed file.
3. Visual checks without the user's desktop:
   - Small pieces: render a scratch QML file offscreen and `grabToImage()` it
     (`QT_QPA_PLATFORM=offscreen QT_QPA_PLATFORMTHEME=kde QT_QUICK_CONTROLS_STYLE=org.kde.desktop`).
   - Whole windows: a nested compositor on a private bus, and only then a screenshot tool:
     `dbus-run-session -- kwin_wayland --virtual --width 1500 --height 950 --exit-with-session <script>`.
     Without the private bus, `spectacle` reaches the user's real session and captures their
     screen. Check the image size matches the virtual screen before looking at it.
4. End-to-end runs of code that writes files (installs, menu entries): a throwaway `HOME`
   (`env -i HOME=<scratch> ... dbus-run-session -- <program>`), so nothing lands in the user's
   folders.
5. [docs/checklist.md](docs/checklist.md): the manual checklist for what tests can't cover.

---

## Known Pitfalls

135 of them, with the evidence, in [docs/pitfalls.md](docs/pitfalls.md). **Before changing something,
read its section there** (or grep for the API name); add new ones there.

| Section | Read it before touching |
|---------|-------------------------|
| QML and controls | any `qml/` file |
| C++, settings, D-Bus, build | singletons, KConfig, D-Bus calls, menus, CMake, memory |
| Window, Breeze and KWin | the frame, shadow, window placement, the KWin script |
| Text, Markdown and books | TextView, Contents, Markdown, EPUB |
| PDF | PdfView, PdfContents, anything that changes a loading image's source |
| Pictures, media, thumbnails, archives, office | ImageView, thumbnails, converters in the sandbox |
| Testing and debugging | writing or running tests, nested sessions, stress runs |

The ones that cost the most when forgotten:

- Run tests through `ctest`, never `build/dev/bin/tst_*` directly: that opens windows on the user's desktop.
- Nested sessions need a private bus and a scratch `XDG_CONFIG_HOME`, or they reach the user's session and settings.
- Tests never call `KIO::trash()`: it uses the disk's real Trash whatever test mode says.
- Cancelling a loading image can crash Qt 6.12: don't change `source` / `sourceSize` in quick succession.
- `WheelHandler` needs `acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad` on Wayland.
- Change TextView's highlighter rules only after the new text is in (`updateRules()`).
- A `QML_SINGLETON` must not be default-constructible, and `create()` must set `CppOwnership`.
