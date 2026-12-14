# Test and sim mode re-look: fix list (2026-12-14)

Phase 2a. Files 01 to 03 freeze at approval. The approval is recorded below, and Phase 2b writes
`04_PLAN.md`.

**Coverage now.** The focus has 17 rows (`02_COVERAGE.md`):

- **The label fix (KC-35)** is seen in full through the unlock preview at the player's own settings,
  as the preview-mode exception intends. It lacks a large-size case for the sim strip, and an in-game
  step for sideways growth.
- **Item tracking (KC-5)** is player-visible only as `U(real)`: the player has to own the item, list
  it and use it for real. No scenario steps an item. The world answers no item read, so a listed item
  rides through a session at its live state. Possession on equip and the item tooltip have no case.

Retail: 13 seen through `U` / `S` (7 of them `U(real)` only), 2 headless or smoke only, 2 n/a.
WoW Forever: 13 (7), 1, 3. There are no P1 rows: nothing on a preview or sim surface is wrong or
unsafe, no id is invented, and every scenario still plays to its end on both clients.

## Owner approval

**The owner's instruction, in the run's conversation (2026-12-14):** "add test mode/sim mode data for
all the new features you added - e.g. in AbsorbTracker, add sim mode data for the new heal absorbs".

The run lead applies it to this list as follows:

- **APPROVED:** every P1 row (there are none), and every P2 or P3 row that closes a gap on one of the
  focus features (KC-5 items, KC-35 label growth). Each kind counts: test or sim data, a state word,
  a scenario or step, a characterization case, a smoke row or a doc line.
- **DEFERRED:** rows about older features, for the owner to choose later.

The open decisions the command would otherwise ask through AskUserQuestion were made by Claude. They
are listed under *Claude's calls* below.

| ID | Priority | Status |
|---|---|---|
| TS-1 | P2 | **APPROVED** (KC-5) |
| TS-2 | P2 | **APPROVED** (KC-5) |
| TS-3 | P2 | **APPROVED** (KC-5) |
| TS-4 | P3 | **APPROVED** (KC-5) |
| TS-5 | P3 | **APPROVED** (KC-5) |
| TS-6 | P3 | **APPROVED** (KC-35) |
| TS-7 | P3 | **APPROVED** (KC-5, KC-35) |
| TS-8 | P3 | **APPROVED** (KC-35) |
| D-1 to D-4 | P2 / P3 | **DEFERRED** (older features; carried from 2026-12-09) |

## P1: wrong or unsafe

None.

## P2: player-visible gaps

| ID | Gap and evidence | Cells | Kind | Files | Characterization test (red without the fix) | Smoke | Clients |
|---|---|---|---|---|---|---|---|
| TS-1 | **No scenario shows an item's cooldown.** The world provides no item key (`modules/SimWorld.lua:365-368`), so item reads in a session are live (the Sim document's *wrap rule*). No driver fires `BAG_UPDATE_COOLDOWN`. A player can see KC-5's cooldown only by using a real item. | IT1, IT2, IT3, IT7 (the hover in a locked session), IT8 | **data** (world providers) + **scenario** `item` + **step** `ItemUse`, `Expire` extended to `spell = "item"` | `modules/SimWorld.lua` (an `items` table: every enabled listed item carried, ready; `W.UseItem`, `W.ClearItemCooldown`; providers `GetItemCooldown`, `GetItemCount`, `IsEquippedItem` answering listed items and passing the rest to the fallback; `W.PROVIDED` 11 → 14), `modules/Sim.lua` (`Host.ResolveItem`: "your item" is the first enabled item row, set in `Prepare`), `modules/SimDrivers.lua` (`ItemUse`; `Expire` resolving `"item"`), `modules/SimScenario.lua` (`TIMELINES.item`, `SC.NAMES`, `SC.LABELS`), `locales/enUS.lua` | `tests/test_sim_world.lua`: "a listed item reads carried and ready; UseItem puts it on a running cooldown; ClearItemCooldown makes it ready; an unlisted item falls through". `tests/test_sim_drivers.lua`: "ItemUse fires BAG_UPDATE_COOLDOWN and the item key reads active; Expire item clears it". `tests/test_sim_e2e.lua`: "`item` plays to its end on the real engine: the item icon is shown and ready after Prepare, cooling after ItemUse, ready after Expire". `tests/test_sim_clients.lua` (Forever): "`item` plays to its end on a Forever Mage and Warrior". `-- red under:` no item provider and no `ItemUse` driver. **Churn:** the scenario-name list in `test_sim_clients` ("all four stories"), `test_sim_session` and `test_sim_start_panel` (4 → 5 names); `W.PROVIDED`'s count where `test_sim_world` or `test_sim_seam` pins it. | new SIM-27 (both clients) | both |
| TS-2 | **No scenario shows an item leaving and returning.** No driver fires `BAG_UPDATE_DELAYED` or `PLAYER_EQUIPMENT_CHANGED`. Today the item signature (`_itemSig`, `modules/Cooldowns.lua:741-744`, `modules/IconGrid.lua:1041-1044`) never holds a simulated answer. Once TS-1 lands, it can. | IT4, IT5, IT6 | **step** `ItemGone` and `ItemBack` in `item`; an **OnStop** cleanup | `modules/SimWorld.lua` (`W.SetItemOwned`), `modules/SimDrivers.lua` (the two drivers: `PLAYER_EQUIPMENT_CHANGED` when "your item" was worn at Prepare, read live, otherwise `BAG_UPDATE_DELAYED`), `modules/SimScenario.lua`, `modules/Sim.lua` (an `OnStop` that clears both `_itemSig` and runs `OnItemsChanged` on the live seam), `locales/enUS.lua` | `tests/test_sim_drivers.lua`: "ItemGone hides the item icon through BAG_UPDATE_DELAYED; on a worn item it fires PLAYER_EQUIPMENT_CHANGED; ItemBack restores it, still cooling". `tests/test_sim_interference.lua` or `test_sim_session`: "after stop the item icon follows real possession: a not-carried item stays hidden even though the world said carried". `-- red under:` no `ItemGone` driver; no stop reset of `_itemSig`. | SIM-27 covers the steps; new SIM-28 checks the grid after stop | both |
| TS-3 | **`item` with no item on the list.** Without a prerequisite, the scenario would play with nothing to show. The Sim document's `refusal` row and H5 allow a per-scenario prerequisite. Separately, a list of items alone is refused today by the generic *tracks no spell* line (`modules/Sim.lua:174-183`), and no case pins it (IT10). | IT10 | **scenario** prerequisite in `refusal` (`opts.scenario == "item"`) | `modules/Sim.lua` (one `CHECKS` entry after `no spell`), `locales/enUS.lua` (one line) | `tests/test_sim_session.lua`: "`/kcd sim start item` with no enabled item row prints the line and starts nothing; `pull` still starts; a list of items alone is refused with the spell line". `-- red under:` no item check. | SIM-28's first step | both |

## P3: depth

| ID | Gap and evidence | Cells | Kind | Files | Characterization test | Smoke | Clients |
|---|---|---|---|---|---|---|---|
| TS-4 | **The item secret cases stub `Compat.IsSecret` by identity** (`tests/test_items.lua:98-114`). The ticker item path, `Items.Owned`'s count and `Items.Texture` have no secret case. | IT9 | **suite-only** | `tests/test_items.lua` | "with `Kit.secret` start, duration and count: `Items.Cooldown` reads not running, `Items.Owned` reads false, and the ticker's item path draws ready, all without raising". The boolean-order case (`:106`) stays as it is, because Lua 5.1 cannot trap a boolean test (the kit header). `-- red under:` an `Items.running` that compares before `IsSecret`. | none (SPELLS-29 is the in-game check) | Retail |
| TS-5 | **No case for `PLAYER_EQUIPMENT_CHANGED` or the item tooltip.** | IT6, IT7 | **suite-only** | `tests/test_items.lua` | "unequipping a listed worn trinket (IsEquippedItem false, count 0) hides its icon on PLAYER_EQUIPMENT_CHANGED; equipping it brings it back"; "hovering an item icon while locked calls SetItemByID with its id, and nothing while unlocked". `-- red under:` the event dropped from either module's event list; a `SetSpellByID` on an item key. | none (SPELLS-26, SPELLS-27) | both |
| TS-6 | **The sim strip is pinned clear of the label at the default size only** (`tests/test_sim_marker.lua:145`). KC-35 changed how a tall label extends. | LB5 | **suite-only** + **smoke** | `tests/test_sim_marker.lua`, `docs/smoke-tests.md` | "with a 200 px label font the grid's sim strip stacks clear of the label's top". `-- red under:` a FrameAbove that hands out the 1×1 holder rather than the FontString. | new SIM-29: run `boss` with the label at the slider's top size, and the cyan strip sits above the text, never over it | both |
| TS-7 | **Docs and hints for the new scenario.** preview-mode's *Kept current* says a row whose look only a scenario draws SHOULD name that scenario. | IT1-IT6 | **doc** | `README.md` (*Simulator* paragraph: five scenarios, `item`), `docs/scope.md`, `docs/slash-dispatch.md`, `docs/testing.md` (scenario table and suite rows), `docs/debug.md` if it lists scenarios, `settings/Spells_Header.lua` + `locales/enUS.lua` (the *Add type* tooltip adds "`/kcd sim start item` shows one in a made-up fight"), `docs/test-cases.md` and the README badge regenerated | `tests/test_settings_spells_editor.lua`: "the Add type tooltip names `/kcd sim start item`". `-- red under:` the old tooltip. | SPELLS-25's hover text is amended; its Result stays blank | both |
| TS-8 | **LABEL-18 has no step for LEFT, RIGHT or CENTER growth** (LB3). The case pins the anchor, not the growth direction. | LB3 | **smoke** | `docs/smoke-tests.md` (LABEL-18, Result still blank, so no sign-off is lost) | none: geometry already pinned by `test_unitlabel_apply.lua:391` | LABEL-18 amended: "Label anchor point `LEFT`, Attach `RIGHT` → the text grows to the right, away from the grid; `CENTER` → centered as before" | both |

## Claude's calls (the open decisions)

1. **A new scenario, `item`, not steps in an existing one.** A scenario of its own keeps the step
   counts of `pull`, `boss`, `miss` and `leave`, which `test_sim_e2e` and `test_sim_clients` pin,
   unchanged. It also gives the player one command for the feature. Its label is
   **`Your item beside your kick`**, and it is listed on both clients.
2. **The timeline** (11 steps on both clients):
   1. The pull starts.
   2. Target Shadowcaster.
   3. Shadowcaster starts a channel (`SC.ITEM_CAST`, 8 story seconds, so every item step lands while
      the grid is held open under every visibility mode).
   4. **You use %s** (`ItemUse`).
   5. **%s leaves your bags** (`ItemGone`; for a worn item, **You take off %s**).
   6. **%s is back, still cooling** (`ItemBack`).
   7. Kick.
   8. Shadowcaster casts again.
   9. **%s is ready again** (`Expire`, `spell = "item"`).
   10. Kick.
   11. The pull ends.

   `%s` is the item's client name (`Items.Name`), or *your item* while it is uncached. The item
   cooldown is 6 story seconds (`SC.ITEM_CD`), scaled by the pace.
3. **"Your item" is the first enabled item row on the active list.** The world answers every enabled
   listed item as carried and ready from Prepare on, the way every spell reads ready. So a player who
   lists an item they do not carry still sees it in the session. That matches *usable always answers
   usable* for spells.
4. **No sample item is injected when the list has none.** The grid draws the player's real list by
   design (2026-12-09 trade-offs, design D4). A session-only list entry would be the separate mock
   that preview-mode's same-render-path bullet steers away from, and it would sit beside a store the
   Spells page reads. TS-3 refuses instead, with the line **`Your list tracks no item: add one with
   /kcd spells add item:5512 (a Healthstone), then start again.`** It reaches no client read.
5. **No held state word.** The exception rules one out (anti-pattern #80), and the unlock preview
   already draws the label at its setting.
6. **The stop's cleanup (TS-2)** resets both modules' `_itemSig` and re-reads possession live. That
   way a session's "carried" answer never outlives the session, which is preview-mode's *exactly as it
   was at stop*.

## Trade-offs

- **One data set against many states.** A held state word is not allowed under the exception. The
  `item` scenario plays the item states in order, and a player can click any step to hold on it.
- **Overflow without noise.** No sample overflow is added. An item counts toward the overflow cap like
  a spell, and the player's real list decides the count (IT8 stays `U(real)`).
- **Determinism.** The timeline is a pure function of the client and the player's list. The world's
  item state is fixed at Prepare. There is no `math.random`.
- **A scenario against a suite case.** Item cooldown and possession are things a player wants to
  watch, so they get steps (TS-1, TS-2). Secrets, the equip event and the tooltip are edge paths, so
  they get cases (TS-4, TS-5).
- **Per-client scenarios.** `item` runs on both clients. It reads items only through `NS.Compat`,
  whose readers already split by client. `test_sim_clients` pins it to its end on WoW Forever.
- **Test churn.** These cases move with the change:
  - every case pinning the scenario-name list (4 → 5): `test_sim_clients`, `test_sim_session`,
    `test_sim_start_panel`, and the idle panel rows SIM-4 reads;
  - every case pinning `W.PROVIDED` (11 → 14 keys);
  - `docs/test-cases.md` and the README badge (regenerated).

  The existing four timelines keep their step counts.

## Side findings (left alone)

- None of the rows here is a render bug.
- One thing the TS-1 to TS-3 change must handle: a listed item's possession signature would otherwise
  carry a session's answer past the stop. TS-2 owns that.

## Upstream items (LibKa0s)

None. The Sim major already allows per-scenario prerequisites in `refusal`, and providers for any
wrapped key. The strip already docks on the block that `FrameAbove` measures.

## Deferred carry-overs (older features, for the owner to choose later)

| ID | From | Gap | Why deferred |
|---|---|---|---|
| D-1 | 2026-12-09 TS-5 | An enemy **empowered cast** has no step (Retail) | Enemy empowered casts are rare. The world has no empowered shape. CAST-14 covers the bar live. |
| D-2 | 2026-12-09 TS-6 | A **friendly caster** not opening the grid, in a session | Pinned headless and by SIM-2 in game. A step costs a label, churn and a smoke row. |
| D-3 | 2026-12-09 TS-7 | **Off cooldown but unusable** is never drawn (`IsSpellUsable` always answers usable) | It needs a world flag and a step, for a state the live client shows the moment it happens. |
| D-4 | 2026-12-09 TS-9 | Seven Retail combat-path cases trap secrets by hand, not with `Kit.secret` | A kit-adoption pass across the suites. TS-4 does the item cases only, because they are the focus. |

## Smoke rows this owes (Results blank)

- **New:** SIM-27, SIM-28 and SIM-29.
- **Amended:** SPELLS-25 (its hover text) and LABEL-18 (sideways growth). Both Results are already
  blank.

Owed sign-off on the focus, untouched by this command: LABEL-18 and SPELLS-25 to SPELLS-29.
