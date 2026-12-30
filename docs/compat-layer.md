# Compat layer

Spell APIs have churned across recent expansions. `core/Compat.lua` provides a stable surface for those — and **only** those: it does API-shape normalization, not feature decisions.

The visibility helpers `IsHostileUnitCasting` / `ApplyInterruptibleAlpha` (the two-step gate behind `target_casting_interruptible` mode) live in `core/State.lua` instead, since they're addon-policy decisions rather than API shims. The Settings registration shim (`Settings.RegisterAddOnSetting`) was removed entirely — the canvas widgets read and write through the schema seam (`NS.Settings.Store.Get` / `Store.Set`, `LibKa0s-Schema-1.0`) and never went through Blizzard's Setting object lifecycle.

**Six members are `LibKa0s-Compat-1.0`'s, not KickCD's.** `IsSecret`, `GetSpellCooldown`, `GetSpellInfo`, `GetSpellTexture`, `GetSpecialization` and `GetSpecializationInfo` are wired onto `NS.Compat` by name in `core/Compat.lua`, so every call site still calls `NS.Compat.X`; their ladders, return shapes and library-absent values are documented once, in LibKa0s's [`docs/api/Compat/version-1-docs.md`](https://github.com/tusharsaxena/LibKa0s/blob/master/docs/api/Compat/version-1-docs.md), and not here (`documentation-§3`). `tests/test_surface_parity.lua` holds the degraded `NS.Compat` to the major's surface, less `CanAccess`, `IsSafeKey` and `GetSpellName`, which this addon has no caller for. What KickCD adds is three caveats about how it uses them:

**Six more are routed by `core/CompatClient.lua`** (the WoW Forever port): `IsForever`, `IsRetail`, `ClientKey`, `ForClient`, `RegionalNames` and `UnitCharacterName`, each with the library's body as its library-absent stub. That file is the only one that reads a `WOW_PROJECT_*` constant or `RegionalUniqueNamesEnabled` (clients-§3); a feature that exists on one client only is declared with `NS.Compat.ForClient`, never detected (clients-§4). All six are PURE to the simulator's seam: they are facts of the install.

- **`GetSpellCooldown`: decide on `isActive`.** Use the plain fifth return, `isActive`, for "is on cooldown"; `start`, `duration` and `modRate` may be secret in combat.
- **`GetSpellInfo`: the spellID is position 6.** `settings/Spells.lua` and `core/KickCD.lua` pass a typed name or an ID and read the resolved spellID off the sixth return.
- **`IsSecret` keeps its body when the library is absent.** It is the one place the addon asks (`tests/test_compat_api.lua` fails a feature module that reads `issecretvalue` itself). A library-less load keeps the same one-rung body rather than answering the library-absent `false`, because "not secret" on a 12.x client would send a secret into a comparison. The Compat API document asks for exactly this duplication.

Everything in the table below is KickCD's own shim and stays hand-written.

## `Compat.*` surface

| Compat function | Wraps | 12.0 caveats |
|---|---|---|
| `Compat.GetSpellCooldownDuration(id)` | `C_Spell.GetSpellCooldownDuration` | Returns a secret-aware `CooldownDuration` object (or nil). Pass to `Cooldown:SetCooldownFromDurationObject`, `FontString:SetFormattedText("%.1f", obj:GetRemainingDuration())`, or `obj:EvaluateRemainingDuration(curve)`. **`:GetRemainingDuration()` is secret in combat** — only pass directly to a C method; never bind to a Lua local for compare / format / tostring. |
| `Compat.GetSpellCharges(id)` | `C_Spell.GetSpellCharges` (table) → `_G.GetSpellCharges` (tuple) | Charges may be secret on guarded spells. |
| `Compat.GetOverrideSpell(id)` | `C_Spell.GetOverrideSpell` | The spell a form or an aura puts in `id`'s place, or nil when the client answers none (a secret or non-numeric answer reads as none). Asked only by `core/SpellRanks.lua`, only on WoW Forever, and only for the families `defaults/SpellRanks_Forever.lua` declares in `NS.SpellOverridesForever`: Feral Charge 1238122, which the bear forms replace with 16979 and cat form with the leap 414924 (MKF-KC-10). |
| `Compat.ClassIDs()` | `C_SpecializationInfo.GetAllClassIDs` on WoW Forever; `1..GetNumClasses()` elsewhere | The playable class ids (MKF-KC-13). Forever's nine are 1-5, 7, 8, 9 and 11, so the count loop never reached Druid (11); Retail keeps the count loop as before. Read by `core/Util.lua`'s spec maps and the Spells page's spec icon cache. A fresh array per call. |
| `Compat.IsSpellUsable(id)` | `C_Spell.IsSpellUsable` → `_G.IsUsableSpell` | Returns `(usable, noMana)` regardless of underlying shape. Some 12.0 builds return a `SpellUsabilityInfo` table; the shim covers both paths. |
| `Compat.GetNumSpecializationsForClassID(classID)` | `C_SpecializationInfo.GetNumSpecializationsForClassID`; 0 when absent | The spec count for the spec-name maps (`core/Util.lua`) and the Spells editor's spec icons (`settings/Spells_Header.lua`). Never the bare global, which is `Blizzard_DeprecatedSpecialization`'s alias of the member: loaded on Retail only while the CVar `loadDeprecationFallbacks` is on, and not at all on WoW Forever, where every class has one spec (MKF-KC-04). |
| `Compat.GetSpecializationInfoForClassID(classID, index)` | `_G.GetSpecializationInfoForClassID` | A class's spec by index, the client global on both clients (there is no namespaced form); nil when absent. |
| `Compat.IsSpellAvailable(id)` | `C_SpellBook.IsSpellKnown(id, Player)` + `C_SpellBook.IsSpellInSpellBook(id, Player, false)` + `C_SpellBook.IsSpellInSpellBook(id, Pet, false)`, on both clients: exactly what the deprecated `IsPlayerSpell` / `IsSpellKnown(id[, true])` shims call, which load only while the CVar `loadDeprecationFallbacks` is on (MKF-KC-03) | "Can the player actually cast this *right now*" — distinct from `GetSpellInfo` (which only proves the ID exists in the spell DB). The first rung covers talent choice nodes (only the chosen branch returns true); the second catches racials / profession spells; the pet bank catches pet spells like Counter Shot / Spell Lock / Optical Blast (only true while the matching pet is summoned). Used by `Cooldowns:PollSpell` and `IconGrid:BuildActiveList` to hide unavailable entries from default lists (e.g. Blood DK's Gorefiend's Grasp ↔ Abomination Limb choice node only renders the picked branch). |
| `Compat.GetItemCooldown(id)` | `C_Item.GetItemCooldown` → `C_Container.GetItemCooldown` → `_G.GetItemCooldown`; `0, 0, false` when none exists | A tracked item's `start, duration, enable` (KickCD#5). Item cooldowns carry no secret predicate on Retail, but `core/Items.lua` tests each number with `IsSecret` before comparing, and reads a secret as not running. |
| `Compat.GetItemIcon(id)` | `C_Item.GetItemInfoInstant` (5th return) → `_G.GetItemInfoInstant` → `C_Item.GetItemIconByID` | The item's icon, uncached-safe. The instant lookup answers nil for an id the game does not have, which is `Items.Exists`. |
| `Compat.GetItemName(id)` | `C_Item.GetItemNameByID` → `C_Item.GetItemInfo` / `_G.GetItemInfo` | nil while the client has not cached the item; `Items.Name` then asks `Compat.RequestLoadItem` (`C_Item.RequestLoadItemDataByID`) so a later render names it. |
| `Compat.GetItemCount(id)` / `Compat.IsEquippedItem(id)` | `C_Item.GetItemCount` → `_G.GetItemCount`; `C_Item.IsEquippedItem` → `_G.IsEquippedItem` | Possession: carried or worn. `0` / `false` when absent. A running simulation answers all three item readers for the items it holds ([below](#which-members-the-simulator-answers)). |
| `Compat.InterruptFlag(flag)` | n/a — reads nothing (PURE to the seam) | A cast's `notInterruptible` as the two non-nilable sinks take it (MKF-KC-05): a plain `nil` reads `false` (interruptible), anything else passes through, and a secret is tested first and comes back untouched. The flag is documented nilable on both clients; Retail never hands nil for a live cast, WoW Forever might. `GetCastingInfo` / `GetChannelInfo` (through `effectiveNotInterruptible`) and `State.ApplyInterruptibleAlpha` read the flag through it. |
| `Compat.GetCastingInfo(unit)` | `Compat.UnitCastingInfo` + `Compat.UnitCastingDuration`, read through the table at call time (falls through to `Compat.GetChannelInfo` when not casting) | Returns a record `{ name, texture, spellID, notInterruptible, isChannel, duration }`. `name` / `texture` / `notInterruptible` / `spellID` may be secret-tainted in combat — pass through to `Texture:SetTexture` / `FontString:SetText` / `C_CurveUtil.EvaluateColorValueFromBoolean` only; never compare or format. `notInterruptible` is post-processed by `effectiveNotInterruptible` so friendly / self casts always force "uninterruptible" visuals regardless of the API flag. |
| `Compat.GetChannelInfo(unit)` | `Compat.UnitChannelInfo` + `Compat.UnitChannelDuration`, read at call time | Same record shape as the cast variant with `isChannel = true`. The signature is one position shorter than `UnitCastingInfo` (no `isTradeSkill` slot) — the shim hides that. |
| `Compat.DebugInterrupt(unit, emit)` | n/a — diagnostic over the raw `_G.UnitCastingInfo` / `_G.UnitChannelInfo` (deliberately not the readers below) | Backs `/kcd debug interrupt`. `emit` is an optional line sink; without it the lines go to chat through `NS.Util.print`. Prints every positional return with its `type()` and `issecretvalue()` flag, plus what `NS.State.IsHostileUnitCasting` and the visibility/glow logic decided. Renders through a `safeRender` helper that short-circuits secret values to `NS.SECRET` (`LibKa0s-Core-1.0`'s `lib.SECRET`, `<secret>`, published by `core/CoreSetup.lua` on both paths), so the dump never `tostring`s a secret and spells the sentinel the way every `NS.SafeToString` line does. |
| `Compat._firstReturn(fn, ...)` | n/a — internal helper | Returns the first return of `fn(...)` or `nil` if `fn` is missing. Used to taint-safely truthy-check `Compat.UnitCastingInfo(unit)` and `Compat.UnitChannelInfo(unit)` (whose first return is `name`, the only position that's reliably truthy) without binding the multi-return to a Lua local that might capture a secret-tainted positional return. |

## Unit and cast readers

Host contract H1 (KickCD#38, the simulator's prerequisite): every client unit read the simulator has to answer goes through `NS.Compat`, and every caller reads the member **off the table at call time**, never `_G` and never a local captured at load. That is what lets the simulator's seam swap a member and have every caller see it. Each reader is a raw passthrough of the client API with the same arguments and every return, nil holes included, and answers a fixed value when the API is absent:

| Reader | Wraps | Absent API answers |
|---|---|---|
| `Compat.UnitExists(unit)` | `_G.UnitExists(unit)` | `false` |
| `Compat.UnitCanAttack(unit)` | `_G.UnitCanAttack("player", unit)`; the player is always the first argument | `true`, which keeps the old `if _G.UnitCanAttack and not ...` gate: a missing API never vetoed |
| `Compat.UnitIsDead(unit)` | `_G.UnitIsDead(unit)` | `false` |
| `Compat.UnitCastingInfo(unit)` | `_G.UnitCastingInfo(unit)`, multi-return (`notInterruptible` at 8) | `nil` |
| `Compat.UnitChannelInfo(unit)` | `_G.UnitChannelInfo(unit)`, multi-return (`notInterruptible` at 7) | `nil` |
| `Compat.UnitCastingDuration(unit)` | `_G.UnitCastingDuration(unit)` | `nil` |
| `Compat.UnitChannelDuration(unit)` | `_G.UnitChannelDuration(unit)` | `nil` |
| `Compat.NewDuration(startTime, duration)` | `C_DurationUtil.CreateDuration()` then `:SetTimeFromStart(startTime, duration)`, each pcall'd | `nil`, also on any raise. Pure: a constructor answers for nobody, so the simulator's seam never replaces it. The setter name is confirmed in the client by smoke check SM-KC-1 |

The callers are `Compat.GetCastingInfo` / `GetChannelInfo` (and `effectiveNotInterruptible`), `NS.State.IsHostileUnitCasting` and `ApplyInterruptibleAlpha`, IconGrid's `instanceCasting` and `resolveInterruptible`, and `Castbar:Reevaluate`. `tests/test_compat_units.lua` swaps the members for fakes while the `_G` APIs answer nothing, so a caller that slips back to `_G` goes red.

Two dumps stay on the raw client on purpose: `Compat.DebugInterrupt` and `modules/Castbar_Debug.lua`'s unit header. They exist to show what the REAL client says, which is what a bug report wants, even while a simulation runs.

The seam itself is `core/SimSetup.lua` (`LibKa0s-Sim-1.0`'s `NewSeam`), loaded straight after this file: it wraps every function member of `NS.Compat` in place, once, except the eleven PURE ones (`IsSecret`, `InterruptFlag`, `_firstReturn`, `NewDuration`, `DebugInterrupt`, and `core/CompatClient.lua`'s six). So a member added to this table must be defined in this file, never assigned onto `NS.Compat` from a later one: a late member escapes the wrap, and `tests/test_sim_seam.lua` fails on `NS.SimSeam:Unwrapped()`.

### Which members the simulator answers

While a simulation session runs, `modules/SimWorld.lua` answers these members from the world on `NS.SimHost.world` (KickCD#38, the Sim major's host contract H1). Its providers are registered once, at file load, through `NS.SimSeam:SetProvider`; each reads the world at call time and answers `fallback(...)`, the live member, when there is none. Idle, every member answers the live client.

| Member | Simulated answer |
|---|---|
| `GetSpellCooldown(id)` | `start, duration, true, 1, true` while the spell's own cooldown, a 0-charge lockout or (for an on-GCD spell) the GCD runs, the later-ending one winning; `0, 0, false, 1, false` when ready |
| `GetSpellCooldownDuration(id)` | `NewDuration(start, duration)` of the same cooldown; an idle spell answers `NewDuration(0, 0)`, the client's live but zeroed shape |
| `GetSpellCharges(id)` | `charges, max, chargeStart, chargeDuration` for a spell given charges (`0, 0` for the last two when full); `nil` for any other |
| `IsSpellUsable(id)` | `true, false`; `false, false` for a spell a `Usable` step marked not usable |
| `UnitExists(unit)` | `true` for `player` and for a target/focus set to an enemy; `false` for any other unit, party units included |
| `UnitCanAttack(unit)` | whether the unit's enemy is hostile (`friend`'s caster is not) |
| `UnitIsDead(unit)` | whether the unit's enemy was killed |
| `UnitCastingInfo(unit)` | the client's nine positions for a cast (name 1, texture 3, start/end ms 4-5, castID 7, `notInterruptible` 8, spellID 9); `nil` for a channel or no cast |
| `UnitChannelInfo(unit)` | the client's eight positions for a channel (`notInterruptible` 7, spellID 8), with `isEmpowered` and the stage count at 9 and 10 for an empowered cast; `nil` otherwise |
| `UnitCastingDuration(unit)` / `UnitChannelDuration(unit)` | `NewDuration(start, duration)` of the cast or channel; `nil` otherwise |
| `GetItemCooldown(id)` | `start, duration, true` while the item's simulated cooldown runs, `0, 0, true` when ready; the live answer for an item the world does not hold (every session's prepare adds each enabled item row on the active list, carried and ready, worn when the live client has it equipped; the `item` scenario then steps the first) |
| `GetItemCount(id)` | the carried count while the player has the item (a stack of 3, one fewer after each use and never below 1; `1` for a worn item), `0` once it is gone |
| `IsEquippedItem(id)` | whether the item is held and worn |

`GetCastingInfo` / `GetChannelInfo` have no provider: they compose from the raw readers above. Spell identity is not simulated: `GetSpellInfo`, `GetSpellTexture`, `IsSpellAvailable` and `GetSpecialization*` answer live, the player's real spells (design D4). Item identity is not either: `GetItemIcon` and `GetItemName` answer live, the player's real item.

## State helpers (visibility / policy)

The visibility helpers were formerly in this layer; they were relocated to `core/State.lua` in CR-27 because they're addon-policy decisions, not API normalization:

| Visibility helper | Lives in | Purpose |
|---|---|---|
| `NS.State.SetInCombat(v)` | `core/State.lua` | The single write seam for the `NS.State.inCombat` flag. Called only from that file: its combat listener, an AceEvent target armed by `State.Arm` (and re-armed by `State.StandUp`, which re-seeds the flag from `InCombatLockdown()`), on `PLAYER_REGEN_DISABLED` / `_ENABLED` / `PLAYER_LOGIN`; it writes the flag and then fires `Ka0s_KickCD_CombatState` so subscribers see the write land before their handler runs. |
| `NS.State.IsHostileUnitCasting(unit)` | `core/State.lua` | Visibility GATE for `target_casting_interruptible` mode. Returns whether `unit` exists, is hostile (`UnitCanAttack`), and has an active cast/channel. Pure truthy-check — safe even when the API's positional returns are secret-tainted. |
| `NS.State.ApplyInterruptibleAlpha(frame, unit, alpha)` | `core/State.lua` | The 12.0-correct interruptibility filter. Reads `notInterruptible` from `UnitCastingInfo` / `UnitChannelInfo` and passes the (possibly secret) flag straight to `Frame:SetAlphaFromBoolean(notInterruptible, 0, alpha)` — the **one** C-side method that accepts the secret bool form without erroring. Returns `true` if the mask was applied, `false` if the unit isn't hostile-casting (caller falls back to its own alpha policy). |

## Boundary rule

Modules call into `Compat.*` for spell-API normalization and `NS.State.*` for visibility decisions. **Direct calls to `C_Spell.*` or `_G.GetSpell*` outside `Compat.lua` are a smell.**

The IconGrid and Castbar modules read the unit through `Compat.UnitExists` / `Compat.UnitCastingInfo` / `Compat.UnitChannelInfo` for the addon-wide visibility gate — they only check whether the first return is non-nil through `Compat._firstReturn`, which is a taint-safe truthy check, and never inspect the secret positions themselves. The full secret-value rules live in [midnight-quirks.md](midnight-quirks.md).
