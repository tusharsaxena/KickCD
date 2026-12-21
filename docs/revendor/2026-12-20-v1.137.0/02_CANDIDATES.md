# Candidates: LibKa0s v1.135.0 -> v1.137.0

Non-interactive run (PL-RV-KickCD). The run's own plan (Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/04_EXECUTION_PLAN.md` M4 and `01_AUDIT.md` section 5) decides what KickCD adopts from v1.137.0, in item PL-R-KickCD.

| # | Surface | Class | Evidence | KickCD files | Recommendation |
|---|---|---|---|---|---|
| 1 | Skin change paints shown frames only, hidden ones on `OnShow` | A | CHANGELOG `## v1.137.0`, Skin 20 | none | delivered on the copy |
| 2 | Kept-page refresh contract stated (`RefreshAllPanels` skips hidden pages) | A | Options 42 | none | delivered (doc only) |
| 3 | The skin picker's list built on first open; faces cached | A | OptionsSkinPicker 15, OptionsSkinPickerQueue 4 | none | delivered on the copy |
| 4 | Font preload stepped from a show | A | OptionsScroll 14, OptionsMedia 6 | none | delivered on the copy |
| 5 | `fontPreload = "idle"`, `skinPickerWarm = "idle"` (X-7, X-8) | B | CHANGELOG v1.137.0 *To adopt* | `settings/OptionsSetup.lua` | adopt: PL-R-KickCD |
| 6 | `keep = true` kept tabs, `O.ViewSwitch`, `O.ForgetTabs` (X-1) | B | OptionsTabbed 4 | settings pages | adopt: PL-R-KickCD |
| 7 | `stepReports = true` + `D:CancelReport()` in standDown (X-9) | B | DebugLog 26, DebugLogDiagnostics 18 | `core/DebugLogSetup.lua` | adopt: PL-R-KickCD |
| 8 | `Stepper`, `W.LoadingState`, `D:OpenTimer`/`WatchLongFrames`/`TimingSection` (LibKa0s#149) | B/C | Stepper 1, WidgetsLoading 1, DebugLogTiming 1 | windows, diagnostics | adopt: PL-R-KickCD (as the audit's fix list requires) |
| 9 | `W.SearchBox` clear mark + debounce (X-2, LibKa0s#148) | B | WidgetsSearchBox 1 | none: KickCD builds no search box | adopt: PL-R-KickCD if its audit row names one; else not applicable |
| 10 | `W.VirtualList` (X-6) | B | WidgetsVirtualList 1 | lists | adopt: PL-R-KickCD (where the audit names a per-row list) |
| 11 | `tests/_kit/perf_budget.lua` budget scenarios | B | kit 78 | `tests/perf.lua` | adopt: PL-R-KickCD |
| 12 | ForeverDB scheduler, creature lookups, ItemVendors, QuestsSourcingItem | C | ForeverDB 8, ForeverDBLoad 1, ForeverDBCreatures 2 | none: KickCD reads no ForeverDB | not applicable |
| 13 | Verdict scorer lifetime, Pawn retry bound | C | VerdictGear 4, VerdictScore 3 | none: KickCD consumes no Verdict | not applicable |
| 14 | IconBrowser search through the SearchBox | C | IconBrowser 6, IconBrowserSources 2 | none | not applicable |
