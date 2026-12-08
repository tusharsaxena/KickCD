# 04 — Execution plan (KickCD review, 2026-12-08)

The finding and change IDs are those in `01_FINDINGS.md` and `02_PROPOSED_CHANGES.md`. There is no
upstream milestone, because no finding is `[upstream]`. Work lands on the current feature branch
(or a `feat/<date>-<topic>` branch) at the owner's direction (versioning-git). Every task's exit
criterion includes the green gate: both clients' `tests/run.lua`, `luacheck .` 0/0, and the seed
unittest. Every task that adds cases regenerates `docs/test-cases.md` with
`lua tests/run.lua --list > docs/test-cases.md` and moves the README `[tests]` badge **in the same commit**.

## M1: the stand-down fixes (F-001, F-004, F-007)

**Done when:** a disabled KickCD shows no notice, arms no notice timer, stops a running probe and
refuses to start one, and builds the Spells page without registering events. Each of these is
pinned by a case carrying a `-- red under:` comment.

| Task | Role | Implements | Files |
|---|---|---|---|
| M1-T1 | lua-fixer | C-01 (F-001) | `core/SkinSetup.lua`, `tests/test_skinsetup.lua` (or `tests/test_disabled.lua`) |
| M1-T2 | lua-fixer | C-04 (F-004) | `core/LifecycleSetup.lua`, `modules/Probe.lua`, `tests/test_probe.lua` |
| M1-T3 | lua-fixer | C-06 (F-007) | `settings/Spells.lua`, `tests/test_disabled.lua` |

**Checkpoint A:** the owner runs smoke C-01 and C-04 in the client before M2.

## M2: the release-gate refactor (F-002)

**Done when:** a characterization test pins `fitBlock`'s six edge choices and passes before and
after the refactor, and a scratch run of the complexity suite reports `0 warnings`. That scratch run
informs the commit and is not committed.

| Task | Role | Implements | Files |
|---|---|---|---|
| M2-T1 | test-author | C-02, characterization half | `tests/test_icongrid_handle.lua` |
| M2-T2 | lua-refactorer | C-02, refactor half | `modules/IconGrid_Handle.lua` |

**Checkpoint B:** the owner runs smoke C-02 on both clients.

## M3: Forever measurement and probe hygiene (F-003, F-005, F-006)

**Done when:** `KA0S_KIT_CLIENT=forever lua tests/perf.lua` exits 0 with a `spellPollRanks` row,
`docs/performance.md` names it with today's figure, and the probe's timer list is bounded by a case.

| Task | Role | Implements | Files |
|---|---|---|---|
| M3-T1 | perf-author | C-03 (F-003) | `tests/perf.lua`, `docs/performance.md` |
| M3-T2 | lua-fixer | C-05 (F-005, F-006) | `modules/Probe.lua`, `tests/test_probe.lua` |

## M4: text and docs (F-008, F-009, F-010)

**Done when:** no "Grid page" step text remains in `docs/smoke-tests.md`, the TOC comment reads
Units, the debug rows route through `NS.L` with no dead keys, and the sim refusal is guarded.

| Task | Role | Implements | Files |
|---|---|---|---|
| M4-T1 | docs | C-07 (F-008) | `KickCD.toc`, `docs/smoke-tests.md` |
| M4-T2 | ux-cleanup | C-08 (F-009) | `core/KickCD.lua`, `modules/Probe.lua`, `locales/enUS.lua` |
| M4-T3 | lua-fixer | C-09 (F-010) | `modules/Sim.lua` (and `locales/enUS.lua` if a key is added) |

## Critical path and concurrency map

- `modules/Probe.lua` is touched by **M1-T2, M3-T2 and M4-T2**, so these three must serialize in
  that order. `tests/test_probe.lua` is shared by M1-T2 and M3-T2.
- `tests/test_disabled.lua` is touched by M1-T1 (if the case goes there) and M1-T3, so they serialize.
- `locales/enUS.lua` is touched by M4-T2 and possibly M4-T3, so they serialize.
- `docs/test-cases.md` and `README.md` (the badge) are touched by every case-adding task. Each task
  regenerates them in its own commit, so tasks that add cases cannot be merged in parallel without a
  rebase-regenerate step.
- **Parallelizable:** M2 (`modules/IconGrid_Handle.lua`, `tests/test_icongrid_handle.lua`) and M3-T1
  (`tests/perf.lua`, `docs/performance.md`) share no file with each other or with M1, apart from
  the inventory regeneration noted above. M4-T1 is disjoint from everything.

## Commit strategy

One commit per task, each ending with the attribution lines the session supplies:

- `RV-KC-01: the skin notice asks NS.IsDown, so a disabled KickCD shows no picker (F-001)`
- `RV-KC-02: standDown stops the Forever probe; the probe refuses to start while down (F-004)`
- `RV-KC-03: the Spells page registers its events only while up (F-007)`
- `RV-KC-04: pin fitBlock's edge choices before the refactor (F-002)`
- `RV-KC-05: fitBlock reads its two edges through edgeFrame, CCN 18 to under 15 (F-002)`
- `RV-KC-06: tests/perf.lua runs on the Forever world; spellPollRanks scenario (F-003)`
- `RV-KC-07: probe timers pruned, signature from SPELL_LOCK, clear resets it (F-005, F-006)`
- `RV-KC-08: Units, not Grid, in the TOC comment and the smoke checklist (F-008)`
- `RV-KC-09: /kcd debug rows and probe lines through NS.L (F-009)`
- `RV-KC-10: guard NS.Slash.cli in the sim's stood-down refusal (F-010)`

No version bump and no `docs/automated-tests/` regeneration happen in this plan. The watch list
moves at the next release run (`/dev-copilot:bump-version`).
