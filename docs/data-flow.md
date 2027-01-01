# Data flow

How a game event propagates through the addon, how user input flows back, and how lock + anchor state is owned.

## Cooldown pipeline (game event → icon grid)

```
Game event (SPELL_UPDATE_COOLDOWN / _USABLE / _CHARGES)
        │
        ▼
Cooldowns:OnCooldownEvent ──► Util.Throttle(0)   (coalesce a same-frame burst → one Refresh next frame)
        │
        ▼
Cooldowns:Refresh ──► PollSpell(spellID) ──► Compat.GetSpellCooldown          (isActive, plain bool)
        │                                    Compat.GetSpellCooldownDuration  (cdObject, secret-aware)
        │                                    Compat.IsSpellUsable / GetSpellCharges
        │                                          │
        │                                          ▼
        │                                  { ready, isActive, cdObject, chargeCdObject, charges }
        │                                  (Get…Duration on either object is secret in combat)
        ▼
StateChanged(prev, next) ── true ──► SendMessage("Ka0s_KickCD_SpellState", payload)
  (plain state moved, or charges secret)                  │
                                                          ▼
                                          IconGrid:OnSpellState ──► btn:Apply(state)
                                                                          │  state work only
                                                                          ▼
                                          cdObject → SetCooldownFromDurationObject (swipe, armed once)
                                          first paint + IconGrid:_RegisterCdIcon(btn, branch)

C_Timer.NewTicker(0.1) ──► Icon:_TickCooldown, per registered icon      (modules/IconGrid_Ticker.lua)
                              Compat.GetSpellCooldown isActive (plain) → ended? hide swipe + text
                              fresh handle (GetSpellCooldownDuration / Cooldowns.RechargeHandle)
                              alphaCurve / tintCurve evaluated C-side → SetAlphaFromBoolean / SetVertexColor
                              handle:GetRemainingDuration → SetFormattedText (countdown)
                              swipe stopped while still on cooldown → re-arm once
```

`SPELL_UPDATE_COOLDOWN` / `_USABLE` are **global and chatty** — they don't name the changed spell and fire many times per frame in combat, and each fire would otherwise re-poll every watched spell. The three events register to `Cooldowns:OnCooldownEvent`, which forwards into a `Util.Throttle(0)` coalescer built in `OnEnable`: a same-frame burst schedules a single `C_Timer.NewTimer(0, …)` that runs one `Refresh` on the next frame. `Refresh` re-polls the whole watched table fresh, so the throttle's trailing-args behavior is irrelevant. `Rebuild` and its triggers (`PLAYER_ENTERING_WORLD`, `SPELLS_CHANGED`, …) stay synchronous — only the `SPELL_UPDATE_*` path is coalesced.

The GCD-vs-real-CD visual decision is made entirely C-side via `cdObject:EvaluateTotalDuration(curve)` (`evaluateByTotal`). The IconGrid maintains step-shaped alpha and color curves **per unit**, built from that unit's resolved `cfg.readyAlpha` / `cfg.cooldownAlpha` / `cfg.cooldownTint` (so an unlinked focus honors its own values rather than inheriting target's): a **total** ≤ ~1.6s evaluates to ready visuals, anything beyond evaluates to cooldown visuals. Lua never compares the secret timings directly. The curves read the cooldown's total length rather than its remaining time because the two are indistinguishable near the end of a real cooldown — reading `remaining` made the last ~1.5s of a 15s interrupt cooldown render as a GCD, so the icon showed ready before the spell was. `BuildCurves` skips a unit whose three curve-shaping values haven't moved, so an unrelated `icons` edit (border, font, layout, glow) doesn't recreate them. See `modules/IconGrid_Render.lua` `BuildCurves` / `curvesFor`.

A `Cooldowns:Refresh` whose `PollSpell(id)` returns `nil` for a previously-watched id (pet dismissed, talent untrained, encounter mechanic suppresses the spell) emits a final sentinel `Ka0s_KickCD_SpellState { spellID, ready=false, isActive=false, cdObject=nil, chargeCdObject=nil, charges=nil }` and unwatches the id. Without it the icon would render the last-known state until the next `Rebuild` — which `SPELLS_CHANGED` / `TRAIT_CONFIG_UPDATED` typically cover, but not all paths fire those events.

**Tracked items (KickCD#5) ride the same pipeline under their `"item:N"` key.** `PollSpell` hands an item key to `NS.Items.State` (`core/Items.lua`), which reads `Compat.GetItemCooldown`'s plain triple and builds the same state record with a `Compat.NewDuration` handle and no charges, or answers nil while the player does not have the item. `BAG_UPDATE_COOLDOWN` joins the coalesced `OnCooldownEvent` path; `BAG_UPDATE_DELAYED` and `PLAYER_EQUIPMENT_CHANGED` go to `OnItemsChanged`, which rebuilds only when `Items.OwnedSignature` says a listed item's possession moved. The ticker's item branch reads `Items.Cooldown` for its active flag and fresh handle.

`Cooldowns` is unit-agnostic — it polls the player's OWN spellbook, not a per-unit state — so a single `Ka0s_KickCD_SpellState` broadcast feeds every enabled unit's `IconGrid` instance identically (`instances[unit]:OnSpellState`, unit by unit).

### Emit rate: emit = state changed, ticker = time passed

`C_Spell.GetSpellCooldownDuration` mints a **fresh object on every call**, and in combat every getter on it is secret-tainted (including the booleans, which therefore cannot be branched on), so nothing in Lua can tell "the same cooldown" from "a new one". Until KickCD#9, `StateChanged` compared the handle's identity, which made every poll an emit for every spell on cooldown (~10x/sec per spell), because `Icon:Apply` was the only thing that re-ran the curves and it needed the fresh handle. See [midnight-quirks.md](midnight-quirks.md).

KickCD#9 stopped needing the comparison instead of looking for a better one:

- **Emitting** is gated on the plain state: `StateChanged` is `MaterialChange` (`ready` / `isActive` / handle **presence** / plain charges) plus a conservative emit while a charge count is secret, so the badge stays live in combat.
- **Time** is the ticker's. `modules/IconGrid_Ticker.lua` re-fetches each registered icon's handle every 0.1 s and re-runs the body alpha / tint curves, the GCD-suppression alpha and the countdown text. Registration happens for any icon on a cooldown branch, whatever `showCooldownText` says.
- **The swipe** is armed by `Icon:Apply`'s state work only, never per tick (a fresh handle every 0.1 s risks restarting the animation). It is re-armed only once it has stopped while the spell is still on cooldown: the Cooldown frame's `OnCooldownDone` (the GCD → real-cooldown handoff, the next charge's recharge) or the ticker's own isActive=false hide followed by a recast inside `SPELL_UPDATE_COOLDOWN`'s lag.
- **Logging** stays on `MaterialChange` alone, so the debug console shows one line per real transition.
- **`Icon:Apply`** does its state work (branch, swipe arm, first paint, ticker registration, glow) only when `plainStateMoved` says a plain field moved or a config re-apply forces it; otherwise it refreshes the charges badge alone. Anything time-varying added to an icon belongs in the ticker's `Icon:_PaintCooldown`, not in `Icon:Apply`.

## Settings input → bus

Most user input (settings panel widget, slash `/kcd set`, slash `/kcd lock|unlock|toggle`) flows through the schema seam, `NS.Settings.Store.Set(path, value)` (`LibKa0s-Schema-1.0`, built in `settings/SchemaSetup.lua`), which refuses a path no row declares, writes `db.profile.<path>`, runs the row's `onChange` and fires `Ka0s_KickCD_ConfigChanged { section = row.section }`. IconGrid and Castbar handle each section appropriately. AceDB callbacks fire `Ka0s_KickCD_ProfileChanged` on profile change / copy / reset.

The debug enabled-flag is outside this path: `/kcd debug on|off|toggle` (or the console header's toggle) sets the session-only `NS.State.debug` through `DebugLog:SetEnabled(on)` (default off, never in SavedVariables, resets each `/reload`). Continuous `NS.Debug(tag, fmt, ...)` output routes to the on-screen debug console (`LibKa0s-DebugLog-1.0`, wired in `core/DebugLogSetup.lua`), not the chat frame.

Slash commands that mutate schema-backed fields (e.g. `/kcd lock`) route through `Helpers.SetAndRefresh(path, value)` so they share the panel widgets' write/notify/refresh code path (`Store.Set` → schema row's `onChange` → the announce → `Helpers.RefreshScalars` — a scalar re-sync, never the structural `RefreshAllPanels`, which would rebuild the page under a widget still being dragged). That way a future `onChange` added to a row doesn't silently diverge between the two paths.

Drag is the one exception: each instance's `IconGrid:onDragStop` and `Castbar:onDragStop` save `db.profile.units.<unit>.anchors.icons` / `.castbar` through `NS.Units.SetAnchor(unit, which, Util.SaveAnchor(frame))` rather than the schema-row helper (the drag's `point` and `relativePoint` have no row, only `x` and `y` do: the anchor is named non-setting state owned by `Units`, whose writers [schema.md](schema.md#named-non-setting-state) lists; position is also never link-resolved, so the write always targets the dragged instance's own unit), then fire `Ka0s_KickCD_ConfigChanged { section = "general" }` and `{ section = "castbar" }` respectively so any future anchor-aware subscriber gets notified. The IconGrid / Castbar own re-anchor handlers are idempotent on the just-saved value, so the re-entrant dispatch is safe. The Reset position button + `/kcd resetposition` go through `Helpers.ResetIconPosition`, which writes every unit's `units.<unit>.anchors.icons` directly from `NS.DEFAULT_PROFILE` and fires the same `general`-section message once (cast-bar anchors are left alone; see [settings-panel.md](settings-panel.md#reset-helpers)).

## Visibility two-step gate

Visibility / interruptibility decisions for every enabled unit's icon grid and cast bar instance use a two-step gate driven by the unit's visibility mode (`NS.Units.VisibilityMode(unit)`: `units.<unit>.visibility`, or `db.profile.visibility` on its default `general`), evaluated per-instance against that instance's own unit:

```
shouldBeVisible(unit) / isVisible(unit)
  ── always                       → true
  ── in_combat                    → NS.State.inCombat (PLAYER_REGEN_* flag
                                     owned by core/State.lua's listener and
                                     fanned out via Ka0s_KickCD_CombatState; NOT
                                     InCombatLockdown — that lags by a frame)
  ── target_casting               → UnitCastingInfo / UnitChannelInfo(unit) truthy
  ── target_casting_interruptible → NS.State.IsHostileUnitCasting(unit)
        ▼
   Show / Hide
        ▼
   ApplyInterruptibilityMask / ApplyVisibilityMask
        ▼
   NS.State.ApplyInterruptibleAlpha(frame, unit, 1)
        ▼ (C-side, secret-safe)
   frame:SetAlphaFromBoolean(notInterruptible, 0, 1)
```

`unit` is `"target"` or `"focus"` — each unit instance's gate reads that unit's OWN cast state (`UnitCastingInfo(unit)` etc.) and is otherwise identical logic; a focus instance's visibility never depends on target's cast state or vice versa. The *mode* is shared too (`db.profile.visibility`) until a unit sets its own.

`NS.State.IsHostileUnitCasting` is a pure truthy check (safe even when `name` / `texture` come back secret-tainted in combat) plus a `UnitCanAttack` filter. `NS.State.ApplyInterruptibleAlpha` reads the raw `notInterruptible` straight off `UnitCastingInfo` / `UnitChannelInfo` and hands it to `Frame:SetAlphaFromBoolean` — the **one** C-side method that accepts the secret-tainted bool form without erroring. Both helpers live in `core/State.lua` (not `core/Compat.lua`) because they're feature decisions about visibility, not API shape normalization.

So uninterruptible casts run the full UI lifecycle (Show / glow start / cast bar drawn) but at `alpha = 0`, with the visual filter applied entirely C-side. The `UNIT_SPELLCAST_INTERRUPTIBLE` / `_NOT_INTERRUPTIBLE` events (unit-filtered per instance on its `Util.NewUnitCastFilter` frame) drive a re-application of the alpha mask mid-cast.

The Show / Hide step goes through the display's fader (`NS.Fade.Show` / `Hide` / `HideNow`, `core/FadeSetup.lua`, LibKa0s#98) with the General page's Window-tab durations. Under the masked mode the fader drives a proxy whose alpha writer re-applies `SetAlphaFromBoolean` at each step, so a fade-in ramps an interruptible cast up and keeps an uninterruptible one at 0; a set hides at once (`HideNow`) when its cast ends, since there is no flag left to mask a fade-out with.

Per-icon ready glow follows the same pattern per instance: `Icon:UpdateGlow` starts the LibCustomGlow effect for any hostile cast on that instance's unit under the `target_casting_interruptible` trigger and then drives the glow frame's alpha through `ApplyInterruptibleAlpha`. Each `IconGrid` instance's `RefreshAllGlows` re-runs the per-icon decision on `PLAYER_TARGET_CHANGED` / `PLAYER_FOCUS_CHANGED` and every cast event so the glow gate stays in sync. It skips the per-icon loop when its gate has not moved since the last call; the gate is three scalars cached on the instance: whether the unit is hostile-casting (what `target_casting_interruptible` fires on), the interruptibility tri-state, and the raw cast state, friendly or hostile, that the `target_casting` trigger reads. The `target_casting` glow trigger means ANY cast by the unit, the same meaning as the `target_casting` visibility mode, so a friendly caster's cast moves the gate too; `target_casting_interruptible` stays hostile-only.

The full secret-value rationale lives in [midnight-quirks.md](midnight-quirks.md).

## Cast bar pipeline

Independent of the cooldown pipeline above. Each `Castbar` instance runs this per its own unit:

```
PLAYER_TARGET_CHANGED / PLAYER_FOCUS_CHANGED / UNIT_SPELLCAST_*  (filtered to this instance's unit)
        │
        ▼
Castbar instances[unit]:Reevaluate ──► Compat.GetCastingInfo(unit)
                             │  (UnitCastingInfo for name/texture/notInterruptible/spellID
                             │   + UnitCastingDuration for the timing object)
                             ▼
                       Castbar:Start(rec) ──► OnUpdate
                                                 │
                                                 ▼
                       d:GetTotalDuration / GetElapsedDuration / GetRemainingDuration
                       passed DIRECTLY (never via a Lua local) to
                       StatusBar:SetMinMaxValues / SetValue and
                       FontString:SetFormattedText. Both stacked StatusBars
                       (interruptible / uninterruptible) receive identical
                       calls; ApplyState alpha-curves whichever is visible
                       via C_CurveUtil.EvaluateColorValueFromBoolean on
                       the secret notInterruptible bool.
```

Each `IconGrid` instance emits its own `Ka0s_KickCD_GridLayout { unit, gridFrame, primaryIcon, width, height }` after every `Layout()` pass. Each `Castbar` instance listens, filters on `payload.unit`, and — only for its own unit's payload — re-anchors under the `PRIMARY` anchor mode (the primary icon button reference may have moved — read directly from the payload's `primaryIcon`, with a fallback to `NS:GetModule("IconGrid", true):GetPrimaryIcon` for the first tick after enable) and re-runs `Reskin` when `castbar.autoSize` is on (the grid frame's footprint may have changed — read from the payload's `gridFrame` / `width` / `height`). A focus instance ignores a target `GRID_LAYOUT` payload and vice versa.

## Simulated delivery

A simulation must reach exactly the handlers the client's own registration would, and no others (KickCD#38, the simulator's H3). `NS.DeliverEvent(event, ...)` (`core/Events.lua`) is that one deliver. It answers how many handlers ran.

**What it replays.** KickCD registers through two choke points, and both record into `NS.EventRoutes` at runtime: `NS.RegisterEventList` (`core/CoreSetup.lua`) records each AceEvent target once, in registration order, and `Util.NewUnitCastFilter` (`core/Util.lua`) records each per-(module, unit) cast filter once, when it is built. The record says who registered, never what is registered now. So `DeliverEvent` replays:

- for a `UNIT_SPELLCAST_*` event, every recorded filter that is **armed**, whose unit is the event's first payload argument and whose route map names the event, calling `module[method](module, event, unit, ...)` as the filter frame's `OnEvent` does;
- for every event, every recorded target AceEvent **still holds** the event for, calling the callable CallbackHandler stored as `fn(event, ...)`, the way its `Fire` calls it.

A stood-down addon therefore delivers nothing (every target unregistered, every filter disarmed) without `DeliverEvent` reading the latch, and a disabled focus unit's filters stay silent. A registration made through `NS.SafeRegisterEvent` directly is not in the list, so it is not a route and is not replayed. Each handler is pcall'd, so one that raises costs only itself; it still counts, and it writes one `Events` debug line naming the event and the error.

**Order.** The client dispatches an event's AceEvent targets in CallbackHandler's `pairs` order, which is unspecified. `DeliverEvent` uses registration order instead, which is deterministic. No KickCD event depends on the order between two of its handlers: each module's handler refreshes only that module's own state and frames, and cross-module effects travel on the message bus (`PLAYER_TARGET_CHANGED` reaches `IconGrid` and `Castbar`, and neither reads what the other's handler wrote).

**The registry read.** The still-registered check reads AceEvent's CallbackHandler registry, `LibStub("AceEvent-3.0").events.events[event][target]`. If that table is unreadable (a CallbackHandler that changed its shape), `DeliverEvent` answers 0 and writes `deliver: AceEvent registry unreadable` on the `Events` debug channel, once per session, rather than raising.

### The drivers' event sequences

Each simulator step is one driver call (`modules/SimDrivers.lua`, KC-07; `Setup` KC-08). The driver reads the world, edits it through the `NS.SimWorld` mutators, then fires these events through `NS.Sim:Fire`, in this order. "Per unit" means once for each of `target` then `focus` that shows the enemy, with the payload `(unit, castGUID, spellID)`. A refused step narrates one `[sim]` line and fires nothing.

| Kind | World edit | Events, in order | Refused (narration only) |
|---|---|---|---|
| `Setup {charges}` | `SetCharges(kick, charges)`: all ready, still off the GCD | `SPELL_UPDATE_CHARGES` | no kick tracked (detail only) |
| `Combat {on}` | `SetCombat`; the session's `simCombat` | `PLAYER_REGEN_DISABLED` (on) or `PLAYER_REGEN_ENABLED` (off) | - |
| `Target {enemy}` / `Focus {enemy\|nil}` | `SetUnit` | `PLAYER_TARGET_CHANGED` / `PLAYER_FOCUS_CHANGED` | - |
| `CastStart {enemy, spell, duration, uninterruptible?}` | `StartCast` | `UNIT_SPELLCAST_START` per unit | - |
| `ChannelStart` | `StartCast` (a channel) | `UNIT_SPELLCAST_CHANNEL_START` per unit | - |
| `EmpowerStart` (Retail only) | `StartCast` (a channel, empowered) | `UNIT_SPELLCAST_EMPOWER_START` per unit | - |
| `Interruptible {enemy}` | `SetInterruptible` | `UNIT_SPELLCAST_INTERRUPTIBLE` per unit (`_NOT_INTERRUPTIBLE` with `interruptible = false`) | no cast |
| `Delay {enemy}` | `DelayCast` (the end moves `PUSHBACK` = 1 story second later, at the pace) | `UNIT_SPELLCAST_DELAYED` per unit (a channel: `_CHANNEL_UPDATE`) | no cast (detail only) |
| `Kick {enemy}` | `StartCooldown` (15 s) or `UseCharge` (15 s recharge); `EndCast` | `UNIT_SPELLCAST_SUCCEEDED` (`player`), `SPELL_UPDATE_COOLDOWN`, `SPELL_UPDATE_CHARGES` (a charge spell), then `UNIT_SPELLCAST_INTERRUPTED` per unit and `UNIT_SPELLCAST_STOP` per unit (a channel: `_CHANNEL_STOP` alone) | no kick tracked; no cast; uninterruptible; on cooldown with no charge (`(Ns)` left); not usable |
| `Usable {usable}` | `SetUsable` on your kick and every rank of it | `SPELL_UPDATE_USABLE` | no kick tracked (detail only) |
| `PartyKick {member, enemy}` | `EndCast` | `UNIT_SPELLCAST_INTERRUPTED` per unit and `UNIT_SPELLCAST_STOP` per unit (a channel: `_CHANNEL_STOP` alone), after the `[sim]` line | no cast |
| `Complete {enemy}` | `EndCast` | `UNIT_SPELLCAST_SUCCEEDED` per unit, then `UNIT_SPELLCAST_STOP` (a channel: `_CHANNEL_STOP`) per unit | no cast (detail only) |
| `Cc {enemy}` | `StartCooldown` (30 s), `StartGcd` (1.5 s) | `UNIT_SPELLCAST_SUCCEEDED` (`player`), `SPELL_UPDATE_COOLDOWN` | no CC tracked; the CC on cooldown |
| `Die {enemy}` | `Kill`; `SetUnit(unit, nil)` for each unit showing it | `UNIT_SPELLCAST_STOP` (a channel: `_CHANNEL_STOP`) per unit while casting, then `PLAYER_TARGET_CHANGED` / `PLAYER_FOCUS_CHANGED` for each unit cleared | - |
| `Leave {member}` | - | `GROUP_ROSTER_UPDATE`, after the `[sim]` line: no KickCD handler, so it reaches 0, and the interference watch is not a route | - |
| `ItemUse` | `UseItem` (6 s, the stack one fewer) | `BAG_UPDATE_COOLDOWN`, `BAG_UPDATE_DELAYED`, before the `[sim]` line | no item tracked; not carried; on cooldown |
| `ItemGone` / `ItemBack` | `SetItemOwned` | `BAG_UPDATE_DELAYED` (a worn item: `PLAYER_EQUIPMENT_CHANGED`), before the `[sim]` line | no item tracked (detail only) |
| `Expire {spell = "kick"\|"cc"}` | `ClearCooldown` (the timer canceled, a charge spell back to full) | `SPELL_UPDATE_CHARGES` (a charge spell), `SPELL_UPDATE_COOLDOWN` | no spell tracked (detail only) |
| `Expire {spell = "item"}` | `ClearItemCooldown` | `BAG_UPDATE_COOLDOWN` | no item tracked (detail only) |

An empowered cast ends with `UNIT_SPELLCAST_EMPOWER_STOP` wherever the table says `_CHANNEL_STOP`.

Expiries that run out on their own (a cooldown, a recharge, the GCD, an item's cooldown) fire from `NS.Sim:After` timers the world scheduled: `SPELL_UPDATE_COOLDOWN`, with `SPELL_UPDATE_CHARGES` first for a recharge, and `BAG_UPDATE_COOLDOWN` for an item. A cast left to run ends on its own timer the same way, and a cast a `Delay` step pushed back re-arms that timer for the time left, so it ends at its new end.

## Lock and anchor

Each enabled unit's icon grid and cast bar instance has its own single anchor in `db.profile.units.<unit>.anchors`, always relative to UIParent — anchors are never link-resolved, so a linked focus still tracks its own independent position. `Util.SaveAnchor(frame)` snapshots `{ point, relativePoint, x, y }`; `Util.ApplyAnchor(frame, anchor)` restores it. `NS.Units.Anchor(unit, which)` / `.SetAnchor(unit, which, a)` are the read/write helpers (`core/Units.lua`). `Units` owns the anchors as named non-setting state (`architecture-§5`), and [schema.md](schema.md#named-non-setting-state) names every writer: the two drag-stops through `SetAnchor`, and `Helpers.ResetIconPosition` directly.

* `units.<unit>.anchors.icons` — that unit's icon grid saved position. Persisted by that instance's `IconGrid` `OnDragStop` and re-applied by `IconGrid:OnProfileChanged` / the General → "Reset position" button. `OnDragStop` also fires `Ka0s_KickCD_ConfigChanged { section = "general" }` so any future anchor-aware subscriber gets notified — today each IconGrid instance is the only consumer of its own anchor, but the message closes the contract.
* `units.<unit>.anchors.castbar` — that unit's cast bar saved position. Only consulted when `units.<unit>.castbar.anchorMode == "FREE"`. Under `"PRIMARY"` the bar is `SetPoint`'d to its OWN unit's icon grid primary icon button via the configured `(anchorPoint, castbarPoint, anchorOffsetX, anchorOffsetY)` tuple, the bar is locked from dragging regardless of `db.profile.locked`, and `Ka0s_KickCD_GridLayout` triggers re-anchoring whenever that unit's primary icon button reference changes (the listener filters on `payload.unit` before reading the payload's `gridFrame` / `primaryIcon` directly). The Castbar instance's `OnDragStop` symmetrically fires `Ka0s_KickCD_ConfigChanged { section = "castbar" }`.

Lock state lives in `db.profile.locked` and is shared addon-wide — one unlock/lock cycle moves every enabled unit's frames (see [ARCHITECTURE.md](ARCHITECTURE.md#invariants-worth-not-breaking)). `IconGrid:ApplyLock` and `Castbar:ApplyLock` flip `EnableMouse(true/false)` + `RegisterForDrag("LeftButton" or nothing)` per instance accordingly. The icon grid also flips per-icon `EnableMouse` based on `(locked AND icons.showTooltip)` so the hover-tooltip path lights up only while the grid frame isn't claiming the mouse for drag. Touch points:

- Settings → General → "Lock frame" checkbox writes `db.profile.locked` through `Store.Set` and fires `Ka0s_KickCD_ConfigChanged { section = "general" }`.
- Slash commands `/kcd lock | unlock | toggle` route through `Helpers.SetAndRefresh("locked", ...)` so they share the same write/notify/refresh path as the checkbox (and so an open General panel reflects the lock state immediately). When that path cannot take the write (the settings layer has not loaded, or a LibKa0s-less load has no composed `locked` row), they print "Settings layer not ready yet" and write nothing. There is no direct-write fallback.
- `IconGrid:OnConfigChanged` and `Castbar:OnConfigChanged` react to section `"general"` by calling `ApplyLock`.
- `IconGrid:ApplyLock` additionally toggles per-icon `EnableMouse` based on `(locked AND icons.showTooltip)` so the hover-tooltip path lights up only while the grid frame isn't claiming the mouse for drag.
- `Castbar:ApplyLock` additionally forces drag off whenever `castbar.anchorMode == "PRIMARY"`, regardless of the global lock — under that mode the bar's position is determined by the icon-grid anchor + offsets, not by dragging.
