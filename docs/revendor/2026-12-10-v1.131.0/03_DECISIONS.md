# Decisions: LibKa0s v1.130.1 -> v1.131.0

No interview: this run (PF-RV-KCD of Ka0sAddonsCommonTasks `docs/2026-12-10-PERF_FINDINGS_REMEDIATION/`) pre-decides the adoptions. Its brief: adopt nothing beyond what the run needs (the delta is PF-LK-01/02/04), and record every other candidate as declined in this bundle. The run makes no GitHub writes.

| Candidate | Class | Decision | Source |
|---|---|---|---|
| Perf `(no bucket fired)` (PF-LK-01) | A | delivered on the copy | run brief |
| Skin picker close default (PF-LK-04) | A | delivered on the copy; pinned by a host test in this run | run brief, owner ruling 2026-12-10 |
| TooltipBlock `perfParent` (PF-LK-02) | B | declined, **never** (structural): KickCD builds no tooltip block | run brief |

Would-be issue (not filed; this run makes no GitHub writes): none. The one decline is structural and needs no tracking issue, since KickCD has no block to pass a parent from; a future block would take `perfParent` at its own adoption.
