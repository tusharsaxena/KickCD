# Closed message bus

All inter-module communication uses `AceEvent`-style messages with a fixed name set. New entries belong here, in module headers, and in [data-flow.md](data-flow.md). **Don't invent new messages without a reason** — the closed list is what keeps cross-module coupling auditable.

## The five messages

Declared once, in `NS.MSG` (`core/Constants.lua`), and every call site reads the constant rather than typing the name. The key is the SCREAMING_SNAKE form of the PascalCase `<Event>` below (`NS.MSG.SPELL_STATE` is `Ka0s_KickCD_SpellState`, `NS.MSG.GRID_LAYOUT` is `Ka0s_KickCD_GridLayout`, and so on). The table is wrapped in `LibKa0s-Bus-1.0`'s `Catalog`, which validates the names at load and makes a read of an undeclared key raise at the call site; with the library absent it is the plain table. Until LibKa0s v1.55.0 the wire names were SCREAMING_SNAKE (`Ka0s_KickCD_SPELL_STATE`); nothing outside KickCD listened for them.

| Message | Sender | Listeners | Payload |
|---|---|---|---|
| `Ka0s_KickCD_SpellState` | `Cooldowns:Rebuild` / `Refresh` | `IconGrid` | `{ spellID, ready, isActive, cdObject, chargeCdObject, charges, count, rebuild }` — for a tracked item `spellID` carries its `"item:N"` key (`core/Items.lua`, KickCD#5) and `chargeCdObject` / `charges` are nil, and `count` is the carried count (SC-31; nil for a spell) |
| `Ka0s_KickCD_ConfigChanged` | `settings/Panel.lua Helpers.FireConfigChanged` — the single emitter. Its callers: the schema seam's `announce` in `settings/SchemaSetup.lua` (every schema-row write through `NS.Settings.Store.Set`, including `/kcd lock|unlock|toggle` and the Focus `units.focus.link` row → `units`); the seam's `announceBatch` (a `Store.SetMany` sends each section once when it ends, so "Copy from Target" sends `icons`, `castbar`, `label` and `units` once each, not once per row); `core/KickCD.lua` (the slash spells commit); `settings/Panel_Render.lua Helpers.ResetIconPosition`; `settings/Spells.lua` (throttled editor commits); `modules/IconGrid.lua onDragStop` (anchor save → `general`); `modules/Castbar_Frame.lua onDragStop` (anchor save → `castbar`) | `IconGrid`, `Cooldowns`, `Castbar`, `UnitLabel`, `settings/Spells.lua` | `{ section = "general"\|"icons"\|"castbar"\|"label"\|"spells"\|"units", inPlace = true\|nil }` |
| `Ka0s_KickCD_ProfileChanged` | `core/Database.lua`'s file-local `fireProfileChanged` — the single emitter. Its callers: `Database:OnProfileChanged` (AceDB callback for `OnProfileChanged` / `Copied` / `Reset`; `newProfileKey` is the profile active afterwards, which a copy and a reset leave unchanged, never the copy's source) and `Database:ResetAllSpells` (in-place re-seed of every spec, no AceDB swap) | `IconGrid`, `Cooldowns`, `Castbar`, `UnitLabel`, `settings/Spells.lua` | `{ newProfileKey }` |
| `Ka0s_KickCD_GridLayout` | `IconGrid:Layout` (every pass, including the empty-list case — one instance per unit, `IconGrid`'s target and focus instance managers each fire their own) | `Castbar`, `UnitLabel` | `{ unit, gridFrame, primaryIcon, width, height }` |
| `Ka0s_KickCD_CombatState` | `core/State.lua` combat listener (the only `PLAYER_REGEN_*` registration in the addon) | `IconGrid`, `Castbar` | `{ inCombat }` |

## `Ka0s_KickCD_SpellState` payload

`rebuild` is `true` on the publishes `Cooldowns:Rebuild` sends and absent from `Refresh`'s. It is a constant field on a table literal that is built anyway, so it costs no allocation, and it exists for the perf probe alone: `IconGrid:OnSpellState` passes `rebuildEmit` or `stateEmit` as its observed parent from it, so a capture that saw a Rebuild reports `spellState` as observed inside two parents instead of claiming `stateEmit` for every call ([performance.md](performance.md#the-buckets)). No rendering decision reads it.

`cdObject` is the secret-aware `CooldownDuration` handle from `C_Spell.GetSpellCooldownDuration`, non-nil whenever the legacy `isActive` flag is true (real CD or just-GCD; the IconGrid disambiguates downstream). `chargeCdObject` is a separate handle on the same API, set when the spell has charges and at least one is missing while `isActive=false` — i.e. a recharge timer is ticking but the spell is still castable. The IconGrid renders the recharge swipe + countdown text from `chargeCdObject` without applying the cooldown alpha/tint (the spell IS castable; `state.ready` stays true).

Both handles can be:

- Passed to `Cooldown:SetCooldownFromDurationObject` for the swipe.
- Passed to `FontString:SetFormattedText("%.1f", cdObj:GetRemainingDuration())` for countdown text.
- Evaluated against a `C_CurveUtil.CreateCurve` / `CreateColorCurve` via `cdObj:EvaluateRemainingDuration(curve)` to produce alpha / color values that ride through `Frame:SetAlphaFromBoolean(true, alpha, 0)` and `Texture:SetVertexColor(color:GetRGB())`.

The legacy `start` / `duration` raw timings are NOT in the payload precisely because they go secret in combat for every watched spell and break arithmetic in tainted scope. **`cdObject:GetRemainingDuration()` is also secret in combat** — only ever pass it directly to a C method as an argument; never hold it in a Lua local for compare / format / tostring. The full secret-value rules live in [midnight-quirks.md](midnight-quirks.md).

The GCD-vs-real-CD visual filter lives entirely in `modules/IconGrid_Render.lua` as a step-shaped alpha/tint curve evaluated C-side: `UNIT_SPELLCAST_SUCCEEDED` is suppressed for protected interrupts (Mind Freeze, Pummel, Kick, …) so a cast-event tracker would never flip the primary icon's state — the curve sidesteps that by reading the cooldown's total length only inside Blizzard's curve evaluator.

A separate `gcdSuppressCurve` (also built in `IconGrid.BuildCurves`) drives the cooldown swipe + countdown text alpha when the instance's `icons.suppressGCDSwipe` (`units.<unit>.icons.suppressGCDSwipe`, resolved via `NS.Units.Icons(unit)`) is on. Same shape as the alpha/tint curves, and read the same way — against the cooldown's **total** length via `:EvaluateTotalDuration`, 0 below `GCD_UPPER`, 1 above — fed through `Frame:SetAlphaFromBoolean(true, value, 0)` on the cooldown frame and the cooldownText FontString. Default-on; users can flip it off in Units > Icons > Appearance (*States*). Since KickCD#9 every curve here is re-evaluated by the shared 0.1 s ticker (`modules/IconGrid_Ticker.lua`) from a freshly fetched handle, not on each `Ka0s_KickCD_SpellState`, which now fires only when the plain state moves. The ticker's branch-1 pass reads the plain `Compat.GetSpellCooldown` `isActive` boolean first, so SPELL_UPDATE_COOLDOWN's lag doesn't leave the text stuck at "0.0" after the cooldown ends; the chargeCdObject path re-fetches through `Cooldowns.RechargeHandle` instead.

### The read-only pull on rebuild

`IconGrid` also reads Cooldowns' current state directly, once per icon, when `BuildActiveList` seeds a rebuilt icon: `Cooldowns:StateFor(spellID)` returns the `watched` entry (the payload's fields) or nil. It is a **query, not a second sender** (architecture-§4): nothing is emitted, and the caller must not mutate the table, because `Refresh` diffs the next poll against it. It exists because both modules rebuild on the same client events and CallbackHandler dispatches them in `pairs` order, so the `SPELL_STATE` a `Cooldowns:Rebuild` emits can reach the pool IconGrid releases a moment later. Detail in [icon-grid.md](icon-grid.md#seeding-a-rebuilt-icon).

### Spell-disappeared sentinel

When `Cooldowns:Refresh` finds a previously-watched `spellID` no longer available (pet dismissed, talent untrained, encounter mechanic suppresses the spell), it emits one final `Ka0s_KickCD_SpellState` with `ready = false, isActive = false, cdObject = nil, chargeCdObject = nil, charges = nil` and drops the id from its `watched` table. The IconGrid's `OnSpellState` no-cdObject branch already renders ready visuals correctly for this payload; the next `Rebuild` (fired by `SPELLS_CHANGED` / `TRAIT_CONFIG_UPDATED`, both of which fire on the same triggers) trims the now-orphaned icon out of `ordered[]`. Without the sentinel the icon would linger with the last-known state until a `/reload`.

## `Ka0s_KickCD_ConfigChanged` payload

Section-keyed for cheap dispatch. `Cooldowns` only acts on `"general"` (master enable) and `"spells"` (rebuild watched list); `IconGrid` acts on `"general"` / `"icons"` / `"spells"` / `"units"`; `Castbar` acts on `"general"` / `"castbar"` / `"units"`; `UnitLabel` re-applies on any section (it has no state of its own beyond what a re-`Apply` recomputes); the Spells panel filters on `"spells"` and skips a payload carrying `inPlace = true`: its own enable check and category dropdown, which the row has already drawn, so only the HUD re-reads the list (the 2026-12-19 perf run's fix 1; every other subscriber ignores the flag). The `"label"` section is emitted by every `settings/Label.lua` schema-row write. There is no `"debug"` section — the debug enabled-flag is the session-only `NS.State.debug` (never in SavedVariables), toggled via `DebugLog:SetEnabled` / `/kcd debug on|off|toggle`, and it does **not** broadcast on the bus at all, so flipping it never cascades into a `Cooldowns:Rebuild` / `IconGrid` relayout.

The `"units"` section (target/focus dual tracking) covers per-unit `enabled` toggles and the focus `link` row, which "Copy from Target" writes last. `IconGrid`/`Castbar` react by calling their `ReconcileUnits()` (enabling/disabling the affected unit's instance), and `UnitLabel` re-applies the identity label; it is a section value on the existing payload shape, not a new message.

**`"units"` is an appearance-affecting section, not just a lifecycle one** — and treating it as lifecycle-only is a live bug source. Because `NS.Units.Icons` / `.Castbar` are link-aware, flipping `units.focus.link` changes which table a unit resolves to *without any `icons.*` / `castbar.*` value moving*. Anything derived from a resolved appearance table must therefore be rebuilt on `"units"` as well as on its own section: `IconGrid` rebuilds its per-unit alpha/tint curves, and `Castbar` re-skins. A regression shipped because `IconGrid` did this for `"icons"` only, leaving an unlinked focus rendering with target's alpha and tint. If you add per-unit derived state, wire it into **both** sections.

## `Ka0s_KickCD_GridLayout` payload

`IconGrid:Layout` fires `{ unit, gridFrame, primaryIcon, width, height }` after every layout pass, once per enabled unit instance (target and/or focus each have their own `IconGrid:Layout` call site inside their instance). `unit` is `"target"` or `"focus"`; `gridFrame` is that unit's parent frame (`KickCDIconGrid` for target, `KickCDIconGridFocus` for focus); `primaryIcon` is the first laid-out icon button or `nil` when the active spell list is empty; `width` / `height` are the post-layout bounding box of that unit's grid.

Subscribers today are `Castbar:OnGridLayout` and `UnitLabel:OnGridLayout` (and, only while a simulation runs, the simulation strips, `modules/SimStrip.lua`, which re-dock on it and on `CONFIG_CHANGED` through their own bus target, AD-88-KC). `Castbar` filters on `payload.unit` and resolves its own same-unit instance (`instances[payload.unit]`) before acting; `UnitLabel` skips the filter and just re-runs the cheap `ApplyAll()` across every unit. Filtering subscribers — a target-instance cast bar ignores a focus-instance `GRID_LAYOUT` and vice versa — then prefer the payload over reaching back through `NS:GetModule("IconGrid", true):GetGridFrame` / `:GetPrimaryIcon`. The Castbar uses this to re-anchor under `castbar.anchorMode = "PRIMARY"` (the primary icon button reference may have moved when the grid rebuilds against a new spec) and to re-run `Castbar:Reskin` (and `RenderCast` when a cast is active) when `castbar.autoSize` is on (the grid frame's footprint may have changed). Public accessors `IconGrid:GetGridFrame` / `:GetPrimaryIcon` remain available via `NS:GetModule("IconGrid", true)` for callers that haven't yet adopted the payload form (default to the target instance when no `unit` arg is given).

**Deviation recorded as intentional** (per CLAUDE.md's flag-deviations rule): `GRID_LAYOUT` gaining the `unit` field is an additive payload change within the closed five-message bus, not a new message — the alternative (a `Ka0s_KickCD_GridLayoutFocus` sibling message) would have doubled the bus surface for no dispatch benefit, since every subscriber already needs to branch on which instance the payload is for.

## `Ka0s_KickCD_CombatState` payload

`core/State.lua`'s combat listener (an AceEvent target armed from `NS:OnInitialize`) is the only registration in the addon of `PLAYER_REGEN_DISABLED` / `PLAYER_REGEN_ENABLED`. It writes `NS.State.inCombat`, then fires `Ka0s_KickCD_CombatState` so `IconGrid` and `Castbar` see an explicit ordered transition signal — the flag write is guaranteed to land before any subscriber's handler runs, instead of relying on TOC-load-order to ensure the listener's registration happened before each module's. The same message also fires on `PLAYER_LOGIN` (after the initial `InCombatLockdown()` seed).

Payload `{ inCombat }` carries the freshly-written flag value, but subscribers typically read `NS.State.inCombat` directly (the same source `shouldBeVisible` / `isVisible` use elsewhere) rather than trusting the payload, so the two reads stay in lockstep.

## Adding or removing a message

Adding a message means updating:

1. The source emitter — the table above is sender-authoritative, and a message has exactly ONE owning module (`architecture-§4`). A second module wanting to announce is not a judgment call to be justified: give the message a named emitter in its owning file — `settings/Panel.lua`'s `Helpers.FireConfigChanged`, `core/Database.lua`'s `fireProfileChanged` — and have every announcing path call that. Those two messages each have exactly one `SendMessage` site as a result. `Ka0s_KickCD_SpellState` (three) and `Ka0s_KickCD_GridLayout` (two) still have several, but all of them sit inside the one module that owns the message, which is what the rule requires; a cross-module `SendMessage` is the defect.
2. Every consumer that reacts to it.
3. The table above (sender, listeners, payload).
4. The relevant module header comment.
5. The `CLAUDE.md` "Hard rules" pointer if the new message has cross-module rules attached.
