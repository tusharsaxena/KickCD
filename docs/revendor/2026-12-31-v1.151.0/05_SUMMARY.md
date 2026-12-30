# Summary: LibKa0s v1.150.0 -> v1.151.0

- **Base:** v1.150.0, from the provenance line. No span bundle, no base correction.
- **Minors moved:** Options 43 -> 44, OptionsWidgets 49 -> 50; OptionsSaveBox 1 and WidgetsSaveBox 1 are new. Test kit
  84, unchanged.
- **Delivered:** Label text, on both units, is a save box.
- **Blockers, all fixed in the re-vendor commit:** `NS.RefreshOptionsPanel` (the profile handler's refresh, on a switch,
  a copy and a reset) and `Helpers.RestoreGridSection` (the Units page's Defaults) call `DropSaveDrafts`; the Options
  stub carries the three new members; the file count reads 27.
- **Tests:** `tests/test_savebox.lua`, six cases. The profile cases and the Defaults case were red before the fix.
- **Perf ceilings re-set:** `unitsRailLabel` 98,800 -> 100,900 bytes on both clients; `reportDiagnostics` 212,900 ->
  217,000 on Retail and 161,700 -> 165,800 on Forever. Offline mock figures; no time budget moved.
- **Declarations:** the icons line and `LibKa0s forever: no.` are kept. The prune left the 16 declared icons, removed the
  undeclared icons and sound pack and the ten Forever files (`ForeverDB.lua`, `ForeverDBCreatures.lua`,
  `ForeverDBLoad.lua`, `ForeverDBSources.lua`, `ForeverDBSpots.lua`, `ForeverDBStore.lua`, `GatherNodes.lua`,
  `LibKa0sForever.xml`, `Recipes.lua`, `RecipesForever.lua`). No TOC line and no README credit moved.
- **Docs:** `docs/settings-panel.md` said Label text stores on focus loss, which it never did; corrected with the save
  box's rule. `docs/profiles.md`, `docs/debug.md`, `docs/testing.md`, `docs/test-cases.md` and the README's test badge
  follow.
- **Adopted, declined, unreached:** nothing beyond the above, so there is no `04_EXECUTION_PLAN.md`.
- **Owed in game:** LABEL-19 and LABEL-20 in `docs/smoke-tests.md`, their Results blank.
- **Gate:** `lua tests/run.lua` 2202 passed, 0 failed, 1 skipped on Retail; 2192, 0, 11 on WoW Forever; the same counts
  with `--jobs 4`. `luacheck` 0/0 in 194 files. `tools/seeds`: 56 passed.
