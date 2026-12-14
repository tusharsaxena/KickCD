Delta: LibKa0s v1.131.1 -> v1.132.0

Written before the copy. The payload comes from the tag, never from the sibling tree: `git -C ../LibKa0s archive v1.132.0 LibKa0s testkit tools`, tag object `438b3a2b`, commit `0c70eaf4`. The tag is **local only** (`git -C ../LibKa0s ls-remote --tags origin v1.132.0` prints nothing): it was cut on LibKa0s's `feat/2026-12-13-issue-batch` and is pushed only at that run's finalize. The provenance line names v1.131.1, so this is a new re-vendor with a new bundle, not a refresh. The run is item RV-KC of Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`, on KickCD's `feat/2026-12-13-issue-batch`, following `/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.30.0) with no owner present: the run's brief has no interview (the executor decides adoption) and makes no GitHub writes, so anything a step would file is recorded here.

## Step 0 Pre-flight
- Newest single-tag bundle: `2026-12-10-v1.131.0`, line 1 `Delta: LibKa0s v1.130.1 -> v1.131.0`; its re-vendor commit `57ef8ca`'s parent names v1.130.1. Result: ok, no base correction. Only this addon was checked; the other roster rows are other items' scope.

## 3a Base
- `grep -n '[Bb]undles' CLAUDE.md` -> `44:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.131.1 (MIT).`
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit` -> `7fd125b` ("RV-1311: re-vendor LibKa0s v1.131.1"), whose `CLAUDE.md` names v1.131.1. The two agree.
- `diff -rq <v1.131.1 extract>/LibKa0s libs/LibKa0s` lists only the undeclared icons and `Only in <extract>/LibKa0s/media/sounds: callout` (both pruned by the declarations); `diff -rq <v1.131.1 extract>/testkit tests/_kit` is empty. The payload matches the claimed tag.
- Range: `git -C ../LibKa0s log --oneline v1.131.1..v1.132.0` gives ten commits: `173ca1e1` (LK-138), `a5e713a3` (LK-137), `b517dfd6` (LK-136), `3f6c5604` (LK-135), `8a432870` (LK-FP), `534096c5` (LK-TABS), `05ef2fc2` (LK-EUI), `af5e44a2` (LK-REV), `9371f3da` (v1.132.0), `0c70eaf4` (the release record). `git -C ../LibKa0s diff --stat v1.131.1 v1.132.0 -- LibKa0s testkit`: 11 files, 1047 insertions(+), 29 deletions(-); nothing under `LibKa0s/media`.

## 3b/3c Per-file minors
Command: the spec's 3c loop over `git -C ../LibKa0s show v1.132.0:LibKa0s/LibKa0s.xml`. Seven rows differ; every other row prints the same constant:

| File | old | new |
|---|---|---|
| `SkinEUI.lua` | `EUI_MINOR = 4` | `EUI_MINOR = 5` |
| `WidgetsHeader.lua` | `HEADER_MINOR = 4` | `HEADER_MINOR = 5` |
| `WidgetsFramePick.lua` | (new) | `FRAMEPICK_MINOR = 1` |
| `OptionsTabs.lua` | `TABS_MINOR = 18` | `TABS_MINOR = 19` |
| `OptionsComposeMaster.lua` | `MASTER_MINOR = 2` | `MASTER_MINOR = 3` |
| `Perf.lua` | `MINOR = 18` | `MINOR = 19` |
| `Sim.lua` | `MINOR = 8` | `MINOR = 9` |

One file is new (`WidgetsFramePick.lua`, after `WidgetsDragPlace.lua` in the XML); none was removed. 3b: the constants in `libs/LibKa0s/*.lua` agreed with the v1.131.1 claim. No cross-major skew. CHANGELOG `## v1.132.0 — 2026-12-13`: "no major is new, and no `NEEDS_*` floor rises."

## 3d Diffs
Before the copy: the seven files above differ in content, `WidgetsFramePick.lua` is `Only in <extract>`, plus the undeclared icons and `media/sounds/callout`. No `Only in libs/LibKa0s` line. Kit: `framework.lua` and `README.md` differ, `real_name.lua` is `Only in <extract>/testkit`. Byte and content diffs agree.

## 3e Consumption map
`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' core modules settings locales defaults`: Bus, Compat, Core, DebugLog, Env, Glow, Launcher, Lifecycle, Media, Options, Perf, Pool, Schema, Sim, Skin, Slash, Widgets. Unchanged. Every moved major (Options, Widgets, Skin, Sim, Perf) is consumed.

## 3f Kit revision
`grep -n 'Kit.VERSION'`: 75 in the tag's `testkit/framework.lua:20`, 74 in `tests/_kit/framework.lua:20`. Both payloads move together (copied whole), so the pairing rule holds by construction. Revision 75 adds `real_name.lua` (`Kit.guardRealName`, `Kit.assertNoRealName`, `Kit.REAL_NAME`), loaded by `framework.lua` itself; no new kit suite to declare.

## 3g Contract delta
- **Options** (OptionsTabs 19, OptionsComposeMaster 3). OptionsTabs adds an opt-in `muted` tab field; KickCD passes none, so its strips render as before. OptionsComposeMaster 3 rewords `LOCK_PREVIEW_TIP` ("... placeholder content, or your own content, so it can be seen and placed; this is the addon's test mode."). KickCD passes `lockIsPreview = true` (`settings/General.lua`); `tests/test_schema.lua`'s *Lock frame carries the library's unlocked-is-the-preview tooltip* matches the substring "this is the addon's test mode", which both sentences carry, and no smoke row quotes the sentence (`grep -n 'placeholder content' docs/smoke-tests.md` is empty). Delivered, no re-pin.
- **Widgets** (WidgetsHeader 5, WidgetsFramePick 1). Both additive and opt-in (`spec.minimize`, `W.Fold`, `W.FramePick` and friends). KickCD's tests load the library from `LibKa0s.xml` (`tests/run.lua:55`, `tests/perf.lua:82`), so the new file loads with no list edit; no suite stubs the Widgets table by name.
- **Skin** (SkinEUI 5): affects only `S.Checkbox(cb, { borderInset/hover })` under the `eui` source; KickCD passes neither key.
- **Sim** (Sim 9): lib-level `SAMPLE_YOU`, `SampleYou`, `SampleYouAs`; no session, panel or strip path moves. The only Sim stub in the tests is `tests/test_sim_checkbox.lua`'s host `NS.Sim` recorder, not the library table.
- **Perf** (Perf 19): the record's `context.client` and the report's new `client:` line; on Forever `who:` reads Compat's `CharacterKey`/`RealmKey`. No KickCD suite counts context lines or matches a `who:` line (`grep -rnE 'who:|client:' tests --include='*.lua' | grep -v _kit` is empty).
- `grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=Libs --exclude-dir=_kit`: one comment (`settings/Panel.lua`), nothing under it moved.
- No suite pins a moved minor or `KIT_VERSION` (`grep -rnE 'MODULES\.|KIT_VERSION|Kit\.VERSION' tests --include='*.lua' | grep -v '/_kit/'` is empty).

**Blockers:** none.

## 3h Unrecorded vendored tags
The spec's listing (horizon `2026-08-25`) prints `v1.131.1`: vendored in `7fd125b` with no bundle. Span bundle written beside this one: `docs/revendor/2026-12-13-v1.131.1-v1.131.1/`.

## 3i Icon declaration
`grep -n 'LibKa0s icons:' CLAUDE.md` -> `45:LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, ph:question, reset, segment, settings, volume-high.` The next non-blank line under the provenance line; kept unchanged. `git -C ../LibKa0s diff --stat v1.131.1 v1.132.0 -- LibKa0s/media` is empty, and the only new library-drawn names in the range (`minimise`, `expand`) are drawn only for a host that passes `spec.minimize`, which KickCD does not. Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`); the owner's in-client smoke is the backstop. No `LibKa0s sounds:` line, so the prune removes every voice pack, as before.

## 3j Tests that assume the whole icon folder
`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'`: unchanged from the v1.131.0 bundle (`tests/test_mediasetup.lua` reads `Media.ICONS` as a name set; `tests/test_options_panel.lua` opens the declared `info.tga`). No blocker.

## Dead stub mirrors
`grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit`: only the history comment in `settings/OptionsSetup.lua`. Nothing to remove.

## Test and doc pins
Doc lines that state the bundled version as current: `CLAUDE.md:44` and `docs/testing.md:17` (kit revision and source tag). Both roll. `README.md` carries no provenance line.
