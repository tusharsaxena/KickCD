# Summary (KickCD): LibKa0s v1.113.0 -> v1.124.0

Re-vendor commit: RV124-KC of Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/`. This file records Steps 0 to 4 only. Milestone M2 adds `02_CANDIDATES.md`, `03_DECISIONS.md` and `04_EXECUTION_PLAN.md` to this bundle, and its item PS-KC (the DragHandle place spec, adopted by owner ruling) extends this summary with its commit.

- **Tag:** v1.113.0 -> v1.124.0. The base comes from the CLAUDE.md provenance line, and the Step 0 pre-flight is ok. `01_DELTA.md` has the per-file minor table. The kit moves from revision 60 to 68.
- **Span bundle:** `docs/revendor/2026-12-01-v1.109.0-v1.111.0/` records two tags vendored by sweeps with no bundle.
- **Delivered with the copy (class A):** the new majors ForeverDB, Verdict, Feed and TooltipBlock are loaded but not looked up. The rest is additive members under Core, Tooltip, Media, Widgets, Options, IconBrowser and Sim, and none of them needs a host change.
- **Blockers, fixed in this commit:**
  1. `tests/run.lua` declares the kit suite `{ name = "test_toc_paths", dir = "tests/_kit/" }`. Every path named in a `KickCD.toc` comment resolves.
  2. The degraded Options stub in `settings/OptionsSetup.lua` carries Options 39's five instance members: `IconChooser`, `IconChooserLease`, `IconChooserStandDown` and `IconChooserStandUp` as no-ops, and `IconChooserIsStoodDown` answering false. The `tests/test_surface_parity.lua` by-name case passes again.
  3. `tests/test_options_panel.lua`'s count of Options-major files, derived from the vendored XML, re-pins from 23 to 24 because `OptionsIconChooser.lua` joined it.
- **Icons:** the `LibKa0s icons:` line is kept as written, with 14 names. The prune kept the declared icons and removed 362 sound files, because there is no `LibKa0s sounds:` line. The tag's new `media/icons/CREDITS.txt` ships with the payload. README credits are unchanged, because the icon sets that ship did not change.
- **Dead stub mirrors:** none.
- **Gate:** `ka0s-bounded luacheck .` gives 0 warnings / 0 errors in 182 files. `ka0s-bounded lua tests/run.lua` gives 1931 passed, 0 failed, 1 skipped (1932). `KA0S_KIT_CLIENT=forever` gives 1921 passed, 0 failed, 11 skipped (1932). The seed tests ran 56, OK. The largest authored file is 1102 lines, under the 1500 cap.
- **Adopted / declined / unreached:** the run decided these upfront (`03_DECISIONS.md`). Adopted: `tipfollow` (RV124A-KC) and `placespec` (PS-KC, owner ruling). Declined: none. Every other new surface is recorded as not applicable in `02_CANDIDATES.md`.

## M2

- **RV124A-KC (tipfollow).** `modules/IconGrid_Render.lua`'s icon tooltip now places through `Tip.PlaceOr(tip, btn, nil, group)` and follows late growth through `Tip.FollowGrowth(tip, btn)`; OnLeave hides through `Tip.HideFor(GameTooltip, self)`. Retired: `placedIcon`, `sizeHooked`, `replacing`, `onTipSizeChanged`, `hookTipSize` and `releaseIconTip`. Feature-detected: a Tooltip 1 copy keeps the PlaceBeside / PlaceAttached / attach-above chain and the GetOwner hide guard; no major keeps the relative point. Tests: the existing placement and growth cases in `tests/test_icongrid_render.lua` pass unchanged; four cases added (the next-frame pass, the owner-checked hide, the Tooltip 1 fallback, the retired hook). Smoke: GRID-27. Gate: luacheck 0/0 in 182 files; Retail 1935 passed, 0 failed, 1 skipped (1936); Forever 1925 passed, 0 failed, 11 skipped (1936); seeds OK; perf no ceiling breach; largest authored file 1090 lines. `docs/test-cases.md` regenerated (it also picks up the two `test_toc_paths` cases RV124-KC added) and the README badge set to 1935/1935.
- **PS-KC (placespec).** Pending; this summary is extended with its commit.
