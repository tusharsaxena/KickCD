# KickCD: pre-release checklist, 2026-12-26

Standard v2.142.0 (fetched; the sibling checkout is clean at 10ff37b = `git ls-remote origin master`).
HEAD 039a553 ("Release 2.2.0") on master, pushed. Last release 2.1.0-release (2026-12-17), 64 commits
since. Run as releasing-§4 step 7 with `interface=120107`. Since the morning's run at eb10cc1, three commits
landed: bd7aa56 (a refused battery's bundle), 2faa8d5 (the simStartPull perf ceilings in tests/perf.lua) and
039a553 (the bump: TOC, `NS.VERSION`, the README's 2.2.0 row, the release bundle and the morning record).

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current default branch | pass | on master (default); `branch.dirty` empty (record left out); `git fetch` ok, 0 behind and 0 ahead of origin/master |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | CLAUDE.md:44 v1.142.0 = newest remote tag v1.142.0; byte identity proved by the commit gate (B4) |
| releasing-§2.B3 | Standard reference current | pass | three places present (KickCD.toc:12 `## X-Standard:`, the README standard badge, CLAUDE.md `## Standards compliance (read first)`); quirks stamps v2.142.0 = current (docs/midnight-quirks.md:5, docs/forever-quirks.md:5) |
| releasing-§2.B4 | Four-suite battery | pass | check: `ka0s-bounded lua tests/run.lua` 2185 passed / 0 failed / 1 skipped, `KA0S_KIT_CLIENT=forever` 2175 passed / 0 failed / 11 skipped, `ka0s-bounded luacheck .` 0 warnings / 0 errors in 193 files, seed tests 56 OK, at 039a553. Bump: docs/automated-tests/20261226-113815/manifest.json (release 2.2.0, at 2faa8d5, verdict green): lint 0/0 in 193 files, tests 2185 passed / 0 failed / 1 skipped, perf 57/57 budgets, complexity pass with 0 warnings (max CCN 15), `blindFiles` 0 |
| releasing-§2.B5 | Interface numbers current | pass | KickCD.toc:1 `120107, 16001` (Retail · Forever shape); Retail 120107 = the owner's confirmed Live number (`interface=120107`); Forever 16001 = clients-§1; README badges 12.1.7 and 1.60.1 match |
| releasing-§2.B6 | Quirks catalogs current | pass | docs/midnight-quirks.md and docs/forever-quirks.md present and expected for retail+forever, both stamped v2.142.0 |
| releasing-§2.B7 | Loads clean on each client | pass | docs/smoke-tests.md:2646 REL-LOAD-1 `Retail: owner reported pass (2026-12-25); Forever: owner reported pass (2026-12-25)`, both on or after 2026-12-17 |
| releasing-§2.B8 | No smoke debt since the tag | pass | 49 checks new since the tag, `smoke.blocking` empty |
| releasing-§2.B9 | No open critical/high bug | pass | `timeout 30 gh issue list --repo tusharsaxena/KickCD --state open --label bug --label severity:critical` and the same with `severity:high`: both `[]` |
| releasing-§2.B10 | Changed schema has upgrade test | n/a | `schema.changed` false: SCHEMA_VERSION 10 at the tag and at HEAD (core/Database.lua:51), no migration file changed |
| releasing-§2.B11 | Changed hot paths have a fresh capture | pass (owner waiver) | hot-path code changed since the tag (list below) and the newest capture, docs/perf-analysis/20261210-120710 (2026-12-10), predates it; the owner waived B11 for this release in KickCD (no fresh in-game capture; Ka0sAddonsCommonTasks docs/2026-12-26-RELEASE/00_PLAN.md, Rulings). The three commits since the morning run change no handler (2faa8d5 is tests/perf.lua, 039a553 only `NS.VERSION`) |
| releasing-§2.B12 | Version named everywhere | pass | KickCD.toc:5 `## Version: 2.2.0`; core/KickCD.lua:37 `NS.VERSION = "2.2.0"`; README.md:196 top Version History row `2.2.0`, dated 2026-12-26; no README badge carries the version (the CurseForge badge is live); no doc names 2.1.0 as the current version |
| releasing-§2.B13 | No doc drift outside the README | pass | morning re-scan (SD-FIN-10 e4684ee plus the release fixes) still holds; since eb10cc1: tests/perf.lua's simStartPull ceilings (2faa8d5, cited by no doc outside the frozen automated-tests bundles), the version strings (039a553) and generated bundles; report-only re-scan found no count claim, citation or version mention stale |
| releasing-§2.B14 | CurseForge page matches the repo | pass | published (KickCD.toc:13 `## X-Curse-Project-ID: 1530802`); docs/curseforge.json present at HEAD (last changed e3db2a5, 2026-12-13); the lead ran `/dev-copilot:wow-update-curseforge-project apply` after the push (Ka0sAddonsCommonTasks docs/2026-12-26-RELEASE/CF_SYNC.md, table row KickCD 1530802): save PUT answered 200 with the 2.2.0 row, the public page shows 2.2.0 dated 2026-12-26, name, slug and summary equal the repo, no other managed source changed since the 2026-12-24/25 sync; README unchanged since that pass. No browser opened by this run (the lead's instruction) |
| releasing-§2.B15 | Test and sim re-look | pass | docs/automated-tests/20261226-113815/ANALYSIS.md, *Preview and simulation data*: Answer Refreshed (71f8175, TS3-1 to TS3-6, docs/test-sim/2026-12-26/) |
| releasing-§2.B16 | README passes wow-readme check | pass | README.md 215 lines; the morning's full check passed (rules below) and the only README change since is the 2.2.0 Version History row (039a553), which keeps the row shape (`<br>` separators only, no numbered list, no placeholder); counter re-run, rows below; tests badge 2185/2185 = docs/test-cases.md:2718 Total |
| releasing-§2.W1 | Older smoke debt | warn | 67 older checks not cleared: 59 blank, 7 no Result line, 1 failed (list below) |
| releasing-§2.W2 | Open lesser bugs and enhancements | warn | bug medium 0, bug low 0; enhancement 1: #2 Cast bar background animation (severity:low) |
| releasing-§2.W3 | Screenshots older than the look | warn | media/screenshots/ last 2026-12-12; visual commits since the tag (list below) |
| releasing-§2.W4 | Nothing for players changed | pass | `pkgmeta.nothing_for_players` false |

## B11: hot-path files and handlers (diff from 2.1.0-release)

- modules/Castbar.lua: the cast bar's `onUpdate` (timeText branches on `timeRemaining`); the `EndCast` hold path clears OnUpdate and arms a C_Timer.
- modules/Castbar_Events.lua: the UNIT_SPELLCAST stop handler calls `EndCast` (hold after end, SC-9); `OnCastDelayed` caches the cast config.
- modules/IconGrid_Ticker.lua: the ticker's `_PaintCooldown` dims art through `dimArt` / `SetAlphaFromBoolean`.
- modules/Cooldowns.lua: `Refresh` / `emitState` carry an item `count`; `OnItemsChanged` refreshes on a count change.
- modules/SimDrivers.lua (TS3): sim-only event delivery, runs only in a sim session.
- Judged not hot: core/DebugLogSetup.lua and libs/LibKa0s/DebugLogTiming.lua (long-frame watch OnUpdate set only while logging is on, libs/LibKa0s/DebugLogTiming.lua:209); libs/LibKa0s/TooltipBlock.lua's OnShow hook runs only on tooltips a block watches, and KickCD creates no TooltipBlock.

Waived by the owner for this release.

## B16: README check (wow-readme check, Steps 0-2)

README.md 215 lines, CRLF. Usage outline (counter, re-run on HEAD):

| # | Sub-section | Words |
|---|---|---|
| — | (lead) | 0 |
| 1 | Getting started | 86 |
| 2 | Positions and drag strips | 124 |
| 3 | The spell list | 70 |
| 4 | Visibility | 47 |
| 5 | The Units page and skins | 155 |
| 6 | The minimap button | 71 |
| 7 | The simulator | 294 |
| — | (configuration line, README.md:83) | 29 |
|   | **Total** (target about 1250, cap 1500) | 876 |

Rules: H1, badge row and keep-in-sync (tests 2185/2185 = docs/test-cases.md:2718 Total), description and
clients sentence, Usage (split, budgets: every row within 300, no lead, first-run first, headings, no table,
skin sentence, configuration line naming `/kcd`, `/kcd config` and `/kcd help`), How it works, FAQ,
Troubleshooting, Reporting a bug (fixed text, `/kcd`), Issues, Version History shape (2.2.0 row on top,
README.md:196), Credits, no library inventory, no numbered lists, no angle-bracket placeholders, links,
slash parity (settings CLI, perf and version excepted by the owner's ruling of 2026-12-26): pass. No finding.

## W1: older smoke debt (67)

- Slash: SLASH-15 (no Result line), SLASH-25 (blank)
- Panel: PANEL-8, PANEL-9 (no Result line); PANEL-23, 37, 38, 39 (blank)
- Grid: GRID-14, 17, 22, 23, 24, 25, 26, 27, 28 (blank)
- Cast bar: CAST-10, 11, 15, 19, 20, 21, 22, 23, 24 (blank); CAST-17, CAST-18 (no Result line)
- Focus: FOCUS-7 (no Result line)
- Label: LABEL-16, LABEL-17 (blank)
- Spells: SPELLS-17, SPELLS-18 (blank)
- Simulator: SIM-10, 12, 14, 15, 16, 19, 20, 21, 22, 23 (blank)
- Diagnostics: DIAG-1, 2, 21, 22, 23, 46, 47, 48, 49, 51 (blank)
- Degraded: DEGRADED-17 (blank)
- Layering: LAYER-7 (no Result line), LAYER-9 (blank)
- Skins: SKIN-1, 6, 22, 43, 44, 45, 46, 47, 48 (blank); SKIN-37 (failed)
- Glyphs: GLYPH-1 (blank)

## W3: visual commits since the tag

1d03e7d icon settings (SC-1..31), d09c85e cast bar and position settings, 85926ce Advanced tab and unit
visibility, 5e7db65 Simulator tab folded into General > Advanced, 2c8abcb dependent rows gray, 242cf98
labels and tooltips reworded, d980a5a icon art cropped 0.08, 504380a / eb5680e window and strip titles.
Fix: `/dev-copilot:wow-screenshot-showcase`.

## Smoke checks new since the tag (49, all cleared)

SIM-32, SIM-33, WT-1, PL-1..13, IR-1..7, SCOV-1..15, SREV-1..10, REL-LOAD-1.
