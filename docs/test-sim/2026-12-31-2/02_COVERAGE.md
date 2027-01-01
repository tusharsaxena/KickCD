# Test and sim mode re-look: coverage and standards check (2026-12-31, second pass)

`U` the unlock preview, `S:<scenario>` a scenario, `K:<file>` a headless case. Only rows touched since
the first bundle of the day are listed. Every row of the earlier matrices keeps its mark.

## Matrix

| # | Row | Unlock | Scenarios | Suites | Clients |
|---|---|---|---|---|---|
| V1 | An icon's spell tooltip, placed beside the display | U (the player's list) | S:any, on hover | K:test_icongrid_render | both |
| V2 | The text label with a text typed in settings | U | S:any, at the player's setting | K:test_unitlabel | both |

| Client | Rows | Seen in the preview or a session | Headless only | Gaps |
|---|---|---|---|---|
| Retail | 2 | 2 | 0 | 0 |
| WoW Forever | 2 | 2 | 0 | 0 |

## Event-driven features with no scenario step

None new. An empowered cast's pushback is still not proposed, for the 2026-12-30 reason.

## Standards check (v2.154.0)

| Rule | Status |
|---|---|
| preview-mode, the **Exception** (unlock is the preview) | compliant, unchanged |
| preview-mode, *The in-game simulator* | compliant, unchanged |
| preview-mode, *Sample characters* | compliant, unchanged |
| preview-mode, *Kept current at every release*: coverage | no gap (the matrix) |
| the same: a look only a scenario draws names that scenario | compliant: the hold (`pull`), the uninterruptible color (`miss`), the item count (`item`) |
| the same: currency | current (`01_INVENTORY.md` 1.4) |
| the same: fidelity | current: all six scenarios play to their end headless |
| standalone-windows, the save box (new in v2.154.0) | does not apply to a preview or simulator surface here |
