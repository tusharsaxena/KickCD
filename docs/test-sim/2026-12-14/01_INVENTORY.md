# Test and sim mode re-look: inventory (2026-12-14)

Phase 1 of `/dev-copilot:wow-test-sim-mode-data` (dev-copilot 2.30.0) on Ka0s KickCD, branch
`feat/2026-12-14-test-sim`, from `22e62f3` (the merge of `feat/2026-12-13-issue-batch`). Read-only on
addon code. Files 01 to 03 freeze at approval; a `04_PLAN.md` ledger is the only thing that moves after.

**Focus area.** The features the 2026-12-13 issue batch added, merged 2026-12-14:

- **KC-5 (KickCD#5), commits `ae89207` and `e9efd64`.** The player's own item cooldowns (a trinket,
  a potion, a healthstone) tracked beside the spells.
- **KC-35 (KickCD#35), commit `fea380f`.** A large Text Label font grows upward and never down into
  the icon grid.

The command's rule holds: a focus narrows the matrix, never the inventory or the standards check.
The inventory below is the whole addon's. Where nothing changed since the 2026-12-09 bundle it says
so and cites that bundle rather than restating it.

**Inputs**
- **Standard:** v2.132.0 (2026-12-14). Fetched from raw GitHub: `standards/STANDARDS.md`, then
  preview-mode and its neighbors through the Sections list (options-ui, launcher, slash-commands,
  skinning, standalone-windows, frame-layering, compat, clients, client-quirks, forever-quirks,
  events-frames-taint, localization, savedvariables, library-stack, testing, automated-tests,
  documentation, anti-patterns). Saved to the session scratchpad, never the repo.
- **Sim document:** `LibKa0s-Sim-1.0` at the vendored tag v1.133.0 (root `CLAUDE.md` provenance line),
  read with `git -C ../LibKa0s show v1.133.0:docs/api/Sim/version-9.3.13.7-docs.md`. That file matches
  the vendored `libs/LibKa0s/Sim.lua` minor 9, `SimPanel.lua` minor 13 and `SimTimeline.lua` minor 3.
  This command leans on three parts of it:
  - *The wrap rule*: a wrapped member with no provider calls its live fallback.
  - The descriptor's `refusal` row: it may hold per-scenario prerequisites, and it receives `opts`
    with the scenario.
  - The host contract, H5.
- **Clients:** `retail+forever` (`roster_clients.py KickCD`; TOC `## Interface: 120107, 16001`). The
  matrix has a Retail and a Forever column wherever they can differ.
- **Ratified deviations:** `docs/ARCHITECTURE.md` → `## Documented deviations` has no row about the
  preview, the simulator, the sample data, items or the label.
- **Earlier re-looks:** `docs/test-sim/2026-12-09/` (executed; its `04_PLAN.md` ledger is closed).
  The newest release answer is `docs/automated-tests/20261210-233344/ANALYSIS.md` →
  `## Preview and simulation data`: **Refreshed**, citing that bundle. Neither knows KC-5 or KC-35,
  which landed after both. That bundle deferred four rows: TS-5, TS-6, TS-7 and TS-9. They are carried
  forward in `03_FIX_LIST.md` with their reasons.

KickCD still takes **the preview-mode exception**. Unlocking is its preview, *Lock frame* is the
switch, and there is no test mode, no `test` verb and no test-mode marker (`docs/scope.md`;
`settings/General.lua`; `core/LauncherSetup.lua`). Its simulator is on `LibKa0s-Sim-1.0`.

## 1.1 What the addon draws (focus rows)

The whole addon's row list is in `docs/test-sim/2026-12-09/01_INVENTORY.md` §1.1. Every surface and
option listed there is unchanged apart from what follows. The focus rows below come from the code,
not from `docs/scope.md` or the smoke list.

### Items beside the spells (KC-5)

- **The key.** An item row in a spell list is `{ itemID, category, enabled }`. Downstream, everything
  keys it as the string `"item:N"`: the watched table, the `SPELL_STATE` payload's `spellID` field,
  the icon pool and the Database verbs (`core/Items.lua:8-14`, `Items.EntryKey` at `:47`). A spell
  keeps its number.
- **On the icon grid** (`modules/IconGrid.lua:267-285`, `:319-321`; `modules/IconGrid_Render.lua:419-422`;
  `modules/IconGrid_Ticker.lua:133-137`):
  - **Ready.** The item's own icon (`Items.Texture`). An item has no charges badge
    (`modules/Cooldowns.lua:164-165`).
  - **Cooling.** The swipe and countdown run off a duration object built from
    `Compat.GetItemCooldown`'s plain triple (`Items.Cooldown`, `core/Items.lua:113-117`), and the icon
    takes the cooldown tint and alpha like a spell does.
  - **Ready again.** When the timer ends, the ticker re-reads `Items.Cooldown`.
  - **Not carried and not equipped.** The icon is hidden (`Items.Owned`, `core/Items.lua:69-75`;
    `IconGrid.lua:284-285`), the way an unknown spell hides.
  - **Possession changes.** `BAG_UPDATE_DELAYED` and `PLAYER_EQUIPMENT_CHANGED` rebuild only when the
    owned signature moves (`Cooldowns.lua:639-640`, `:737-747`; `IconGrid.lua:794-795`, `:1037-1046`).
    The signature is recorded even when it is nil (KC-REV).
  - **The cooldown starts or ends.** `BAG_UPDATE_COOLDOWN` joins the coalesced refresh
    (`Cooldowns.lua:636`).
  - **Hover.** Hovering shows the item's own tooltip, `GameTooltip:SetItemByID`
    (`Items.SetTooltip`, `core/Items.lua:188-192`), only while locked, like a spell's.
  - **Mixed lists.** An item takes its list position as primary or secondary, and it counts toward
    the overflow cap like a spell.
- **The client split.** `core/Compat.lua:275-340` reads each value from `C_Item` first, then
  `C_Container` or the global, and answers fixed values when every reader is absent. On Retail an
  item cooldown declares no secret predicate (`Compat.lua:275`). `Items.running` tests `IsSecret`
  before any boolean test or compare, so a secret reads as not running (KC-REV,
  `core/Items.lua:98-106`). WoW Forever has no secrets.
- **Surfaces that are not displays** (the preview and the simulator cannot apply to them):
  - **The Spells page** (`settings/Spells.lua`, `settings/Spells_Header.lua:213-222`,
    `settings/Spells_Rows.lua`): the *Add type* dropdown (Spell / Item), the item IdInput, and item
    rows with their icon, name, tooltip and *carried* / *not carried* mark. An uncached name shows `?`
    until the client loads it.
  - **Chat and the console:** the `/kcd spells add|remove|enable|disable|category item:<id>` verbs
    (`add` also takes a whole item link), `/kcd spells list` and the diagnostics item rows
    (`Cooldowns.lua:832-833`, `modules/Diagnostics.lua`).
- **The simulator and items, as the code stands:**
  - `Host.ResolveStoredSpells` (`modules/Sim.lua:105-122`) keeps only entries with a numeric
    `spellID` (`usable`, `:89-93`). An item row is never "your kick" or "your CC", and a list of
    items alone is refused with the *tracks no spell* line (`:174-183`).
  - `W.PROVIDED` (`modules/SimWorld.lua:365-368`) has no item key. By *The wrap rule*, each item read
    in a session calls its live member. **A listed item therefore draws its real cooldown and
    possession during a session, beside simulated spells.**
  - No driver fires `BAG_UPDATE_COOLDOWN`, `BAG_UPDATE_DELAYED` or `PLAYER_EQUIPMENT_CHANGED`
    (`modules/SimDrivers.lua`).

### The Text Label's growth (KC-35)

- `UnitLabel:Apply` (`modules/UnitLabel.lua:192`) re-anchors the FontString on every pass by the
  label's own point onto the same point of its 1×1 holder (`:164-169`):
  - **BOTTOM** (the default, the label attached BOTTOM-on-TOP of the grid, Y offset 12): the text's
    bottom edge stays 12 px above the grid at any font size, and the text grows up.
  - **TOP:** the text grows down.
  - **LEFT** and **RIGHT:** the text grows sideways.
  - **CENTER:** the text stays centered, as it did before KC-35.
- `FrameAbove` and `FrameBelow` (`:265`, `:271`) still hand out the FontString. So the drag strip's
  block (`NS.Util.FitHandleBlock`) and the sim strip docked on that block both span the text's real
  extent.
- **Rendering options this reaches:** the label's font size (slider minimum to maximum), its anchor
  point, its attach point and frame (grid or cast bar), and its offsets.

### Event-driven features of the focus, in the player's words

- You use your trinket or potion, and its icon starts its cooldown (`BAG_UPDATE_COOLDOWN`).
- Its cooldown ends, and the icon reads ready (`BAG_UPDATE_COOLDOWN`, and the ticker).
- You use your last healthstone, and its icon leaves the grid (`BAG_UPDATE_DELAYED`).
- You make a new healthstone, and the icon comes back (`BAG_UPDATE_DELAYED`).
- You unequip a listed trinket, and it leaves the grid; you equip it, and it returns
  (`PLAYER_EQUIPMENT_CHANGED`).
- The label growing is not event-driven: a setting change re-applies it (`CONFIG_CHANGED`).

## 1.2 Inventory of test and sim data

Both discovery greps were run over tracked files outside `libs/`, `tests/_kit/` and `docs/`. The name
grep found the same files as on 2026-12-09:

- `core/SimSetup.lua` and `modules/Sim{,Drivers,Scenario,Strip,World}.lua`;
- `tests/sim_support.lua`, `tests/test_sim_*.lua` and `tests/test_sample_names.lua`;
- the mocks;
- the showcase captures and `media/screenshots/showcase.json`, which are screenshots and not data
  the addon draws.

No `Mock*` data file and no test-mode builder exist. KC-5 and KC-35 added no file to the simulator.

### A. Test mode

None (the preview-mode exception). Unchanged since 2026-12-09 §A.

### B. The unlock preview

Unchanged in mechanism (2026-12-09 §B). For the focus:

- **Items.** The unlocked grid draws the player's **real** list in its real state. A listed item that
  is carried or worn shows its icon in its real cooldown state. One not carried is hidden, and nothing
  on screen says why. There is no sample item: an unlocked grid with no item on the list draws no item
  icon.
- **The label.** It is drawn at the player's own settings, so a large font, and each anchor point, is
  visible unlocked as set (`U`).
- **The drag strip.** It hangs off the label's real extent (LABEL-18).

### C. The simulator

These are unchanged since 2026-12-09 §C:

- the seam (`core/SimSetup.lua:43-47`: 11 pure members, guarded `{}`, and `Unwrapped()` empty);
- the descriptor;
- the nine refusals (`modules/Sim.lua:137-187`);
- the three surfaces onto one handler;
- the pin, which now uses `PANEL.close = "session"` (Sim minor 8; `modules/SimStrip.lua:12-13`);
- the drivers (now 15 kinds: the 14 from 2026-12-09 plus `Delay`, from TS-3).

The world provides 11 keys (`modules/SimWorld.lua:365-368`), **none for items**.

| Scenario | Label (Retail / Forever) | Steps R / F | Items in it | Label in it |
|---|---|---|---|---|
| `pull` | Mythic+ pull / Dungeon pull, several kickers | 14 / 14 | none | drawn at the player's settings |
| `boss` | Boss kick rotation | 16 / 15 | none | the same |
| `miss` | Kick on cooldown, uninterruptible cast | 13 / 13 | none | the same |
| `leave` | Party member leaves mid-pull | 9 / 9 | none | the same |

`SC.NAMES` is `{ "pull", "boss", "miss", "leave" }` (`modules/SimScenario.lua:295`), listed on both
clients. No scenario steps an item. A listed item rides along at its live state.

### D. One-shot previews and showcases

The skin picker's preview, which drives the unlock (unchanged). There is no `debug hold`. The showcase
deck (`media/screenshots/showcase/`) has no item icon and no large-label shot. It is screenshots, not
data.

### E. Sample people

These are unchanged since 2026-12-09 §E:

- the party is `Sim.Sample()` rows whose class has a kick;
- no person literal sits in shipped code (`tests/test_sample_names.lua`);
- enemy names go through `NS.L` (the standard now permits this; see preview-mode, *What the rules
  name*).

RV-KC (`b3ac18e`, LibKa0s#138) pinned that test and sim never show the real character's name
(`tests/test_sim_real_name.lua`, SIM-26). The focus adds no person.

### F. Suites (focus)

| Suite | What it pins for the focus | Red if the data stopped reaching the renderer? |
|---|---|---|
| `tests/test_items.lua` (21 cases) | the key; link parsing, Retail and Forever links included; `Items.Cooldown` running and secret reads (`:86`, `:98`, `:106`); possession (`:116`); Compat fixed values (`:125`); Database verbs; Cooldowns poll and the mixed dump (`:165`, `:180`); the grid draws a carried item and hides one not carried (`:195`); the bag rebuild and its signature (`:212`, `:233`, `:259`); slash verbs; Spells page rows and the *Add type* dropdown | yes, for the grid cases (`:195`) |
| `tests/test_settings_spells_editor.lua` | the editor band with the *Add type* row | n/a (panel) |
| `tests/test_unitlabel_apply.lua` | a 200 px text keeps its bottom 12 px over the grid (`:379`); the point-for-point anchor (`:391`) | yes |
| `tests/test_sim_marker.lua` | the grid's strip stacks clear of the label (`:145`) and the anchored-bar variants (`:155`, `:167`), **at the default font size only** | yes |
| `tests/test_icongrid_handle.lua` | the drag strip's block through `FitHandleBlock`, at the default size | yes |
| every `test_sim_*` suite | no item row in any fixture list; no item event in any step | — |

**Gaps in the suites:**
- No case drives `PLAYER_EQUIPMENT_CHANGED`.
- No case covers the item tooltip on hover.
- No case covers a session with an item on the list.
- No case covers a list of items alone meeting the simulator.
- The secret-value item cases stub `Compat.IsSecret` by identity (`test_items.lua:98-114`). They do
  not use the kit's `Kit.secret`.

### G. Smoke rows (focus)

All have a blank Result (owed):

- **LABEL-18** (KC-35): Retail and Forever. It checks a BOTTOM label at the maximum size, a TOP label
  hanging below the grid, and the drag strip clearing the text. It has no LEFT or RIGHT step, and no
  step for the sim strip at a large size.
- **SPELLS-25:** the Spells page *Add type*.
- **SPELLS-26:** an item's cooldown on the grid; tooltip; combat.
- **SPELLS-27:** possession, bag and equipment.
- **SPELLS-28:** the slash verbs and diagnostics.
- **SPELLS-29:** Retail combat secrets.

No SIM row mentions items or the label size. SIM-24 and SIM-25 are signed off (owner-marked
2026-12-10), and SIM-26 is owed. This command fills no Result.

### H. Docs

- **README.md:58,** the *Simulator* paragraph, names the four scenarios. Its FAQ covers items: player
  only, shown while carried.
- **`docs/testing.md`** has the scenario table (`:279` and around it).
- **Where the simulator is documented:**
  - `docs/scope.md`;
  - `docs/slash-dispatch.md` (the sim row, and the item forms of `/kcd spells`);
  - `docs/debug.md`;
  - `docs/module-map.md` (`core/Items.lua`).
- **`docs/ARCHITECTURE.md:369`** already registers `docs/test-sim/` in the Documentation map.

Items appear in none of the simulator's docs.

## 1.4 The client split (focus)

| | Retail | WoW Forever |
|---|---|---|
| Item reads | `C_Item` (`GetItemCooldown`, `GetItemCount`, `IsEquippedItem`, `GetItemIconByID`) | `C_Container.GetItemCooldown` or the globals where `C_Item` lacks a member |
| Item cooldown in combat | plain by declaration, guarded by `IsSecret` (SPELLS-29 asks the owner to confirm) | plain |
| Item links | `\|cnIQ<n>:` color (KC-REV) | `\|cffRRGGBB` color |
| Label growth | the same code path | the same code path |
| Scenarios | the four, none stepping an item | the same |

**Currency.** The focus adds no id to any test or sim data. The proposed `item` scenario (TS-1) names
no item id. It drives whichever item rows the player listed, so every item it draws exists on the
running client by construction (`Items.Exists`, `/kcd spells add` refusing an unknown id). The one id
the proposal prints is `item:5512` (Healthstone), in TS-3's refusal line. It is the id SPELLS-28
already reads in game on both clients, and it reaches no client read from the refusal.

## 1.5 Secret values and combat (focus)

| Path | Value secret in Retail combat | Case with a secret | Trap kind |
|---|---|---|---|
| `Items.Cooldown` → `running` | none declared (`Compat.lua:275`); guarded in case a client restricts it | `test_items.lua:98`, `:106` | `Compat.IsSecret` stubbed to an identity check; no kit secret |
| `Items.Owned` count | the same | none | — |
| Ticker item path (`IconGrid_Ticker.lua:133-137`) | the same | none | — |
| `Items.Texture` / `Items.Name` | the same | none | — |
| Label | none (settings values) | n/a | n/a |

The simulator refuses in combat and stops on real combat (unchanged). No sim view shows a Retail combat
secret. An item read in a session is live, so a real combat item state cannot reach a session.

## 1.7 Baseline

Each gate ran once through `~/.claude/dev-copilot/bin/ka0s-bounded`, with output to the scratchpad:

| Gate | Result |
|---|---|
| `luacheck .` | 0 warnings / 0 errors in 188 files |
| `lua tests/run.lua` (Retail) | 2028 passed, 0 failed, 1 skipped (2029) |
| `KA0S_KIT_CLIENT=forever lua tests/run.lua` | 2018 passed, 0 failed, 11 skipped (2029) |

Green. Phase 2 does not wait on a red baseline.
