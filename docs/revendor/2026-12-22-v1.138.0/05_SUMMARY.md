# Summary: LibKa0s v1.137.0 -> v1.138.0

- **Tag:** v1.137.0 -> v1.138.0 (local tag, commit `7ad5fbc1`, not yet on origin). Base from `CLAUDE.md:44`. Step 0: ok.
- **Span bundle:** none needed.
- **Minors moved:** see 01_DELTA 3b/3c (34 files; new: CoreIcon 1, TooltipBlockRoles 1, WaypointArrowProvider 1, SkinPaintTitle 1, WidgetsReorderPool 1, WidgetsVirtualBand 1; the six Forever files move to `LibKa0sForever.xml`). Kit revision 78 -> 81. No skew before the copy.
- **Free on the copy (class A):** library crops at 0.08, bounded header titles, the stepped diagnostics report (KickCD already opted in).
- **Contract blockers:** none in addon behaviour. Gate fixes in the re-vendor commit: Options stub +`KeepProbe`; perf ceilings for `debugConsoleFirstOpen` (API +1) and `generalTabSimulator` (+1.1 KB) re-set.
- **Icons:** unchanged (16 names), the prune kept the same files, removed 362 sound files (no sounds line). **Forever:** `LibKa0s forever: no.` written; `LibKa0sForever.xml` and its six files pruned. README credits unchanged.
- **Adoption:** none in this commit; recorded as "adopt: this run" (IR-R-KickCD).
- **Declined/filed:** nothing filed (non-interactive run, no GitHub writes).
- **Gate:** luacheck 0 warnings / 0 errors in 191 files; Retail 2104 passed, 0 failed, 1 skipped; Forever 2094 passed, 0 failed, 11 skipped; both again with `--jobs auto` (16 shards); `tests/perf.lua` exit 0 on both profiles (56 checks, 0 over); seeds unittest OK; largest Lua file under the 1500-line cap.
