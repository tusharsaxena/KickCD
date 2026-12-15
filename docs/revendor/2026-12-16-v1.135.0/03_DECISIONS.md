# Decisions: LibKa0s v1.134.0 -> v1.135.0

No interview: the round 8b grip brief (Ka0sAddonsCommonTasks `docs/2026-12-15-OWNER_FEEDBACK_ROUND8/plan-data/grip-brief.md`) decides the adoption, and lists KickCD under "all others: no grip of their own, re-vendor only".

| Candidate | Class | Decision | Source |
|---|---|---|---|
| 1 Library grips follow the lock | A | delivered on the copy | grip brief |
| 2 `isLocked` / `SyncResizeGrips` | B | never (structural): no grip of KickCD's own | grip brief, verified by grep |
| 3 Fold / Footer grip | B | never (structural): no Fold, no Footer | grip brief, verified by grep |

Would-be issues: none.
