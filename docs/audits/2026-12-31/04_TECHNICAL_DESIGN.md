# KickCD: Technical Design (2026-12-31)

The fix for the one root in `02_DEVIATIONS.md`. Documentation only: no code, string, setting or
SavedVariables change. Nothing here has been applied.

## 1. The hub's strata text (`KICKCD-G-01`)

| Where | Before | After |
|---|---|---|
| `docs/ARCHITECTURE.md:265` | "KickCD has no player-chosen strata setting." | "The player moves the whole HUD tier with *Frame strata* (General > Advanced, `general.strata`: Background, Low, Medium or High), read through `NS.Util.HudStrata`; see [schema.md](schema.md)." |
| `docs/ARCHITECTURE.md:251` | "**HUD (`MEDIUM`)**, one band per unit" | "**HUD (`MEDIUM` by default)**, one band per unit" |

**Risk.** None at run time. The kit's prose, link and line-ending suites cover the edited file.
