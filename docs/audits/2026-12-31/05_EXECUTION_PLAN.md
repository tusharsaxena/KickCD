# KickCD: Execution Plan (2026-12-31)

Keyed to `02_DEVIATIONS.md` and `04_TECHNICAL_DESIGN.md`. The row waits for the owner's ruling.

| Row | Deviation | Grade | Work | Files | Done when |
|---|---|---|---|---|---|
| **P1** | `KICKCD-G-01` | Low, MUST | Correct the hub's strata text (design 1) | `docs/ARCHITECTURE.md` | `grep -n 'no player-chosen strata' docs/ARCHITECTURE.md` prints nothing, and the hub names `general.strata` |

It does not block a release: `releasing-§2.B17` holds one only for an open MUST of Medium grade or higher.

**Gate.** `lua tests/run.lua`, `KA0S_KIT_CLIENT=forever lua tests/run.lua` and
`~/.claude/dev-copilot/bin/ka0s-bounded luacheck .`, all clean. The commit subject starts with the
deviation id.

**Owner only.** Nothing. The change is not visible in the game.
