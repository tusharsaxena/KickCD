# Summary: LibKa0s v1.138.0 -> v1.139.0

- **Tag:** v1.138.0 -> v1.139.0 (local tag, commit `d4f23162`, not yet on origin). Base from `CLAUDE.md:44`. Step 0: ok.
- **Span bundle:** none needed.
- **Minors moved:** TooltipBlock 4->5, TooltipBlockRoles 1->2, WidgetsReorder 8->9, WidgetsReorderPool 1->2, WidgetsVirtualBand 1->2, ExportWindow 3->4, OptionsTabbed 5->6, ExportChat new at 1. Kit revision 81, unchanged. No skew before the copy.
- **Free on the copy (class A):** the tooltip role-font reassert and the VirtualBand in-pass redraw guard; neither surface is drawn by KickCD.
- **Contract blockers:** none in addon behaviour. Gate fix in the re-vendor commit: Options stub +`KeepOwn`, +`KeepDefer` (`tests/test_surface_parity.lua`).
- **Icons:** unchanged (16 names); sounds and the seven Forever files pruned as before. `LibKa0s forever: no.` kept. README credits unchanged.
- **Adoption:** none (03_SPEC.md section 2 names none for KickCD); candidates 3-5 deferred, out of scope.
- **Declined/filed:** nothing filed (non-interactive run, no GitHub writes).
- **Gate:** luacheck 0 warnings / 0 errors in 191 files; Retail 2116 passed, 0 failed, 1 skipped; Forever 2106 passed, 0 failed, 11 skipped; both again with `--jobs auto` (16 shards); `tests/perf.lua` exit 0 on both profiles (56 checks, 0 over); seeds unittest OK; largest Lua file 1289 lines (`settings/Spells.lua`), under the 1500-line cap.
