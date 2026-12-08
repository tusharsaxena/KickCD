# 05 — Final summary (KickCD review, 2026-12-08)

*This summary is written as if every change in `02_PROPOSED_CHANGES.md` has landed and every check
in `03_SMOKE_TESTS.md` has passed. Until then it describes intent, not a record.*

## Headline

This cycle closes three leaks in KickCD's disabled state and clears the one complexity warning
blocking the next release. It also gives the WoW Forever hot path its first offline measurement.
A disabled KickCD no longer shows the skin picker at login, no longer keeps a Forever probe
recording into SavedVariables, and no longer re-registers the Spells page's events after a combat
reload. The drag-strip fitting function was split along its two symmetric edges. A smaller round
of text and robustness fixes followed.

## Counts

`Critical fixed: 0, High fixed: 0, Medium fixed: 4, Low fixed: 6`. Nothing was deferred.

## Changes by theme

### T1: One stood-down question, asked everywhere

- **What changed:** the skin notice, the Forever probe and the Spells page now ask `NS.IsDown()`.
  `standDown` stops a running probe.
- **Why it mattered:** a disabled addon has to be inert (slash-commands-§7). The notice asked a name
  KickCD never defined, so the guard was always false.
- **Findings:** F-001, F-004, F-007. **Changes:** C-01, C-04, C-06.
- **Files:** `core/SkinSetup.lua`, `core/LifecycleSetup.lua`, `modules/Probe.lua`,
  `settings/Spells.lua`, `tests/test_disabled.lua`, `tests/test_probe.lua`, `tests/test_skinsetup.lua`.

### T2: Get the release gate back to zero warnings

- **What changed:** `fitBlock` reads its top and bottom bounds through one named `edgeFrame`. A
  characterization test pins the six placements.
- **Why it mattered:** CCN 18 blocked the tag (automated-tests-§3).
- **Findings:** F-002. **Changes:** C-02.
- **Files:** `modules/IconGrid_Handle.lua`, `tests/test_icongrid_handle.lua`.

### T3: Measure the Forever hot path

- **What changed:** `tests/perf.lua` loads the Forever world under `KA0S_KIT_CLIENT=forever` and has
  a `spellPollRanks` scenario.
- **Why it mattered:** the rank resolver runs on every Forever poll and tick and had no measurement.
- **Findings:** F-003. **Changes:** C-03.
- **Files:** `tests/perf.lua`, `docs/performance.md`.

### T4: Probe hygiene

- **What changed:** fired timers are pruned, the spellbook signature is derived from `P.SPELL_LOCK`,
  and `clear` resets it.
- **Findings:** F-005, F-006. **Changes:** C-05. **Files:** `modules/Probe.lua`, `tests/test_probe.lua`.

### T5: Text and robustness

- **What changed:** "Units", not "Grid", in the TOC comment and the smoke checklist. The `/kcd debug`
  rows and probe lines are localized. The sim's stood-down refusal is guarded.
- **Findings:** F-008, F-009, F-010. **Changes:** C-07, C-08, C-09.
- **Files:** `KickCD.toc`, `docs/smoke-tests.md`, `core/KickCD.lua`, `modules/Probe.lua`,
  `modules/Sim.lua`, `locales/enUS.lua`.

## API / behavior changes

- `/kcd debug probe start` now refuses while the addon is disabled (`probe not started: stood down`).
  `/kcd disable` stops a running probe.
- A disabled KickCD never shows the one-time skin notice. It still records the notice as seen.
- No new slash verbs, settings keys or SavedVariables keys. Locale keys are added for the
  `/kcd debug` rows and the probe lines (enUS wording unchanged).

## Saved-variable / migration notes

None. There is no schema change.

## Deprecated-API migrations

None.

## Performance impact

The only measurement is the new Forever offline scenario, `spellPollRanks`, from
`KA0S_KIT_CLIENT=forever lua tests/perf.lua`, recorded in `docs/performance.md` by C-03. No
before/after figure exists for it. The Retail scenarios are unchanged by design.

## Test and complexity movement

- **Before:** Retail 1954 passed / 1 skipped. Forever 1944 passed / 11 skipped (1955 registered).
- **After:** about +13 cases (C-01 +2, C-02 about +6, C-04 +2, C-05 +1, C-06 +1, plus any C-09 case).
  `docs/test-cases.md` and the README badge move with each commit.
- **Watch list:** `fitBlock` is expected to leave the warned list (18 → under 15), confirmed by the
  next release regeneration. `core/KickCD.lua` and `modules/IconGrid_Render.lua` stay in the
  1000–1500 band and need a Disposition then.

## Known follow-ups

- In-client Forever `/kcd perf` capture, so the bucket figures back the offline scenario.
- PanelMaster and PrettyChat also reference a `NS.IsStoodDown` they may not define (`grep` only,
  not reviewed here). Their own reviews should check it.
- Re-vendor to LibKa0s v1.128.0 when the collection sweep reaches KickCD. That is not a defect.

## Verification evidence

`03_SMOKE_TESTS.md`, with the sign-off table filled in, and the commit range implementing
RV-KC-01 … RV-KC-10.

## Suggested PR description

```
KickCD review 2026-12-08: stand-down leaks, release-gate CCN, Forever perf runner

- F-001: the skin notice asks NS.IsDown (was the undefined NS.IsStoodDown), so a disabled
  KickCD shows no picker and arms no combat retry
- F-004: standDown stops the Forever probe; probe start refuses while stood down
- F-007: the Spells page registers its events only while the addon is up
- F-002: fitBlock reads both edges through edgeFrame; CCN 18 -> under 15 (tag gate)
- F-003: tests/perf.lua runs on the Forever world, new spellPollRanks scenario
- F-005/F-006: probe timer list bounded, signature derived from SPELL_LOCK
- F-008/F-009/F-010: Units naming in TOC/smoke docs, /kcd debug rows localized,
  sim refusal guarded

Tests: Retail/Forever both green; docs/test-cases.md and badge regenerated per commit.
```
