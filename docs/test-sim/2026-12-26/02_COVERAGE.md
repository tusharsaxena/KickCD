# Test and sim mode re-look: coverage and standards check (2026-12-26)

Marks as the command defines them: `U` the unlock preview, `S:<scenario>#<step>` a scenario step,
`K:<file>` a headless case only, `M:<ID>` a smoke row, `—` not covered, `n/a` cannot apply. There is no
test mode (`T`), by the preview-mode exception. Every row is the same on both clients unless the
Clients column says otherwise; "at the player's setting" means the scenario draws the row only when the
player has set it, because a session never writes settings.

## Matrix: the settings added since `2.1.0` (20 rows)

| # | Row | Unlock | Scenarios | Suites | Smoke | Clients |
|---|---|---|---|---|---|---|
| N1 | SC-4 swipe off / on | U (a live cooldown) | S:pull#kick, S:boss (recharge) | K:test_settings_coverage | M:SCOV-4 | both |
| N2 | SC-27 dim text off / on | U (live) | S:pull#kick | K:test_settings_coverage | M:SCOV-5 | both |
| N3 | SC-1 cooldown text offsets, min / max | U (live) | S:pull#kick | K | M:SCOV-2 | both |
| N4 | SC-7 charges anchor, nine points | U (a live charge spell) | S:boss#charges | K | M:SCOV-3 | both |
| N5 | SC-2 charges font block | U (live) | S:boss#charges | K | M:SCOV-7 | both |
| N6 | SC-31 count shown (a carried item) | U (live count) | S:item (reads **1** only) | K:test_settings_coverage:175 | M:SCOV-6 (live) | both |
| N7 | SC-31 count follows a use or a loot | — (live only) | **—** (`ItemUse` moves no count; the world answers 0 or 1) | — | M:SCOV-6 (live) | both |
| N8 | SC-31 secret count reads as none | n/a (out of combat) | n/a (sessions refuse combat) | K:test_settings_coverage:175 (`T.secret`) | — | Retail |
| N9 | SC-3 time format, both values | U (`0.0` / `0.0 / 0.0`) | S:any cast | K | M:SCOV-8 | both |
| N10 | SC-9 hold at 0 | n/a (skipped unlocked) | S:pull#kick (default) | K:test_settings_coverage:286 | M:SCOV-9 | both |
| N11 | SC-9 hold above 0, an interrupted cast frozen | n/a (skipped unlocked) | S:pull#kick, S:leave#kick, at the player's setting | K:test_settings_coverage:294 | M:SCOV-9 (live); no SIM row | both |
| N12 | SC-9 a new cast inside a hold replaces it | n/a | S:pull (the recast after the kick, when hold > pace) | K:294 | M:SCOV-9 | both |
| N13 | SC-9 the second event of the client's end pair ignored (PBR-KC-1) | n/a | **—** (the sim's kick fires `INTERRUPTED` alone, `modules/SimDrivers.lua:316`, `:370`) | K (the PBR-KC-1 case) | M:SCOV-9 (live) | both |
| N14 | SC-9 a session stop during a hold | n/a | S:any stop, uncased | **—** | — | both |
| N15 | SC-26 scale min / max, opacity | U | S:any cast | K | M:SCOV-10 | both |
| N16 | SC-26 opacity as the mask's true arm | n/a (unlocked is never masked) | S:miss#5 (masked, at the player's opacity) | K (plain flag) | — | both |
| N17 | SC-5 typed X/Y, grid and free bar | U | n/a (position) | K | M:SCOV-11, SCOV-12 | both |
| N18 | SC-6 strata, Background to High | U (the drag strip rides the display) | S:any (the sim strip rides the display) | K | M:SCOV-13 / SREV-1 | both |
| N19 | SC-8 a unit's own mode, locked | n/a | S:pull (target and focus, combat edges), at the player's setting | K:test_settings_coverage:445 | M:SCOV-14, SCOV-15 | both |
| N20 | SC-8 unlocked overrides a unit's own mode | U (`IconGrid_Visibility.lua:70`, `Castbar.lua:258`) | n/a (the sim refuses unlocked) | **—** (no SC-8 case runs unlocked) | — | both |

**Totals (per client, the same on both but N8):**

| | Rows | Seen through `U` / `S` | `K` or `M` only | `—` (gap) | n/a only |
|---|---|---|---|---|---|
| Retail | 20 | 17 | 1 (N8) | 2 player-visible (N7, N13 in a session) + 2 suite-depth (N14, N20 uncased) | 0 |
| WoW Forever | 20 | 17 | 0 | the same 2 + 2 | 1 (N8) |

N7 is the one row a player meets live that nothing before it can show. N13 is a fidelity gap in the
event shape (the scenario's kick differs from the client's), not a visible one: with no second event
the bar looks the same. N14 and N20 are drawn correctly by code; neither has a case.

## Event-driven features with no scenario step

| Feature | Step that would exercise it, or why not |
|---|---|
| An item's count falls when you use one, rises when you loot one (SC-31) | `item`'s `ItemUse` takes one from a carried (unworn) item's stack and fires `BAG_UPDATE_DELAYED`; `ItemBack` gives the stack back. TS-1. |
| The client's end pair after a kick (SC-9, PBR-KC-1) | `Kick` and `PartyKick` fire `UNIT_SPELLCAST_STOP` after `_INTERRUPTED` on a cast (a channel's `_CHANNEL_STOP` is already its one end). TS-2. |
| A *failed* cast's end (SC-9) | Not proposed: no enemy cast fails in the story, and a failed and an interrupted end take the same `EndCast` path. Carried as covered by SCOV-9 live. |

## Standards check (v2.142.0)

| Rule | Status |
|---|---|
| preview-mode, *Preview / test mode*, the **Exception** (unlock is the preview, no test mode, no state word on the lock verbs) | compliant, unchanged |
| preview-mode, *Placement outranks a visibility rule out of combat* (a per-display visibility of the display's own is set aside unlocked) | **compliant in code** for SC-8's per-unit rule (`IconGrid_Visibility.lua:70`, `Castbar.lua:258`); no case pins it (TS-4, P3) |
| preview-mode, *A display fades in and out* | compliant; SC-26's opacity is the fader's resting alpha (`Castbar.lua:285-298`) |
| preview-mode, *Where the strip sits* (sim strip on the HUD display, chrome band) | compliant; under SC-6 the strips are children of the display and take its strata (`modules/SimStrip.lua:98`) |
| preview-mode, *MUST NOT hand an invented game-content id to the client* | compliant: no new id; the `item` scenario still names the player's own item |
| preview-mode, *The in-game simulator*: Compat routing, `Unwrapped()`, refusals, nothing sent or saved, clean stop, step panel on every start, three surfaces, the checkbox | compliant, unchanged since 2026-12-16. The hold's `C_Timer.After` (`Castbar.lua:770`) is a timer inside a session that is not `sim:After`; the stop stays clean because the re-sync's `Stop` drops its token (`:776`), so it is not a finding, but the claim has no case (TS-3) |
| preview-mode, *Sample characters* rules 1 to 6 | compliant, unchanged (`tests/test_sample_names.lua`) |
| preview-mode, *Kept current at every release* | **Coverage:** two new event-driven gaps (TS-1, TS-2). The SC-9 hold and the SC-31 count are configurable looks for a display state drawn only by a scenario, so their rows **SHOULD** name it (TS-5). **Currency:** unchanged, current. **Fidelity:** current: every SC path is read by its renderer; the pacing row's path did not move with its tab; SREV-1 supersedes SIM-15's tab name |
| options-ui-§15 (the *Sim mode* checkbox) | compliant, unchanged |
| slash-commands (the `sim` verb, the refusals) | compliant, unchanged |
| localization (new labels through `L`, names never) | no new label yet; TS-1's narration lines go through `L` |
| savedvariables (session-only stores) | compliant: the world's item stack lives in the session world |
| testing, *a test that cannot fail* | TS-1 to TS-4 each name their `-- red under:` |
