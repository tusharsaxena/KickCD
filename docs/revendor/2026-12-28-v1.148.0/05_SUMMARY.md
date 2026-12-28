# Summary: LibKa0s v1.145.0 -> v1.148.0

- **Base:** v1.145.0, from the provenance line. Per-file minors are in `01_DELTA.md`. Test kit 82 -> 83.
- **For free:** composed rows say their default at the hover.
- **Blockers:** none.
- **Declarations:** icons and forever lines kept. The prune removed the undeclared icons and sounds and the ten Forever
  files (ForeverDB, ForeverDBCreatures, ForeverDBLoad, ForeverDBSources, ForeverDBSpots, ForeverDBStore, GatherNodes,
  Recipes, RecipesForever and `LibKa0sForever.xml`). No TOC line and no README credit changed.
- **Adopted:** Tool window scale (`general.toolScale`), in the re-vendor's own commit.
- **Restamped:** rows whose words this addon replaces after the composer now carry `defaultAfter`, so they say their default.
- **Peeled:** one test case in `tests/test_perfsetup.lua` read CCN 17 once kit revision 83 counted its loop headers whole; its
  two polls are now a helper, and the case is within 15.
- **Later items:** none. Nothing declined, so no issue was filed.
- **Owed in game:** FADE-11 and FADE-12, not run yet.
- **Gate:** `lua tests/run.lua` 2189 passed, 0 failed, 1 skipped on Retail; 2179, 0, 11 on WoW Forever; the same with `--jobs`.
  `luacheck` 0/0. Complexity: 0 over CCN 15 (max 15). `tools/seeds`: OK.
- **Offline perf** (recorded, not a commit gate): 57 checks on each kit profile. Six ceilings moved in `tests/perf.lua` for the library's tool window scale read (bytes,
  and one or two frame calls), and `unitsLabelTabGeneral` for a mock table growth the fourth row moves onto it. After
  that, all are within.
