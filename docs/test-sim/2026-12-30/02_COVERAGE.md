# Test and sim mode re-look: coverage and standards check (2026-12-30)

`U` the unlock preview, `S:<scenario>` a scenario, `K:<file>` a headless case, `M:<ID>` a smoke row,
`—` a gap, `n/a` cannot apply. The marks are the state **before** the fixes; the last column names the fix.
Every row of the earlier matrices not repeated here keeps its mark: no simulator file or render path
they cite has changed.

## Matrix

| # | Row | Unlock | Scenarios | Suites | Smoke | Clients | Fix |
|---|---|---|---|---|---|---|---|
| R1 | An empowered cast on the bar | n/a (placeholder bar) | — | K (the routes) | M:CAST-14 (live) | Retail | TS-1 |
| R2 | An empowered cast interrupted, and one that runs out | n/a | — | K (the routes) | M:CAST-14 (live) | Retail | TS-1 |
| R3 | A friendly caster opens nothing | n/a (unlocked shows all) | — | K:test_state | M:SIM-2 (not in a session's story) | both | TS-2 |
| R4 | Off cooldown but unusable: not ready, no swipe, glow out | — (live only) | — | K:test_cooldowns | — | both | TS-3 |
| R5 | A kick pressed while unusable | n/a | — | — | — | both | TS-3 |
| R6 | Every known rank unusable at once | n/a | — | K:test_spell_ranks | — | WoW Forever | TS-3 |
| R7 | The step panel at *Tool window scale*, live | n/a | S:any | — | M:FADE-11 | both | TS-5 |
| R8 | Retail secrets on the cast, texture, charge and duration paths | n/a | n/a | K (hand-made traps) | — | Retail | TS-4 |

| Client | Rows | Seen in a session before | After |
|---|---|---|---|
| Retail | 7 (R1 to R5, R7, R8) | 1 (R7) | 6, and R8 headless as it must be |
| WoW Forever | 5 (R3 to R7) | 1 (R7) | 5 |

## Event-driven features with no scenario step

| Feature | Step |
|---|---|
| An empowered cast starts and ends (`UNIT_SPELLCAST_EMPOWER_START` / `_STOP`) | new `EmpowerStart`, Retail alone; ended by `PartyKick` or its own time (TS-1) |
| A spell becomes unusable or usable (`SPELL_UPDATE_USABLE`) | new `Usable` (TS-3) |
| A friendly target starts to cast | the existing `CastStart` on a friendly unit (TS-2) |
| An empowered cast is pushed back (`UNIT_SPELLCAST_EMPOWER_UPDATE`) | not proposed: it takes the channel update's path, which has suite cases |

## Standards check (v2.153.1)

| Rule | Status |
|---|---|
| preview-mode, the **Exception** (unlock is the preview) | compliant |
| preview-mode, *The in-game simulator*: refusals, nothing sent or saved, clean stop, panel on every start, three surfaces | compliant |
| preview-mode, *Sample characters* | compliant; the new friendly caster is the library's healer, read from `Sim.Sample()`, never a typed name or a locale key |
| preview-mode, *MUST NOT hand an invented game-content id to the client* | compliant; both new ids checked above |
| preview-mode, *Kept current at every release* | gaps R1 to R6, closed by this run |
| clients-§4 (declare a client's feature) | compliant: the empowered driver, its events and its step join by `ForClient({ "retail" })` or the scenario's client |
| options-ui-§24 (*Tool window scale*) | compliant; the step panel had no case (TS-5) |
| localization | new labels and `[sim]` lines go through `L` |
| testing (a case that cannot fail) | the hand-made traps of R8 (TS-4) |
