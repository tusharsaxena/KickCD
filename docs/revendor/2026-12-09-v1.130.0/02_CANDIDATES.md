# Candidates: LibKa0s v1.129.0 -> v1.130.0

Sources, in the spec's order: `git -C ../LibKa0s log --oneline v1.129.0..v1.130.0` (26 commits); the tag's `CHANGELOG.md` block `## v1.130.0 — 2026-12-09` (items LG-01 to LG-13, LG-REL); the *What changed at this version* sections of `docs/api/Options/version-41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.12.2.1.2.5.2-docs.md` (lines 20-95) and `docs/api/Sim/version-8.3.13.6-docs.md` (lines 20-40), the two consumed majors whose minors moved (01_DELTA 3c, 3e). Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/GAPS.md` was searched for `KickCD` to find the gap rows naming this addon in a consumer list.

No blocker is re-offered here. The one 3g/Step 4 blocker (the Options stub owing `RefuseInCombat`) was fixed in the re-vendor commit.

## Class A: reached KickCD on the re-vendor alone (delivered, not offered)

| Item | What arrived | Evidence | Why no host change |
|---|---|---|---|
| LG-01 (G-02) | The Sim 7.3.12.5 document's host contract corrected in place to preview-mode (H5, H7, H8, C.11 narrowed, *What a consumer owes*) | CHANGELOG v1.130.0, *The Sim document's host contract follows preview-mode* | KickCD already ships what the corrected text asks: the refusal covers combat, an instance and a group (`modules/Sim.lua:154-168`), the three surfaces onto one handler and a `sim.stepDelay` row, and a library-absent load draws no named sample person (`modules/SimScenario.lua:81-85` answers `{}`). No KickCD doc restates the old wording (01_DELTA 3g). |
| LG-03 (G-11) | The composed Test mode row declares `default = false` | Options doc lines 85-95 | Emitted only for `testModePath`. KickCD's `H.MasterControls` (`settings/General.lua:72`) passes none: unlocking is its preview (`settings/General.lua:28`), so there is no Test mode row and no *Reset all settings ends test mode* case to add. |
| LG-05 (G-47) | The composer's skin tooltips name *the General page > Skin* | Options doc lines 73-83 | Library-owned wording; KickCD's `FontGroup` and `BarGroup` rows pick it up. No smoke row or test quotes the old words (01_DELTA 3g). |
| LG-09 (G-39) | OptionsFlow reports a no-subgroup row after a subsection | Options doc lines 20-28 | No KickCD page the suite renders carries such a row (01_DELTA, *Step 4*, the probe). |
| LG-12 (G-22) | Kit 73: the secret installers reach the mock env; `Kit.expose` carries the simulator | CHANGELOG v1.130.0, LG-12 | KickCD threads neither installer by hand and pins no `KIT_VERSION`. |
| LG-13 (G-23), kit half | The prose gate skips `docs/seed-research/`, `docs/test-sim/`, `docs/settings-rework/` | CHANGELOG v1.130.0, LG-13; `tests/_kit/prose_lists.lua` | Arrives with the kit; KickCD carries no `skipDirs` waiver to delete. The documentation half is candidate 4 below. |

## Class B: host change required (candidates)

### 1. `d.panel.close = "session"` replaces the hand-built pin (LG-02, G-21)
- **What:** pass `close = "session"` in the Sim descriptor's `PANEL`, and delete `Host.PinPanel` / `Host.UnpinPanel` with their listener and `OnStop` step.
- **Evidence:** Sim doc `version-8.3.13.6-docs.md:21-36` (*a pin that follows the session*; its Supersedes row describes KickCD's workaround); CHANGELOG v1.130.0 LG-02, *Adopter: KickCD passes `close = "session"` and deletes `Host.PinPanel` / `Host.UnpinPanel`*. GAPS.md G-21 names KickCD first in its consumer list.
- **Touches:** `modules/Sim.lua` (`PANEL`, lines 364-415, 501-502, 536-546), `docs/icon-grid.md:35`, `docs/testing.md:257`, `modules/SimStrip.lua:13` (comment), `tests/wow_mock.lua:500` (comment), a new pin in `tests/test_sim_marker.lua`.
- **Recommendation: adopt.** It fixes a live defect of kind, not of behavior: today the host reaches the library frame through the unpublished `_G["KickCDSimPanel"]`, hides its private `closeButton` and edits `UISpecialFrames` itself, the private-frame reach the library's host-members rule forbids. The library now does the same on every start, stop, `ShowPanel` and `HidePanel` edge, once per edge.
- **Blast radius:** replaces host code (about 50 lines). The existing behavior cases (`tests/test_sim_marker.lua`, the pin, the unpin and the single `UISpecialFrames` entry; `tests/test_sim_start_panel.lua`, every start path) are the characterization and must stay green unchanged. One visible difference, the library's: while pinned, the settings mark takes the close mark's corner.

### 2. `O.RefuseInCombat` on the host's own confirmations (LG-07, G-37)
- **What:** refuse through the library's published combat refusal on the press and at the top of `OnAccept` of the two settings-page StaticPopups (`KICKCD_RESET_ALL`, `KICKCD_RESET_SPELLS`), and move `settings/Panel_Render.lua`'s two `Helpers.__combatRefused` calls onto the public name.
- **Evidence:** Options doc lines 40-48 (*every other host with a settings-page StaticPopup sweeps its confirmations*); GAPS.md G-37's consumer list (*Every other addon with a settings-page StaticPopup gets a sweep at re-vendor*).
- **Touches:** `settings/General.lua` (the Reset all press, line 112, and the popup, 373-384), `settings/Spells.lua` (the popup, 447-463), `settings/Panel_Render.lua:415-416, 437`, a new suite.
- **Recommendation: adopt.** A live defect: a popup opened out of combat sits at `DIALOG` above the page's combat cover and can be accepted mid-pull. `KICKCD_RESET_ALL`'s `OnAccept` runs `Helpers.RestoreAllDefaults`, a whole-profile reset that does not itself refuse in combat (`libs/LibKa0s/Options.lua`, `O.RestoreAllDefaults`); `KICKCD_RESET_SPELLS` rewrites a spell list. The library's Defaults press already refuses (`O.__combatRefused("defaults", ...)` in its forwarder), so the Spells popup needs only its `OnAccept`; the Reset all button is a host `onClick` and needs both. The `__` reach is the second half: a host calls the published name.
- **Blast radius:** additive guards plus a rename of two calls; no row, label or layout moves.

### 3. `O.PageHeader{ layout }` replaces the hand-built band SimpleGroup (LG-06, G-36)
- **What:** the Spells page's band asks `layout = "List"` and draws the spec picker, a `HEADER_ROW_GAP` spacer and the add box into the library's group, in place of a raw-frame picker plus a hand-acquired `addHost` SimpleGroup.
- **Evidence:** Options doc lines 50-59 (*KickCD (`settings/Spells_Header.lua`) ... may replace their `SimpleGroup` bridge with `layout = "Flow"` and the builder's third argument*); CHANGELOG v1.130.0 LG-06, *Adopters: ConsumableMaster, KickCD, QuickComms and RangeMaster*; GAPS.md G-36 names KickCD.
- **Touches:** `settings/Spells_Header.lua` (`buildSpellsHeader`), `settings/Spells.lua` (the `PageHeader` call, the `headerWidgets` release list), `tests/test_settings_spells_editor.lua`.
- **Recommendation: adopt.** Two misses the library now owns: AceGUI's pool can hand back a hidden `SimpleGroup` that nothing re-shows (KickCD shows its own, but by hand), and the page's `releaseAceGUITree` releases the spec picker while that picker's own `OnValueChanged` callback is still on the stack (the callback calls `Spells:RefreshRows`). The library releases its group one render late. `List` with an explicit 6 px spacer keeps every offset the band's `HEADER_BLOCK_H` sum is built from (40 + 6 + 44 + 3 + 12); `Flow` would put 3 between picker and box and move the add row up 3 px.
- **Blast radius:** replaces host code (the bridge and the header release list). The band height and the stacking order are pinned by existing cases, which must stay green.

### 4. Name both frozen stores in the Documentation map (LG-13, G-23)
- **What:** add `docs/settings-rework/` to `docs/ARCHITECTURE.md`'s out-of-scope sentence, which names `docs/test-sim/` but not the settings-rework store this addon keeps.
- **Evidence:** CHANGELOG v1.130.0 LG-13, *KickCD and every host keeping `docs/test-sim/` or `docs/settings-rework/` name both stores in its Documentation map's out-of-scope sentence*; GAPS.md G-23 (*KickCD: align docs/ARCHITECTURE.md:367 with the upstream list*).
- **Touches:** `docs/ARCHITECTURE.md:367`.
- **Recommendation: adopt.** One sentence; `docs/settings-rework/2026-12-09/` exists and is unregistered.
- **Blast radius:** documentation only.

### 5. `needs` on composed groups under a feature switch (LG-04, G-29)
- **What:** pass `needs = { label, where }` to the composers on the Cast bar page (under *Enable cast bar*) and the Text label page (under *Show label*).
- **Evidence:** Options doc lines 61-71; options-ui-§21 *Dependent rows (SHOULD)*. GAPS.md G-29 names KickCD only through *Every addon with a composed group under a feature toggle*.
- **Touches:** `settings/Castbar.lua` (nine composer calls), `settings/Label.lua:203`, the hand-written rows under the same switches, `locales/enUS.lua`.
- **Recommendation: decline, not now.** KickCD writes the options-ui-§21 tail on **no** row today, hand-written or composed (`grep -rn 'Needs ' settings locales/enUS.lua` finds nothing). Adopting `needs` alone would give the composed rows under *Enable cast bar* a tail their hand-written neighbors on the same tabs lack, which is less consistent than today. The right change is one sweep of every dependent row on both pages, hand and composed, with its localized labels and locations; that is a settings-wording pass, not a re-vendor adoption.
- **Blast radius:** additive wording on every row under the two switches, plus locale keys.

### 6. `O.Section(ctx, label, { parent })` in a bespoke editor (LG-08, G-38)
- **Evidence:** Options doc lines 30-38 (adopter: PanelMaster).
- **Recommendation: decline, never.** KickCD has no bespoke editor that hand-builds a heading: `grep -rn '"Heading"\|H.Section\|O.Section' settings` finds nothing.

## Class C: whole-module

Callout 8 (LG-10, the tag line) and WaypointArrow 4 (LG-11, `sampleStrip`) move under majors KickCD does not look up (01_DELTA 3e). KickCD draws no call-out and no waypoint arrow, so neither is a candidate; neither major is new in this range.

## GAPS.md rows naming KickCD that are not library candidates

G-05, G-13, G-14, G-28, G-33 and G-43 are fix-standard or decline rows (WowAddonStandards v2.129.0); they carry no LibKa0s surface and belong to the standards re-vendor and the addon's own follow-ups, not to this command. G-02, G-11, G-21, G-23, G-36 are covered above.
