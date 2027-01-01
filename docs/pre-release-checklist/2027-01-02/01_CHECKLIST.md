# KickCD: release checklist, 2027-01-02

Last release: 2.2.0-release (2026-12-26), 76 commits since, merges included. HEAD 83fbcfa2 on feat/2026-12-30-pre-release. Moment: check. Standard v2.154.0.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current branch | pass | `git status --porcelain` empty; after `git fetch`, `git rev-list --count HEAD..origin/master` prints 0; on feat/2026-12-30-pre-release |
| releasing-§2.B2 | LibKa0s is the newest tag | pass | `CLAUDE.md:44` names v1.152.0; newest tag at the remote v1.152.0. The byte-identity test passed in B4's gate |
| releasing-§2.B3 | Standard reference current | pass | TOC, README badge and `CLAUDE.md` all present; both quirks stamps 2.154.0, current 2.154.0 |
| releasing-§2.B4 | Four-suite battery | pass | The gate at HEAD 83fbcfa2, in a clone of that commit: Total: 0 warnings / 0 errors in 193 files; Retail 2223 passed, 0 failed, 1 skipped, 2224 total (4 shards); Forever 2213 passed, 0 failed, 11 skipped, 2224 total (4 shards). The battery, docs/automated-tests/20270101-112736 for 2.3.0, still covers the tree (`holds --step tests` prints `holds`): only documents changed since |
| releasing-§2.B5 | Interface numbers current | pass | `KickCD.toc:1` 120107, 16001, equal to `retail=120107 forever=16001` as the chain passed them (not an owner confirmation) and to clients-§1 for Forever; `badges_match` true (12.1.7, 1.60.1) |
| releasing-§2.B6 | Quirks catalogs current | pass | `docs/midnight-quirks.md` and `docs/forever-quirks.md` present, stamped 2.154.0; Clients is retail+forever |
| releasing-§2.B7 | Loads clean on each client | pass | REL-LOAD-1, `docs/smoke-tests.md:2768`: "Retail: owner reported pass (2027-01-01); Forever: owner reported pass (2027-01-01)". The tag is dated 2026-12-26 |
| releasing-§2.B8 | No smoke debt since the tag | pass | `smoke.blocking` is empty: all 20 checks new or reworded since the tag are cleared, listed below. 17 of them were recorded from the owner's word of 2027-01-01 (a12910b) |
| releasing-§2.B9 | No open critical or high bug | pass | `gh issue list --repo tusharsaxena/KickCD --state open --label bug` with `severity:critical`, then `severity:high`: both exit 0 and list nothing |
| releasing-§2.B10 | Schema change has an upgrade test | n/a | `NS.SCHEMA_VERSION` is 10 at the tag and at HEAD (`core/Database.lua:51`). The helper answered null because `core/Database.lua` and `core/Database_Migrations.lua` changed; the diff adds login counts and log lines, and no migration step |
| releasing-§2.B11 | Fresh capture for changed hot paths | block (waived by the owner 2027-01-01: "skip perf", no further reason given) | The cast event handlers in `modules/Castbar_Events.lua` and the code they call changed since the tag (below). The newest capture, `docs/perf-analysis/20261210-120710`, is older |
| releasing-§2.B12 | Version named everywhere | owed | Until the bump. The TOC and the README top row still say 2.2.0 |
| releasing-§2.B13 | No doc drift outside the README | pass | The sync-docs analysis was run over the whole addon again on 2027-01-02. What it found wrong in the live docs is fixed in the commits named below the table. Stale code comments: ruled by the owner 2027-01-02: leave (LibKa0s#193) |
| releasing-§2.B14 | CurseForge page matches the repo | owed | `docs/curseforge.json` is there; after the bump (`/dev-copilot:wow-update-curseforge-project apply`) |
| releasing-§2.B15 | Test and sim data re-looked at | pass | `docs/automated-tests/20270101-112736/ANALYSIS.md`, *Preview and simulation data*: Refreshed, by b890203. `docs/test-sim/2026-12-31-3/03_FIX_LIST.md` has no P1 row. 2b58437 touched `core/` and `modules/` after that look, comments only, in none of the files it reviewed |
| releasing-§2.B16 | README passes its check | pass | No finding. README.md has not changed since the last record. 215 lines, Usage 879 words (cap 1500), no sub-section over 300 |
| releasing-§2.B17 | No open MUST deviation, Medium or above | pass | `docs/audits/2026-12-31/` (against v2.154.0) has one row, KICKCD-G-01, a MUST graded Low. No row is Medium or higher |
| releasing-§2.B18 | Log explains a bug, no unsafe line | pass | `docs/debug-coverage/2026-12-31-3/03_FIX_LIST.md`: nothing to fix; `holds --step debug` prints `holds`. The rows of the earlier bundles were read as built in the diff |
| releasing-§2.W1 | Older smoke debt | warn | 68 checks not cleared, listed below. One is failed: SKIN-37 |
| releasing-§2.W2 | Open lesser bugs, enhancements | warn | No medium or low bug; one enhancement: #2 "Cast bar background animation" (severity:low) |
| releasing-§2.W3 | Screenshots older than the look | warn | Newest screenshot commit 2026-12-27. Settings pages changed after it: 656c7e8 (Tool window scale row), 627af1d and ed6a2f9 (labels), 782f612 (tooltips). Showcase: captured at 57d6170 (2026-12-12), 60 UI commits since. Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots. |
| releasing-§2.W4 | Nothing for players changed | pass | Player files changed since the tag (`nothing_for_players` false), so the warning is not raised |
| releasing-§2.W5 | Seeds against the current build | pass | `seeds.py status`: Retail `CURRENT 12.1.7.71586 (2026-12-30-retail)`, WoW Forever `CURRENT 1.60.1.71619 (2026-12-30-forever)` |
| releasing-§2.W6 | Open MUST deviations graded Low | pass | 0 open. KICKCD-G-01 is closed by 2cd08f0, read at `docs/ARCHITECTURE.md:265` |
| releasing-§2.W7 | Noisy debug output, small gaps | pass | No open row. Counts per client, Retail / WoW Forever: 102 / 102 lines in a normal session, 0 / 0 in a steady state, 91 / 88 in the report |

## What changed since the last record (2027-01-01, at 136beb77)

Only documents. Every row but B1, B4, B13 and B16 is carried, and the facts behind them were read again for this record.

- 83fbcfa Docs: last sync before 2.3.0 (the launcher menu, per-unit visibility, the charges font and stale counts)

## The last docs sync

- 83fbcfa Docs: last sync before 2.3.0 (the launcher menu, per-unit visibility, the charges font and stale counts)

Left by the owner until after 2.3.0, LibKa0s#193: `core/KickCD.lua:155`, `core/LauncherSetup.lua:24-25`, `modules/IconGrid_Render.lua:976`, `tests/test_schema.lua:38`; "Master alpha" in several files (for example `settings/General.lua:60`)

# The lists of the last record, carried

Where these name a count, a line or a HEAD, they speak of 136beb77.

Verdict: ready. No question is open.

## B4: the commit gate, run at 136beb7

- `ka0s-bounded lua tests/run.lua`: 2223 passed, 0 failed, 1 skipped
- `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua`: 2213 passed, 0 failed, 11 skipped
- The same two in shards: 2223 passed, 0 failed, 1 skipped; 2213 passed, 0 failed, 11 skipped. Run with `--jobs 4`, not the
  `--jobs auto` that `CLAUDE.md` writes, because this run was held to four jobs
- `ka0s-bounded luacheck .`: 0 warnings, 0 errors in 193 files
- `python3 -m unittest discover -s tools/seeds -p 'test_*.py'`: 56 tests, OK

## B8: checks new since 2.2.0-release, all cleared

The owner passed the first 17 on 2027-01-01, in one answer for all the open checks.

- SPELLS-30 (`docs/smoke-tests.md:1208`): new since tag, pass 2027-01-01. Retail. Supernova on Fire and Frost Mage
- SPELLS-31 (`docs/smoke-tests.md:1211`): new since tag, pass 2027-01-01. Retail. Gouge on every Rogue spec
- SPELLS-32 (`docs/smoke-tests.md:1214`): new since tag, pass 2027-01-01. Retail. Thunderstorm on Enhancement Shaman
- SPELLS-33 (`docs/smoke-tests.md:1217`): new since tag, pass 2027-01-01. Retail. Repentance, Silence (Discipline) and Psychic Horror gone
- SPELLS-34 (`docs/smoke-tests.md:1221`): new since tag, pass 2027-01-01. Retail. No Nightborne racial
- SIM-34 (`docs/smoke-tests.md:1525`): new since tag, pass 2027-01-01. Both clients. A friendly caster and a kick you cannot use
- SIM-35 (`docs/smoke-tests.md:1537`): new since tag, pass 2027-01-01. Retail. An empowered cast in `friend`
- DIAG-52 (`docs/smoke-tests.md:1794`): new since tag, pass 2027-01-01. A cast that shows no bar says why
- DIAG-53 (`docs/smoke-tests.md:1799`): new since tag, pass 2027-01-01. One line at each end of a cast
- DIAG-54 (`docs/smoke-tests.md:1804`): new since tag, pass 2027-01-01. A grid already hidden says so
- DIAG-55 (`docs/smoke-tests.md:1808`): new since tag, pass 2027-01-01. What an update changed, at login
- DIAG-56 (`docs/smoke-tests.md:1812`): new since tag, pass 2027-01-01. The cooldowns report in combat
- FADE-13 (`docs/smoke-tests.md:2377`): new since tag, pass 2027-01-01. The Tool window scale tooltip names KickCD's windows
- SREV-11 (`docs/smoke-tests.md:2749`): new since tag, pass 2027-01-01. Both clients. Auto cast frequency sliders reach 0.125
- SREV-12 (`docs/smoke-tests.md:2750`): new since tag, pass 2027-01-01. Both clients. Hold label and Enable cast bar tooltip
- SREV-13 (`docs/smoke-tests.md:2751`): new since tag, pass 2027-01-01. Both clients. Text label placement wording
- SREV-14 (`docs/smoke-tests.md:2760`): new since tag, pass 2027-01-01. Both clients. Ready glow rows name their trigger
- Cleared before: FADE-11 (`docs/smoke-tests.md:2363`) and FADE-12 (`:2372`), 2026-12-29; SCOV-9 (`:2710`), 2026-12-25

## B11: the hot paths that changed

Base: 2.2.0-release, later than the newest capture (`docs/perf-analysis/20261210-120710`, committed 2026-12-10). The
2026-12-31 record said none had changed; the accepted fixes landed after it. The owner waived the capture on 2027-01-01.

- `modules/Castbar_Events.lua`, `Castbar:OnCastStart` and `Castbar:OnChannelStart` (`UNIT_SPELLCAST_START`,
  `UNIT_SPELLCAST_CHANNEL_START`): rewritten to log why a cast shows no bar (fd1f66c).
- `modules/Castbar.lua`, `Castbar:Start`, `Castbar:EndCast` and `Castbar:Stop`, which the cast events call: the hold after
  a cast is a `C_Timer.NewTimer` that is canceled, where it was a token (39cbd1c).
- `modules/IconGrid_Visibility.lua`, `RefreshVisibility` and `RefreshAllGlows`, which the cast events call: the log lines
  moved into `logVisibility` and `logGateChange` (fd1f66c).

These handlers run in normal play, so the debug-only exception does not cover them. With logging off the new log calls
return at their first line, so the added cost should be very small. That is read from the code, not measured.

Judged not hot:

- `modules/Cooldowns.lua`: the rebuild, the loading screen line and the debug dump changed, not the poll.
- `modules/IconGrid.lua`: the list build, the layout and `DisableUnit`; none is a combat event handler.
- `core/Events.lua`: the failure line of a replayed simulator event.
- `modules/Sim*.lua`: events the simulator replays while a session runs. Outside one, `modules/SimWorld.lua`'s readers hand
  the call to the client.
- `libs/LibKa0s/`: no added line sets an `OnUpdate` or registers an event. The new files are charts, a stepper index, a save
  box, window scale and settings rows. `OptionsSkinPicker.lua` holds an `OnUpdate` that the diff does not touch.
- `core/EnvSetup.lua`, `modules/Castbar_Handle.lua` and `modules/IconGrid_Handle.lua`, new to the range since this morning: comment text
  only (2b58437).
- The rest is defaults, locale strings, settings rows, migration logging and comments.

Files in the range:

- `core/Constants.lua`
- `core/Database.lua`
- `core/Database_Migrations.lua`
- `core/EnvSetup.lua`
- `core/Events.lua`
- `core/FadeSetup.lua`
- `core/KickCD.lua`
- `core/LifecycleSetup.lua`
- `core/SkinSetup.lua`
- `core/Util.lua`
- `defaults/Profile.lua`
- `defaults/Spells.lua`
- `defaults/Spells_Forever.lua`
- `libs/LibKa0s/CalloutSettings.lua` (vendored)
- `libs/LibKa0s/Charts.lua` (vendored)
- `libs/LibKa0s/ChartsHeatmap.lua` (vendored)
- `libs/LibKa0s/ChartsRender.lua` (vendored)
- `libs/LibKa0s/DebugLog.lua` (vendored)
- `libs/LibKa0s/DebugLogWindow.lua` (vendored)
- `libs/LibKa0s/ExportWindow.lua` (vendored)
- `libs/LibKa0s/IconBrowser.lua` (vendored)
- `libs/LibKa0s/Options.lua` (vendored)
- `libs/LibKa0s/OptionsAppearance.lua` (vendored)
- `libs/LibKa0s/OptionsCompose.lua` (vendored)
- `libs/LibKa0s/OptionsComposeMaster.lua` (vendored)
- `libs/LibKa0s/OptionsDefaultLine.lua` (vendored)
- `libs/LibKa0s/OptionsSkinPicker.lua` (vendored)
- `libs/LibKa0s/OptionsWidgets.lua` (vendored)
- `libs/LibKa0s/OptionsWindowTab.lua` (vendored)
- `libs/LibKa0s/PerfPanel.lua` (vendored)
- `libs/LibKa0s/SimPanel.lua` (vendored)
- `libs/LibKa0s/SimPanelRender.lua` (vendored)
- `libs/LibKa0s/StepperIndex.lua` (vendored)
- `libs/LibKa0s/TooltipBlockRoles.lua` (vendored)
- `libs/LibKa0s/Verdict.lua` (vendored)
- `libs/LibKa0s/VerdictCollect.lua` (vendored)
- `libs/LibKa0s/VerdictConstants.lua` (vendored)
- `libs/LibKa0s/VerdictFacts.lua` (vendored)
- `libs/LibKa0s/VerdictScore.lua` (vendored)
- `libs/LibKa0s/VerdictSettings.lua` (vendored)
- `libs/LibKa0s/WaypointArrowSettings.lua` (vendored)
- `libs/LibKa0s/WidgetsCopyWindow.lua` (vendored)
- `libs/LibKa0s/WidgetsMarker.lua` (vendored)
- `libs/LibKa0s/WidgetsSaveBox.lua` (vendored)
- `libs/LibKa0s/WidgetsToolScale.lua` (vendored)
- `locales/enUS.lua`
- `modules/Castbar.lua`
- `modules/Castbar_Events.lua`
- `modules/Castbar_Handle.lua`
- `modules/Cooldowns.lua`
- `modules/Diagnostics.lua`
- `modules/IconGrid.lua`
- `modules/IconGrid_Handle.lua`
- `modules/IconGrid_Render.lua`
- `modules/IconGrid_Visibility.lua`
- `modules/Probe.lua`
- `modules/Sim.lua`
- `modules/SimDrivers.lua`
- `modules/SimScenario.lua`
- `modules/SimWorld.lua`
- `settings/Castbar.lua`
- `settings/General.lua`
- `settings/Icons.lua`
- `settings/Label.lua`
- `settings/Panel_Render.lua`
- `settings/SchemaSetup.lua`

## B13: what was read

- Comment citations: seven `file:line` citations are left in the addon's own Lua and config, plus two bare line numbers in
  `.pkgmeta`. Five of the seven and both bare ones point at the line they name; the other two name files in the
  Ka0sAddonsCommonTasks repo.
- Every path a source comment names exists, or is named as retired, as an example, or as a file of LibKa0s or another repo.
- The reworded comments of 2b58437 were checked against the code: `IconGrid:Layout`'s empty-list note (`modules/IconGrid.lua:547`),
  `IconGrid:EnsureGrid` (`:634`), `drawUnitBand` (`settings/Panel_Render.lua:134`), `loadInstance` (`tests/run.lua:158`) and the
  "disarms itself" case (`tests/test_castbar_frame.lua:306`).
- The living docs: no broken relative link, no citation of a missing file or past a file's end, every file and store under `docs/` in
  the documentation map, and every source file in `docs/module-map.md`.
- `/dev-copilot:sync-docs` ran in full in this chain (e38baea). Since then the only living doc to change is
  `docs/automated-tests/RESULTS.md`, and outside `docs/` only comments changed, so its other findings still stand: the larger pages
  were not read again end to end, and dead exports were not searched for again.

## B17 and W6: the audit's MUST rows

- KICKCD-G-01 (Low): closed by 2cd08f0. `docs/ARCHITECTURE.md:265` names *Frame strata* (`general.strata`), as the code has it.

## W1: older smoke debt (68)

These results are as they were: a12910b filled in the checks that blocked this release and left these alone.

- SLASH (2): SLASH-15, SLASH-25
- PANEL (6): PANEL-8, PANEL-9, PANEL-23, PANEL-37, PANEL-38, PANEL-39
- GRID (9): GRID-14, GRID-17, GRID-22, GRID-23, GRID-24, GRID-25, GRID-26, GRID-27, GRID-28
- CAST (11): CAST-10, CAST-11, CAST-15, CAST-17, CAST-18, CAST-19, CAST-20, CAST-21, CAST-22, CAST-23, CAST-24
- FOCUS (1): FOCUS-7
- LABEL (2): LABEL-16, LABEL-17
- SPELLS (2): SPELLS-17, SPELLS-18
- SIM (11): SIM-4, SIM-10, SIM-12, SIM-14, SIM-15, SIM-16, SIM-19, SIM-20, SIM-21, SIM-22, SIM-23
- DIAG (10): DIAG-1, DIAG-2, DIAG-21, DIAG-22, DIAG-23, DIAG-46, DIAG-47, DIAG-48, DIAG-49, DIAG-51
- DEGRADED (1): DEGRADED-17
- LAYER (2): LAYER-7, LAYER-9
- SKIN (10): SKIN-1, SKIN-6, SKIN-22, SKIN-37, SKIN-43, SKIN-44, SKIN-45, SKIN-46, SKIN-47, SKIN-48
- GLYPH (1): GLYPH-1
