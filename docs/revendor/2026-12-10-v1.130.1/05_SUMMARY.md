# Summary: LibKa0s v1.130.0 -> v1.130.1

- **Tag:** v1.130.0 -> v1.130.1. The base is the tag `CLAUDE.md:44` named (3a), confirmed by the last payload commit `98452ef` and by the payload matching the v1.130.0 extract. Step 0: ok, no base correction. 3h: no unrecorded vendored tag, so no span bundle.
- **Minors moved:** none. Every file in the tag's `LibKa0s.xml` keeps its v1.130.0 minor; no file added or removed, no floor raised, no cross-major skew. Kit 73 -> 74 (`run-automated-tests.sh`, `framework.lua`, `README.md`).
- **Free on the copy (class A):** kit revision 74's perf-row predicate (SF-LIB, KC-AT-1). KickCD's six-column `tests/perf.lua` table now counts and tables in the automated-test runner, closing side finding KC-AT-1 with no host change. It shows at the next `/dev-copilot:wow-automated-tests` run; the frozen 20261209-191814 bundle stays as recorded.
- **Contract blocker:** none (3g). No consumed major moved, and the kit document states no public member moves.
- **Icons:** `LibKa0s icons:` kept unchanged (14 names). The prune (`lua <extract>/tools/prune-icons.lua .`) printed `14 icon(s) declared; kept 17 file(s), removed 5825` (every undeclared Open Iconic and Phosphor name, and the whole Game-icons set) and `sounds none (no LibKa0s sounds: line); kept 0 file(s), removed 362`, the same set the v1.130.0 prune removed. No provenance split, no README credit change, no dead stub mirror, no README provenance line to remove.
- **Refresh file:** none (the tag is pushed and the provenance line named the previous tag).

## Step 4, recorded after the copy
- `cp -r <extract>/LibKa0s/. libs/LibKa0s/` and `cp -r <extract>/testkit/. tests/_kit/`. Both content diffs (`diff -r --strip-trailing-cr`) and both byte diffs were empty against the whole copy, before the prune. No file was deleted against an `Only in libs/LibKa0s` line (there was none). After the prune, `git status` lists only `tests/_kit/README.md`, `tests/_kit/framework.lua` and `tests/_kit/run-automated-tests.sh` as modified payload files.
- Provenance: `CLAUDE.md:44` rolled to v1.130.1; the `LibKa0s icons:` line under it is unchanged. `docs/testing.md:17` rolled to kit revision 74, from v1.130.1.

## Adopted
Nothing. There was no class B or class C candidate (02_CANDIDATES, 03_DECISIONS).

## Declined
Nothing, so no issue would have been filed (this run makes no GitHub writes in any case).

## Skipped or unreached
Nothing.

## Gates
| Commit | luacheck | Retail | WoW Forever | Seeds |
|---|---|---|---|---|
| re-vendor (this bundle's commit) | 0/0, 184 files | 1996 passed, 0 failed, 1 skipped | 1986 passed, 0 failed, 11 skipped | OK, 56 tests |

The count did not move (1996, as after the v1.130.0 run), so `docs/test-cases.md` and the README badge are unchanged. No tool was skipped.
