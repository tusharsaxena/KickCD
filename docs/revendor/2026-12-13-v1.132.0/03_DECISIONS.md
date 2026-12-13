# Decisions: LibKa0s v1.131.1 -> v1.132.0

No interview: the run's brief (RV-KC of Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`) has the executor decide, and makes no GitHub writes.

| Candidate | Class | Decision | Source |
|---|---|---|---|
| Perf `client:` line (LK-136) | A | delivered on the copy; smoke DIAG-50 | CHANGELOG v1.132.0 |
| Lock frame preview sentence (LK-135) | A | delivered on the copy | CHANGELOG v1.132.0 |
| Sample "you" + real-name check (LK-138) | B | **adopt the check**: nothing draws the player, so no `SampleYou` swap; `tests/test_sim_real_name.lua` pins it under `T.assertNoRealName` (the unlocked preview, all four scenarios on both clients, plus a planted read proving the check is live). Smoke SIM-26 | run brief, owner ruling on #138 |
| `W.Fold` / minimize mark (LK-137) | B | never (structural): no host window with a minimize control | executor |
| Frame picker (LK-FP) | B | never (structural): the cast bar attaches to KickCD's own grid only | executor |
| Muted tab (LK-TABS) | B | never (structural): no section switch on a tab | executor |
| SkinEUI checkbox keys (LK-EUI) | B | never (structural): no checkbox passes them | executor |

Would-be issues (not filed; this run makes no GitHub writes): none. Every decline is structural and needs no tracking issue; a future window or attach target would take the surface at its own adoption.

Also landed in this run on the same item, from LibKa0s#135's KickCD rows (not library surfaces):
- **KC RV130-1**: the options-ui-§21 "Needs <label>." tails on every Cast bar row (under *Enable cast bar*) and every Text label row (under *Show label*), with the location on other tabs. Composed blocks pass the composer's `needs`; hand-built rows and skin companions append the same localized sentence. Wording only. Smoke PANEL-41.
- **KC KC-SD-1**: `docs/midnight-quirks.md`'s *Probe results: in combat, EVERY DurationObject getter is secret* and *Empowered casts* sections restored from `534191f^`, outside the vendored block.
- **KC-G48-1**: fixed upstream in WowAddonStandards (STD-136, `preview-mode.md`, v2.131.1); nothing in KickCD.
