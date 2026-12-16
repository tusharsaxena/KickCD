Delta: LibKa0s v1.134.0 -> v1.135.0

Written before the copy. The payload comes from the tag, never from the sibling tree: `git -C ../LibKa0s archive v1.135.0 LibKa0s testkit tools`, commit `ec4c6d03`. The tag is **local only**: it was cut on LibKa0s's round 8b branch and is pushed only at that run's finalize. The run is item R8B-RV1 of Ka0sAddonsCommonTasks `docs/2026-12-15-OWNER_FEEDBACK_ROUND8/` (R8B), on KickCD's `feat/2026-12-16-owner-feedback-r8b`, following `/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.31.2) with no owner interview and no GitHub writes.

## Step 0 Pre-flight
- Newest single-tag bundle: `2026-12-15-v1.134.0`, line 1 `Delta: LibKa0s v1.133.0 -> v1.134.0`. Result: ok, no base correction.

## 3a Base
- `CLAUDE.md:44` -> `Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.134.0 (MIT).` before the copy.
- Range: `git -C ../LibKa0s log --oneline v1.134.0..v1.135.0`: `c6f27cd2` (R8B-LK1, a locked window hides its resize grip), `07386942` and `ec4c6d03` (R8B-LK2, the release). `git -C ../LibKa0s diff --stat v1.134.0 v1.135.0 -- LibKa0s testkit`: 4 files, 103 insertions(+), 41 deletions(-).

## 3b/3c Per-file minors

| File | old | new |
|---|---|---|
| `Core.lua` | `MINOR = 21` | `MINOR = 22` |
| `Widgets.lua` | `MINOR = 32` | `MINOR = 33` |
| `WidgetsHeader.lua` | `HEADER_MINOR = 6` | `HEADER_MINOR = 7` |
| `OptionsComposeMaster.lua` | `MASTER_MINOR = 3` | `MASTER_MINOR = 4` |

No file added or removed, no `NEEDS_*` floor raised.

## 3d Diffs
Before the copy, `diff -rq --strip-trailing-cr <extract>/LibKa0s libs/LibKa0s` (less undeclared media): the four files above. `diff -rq <extract>/testkit tests/_kit`: empty. After the copy both content diffs are empty. No `Only in libs/LibKa0s` line, so nothing is deleted.

## 3e Consumption map
`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' core modules settings locales defaults`: Bus, Compat, Core, DebugLog, Env, Glow, Launcher, Lifecycle, Media, Options, Perf, Pool, Schema, Sim, Skin, Slash, Widgets. Every moved major (Core, Widgets, Options) is consumed.

## 3f Kit revision
`Kit.VERSION` 76 -> 76 (unchanged). `grep -rnE 'KIT_VERSION|MODULES\.' tests --include='*.lua' | grep -v /_kit/` pins nothing.

## 3g Contract delta
- **Core 22**: `MakeResizable`'s `opts.isLocked`, `grip:Sync()`, `grip:IsLocked()`, `lib.SyncResizeGrips([owner])`. Additive. KickCD calls `MakeResizable` nowhere and builds no grip of its own (`grep -rnE "MakeResizable|resizeGrip|StartSizing|opts.resize|SetResizable|gripShown|SetGrip" core modules settings`: no hit). Its `core/CoreSetup.lua` stub publishes onto `NS`, not a copy of the Core library table, so the releasing.md step 8 duty (a Core stub adds `SyncResizeGrips`) does not apply.
- **Widgets 33**: `Footer`'s inset follows its resize grip. KickCD builds no `W.Footer`. Not a blocker.
- **WidgetsHeader 7**: `Fold` keeps a locked grip hidden on expand. KickCD builds no `W.Fold`. Not a blocker.
- **OptionsComposeMaster 4**: the PLAIN *Lock frame* tooltip reads "Stop the frame being dragged or resized." KickCD's master block sets `lockIsPreview = true` (`settings/General.lua:101`), so its row keeps `LOCK_PREVIEW_TIP`, unchanged. No suite pins Core 21, Widgets 32, WidgetsHeader 6, OptionsComposeMaster 3 or the old sentence (`grep -rn "Stop the frame" tests core settings modules`: no hit). Nothing to re-pin.

## 3h Unrecorded vendored tags
None: v1.134.0 has its bundle (`2026-12-15-v1.134.0`).

## 3i Icon declaration
Unchanged (16 names). The prune keeps the same icon files (`git status` shows no icon change). No `LibKa0s sounds:` line; the prune removes the tag's sound files as before.

## 3j Tests that assume the whole icon folder
Unchanged from the v1.134.0 bundle. No blocker.
