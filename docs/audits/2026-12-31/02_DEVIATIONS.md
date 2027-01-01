# KickCD: Deviations (2026-12-31)

**Addon:** Ka0s KickCD 2.2.0 · **HEAD:** `963ac4c` · **Standard:** **v2.154.0 (2026-12-31)**

## The two tallies, and their basis

| Tally | Count | Basis |
|---|---|---|
| **Headline (roots only)** | **1** | One row per independent cause |
| **Total including dependents** | **1** | No row is `derived from` another |
| **MUST failures** (roots; also with dependents) | **1** | `G-01` |
| **SHOULD failures** | **0** | |

**By impact grade** (the same for both tallies): High **0** · Medium **0** · Low **1** · Info **0**.

**Verdict: minor deviations.** The one open row is a wrong sentence in an engineer's document.

## Low

| ID | Rule | Grade | Deviation | Fix direction |
|---|---|---|---|---|
| **KICKCD-G-01** | `documentation-§5` (docs kept in sync with the code), **MUST** | Low | **The hub denies a setting the addon has.** `docs/ARCHITECTURE.md:265` says "KickCD has no player-chosen strata setting." *Frame strata* (General > Advanced, `general.strata`) has existed since 2026-12-24 (`settings/General.lua:317`, read by `core/Util.lua:33`). `docs/schema.md:174` and `docs/settings-panel.md:499` describe it correctly, so the doc set contradicts itself. `:251` also gives the HUD tier as `MEDIUM` without saying that is only the default. | Replace the sentence, and mark `MEDIUM` as the default. |

The previous audit missed this row: the sentence was already false at its HEAD.

## Movement since 2026-12-30 (v2.153.1)

| Prior id | Status today |
|---|---|
| `KICKCD-F-01` | **Closed.** The hold is a `C_Timer.NewTimer` handle (`modules/Castbar.lua:784`), canceled by `cancelHold` (`:729`), with its own step-4 case (`tests/test_disabled.lua:287`) |
| `KICKCD-F-02` | **Closed.** The six statements were corrected and the map names the missing store |
| `KICKCD-F-03` | **Closed.** The seven rows name the tracked id and an owner (`docs/automated-tests/RESULTS.md:193-201`) |
| `KICKCD-E-06` | **Closed.** The hub is 438 lines against a SHOULD of roughly 400. Its two largest sections, the map and the deviation register, may not spill |

`modules/Castbar.lua` and `tests/test_settings_spells_editor.lua` are still *Accepted* and reach a
third release run at the next release. They are not a finding today.

## Recorded deviations: accepted, not re-filed, not counted

All nine rows of `docs/ARCHITECTURE.md` `## Documented deviations`. No trigger was found to have fired,
and v2.154.0 changed none of the rules they cite.
