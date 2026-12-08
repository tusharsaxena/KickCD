# Candidates: LibKa0s v1.124.1 -> v1.129.0 (KickCD)

Sources, per Step 5: `git -C ../LibKa0s log --oneline v1.124.1..v1.129.0` (69 commits), the tag's `CHANGELOG.md` blocks v1.125.0 to v1.129.0 (each block's *What a consumer owes* line), and the new API documents of the majors whose minor moved. The run's spec (Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/01_SPEC.md` §6) pre-decides the mandated items; the lead's standing rules decide the rest (adopt a clear win: retires host code or a deviation, no behavior regression, testable headlessly).

## Class A: delivered on the re-vendor alone
- OptionsAppearance 8: one `ROW_VSPACER` under the library-built Skin tab's note (8 px, owner-visible).
- Core 21, WidgetsDragHandle 19: the secret-number readers (`positive`, `dhNumber`) ask `issecretvalue` first (LKA-25).
- Kit 72: a cheaper `M.__fire` (LIB-ORB-3) and the one-way registration recorder (LIB-DW-18); the suite runs unchanged.
- The LKA-7 receiver renames across fourteen majors: colon calls land as before.

## Class B: host change required
| # | Surface | Evidence | Touches | Blast radius | Recommendation |
|---|---|---|---|---|---|
| B1 | `O.SkinNoticeArm(spec, store, opts)` (OptionsSkinPickerQueue 2, LIB-PCS-25) | LibKa0s@v1.129.0 `CHANGELOG.md` *The skin notice's combat retry, owned by the library*; `docs/api/Options/version-40.5.47.3.7.2.9.18.3.1.4.21.1.13.7.5.8.8.12.2.1.2.5.2-docs.md` *O.SkinNoticeArm* | `core/SkinSetup.lua` | Replaces the host's `NOTICE_RETRY` block | **Mandated** (§6: every addon with `NOTICE_RETRY`) |
| B2 | Sim `d.panel.onShown(shown)` (Sim 7, SimPanel 12, LIB-ABT-13) | CHANGELOG *The step window says when it is shown*; `docs/api/Sim/version-7.3.12.5-docs.md` | `modules/Sim.lua` | Replaces `Host.WatchPanel`'s `HookScript` on the library window, reached by its global name | Adopt: retires a host hook, same repaint count |
| B3 | Slash descriptor `isPerfHeld` (Slash 24, LIB-ABT-6 / LIB-PCS-10) | CHANGELOG *The perf-hold refusal*; `docs/api/Slash/` v24 doc | `settings/Slash.lua`, `core/LifecycleSetup.lua` | Additive field; a feature verb under the perf hold alone now refuses where it acted | Adopt: closes slash-commands-§7 *Which refusal, by hold* (KickCD refuses feature verbs, so it owes the perf line) |
| B4 | Sim `d.panel.close = false` (SimPanelRender 5, LIB-RNG-3) | CHANGELOG *A pinned step panel, said in the descriptor* | `modules/Sim.lua` | Replaces `Host.PinPanel` / `UnpinPanel`, but pins the idle panel too | Decline: a regression of the idle panel's close mark and Escape |
| B5 | DebugLog `unchangedSuffix` (DebugLogGates 2, LIB-CM-17) | CHANGELOG *The change gate counts what it held back* | `core/DebugLogSetup.lua` | Additive wording | Decline: no host counter to retire |
| B6 | `O.TextRow` `gapBelow` / `O.Section` `gapAbove` (OptionsWidgets 47, #127) | CHANGELOG *A note's gap below it*; `inputs/issue-LK-127.md` | none | n/a | Decline: KickCD is "Clean, nothing to change" in the site survey |
| B7 | Function tooltips (OptionsWidgets 47, #133) | CHANGELOG *Function tooltips* | none | n/a | Decline: no state-dependent tooltip |
| B8 | `lib.CreateMediaPicker` (OptionsMedia 5) | CHANGELOG *A public media picker* | none | n/a | Decline: no host media picker |
| B9 | `Core.PixelStop` / `RefreshPixels`, Footer `pixelStopAt` (CorePixel 3, Widgets 32, #132) | CHANGELOG *The pixel watch stops where the host says* | none | n/a | Decline: no chrome under a foreign frame |
| B10 | `place.width` (WidgetsDragPlace 3, #131) | CHANGELOG *The width a placed handle takes* | none | n/a | Decline: plain geometry |
| B11 | `btn:SetTint` (WidgetsHeader 4, v1.126.0) | CHANGELOG v1.126.0 *A header mark's rest tint* | none | n/a | Decline: no host header |
| B12 | `Skin.Escape` (Skin 19, LIB-TC-35) | CHANGELOG *A color token's inline escape* | `core/SkinSetup.lua` | Different shape from `NS.SkinEscape` | Decline |
| B13 | IconBrowser `fileIdOnly`, `onPickerOpen` / `onPickerClose` (IconBrowser 4) | CHANGELOG *The icon browser: a FileDataID-only request and a pool-safe swatch picker* | none | n/a | Decline: no icon browser |
| B14 | Kit 71 `afterSuite`, kit 72 `M.__hooks` / `M.__fireHooks` | CHANGELOG v1.128.0 *The kit's per-suite hook*; v1.129.0 *Test kit* | `tests/` | n/a | Decline: no need |

## Class C: whole-module
| # | Major | Recommendation |
|---|---|---|
| C1 | `LibKa0s-Export-1.0` (new at v1.129.0) | Decline: no table view to export |
| C2 | `LibKa0s-Recipes-1.0` (new at v1.127.0) | Decline: no recipe data |

Settled by earlier bundles and not re-offered (no premise moved in this range): TooltipBlock, ForeverDB, Verdict, Toast, Feed, Callout and Charts, none looked up by KickCD (3e). The v1.125.0 to v1.128.0 Feed members (corner count, icon look, bar opacity, strata) and the ForeverDB full-aware lookups fall under them.

## Mandated items checked and not applicable here
- `LIB-*` addon sides: `plan-data/work/KickCD.json` carries no `LIB-*` finding for KickCD.
- #127 sites: none named for KickCD (B6).
- The repo-specific mandates (LootHistory, AuraMaster, TradeCraft, PremadeGroupsFilterExtension, ItemSearch, CharacterLedger) name other addons.
