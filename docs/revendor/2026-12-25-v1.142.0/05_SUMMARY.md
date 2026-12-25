# Summary: LibKa0s v1.141.0 -> v1.142.0

- **Tag:** v1.141.0 -> v1.142.0 (pushed tag, commit `5c3c73b7`), base from the CLAUDE.md provenance line; kit
  revision 81 unchanged. Moved upstream: Callout 8 -> 9 (CalloutSettings 7 -> 8), WaypointArrow 5 -> 6
  (WaypointArrowSettings 3 -> 4), Toast 5 -> 6, Feed 5 -> 6 (FeedModel 9 -> 10, FeedInput 3 -> 4). No cross-major
  skew, no span bundle, no base correction.
- **Diffs:** after the whole copy, content diffs of both payloads against the tag were empty; the prune then removed
  the undeclared icons and sounds again and the 8 Forever files (ForeverDB.lua, ForeverDBCreatures.lua,
  ForeverDBLoad.lua, ForeverDBSpots.lua, GatherNodes.lua, LibKa0sForever.xml, Recipes.lua, RecipesForever.lua). Net
  change under `libs/`: the eight moved files above; `tests/_kit/` unchanged.
- **Declarations:** `LibKa0s icons:` and `LibKa0s forever: no.` kept as they stand; `KickCD.toc` names no
  `LibKa0sForever.xml` (kept). No README credit change, no dead stub mirror, no provenance split.
- **Delivered free (class A):** nothing this addon draws. **Blockers:** none.
- **Adopted / declined:** none adopted; the v1.142.0 opacity / sound / tag-size settings are deferred to the
  addon's next settings coverage pass (02_CANDIDATES.md). No issue filed.
- **Gate (all through `ka0s-bounded`):** `lua tests/run.lua --jobs auto` 2178 passed / 0 failed / 1 skipped
  (2179) Retail and 2168 passed / 11 skipped Forever; `luacheck .` 0 warnings / 0 errors in 193 files;
  `lua tests/perf.lua` exit 0, 57 budget checks, 0 over; the seed tests OK. Test count unchanged.
