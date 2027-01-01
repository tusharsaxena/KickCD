# Test and sim mode re-look: fix list (2026-12-30)

No P1. Five rows, all closable in the simulator's data, its suites, the smoke rows and the docs.
None changes what the addon draws live, what it stores or a setting.

## P2: player-visible gaps

| ID | Gap | Kind | Files | Test, red without the fix | Smoke | Clients |
|---|---|---|---|---|---|---|
| TS-1 | No scenario shows an empowered cast (D-1, first listed 2026-12-09 as TS-5) | step and world data | `modules/SimWorld.lua`, `modules/SimDrivers.lua` (`EmpowerStart`), `modules/SimScenario.lua` | `tests/test_sim_e2e.lua`: the `friend` case and the cast left alone; `tests/test_sim_drivers.lua`: a kick ends it with `_EMPOWER_STOP` | SIM-35 | Retail |
| TS-3 | Off cooldown but unusable is never drawn (D-3, 2026-12-09 TS-7) | step and world data | the same, `Usable`; `Kick` refuses with its own line | the `friend` case: not ready, not active, glow out, the refusal fires nothing; `tests/test_sim_clients.lua`: every known rank at once on WoW Forever | SIM-34 | both |

## P3: depth

| ID | Gap | Kind | Files | Test, red without the fix | Smoke | Clients |
|---|---|---|---|---|---|---|
| TS-2 | A friendly caster never appears in a session (D-2, 2026-12-09 TS-6) | scenario data | `modules/SimScenario.lua` (`ENEMIES.ally`), `modules/SimDrivers.lua` (`hostile` carried to the world) | the `friend` case: grid hidden and no bar while the healer casts | SIM-34 | both |
| TS-4 | Seven Retail combat cases trap secrets by hand (D-4, 2026-12-09 TS-9) | suite only | `tests/test_castbar_frame.lua`, `test_castbar_helpers.lua`, `test_icongrid_render.lua`, `test_cooldowns.lua`, `test_icongrid_glowgate.lua`, `test_state.lua`, `test_icongrid_buildlist.lua`, `tests/run.lua` | each keeps its assertion on `T.secret`; three gained one (below) | none | both kit profiles |
| TS-5 | No case that a session's step panel takes *Tool window scale* | suite only | `tests/test_sim_start_panel.lua` | a start at 1.5, a live change to 0.5, the grid's own scale untouched | FADE-11 has it | both |

**TS-4, assertions that could not fail before.** `TruncateName` was measured by `#`, which Lua 5.1
never traps on a table, so the case now asks that the secret guard was consulted. The texture case now
asserts the secret never reached `SetTexture`. The charge case now compares two different secrets,
because `==` on one object never calls its trap.

## Trade-offs

- **A new scenario, not new steps in the old ones.** `friend` leaves the step counts of the five signed-off
  scenarios as they were, so their smoke rows stand. SIM-4 alone lists the scenarios, so its pass goes.
- **One scenario for three rows.** All three are casts or moments your kick cannot answer.
- **The empowered cast is Retail's.** WoW Forever has no Evoker, so `friend` ends one act sooner there.
- **Plain values.** A session cannot show a secret, so R8 stays headless.

## Side findings (left alone)

- `tests/test_cooldowns_gates.lua` and `tests/test_icongrid_visibility.lua` hold hand-made traps too.
  They were not among D-4's seven, they fail when their guards go, and nothing depends on moving them.

## Upstream items (LibKa0s)

Reported only by the main session, never patched here. Both were first listed on 2026-12-16, are still
true at the vendored v1.150.0, and have no issue in the LibKa0s repo. Saved as questions.

| ID | Item |
|---|---|
| U-1 | The step panel's close mark tells the host the panel closed only when its fade-out ends, so the *Sim mode* box stays ticked during the fade. |
| U-2 | The Sim document 9.3.14.9 labels several older entries "What changed at version 9.3.13.7". Documentation only. |

## Deferred

None. D-1 to D-4 are closed by TS-1 to TS-4.
