# Candidates: LibKa0s v1.133.0 -> v1.134.0

| # | Surface | Class | Evidence | KickCD files | Recommendation |
|---|---|---|---|---|---|
| 1 | Library windows fade (debug console, copy and export windows, perf panel, sim step panel) | A | CHANGELOG `## v1.134.0`; host brief *LIBRARY WINDOWS ALREADY ROUTED* | none | delivered on the copy |
| 2 | `W.RegisterFade` + `O.FadeRows` on a General > Window tab | B | `WidgetsFade.lua` `lib.RegisterFade`; `OptionsAppearance.lua` `FadeRows` | `core/KickCD.lua`, `defaults/Profile.lua`, `settings/General.lua` | adopt (run call C2, C8) |
| 3 | `W.Fader` / `W.FadeShow` / `W.FadeHide` on KickCD's own HUD displays | B | `WidgetsFade.lua` `lib.Fader` | `modules/IconGrid*.lua`, `modules/Castbar*.lua`, `core/Util.lua` | adopt (run call C8) |
| 4 | `W.Fold`'s `spec.marker` | B | `WidgetsHeader.lua` minor 6 | none | not applicable: KickCD builds no folded window and no hand-built mode word (C6) |
