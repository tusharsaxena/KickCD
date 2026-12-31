# Test and sim mode re-look: coverage and standards check (2026-12-31)

`U` the unlock preview, `S:<scenario>` a scenario, `K:<file>` a headless case, `M:<ID>` a smoke row,
`n/a` cannot apply. Only rows touched since 2026-12-30 are listed. Every row of the earlier matrices
keeps its mark, and rows R1 to R8 of the 2026-12-30 matrix carry their *after* marks.

## Matrix

| # | Row | Unlock | Scenarios | Suites | Smoke | Clients |
|---|---|---|---|---|---|---|
| Q1 | The new Retail list entries as icons | U (the player's list) | S:any (the player's list) | K:test_spells_forever (the file's digest) | M:SPELLS-30 to 34 | Retail |
| Q2 | A list with no interrupt, its first entry as the kick | U | S:any, on such a spec | K:test_sim_session | none owed: the design's fallback, unchanged | Retail |
| Q3 | A held cast bar, its end, and a session stop during it | n/a (skipped while unlocked) | S:pull | K:test_sim_e2e | M:SIM-33 | both |
| Q4 | `/kcd disable` during a hold | n/a | n/a (a disable ends the session first) | K:test_disabled, K:test_sim_interference | none owed: nothing changes on screen | both |
| Q5 | More icons than the grid holds | U (a small grid) | S:any, at the player's setting | K:test_icongrid_layout_pass, K:test_diagnostics | M:GRID-2 | both |
| Q6 | The Auto cast glow at its default frequency | n/a (a ready glow is live) | S:friend, S:any with the style chosen | K:test_settings_review | M:SREV-11 | both |

| Client | Rows | Seen in the preview or a session | Headless only, by nature | Gaps |
|---|---|---|---|---|
| Retail | 6 | 5 | 1 (Q4) | 0 |
| WoW Forever | 4 (Q3 to Q6) | 3 | 1 (Q4) | 0 |

## Event-driven features with no scenario step

None new. An empowered cast's pushback is still not proposed, for the 2026-12-30 reason.

## Standards check (v2.153.1)

| Rule | Status |
|---|---|
| preview-mode, the **Exception** (unlock is the preview) | compliant, unchanged |
| preview-mode, *The in-game simulator* | compliant, unchanged; a session's stop still takes a held bar with it |
| preview-mode, *Sample characters* | compliant, unchanged |
| preview-mode, *Kept current at every release*: coverage | no gap (the matrix) |
| the same: currency | current (`01_INVENTORY.md` 1.4) |
| the same: fidelity | current: all six scenarios play to their end on all 40 Retail lists |
