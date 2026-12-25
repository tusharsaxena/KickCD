# Settings coverage 2026-12-24: plan and rulings

Status: **rulings recorded (2026-12-24); Phase 2 under way on `feat/2026-12-24-settings-release`.** Files 01
to 04 are frozen from the rulings on. 05_MOCKUPS.md gained the sketches the original lacked (SC-7, SC-8, SC-9,
SC-31 and the General > Advanced tab) before anything was built, at the run lead's instruction; it freezes
with that addition. Only the ledger below moves from here.

**The owner's ruling (2026-12-24, AskUserQuestion, recorded by the run lead in Ka0sAddonsCommonTasks
`docs/2026-12-24-SETTINGS_RELEASE/`): "recommended plus the later four".** Build SC-1 to SC-9, SC-26, SC-27
and SC-31; SC-10 to SC-25, SC-28, SC-29, SC-30 and SC-32 fixed, written to the register (`## Fixed by design`
at the end of `docs/settings-panel.md`, options-ui-§27). The answers to the questions beside the list:

1. **Panel scenario ceilings: re-baselined openly.** The offline panel scenarios the new rows take past their
   widget (or byte) ceilings get raised ceilings in the same change, with the reason in the commit and in
   `tests/perf.lua`'s ceiling record. No `## Documented deviations` row (the owner's call over
   options-ui-§29's default reading, for panel-open scenarios that are not hot paths).
2. **SC-6 placement: a new General > *Advanced* tab**, a one-row tab for now (accepted by the owner), before
   *Window* (options-ui-§30), built through `/dev-copilot:wow-settings-rework` with these rulings as its
   approved proposal.
3. **SC-8 (per-unit visibility)** is a layout change too and goes through the rework the same way. Every
   schema path is kept, a migration only if a stored key must move, and the default is today's single shared
   visibility for both units.
4. **Defaults of the later four:** SC-9 hold 0 seconds (today: hides at once); SC-31 item count off; SC-7
   charges anchor Bottom right (today).
5. The side findings (03_GAP_LIST.md, 1 to 7) stay with `/dev-copilot:wow-settings-review`.

## Rulings

| ID | Priority | Element | Recommended | Owner's ruling | Note |
|---|---|---|---|---|---|
| SC-1 | P2 | Countdown text position | build | **build** | |
| SC-2 | P2 | Charges badge font (composed block) | build | **build** | |
| SC-3 | P2 | Cast time format | build | **build** | |
| SC-4 | P2 | Show cooldown swipe | build | **build** | |
| SC-5 | P3 | Typed X/Y position, grid and free cast bar | build | **build** | |
| SC-6 | P3 | HUD frame strata | build, `rework` | **build** | Advanced tab or the fallback place |
| SC-7 | P3 | Charges badge anchor corner | later | **build** | |
| SC-8 | P3 | When the HUD shows, per unit | later, `rework` | **build** | |
| SC-9 | P3 | Cast bar hold after a cast ends | later | **build** | with issue #2 |
| SC-10 | P3 | Countdown format | fixed | **fixed** | |
| SC-11 | P3 | Swipe edge and bling | fixed | **fixed** | |
| SC-12 | P3 | Countdown ticker interval | fixed | **fixed** | |
| SC-13 | P3 | GCD threshold | fixed | **fixed** | |
| SC-14 | P2 | Icon tooltip placement | fixed | **fixed** | build means LibKa0s U-1 |
| SC-15 | P3 | Spark size | fixed | **fixed** | |
| SC-16 | P3 | Cast bar text inset | fixed | **fixed** | |
| SC-17 | P3 | Cast bar spell icon crop | fixed | **fixed** | |
| SC-18 | P3 | HUD frame levels | fixed | **fixed** | |
| SC-19 | P3 | Grid truncation warning | fixed | **fixed** | |
| SC-20 | P3 | Uncastable spells left out | fixed | **fixed** | |
| SC-21 | P3 | Unlocked view ignores visibility | fixed | **fixed** | |
| SC-22 | P3 | Tooltip only while locked | fixed | **fixed** | |
| SC-23 | P3 | Spells page row height | fixed | **fixed** | |
| SC-24 | P3 | Spells page column widths | fixed | **fixed** | |
| SC-25 | P3 | Spells page header heights | fixed | **fixed** | |
| SC-26 | P2 | Cast bar scale and opacity (own rows) | build | **build** | CC-KC-1; own rows, not Master (defaults keep today) |
| SC-27 | P2 | Dim text with the icon | build | **build** | CC-KC-2; touches the ticker's alpha write |
| SC-28 | P3 | Charge recharge look | fixed | **fixed** | CC-KC-3; SC-4's swipe toggle covers it |
| SC-29 | P3 | Cast bar fill direction | fixed | **fixed** | CC-KC-4 |
| SC-30 | P3 | Items not carried left out | fixed | **fixed** | CC-KC-5 |
| SC-31 | P3 | Item stack count | later | **build** | CC-KC-5 |
| SC-32 | P3 | Spell icon size cap | fixed | **fixed** | CC-KC-6; slider range to the panel review |

## Questions beside the list

1. **Panel scenario ceilings.** SC-1, SC-2 and SC-5 will take `unitsIconsTabAnnotations` and
   `unitsIconsTabSizeandlayout` past their offline ceilings (03_GAP_LIST.md, *Trade-offs*). Re-baseline them
   openly in Phase 2, or record a `## Documented deviations` row?
2. **SC-6 placement.** A new General > *Advanced* tab (through `/dev-copilot:wow-settings-rework`), or the
   fallback *Layer* subsection on Units > Cast bar > Size and position?
3. **Completeness check (2026-12-24).** SC-26 to SC-32 were added before any ruling, from CC-KC-1 to CC-KC-6,
   each verified at its cited lines. Two side findings ride along for `/dev-copilot:wow-settings-review`:
   the GCD tooltip's "remaining" wording (the code keys off the total) and the spell icon size slider's range
   past its cap (03_GAP_LIST.md side findings 6 and 7).

## Claude's calls (Phase 2)

Calls the rulings left open, each taken the conservative way (defaults keep today), for the owner to
overturn:

- **C-1 (SC-2).** The charges badge's font block goes under a new *Charges font* subsection on
  Annotations, because Charges would otherwise hold fourteen rows (options-ui-§34). The tab goes from three
  sections to four, and no existing row moves.
- **C-2 (SC-7).** The badge's two offsets keep their stored values and are now measured from the chosen
  point. Their tooltips say "from its anchor point" instead of "from the bottom-right corner". At the
  default point nothing moves.
- **C-3 (SC-31).** *Show item count* needs *Show charges* (the badge it draws in). The count is read
  secret-safe (`Items.Count`: a secret count reads as none). A count that moves with no other state change
  is re-polled on `BAG_UPDATE_DELAYED` only while some unit has the toggle on, so a profile with it off does
  no new work.
- **C-4 (SC-1, perf).** The countdown is re-anchored only when its offsets move, so a relayout costs no
  extra anchor calls at the default.
- **C-5 (perf).** Offline scenarios past their ceilings were re-baselined openly, per ruling 1, with the
  reason in `tests/perf.lua`'s record and in the commit.
- **C-6 (SC-3).** The format is cached on the cast record beside *Show cast time*
  (`Castbar.CacheCastConfig`), at the cast's start, on a pushback and on a config change mid-cast; the
  per-frame `OnUpdate` reads the plain flag. The unlocked preview reads `0.0` under *Remaining*. The
  existing *Show cast time* tooltip still says "remaining / total"; it is left for the settings review.
- **C-7 (SC-9).** On Cast bar > General after *Show spark*, 0 to 3 s, step 0.1. It holds only after the
  cast's own end event (`Castbar:EndCast` from `OnCastStop`); the bar freezes where it stopped (the
  `OnUpdate` is removed, the alpha left as the cast's mask set it). Any other stop (a target change, a
  stand-down, a config change that re-evaluates) and a new cast cancel it by dropping the hold's token.
  No hold while unlocked, so the drag preview behaves as before.
- **C-8 (SC-26).** Set in `Castbar:Reskin` before the structure pass; the opacity is cached on the frame
  (`kcdAlpha`) as the fader's resting alpha (now a function, as the grid's) and the mask's *true* arm.
  The preview shows the bar at the set opacity.
- **C-9 (SC-5).** The grid's rows are `alwaysPerUnit` (the anchors are per unit), which makes the Icons
  strip live on a linked Focus, as Text label's is; two layout cases were updated for it. Their section
  is `general`, the one IconGrid re-anchors on. The free cast bar's rows are **not** `alwaysPerUnit`:
  their `shownWhen` reads the unit's own Anchor mode, which a linked Focus does not use, so they are not
  drawn there (a drag still moves a linked Focus's free bar). A drop and *Reset position* now refresh an
  open page so the sliders follow. The Units page's Defaults on Icons now also puts the grid's position back
  (and on Cast bar the free bar's); its tooltip already says it restores every tab of the entry.
- **C-10 (SC-6, SC-8).** Both went through `/dev-copilot:wow-settings-rework` with the rulings as the
  approved proposal; its bundle is `docs/settings-rework/2026-12-24/` (calls R-1 to R-4 there). Frame
  strata is `general.strata`, one row for every HUD display, applied only when it moves. Unit visibility
  is `units.<u>.visibility`, default `"general"`, `alwaysPerUnit`, on a new first Icons tab *Visibility*;
  no key moves, so no migration.
- **C-11 (flagged).** *Unit visibility* reuses KickCD's own General visibility list, the ratified
  options-ui-§15 deviation, and adds *Same as General visibility*. The ratified row describes General
  visibility only; the owner should confirm it covers the per-unit row, or ratify a line for it.
- **C-12 (flagged).** The visibility mode is resolved per call (`NS.Units.VisibilityMode`), not cached:
  its reads are on cast, combat and config events and a fade's steps, never the ticker or the cast
  bar's `OnUpdate`. If the owner counts a fade step as a hot path (options-ui-§29), this owes a cache.
- **C-13 (register).** The twenty rows ruled **fixed** are written to `## Fixed by design` at the end of
  `docs/settings-panel.md`, *Ruled* filled per row; `docs/settings-coverage/` is registered once in
  `docs/ARCHITECTURE.md`'s Documentation map.

## Ledger

Filled in Phase 2, one row per approved item (Status, Commit). The Commit column names the commit's
subject, because a commit cannot carry its own hash; `git log --grep '^PIL-BLD-KC'` lists them.

| ID | Status | Commit |
|---|---|---|
| SC-1 | done | PIL-BLD-KC: icon settings (SC-1, SC-2, SC-4, SC-7, SC-27, SC-31) |
| SC-2 | done | same |
| SC-4 | done | same |
| SC-7 | done | same |
| SC-27 | done | same |
| SC-31 | done | same |
| SC-3 | done | PIL-BLD-KC: cast bar and position settings (SC-3, SC-5, SC-9, SC-26) |
| SC-5 | done | same |
| SC-9 | done | same |
| SC-26 | done | same |
| SC-6 | done (rework: `docs/settings-rework/2026-12-24/`) | PIL-BLD-KC: Advanced tab and unit visibility (SC-6, SC-8), and the register |
| SC-8 | done (rework: `docs/settings-rework/2026-12-24/`) | same |
| SC-10 to SC-25, SC-28, SC-29, SC-30, SC-32 | done (register, `docs/settings-panel.md` `## Fixed by design`) | same |
