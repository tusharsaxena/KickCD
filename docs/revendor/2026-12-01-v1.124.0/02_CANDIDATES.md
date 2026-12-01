# 02 Candidates (KickCD): LibKa0s v1.113.0 -> v1.124.0

Source: Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/inputs/discovery.json`, entry
`"addon": "KickCD"` (one scan, then one skeptic pass that refuted, corrected and added). Line numbers
below were re-verified against the tree after the re-vendor commit (RV124-KC).

## tipfollow: Tooltip minor 2 `PlaceOr` + `FollowGrowth` + `HideFor` for the icon spell tooltip

- **Library:** LibKa0s-Tooltip-1.0 minor 2 (v1.123.0, LK-124A). `libs/LibKa0s/Tooltip.lua` `lib.PlaceOr`
  (kind nil = `PlaceBeside(tip, el, group) or PlaceAttached(tip, el)`, then the attach-above fallback
  `SetPoint("BOTTOM", el, "TOP", 0, TIP_GAP)`, remembered for `Replace`), `lib.FollowGrowth` (Replace on
  each `OnSizeChanged` while `el` owns the shown tooltip, plus one next-frame pass; two `HookScript`s
  per tooltip, ever) and `lib.HideFor` (hide only while `owner` owns it). Docs:
  `LibKa0s/docs/api/Tooltip/version-2-docs.md`. The library CHANGELOG names "KickCD IconGrid_Render"
  among the wrappers this was extracted from.
- **Evidence (before):** `modules/IconGrid_Render.lua` held `TIP_MAJOR` and `TIP_GAP_FALLBACK`
  (:66-69), module-level owner state and a hand-built growth hook (`placedIcon`, `sizeHooked`,
  `replacing`, `onTipSizeChanged`, `hookTipSize`, :106-128), `placeIconTip` (PlaceBeside -> PlaceAttached
  -> ClearAllPoints + SetPoint, :130-144), `releaseIconTip` (:146-149) and an OnLeave that released and
  then hid only when `GetOwner() == self` (:434-443).
- **Change:** `placeIconTip` calls `Tip.PlaceOr(tip, btn, nil, group)` then `Tip.FollowGrowth(tip, btn)`
  when `type(Tip.PlaceOr) == "function"`; OnLeave becomes `Tip.HideFor(GameTooltip, self)`. The
  bespoke hook and owner state are deleted. A Tooltip 1 copy keeps the PlaceBeside / PlaceAttached /
  SetPoint chain and the GetOwner hide guard; no major at all keeps the relative point with
  `TIP_GAP_FALLBACK`.
- **User visible:** no (same placement); it gains the next-frame re-placement for a refill that lands
  before the first size event. **Effort:** S. **Risk:** low. **Both passes:** adopt.

## placespec: DragHandle place spec / unlock anchor (#120)

- **Library:** WidgetsDragHandle minor 18, Widgets minor 31, WidgetsDragPlace minor 1 (v1.123.0):
  `spec.place = { extent, grow[, side] }`. Docs: `LibKa0s/docs/api/Widgets/version-31.4.7.18.3.8.8.7.3.2.1-docs.md`.
- **Evidence:** `modules/IconGrid_Handle.lua` `anchorHandle` (SetPoint above `UnitLabel:FrameAbove` or
  the grid, re-run on every unlock) and `ApplyWidth(0)`; `modules/Castbar_Handle.lua` DragHandle,
  `ApplyWidth(0)` and the SetPoint above the label or bar, placed once at build.
- **Change:** pass `place = { extent = grid (or the cast bar), grow = <growth> }` to both
  `KW.DragHandle` calls and retire the hand-written anchoring.
- **User visible:** yes (the strip spans the display and follows its growth side). **Effort:** M.
  **Risk:** it collides with the label-above rule (UnitLabel:FrameAbove). **Discovery:** owner
  decision.

## Checked and not applicable (discovery's `notApplicable`)

Core.PixelSize (no `__PixelSize` read); the TooltipBlock major (KickCD writes into no tooltip it does
not own); Tooltip ShowLines / PlaceOr / HideFor on the Settings canvas rows (`settings/Spells_Rows.lua`,
out of the placement rule's scope; marginal value); O.IconChooser and IconBrowser 3 (no icon picker);
`shownWhen {all=}` (no AND case waiting); Header mark badge / crop / shown (no HeaderButtons); every
Feed surface (no Feed); the PageBanner fourth act (at most three acts used); `dock = "anchor"` test
strips (drag handles never show during a sim); DragHandle free drop / snap (same ruling as placespec);
ForeverDB (no spell cooldown or interrupt data); Verdict and Sim:Cover (gear-judging hosts); the
class-list seed contract, the Media dash icon, the kit `keybindThroughTab` mock and kit revisions 66/67;
the Item / Spots / vendx lookups; Core FollowColor standIn (already adopted, `core/CoreSetup.lua`).
