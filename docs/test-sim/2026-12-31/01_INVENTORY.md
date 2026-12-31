# Test and sim mode re-look: inventory (2026-12-31)

`/dev-copilot:wow-test-sim-mode-data release` (dev-copilot 3.1.1), run as the `sim` step of the
pre-release chain, from `16edfb4` at version 2.2.0. The 2026-12-30 bundle (`b890203`) is one day old,
but `core/`, `modules/`, `settings/`, `defaults/`, `locales/` and the TOC have changed since it.

## What changed since `b890203`

| Change | Commit | What it does on a display | What it asks of the data or the scenarios |
|---|---|---|---|
| LibKa0s v1.151.0, Label text is a save box | `62e6fa5` | nothing; settings page only | nothing. `Sim`, `SimTimeline`, `SimPanel`, `SimPanelRender` are byte-identical |
| The cast bar's hold runs on a cancelable timer | `39cbd1c` | nothing on screen | the three hold cases read `holdTimer`; `/kcd disable` during a hold has its own case |
| Auto cast frequency steps by 0.025 | `be57114` | the glow can sit at its 0.125 default after a drag | nothing: drawn on the player's own icons as before |
| Reworded cast bar and label rows | `627af1d`, `ed6a2f9` | nothing | SIM-33 already names the new hold label |
| Retail default lists: Supernova, Gouge and Thunderstorm in; Repentance, Discipline's Silence, Psychic Horror and Arcane Pulse out | `0de3115` | the icons a new profile or a reset list draws, in the unlock preview and in a session | which spells a session resolves as "your kick" and "your CC" (1.2) |
| DC-1 to DC-11, console lines | `fd1f66c` | nothing; the dropped-icon count is a log and report value | the handlers a session drives now also decide what to log (1.2) |

`modules/Sim*.lua` and `core/SimSetup.lua` are unchanged.

## Inputs

- **Standard:** v2.153.1, the sibling `../WowAddonStandards` checkout, clean, HEAD equal to its remote
  `master` (`2a41941`). `preview-mode` has not changed since the 2026-12-30 re-look.
- **Sim document:** `../LibKa0s/docs/api/Sim/version-9.3.14.9-docs.md`; the vendored minors still match.
- **Clients:** `retail+forever`, TOC `## Interface: 120107, 16001`.
- **Rulings:** `SIM:2026-12-16:U-1` and `SIM:2026-12-16:U-2` were answered yes and applied before this
  run. Nothing waits for this step.

## 1.1 What the addon draws

No new surface, display mode or rendering option. The lists in the 2026-12-09 to 2026-12-30
inventories hold.

## 1.2 Test and sim data

Groups A to H are as the 2026-12-30 inventory left them after its fixes: no test mode (unlocking is the
preview), six scenarios on both clients, the library's sample people, and smoke rows SIM-1 to SIM-35.

**The scenarios against today's lists.** A scratch copy of the tree, outside the repo, played all six
scenarios step by step on each of the 40 Retail default lists, with every spell known, a Healthstone
added for `item`, and logging on so the new console lines ran too. All 240 sessions reached their last
step, no step failed, and every list resolved both a kick and a crowd control.

- Fire and Frost Mage, the three rogue specs and Enhancement Shaman gained an entry at the end of their
  list, so their session kick and crowd control are unchanged.
- Discipline has no interrupt. Its session uses its first entry, Mind Control, as "your kick" and
  Psychic Scream as "your CC". That is the design's fallback for a list with no interrupt, and
  `tests/test_sim_session.lua` holds it.

The WoW Forever lists did not change; `tests/test_sim_clients.lua` plays its scenarios for a Mage and a
Warrior.

## 1.4 Client split and currency

No scenario id changed. The seeds step of this chain found both DB2 extracts still current (Retail
12.1.7.71586, WoW Forever 1.60.1.71619), so the 2026-12-30 id check stands. KickCD names no season
content.

## 1.5 Secret values and combat

The one combat path that changed how it handles a secret is the cooldowns dump (DC-1), and its case
uses the kit's `T.secret`. The visibility line reads the interruptible flag through the resolver the
glow gate already used, which tests for a secret before it compares.

## 1.7 Baseline

| Gate | Result |
|---|---|
| `ka0s-bounded luacheck .` | 0 warnings / 0 errors in 194 files |
| `lua tests/run.lua --jobs 4` (Retail) | 2224 passed, 0 failed, 1 skipped (2225) |
| `KA0S_KIT_CLIENT=forever lua tests/run.lua --jobs 4` | 2214 passed, 0 failed, 11 skipped (2225) |
