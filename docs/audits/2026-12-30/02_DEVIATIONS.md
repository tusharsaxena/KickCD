# KickCD: Deviations (2026-12-30)

**Addon:** Ka0s KickCD 2.2.0 · **HEAD:** `cef4f19` · **Standard:** **v2.153.1 (2026-12-30)**

## The two tallies, and their basis

| Tally | Count | Basis |
|---|---|---|
| **Headline (roots only)** | **4** | One row per independent cause |
| **Total including dependents** | **4** | No row is `derived from` another |
| **MUST failures** (roots; also with dependents) | **3** | `F-01`, `F-02`, `F-03` |
| **SHOULD failures** | **1** | `E-06` |

**By impact grade** (the same for both tallies): High **0** · Medium **1** · Low **3** · Info **0**.

**Verdict: minor deviations.** Nothing breaks a default session or a default profile.

## Medium

| ID | Rule | Grade | Deviation | Fix direction |
|---|---|---|---|---|
| **KICKCD-F-01** | `slash-commands-§7` (*Every timer, ticker and `OnUpdate` is canceled*: a feature-path callback that can fire after a stand-down MUST be armed on a cancelable timer, and canceled at stand-down), **MUST** | Medium | **The cast bar's hold timer survives a stand-down.** `modules/Castbar.lua:770` arms `_G.C_Timer.After(hold, …)`, up to 3 s, when a cast ends and *Hold after a cast ends* is above 0. It returns no handle. `Castbar:Suspend` drops the token through `Stop`, so the callback wakes, compares and does nothing; the rule makes it a finding whatever the body does. The conformance suite's step 4 (`tests/test_disabled.lua:223`) never arms it, so the gate is green over it. **Why Medium:** a player can reach it, and it is the same shape the previous audit graded Medium (`E-02`). It is the mild end of that grade: the setting defaults to 0, the timer fires once, and nothing is written, printed or shown. | Arm it with `C_Timer.NewTimer`, keep the handle, cancel it in `Castbar:Stop` and `Castbar:Start`. Add the step-4 case. |

## Low

| ID | Rule | Grade | Deviation | Fix direction |
|---|---|---|---|---|
| **KICKCD-F-02** | `documentation-§5` (docs and comments kept in sync with the code) and `documentation-§3` (each frozen store named once in the map), **MUST** | Low | **Six live statements no longer match the code, and the map omits one store.** (1) `docs/ARCHITECTURE.md:191` and (2) `docs/module-map.md:554` say scheduling is `After` "plus one `NewTimer` behind the options drag throttle"; there are five `NewTimer` sites and one `NewTicker`. (3) `docs/ARCHITECTURE.md:376` names three commands the plugin retired for `/dev-copilot:wow-settings`. (4) `KickCD.toc:184` says the probe's events reach "its private frame"; it uses an AceEvent target, and `:182` names the alias rather than the verb. (5) `core/LifecycleSetup.lua:113-114` counts five Spells-page subscriptions; there are seven. (6) `docs/settings-panel.md:515` and `:520` cite lines that hold neither the 0.1 s ticker nor the icon crop. (7) `docs/ARCHITECTURE.md` `## Documentation map` never names `docs/pre-release-checklist/`, which holds a tracked bundle. No player is affected. | Correct each one, and cite a symbol instead of a line (`documentation-§6`). |
| **KICKCD-F-03** | `automated-tests-§4` and `performance-§10` (an entry accepted across three consecutive release runs is fixed, or converted to a tracked deviation with an ID and an owner), **MUST**; anti-pattern #53 | Low | **Seven watch-list entries have reached the three-release limit.** `core/KickCD.lua`, `locales/enUS.lua`, `modules/IconGrid.lua`, `modules/IconGrid_Render.lua`, `settings/Spells.lua`, `tests/test_castbar_frame.lua` and `tests/test_schema.lua` read *Accepted* at 2.0.0, 2.1.0 and 2.2.0. The record itself says each is "owed a fix or a tracked deviation ID before the next release" (`docs/automated-tests/RESULTS.md:193-201`). All are file length, 1048 to 1289 lines; no function is over CCN 15. | Convert the seven to tracked entries with an owner before the next release run, and peel `settings/Spells.lua` first when it is next worked on. |
| **KICKCD-E-06** | `documentation-§3` (*the whole file SHOULD stay under roughly 400 lines*), **SHOULD** | Low | **Recurs, smaller.** `docs/ARCHITECTURE.md` is 525 lines, down from 661 after `## Skins` moved to `docs/skins.md`. The map and the deviation register (123 lines) may not spill. `## Settings schema` (63) and `## Module map` (54) are the largest that may. | Move `## Settings schema` into `docs/schema.md` and trim `## Module map` to a summary and one link. |

## Movement since 2026-12-08 (v2.127.0)

| Prior id | Status today |
|---|---|
| `KICKCD-E-01` | **Closed.** `standDown()` stops a running probe, and a start while down refuses |
| `KICKCD-E-02` | **Closed.** Both timers hold a handle or are flushed. `F-01` is a new site added on 2026-12-24 by `d09c85e`, not a survivor |
| `KICKCD-E-03` | **Closed** in code. The TOC comment left behind is in `F-02` |
| `KICKCD-E-04` | **Closed.** `probe` is a top-level verb |
| `KICKCD-E-05` | **Closed.** The map carries all three rows and the Clients trigger |
| `KICKCD-E-06` | **Recurs** |
| `KICKCD-E-07` | **Closed.** Both keys are named at `docs/schema.md:51-59` |
| `KICKCD-E-08` | **Closed.** Reach, baseline and Sim mode are asserted |
| `KICKCD-E-09` | **Closed.** #38 is `state:done` |
| `KICKCD-E-10` | **Closed.** The `.pkgmeta` comment is rewritten |
| `KICKCD-C-15` | **Closed.** `tests/test_switched_sections.lua` prefixes the reference |
| `KICKCD-B-04` | **Closed.** Three release runs have been recorded since. The newest is 21 commits old with no drift in warnings or band |

## Recorded deviations: accepted, not re-filed, not counted

All nine rows of `docs/ARCHITECTURE.md` `## Documented deviations`. No trigger was found to have fired.

| Rule | Trigger, checked today |
|---|---|
| `savedvariables-§1` (shape-run migrators) | No contrary evidence found; not re-derived in depth |
| `savedvariables-§1` (nested `units`) | Still two units |
| `options-ui-§1` (host media helpers) | Rows still evaluate them at file load |
| `options-ui-§15` (visibility values) | The composer still fixes its own list (`libs/LibKa0s/OptionsComposeMaster.lua:204`) |
| `options-ui-§13` (one unit's Defaults) | §13 still bounds it by the active rail entry. Its fixed tooltip now says "for the <instance> in the band", which supports the row without settling the scope |
| `events-frames-taint-§8` (`safeRender`) | The library publishes no value renderer |
| `options-ui-§14` (two-row band) | No compact `IdInput` form found; §14 still says one row |
| `architecture-§5` (spell entry fields) | The entry shape gained nothing since the 2026-12-14 re-check |
| `options-ui-§16` (*Annotations*) | The tab still holds the tooltip switch |
