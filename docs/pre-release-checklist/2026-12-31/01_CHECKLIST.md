# KickCD: release checklist (2026-12-31, check, standard v2.153.1)

Last release: 2.2.0-release (2026-12-26), 20 commits since (merges left out). HEAD cdbd2c0 on `feat/2026-12-30-pre-release`.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current branch | pass | `git status --porcelain` empty; after `git fetch`, `git rev-list --count HEAD..origin/master` prints 0. Branch `feat/2026-12-30-pre-release` |
| releasing-§2.B2 | LibKa0s is the newest tag | pass | `CLAUDE.md:44` names v1.150.0; newest tag at the remote v1.150.0; the byte-identity test passes in the B4 gate |
| releasing-§2.B3 | Standard reference current | pass | TOC, README badge and `CLAUDE.md` all present; both quirks stamps 2.153.1, current 2.153.1 |
| releasing-§2.B4 | Four-suite battery | block | Commit gate green at HEAD (figures below). No release battery for 2.3.0 under `docs/automated-tests/`; the newest bundle, `20261226-113815`, is 2.2.0's. The tests step held it back: it waits for the six release-blocking questions (below) |
| releasing-§2.B5 | Interface numbers current | pass | `KickCD.toc` 120107, 16001, equal to `retail=120107 forever=16001` as this run's chain worked them out (not an owner confirmation) and to clients-§1 for Forever; `badges_match` true (12.1.7, 1.60.1) |
| releasing-§2.B6 | Quirks catalogs current | pass | `docs/midnight-quirks.md` and `docs/forever-quirks.md` present, stamped 2.153.1; Clients is retail+forever |
| releasing-§2.B7 | Loads clean on each client | block | REL-LOAD-1, `docs/smoke-tests.md:2699`: "Retail: owner reported pass (2026-12-25); Forever: owner reported pass (2026-12-25)". Both dates are before the 2.2.0-release date, 2026-12-26 |
| releasing-§2.B8 | No smoke debt since the tag | block | Three of the five checks new since the tag have a blank Result: SIM-34 (`docs/smoke-tests.md:1508`), SIM-35 (`:1520`), FADE-13 (`:2337`) |
| releasing-§2.B9 | No open critical or high bug | pass | `gh issue list --repo tusharsaxena/KickCD --state open --label bug` with `severity:critical`, then `severity:high`: both exit 0 and list nothing |
| releasing-§2.B10 | Schema change has an upgrade test | n/a | `NS.SCHEMA_VERSION` is 10 at the tag and at HEAD (`core/Database.lua:51`); no migration file changed |
| releasing-§2.B11 | Fresh capture for changed hot paths | n/a | No hot path changed since 2.2.0-release; the diffs read are listed below |
| releasing-§2.B12 | Version named everywhere | owed | Until the bump |
| releasing-§2.B13 | No doc drift outside the README | block | Source comments that misdescribe the code, listed below. The first three wait for the answer to KICKCD-F-02; the nine line citations have no question yet |
| releasing-§2.B14 | CurseForge page matches the repo | owed | `docs/curseforge.json` is there; after the bump (`/dev-copilot:wow-update-curseforge-project apply`) |
| releasing-§2.B15 | Test and sim data re-looked at | block | No release bundle for 2.3.0, so no `ANALYSIS.md` records the re-look. The re-look itself is done: `docs/test-sim/2026-12-30/03_FIX_LIST.md` has no P1 row and nothing deferred |
| releasing-§2.B16 | README passes its check | pass | No finding in 215 lines. Usage counter: 86, 124, 70, 47, 155, 71, 297, configuration line 29 (`README.md:83`), total 879, no table. The question `README:Tool window scale` is not a finding against the README's shape, but it is open and holds the verdict |
| releasing-§2.B17 | No open MUST deviation, Medium or above | block | `docs/audits/2026-12-30/` (against v2.153.1): KICKCD-F-01, a MUST graded Medium, is open. No commit names it, and `modules/Castbar.lua:770` still arms `_G.C_Timer.After(hold, ...)` with no handle |
| releasing-§2.B18 | Log explains a bug, no unsafe line | block | `docs/debug-coverage/2026-12-30/`, which still covers the tree (`holds`): DC-1 to DC-5 are open, with no commit and the cited code unchanged at HEAD (below) |
| releasing-§2.W1 | Older smoke debt | warn | 68 checks not cleared, listed below. One is failed: SKIN-37 |
| releasing-§2.W2 | Open lesser bugs, enhancements | warn | No medium or low bug; one enhancement: #2 "Cast bar background animation" (severity:low) |
| releasing-§2.W3 | Screenshots older than the look | warn | Newest screenshot commit 2026-12-27; 656c7e8 (2026-12-28) added the Tool window scale row to General -> Window. Showcase: staleness unknown (capture.commit 57d6170cb0c7920a610332e8d73a185c4fb2f12f does not resolve in this repo: git did not run) |
| releasing-§2.W4 | Nothing for players changed | n/a | Player files changed since the tag (`nothing_for_players` false) |
| releasing-§2.W5 | Seeds against the current build | pass | `seeds.py status`: Retail `CURRENT 12.1.7.71586 (2026-12-30-retail)`, WoW Forever `CURRENT 1.60.1.71619 (2026-12-30-forever)` |
| releasing-§2.W6 | Open MUST deviations graded Low | warn | 2: KICKCD-F-02 (stale statements; its docs half is done, two code comments are left), KICKCD-F-03 (seven watch-list files accepted for three releases) |
| releasing-§2.W7 | Noisy debug output, small gaps | warn | 6 open rows: 1 noise, 5 missing (below). Counts per client, Retail / WoW Forever: 90 / 90 lines in a normal session, 0 / 0 in a steady state, 90 / 87 in the report |

Verdict: blocked by B4, B7, B8, B13, B15, B17, B18, and by 56 open questions that change files or block the release (6 of them block it).

## B4: the commit gate at HEAD

- `ka0s-bounded lua tests/run.lua`: 2196 passed, 0 failed, 1 skipped
- `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua`: 2186 passed, 0 failed, 11 skipped
- The same two with `--jobs auto`: 2196 passed, 0 failed; 2186 passed, 0 failed (16 shards)
- `ka0s-bounded luacheck .`: 0 warnings, 0 errors in 193 files
- `python3 -m unittest discover -s tools/seeds -p 'test_*.py'`: 56 tests, OK

The battery waits for these answers, and for the accepted ones to be built:

- `KICKCD-F-01`
- `DEBUG:unsafe:modules/Cooldowns.lua:DebugDump`
- `DEBUG:unsafe:core/Events.lua:failed`
- `DEBUG:missing:modules/Castbar_Events.lua:OnCastStart`
- `DEBUG:missing:modules/IconGrid_Visibility.lua:RefreshVisibility`
- `DEBUG:missing:core/Database_Migrations.lua:migrateDebug`

## B8: checks new since 2.2.0-release

- SIM-34 (`docs/smoke-tests.md:1508`): new since the tag, blank
- SIM-35 (`docs/smoke-tests.md:1520`): new since the tag, blank
- FADE-13 (`docs/smoke-tests.md:2337`): new since the tag, blank
- FADE-11 (`docs/smoke-tests.md:2323`), FADE-12 (`:2332`): new since the tag, cleared 2026-12-29

## B11: why no hot path changed

Base: 2.2.0-release, later than the newest capture (`docs/perf-analysis/20261210-120710`). No added or removed line in
the diff sets an `OnUpdate`, registers an event or starts a timer.

- `modules/SimDrivers.lua`, `modules/SimScenario.lua`, `modules/SimWorld.lua`: the diffs name `UNIT_SPELLCAST_*`, but
  as events the simulator replays while a session runs. The engine's cast handlers did not change, and outside a session
  `modules/SimWorld.lua`'s readers hand the call straight to the client (`if not world() then return fallback(...)`).
- `libs/LibKa0s/ChartsHeatmap.lua` adds hover tooltips to a heatmap, `TooltipBlockRoles.lua` a block header and hint.
  KickCD builds no chart and no tooltip block: neither major is named in `core/`, `modules/` or `settings/`.
- `libs/LibKa0s/OptionsSkinPicker.lua` holds an `OnUpdate` that the diff does not touch.
- `libs/LibKa0s/OptionsWidgets.lua` and `OptionsDefaultLine.lua` work out a settings row's default sentence when the
  mouse is over it, on the settings page only.
- The rest is defaults, locale strings, a settings row, seed header comments, and library windows and settings.

Files read:

- `core/FadeSetup.lua`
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
- `libs/LibKa0s/WidgetsToolScale.lua` (vendored)
- `locales/enUS.lua`
- `modules/SimDrivers.lua`
- `modules/SimScenario.lua`
- `modules/SimWorld.lua`
- `settings/General.lua`

## B13: findings

- `core/LifecycleSetup.lua:113`: counts five Spells page subscriptions (two messages, three game events); there are seven, two messages and the five events of `PANEL_EVENTS` in `settings/Spells.lua` (KICKCD-F-02)
- `KickCD.toc:182`: names `/kcd debug probe`, the alias, where `/kcd probe` is the verb (KICKCD-F-02)
- `KickCD.toc:184`: says probe events reach a private frame that is gone (KICKCD-F-02)

Line citations that no longer point at what they name:

- `modules/IconGrid_Handle.lua:27` cites `modules/IconGrid.lua:493-497`; the "small invisible square" comment is at `:522`
- `modules/IconGrid_Handle.lua:39` cites `modules/IconGrid.lua:576`; `SetMovable(true)` is at `:622`
- `modules/IconGrid_Handle.lua:50` cites `settings/Panel_Render.lua:133`; the Target / Focus pick is at `:137`
- `modules/IconGrid_Handle.lua:69` cites `modules/IconGrid.lua:528-529`; `SetAlpha` is at `:566`
- `modules/IconGrid_Handle.lua:79` cites `modules/IconGrid.lua:537`; `onDragStart` is at `:575`
- `modules/Castbar_Handle.lua:56` cites `settings/Panel_Render.lua:133`; the same pick, at `:137`
- `tests/test_icongrid_handle.lua:7` cites `modules/IconGrid.lua:493-497`; as above
- `tests/test_icongrid_handle.lua:290` cites `modules/IconGrid.lua:537`; as above
- `.luacheckrc:160` cites `settings/Slash.lua:323`; `SlashLib:New(d)` is at `:354`

How this was read: `/dev-copilot:sync-docs` ran in full earlier in this chain (89bc9c1), and since then only `README.md`
and the attempt file changed. This run added its own pass over the comment citations, the source files and the
documentation map (every file and store under `docs/` is named). The larger pages were not read again end to end, and
the line citations in `tests/` were checked only where listed.

## B17 and W6: the audit's MUST rows

- KICKCD-F-01 (Medium): open, `modules/Castbar.lua:770`
- KICKCD-F-02 (Low): open; the docs half was corrected by 89bc9c1, the code comments are B13's first three findings
- KICKCD-F-03 (Low): open, `docs/automated-tests/RESULTS.md:193`
- KICKCD-E-06 is a SHOULD and counts in neither

No row was closed by a commit.

## B18: blocking rows

- DC-1 `DEBUG:unsafe:modules/Cooldowns.lua:DebugDump`, `modules/Cooldowns.lua:850`: the name goes straight into the format call
- DC-2 `DEBUG:unsafe:core/Events.lua:failed`, `core/Events.lua:49`: `NS.SafeToString(err)` is built before the logging check
- DC-3 `DEBUG:missing:modules/Castbar_Events.lua:OnCastStart`, `modules/Castbar_Events.lua:93`: the handlers return with no line
- DC-4 `DEBUG:missing:modules/IconGrid_Visibility.lua:RefreshVisibility`, `modules/IconGrid_Visibility.lua:141`: the line is written only when the grid flips
- DC-5 `DEBUG:missing:core/Database_Migrations.lua:migrateDebug`, `core/Database_Migrations.lua:117`: the line is gated on logging, which is off at login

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

SIM-4 (`docs/smoke-tests.md:1230`) is here because this chain withdrew its pass: its scenario list gained `friend`.

## W7: open rows that do not block

- `DEBUG:missing:settings/SchemaSetup.lua:fmtSetValue:units.target.castbar.interruptible.barColor` (`settings/SchemaSetup.lua:76`)
- `DEBUG:missing:modules/IconGrid.lua:Layout` (`modules/IconGrid.lua:539`)
- `DEBUG:missing:modules/Cooldowns.lua:OnPlayerEnteringWorld` (`modules/Cooldowns.lua:738`)
- `DEBUG:missing:core/SkinSetup.lua:MaybeShowSkinPicker` (`core/SkinSetup.lua:484`)
- `DEBUG:noise:modules/IconGrid_Visibility.lua:logGateChange` (`modules/IconGrid_Visibility.lua:262`)
- `DEBUG:missing:docs/debug.md:not-traced-on-purpose` (`docs/debug.md:127`)
