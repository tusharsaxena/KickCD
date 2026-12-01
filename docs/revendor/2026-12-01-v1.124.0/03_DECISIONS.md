# 03 Decisions (KickCD): LibKa0s v1.113.0 -> v1.124.0

Pre-decided by Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/00_PLAN.md` ("Owner rulings",
asked upfront on 2026-12-01, and the lead's detail rulings). No interview, and no issues are filed
(owner rulings of 2026-11-06 and 2026-12-01).

| Candidate | Decision | Ruling | Item | Reason |
|---|---|---|---|---|
| tipfollow | **Adopted** | Clear-win adoptions: the lead adopts every candidate both discovery passes rated `adopt` | RV124A-KC | A like-for-like replacement of the module's own place-or-attach wrapper, growth hook and owner-checked hide, by the library surface extracted from this very code. Re-verified on the v1.124.0 tree: `PlaceOr` runs the same three-step chain and fallback, `owns()` is the same `rawequal(GetOwner())` test, and the existing placement and growth characterization cases pass unchanged. Feature-detected (`type(Tip.PlaceOr) == "function"`) so a Tooltip 1 copy keeps the old chain. |
| placespec | **Adopted** | DragHandle place spec (#120): adopt in all six (AbsorbTracker, AuraMaster, ConsumableMaster, KickCD, RangeMaster, QuickComms) | PS-KC | Owner ruling. Lead detail: `place = { extent = <frame>, grow = <growth> }`, no `onDrop` and no snap, so the addon's own save path keeps saving the point; every host move path calls `handle:Place()`; keep all three strip marks (AF-STRIP-AT); re-pin the draghandle and strip cases that move. |

### PS-KC: how the rulings were applied

- **The extent is a block, not the grid or bar frame.** The place spec takes one extent and anchors
  the strip to that extent's edge. KickCD's strip has hung above the unit label since the owner's
  2026-09-21 overlap ruling, and discovery flagged that `extent = grid` would lay the strip over the
  label (and, for a grid growing up or a flip, over the anchored cast bar under the primary). The
  library's own contract says the extent is "the whole visible block, not one element", so each
  display gets an empty child frame (`NS.Util.NewHandleBlock` / `FitHandleBlock`) spanning the
  display's width and, vertically, the label above or below it and a grid's anchored cast bar above
  or below the primary. It is anchored (live), and which regions bound it is re-fitted on every
  `PlaceHandle`. This honours both the ruling (the display is the extent; the strip spans it) and the
  label rule, with no host SetPoint or width code on the strip.
- **grow.** The grid's: secondaries anchored `TOP_*` grow up, `BOTTOM_*` down, otherwise
  `secondaryGrow` (default `down_right`, on top). The cast bar passes no `grow` (a bar does not grow;
  its fill direction is not a growth), so its strip is on top.
- **Sim strip.** Docked `dock = "anchor"` on the drag strip, per the lead's PS-* ruling. Discovery
  listed the anchor dock as not applicable because the drag strips never show during a session; that
  is no obstacle, because a hidden handle leaves its slot to the docked strip, so the sim strip sits
  where the drag strip would, beyond the block. Its `clear` frames are retired with `dock = "hud"`.
  SimStrip forces each place through the module's `PlaceHandle`, because the drag strip stays hidden.
- **Move paths.** `IconGrid:PlaceHandle` runs from the drop, every layout pass, the scale pass,
  ApplyLock (lock, label, icon, general, units and profile edits) and a cast bar edit;
  `Castbar.PlaceHandle` from the drop, ApplyAnchor (position, config, profile, grid layout), every
  re-skin, ApplyLock and a label edit. A locked pass places nothing (perf unchanged).
- **Stacking constants.** KickCD has no stacking constant like AbsorbTracker's `HANDLE_ROOM`; the
  sim strip's own `GAP = 2` is retired (the anchor dock spends `DRAG_HANDLE.GAP`). The default grid
  (CENTER, y -180) has room on top, so no default strip flips; a case pins it.
- **Marks.** All three (`?`, settings, X) kept (AF-STRIP-KC). `onClose` stays: the X is optional on
  a HUD anchor from DragHandle 18, not retired.

Declined: none for KickCD (`plan-data/declined.tsv` lists no KickCD row). The surfaces in
`02_CANDIDATES.md` → *Checked and not applicable* are not candidates: nothing in KickCD to retire.
