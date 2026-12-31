# KickCD: release checklist (2027-01-01, check, standard v2.154.0)

Last release: 2.2.0-release (2026-12-26), 56 commits since (merges left out). HEAD d74ded9 on `feat/2026-12-30-pre-release`.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current branch | pass | `git status --porcelain` empty (record folder left out); after `git fetch`, `git rev-list --count HEAD..origin/master` prints 0. Branch `feat/2026-12-30-pre-release` |
| releasing-§2.B2 | LibKa0s is the newest tag | pass | `CLAUDE.md:44` names v1.152.0; newest tag at the remote v1.152.0; the byte-identity test passes in the B4 gate |
| releasing-§2.B3 | Standard reference current | pass | TOC, README badge and `CLAUDE.md` all present; both quirks stamps 2.154.0, current 2.154.0 |
| releasing-§2.B4 | Four-suite battery | pass | Commit gate green at HEAD (figures below). `docs/automated-tests/20270101-030342/manifest.json` names release 2.3.0: lint, tests, perf and complexity all pass, tests.failed 0, complexity warnings 0, blindFiles 0, crashedFiles 0; `holds --step tests --version 2.3.0` prints `holds`; its `ANALYSIS.md` records WoW Forever at 0 failed |
| releasing-§2.B5 | Interface numbers current | pass | `KickCD.toc:1` 120107, 16001, equal to `retail=120107 forever=16001` as the chain passed them (not an owner confirmation) and to clients-§1 for Forever; `badges_match` true (12.1.7, 1.60.1) |
| releasing-§2.B6 | Quirks catalogs current | pass | `docs/midnight-quirks.md` and `docs/forever-quirks.md` present, stamped 2.154.0; Clients is retail+forever |
| releasing-§2.B7 | Loads clean on each client | block | REL-LOAD-1, `docs/smoke-tests.md:2768`: "Retail: owner reported pass (2026-12-25); Forever: owner reported pass (2026-12-25)". Both dates are before the 2.2.0-release date, 2026-12-26 |
| releasing-§2.B8 | No smoke debt since the tag | block | 17 of the 20 checks new or reworded since the tag have a blank Result, listed below |
| releasing-§2.B9 | No open critical or high bug | pass | `gh issue list --repo tusharsaxena/KickCD --state open --label bug` with `severity:critical`, then `severity:high`: both exit 0 and list nothing |
| releasing-§2.B10 | Schema change has an upgrade test | n/a | `NS.SCHEMA_VERSION` is 10 at the tag and at HEAD (`core/Database.lua:51`). The helper answered null because `core/Database.lua` and `core/Database_Migrations.lua` changed; the diff adds login counts and log lines, and no migration step |
| releasing-§2.B11 | Fresh capture for changed hot paths | block | The cast event handlers in `modules/Castbar_Events.lua` and the code they call changed since the tag (below). The newest capture, `docs/perf-analysis/20261210-120710`, is older. No waiver in the attempt file |
| releasing-§2.B12 | Version named everywhere | owed | Until the bump. The TOC and the README top row still say 2.2.0 |
| releasing-§2.B13 | No doc drift outside the README | block | 22 source comments cite a line number that no longer holds what they name, listed below. Asked as `DOCS:source comments:line citations` |
| releasing-§2.B14 | CurseForge page matches the repo | owed | `docs/curseforge.json` is there; after the bump (`/dev-copilot:wow-update-curseforge-project apply`) |
| releasing-§2.B15 | Test and sim data re-looked at | pass | `docs/automated-tests/20270101-030342/ANALYSIS.md`, *Preview and simulation data*: Refreshed, by b890203. `docs/test-sim/2026-12-31-3/03_FIX_LIST.md` has no P1 row |
| releasing-§2.B16 | README passes its check | pass | No finding in 215 lines. Usage counter: 86, 124, 70, 47, 155, 71, 297, configuration line 29 (`README.md:83`), total 879, no table. Tests badge 2223/2223 equals `docs/test-cases.md:2756` |
| releasing-§2.B17 | No open MUST deviation, Medium or above | pass | `docs/audits/2026-12-31/` (against v2.154.0) has one row, KICKCD-G-01, a MUST graded Low. No row is Medium or higher |
| releasing-§2.B18 | Log explains a bug, no unsafe line | pass | `docs/debug-coverage/2026-12-31-3/03_FIX_LIST.md`: nothing to fix; `holds --step debug` prints `holds`. The rows of the earlier bundles were read as built in the diff |
| releasing-§2.W1 | Older smoke debt | warn | 68 checks not cleared, listed below. One is failed: SKIN-37 |
| releasing-§2.W2 | Open lesser bugs, enhancements | warn | No medium or low bug; one enhancement: #2 "Cast bar background animation" (severity:low) |
| releasing-§2.W3 | Screenshots older than the look | warn | Newest screenshot commit 2026-12-27. Settings pages changed after it: 656c7e8 (Tool window scale row), 627af1d and ed6a2f9 (labels), 782f612 (tooltips). Showcase: captured at 57d6170 (2026-12-12), 59 UI commits since. Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots. |
| releasing-§2.W4 | Nothing for players changed | pass | Player files changed since the tag (`nothing_for_players` false), so the warning is not raised |
| releasing-§2.W5 | Seeds against the current build | pass | `seeds.py status`: Retail `CURRENT 12.1.7.71586 (2026-12-30-retail)`, WoW Forever `CURRENT 1.60.1.71619 (2026-12-30-forever)` |
| releasing-§2.W6 | Open MUST deviations graded Low | pass | 0 open. KICKCD-G-01 is closed by 2cd08f0, read at `docs/ARCHITECTURE.md:265` |
| releasing-§2.W7 | Noisy debug output, small gaps | pass | No open row. Counts per client, Retail / WoW Forever: 102 / 102 lines in a normal session, 0 / 0 in a steady state, 91 / 88 in the report |

Verdict: blocked by B7, B8, B11, B13, and by 3 open questions that change files or block the release (1 of them blocks it).

## B4: the commit gate at HEAD

- `ka0s-bounded lua tests/run.lua`: 2223 passed, 0 failed, 1 skipped
- `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua`: 2213 passed, 0 failed, 11 skipped
- The same two in shards: 2223 passed, 0 failed; 2213 passed, 0 failed. Run with `--jobs 4`, not the `--jobs auto` that
  `CLAUDE.md` writes, because this run was held to four jobs
- `ka0s-bounded luacheck .`: 0 warnings, 0 errors in 193 files
- `python3 -m unittest discover -s tools/seeds -p 'test_*.py'`: 56 tests, OK

## B8: checks new since 2.2.0-release

- SPELLS-30 (`docs/smoke-tests.md:1208`): new since tag, blank. Retail. Supernova on Fire and Frost Mage
- SPELLS-31 (`docs/smoke-tests.md:1211`): new since tag, blank. Retail. Gouge on every Rogue spec
- SPELLS-32 (`docs/smoke-tests.md:1214`): new since tag, blank. Retail. Thunderstorm on Enhancement Shaman
- SPELLS-33 (`docs/smoke-tests.md:1217`): new since tag, blank. Retail. Repentance, Silence (Discipline) and Psychic Horror gone
- SPELLS-34 (`docs/smoke-tests.md:1221`): new since tag, blank. Retail. No Nightborne racial
- SIM-34 (`docs/smoke-tests.md:1525`): new since tag, blank. Both clients. A friendly caster and a kick you cannot use
- SIM-35 (`docs/smoke-tests.md:1537`): new since tag, blank. Retail. An empowered cast in `friend`
- DIAG-52 (`docs/smoke-tests.md:1794`): new since tag, blank. A cast that shows no bar says why
- DIAG-53 (`docs/smoke-tests.md:1799`): new since tag, blank. One line at each end of a cast
- DIAG-54 (`docs/smoke-tests.md:1804`): new since tag, blank. A grid already hidden says so
- DIAG-55 (`docs/smoke-tests.md:1808`): new since tag, blank. What an update changed, at login
- DIAG-56 (`docs/smoke-tests.md:1812`): new since tag, blank. The cooldowns report in combat
- FADE-13 (`docs/smoke-tests.md:2377`): new since tag, blank. The Tool window scale tooltip names KickCD's windows
- SREV-11 (`docs/smoke-tests.md:2749`): new since tag, blank. Both clients. Auto cast frequency sliders reach 0.125
- SREV-12 (`docs/smoke-tests.md:2750`): new since tag, blank. Both clients. Hold label and Enable cast bar tooltip
- SREV-13 (`docs/smoke-tests.md:2751`): new since tag, blank. Both clients. Text label placement wording
- SREV-14 (`docs/smoke-tests.md:2760`): new since tag, blank. Both clients. Ready glow rows name their trigger
- Cleared: FADE-11 (`docs/smoke-tests.md:2363`) and FADE-12 (`:2372`), 2026-12-29; SCOV-9 (`:2710`), 2026-12-25

## B11: the hot paths that changed

Base: 2.2.0-release, later than the newest capture (`docs/perf-analysis/20261210-120710`, committed 2026-12-10). The
2026-12-31 record said none had changed; the accepted fixes landed after it.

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
- The rest is defaults, locale strings, settings rows, migration logging and comments.

Files in the range:

- `core/Constants.lua`
- `core/Database.lua`
- `core/Database_Migrations.lua`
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
- `modules/Cooldowns.lua`
- `modules/Diagnostics.lua`
- `modules/IconGrid.lua`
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

## B13: findings

- `modules/IconGrid_Handle.lua:27` cites `modules/IconGrid.lua:493-497`; the "small invisible square" comment is at `:547`
- `modules/IconGrid_Handle.lua:39` cites `modules/IconGrid.lua:576`; `SetMovable(true)` is at `:649`
- `modules/IconGrid_Handle.lua:50` cites `settings/Panel_Render.lua:133`; the Target / Focus pick is at `:137`
- `modules/IconGrid_Handle.lua:69` cites `modules/IconGrid.lua:528-529`; `SetAlpha` is at `:593`
- `modules/IconGrid_Handle.lua:79` cites `modules/IconGrid.lua:537`; `onDragStart` is at `:602`
- `modules/IconGrid_Handle.lua:83` cites `modules/IconGrid.lua:568`; the grid is created on `UIParent` at `:640`
- `modules/Castbar_Handle.lua:56` cites `settings/Panel_Render.lua:133`; the same pick, at `:137`
- `core/EnvSetup.lua:43` cites `core/KickCD.lua:116`; the comment on the deprecated global is at `:200`
- `.luacheckrc:160` cites `settings/Slash.lua:323`; `SlashLib:New(d)` is at `:354`
- `tests/test_icongrid_handle.lua:7` cites `modules/IconGrid.lua:493-497`; as above, `:547`
- `tests/test_icongrid_handle.lua:290` cites `modules/IconGrid.lua:537`; as above, `:602`
- `tests/run.lua:432` cites `defaults/Profile.lua:414`; the Focus `link = true` default is at `:492`
- `tests/test_constants.lua:68` cites `test_options_panel.lua:70`; the case is at `:71`
- `tests/test_locale.lua:212` cites `settings/Spells_Rows.lua:36-37`; the two texture paths are at `:50-51`
- `tests/test_options_panel_degraded.lua:95` cites `core/DebugLogSetup.lua:74`; the "console window is unavailable" text is at `:87`
- `tests/test_perfsetup.lua:718` cites `modules/Castbar.lua:520`; `onUpdate` is at `:543`; the `:525` and `:552` beside it moved too
- `tests/test_perfsetup.lua:731` cites `modules/Castbar.lua:531`; the no-duration exit is at `:554`
- `tests/test_slash.lua:642` cites `settings/Slash.lua:551`; the byte-identical note is at `:560`
- `tests/test_source_style.lua:20` cites `tests/run.lua:117-126`; `mocks._G` is published at `:177`
- `tests/test_surface_parity.lua:103` cites `core/DebugLogSetup.lua:168`; the instance is built at `:212`
- `tests/test_surface_parity.lua:120` cites `tests/test_debuglogsetup.lua:70`; the window is shown at `:69`; `:70` hides it
- `tests/test_surface_parity.lua:134` cites `settings/Slash.lua:353`; the local stub is at `:354`

The first list, in the 2026-12-31 record, had nine of these. It was never put to the owner as a question, so nothing was
done with it, and later commits moved the lines again. `/dev-copilot:sync-docs` does not catch them, because each number
still falls inside its file.

How this was read: `/dev-copilot:sync-docs` ran in full in this chain (e38baea), `holds --step docs` prints `holds`, and only
`docs/automated-tests/` and the attempt file changed since. This run added its own pass over the comment citations,
the documentation map (every file and store under `docs/` is named) and the file list in `docs/module-map.md`. The larger
pages were not read again end to end.

## B17 and W6: the audit's MUST rows

- KICKCD-G-01 (Low): closed by 2cd08f0. `docs/ARCHITECTURE.md:265` names *Frame strata* (`general.strata`), as the code has it.

## W1: older smoke debt (68)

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
