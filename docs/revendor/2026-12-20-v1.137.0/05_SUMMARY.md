# Summary: LibKa0s v1.135.0 -> v1.137.0

- **Tag:** v1.135.0 -> v1.137.0 (local tag, commit `3a37d229`, not yet on origin; v1.136.0 never vendored here, covered by the range). Base from `CLAUDE.md:44`. Step 0: ok.
- **Span bundle:** none needed.
- **Minors moved:** see 01_DELTA 3b/3c (23 files; new: Stepper 1, ForeverDBCreatures 2, ForeverDBLoad 1, WidgetsSearchBox 1, WidgetsLoading 1, WidgetsVirtualList 1, DebugLogTiming 1). Kit revision 76 -> 78. No skew before the copy.
- **Free on the copy (class A):** a skin change paints only shown frames; the skin picker's first open and the font preload stepped; the hidden-page refresh contract stated.
- **Contract blockers:** none in addon behaviour. Gate fixes in the re-vendor commit: DebugLog stub +6 members, Options stub +2 members, the mock's registration survey leaves out the library's shared ForeverDB load frame and Stepper idle frame, `tests/run.lua` lists `test_foreverdb_loads`.
- **Icons:** unchanged (16 names), prune kept the same files, removed 362 sound files (no sounds line). README credits unchanged.
- **Adoption:** none in this commit; recorded as "adopt: PL-R-KickCD".
- **Declined/filed:** nothing filed (non-interactive run, no GitHub writes).
- **Gate:** luacheck 0 warnings / 0 errors in 190 files; Retail 2073 passed, 0 failed, 1 skipped; Forever 2063 passed, 0 failed, 11 skipped; both again with `--jobs auto` (16 shards); `tests/perf.lua` exit 0; seeds unittest OK; largest Lua file 1126 lines.
