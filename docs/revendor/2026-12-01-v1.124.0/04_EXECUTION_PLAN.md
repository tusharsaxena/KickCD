# 04 Execution plan (KickCD): LibKa0s v1.113.0 -> v1.124.0

Run: Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/`, branch
`feat/2026-12-01-revendor-libka0s-v1-124`. Git is the state: an item is done when a commit whose
subject starts `<ID>: ` exists on the branch.

| Order | Item | Milestone | What | Depends on | Smoke |
|---|---|---|---|---|---|
| 1 | RV124-KC | M1 | Re-vendor LibKa0s v1.113.0 -> v1.124.0 (blockers: kit suite `test_toc_paths`, degraded Options stub carries the five IconChooser members) | - | SM-01 |
| 2 | RV124A-KC | M2 | Clear-win adoption `tipfollow`: the icon tooltip on Tooltip minor 2 `PlaceOr` / `FollowGrowth` / `HideFor`, the bespoke size hook retired; this bundle's 02-05 land with it | RV124-KC | GRID-27 |
| 3 | PS-KC | M2 | DragHandle place spec on the grid and cast bar strips (#120), per the lead's PS-* detail rulings | RV124A-KC | GRID-28, CAST-24, SIM-23 |
| 4 | SD124-KC | M3 | Comprehensive sync-docs | M2 | - |

Each item: characterization tests first (asserting what is drawn or stored), then the new-behaviour
test, then the adoption. Gate per commit: `ka0s-bounded luacheck .` 0/0, `ka0s-bounded lua
tests/run.lua` and `KA0S_KIT_CLIENT=forever` both 0 failed, the seed-contract unittest, the 1500-line
cap, `tests/perf.lua`; `docs/test-cases.md` regenerated and the README badge in step.
