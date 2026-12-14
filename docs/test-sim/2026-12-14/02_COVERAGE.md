# Test and sim mode re-look: coverage and standards check (2026-12-14)

The matrix for the focus area: KC-5 (the player's own items beside the spells) and KC-35 (a large
Text Label font grows upward). The rest of the addon's matrix is
`docs/test-sim/2026-12-09/02_COVERAGE.md`. Nothing outside the focus changed shape since then apart
from that bundle's own fixes.

The marks follow the command:

| Mark | Meaning |
|---|---|
| `T` | test mode (none in KickCD) |
| `U` | the unlock preview |
| `U(real)` | the unlock preview, but only when the player's own live state happens to hold the row |
| `S:<scenario>#<step>` | a scenario step |
| `S:any` | every scenario |
| `K:<file>:<line>` | a headless case only |
| `M:<ID>` | a smoke row |
| `—` | not covered |
| `n/a` | does not apply |

Columns: **U** the unlock preview, **S** the four scenarios (`pull`, `boss`, `miss`, `leave`), **K** the
suites, **M** smoke. Retail and WoW Forever are the same unless a cell says otherwise.

## Items beside the spells (KC-5)

| # | Row | U | S | K | M |
|---|---|---|---|---|---|
| IT1 | A listed item, carried or worn, draws its icon, ready | U(real): only with an item on the list and in the bags | — (no world answer; the item rides along live) | `K:test_items.lua:195` | `M:SPELLS-26` |
| IT2 | The item cooling: swipe, countdown, cooldown tint and alpha | U(real): only just after a real use | — | `K:test_items.lua:86`, `:165` | `M:SPELLS-26` |
| IT3 | The item's cooldown ends and the icon reads ready (`BAG_UPDATE_COOLDOWN`, ticker) | U(real): waiting out a real cooldown | — | `K:test_items.lua:86` (the read only, not the transition) | `M:SPELLS-26` |
| IT4 | Not carried and not worn: the icon is hidden | U(real): by using the last one | — | `K:test_items.lua:195` | `M:SPELLS-27` |
| IT5 | The item comes back to the bags: the icon returns, no `/reload` (`BAG_UPDATE_DELAYED`) | U(real) | — | `K:test_items.lua:212`, `:233` | `M:SPELLS-27` |
| IT6 | A listed trinket unequipped and re-equipped (`PLAYER_EQUIPMENT_CHANGED`) | U(real) | — | — | `M:SPELLS-27` |
| IT7 | Hovering an item icon shows the item's tooltip (locked only) | n/a: the tooltip shows only while locked | — | — | `M:SPELLS-26` |
| IT8 | A mixed list: an item as primary or secondary, counted toward overflow | U(real) | — | `K:test_items.lua:180` | — |
| IT9 | Retail combat: the item read guarded against a secret | n/a: unlock carries no combat state | n/a: a session refuses combat | `K:test_items.lua:98`, `:106` (identity stub, not `Kit.secret`) | `M:SPELLS-29` |
| IT10 | A list of items alone meets the simulator: refused with *tracks no spell* | n/a | the refusal, by code (`Sim.lua:89-93`, `:174-183`) | — | — |
| IT11 | Spells page: *Add type*, item rows, the carried mark, an uncached name | n/a: the settings canvas is not a display | n/a | `K:test_items.lua:302`, `:334`, `:353`; `test_settings_spells_editor` | `M:SPELLS-25` |
| IT12 | `/kcd spells … item:<id>`, list and diagnostics rows | n/a: chat | n/a | `K:test_items.lua:281`, `:295` | `M:SPELLS-28` |

IT9 is Retail only; on WoW Forever it is `n/a` (no secrets).

## The Text Label's growth (KC-35)

| # | Row | U | S | K | M |
|---|---|---|---|---|---|
| LB1 | A large font with the default BOTTOM-on-TOP anchor grows up, its bottom 12 px over the grid | U (at the size set) | S:any (at the size set) | `K:test_unitlabel_apply.lua:379` | `M:LABEL-18` |
| LB2 | A TOP label grows down, away from the grid | U | S:any | `K:test_unitlabel_apply.lua:391` | `M:LABEL-18` |
| LB3 | A LEFT or RIGHT label grows sideways; CENTER stays centered | U | S:any | `K:test_unitlabel_apply.lua:391` (the anchor, not the growth) | — |
| LB4 | The drag strip clears a large label | U | n/a: no drag strip in a session | `K:test_icongrid_handle` (default size only) | `M:LABEL-18` |
| LB5 | The cyan sim strip clears a large label | n/a | S:any (at the size set) | `K:test_sim_marker.lua:145` (default size only) | — |

## Totals

| | Rows | Seen through `U` / `S` | of which `U(real)` only | Headless or smoke only | Not covered anywhere | n/a |
|---|---|---|---|---|---|---|
| Retail | 17 | 13 (IT1-IT6, IT8, IT10, LB1-LB5) | 7 (IT1-IT6, IT8) | 2 (IT7 smoke only, IT9) | 0 | 2 (IT11, IT12) |
| WoW Forever | 17 | 13 | 7 | 1 (IT7) | 0 | 3 (IT9, IT11, IT12) |

IT10 is counted as seen because its refusal line is player-visible, though no case pins it. A
`U(real)` row is one the player sees only when their own live state already holds it: the item has
to be on the list, in the bags, and just used or just gone.

**Reading it.** Every row of the label fix is seen through the unlock preview at the player's own
settings, which is the exception's design: the label holds settings, not data. Two of its rows lack a
case or a smoke step at a large size: LB3's sideways growth, and LB5's sim strip.

Item tracking is the opposite. A player can see an item row only by owning the item and using it for
real. Nothing the addon offers shows an item cooling, coming back, leaving the grid or returning on
demand. That is the "add sim mode data for the new feature" gap the owner named.

## Event-driven features of the focus with no scenario step

| Feature | Step that would exercise it, or why not |
|---|---|
| You use your item; its icon starts its cooldown | **A step: `ItemUse`.** The world puts "your item" on a cooldown and fires `BAG_UPDATE_COOLDOWN` (TS-1). |
| The item's cooldown ends | **A step:** `Expire` with `spell = "item"` clears it and fires `BAG_UPDATE_COOLDOWN` (TS-1). |
| Your last one is used, and the icon leaves | **A step: `ItemGone`.** The world says not carried and fires `BAG_UPDATE_DELAYED`, or `PLAYER_EQUIPMENT_CHANGED` for a worn item (TS-2). |
| It comes back, and the icon returns | **A step: `ItemBack`,** the mirror (TS-2). |
| A trinket unequipped or equipped | The same two steps, firing `PLAYER_EQUIPMENT_CHANGED` when "your item" is worn at the start (TS-2). |
| The label's growth | Not event-driven. A setting re-applies it, and the unlock preview draws it at the setting. No step is owed. |

## The standards check (v2.132.0)

Cited, not restated. "Compliant" means for the focus. The rest stands as the 2026-12-09 check found it.

| Rule | Where | Finding |
|---|---|---|
| preview-mode, test-mode bullet, **Exception** | Unlocking is the preview. Items and the label draw through it at the player's real state. | Compliant. The exception lets the placeholder draw real data. It adds no switch and no state word, and the lock verbs take no argument (anti-pattern #80). This bundle proposes none. |
| preview-mode, **Placement outranks a visibility rule** | Unlocked grids show regardless of `visibility` (2026-12-09 §B) | Compliant. An unlocked item icon shows when carried. |
| preview-mode, **MUST NOT hand an invented game-content id to the client** | Items draw only the player's own listed ids. `SetItemByID` gets a real, listed id. | Compliant. The proposal (TS-1 to TS-3) invents no id: it drives the player's own item rows, and its one printed id, `item:5512`, reaches no client read. |
| preview-mode, **The in-game simulator**: refusals | `Sim.lua:137-187` | Compliant. TS-3 adds a per-scenario prerequisite, which the Sim document's `refusal` row and H5 allow. |
| preview-mode, simulator: **route every client read through `NS.Compat`** | Item reads are `Compat.GetItemCooldown`, `GetItemCount`, `IsEquippedItem`, `GetItemIcon` and `GetItemName`, read at call time (`core/Items.lua:15-17`) | Compliant. The seam wraps them (`Unwrapped()` empty), so a provider can answer them with no change to `core/Items.lua`. |
| preview-mode, simulator: **MUST NOT write SavedVariables / MUST leave the addon exactly as it was at stop** | Today an item read in a session is live, so there is nothing to undo. With TS-1 and TS-2, the item signature (`_itemSig` in Cooldowns and IconGrid) would hold the world's answer at stop. | Compliant today. TS-2 owes the stop a reset of both signatures and a live re-read (an `OnStop` cleanup), so the grid shows real possession after a session. |
| preview-mode, **Sample characters** rules 1 to 6 | The focus adds no person | Compliant. |
| preview-mode, *Invented non-person content* | The proposal reuses the localized enemy names | Compliant. |
| preview-mode, **Kept current at every release**, *Coverage* | Two event-driven features have no step and no scenario-list reason: KC-5's item cooldown and its possession change. | **Gap** (TS-1, TS-2). It is owed at the next release's `## Preview and simulation data` answer. Closing it now turns that answer into *Refreshed* rather than *Deferred*. |
| preview-mode, *Kept current*, the **"name that scenario" SHOULD** | Once a scenario draws the item states, the *Add type* tooltip and the README are the place to name it | TS-7. |
| preview-mode, *Kept current*, *Currency* and *Fidelity* | No new id. Every step and option in the existing scenarios still exists. | Compliant. |
| slash-commands (the sim verb row, refusals) | `/kcd sim start item` would join the scenario words | TS-1 and TS-3. The refusal line goes through the locale table. |
| localization | New step labels, the scenario label and the refusal line | Owed through `locales/enUS.lua`, in the file's key order (TS-1 to TS-3). |
| events-frames-taint (sends under sim) | The item steps send nothing, and `opts.guarded` stays empty | Compliant. |
| savedvariables (session-only stores) | The world's item state lives on the session's world table | Compliant by design (TS-1). |
| testing, the sections on characterization and on a test that cannot fail | The item secret cases stub `IsSecret` by identity | P3 (TS-4): move them to `Kit.secret`. The boolean-order case keeps its explicit assertion, because Lua 5.1 cannot trap a boolean test (the kit header). |
| documentation (Documentation map) | `docs/test-sim/` is registered (`docs/ARCHITECTURE.md:369`) | Compliant. |
| anti-patterns #97, #118, #126, #128, #112 | Unchanged surfaces | Compliant (2026-12-09 check, re-read against v2.132.0). |
