# Candidates: LibKa0s v1.138.0 -> v1.139.0

Non-interactive run (FU-RV-KickCD). Ka0sAddonsCommonTasks `docs/2026-12-22-IR_FOLLOWUPS/03_SPEC.md` section 2 names no adoption for KickCD, so every class B/C candidate is "deferred, out of scope".

| # | Surface | Class | Evidence | KickCD files | Recommendation |
|---|---|---|---|---|---|
| 1 | Tooltip role fonts reasserted after another addon's `OnShow` (FU-LK-TIPFONT) | A | CHANGELOG `## v1.139.0`, TooltipBlock 5, TooltipBlockRoles 2 | none: KickCD builds no TooltipBlock tooltip | delivered on the copy (no effect here) |
| 2 | VirtualBand never redraws inside its own pass (FU-LK-VB) | A | WidgetsVirtualBand 2 | none: KickCD draws no band | delivered on the copy (no effect here) |
| 3 | ReorderPool kinds, heights, headings, host widgets, stepped first build; `W.RowBox` (FU-LK-POOL) | B | WidgetsReorder 9, WidgetsReorderPool 2 | `settings/Spells.lua:740` (already on the pool, uniform rows) | deferred, out of scope |
| 4 | `O.KeepOwn` / `O.KeepDefer` for kept tab bodies (FU-LK-KEEP) | B | OptionsTabbed 6 | `settings/` | deferred, out of scope |
| 5 | Export window chat send, host rows, memory; `ExportChat` (FU-LK-163) | C | ExportWindow 4, ExportChat 1 | none: KickCD has no export | deferred, out of scope |
