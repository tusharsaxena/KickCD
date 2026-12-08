# KickCD — Execution Plan (2026-12-08)

Ordered, checkable steps for the remediation engagement. Each is keyed to a `02_DEVIATIONS.md` id.
Gate after every sprint: `lua tests/run.lua` and `KA0S_KIT_CLIENT=forever lua tests/run.lua` (both
0 failed), and `ka0s-bounded luacheck .` (0/0), all through `~/.claude/dev-copilot/bin/ka0s-bounded`.
Starting baseline (this audit): 1954/0/1 Retail, 1944/0/11 Forever, 0/0 lint, CCN max 18 (1 warning).

## Sprint 1: stand-down (the two Mediums first)

- [ ] **E-08 / E-02, tests first.** In `tests/test_disabled.lua`, add the armed-timer cases: a
  skin-notice combat retry, and a set-log debounce from one `/kcd set`, then disable, then
  `#__timers() == 0`. Confirm both go **red** at HEAD.
- [ ] **E-02.** Move the skin-notice retry (`core/SkinSetup.lua:519-524`) to a `C_Timer.NewTimer`
  handle, canceled from `NS.HideSkinPicker()`. Flush or cancel the set-log debounce
  (`settings/SchemaSetup.lua:104`) in `standDown()`. Both cases go green.
- [ ] **E-08 / E-01, tests first.** Add the case "probe started, disable → empty registry,
  `PLAYER_REGEN_DISABLED` with zero writes". Confirm it goes red.
- [ ] **E-03 + E-01.** Rebuild the probe on an AceEvent target (`NS.NewBusTarget`). Stop it from
  `standDown()`. Refuse `start` while `NS.IsDown()`, with the line chosen by hold. The case goes green.
- [ ] **E-08.** Assert the step-6 reach (`fireAt` count ≥ 1 per event, with a `-- red under:`
  comment), add step 8's *Sim mode* gray and no-write check, and add the step-1 `T_on` baseline.

## Sprint 2: the reserved verb

- [ ] **E-04.** Add a top-level `probe` row to `COMMANDS` (`core/KickCD.lua:277`). Keep
  `debug probe` as its alias. Update `modules/Probe.lua:469` and `:486`.
- [ ] **E-04.** Decide whether `probe` is live while disabled. Pin the decision in
  `tests/test_disabled.lua`'s `LIVE` list, or let the refusal case pick it up.
- [ ] **E-04.** Update `docs/slash-dispatch.md` (the `probe` row), `docs/forever-probes.md` (the
  verb to type, and "enable the addon first"), `README.md` only if Usage lists debug verbs, and
  regenerate `docs/test-cases.md` with `lua tests/run.lua --list`. Update the README test badge to
  the new passed count.

## Sprint 3: docs sync

- [ ] **E-05.** Documentation map: move the `forever-probes.md` row to `### Conditional`, add the
  `known-limitations.md` and `taint.md` *Not applicable* rows, and restate the `midnight-quirks.md`
  trigger.
- [ ] **E-07.** Name `db.global.probe` and `db.global.skinNotice` in `docs/schema.md` and in
  `docs/ARCHITECTURE.md` → `## Settings schema`, with key, owner and writers.
- [ ] **E-06.** Spill `## Skins` (`docs/ARCHITECTURE.md:332-501`) to `docs/skins.md`, register it in
  Tier 3, and re-measure the hub, quoting the figure dated.
- [ ] **C-15.** `tests/test_switched_sections.lua:7`: `§22` → `options-ui-§22`.
- [ ] **E-10.** Reword `.pkgmeta:15-20`'s comment to v2.127.0's packaging reason.
- [ ] Re-run the bare-`§N` sweep and the doc-register count from `03_EVIDENCE.md` E12. Both are
  expected to be clean.

## Sprint 4: record and housekeeping (before the next tag)

- [ ] **B-04.** Add a characterization case for `fitBlock`, then refactor it to CCN ≤ 15 through a
  named edge-lookup local (not an anonymous dump, AP #52).
- [ ] **B-04.** Run `bash tests/_kit/run-automated-tests.sh --release <ver>` from a clean tree.
  Confirm `suites.complexity.warnings == 0`, `blindFiles == 0` and `crashedFiles == 0`. Write
  `ANALYSIS.md`, including `## Preview and simulation data`, which this release owes as KickCD's
  first after v2.87.0. Set the Disposition for `core/KickCD.lua` and `modules/IconGrid_Render.lua`
  in the band table.
- [ ] **E-09.** Relabel #38 from `state:triaged` to `state:done`. Open no new issue: an adoption
  decline, if one arises, goes into the documentation collation, not the issue store.

## Exit criteria

- 0 Medium and 0 Low rows open against this bundle's ids, except `E-06` if the owner prefers to
  record the hub length dated instead of spilling.
- `tests/test_disabled.lua` proves the probe, both timers and the *Sim mode* entry stand down.
- `RESULTS.md`'s newest row measures HEAD with max CCN ≤ 15.
