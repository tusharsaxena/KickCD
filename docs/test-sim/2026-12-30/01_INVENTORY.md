# Test and sim mode re-look: inventory (2026-12-30)

`/dev-copilot:wow-test-sim-mode-data release` (dev-copilot 3.1.0), run as the `sim` step of the
pre-release chain, from `5bc518b` at version 2.2.0. Phase 1 wrote files 01 to 03 and Phase 2 followed
at once.

**What changed since the last re-look** (`docs/test-sim/2026-12-26/`, `71f8175`):

| Change | Player-visible on a display | Seen in a session |
|---|---|---|
| General > Window's fourth row, *Tool window scale* (`general.toolScale`, 0.5 to 2, default 1), which sizes the library's own windows, the **step panel** included | the step panel | yes, with no case until this run (TS-5) |
| LibKa0s v1.142.0 to v1.150.0 (Sim minors now `Sim` 9, `SimTimeline` 3, `SimPanel` 14, `SimPanelRender` 9) | the library's windows | the host contract asks nothing new of KickCD |
| Composed tooltips say the default | settings page only | n/a |
| Seed headers re-validated, no list changed | no | n/a |

No KickCD simulator file changed. This run therefore spends itself on the four rows every earlier
re-look deferred (D-1 to D-4), which `release` no longer allows to wait when the data can close them.

## Inputs

- **Standard:** v2.153.1, the sibling `../WowAddonStandards` checkout, clean, HEAD equal to its remote
  `master`. `preview-mode` has changed since v2.142.0 only in who runs this re-look.
- **Sim document:** `../LibKa0s/docs/api/Sim/version-9.3.14.9-docs.md`.
- **Clients:** `retail+forever`, TOC `## Interface: 120107, 16001`.
- **Ratified deviations:** none about the preview, the simulator or the sample data.
- **Rulings:** the attempt file holds no answer for this step.

KickCD takes **the preview-mode exception**: unlocking is its preview, so it has no test mode and no
`test` verb.

## 1.1 What the addon draws

The full lists are in the 2026-12-09, 2026-12-14, 2026-12-16 and 2026-12-26 inventories and still
hold. The rows this run is about:

| Row | Render path | Client |
|---|---|---|
| An Evoker's empowered cast on the cast bar | `UNIT_SPELLCAST_EMPOWER_*` routes (`core/Util.lua` `AddClientRoutes`) into `Castbar:OnChannelStart` | Retail |
| A friendly unit's cast, which the interruptible visibility mode and the bar ignore | `NS.State.IsHostileUnitCasting`, `modules/IconGrid_Visibility.lua`, `modules/Castbar.lua` | both |
| A spell off cooldown that cannot be used: not ready, no swipe, its ready glow out | `SPELL_UPDATE_USABLE` into `Cooldowns`, then `Icon:UpdateGlow` | both |
| The step panel at the player's *Tool window scale* | `core/FadeSetup.lua`, `W.RegisterFade` | both |

## 1.2 Test and sim data

- **A. Test mode:** none (the exception).
- **B. The unlock preview:** the player's live list on every grid and a placeholder cast bar. Unchanged.
- **C. The simulator, before this run:** five scenarios on both clients (`pull`, `boss`, `miss`, `leave`,
  `item`); fifteen core step kinds plus the item three. Every enemy was hostile, every spell off
  cooldown was usable, and no cast was empowered.
- **D. One-shot previews:** the skin picker's preview drives the unlock. Unchanged.
- **E. Sample people:** the party from `Sim.Sample()`; the fifth sample, the healer, had no part.
- **F. Suites:** `tests/test_sim_*.lua`, `tests/test_sample_names.lua`. Seven Retail combat cases outside
  them built secret values by hand.
- **G. Smoke rows:** SIM-1 to SIM-33, all with a recorded owner result. FADE-11 covers the step
  panel's scale by hand; FADE-13's Result is blank and not this step's.
- **H. Docs:** README *The simulator*, `docs/testing.md`, `docs/module-map.md`, `docs/ARCHITECTURE.md`,
  `docs/slash-dispatch.md` (no scenario list there), `docs/scope.md` (names no scenario list).

## 1.4 Client split and currency

Every id a scenario casts was checked against the frozen DB2 extracts of
`docs/seed-research/2026-12-30-retail/` (12.1.7.71586) and `docs/seed-research/2026-12-30-forever/`
(1.60.1.71619).

| Id | Retail | WoW Forever |
|---|---|---|
| Existing enemy casts and the party's kicks | present | present |
| Flash Heal 2061 (new: the healer's cast) | present | present |
| Eternity Surge 359073 (new: the empowered cast) | present | absent, and never named there |

KickCD names no season content.

## 1.5 Secret values and combat

A session refuses combat and draws plain values, so no scenario can show a secret. The headless cases
do that. Seven of them used hand-made trap tables, which miss what the kit's `T.secret` traps
(indexing, arithmetic, ordering) and answer `type()` as a table (TS-4).

## 1.7 Baseline

| Gate | Result |
|---|---|
| `ka0s-bounded luacheck .` | 0 warnings / 0 errors in 193 files |
| `lua tests/run.lua` (Retail) | 2190 passed, 0 failed, 1 skipped (2191) |
| `KA0S_KIT_CLIENT=forever lua tests/run.lua` | 2180 passed, 0 failed, 11 skipped (2191) |
