# Test and sim mode re-look: coverage and standards check (2026-12-31, third pass)

## Matrix

No row is added or changed. No commit since the second bundle of the day changes anything KickCD draws, so
every row of the earlier matrices keeps its mark.

| Client | Rows touched | Gaps |
|---|---|---|
| Retail | 0 | 0 |
| WoW Forever | 0 | 0 |

## Event-driven features with no scenario step

None new. An empowered cast's pushback is still not proposed, for the 2026-12-30 reason.

## Standards check (v2.154.0)

The standard is at the commit the second bundle was checked against, and no preview or simulator surface
changed, so its results stand.

| Rule | Status |
|---|---|
| preview-mode, the **Exception** (unlock is the preview) | compliant, unchanged |
| preview-mode, *The in-game simulator* | compliant: the refusals and the stops are the same, only their debug arguments changed |
| preview-mode, *Sample characters* | compliant, unchanged |
| preview-mode, *Kept current at every release*: coverage | no gap |
| the same: currency | current (`01_INVENTORY.md` 1.4) |
| the same: fidelity | current: `tests/test_sim_e2e.lua` plays all six scenarios to their end on both clients |
