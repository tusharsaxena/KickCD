Delta: LibKa0s v1.129.0 -> v1.130.0

Written before the copy. The payload comes from the tag, never from the sibling tree: `git -C ../LibKa0s archive v1.130.0 LibKa0s testkit tools`, tag object `aef8b29e`, commit `b59690cd`, pushed (`git -C ../LibKa0s ls-remote --tags origin v1.130.0` answers `aef8b29e`). This is KickCD's re-vendor in the P4 follow-up of Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/`. It runs Steps 0 to 8 of `/dev-copilot:wow-revendor-libka0s` with no owner present: the run lead's rulings decide the adoption interview (adopt every candidate `GAPS.md` names for KickCD in a consumer list, plus any whose value clearly beats its cost; decline the rest with a reason here). This run makes no GitHub writes, so a decline worth tracking is a row in Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/plan-data/side-findings/KickCD.md`, never an issue.

## Step 0 Pre-flight
- Newest single-tag bundle: `2026-12-08-v1.129.0`, line 1 `Delta: LibKa0s v1.124.1 -> v1.129.0`. The re-vendor commit `ccf6119` rolled the line to v1.129.0 from v1.124.1 (the spec's `tag_at` walk over `libs/LibKa0s tests/_kit CLAUDE.md`). Result: ok, so there is no base correction. Only this addon was checked; the other roster rows are their own executors'.

## 3a Base
- `grep -n '[Bb]undles' CLAUDE.md` -> `44:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.129.0 (MIT).`
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit` -> `ccf6119`, whose CLAUDE.md names v1.129.0. The two agree. `git log --format='%h %s' ccf6119..HEAD -- CLAUDE.md` prints nothing.
- `diff -rq <v1.129.0 extract>/LibKa0s libs/LibKa0s` lists only the undeclared icons and `media/sounds/callout`, which the declaration prunes; `diff -rq <v1.129.0 extract>/testkit tests/_kit` is empty. The payload matches the claimed tag.
- Range: `git -C ../LibKa0s log --oneline v1.129.0..v1.130.0` gives 26 commits (LG-01 to LG-13, LG-REL and the v1.129.0 merge's census follow-ups). `git -C ../LibKa0s diff --shortstat v1.129.0 v1.130.0` gives 85 files changed, 82285 insertions(+), 1031 deletions(-). Limited to the payloads (`-- LibKa0s testkit`): 18 files changed, 506 insertions(+), 82 deletions(-).

## 3b/3c Per-file minors that moved (old = this addon, new = v1.130.0)
Command: the spec's 3c loop over `git -C ../LibKa0s show v1.130.0:LibKa0s/LibKa0s.xml`, printing only rows that differ. 3b: the constants in `libs/LibKa0s/*.lua` agree with the v1.129.0 claim. Nothing is behind, so there is no cross-major skew.

| File | Old | New |
|---|---|---|
| Callout.lua | Callout 7 | 8 |
| WaypointArrow.lua | WaypointArrow 3 | 4 |
| Options.lua | Options 40 | 41 |
| OptionsWidgets.lua | WIDGETS_MINOR 47 | 48 |
| OptionsFlow.lua | FLOW_MINOR 3 | 4 |
| OptionsHeader.lua | HEADER_MINOR 1 | 2 |
| OptionsCompose.lua | COMPOSE_MINOR 21 | 22 |
| OptionsComposeMaster.lua | MASTER_MINOR 1 | 2 |
| Sim.lua | Sim 7 | 8 |
| SimPanel.lua | SIM_PANEL_MINOR 12 | 13 |
| SimPanelRender.lua | RENDER_MINOR 5 | 6 |

No file is new in the range and none was removed upstream. No `NEEDS_*` floor rises (the tag's v1.130.0 CHANGELOG block: "No payload file is added, no major is new, and no `NEEDS_*` floor rises"). `Schema.lua` and `SimTimeline.lua` change in comments only, so their minors stay.

## 3d Diffs
Before the copy, `diff -rq --strip-trailing-cr <extract>/LibKa0s libs/LibKa0s` differs on the 13 files above (the 11 moved minors plus the two comment-only files) and the undeclared icons plus `media/sounds/callout`; `diff -rq <extract>/testkit tests/_kit` differs on `README.md`, `framework.lua`, `prose_lists.lua`, `prose_selftests.lua` and `secrets.lua`. There is no `Only in libs/LibKa0s` line, so no file is deleted against the diff. After the copy, both content diffs must be empty, before the prune. After the prune, the only difference allowed is the undeclared icons and `media/sounds/callout` (no `LibKa0s sounds:` line).

## 3e Consumption map
`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' --exclude-dir=libs --exclude-dir=tests`, plus `grep -rnoh '"LibKa0s-[A-Za-z]*-1\.0"'` over the same files for the lookups through a file-level constant (the tag's `docs/releasing.md` step 9 names KickCD's `TIP_MAJOR` and `WIDGETS`): Bus, Compat, Core, DebugLog, Env, Glow, Launcher, Lifecycle, Media, Options, Perf, Pool, Schema, Sim, Skin, Slash, Tooltip, Widgets. Of the moved majors KickCD looks up **Options** (`settings/OptionsSetup.lua`) and **Sim** (`core/SimSetup.lua`, `modules/Sim.lua`, `modules/SimScenario.lua`). It looks up neither Callout nor WaypointArrow, so their minors (the tag line, `sampleStrip`) are not this addon's to read.

## 3f Kit revision
`grep -n 'Kit.VERSION'` gives 73 in the tag's `testkit/framework.lua` and 72 in `tests/_kit/framework.lua`. The kit moves 72 -> 73: the secret installers reach the mock env and `Kit.expose` carries the simulator (LG-12), and the prose gate's `SKIPPED_DIRS` adds `docs/seed-research/`, `docs/test-sim/` and `docs/settings-rework/` (LG-13). No new kit suite is added, so `tests/run.lua`'s suite inventory needs no new row. Both payloads are copied whole, so the pairing rule holds by construction.

## 3g Contract delta
Read: the tag's v1.130.0 CHANGELOG block (each item's *What a consumer owes*), the new documents `docs/api/Options/version-41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.12.2.1.2.5.2-docs.md` (its *What changed at this version* sections, lines 20-95) and `docs/api/Sim/version-8.3.13.6-docs.md` (lines 1-40), and the in-place correction of `docs/api/Sim/version-7.3.12.5-docs.md` (LG-01). For each consumed major that moved, what changed under a surface KickCD already uses:

- **Options 41:** `O.RefuseInCombat` is a new alias of `O.__combatRefused`; the internal name stays, so `settings/Panel_Render.lua`'s two `Helpers.__combatRefused` calls land as before. It is a new instance member, so a degradation stub that answers `Kit.assertSurfaceParity` owes it (checked by the gate after the copy).
- **OptionsWidgets 48:** `O.Section`'s `opts.parent` is opt-in; without it nothing changes. KickCD calls no `Section` with a third argument.
- **OptionsFlow 4:** a drawn row with no `subgroup` that follows a subsection in the same group is now **reported** through `geterrorhandler`, once per group per render. Rendering is unchanged. This is the one item that can turn a page's opening into a Lua error report with no host edit, so every KickCD page is rendered headless after the copy with a recording error handler (recorded below).
- **OptionsHeader 2:** `O.PageHeader{ layout }` is opt-in; without `layout` the builder still gets exactly two arguments. `settings/Spells.lua:718` passes none, so nothing moves on the copy.
- **OptionsCompose 22:** `needs` is opt-in and byte-identical without it (`tests/fixture_compose_golden.lua` unchanged upstream). The skin tooltips' wording moves (*the General page > Skin*), library-owned. `grep -rn "Skin tab\|outline setting\|this addon's Skin" docs/smoke-tests.md tests/*.lua` finds no smoke row or test quoting the old tooltip words; `SKIN-31` (`docs/smoke-tests.md:1897`) names the menu, not its tooltip.
- **OptionsComposeMaster 2:** the Test mode row gains `default = false`, emitted only for `testModePath`. KickCD's `H.MasterControls` (`settings/General.lua:72`) passes no `testModePath` (unlocking is its preview, `settings/General.lua:28`), so its rows are unchanged.
- **Sim 8 / SimPanel 13 / SimPanelRender 6:** `d.panel.close` also takes `"session"`; any other string raises at `New`. `true` and `false` are unchanged. KickCD's `PANEL` (`modules/Sim.lua:426-442`) passes no `close`, so the renderer still builds the close mark and puts `KickCDSimPanel` on `UISpecialFrames`, and the composed pin (`Host.PinPanel` / `Host.UnpinPanel`) still finds both. LG-01's corrected 7.3.12.5 document tightens prose, not code: H5 asks every host to refuse in combat, an instance and a group, and KickCD's `Host.Refusal` refuses all three (`modules/Sim.lua:154-168`); *What a consumer owes* says a library-absent host draws no named sample person, and `modules/SimScenario.lua:81-85`'s `sampleRows()` answers `{}` without the library. H7 (three surfaces onto one handler, no key binding) and the narrowed C.11 (a host step-delay row) are what KickCD already ships (`core/LauncherSetup.lua`, `settings/General.lua`, the `sim.stepDelay` row). `grep -rni 'slash-only\|host constant\|C\.11\|degrades to a copy' docs/*.md modules/Sim*.lua core/SimSetup.lua` finds no KickCD document restating the old contract.

`grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` finds one comment, `settings/Panel.lua:181` (a `keep:` note on `lib.__AttachCompose`'s row-declaration read). `O.LSMValues`'s contract did not move in this range.

**Blockers:** none found before the copy. The two places one could still surface on the copy are named above (a surface-parity stub owing `RefuseInCombat`, an OptionsFlow report on a page), and the gate decides them; anything it finds is fixed in the re-vendor commit and recorded below.

## 3h Unrecorded vendored tags
The spec's listing (vendored tags since the store's horizon `2026-08-25`, minus the tags the bundles record) prints nothing. No span bundle.

## 3i Icon declaration
`grep -n 'LibKa0s icons:' CLAUDE.md` -> `45:LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, ph:question, reset, segment, settings, volume-high.` It is the next non-blank line under the provenance line and stays unchanged: `git -C ../LibKa0s diff v1.129.0 v1.130.0 -- LibKa0s/media` is empty, and the tag's `docs/releasing.md` diff adds no row to *Library-drawn icons are the host's to declare*. Sim 8's session pin moves the panel's existing `settings` mark into the corner, both already declared. Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`); the owner's in-client smoke is the backstop, because a pruned icon still resolves to a path and draws blank. The tag's `tools/prune-icons.lua` prunes to the line. The shipped sets stay Open Iconic and Phosphor, so the README credits need no edit.

## 3j Tests that assume the whole icon folder
`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'`: `tests/test_mediasetup.lua:109` reads `Media.ICONS` as a name set (no file opened per name), and `tests/test_options_panel.lua:643` opens `media/icons/info.tga`, a declared name. Neither assumes the whole folder. No blocker.

## Test and doc pins
- `grep -rnE 'KIT_VERSION|Kit.VERSION|MODULES|_MINOR|1\.129' tests --include='*.lua'` (kit excluded): no suite pins a moved minor or the kit revision; the two `v1.129.0` hits (`tests/test_disabled.lua:485`, `tests/test_sim_checkbox.lua:225`) date a surface, they do not pin the bundle. The harness derives the library load list from `libs/LibKa0s/LibKa0s.xml` (`tests/run.lua`, `Loader.xmlFiles`).
- Doc lines that state the bundled version as current: `CLAUDE.md:44` (the provenance line) and `docs/testing.md:17` (the kit's revision and source tag). Both roll.

## Step 4, recorded after the copy
- `cp -r <extract>/LibKa0s/. libs/LibKa0s/` and `cp -r <extract>/testkit/. tests/_kit/`. Both content diffs (`diff -r --strip-trailing-cr`) and both byte diffs were empty against the whole copy, before the prune. No file was deleted against an `Only in libs/LibKa0s` line (there was none). `git status` lists exactly the 18 payload files of 3d as modified.
- Provenance: `CLAUDE.md:44` rolled to v1.130.0; the `LibKa0s icons:` line under it is unchanged.
- `lua <extract>/tools/prune-icons.lua .`: `14 icon(s) declared; kept 17 file(s), removed 5825` (Open Iconic and Phosphor names outside the declaration, and the whole Game-icons set) and `sounds none (no LibKa0s sounds: line); kept 0 file(s), removed 362`. The removed files are the ones the v1.129.0 prune had removed; the copy put them back and the prune took them out again. After it the only difference from the extract is the undeclared icons and `media/sounds/callout`.
- Surface parity, found by the gate after the copy: `the Options stub carries every member the host calls` failed with `RefuseInCombat is missing (live: function)` (Options minor 41). `settings/OptionsSetup.lua`'s Options stub gains `RefuseInCombat`, answering `false`: with no library there is no page and no combat lock to refuse by. This is the one blocker, fixed in the re-vendor commit.
- OptionsFlow 4 probe: the suite was run once with `tests/wow_mock.lua` carrying a temporary `geterrorhandler` that wrote every report to stderr (`mocks` feed the library's env through `tests/_kit/loader.lua`'s `makeEnv`). No `LibKa0s-Options: row ... has no subgroup but follows subsection` report was written by any page the suite renders. The probe was reverted before the gate; the owner's in-client page sweep stays the backstop for a page the suite does not open.
- Gate: `ka0s-bounded luacheck .` 0 warnings / 0 errors in 183 files. `ka0s-bounded lua tests/run.lua` 1988 passed, 0 failed, 1 skipped, 1989 total. `KA0S_KIT_CLIENT=forever` 1978 passed, 0 failed, 11 skipped, 1989 total. Seed tests OK. The count moved by the kit's one new prose self-test (LG-13), so `docs/test-cases.md` is regenerated and the README badge reads 1988/1988.
- Doc pins rolled: `docs/testing.md:17` (kit revision 73, from v1.130.0).
