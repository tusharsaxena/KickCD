# Test and sim mode re-look: inventory (2026-12-31, third pass)

`/dev-copilot:wow-test-sim-mode-data release` (dev-copilot 3.2.0), run as the `sim` step of the
pre-release chain, from `35a566a` at version 2.2.0. The second bundle of the day (`727116f`) no longer
held because commits since touch `core/`, `modules/`, `settings/` and `locales/`.

This pass read every change since `727116f` against the earlier inventories. It did not redo the
unchanged parts.

## What changed since `727116f`

| Change | Commit | What it does on a display | What it asks of the data or the scenarios |
|---|---|---|---|
| Log text is built only while logging is on (`modules/IconGrid.lua`, `Cooldowns.lua`, `Sim.lua`) | `f7ae000` | nothing: the same icons are listed and the same spells watched | nothing: the three edits in `modules/Sim.lua` are debug arguments, and the log lines read as before |
| A refused `/kcd probe` writes one debug line (`modules/Probe.lua`) | `f7ae000` | nothing | nothing: the probe is not part of the simulator |
| The Ready glow tooltips name the trigger they need (`settings/Icons.lua`, `locales/enUS.lua`) | `782f612` | nothing: settings page only. No path, default, value or graying changed | nothing: no scenario step reads or sets a tooltip |
| A comment names `C_Timer.NewTimer` (`core/Util.lua`) | `949cf7c` | nothing | nothing |
| Docs, README, the owner's answers, the settings and debug bundles | the rest | nothing | nothing |

The other `modules/Sim*.lua` files, `core/SimSetup.lua`, `defaults/`, the TOC, `libs/` and `tests/_kit/`
are unchanged.

## Inputs

- **Standard:** v2.154.0, the sibling `../WowAddonStandards` checkout, clean, HEAD equal to its remote
  `master` (`e0d5927`): the same commit the second bundle was checked against.
- **Sim document:** `docs/api/Sim/version-9.3.14.9-docs.md` at LibKa0s v1.152.0, as in the second bundle.
- **Clients:** `retail+forever`, TOC `## Interface: 120107, 16001`.
- **Rulings:** none waits for this step. The second bundle noted an open debug question that would edit
  `modules/Sim.lua`; it was answered yes and is built (`f7ae000`).

## 1.1 What the addon draws

No new surface, state, display mode or rendering option. The lists in the 2026-12-09 to 2026-12-31
inventories hold.

## 1.2 Test and sim data

Groups A to H are as the second bundle records them: no test mode (unlocking is the preview), six
scenarios (`pull`, `boss`, `miss`, `leave`, `item`, `friend`), and every sample person from
`Sim.Sample()`. One change, in group F: `tests/test_sim_session.lua` has a new case that a refusal, a start
and a real-world stop make no text while logging is off, and still write their three lines while it is on.

## 1.4 Client split and currency

No id changed, and the seeds step of this chain found both lists current (Retail 12.1.7.71586, WoW Forever
1.60.1.71619). The earlier id checks stand.

## 1.5 Secret values and combat

No combat rendering path changed. A real combat start still ends a session; the new case above plays it.

## 1.7 Baseline

| Gate | Result |
|---|---|
| `ka0s-bounded luacheck .` | 0 warnings / 0 errors in 193 files |
| `lua tests/run.lua`, `--jobs 1` and `--jobs 4` (Retail) | 2223 passed, 0 failed, 1 skipped (2224) |
| `KA0S_KIT_CLIENT=forever lua tests/run.lua`, `--jobs 1` and `--jobs 4` | 2213 passed, 0 failed, 11 skipped (2224) |
| the seed contract's tests | 56 OK |

The five cases since the second bundle are one from `782f612` and four from `f7ae000`.
