Delta: LibKa0s v1.138.0 -> v1.139.0

Written before the copy. The payload comes from the tag, never from the sibling tree: `git -C ../LibKa0s archive v1.139.0 LibKa0s testkit tools`, commit `d4f23162`. The tag is **local only** (`git -C ../LibKa0s ls-remote --tags origin v1.139.0` prints nothing): it was cut on LibKa0s's `feat/2026-12-22-ir-followups` and is pushed only at that run's finalize. The run is item FU-RV-KickCD of Ka0sAddonsCommonTasks `docs/2026-12-22-IR_FOLLOWUPS/`, on KickCD's `feat/2026-12-22-ir-followups`, following `/dev-copilot:wow-revendor-libka0s` non-interactive: no owner interview and no GitHub writes.

## Step 0 Pre-flight
- Newest single-tag bundle: `2026-12-22-v1.138.0`, line 1 `Delta: LibKa0s v1.137.0 -> v1.138.0`; the provenance line at `9e15e92^` (the parent of its re-vendor commit, IR-RV-KickCD) named v1.137.0. Result: ok, no base correction.

## 3a Base
- `CLAUDE.md:44` -> `Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.138.0 (MIT).` before the copy.
- Last payload commit `git log -1 -- libs/LibKa0s tests/_kit`: `9e15e92` (IR-RV-KickCD), whose line names v1.138.0; `git log 9e15e92..HEAD -- CLAUDE.md` lists nothing. The two agree. `diff -rq --strip-trailing-cr` of the v1.138.0 extract against both payloads is empty apart from the undeclared icons, sounds and Forever files the earlier prune removed. Base v1.138.0.
- Range: `git -C ../LibKa0s log --oneline v1.138.0..v1.139.0`: 9 commits (FU-LK-VB, FU-LK-POOL, FU-LK-KEEP, FU-LK-163, FU-LK-TIPFONT, FU-LK-REV, FU-LK-REL x3). `git -C ../LibKa0s diff --stat v1.138.0 v1.139.0 -- LibKa0s testkit`: 9 files changed, 2153 insertions(+), 186 deletions(-), all under `LibKa0s/`; the kit did not move.

## 3b/3c Per-file minors

Every file in the tag's `LibKa0s.xml`, listed where old and new differ (`LibKa0sForever.xml`'s files did not move):

| File | old | new |
|---|---|---|
| `TooltipBlock.lua` | `MINOR = 4` | `MINOR = 5` |
| `TooltipBlockRoles.lua` | `ROLES_MINOR = 1` | `ROLES_MINOR = 2` |
| `WidgetsReorder.lua` | `REORDER_MINOR = 8` | `REORDER_MINOR = 9` |
| `WidgetsReorderPool.lua` | `POOL_MINOR = 1` | `POOL_MINOR = 2` |
| `WidgetsVirtualBand.lua` | `BAND_MINOR = 1` | `BAND_MINOR = 2` |
| `ExportWindow.lua` | `WINDOW_MINOR = 3` | `WINDOW_MINOR = 4` |
| `ExportChat.lua` | (new) | `CHAT_MINOR = 1` |
| `OptionsTabbed.lua` | `TABBED_MINOR = 5` | `TABBED_MINOR = 6` |

No file removed upstream. The vendored minors before the copy match the v1.138.0 extract file for file (no skew).

## 3d Diffs
Before the copy, `diff -rq --strip-trailing-cr <extract>/LibKa0s libs/LibKa0s` (less undeclared media and the pruned Forever files): the eight files above plus `LibKa0s.xml` (adds `ExportChat.lua`). `diff -rq <extract>/testkit tests/_kit`: empty. No `Only in libs/LibKa0s` line, so nothing is deleted on the diff's say-so.

## 3e Consumption map
`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' core modules settings locales defaults --include='*.lua'`: unchanged since v1.138.0 (Bus, Compat, Core, DebugLog, Env, Glow, Launcher, Lifecycle, Media, Options, Perf, Pool, Schema, Sim, Skin, Slash, Stepper, Widgets). Moved and consumed: Widgets (WidgetsReorder, WidgetsReorderPool, WidgetsVirtualBand), Options (OptionsTabbed). Moved and not consumed: TooltipBlock, Export.

## 3f Kit revision
`Kit.VERSION` 81 -> 81 (`grep -n 'Kit.VERSION' <extract>/testkit/framework.lua tests/_kit/framework.lua`). Both payloads are still copied whole in one commit.

## 3g Contract delta
Read for the consumed majors only, against the tag's `CHANGELOG.md` `## v1.139.0` *What a consumer owes* lines and the new API pages (`docs/api/Widgets/version-35.4.9.19.3.8.9.9.8.2.3.1.1.1.1.1.2.2-docs.md`, `docs/api/Options/version-43.5.48.5.7.3.10.19.6.2.4.22.4.15.8.5.8.9.15.4.1.2.6.3-docs.md`):
- **WidgetsReorder 9 / WidgetsReorderPool 2**: every new option is opt-in (`kinds`, `height`, `measured`, `firstRows`, `step`); a list passing none is minor 1's. KickCD's Spells list (`settings/Spells.lua:740`, `W.ReorderPool`) passes none of them, and reads `reorder:IsDragging()` (`settings/Spells.lua:1044`), unchanged. No pin on either minor in `tests/` (`grep -rnE 'REORDER_MINOR|POOL_MINOR|MODULES' tests --include='*.lua' | grep -v /_kit/`).
- **WidgetsVirtualBand 2**: `Redraw` inside a pass answers nil; no member moves. KickCD draws no band.
- **OptionsTabbed 6**: `O.KeepOwn` and `O.KeepDefer` are new; a degraded stub checked by `Kit.assertSurfaceParity` adds both. KickCD's Options stub (`settings/OptionsSetup.lua:441`, inert no-op list) is checked by `tests/test_surface_parity.lua`, so this is the expected gate fix, made in the re-vendor commit.
- `__Attach*` sites: `settings/Panel.lua:186` (a comment on `lib.__AttachCompose`'s `LSMValues` read, unchanged). No host-supplied member's call site moved.

## 3h Unrecorded vendored tags
None (every tag the addon vendored since the store's horizon has a bundle; the listing's v1.15.0, v1.25.0 and v1.30.0 hits are the undated-folder bundles whose line 1 names them).

## 3i Icon declaration
Unchanged (16 names, `CLAUDE.md:45`), the next line under the provenance line. No `LibKa0s sounds:` line. `LibKa0s forever: no.` stays at `CLAUDE.md:46`; `KickCD.toc:28` lists only `libs\LibKa0s\LibKa0s.xml`.

## 3j Tests that assume the whole icon folder
`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v /_kit/`: `tests/test_mediasetup.lua:109` reads the catalog's names (not files), `tests/test_options_panel.lua:643-650` opens the declared `info.tga`. Unchanged. No blocker.

## After the copy (recorded with Step 4's commit)
- Both content diffs empty against the whole copy before the prune (`diff -r --strip-trailing-cr`), and the byte diffs empty too. `CLAUDE.md:44` rolled to v1.139.0; the icons line (`CLAUDE.md:45`) and `LibKa0s forever: no.` (`CLAUDE.md:46`) kept.
- The prune (`lua <extract>/tools/prune-icons.lua .`): the same 16 declared icons kept (no icon change in `git status`), sounds pruned (no sounds line), Forever `forever no; kept 0 file(s), removed 7` (`LibKa0sForever.xml` and its six files, none tracked here since v1.138.0). New tracked payload file: `libs/LibKa0s/ExportChat.lua`.
- README credits: unchanged (the same Open Iconic and Phosphor icons ship). No dead stub mirror (`grep -rn '__releaseChrome'` outside `libs/` and `_kit/` finds only history).
- **Blocker found by the gate**, fixed in the same commit, only as far as green needs: `tests/test_surface_parity.lua` "the Options stub carries every member the host calls" (1 failed on Retail) for `KeepOwn` and `KeepDefer` (OptionsTabbed 6). Added to `settings/OptionsSetup.lua`'s inert no-op list.
- `tests/perf.lua` exit 0 on both profiles (56 checks, 0 over); no ceiling moved.
