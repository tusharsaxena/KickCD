# Analysis: 20261226-111400 (refused release run, 2.1.0 → 2.2.0)

`/dev-copilot:bump-version 2.2.0` Step 2 battery at eb10cc1. **Release gate refused on Perf**: lint 0/0 over
193 files, tests 2185 passed / 0 failed / 1 skipped, complexity 0 warnings (max CCN 15, blindFiles 0,
crashedFiles 0), but perf `fail` with 1 budget over of 57: `simStartPull` bytes 267,739 against the
265,600 ceiling (0.8% over; ms, api, frames and widgets all within).

## Why it is not a regression

The bytes figure moved with the run, not with the code. Two standalone `tests/perf.lua` runs straight after
it read `simStartPull` at 262,523 bytes at eb10cc1 and 262,443 at d92c718 (the tree before the 2026-12-26
test and sim re-look), both under the ceiling, with every other sim scenario within a few dozen bytes of
each other. The over is allocation noise from running the scenario after the full headless suite in one
process, so the ceiling was left as it is and the battery was re-run as a fresh release attempt.

## Disposition

Nothing was bumped on this run. The next bundle is the release run; this one stays as the record of the
refusal (automated-tests-§3, the bundle is the evidence for the decision either way).
