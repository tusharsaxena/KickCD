# Decisions: LibKa0s v1.124.1 -> v1.129.0 (KickCD)

Non-interactive (item RV-KickCD of the 2026-12-08 collection sweep). B1 is decided by the run's spec (`01_SPEC.md` §6); every other row by the run lead's standing rules. A decline is a row in Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/DECLINES.md` (collated from `plan-data/declines/KickCD.md`), never a GitHub issue (owner ruling).

| # | Surface | Decision | Why |
|---|---|---|---|
| B1 | `O.SkinNoticeArm` | adopt (mandated) | Retires the hand-rolled `NOTICE_RETRY` block |
| B2 | Sim `panel.onShown` | adopt | Retires `Host.WatchPanel`'s `HookScript` on the library window |
| B3 | Slash `isPerfHeld` | adopt | Closes slash-commands-§7 *Which refusal, by hold*; seen red first (`/kcd unlock` acted under the perf hold) |
| B4 | Sim `panel.close = false` | decline | Pins the idle panel too, reversing KC-01's unpin at the stop |
| B5 | DebugLog `unchangedSuffix` | decline | Nothing to retire |
| B6 | `gapBelow` / `gapAbove` | decline | No site (#127 survey: clean) |
| B7 | Function tooltips | decline | No state-dependent tooltip |
| B8 | `CreateMediaPicker` | decline | No host media picker |
| B9 | `PixelStop` / `pixelStopAt` | decline | No chrome under a foreign frame |
| B10 | `place.width` | decline | Plain geometry |
| B11 | `SetTint` | decline | No host header |
| B12 | `Skin.Escape` | decline | `NS.SkinEscape` is a different shape |
| B13 | IconBrowser `fileIdOnly` / picker seam | decline | No icon browser |
| B14 | Kit `afterSuite`, `__hooks` / `__fireHooks` | decline | No need |
| C1 | Export-1.0 | decline | No table view |
| C2 | Recipes-1.0 | decline | No recipe data |
