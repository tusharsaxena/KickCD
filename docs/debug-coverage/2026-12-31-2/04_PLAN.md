Status: closed

# Debug coverage 2026-12-31, second pass: plan

## Rulings

The owner answered every question on 2026-12-31, in `docs/pre-release-checklist/attempt.json` under the step `debug`:
yes, as recommended.

| Row | Id | Recommendation | Ruling | Date |
|---|---|---|---|---|
| DC-1 | `DEBUG:unsafe:modules/IconGrid.lua:BuildActiveList` | yes | yes, as recommended | 2026-12-31 |
| DC-2 | `DEBUG:unsafe:modules/Cooldowns.lua:Rebuild` | yes | yes, as recommended | 2026-12-31 |
| DC-3 | `DEBUG:unsafe:modules/Sim.lua:Refusal` | yes | yes, as recommended | 2026-12-31 |
| DC-4 | `DEBUG:missing:modules/Probe.lua:OnVerb` | yes | yes, as recommended | 2026-12-31 |

## Ledger

One commit, because the rows share the test inventory and the test badge.

| Row | Id | Ruling | Test | Smoke row | Commit |
|---|---|---|---|---|---|
| DC-1 | `DEBUG:unsafe:modules/IconGrid.lua:BuildActiveList` | yes | `tests/test_flow_traces.lua` | none; the test reads the line | `f7ae000f` |
| DC-2 | `DEBUG:unsafe:modules/Cooldowns.lua:Rebuild` | yes | `tests/test_cooldowns.lua` | none; the test reads the line | `f7ae000f` |
| DC-3 | `DEBUG:unsafe:modules/Sim.lua:Refusal` | yes | `tests/test_sim_session.lua` | none; the test reads the line | `f7ae000f` |
| DC-4 | `DEBUG:missing:modules/Probe.lua:OnVerb` | yes | `tests/test_probe.lua` | none; the test reads the line | `f7ae000f` |

DC-4 covers the three places its row cites: a refused start, a refused stop and an unknown word.

## Counts

The same script, in `docs/debug-coverage/2026-12-31-3/02_COVERAGE.md`. The four rows change no line of a normal session.

| | Before | After |
|---|---|---|
| Lines in a normal session (Retail / WoW Forever) | 102 / 102 | 102 / 102 |
| Lines in a steady state of 100 passes | 0 / 0 | 0 / 0 |
| Lines in the diagnostics report, running | 91 / 88 | 91 / 88 |
| Text calls and ids collected for unwritten lines, logging off, 100 spellbook events (Retail) | 400 and 600 | 0 and 0 |
