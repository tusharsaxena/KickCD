# 03 Decisions (KickCD): LibKa0s v1.113.0 -> v1.124.0

Pre-decided by Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/00_PLAN.md` ("Owner rulings",
asked upfront on 2026-12-01, and the lead's detail rulings). No interview, and no issues are filed
(owner rulings of 2026-11-06 and 2026-12-01).

| Candidate | Decision | Ruling | Item | Reason |
|---|---|---|---|---|
| tipfollow | **Adopted** | Clear-win adoptions: the lead adopts every candidate both discovery passes rated `adopt` | RV124A-KC | A like-for-like replacement of the module's own place-or-attach wrapper, growth hook and owner-checked hide, by the library surface extracted from this very code. Re-verified on the v1.124.0 tree: `PlaceOr` runs the same three-step chain and fallback, `owns()` is the same `rawequal(GetOwner())` test, and the existing placement and growth characterization cases pass unchanged. Feature-detected (`type(Tip.PlaceOr) == "function"`) so a Tooltip 1 copy keeps the old chain. |
| placespec | **Adopted** | DragHandle place spec (#120): adopt in all six (AbsorbTracker, AuraMaster, ConsumableMaster, KickCD, RangeMaster, QuickComms) | PS-KC | Owner ruling. Lead detail: `place = { extent = <frame>, grow = <growth> }`, no `onDrop` and no snap, so the addon's own save path keeps saving the point; every host move path calls `handle:Place()`; keep all three strip marks (AF-STRIP-AT); re-pin the draghandle and strip cases that move. |

Declined: none for KickCD (`plan-data/declined.tsv` lists no KickCD row). The surfaces in
`02_CANDIDATES.md` → *Checked and not applicable* are not candidates: nothing in KickCD to retire.
