# Candidates: LibKa0s v1.130.0 -> v1.130.1

Sources, in the spec's order: `git -C ../LibKa0s log --oneline v1.130.0..v1.130.1` (four commits: `97540632` the v1.130.0 merge, `67f4cb8f` kit revision 74, `8fbfb952` v1.130.1, `0fb3ee3e` the release record); the tag's `CHANGELOG.md` block `## v1.130.1 — 2026-12-10` (one item, *The runner reads perf rows wider than five columns*); the `Since` markers of `docs/api/<Major>/` for every major whose minor moved. **No major's minor moved** (01_DELTA 3c), so there is no `docs/api/<Major>/` document to diff. The one versioned document that moved is `docs/api/testkit/version-74-docs.md`, which states "no public member moves" (lines 19-21).

No blocker is re-offered here, and 3g found none.

## Class A: reached KickCD on the re-vendor alone (delivered, not offered)

| Item | What arrived | Evidence | Why no host change |
|---|---|---|---|
| SF-LIB, KC-AT-1 | Kit revision 74: `run-automated-tests.sh` counts and tables a perf scenario row wider than five columns when every field after the iteration count is a number; `RESULTS.md`'s Perf table is as wide as its widest row | CHANGELOG v1.130.1, *The runner reads perf rows wider than five columns*; `docs/api/testkit/version-74-docs.md:23-49` | KickCD's `tests/perf.lua:407-411` prints six columns (`scenario iters ms/iter api/iter book/iter bytes/iter`), all numeric after the name. The tag's own *What a consumer owes*: "KickCD's next automated-tests run records its seven scenarios with no change to its `tests/perf.lua`." This closes KickCD's side finding KC-AT-1 on the copy. The 20261209-191814 bundle (`suites.perf.scenarios` 0) is frozen and stays as it is; the next `/dev-copilot:wow-automated-tests` run is where the fix shows. |

## Class B: host change required (candidates)

None. No new descriptor field, public surface, row type or seam arrived in this range: no LibStub minor moved and the kit's public members are unchanged.

## Class C: whole-module

None. No major is new in this range. The majors KickCD does not look up are unchanged since the 2026-12-09 bundle's reading.
