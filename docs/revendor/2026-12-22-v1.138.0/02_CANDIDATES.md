# Candidates: LibKa0s v1.137.0 -> v1.138.0

Non-interactive run (IR-RV-KickCD). The run's plan (Ka0sAddonsCommonTasks `docs/2026-12-21-IS_REDESIGN_LK140/04_EXECUTION_PLAN.md` M3, adoption matrix row "KickCD", and the owner's rulings R10, R11, R17, R18 in `inputs/OWNER_DECISIONS.md`) decides what KickCD adopts, in item IR-R-KickCD.

| # | Surface | Class | Evidence | KickCD files | Recommendation |
|---|---|---|---|---|---|
| 1 | Library crops at 0.08 (`S.IconBorder`, `W.IconText` `8:92`, every private crop constant) | A | CHANGELOG `## v1.138.0`, CoreIcon 1 | none | delivered on the copy |
| 2 | Header titles bounded (#140), `S.Font` title role (#143) | A | SkinPaintTitle 1, SkinPaintExtras 20, WidgetsHeader 8 | none | delivered on the copy |
| 3 | Stepped diagnostics report with the chat note (#154) | A | DebugLog 27, DebugLogDiagnostics 19 | none: KickCD already sets `stepReports = true` | delivered on the copy |
| 4 | `Core.CropIcon` / `SetIcon` / `IconFloor`, `W.IconText` for the hand-written crops (`settings/Spells_Rows.lua:137` at 0.07, `settings/Spells_Header.lua:71` `5:59`) | B | CoreIcon 1, CHANGELOG *To adopt* (R18) | `settings/Spells_Rows.lua`, `settings/Spells_Header.lua`, `tests/test_skin_settings.lua` | adopt: this run (IR-R-KickCD, step 1) |
| 5 | Icon zoom floor 0.08 (R11) for any player zoom setting | B | CoreIcon 1 `IconFloor` | `defaults/`, HUD icon draw, if a zoom setting exists | adopt: this run (IR-R-KickCD, step 1) |
| 6 | `IsDragging()` replaces `.dragging` (#161) | B | WidgetsReorder 8, CHANGELOG *To adopt* names `settings/Spells.lua` | `settings/Spells.lua:985`, `tests/test_settings_spells_editor.lua:722` | adopt: this run (IR-R-KickCD, step 2) |
| 7 | `ReorderPool` for the Spells page's `ReorderList` (#161, R17) | B | WidgetsReorderPool 1 | `settings/Spells*.lua` | adopt: this run (IR-R-KickCD: migrate, or keep with the reason in `docs/ARCHITECTURE.md`) |
| 8 | Kept bodies across switches, `O.ViewSwitch` for the profile change, `KeepProbe` (#160, R17) | B | Options 43, OptionsTabbed 5, OptionsScroll 15 | `settings/` | adopt: this run (IR-R-KickCD, R17) |
| 9 | TooltipBlock roles (#142) | C | TooltipBlock 4, TooltipBlockRoles 1 | none: KickCD builds no TooltipBlock tooltip | deferred, out of scope |
| 10 | Waypoint provider (#141) | C | WaypointArrowProvider 1 | none | deferred, out of scope |
| 11 | Stepped export job (#159) | C | Export 2, ExportWindow 3 | none | deferred, out of scope |
| 12 | `W.VirtualBand` (#162) | B | WidgetsVirtualBand 1 | none named by the matrix | deferred, out of scope |
| 13 | ForeverDB `WithdrawLoad` / `IndexReady` / `ItemSourceCounts`, Recipes stepped index | C | ForeverDB 10, Recipes 3 | none: KickCD declares `forever: no` | deferred, out of scope |
