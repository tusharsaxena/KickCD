# Execution plan: LibKa0s v1.129.0 -> v1.130.0

Written before any adoption code. Each item is its own commit, after the re-vendor commit, each gated in the foreground: `ka0s-bounded luacheck .` 0/0, `ka0s-bounded lua tests/run.lua` and `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` with 0 failed, the seed tests, the kit's layout cap and eol suites (inside the run), and `docs/test-cases.md` plus the README badge regenerated whenever the count moves. `libs/` and `tests/_kit/` are not touched by any item. A red item is rolled back to its own boundary and reported; it does not block the next.

## 1. `d.panel.close = "session"` (LG-02)
- **Files:** `modules/Sim.lua` (add `close = "session"` to `PANEL`; delete `Host.PinPanel`, `Host.UnpinPanel`, the `OnStop` step (a1) and the pin listener at the file end; reword the comments that describe the composed pin), `docs/icon-grid.md:35`, `docs/testing.md:257`, `modules/SimStrip.lua:13`, `tests/wow_mock.lua:500` (comments naming `Host.PinPanel`), `tests/test_sim_marker.lua`.
- **Characterization, already written:** `tests/test_sim_marker.lua` (the running panel shows no close mark and is off `UISpecialFrames`; a stop gives the close mark back; a stop puts the name back on `UISpecialFrames` exactly once) and `tests/test_sim_start_panel.lua` (every start path pins). They run against the host pin today and must pass unchanged against the library's.
- **New assertion (red before the change):** the descriptor passes `close = "session"`, and `NS.SimHost.PinPanel` / `UnpinPanel` no longer exist, so the pin has one owner.
- **Commit boundary:** this item alone.

## 2. `O.RefuseInCombat` (LG-07)
- **Files:** `settings/General.lua` (`onResetAll`: refuse before `StaticPopup_Show`; `KICKCD_RESET_ALL.OnAccept`: refuse first), `settings/Spells.lua` (`KICKCD_RESET_SPELLS.OnAccept`: refuse first; the press is the library's Defaults forwarder, which already refuses), `settings/Panel_Render.lua` (two `Helpers.__combatRefused` calls onto `Helpers.RefuseInCombat`, which the Options stub now also answers, so the `and` guard goes), a new suite `tests/test_refuse_in_combat.lua`.
- **Characterization first:** under an unlocked page, accepting either popup still resets (the existing `tests/test_spell_registry.lua:82` and `tests/test_sim_interference.lua:201` call `KICKCD_RESET_SPELLS.OnAccept`; the new suite adds the out-of-combat reset-all path).
- **New assertions (red before the change):** with the library's combat lock on, (a) `KICKCD_RESET_ALL.OnAccept` writes nothing (a changed setting keeps its value), (b) `KICKCD_RESET_SPELLS.OnAccept` leaves the spec's list as it was, (c) the Reset all press opens no popup, and (d) no `__combatRefused` reach is left in the host (a source scan).
- **Commit boundary:** this item alone.

## 3. `O.PageHeader{ layout = "List" }` (LG-06)
- **Files:** `settings/Spells.lua` (the `PageHeader` call passes `layout = "List"` and the builder's third argument; the `headerWidgets` list and its release go, since nothing the page acquires lives in the band any more), `settings/Spells_Header.lua` (`buildSpellsHeader(AceGUI, headerCtx, group)`: the picker added full width, `H.AddSpacer(group, HEADER_ROW_GAP)`, then `H.IdInput` into the group), `tests/test_settings_spells_editor.lua`.
- **Characterization, already written:** *the chrome band reserves room for the status line it writes refusals on* (the band height 105) and the picker's caption cases.
- **New assertion (red before the change):** the band asks `layout = "List"`, and the group's children are, in order, the spec Dropdown (full width), one spacer of `HEADER_ROW_GAP` (6), and the add row: the bytes that decide each offset, replacing the `__stackedUnder` marker the hand bridge carried. A second render releases nothing the page acquired for the band itself.
- **Commit boundary:** this item alone.

## 4. Documentation map (LG-13)
- **Files:** `docs/ARCHITECTURE.md:367`.
- **Assertion:** the kit's prose and doc-map suites stay green; `tests/test_client_shape.lua` reads the map.
- **Commit boundary:** this item alone, with `05_SUMMARY.md` in a closing commit after it.
