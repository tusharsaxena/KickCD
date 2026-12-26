# Test and sim mode re-look: inventory (2026-12-26)

Phase 1 of `/dev-copilot:wow-test-sim-mode-data` (dev-copilot 2.37.0) on KickCD, branch
`feat/2026-12-26-release`, from `d51f73d`. Read-only on addon code. Files 01 to 03 freeze at approval;
a `04_PLAN.md` ledger is the only thing that moves after.

**Why now.** The owner, 2026-12-26: "regenerate test/sim mode data for all addons in the roster",
ahead of a release of every addon. The last deep re-look is `docs/test-sim/2026-12-16/` (TS2,
executed, ledger closed at `2.1.0`); the last release answer is
`docs/automated-tests/20261217-224055/ANALYSIS.md`.

**Focus area: what changed since `2.1.0-release` (2026-12-17).** From `git log 6fa1cd7..HEAD` over
`core/ modules/ settings/ ui/` (71 commits):

| Change | Commits | Player-visible on a display | Earlier re-look |
|---|---|---|---|
| **Settings coverage 2026-12-24, icons:** SC-4 *Show cooldown swipe*, SC-27 *Dim text with the icon*, SC-1 cooldown text X/Y offset, SC-31 *Show item count*, SC-7 *Charges anchor point*, SC-2 the charges font block | `1d03e7d`, `8be2b11` | yes | **none** |
| **Settings coverage, cast bar and position:** SC-3 *Cast time format*, SC-9 *Hold after a cast ends* (0 to 3 s), SC-26 cast bar scale and opacity, SC-5 typed X/Y for the grid and the free bar | `d09c85e`, `8be2b11` (PBR-KC-1: a held bar ignores the second end event of the client's pair), `41b0ac5` | yes | **none** |
| **Settings coverage, Advanced and per-unit visibility:** SC-6 *Frame strata* for every HUD display; SC-8 *Unit visibility* (`units.<u>.visibility`, default *Same as General visibility*) read by the grid's gate, the cast bar's gate and mask, and `Fade.Masked(unit)` | `85926ce` | yes | **none** |
| **Settings review 2026-12-25:** the one-row Simulator tab folded into General > Advanced > Simulator; dependent rows grayed; labels and tooltips | `5e7db65`, `2c8abcb`, `242cf98`, `d51f73d` | the panel only | n/a (fidelity check: the pacing row's path `sim.stepDelay` did not move) |
| **Perf/loads (PL-R), IR-R, re-vendors v1.137.0 to v1.142.0:** Spells page caching and pooled reorder list, icon art cropped 0.08 through the library, idle-time picker and font preload | `8274556`..`dff6f4a`, `d980a5a`, `e25effc`, `1ccefcd`, ... | the settings page and the icon crop | n/a (no render path the preview or a scenario feeds changed shape; the crop is a texcoord the unlock preview and every scenario draw through the same `Icon` builder) |
| **Window titles (WT-KC):** the drag strips read "KickCD — Target" / "— Focus"; the debug console and perf panel titles | `504380a`, `eb5680e` | the drag strip label | the unlock preview draws it (U) |

The command's rule holds: a focus narrows the matrix, never the inventory or the standards check.
Where nothing changed since 2026-12-16 the inventory says so and cites that bundle.

**Inputs**
- **Standard:** v2.142.0 (2026-12-26). Read from the sibling `../WowAddonStandards` checkout, clean,
  HEAD `10ff37b` = `git ls-remote origin master`: `STANDARDS.md`, then `preview-mode` and its
  neighbors through the Sections list. preview-mode is unchanged in what it asks of KickCD since
  v2.134.0 (the 2026-12-16 bundle): the exception, *Placement outranks a visibility rule out of
  combat*, the fade, *Kept current at every release*.
- **Sim document:** `LibKa0s-Sim-1.0` at the vendored tag v1.142.0 (root `CLAUDE.md:44`). The Sim
  files have not changed since v1.135.0 (`git -C ../LibKa0s log v1.135.0..v1.142.0 -- LibKa0s/Sim*.lua`
  is empty), the vendored minors are `Sim.lua` 9, `SimPanel.lua` 13, `SimPanelRender.lua` 8, and the
  document is `docs/api/Sim/version-9.3.13.8-docs.md`, as on 2026-12-16. Host contract H1 to H10, the
  descriptor table and *Sample characters* unchanged.
- **Clients:** `retail+forever` (`roster_clients.py KickCD`; TOC `## Interface: 120107, 16001`,
  unchanged since 2026-12-16).
- **Ratified deviations:** `docs/ARCHITECTURE.md` → `## Documented deviations` has no row about the
  preview, the simulator or the sample data.
- **Earlier re-looks:** 2026-12-09, 2026-12-14 and 2026-12-16, all executed. 2026-12-16 deferred D-1
  to D-4 (older features) and left U-1 and U-2 to file upstream; neither is filed (`gh issue list -R
  tusharsaxena/LibKa0s` finds neither), and the Sim files are unchanged, so both carry forward.

KickCD still takes **the preview-mode exception**: unlocking is its preview, *Lock frame* is the
switch, no test mode, no `test` verb. Its simulator is on `LibKa0s-Sim-1.0` and refuses while the
grids are unlocked (README.md:81).

## 1.1 What the addon draws (focus rows: the new settings)

The whole addon's row list is `docs/test-sim/2026-12-09/01_INVENTORY.md` §1.1 plus the 2026-12-14
(items, KC-35) and 2026-12-16 (the fade) rows. The new settings add these rendering options and
states:

### The icon grid

| Row | Path | Draws differently | Render path |
|---|---|---|---|
| SC-4 *Show cooldown swipe* | `units.<u>.showCooldownSwipe` | swipe on / off on cooldown and recharge | `modules/IconGrid_Render.lua`, the cooldown arm |
| SC-27 *Dim text with the icon* | `units.<u>.dimTextWithIcon` | on: the countdown and badge dim with the icon; off: only the art and border | `modules/IconGrid_Ticker.lua` (`writeDim`, `dimArt`) |
| SC-1 cooldown text X/Y offset | `units.<u>.cooldownTextOffsetX/Y` | -32..32 px, re-anchored when moved | `modules/IconGrid_Render.lua` |
| SC-7 *Charges anchor point* | `units.<u>.chargesAnchor` | nine points, offsets measured from it | the badge anchor |
| SC-2 charges font block | `units.<u>.chargesFont`, `chargesSize`, `chargesFlags`, `chargesColor` (each with its *Use the skin's* box) | face, size, flags, color | the badge FontString |
| SC-31 *Show item count* | `units.<u>.showItemCount` | an item's carried count in the badge slot (`modules/IconGrid_Render.lua:854`); a secret count reads as none (`core/Items.lua:83`, `OwnedCount`) | `renderChargesBadge` |
| SC-5 grid X/Y (px) | the anchor's `x`/`y` a drag writes (`icons`) | the grid's position, alwaysPerUnit | the anchor a drag writes |

### The cast bar

| Row | Path | Draws differently | Render path |
|---|---|---|---|
| SC-3 *Cast time format* | `units.<u>.castbar.timeFormat` | `2.1 / 3.0` or `2.1` | the OnUpdate (`modules/Castbar.lua:572`) and the preview's placeholder text (`:817`) |
| SC-9 *Hold after a cast ends* | `units.<u>.castbar.holdAfterEnd` | 0 (hide at once) .. 3 s: the bar stays frozen where the cast ended; a new cast or any other Stop drops it; a held bar ignores the second event of the client's end pair (PBR-KC-1) | `Castbar:EndCast` (`modules/Castbar.lua:759-774`), a `C_Timer.After` keyed by `inst.holdToken`; skipped while unlocked or stood down |
| SC-26 cast bar scale and opacity | `units.<u>.castbar.scale`, `.alpha` | 0.5..2, 0..100%; the opacity is the fader's resting alpha and the mask's true arm (`:285-298`) | `Castbar:Reskin` (`kcdAlpha`) |
| SC-5 free bar X/Y (px) | the anchor's `x`/`y` a drag writes (`castbar`) | shown only while *Free* | the anchor a drag writes |

### Every HUD display

| Row | Path | Draws differently | Render path |
|---|---|---|---|
| SC-6 *Frame strata* | `general.strata` | Background..High, default Medium; the grid, the cast bar and their children (labels, drag strips, sim strips parented to them) | `NS.Util.HudStrata` (`core/Util.lua:33`), `modules/IconGrid.lua:559`, `modules/Castbar_Frame.lua:189` |
| SC-8 *Unit visibility* | `units.<u>.visibility` | per unit: *Same as General* (default), Always, In combat, Target casting, Target casting an interruptible spell | `NS.Units.VisibilityMode(unit)` (`core/Units.lua:33`), read by `modules/IconGrid_Visibility.lua:38`, `modules/Castbar.lua:259`, `:290`, `core/FadeSetup.lua:133` |

### States the focus adds

- **Unlocked:** every gate answers true before the unit's mode is read (`IconGrid_Visibility.lua:70`,
  `Castbar.lua:258`), so placement outranks a unit's own visibility as it does General's (preview-mode,
  *Placement outranks a visibility rule out of combat*). The hold is skipped (`Castbar.lua:763`).
- **The item badge:** absent (off, the default), a count, zero (not carried), a secret count (none).
- **The hold:** at 0, mid-hold, cancelled by a new cast, cancelled by a target change or stop, the
  second event of the client's pair ignored.
- **Per unit:** Target and Focus on different modes; a linked Focus keeps its own mode; the masked
  mode on one unit only.

### Event-driven features of the focus, in the player's words

- An interrupted, failed or finished cast leaves the bar frozen for the hold, then it goes
  (`UNIT_SPELLCAST_INTERRUPTED` / `_FAILED` / `_STOP` / `_CHANNEL_STOP`).
- A new cast during the hold replaces the frozen bar at once (`UNIT_SPELLCAST_START`).
- Using, looting or losing an item moves its badge's count (`BAG_UPDATE_DELAYED`,
  `PLAYER_EQUIPMENT_CHANGED`).
- Combat starting or ending shows a unit whose own mode is *In combat* (`PLAYER_REGEN_*`).

## 1.2 Inventory of test and sim data

Both discovery greps were run over tracked files outside `libs/`, `tests/_kit/` and `docs/`. They
found the same files as on 2026-12-16: `core/SimSetup.lua`, `modules/Sim{,Drivers,Scenario,Strip,World}.lua`,
`tests/sim_support.lua`, `tests/test_sim_*.lua`, `tests/test_sample_names.lua`, the mocks, and the
showcase captures. **No sim file changed since `2.1.0`** apart from comments in `modules/Sim.lua`
(`d51f73d`: the pacing row's new location).

### A. Test mode

None (the preview-mode exception). Unchanged.

### B. The unlock preview

Unchanged in mechanism (`/kcd unlock`, the launcher's *Locked*, the skin picker's eye). For the focus:
the grid draws the player's **live** list and live state, so the swipe, dim, offsets, charges anchor
and font and the item count appear unlocked whenever a tracked spell is cooling or an item is carried;
the placeholder cast bar honors SC-3 (`0.0` or `0.0 / 0.0`, `modules/Castbar.lua:817`), SC-26 (its
`kcdAlpha`, `:833`) and SC-5. It cannot show the hold (skipped while unlocked) or a unit's own
visibility (overridden).

### C. The simulator

Unchanged since 2026-12-16 §C: the seam, the descriptor, the refusals, the three surfaces, the pin
(`close = "session"`), the stop's step (d) from TS-1, `SC.NAMES = { "pull", "boss", "miss", "leave",
"item" }` (`modules/SimScenario.lua:324`), all on both clients. What the focus rows meet in it:

| Scenario | Focus rows it draws, at the player's settings |
|---|---|
| `pull` | your kick's cooldown (swipe, dim, countdown offset); the cast bar's time format, scale and opacity; **each kick ends a cast with `UNIT_SPELLCAST_INTERRUPTED` alone** (`modules/SimDrivers.lua:316`), so a hold above 0 freezes the bar until the next step; target and focus on their own modes; a simulated combat edge |
| `boss` | the charges badge 2 → 1 → 0 (anchor point, font), the recharge swipe |
| `miss` | the masked fade, now per unit (`Fade.Masked("target")`) |
| `leave` | as `pull` |
| `item` | the item's cooldown; `ItemGone` / `ItemBack` fire `BAG_UPDATE_DELAYED`; **the world's `GetItemCount` answers `owned and 1 or 0`** (`modules/SimWorld.lua:421-426`) and `ItemUse` changes no count (`modules/SimDrivers.lua:460-480`), so with *Show item count* on the badge reads 1, then 0, then 1, and never a stack that a use takes down |

The pace row `sim.stepDelay` keeps its path; only its panel location moved (fidelity holds).

### D. One-shot previews and showcases

Unchanged: the skin picker's preview drives the unlock. No `debug hold`.

### E. Sample people

Unchanged since 2026-12-14 §E (the party from `Sim.Sample()`; `tests/test_sample_names.lua`,
`tests/test_sim_real_name.lua`). The focus adds no person.

### F. Suites (focus)

| Suite | What it pins | Red if the data stopped reaching the renderer? |
|---|---|---|
| `tests/test_settings_coverage.lua` | every SC row's default, bounds and draw: SC-31 a secret count reads as none (`:175`); SC-9 the default hides at once (`:286`), a hold keeps then hides, a new cast cancels (`:294`); SC-8 the default follows General (`:434`), a unit's own mode reaches its grid's gate, its bar and the mask alone (`:445`, locked) | yes, for each draw |
| `tests/test_cooldowns_refresh.lua` | PBR-KC-6: the count travels on the `SPELL_STATE` payload | yes |
| every `test_sim_*` suite | unchanged; **none sets `holdAfterEnd` or `showItemCount`** | no, for the focus |

**Gaps in the suites:**
- No case plays a scenario with a hold above 0, nor a session stop during a hold (the hold's
  `C_Timer.After` is not `sim:After`; the token dropped by the re-sync's `Stop` is what keeps the stop
  clean, `Castbar.lua:776`).
- No SC-8 case runs **unlocked**: the override of a unit's own mode is code (`:70`, `:258`) with no pin.
- SC-3's *Remaining* branch is fed plain durations only.

### G. Smoke rows (focus)

- **SCOV-1 to SCOV-15** (`docs/smoke-tests.md:2583-2597`), both clients, owner-reported pass
  2026-12-25. SCOV-1 runs `/kcd unlock` and `/kcd sim start pull` for the upgrade look. SCOV-6
  (item count) and SCOV-9 (hold) are live checks, not sim. **No SIM row sets the hold or the item
  count.**
- **SREV-1 to SREV-10**, owner-reported pass 2026-12-25. SREV-1 supersedes SIM-15's "Simulator tab"
  (`:2604`), so no smoke row is left driving a vanished tab.
- SIM-30 and SIM-31 (TS2), Results recorded by the owner's 2026-12-17 sign-off.

### H. Docs

- **README.md:79-81,** the *Simulator* paragraph: names the pacing row's new place (General >
  Advanced); says nothing of the hold or the item count in a session.
- The SC-9 and SC-31 tooltips (`locales/enUS.lua`) name no scenario.
- `docs/ARCHITECTURE.md` registers `docs/test-sim/` in the Documentation map.

## 1.4 The client split (focus)

| | Retail | WoW Forever |
|---|---|---|
| Every SC row | the same code path | the same code path |
| SC-31 count | secret in combat reads as none | plain |
| SC-3 durations | possibly secret, straight to `SetFormattedText` | plain |
| Scenarios | the five, both clients | the same |

**Currency.** No scenario and no sample id changed since 2026-12-16, and the TOC Interface numbers are
the same (`120107, 16001`), so its check stands: the enemy spells per client
(`modules/SimScenario.lua:140-150`), the kick and CC ids from the player's own list, the `item`
scenario naming no id. KickCD names no season content (no dungeons, levels or item levels).

## 1.5 Secret values and combat (focus)

| Path | Secret in Retail combat | Case with a secret |
|---|---|---|
| SC-31 badge count → `Items.OwnedCount` | the count | `test_settings_coverage.lua:175` (`T.secret(3)`) |
| SC-3 time text → `SetFormattedText` | remaining and total | none (plain durations; `test_castbar_frame.lua:285` covers the total form) |
| SC-8 → `Fade.Masked(unit)` → `SetAlphaFromBoolean` | `notInterruptible` | the fade's `Kit.secret` case (TS2 TS-3) runs the General path; the unit path shares the writer |
| SC-26 opacity as the mask's arm | `notInterruptible` | none with the opacity below 1 |

**The combat transition.** Unchanged. The hold runs in combat (a fight is where it matters); the
simulator refuses combat and stops on real combat, so a session shows the hold only on world
booleans.

## 1.7 Baseline

Through `~/.claude/dev-copilot/bin/ka0s-bounded`, output in the scratchpad:

| Gate | Result |
|---|---|
| `luacheck .` | 0 warnings / 0 errors in 193 files |
| `lua tests/run.lua` (Retail) | 2178 passed, 0 failed, 1 skipped (2179) |
| `KA0S_KIT_CLIENT=forever lua tests/run.lua` | 2168 passed, 0 failed, 11 skipped (2179) |

Green. Phase 2 does not wait on a red baseline.
