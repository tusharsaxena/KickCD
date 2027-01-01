# Summary: LibKa0s v1.149.0 -> v1.150.0

- **Base:** v1.149.0, from the provenance line. No span bundle, no base correction.
- **Minors moved:** ForeverDBCreatures 5 -> 6, which this addon prunes. Test kit 83 -> 84. The library code KickCD ships
  is byte for byte the same as before.
- **Blockers:** none.
- **Declarations:** the icons line and `LibKa0s forever: no.` are kept. The prune left the 16 declared icons, removed the
  undeclared sound pack and the ten Forever files (`ForeverDB.lua`, `ForeverDBCreatures.lua`, `ForeverDBLoad.lua`,
  `ForeverDBSources.lua`, `ForeverDBSpots.lua`, `ForeverDBStore.lua`, `GatherNodes.lua`, `LibKa0sForever.xml`,
  `Recipes.lua`, `RecipesForever.lua`). No TOC line and no README credit moved.
- **Docs:** `docs/testing.md` named kit revision 82 and v1.145.0; it names 84 and v1.150.0 now.
- **Adopted, declined, unreached:** nothing; the release holds no candidate for this addon, so there is no
  `04_EXECUTION_PLAN.md`.
- **Owed in game:** nothing new.
- **Gate:** `lua tests/run.lua` 2190 passed, 0 failed, 1 skipped on Retail; 2180, 0, 11 on WoW Forever; the same counts
  with `--jobs auto`. `luacheck` 0/0 in 193 files. `tools/seeds`: 56 passed.
