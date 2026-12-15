Delta: LibKa0s v1.133.0 -> v1.134.0

Written before the copy. The payload comes from the tag, never from the sibling tree: `git -C ../LibKa0s archive v1.134.0 LibKa0s testkit tools`, tag object `e977ef52`, commit `a7d4b3a8`. The tag is **local only** (`git -C ../LibKa0s ls-remote --tags origin v1.134.0` prints nothing): it was cut on LibKa0s's `feat/2026-12-15-fade-fold-marker` for the fade and folded-marker run and is pushed only at that run's finalize. The run is item FF-1 of Ka0sAddonsCommonTasks `docs/2026-12-15-FADE_AND_FOLDED_MARKER/` (M2), on KickCD's `feat/2026-12-15-fade-fold-marker`, following `/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.30.0) with no owner interview and no GitHub writes.

## Step 0 Pre-flight
- Newest single-tag bundle: `2026-12-14-v1.133.0`, line 1 `Delta: LibKa0s v1.132.0 -> v1.133.0`. Result: ok, no base correction.

## 3a Base
- `CLAUDE.md:44` -> `Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.133.0 (MIT).` before the copy.
- Range: `git -C ../LibKa0s log --oneline v1.133.0..v1.134.0`: `dad7f028` (LK-FOLD), `0605e005` (LK-FADE), `c3d7a6a8` (LK-REV), `fda63234`, `c80e28ef`, `a7d4b3a8` (LK-REL), plus the merge `c0f12ea0` and `dae90103` (releasing.md). `git -C ../LibKa0s diff --stat v1.133.0 v1.134.0 -- LibKa0s testkit`: 15 files, 932 insertions(+), 44 deletions(-).

## 3b/3c Per-file minors

| File | old | new |
|---|---|---|
| `WidgetsFade.lua` | (new) | `FADE_MINOR = 1` |
| `WidgetsHeader.lua` | `HEADER_MINOR = 5` | `HEADER_MINOR = 6` |
| `WidgetsCopyWindow.lua` | `COPY_MINOR = 8` | `COPY_MINOR = 9` |
| `OptionsAppearance.lua` | `APPEARANCE_MINOR = 8` | `APPEARANCE_MINOR = 9` |
| `OptionsSkinPicker.lua` | `PICKER_MINOR = 13` | `PICKER_MINOR = 14` |
| `DebugLog.lua` | `MINOR = 24` | `MINOR = 25` |
| `ExportWindow.lua` | `WINDOW_MINOR = 1` | `WINDOW_MINOR = 2` |
| `PerfPanel.lua` | `PANEL_MINOR = 14` | `PANEL_MINOR = 15` |
| `SimPanelRender.lua` | `RENDER_MINOR = 7` | `RENDER_MINOR = 8` |
| `IconBrowser.lua` | `BROWSER_MINOR = 4` | `BROWSER_MINOR = 5` |
| `WaypointArrow.lua` | `MINOR = 4` | `MINOR = 5` |

`WidgetsFade.lua` is new, loaded by `LibKa0s.xml` after `WidgetsFramePick.lua`; KickCD's harness derives its file list from that XML (`tests/run.lua:55`), so no loader line moves. No file removed, no `NEEDS_*` floor raised.

## 3d Diffs
Before the copy, `diff -rq --strip-trailing-cr <extract>/LibKa0s libs/LibKa0s` (less undeclared media): the eleven files above plus `LibKa0s.xml` differ, `WidgetsFade.lua` only in the extract. `diff -rq <extract>/testkit tests/_kit`: `README.md`, `framework.lua`, `mock_base.lua`. After the copy both content diffs are empty. No `Only in libs/LibKa0s` line, so nothing is deleted.

## 3e Consumption map
`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' core modules settings locales defaults`: Bus, Compat, Core, DebugLog, Env, Glow, Launcher, Lifecycle, Media, Options, Perf, Pool, Schema, Sim, Skin, Slash, Widgets. Every moved major is consumed (Widgets, Options, DebugLog, Perf, Sim, Export through the console); IconBrowser and WaypointArrow are not drawn by KickCD.

## 3f Kit revision
`Kit.VERSION` 75 -> 76 (`mock_base.lua` sets `LIBKA0S_FADE_MODE = "instant"`). `grep -rnE 'KIT_VERSION|MODULES\.' tests --include='*.lua' | grep -v /_kit/` pins nothing, so no re-pin.

## 3g Contract delta
- **Options** (OptionsAppearance 9): a new instance member, `FadeRows`. KickCD's degraded Options stub (`settings/OptionsSetup.lua`) must carry every live member (`tests/test_surface_parity.lua`, *the Options stub carries every member the host calls*), which went red on the copy. **Blocker**, fixed in the re-vendor commit: the stub answers `FadeRows` with an empty row list.
- **DebugLog** (25), **Perf** panel (15), **Sim** panel render (8), **Export** window (2), copy window (9): each window now routes through the fader, and its `IsShown` answer is LOGICAL (false from the start of a fade-out). KickCD reads `NS.DebugLog:IsShown()` at `settings/General.lua:167` (the Debug console row's get) and `core/PerfSetup.lua:221` (the capture's console reveal); both want the logical answer, so neither changes.

## 3h Unrecorded vendored tags
None: v1.133.0 has its bundle (`2026-12-14-v1.133.0`).

## 3i Icon declaration
Unchanged (16 names). The fade draws no icon; the fold marker is a FontString. The prune keeps the same files (`git status` shows no icon change). No `LibKa0s sounds:` line; no sound ships, as before.

## 3j Tests that assume the whole icon folder
Unchanged from the v1.133.0 bundle. No blocker.
