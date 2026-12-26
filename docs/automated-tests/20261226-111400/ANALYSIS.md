# Analysis: 20261226-111400 (refused release run, 2.1.0 → 2.2.0)

`/dev-copilot:bump-version 2.2.0` Step 2 battery at eb10cc1. **Release gate refused on Perf**: lint 0/0 over
193 files, tests 2185 passed / 0 failed / 1 skipped, complexity 0 warnings (max CCN 15, blindFiles 0,
crashedFiles 0), but perf `fail` with 1 budget over of 57: `simStartPull` bytes 267,739 against the
265,600 ceiling (0.8% over; ms, api, frames and widgets all within).

## Cause

Not a code regression, and not noise either (this write-up first called it noise; corrected once the cause
was found). The figure is deterministic for the arguments the battery passes: `tests/perf.lua --out
<bundle>/perf.json` with no `--label` reads 267,739 at eb10cc1 and 267,659 at d92c718 (before the
2026-12-26 test and sim re-look), while the same file run bare or with `--label` reads 262,523. The ceiling
had been set from a bare run. The fix re-sets the simStartPull ceilings from the release shape by
tests/perf.lua's own rule (commit "REL: perf ceiling: ...").

## Disposition

Nothing was bumped on this run. It stays as the record of the refusal (automated-tests-§3, the bundle is the
evidence for the decision either way).
