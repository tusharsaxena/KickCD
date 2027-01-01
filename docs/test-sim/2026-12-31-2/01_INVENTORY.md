# Test and sim mode re-look: inventory (2026-12-31, second pass)

`/dev-copilot:wow-test-sim-mode-data release` (dev-copilot 3.2.0), run as the `sim` step of the
pre-release chain, from `4a4e2b6` at version 2.2.0. The first bundle of the day (`8aa1a6c`) no longer
held because one commit since touches `modules/`.

## What changed since `8aa1a6c`

| Change | Commit | What it does on a display | What it asks of the data or the scenarios |
|---|---|---|---|
| The unused export `IconGrid.PlaceIconTip` is gone | `7f4a3ef` | nothing: the local function behind it still places the icon tooltip | nothing: no simulator file, suite or data set named it |
| LibKa0s v1.152.0; the Label text box is AceGUI's plain box again | `ecdad44` | nothing: settings page only | nothing: `Sim`, `SimTimeline`, `SimPanel` and `SimPanelRender` are unchanged, and their content matches the tag's |
| Quirks stamps, the audit, the settings and debug bundles, README and docs syncs | the rest | nothing | nothing |

`modules/Sim*.lua`, `core/SimSetup.lua`, `defaults/`, `locales/` and the TOC are unchanged.

## Inputs

- **Standard:** v2.154.0, the sibling `../WowAddonStandards` checkout, clean, HEAD equal to its remote
  `master` (`e0d5927`). `preview-mode` is unchanged since v2.153.1. The new save-box rule
  (standalone-windows, *Typed text is saved on Enter or Save*) covers stored text boxes in an addon's own
  window; no preview or simulator surface of KickCD has one.
- **Sim document:** `docs/api/Sim/version-9.3.14.9-docs.md` at LibKa0s v1.152.0; the vendored minors match.
- **Clients:** `retail+forever`, TOC `## Interface: 120107, 16001`.
- **Rulings:** none waits for this step. The four debug questions of this chain are open; one of them
  (`DEBUG:unsafe:modules/Sim.lua:Refusal`) would edit `modules/Sim.lua`, for debug lines only.

## 1.1 What the addon draws

No new surface, state, display mode or rendering option. The settings step of this chain found all 391
schema rows identical to its last inventory on both clients. The lists in the 2026-12-09 to 2026-12-31
inventories hold.

## 1.2 Test and sim data

Groups A to H are as the first bundle of the day found them:

- **A, B.** No test mode: unlocking is the preview (the preview-mode exception).
- **C.** Six scenarios, `pull`, `boss`, `miss`, `leave`, `item` and `friend`, listed on both clients, with
  their per-client steps (`modules/SimScenario.lua`).
- **D.** The skin picker's preview, unchanged.
- **E.** Every sample person comes from `Sim.Sample()`. No name literal in shipped code.
- **F.** `tests/test_sim_*.lua` and `tests/test_sample_names.lua`; `tests/test_sim_e2e.lua` plays every
  scenario to its last step.
- **G.** SIM-1 to SIM-35. SIM-4, SIM-34 and SIM-35 have blank Results.
- **H.** README *The simulator*, `docs/testing.md`, `docs/ARCHITECTURE.md`, `docs/slash-dispatch.md`,
  `docs/scope.md`. README and SIM-4 agree with the code on six scenarios.

## 1.4 Client split and currency

No id changed. The seeds step of this chain found both lists current (Retail 12.1.7.71586, WoW Forever
1.60.1.71619), so the 2026-12-30 id check stands, and so does the first bundle's play of all six
scenarios over the 40 Retail default lists. KickCD names no season content.

## 1.5 Secret values and combat

No combat path changed.

## 1.7 Baseline

| Gate | Result |
|---|---|
| `ka0s-bounded luacheck .` | 0 warnings / 0 errors in 193 files |
| `lua tests/run.lua`, `--jobs 1` and `--jobs 4` (Retail) | 2218 passed, 0 failed, 1 skipped (2219) |
| `KA0S_KIT_CLIENT=forever lua tests/run.lua`, `--jobs 1` and `--jobs 4` | 2208 passed, 0 failed, 11 skipped (2219) |
| the seed contract's tests | 56 OK |

The first bundle counted 2225 cases; `ecdad44` has since removed the save-box suite.
