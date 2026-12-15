# Candidates: LibKa0s v1.134.0 -> v1.135.0

| # | Surface | Class | Evidence | KickCD files | Recommendation |
|---|---|---|---|---|---|
| 1 | Library windows hide their grip while locked (the debug console, copy window, perf and sim panels follow their own lock rules) | A | CHANGELOG `## v1.135.0` | none | delivered on the copy |
| 2 | `MakeResizable`'s `isLocked` + `SyncResizeGrips` | B | `Core.lua` minor 22 | none | not applicable: KickCD builds no resizable window of its own (R8B-GRIP) |
| 3 | `W.Fold` / `W.Footer` grip following the lock | B | `WidgetsHeader.lua` minor 7, `Widgets.lua` minor 33 | none | not applicable: no Fold, no Footer |
