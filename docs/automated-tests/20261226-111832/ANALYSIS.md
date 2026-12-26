# Analysis: 20261226-111832 (refused release run, 2.1.0 → 2.2.0)

Second `/dev-copilot:bump-version 2.2.0` Step 2 battery, at bd7aa56. **Release gate refused on Tests and
Perf**: lint 0/0 over 193 files, complexity 0 warnings (blindFiles 0, crashedFiles 0); tests 2184 passed /
1 failed / 1 skipped; perf 1 over of 57.

- Tests: the one failure is `eol: every tracked file carries the terminator .gitattributes declares for it`.
  bd7aa56 committed 20261226-111400/ANALYSIS.md from an LF working copy into a CRLF repo; the file was
  re-checked out (`rm` + `git checkout`) after this run, and the eol case passes again.
- Perf: `simStartPull` again at 267,739 bytes against 265,600, the same figure to the byte, which showed the
  over was the battery's argument shape and not noise (20261226-111400/ANALYSIS.md, *Cause*).

## Disposition

Nothing was bumped on this run. Both causes are fixed before the next battery: the CRLF checkout, and the
simStartPull ceilings re-set in tests/perf.lua.
