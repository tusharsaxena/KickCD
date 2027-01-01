# Cast bar module

`modules/Castbar.lua` is a **per-unit instance manager**: `instances[unit]` (`NS.Units.LIST` — `target`, `focus`) each own their own bar frame — `KickCDCastbar` for target, `KickCDCastbarFocus` for focus — showing that unit's cast/channel on a separately-anchored bar. `EnableUnit(unit)` / `DisableUnit(unit)` / `ReconcileUnits()` mirror `IconGrid`'s structure; `UNIT_SPELLCAST_*` registration is per-instance and unit-filtered through one cast-filter frame per instance, `Util.NewUnitCastFilter`, built on first enable and armed / disarmed thereafter rather than rebuilt (a focus instance's filter only fires for focus casts), so a disabled unit's instance doesn't listen to anything. A linked focus instance (`units.focus.link`, default on) renders with target's `castbar` styling table (`NS.Units.Castbar("focus")` resolves it) while keeping its own anchor position and its own identity-label text (the label's styling and on/off flag follow the link — see [module-map.md](module-map.md)). The lock state is shared with the icon grid (`db.profile.locked`) — one unlock/lock cycle moves every enabled unit's bar. While unlocked, each bar shows a placeholder preview when its unit isn't casting so it can be grabbed.

## Anchor modes

Two anchor modes (`units.<unit>.castbar.anchorMode`, resolved through `NS.Units.Castbar(unit)`):

- **FREE** — drag to position, persisted to `units.<unit>.anchors.castbar` (never link-resolved — position stays per-unit even for a linked focus). While unlocked in this mode the bar also carries a **drag strip** above it — `LibKa0s-Widgets-1.0`'s handle (`libs/LibKa0s/WidgetsDragHandle.lua`, built by `buildHandle` in `modules/Castbar_Handle.lua`): a gold-edged box labeled *Target castbar* / *Focus castbar* with a help mark, whose tooltip explains the grip (attached and centered above the strip, below it only without room above: the widget's own chrome placement, `PlaceAttached`, since AD-92-KC retired the beside-the-strip `tooltipPlace`) and whose right-click (on the strip or any mark) opens what the gear opens, the Units page on this bar's unit and its Cast bar entry (no `onRightClick`, so DragHandle minor 17 runs the gear's `settings`; SRC-KC-02). The strip reads `?`, settings, close from left to right (LibKa0s v1.107.0, DragHandle minor 15), in the window header's tints. The settings mark (a gear, LibKa0s#86) opens the Units page on this bar's unit and its Cast bar entry (`NS:OpenUnitSettings`, AF-STRIP-KC); its own tooltip says *Open settings*. The close mark (an X, `spec.onClose`, AF-STRIP-KC) turns **Enable cast bar** off for the unit whose settings govern this bar, through the page's own write, and keeps every other setting; for a linked Focus that is Target's switch, so it hides both bars, and its tooltip says so. Its tooltip names the switch and the `/kcd set units.<unit>.castbar.enabled true` line that brings the bar back. Where it sits and how wide it is are the library's (the DragHandle place spec, PS-KC, LibKa0s#120): centered `2px` above the bar's block (the bar's width, from a label parked on the bar's top to one under it, `NS.Util.FitHandleBlock`), as wide as the bar or its own natural width over a thin vertical one, and flipped under the bar while on top it would leave the screen; `Castbar.PlaceHandle` places it again on every drop, re-anchor, re-skin and label edit. It replaces the plain hint FontString the bar used to draw in the same spot, it is the only new affordance — the bar body still drags as it always did — and it is hidden in **PRIMARY** and while locked, exactly as that hint was. `dragAllowed(inst)` is the single predicate behind both the strip's visibility and the widget's own `canDrag` gate.
- **PRIMARY** — `SetPoint` against the SAME unit's icon grid primary icon button using the configured `(anchorPoint, castbarPoint, anchorOffsetX, anchorOffsetY)` tuple, both translated from the 13-option `<SIDE>_<ALIGN>` / `CENTER` form via the `SETPOINT_MAP` table in `modules/Castbar_Frame.lua` (legacy 9-point tokens like `TOPLEFT` / `BOTTOM` from older saved profiles still pass through unchanged). PRIMARY is the **default** anchor mode; defaults `anchorPoint = BOTTOM_LEFT` (the point on the primary icon), `castbarPoint = TOP_LEFT` (the point on the bar), `(0, -1)` offset → bar sits 1 px below the primary icon, left-aligned. Drag is forced off in this mode regardless of the global lock; the bar follows its unit's grid for free.

Each Castbar instance listens to `Ka0s_KickCD_GridLayout`, filters on `payload.unit`, and re-anchors when its own unit's primary icon button reference changes (e.g. when that unit's grid rebuilds against a new spec) — a focus instance ignores a target `GRID_LAYOUT` payload and vice versa. The payload's `primaryIcon` is cached verbatim, `nil` included: an empty grid announces `primaryIcon = nil` and releases its old button to the pool, so the cache drops it and a PRIMARY bar falls through to its grid frame (`resolvePrimaryIcon(inst) or resolveGridFrame(inst)` in `Castbar:ApplyAnchor`) rather than staying anchored to the released button. The same listener re-runs `Reskin` (the config-driven half of the CR-17 split) when `castbar.autoSize` is on so the bar's orientation-relevant dimension tracks its own unit's grid's actual visible footprint — `IconGrid:Layout` sizes the grid frame against `usedRows * usedCols` (the rectangular area occupied by the visible icons), not the configured `secondaryRows * secondaryCols` capacity, so disabling a spell shrinks the bar instead of leaving phantom width.

## Orientation

`HORIZONTAL` and `VERTICAL`. The "rotate by 90°" mental model is faked C-side — `Reskin` swaps which physical axis maps to width vs height, then drives `StatusBar:SetOrientation` and `SetReverseFill` so all per-frame texture-growth math stays C-side. Vertical mode also rotates the spark texture 90° so it reads as a horizontal slash across the fill edge.

`growDirection`'s option list depends on `orientation` (`RIGHT`/`LEFT` for horizontal, `UP`/`DOWN` for vertical) and is enforced via the schema row's `valueGate = "units.<unit>.castbar.orientation"` (the paths are per-unit, so the gate names the same unit's row). Switching orientation runs the schema row's onChange to rewrite `growDirection` to the canonical default for the new axis (`RIGHT` / `UP`) so an inconsistent pair can't linger after a flip.

## Visibility

Visibility is gated by **all** of: the master enable, the unit's own `units.<unit>.enabled` toggle, `units.<unit>.castbar.enabled`, and the unit's visibility mode (`NS.Units.VisibilityMode(unit)`: the unit's own `units.<unit>.visibility`, or `db.profile.visibility` on its default `general`; the icon grid reads the same answer — see [ARCHITECTURE.md](ARCHITECTURE.md#invariants-worth-not-breaking)). In `"in_combat"` mode the bar additionally requires the event-driven combat flag, read from `NS.State.inCombat` — `InCombatLockdown()` lags the regen events by a frame and isn't reliable, and the State module's combat listener (an AceEvent target) owns the flag mutation so the bar (and the IconGrid) only have to read. While unlocked, visibility is bypassed so the user can move the bar.

## `Reskin` vs `RenderCast` split

Config-driven work — orientation, frame size, child anchors, font lookups, backdrop tables, spark rotation — lives in `Castbar:Reskin` (its own file, `modules/Castbar_Skin.lua`), called from `OnConfigChanged` / `OnGridLayout` (auto-size mode) / `OnProfileChanged` / `EnableUnit`. Cast-record-driven work — set texture, set name, seed bar values, run `ApplyState` — lives in `Castbar:RenderCast(rec)`, called from `Start`. The hot path (cast start) doesn't recompute orientation or fonts.

### Inside `Reskin`: structural vs color

`Reskin` is itself two halves, because the two have very different costs and very different trigger rates:

| Half | Does | Runs |
|---|---|---|
| `ReskinStructure` | frame size (incl. auto-size against the unit's grid), orientation + reverse fill, icon/bar inset split, spark size + rotation + anchor, font load, text anchoring and show/hide, per-state border **backdrops** (`SetBackdrop` — a fresh table plus a texture load) | only when its signature moves |
| `ReskinColors` | per-state background colors, status-bar textures + colors, border **tints**, the shared time-text color | every call |

The guard is a signature over exactly the config fields the structural half reads, cached on `inst.structureSig`. A color-picker drag commits every 50 ms; without the guard each commit re-ran ~40 structural widget calls that no color can affect (F-015).

`ReskinStructure` itself is now a short orchestrator: it resolves the bar dimensions (`resolveBarSize`), takes the signature, and then delegates the actual widget work to file-local helpers — `applyBarGeometry`, `applyIconLayout`, `applySpark`, `applyLabelFonts`, `applyLabelPlacement`, plus `applyBorderBackdrop` per state. **The config reads live in those helpers, not in `ReskinStructure`**, which is what matters for the rule below.

Two things the guard has to get right, both covered by `tests/test_castbar_skin.lua`:

- **The signature folds in the *resolved* dimensions, not the raw config.** With `castbar.autoSize` on, the bar's long axis tracks the icon grid's footprint, which moves on `Ka0s_KickCD_GridLayout` while the config table sits perfectly still. Signing the raw config would freeze auto-size.
- **`EnableUnit` passes `force = true`.** `EnsureFrame` may have just built fresh widgets with no geometry at all, while the instance can still carry a matching signature from before it was disabled.

**The skin's three media picks (KC-03 of the 2026-10-29 skinning rollout).** The bar never reads its font, bar texture or border style straight from the config: `Castbar.LabelFont`, `Castbar.BarTexture` and `Castbar.BorderStyle` answer each as drawn, `NS.SkinResolve` of the skin's token (`hud.font`, `bar.texture`, `icon.borderStyle`) while its "Use the skin's ..." companion is set and the stored pick otherwise (the face is the stored pick while the Scope's Ignore fonts is on, LibKa0s v1.81.0); `Castbar.BorderSize` answers the border's thickness the same way from `icon.borderSize` (KC-A1: the border follows the skin's icon family, because `bar.borderStyle` was `None` in every skin then and left the cast bar with no edge). The signature signs those **resolved** keys, so a skin switch, a font or texture override or a companion toggle moves it although no stored pick did; `Castbar:OnSkinLooksChanged` (`modules/Castbar_Events.lua`) re-runs `Reskin` on every instance after the library resolves a new look, and does nothing while the addon stands down. The name, time, background and border colors follow too, through `NS.SkinHudColor` and their own companions; only the sizes, but for the border thickness, and the two state fill colors stay stored ([ARCHITECTURE.md → Skins](ARCHITECTURE.md#skins)).

**If you add a config read anywhere under the structural half — `ReskinStructure` itself or any of the `apply*` helpers it calls — add the field to `structureSignature` in the same edit** — otherwise the new setting silently does nothing until some other structural field happens to move.

`nameText`'s color is in neither half: it's per-state and applied in `ApplyState` through curve-evaluated channels, because the `notInterruptible` flag that selects it can be secret in combat.

**Colors, shadow and gloss on the skin (FS-KC-FLIP, FS-KC-FIX).** The background, border, spell name and cast time draw through `NS.SkinHudColor`, the skin's while their "Use the skin's color" box is ticked; the fills stay the stored yellow and red, because the hue says whether the cast can be kicked. Both texts take `S.HudFont` in `applyLabelFonts`, and `Castbar.ShadowKey` signs `S.HudShadow`'s answers into the signature, because `S.HudFont` is not recorded and the structural half is its only path. `ReskinColors` calls `S.BarGloss` on both stacked bars with each state's texture companion.

`Castbar:onUpdate` is similarly minimal: `SetMinMaxValues` is hoisted to `Start` / `OnCastDelayed` (the duration's max only changes on those events), and `cfg().showTime` is cached on `current.showTime` at cast start so the per-frame loop is just two `SetValue` calls plus a conditional `SetFormattedText`.

**Don't push config-driven work back into `Start` or per-frame work** — that was the pre-CR-10/CR-17 shape and it was wasteful.

## Why a fresh module instead of restyling Blizzard's

The original implementation broke in 12.0 because `UnitCastingInfo` positions 4–5 (`startTimeMS` / `endTimeMS`) come back as secret values in tainted scope for casts the player can interrupt with a protected interrupt. Arithmetic / compare / format / `tostring` on a secret raises a Lua error, so an `OnUpdate` doing `(GetTime() - startSec) / (endSec - startSec)` blows up the moment combat opens against an interruptable target.

## The key API: `UnitCastingDuration` / `UnitChannelDuration`

These return a `CastingDuration` object whose `:GetTotalDuration()` / `:GetElapsedDuration()` / `:GetRemainingDuration()` / `:GetStartTime()` / `:GetEndTime()` methods supply the timing primitives. This is structurally similar to the `CooldownDuration` object KickCD already uses in `modules/Cooldowns.lua` — and **subject to the same secret-in-combat protection**. The methods *do* return secret-tainted numbers in combat for protected casts. The trick is identical to the cooldown pattern: never bind the return to a Lua local; pass the method call **directly as an argument** to a Blizzard C method that accepts secret args.

The Compat shim funnels both UnitCastingInfo (for `name` / `texture` / `notInterruptible` / `spellID`) and UnitCastingDuration (for the timing object) into a single record:

```
{ name, texture, spellID, notInterruptible, isChannel, duration }
```

The OnUpdate loop drives the bar by passing the duration methods *as arguments* to Blizzard C methods:

```lua
frame.bar:SetMinMaxValues(0, d:GetTotalDuration())
if current.isChannel then
    frame.bar:SetValue(d:GetRemainingDuration())   -- drains total → 0
else
    frame.bar:SetValue(d:GetElapsedDuration())     -- fills 0 → total
end
frame.timeText:SetFormattedText(
    "%.1f / %.1f", d:GetRemainingDuration(), d:GetTotalDuration())
```

`SetMinMaxValues`, `SetValue`, and `SetFormattedText` all accept secret args without erroring; the format string is interpreted C-side. **No `local total = d:GetTotalDuration()` followed by `if total > 0` anywhere** — that's the four-iteration trap.

**End-of-cast detection lives in events, not OnUpdate.** `if remaining <= 0 then Stop() end` would be a secret comparison and would error. Stop happens on `UNIT_SPELLCAST_STOP` / `_FAILED` / `_INTERRUPTED` / `_CHANNEL_STOP` / `_EMPOWER_STOP`, registered per instance on its cast filter so each instance only sees its own unit's events.

**The full route map** (`CASTBAR_CAST_ROUTES`, file scope in `modules/Castbar.lua`; the handlers it names are defined in `modules/Castbar_Events.lua`): `START` → `OnCastStart`; `CHANNEL_START` and `EMPOWER_START` → `OnChannelStart`; `STOP` / `FAILED` / `INTERRUPTED` / `CHANNEL_STOP` / `EMPOWER_STOP` → `OnCastStop`; `DELAYED` / `CHANNEL_UPDATE` / `EMPOWER_UPDATE` → `OnCastDelayed`; `INTERRUPTIBLE` / `NOT_INTERRUPTIBLE` → `OnInterruptibilityChanged`. An empowered cast (Evoker) reports through `UnitChannelInfo`, so `OnChannelStart` reads it with `Compat.GetChannelInfo` and renders it as a channel — see [midnight-quirks.md](midnight-quirks.md) (the vendored catalog's `UNIT_SPELLCAST_EMPOWER_*` entry).

**The spark uses a static anchor, not per-frame arithmetic.** Computing `frame.spark:SetPoint("CENTER", frame.bar, "LEFT", barWidth * (elapsed / total), 0)` would error on the `elapsed / total` division. Instead, anchor once in `Reskin` to `frame.bar.interruptible:GetStatusBarTexture()`'s fill edge (RIGHT for HORIZONTAL non-reverse, LEFT for HORIZONTAL reverse, TOP / BOTTOM for the VERTICAL pair) — Blizzard reanchors the inner status texture C-side as the bar value changes, so the spark follows the fill edge automatically for both casts (texture grows toward the fill edge) and channels (texture shrinks away from it).

## Secret-tainted name / texture / notInterruptible

**`name` and `texture` may themselves be secret in combat for protected casts.** Pass them through to `FontString:SetText` and `Texture:SetTexture` anyway — those C methods accept secret args without erroring (Blizzard's protection is on arithmetic, not on UI render calls). Do **not** call `tostring(name)`, `:format("...", name)`, `if name == "..." then`, or any operation that'd treat the value as data — same secret-value guard the original Castbar tripped on `endTimeMS`.

**`notInterruptible` is a secret boolean.** It stays plain on non-protected casts but is secret in the same scenario `name` / `texture` are. Don't compare or `not` it — only feed it to `C_CurveUtil.EvaluateColorValueFromBoolean(secretBool, valueIfTrue, valueIfFalse)`, which is a Blizzard secure function that accepts a (possibly secret) boolean and a pair of plain values, returning whichever matches. The plain-after-flip invariant is documented in [midnight-quirks.md](midnight-quirks.md#plain-after-flip-invariant).

**Friendly-target override.** The raw `notInterruptible` from `UnitCastingInfo` reports whether the spell is *flagged* uninterruptible (whether spell-interrupt mechanics work on it at all). It does **not** consider whether *you* can practically interrupt the cast — you can't interrupt yourself, you can't interrupt friendlies, regardless of the flag. `Compat.GetCastingInfo` / `Compat.GetChannelInfo` route the flag through a Compat-internal `effectiveNotInterruptible(unit, raw)` helper that overrides the value to `true` (force "uninterruptible" visuals) when `UnitCanAttack("player", unit)` is false. This is why a mount cast on yourself colors red even though `UnitCastingInfo.notInterruptible` is `false` — the mount's API flag says "interruptible" (because Counterspell would work on you in PvP), but from the user's perspective the cast is non-interruptable. The helper is `local` inside `core/Compat.lua`; consumers always go through `GetCastingInfo` / `GetChannelInfo`.

## Stacked dual widgets

KickCD renders distinct visuals for interruptible vs uninterruptible casts. The cast bar carries **stacked dual widgets** for everything that can't be expressed as a scalar curve evaluation:

- `frame.bgInterruptible` / `frame.bgUninterruptible` — two BACKGROUND textures, alpha-switched.
- `frame.bar.interruptible` / `frame.bar.uninterruptible` — two `StatusBar`s at identical anchors. OnUpdate calls `SetMinMaxValues` / `SetValue` on **both**, so their inner status textures track together; only one is alpha-visible at a time.
- `frame.borderInterruptible` / `frame.borderUninterruptible` — two `BackdropTemplate` frames with their own LSM border textures, edge sizes, and colors. Border show toggles fold *into* the curve params (passing `0` for the off side) rather than as a multiplier afterwards — multiplying a secret curve result would error.
- `frame.nameText` (single `FontString`) — color is per-state but a single FontString suffices because we curve-evaluate each RGBA channel separately and pass all four results directly to `SetTextColor(r, g, b, a)`.

Each curve evaluation looks like:

```lua
frame.barInterruptible:SetAlpha(C_CurveUtil.EvaluateColorValueFromBoolean(
    current.notInterruptible, 0, 1))   -- visible when interruptible
frame.barUninterruptible:SetAlpha(C_CurveUtil.EvaluateColorValueFromBoolean(
    current.notInterruptible, 1, 0))   -- visible when uninterruptible
```

The result of `EvaluateColorValueFromBoolean` may itself be secret-tainted; pass it directly to `SetAlpha` / `SetTextColor` and never bind to a Lua local. Same rule as the duration object's methods — Blizzard C methods accept secret args; Lua arithmetic does not.

Texture differentiation between states (different statusbar textures, different LSM border edge files) genuinely requires two stacked widgets — the texture *path* is a string, not a number, and there's no way to curve-switch a string. Color / alpha / thickness / show-toggle differentiation only needs the curve evaluator and folds into the same widget.

## Spell-name truncate cap

`castbar.nameTruncate` (0 = unlimited) trims the spell-name string in `truncateName` before handing it to `FontString:SetText`. The cap counts characters (UTF-8 lead bytes, via the file-local `utf8Prefix`), not bytes: a name of exactly the cap is never cut whatever its byte length, a cut never splits a code point, and the clipped name gains a trailing `…`. The helper short-circuits via `issecretvalue` — secret-tainted names pass through verbatim to `SetText` (which is C-side safe), losing the truncation for that frame rather than throwing. `OnConfigChanged`'s `castbar` branch re-runs `RenderCast(current)` mid-cast so a config change (truncate cap, `showName`, `iconSize` toggle, …) takes effect immediately without waiting for the next cast.

## Anti-patterns explicitly avoided

Each one was tried and broke; don't repeat:

- Reading `startTimeMS` / `endTimeMS` from `UnitCastingInfo` and doing `(now - start) / (end - start)` arithmetic. (The original v0.1 Castbar bug.)
- Sourcing `castTime` from `C_Spell.GetSpellInfo(spellID)` for a fallback timeline. The whole returned table is tainted.
- Binding `CastingDuration:Get…Duration()` returns to a Lua local for `if x > 0` / `x / y` / `x <= 0`. Pass the method calls as arguments only.
- Computing the spark position from `barWidth * (elapsed / total)`. Anchor to `bar:GetStatusBarTexture():RIGHT` and let Blizzard reposition C-side.
- Detecting end-of-cast in OnUpdate via `if remaining <= 0`. Use `UNIT_SPELLCAST_STOP` and friends.
- `tonumber` / `tostring` / `+0` / `securecallfunction` "detox" of secret values — see `core/Compat.lua`, the *Cast / channel info (target cast bar)* comment block.
- Using `CastingBarFrameTemplate` and pointing it at `"target"`. Its built-in `OnUpdate` does `GetTime() < self.maxValue`, which becomes `GetTime() < <secret>` and errors once the addon sets `maxValue` from a secret `endTime`.
- Restyling `TargetFrameSpellBar` (the default UI cast bar) instead of building a fresh frame.
- Gating `name` / `texture` / `notInterruptible` with `issecretvalue` and replacing with placeholders. They may be secret, but `Texture:SetTexture` / `FontString:SetText` / `C_CurveUtil.EvaluateColorValueFromBoolean` accept secret args without erroring — gating just makes the bar look worse for no benefit.
