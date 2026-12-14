Delta: LibKa0s v1.132.0 -> v1.133.0

Written before the copy. The payload comes from the tag, never from the sibling tree: `git -C ../LibKa0s archive v1.133.0 LibKa0s testkit tools`, tag object `3607ab4c`, commit `07813e50`. The tag is **local only** (`git -C ../LibKa0s ls-remote --tags origin v1.133.0` prints nothing): it was cut on LibKa0s's `feat/2026-12-13-issue-batch` for the M6 minimize rollout and is pushed only at that run's finalize. The run is item RV133-KC of Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/` (M6, `M6_MINIMIZE_ROLLOUT.md`), on KickCD's `feat/2026-12-13-issue-batch`, following `/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.30.0) with no owner interview and no GitHub writes.

## Step 0 Pre-flight
- Newest single-tag bundle: `2026-12-13-v1.132.0`, line 1 `Delta: LibKa0s v1.131.1 -> v1.132.0`. Result: ok, no base correction.

## 3a Base
- `CLAUDE.md:44` -> `Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.132.0 (MIT).`
- `diff -rq <v1.132.0 extract>/LibKa0s libs/LibKa0s`, less the pruned `media/icons` and `media/sounds`: empty. `diff -rq <v1.132.0 extract>/testkit tests/_kit`: empty. The payload matches the claimed tag.
- Range: `git -C ../LibKa0s log --oneline v1.132.0..v1.133.0` gives four commits, all LK-139: `183b1cdf` (characterization), `cd765532` (the console fold, DebugLogWindow minor 6), `39231f1e` (v1.133.0), `07813e50` (the release record). `git -C ../LibKa0s diff --stat v1.132.0 v1.133.0 -- LibKa0s testkit`: 1 file, `LibKa0s/DebugLogWindow.lua`, 93 insertions(+), 10 deletions(-).

## 3b/3c Per-file minors

| File | old | new |
|---|---|---|
| `DebugLogWindow.lua` | `WINDOW_MINOR = 5` | `WINDOW_MINOR = 6` |

No file added or removed. Every other minor unchanged. CHANGELOG `## v1.133.0 — 2026-12-14`: "No payload file is added, no major is new, and no `NEEDS_*` floor rises."

## 3d Diffs
Before the copy, `diff -rq <extract>/LibKa0s libs/LibKa0s` (less undeclared media): only `DebugLogWindow.lua` differs. `diff -rq <extract>/testkit tests/_kit`: empty. No `Only in libs/LibKa0s` line, so nothing is deleted.

## 3e Consumption map
`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' core modules settings locales defaults`: Bus, Compat, Core, DebugLog, Env, Glow, Launcher, Lifecycle, Media, Options, Perf, Pool, Schema, Sim, Skin, Slash, Widgets. The moved major, DebugLog, is consumed (`core/DebugLogSetup.lua` wires the console).

## 3f Kit revision
`Kit.VERSION = 75` in both the tag and `tests/_kit/framework.lua`; the kit did not move.

## 3g Contract delta
- **DebugLog** (DebugLogWindow 6): the console's title bar passes `HeaderButtons` the stock `spec.minimize` with one `W.Fold`; the order becomes Copy | Clear | minimize | settings | close, Clear and Copy one slot further in (-78, -102), and two frame fields appear (`f.fold`, `f.minimizeButton`). The fold is session-only (no `get`/`set`), folds in combat (no secure children). The copy window and the sim step panel take no mark.
- KickCD pins: `grep -rnE 'titleBarOffsets|DebugLogWindow|MODULES\.|KIT_VERSION|-54|-78' tests --include='*.lua' | grep -v /_kit/` is empty, so no offset, order or minor re-pin. `tests/test_sim_panel_header.lua` pins the step panel's gear and close only, which did not move.
- The new mark draws two library icons, `minimise` and `expand` (`WidgetsHeader.lua` `buildMinimize`, `setArt`), that no `NS.Icon` call of KickCD's names. `tests/test_mediasetup.lua`'s *library-drawn marks are declared* case listed close, copy and clear; it is re-pinned to include minimise and expand (3i).

**Blockers:** none.

## 3h Unrecorded vendored tags
None: v1.132.0 has its bundle (`2026-12-13-v1.132.0`).

## 3i Icon declaration
`CLAUDE.md:45` gains `expand` and `minimise` (16 names), because the console now draws them for this addon; with the old line the prune removed both and the mark would have drawn blank. The prune: `prune-icons: .: 16 icon(s) declared; kept 19 file(s)`; `libs/LibKa0s/media/icons/expand.tga` and `minimise.tga` are added. Both are Open Iconic marks (the folder's `CREDITS.txt` names only `dash.tga` as non-Open-Iconic), so the README credit line names the console's minimize and expand buttons under Open Iconic. No `LibKa0s sounds:` line; no sound ships, as before.

## 3j Tests that assume the whole icon folder
Unchanged from the v1.132.0 bundle. No blocker.
