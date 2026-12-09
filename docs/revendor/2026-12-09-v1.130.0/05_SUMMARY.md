# Summary: LibKa0s v1.129.0 -> v1.130.0

- **Tag:** v1.129.0 -> v1.130.0. The base is the tag `CLAUDE.md:44` named (3a), confirmed by the last payload commit `ccf6119` and by the payload matching the v1.129.0 extract. Step 0: ok, no base correction. 3h: no unrecorded vendored tag, so no span bundle.
- **Minors moved:** Options 41, OptionsWidgets 48, OptionsFlow 4, OptionsHeader 2, OptionsCompose 22, OptionsComposeMaster 2, Sim 8, SimPanel 13, SimPanelRender 6, Callout 8, WaypointArrow 4 (table in 01_DELTA). Kit 72 -> 73. No file added or removed, no floor raised, no cross-major skew.
- **Free on the copy (class A):** the corrected Sim host contract (LG-01; KickCD already refuses combat, an instance and a group, and its library-absent sample draws no named person), the Test mode row's default (LG-03; KickCD has no Test mode row), the skin tooltips' *the General page > Skin* wording (LG-05), the OptionsFlow stray-row report (LG-09; no page the suite renders carries one), and kit 73's secret installers and prose-gate skips (LG-12, LG-13).
- **Contract blocker:** none under a moved signature (3g). The gate found one surface-parity blocker after the copy, the Options degradation stub missing `RefuseInCombat` (Options minor 41), fixed in the re-vendor commit `98452ef` with a stub answering `false`.
- **Icons:** `LibKa0s icons:` kept unchanged (14 names). The prune removed 5825 icon files (every undeclared Open Iconic and Phosphor name, and the whole Game-icons set) and 362 sound files, the same set the v1.129.0 prune had removed. No provenance split, no README credit change, no dead stub mirror.
- **Refresh file:** none.

## Adopted

| Candidate | Commit | Note |
|---|---|---|
| `O.RefuseInCombat` on `KICKCD_RESET_ALL` and `KICKCD_RESET_SPELLS`, public name in `Panel_Render.lua` (LG-07, G-37) | `08c934d` | **Deviation from 04 item 2:** the plan put a guard on the Reset all press too. The red case showed the press is already the library's to refuse (the Master controls button pair logs `[Cfg] button Reset all settings refused (in combat)`), so no host guard was added there and the press case became characterization. Only the two popups' Yes ask the refusal. |
| `d.panel.close = "session"`; `Host.PinPanel` / `Host.UnpinPanel` deleted (LG-02, G-21) | `44743a8` | The existing pin, unpin and single-`UISpecialFrames`-entry cases passed unchanged against the library's pin. Visible difference, the library's: while pinned the settings mark takes the close mark's corner. |
| `O.PageHeader{ layout = "List" }` for the Spells band (LG-06, G-36) | `2de9f1e` | Picker, 6 px spacer and IdInput row in the library's group; the band's 105 px sum is unchanged. Row helpers in `tests/test_settings_spells_editor.lua` learn the band's three groups. |
| `docs/settings-rework/` in the Documentation map (LG-13, G-23) | `bac9870` | Documentation only. |

## Declined

| Candidate | Decision | Why | Record |
|---|---|---|---|
| Composer `needs` (LG-04, G-29) | not now | KickCD carries the options-ui-§21 tail on no row; `needs` alone would tail only the composed half of the Cast bar and Text label tabs. One sweep of both pages' dependent rows is the right change. | Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/plan-data/side-findings/KickCD.md`, `RV130-1` (low). No GitHub issue: this run makes no GitHub writes. |
| `O.Section` `opts.parent` (LG-08) | never | KickCD has no bespoke editor with a hand-built heading. | this bundle |

Not offered: Callout 8 and WaypointArrow 4 (majors KickCD does not consume). Nothing was unreached.

## Owner smoke worth running in the client
- The sim step panel: no close mark and Escape ignored while a session runs, settings in the corner; both back after `/kcd sim stop` (SIM-13).
- The Spells page band: picker over the add box with the same gap, the status line under the box, and changing the spec from the picker re-renders cleanly.
- Accept *Reset all settings* and the Spells *Defaults* popup in combat (open them first, then pull a dummy): nothing resets, one gray notice.

## Gates
| Commit | luacheck | Retail | WoW Forever | Seeds |
|---|---|---|---|---|
| `98452ef` re-vendor | 0/0, 183 files | 1988 passed, 0 failed, 1 skipped | 1978 passed, 0 failed, 11 skipped | OK |
| `08c934d` RefuseInCombat | 0/0, 184 files | 1994 passed, 0 failed, 1 skipped | 1984 passed, 0 failed, 11 skipped | OK |
| `44743a8` session pin | 0/0, 184 files | 1995 passed, 0 failed, 1 skipped | 1985 passed, 0 failed, 11 skipped | OK |
| `2de9f1e` band group | 0/0, 184 files | 1996 passed, 0 failed, 1 skipped | 1986 passed, 0 failed, 11 skipped | OK |
| `bac9870` doc map | 0/0, 184 files | 1996 passed, 0 failed, 1 skipped | 1986 passed, 0 failed, 11 skipped | OK |

`docs/test-cases.md` and the README badge moved with every count change (1988, 1994, 1995, 1996). No tool was skipped.
