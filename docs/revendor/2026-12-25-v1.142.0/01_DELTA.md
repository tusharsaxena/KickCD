Delta: LibKa0s v1.141.0 -> v1.142.0

Item PIL-RV2 (KickCD) of the Ka0sAddonsCommonTasks settings/release run, branch
`feat/2026-12-24-settings-release` (re-opened after the pilot merge; owner go-ahead 2026-12-25). The same
payload-only re-vendor the other 20 addons took in round 2. Payload taken from the pushed tag v1.142.0 (commit `5c3c73b7`):
`git -C ../LibKa0s archive v1.142.0 LibKa0s testkit tools | tar -x -C <scratch>/new`.

## Pre-flight (Step 0, this addon)

Newest single-tag bundle `2026-12-24-v1.141.0` states base v1.140.1; the provenance line at `d79bd3c^` (the
parent of the commit that rolled it to v1.141.0) names v1.140.1. ok, no base correction.

## 3a. Claimed version, and the base

- `grep -n Bundles CLAUDE.md` -> `Bundles [LibKa0s](...) v1.141.0 (MIT).`
- Last payload commit: `fd20b74 LN-RV2-KickCD: re-vendor LibKa0s v1.140.1`. The v1.141.0 re-vendor `d79bd3c`
  was a provenance-only roll: v1.141.0 changed only Forever-pruned files (ForeverDB.IsToy), so no shipped byte
  moved. The v1.141.0 extract matches `libs/LibKa0s` (prune-aware) and `tests/_kit`: payload-matches.
- Base: **v1.141.0**. `git -C ../LibKa0s log --oneline v1.141.0..v1.142.0`: the `PIL-COV-LK` coverage report and the
  `PIL-BLD-LK` build (`592718af` call-out, `db0f4b4c` waypoint arrow, `25bbd0c8` toast, `9b62f339` feed, `256e544a`
  fixed-by-design register, `f238286e` review fixes, `c92eb69c` release, then release records to `5c3c73b7`).
- `git -C ../LibKa0s diff --stat v1.141.0 v1.142.0 -- LibKa0s testkit`: Callout.lua, CalloutSettings.lua, Feed.lua,
  FeedInput.lua, FeedModel.lua, Toast.lua, WaypointArrow.lua, WaypointArrowSettings.lua (177+/26-); no `testkit/`
  change, no new or removed payload file.

## 3b. Actual version

`diff -rq` of the v1.141.0 extract against the vendored `libs/LibKa0s` shows only the Forever-pruned files and the
undeclared icons/sounds; `tests/_kit` is identical to the v1.141.0 testkit. Claim and bytes agree.

## 3c. Per-file minor delta

| File | Major | v1.141.0 | v1.142.0 |
|---|---|---|---|
| Callout.lua | `LibKa0s-Callout-1.0` | 8 | 9 |
| CalloutSettings.lua | `LibKa0s-Callout-1.0` | `SETTINGS_MINOR = 7` | 8 |
| WaypointArrow.lua | `LibKa0s-WaypointArrow-1.0` | 5 | 6 |
| WaypointArrowSettings.lua | `LibKa0s-WaypointArrow-1.0` | `SETTINGS_MINOR = 3` | 4 |
| Toast.lua | `LibKa0s-Toast-1.0` | 5 | 6 |
| Feed.lua | `LibKa0s-Feed-1.0` | 5 | 6 |
| FeedModel.lua | `LibKa0s-Feed-1.0` | `MODEL_MINOR = 9` | 10 |
| FeedInput.lua | `LibKa0s-Feed-1.0` | `INPUT_MINOR = 3` | 4 |

Every other file at its v1.141.0 minor. No cross-major skew; no new `NEEDS_*` floor (CHANGELOG v1.142.0).

## 3d. Diffs

After the whole copy and before the prune, `diff -rq` both directions of `<scratch>/new/LibKa0s` vs `libs/LibKa0s`
and `<scratch>/new/testkit` vs `tests/_kit` printed nothing. After the prune, see `05_SUMMARY.md`.

## 3e. Consumption map

`grep -rnE 'LibKa0s-(Callout|Toast|Feed|WaypointArrow)' --include='*.lua' --exclude-dir=libs --exclude-dir=_kit .`:
no hit, and no `Callout`, `Toast`, `Feed` or `WaypointArrow` reference anywhere in addon code or tests. The four
majors that moved load through `LibKa0s.xml` but this addon consumes none of them. None of KickCD's consumed majors moved.

## 3f. Kit revision

`Kit.VERSION = 81` in both the tag's `testkit/framework.lua:20` and `tests/_kit/framework.lua:20`; the kit is
unchanged by the tag. The pairing rule is satisfied by the whole-folder copy.

## 3g. Contract delta

No consumed major moved a minor. The v1.142.0 *What a consumer owes* lists apply only to a host that adopts or pins
Callout, WaypointArrow, Toast or Feed; this addon does neither. **Blockers:** none.

## 3h. Unrecorded vendored tags

The vendored-minus-recorded listing is empty (v1.141.0 is recorded in `2026-12-24-v1.141.0`). No span bundle.

## 3i. Icon declaration

`LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, expand, eye, info, minimise, move,
ph:question, reset, segment, settings, volume-high.` is the next line under the provenance line: kept as it stands (the tag
adds or removes no icon).

## 3j. Tests assuming the whole icon folder

Unchanged since v1.141.0. No blocker.

## 3k. Forever declaration

`LibKa0s forever: no.` (one line). The tag's `LibKa0sForever.xml` lists the same seven files as v1.141.0
(ForeverDB.lua, ForeverDBCreatures.lua, ForeverDBLoad.lua, ForeverDBSpots.lua, Recipes.lua, RecipesForever.lua,
GatherNodes.lua); none is also in `LibKa0s.xml`. Code check: comment hits only (`tests/run.lua:368`, `tests/wow_mock.lua:173-174`), so
`no` is right. `KickCD.toc` names no `LibKa0sForever.xml`; nothing to change. The tag's
`tools/prune-icons.lua` reads the forever line and pruned the seven files plus `LibKa0sForever.xml` (8 removed).
