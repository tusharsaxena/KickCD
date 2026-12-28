# Execution plan

One commit, RV-KC.

1. The payload whole, the provenance line, the prunes by `tools/prune-icons.lua`.
2. Re-pin `tests/test_options_panel.lua` (24 -> 26 Options files), the one suite the payload alone turned red.
3. Tests first, red without the row: `tests/test_fade.lua` (the fourth row, its default, a write through the
   addon's seam, `W.ToolScale`, and an open console resized at once) and `tests/test_options_panel.lua` (a composed row
   says its default once).
4. `toolScale = true` in `settings/General.lua`, `toolScale = 1` in `defaults/Profile.lua`. An added key, so no schema step.
5. Restamp `defaultAfter` on General visibility (`settings/General.lua`), whose words are this addon's: without it the
   library leaves the default sentence out.
6. The pins `01_DELTA.md` lists, docs, and smoke rows FADE-11 and FADE-12.
7. The test case kit revision 83 reads at CCN 17, peeled, and the offline perf ceilings the payload and the row move.
