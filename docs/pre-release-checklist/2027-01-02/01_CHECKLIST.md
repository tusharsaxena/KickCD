# KickCD: release checklist, 2027-01-02

HEAD f1c38338 on master. Moment: after-bump. Standard v2.154.0. Carried rows speak of the commit they were read at, and their lists are in the ready record: `git show 1899a303^:docs/pre-release-checklist/2027-01-02/01_CHECKLIST.md`.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current branch | pass | `git status --porcelain` empty; on master; HEAD and origin/master are both f1c38338 after `git fetch` |
| releasing-§2.B2 | LibKa0s is the newest tag | pass | carried from the ready record of 2027-01-02: `CLAUDE.md:44` names v1.152.0; newest tag at the remote v1.152.0. The byte-identity test passed in B4's gate |
| releasing-§2.B3 | Standard reference current | pass | carried from the ready record of 2027-01-02: TOC, README badge and `CLAUDE.md` all present; both quirks stamps 2.154.0, current 2.154.0 |
| releasing-§2.B4 | Four-suite battery | pass | The gate on this tree, in a clone (1899a303, the same tree as HEAD): Total: 0 warnings / 0 errors in 193 files; 2223 passed, 0 failed, 1 skipped, 2224 total (4 shards); 2213 passed, 0 failed, 11 skipped, 2224 total (4 shards). The battery docs/automated-tests/20270101-112736 for 2.3.0 still covers it (`holds --step tests` prints `holds`) |
| releasing-§2.B5 | Interface numbers current | pass | carried from the ready record of 2027-01-02: `KickCD.toc:1` 120107, 16001, equal to `retail=120107 forever=16001` as the chain passed them (not an owner confirmation) and to clients-§1 for Forever; `badges_match` true (12.1.7, 1.60.1) |
| releasing-§2.B6 | Quirks catalogs current | pass | carried from the ready record of 2027-01-02: `docs/midnight-quirks.md` and `docs/forever-quirks.md` present, stamped 2.154.0; Clients is retail+forever |
| releasing-§2.B7 | Loads clean on each client | pass | carried from the ready record of 2027-01-02: REL-LOAD-1, `docs/smoke-tests.md:2768`: "Retail: owner reported pass (2027-01-01); Forever: owner reported pass (2027-01-01)". The tag is dated 2026-12-26 |
| releasing-§2.B8 | No smoke debt since the tag | pass | carried from the ready record of 2027-01-02: `smoke.blocking` is empty: all 20 checks new or reworded since the tag are cleared, listed below. 17 of them were recorded from the owner's word of 2027-01-01 (a12910b) |
| releasing-§2.B9 | No open critical or high bug | pass | `gh issue list --repo tusharsaxena/KickCD --state open --label bug` with `severity:critical`, then `severity:high`: both list nothing |
| releasing-§2.B10 | Schema change has an upgrade test | n/a | carried from the ready record of 2027-01-02: `NS.SCHEMA_VERSION` is 10 at the tag and at HEAD (`core/Database.lua:51`). The helper answered null because `core/Database.lua` and `core/Database_Migrations.lua` changed; the diff adds login counts and log lines, and no migration step |
| releasing-§2.B11 | Fresh capture for changed hot paths | block (waived by the owner 2027-01-01: "skip perf", no further reason given) | carried from the ready record of 2027-01-02: The cast event handlers in `modules/Castbar_Events.lua` and the code they call changed since the tag (below). The newest capture, `docs/perf-analysis/20261210-120710`, is older |
| releasing-§2.B12 | Version named everywhere | pass | `KickCD.toc` and the README Version History top row (2027-01-02) say 2.3.0, and so does `core/KickCD.lua:37` |
| releasing-§2.B13 | No doc drift outside the README | pass | Only the files changed since the ready record were looked at, 3 of them: each change is the version number (and its release date), the README row. None misstates the code |
| releasing-§2.B14 | CurseForge page matches the repo | pass | The live project, read on authors.curseforge.com after the last save, against master at f1c38338: all 19 fields `same` (`preview` false) |
| releasing-§2.B15 | Test and sim data re-looked at | pass | carried from the ready record of 2027-01-02: `docs/automated-tests/20270101-112736/ANALYSIS.md`, *Preview and simulation data*: Refreshed, by b890203. `docs/test-sim/2026-12-31-3/03_FIX_LIST.md` has no P1 row. 2b58437 touched `core/` and `modules/` after that look, comments only, in none of the files it reviewed |
| releasing-§2.B16 | README passes its check | pass | carried from the ready record of 2027-01-02: No finding. README.md has not changed since the last record. 215 lines, Usage 879 words (cap 1500), no sub-section over 300 |
| releasing-§2.B17 | No open MUST deviation, Medium or above | pass | carried from the ready record of 2027-01-02: `docs/audits/2026-12-31/` (against v2.154.0) has one row, KICKCD-G-01, a MUST graded Low. No row is Medium or higher |
| releasing-§2.B18 | Log explains a bug, no unsafe line | pass | carried from the ready record of 2027-01-02: `docs/debug-coverage/2026-12-31-3/03_FIX_LIST.md`: nothing to fix; `holds --step debug` prints `holds`. The rows of the earlier bundles were read as built in the diff |
| releasing-§2.W1 | Older smoke debt | warn | carried from the ready record of 2027-01-02: 68 checks not cleared, listed below. One is failed: SKIN-37 |
| releasing-§2.W2 | Open lesser bugs, enhancements | warn | carried from the ready record of 2027-01-02: No medium or low bug; one enhancement: #2 "Cast bar background animation" (severity:low) |
| releasing-§2.W3 | Screenshots older than the look | warn | carried from the ready record of 2027-01-02: Newest screenshot commit 2026-12-27. Settings pages changed after it: 656c7e8 (Tool window scale row), 627af1d and ed6a2f9 (labels), 782f612 (tooltips). Showcase: captured at 57d6170 (2026-12-12), 60 UI commits since. Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots. |
| releasing-§2.W4 | Nothing for players changed | pass | carried from the ready record of 2027-01-02: Player files changed since the tag (`nothing_for_players` false), so the warning is not raised |
| releasing-§2.W5 | Seeds against the current build | pass | carried from the ready record of 2027-01-02: `seeds.py status`: Retail `CURRENT 12.1.7.71586 (2026-12-30-retail)`, WoW Forever `CURRENT 1.60.1.71619 (2026-12-30-forever)` |
| releasing-§2.W6 | Open MUST deviations graded Low | pass | carried from the ready record of 2027-01-02: 0 open. KICKCD-G-01 is closed by 2cd08f0, read at `docs/ARCHITECTURE.md:265` |
| releasing-§2.W7 | Noisy debug output, small gaps | pass | carried from the ready record of 2027-01-02: No open row. Counts per client, Retail / WoW Forever: 102 / 102 lines in a normal session, 0 / 0 in a steady state, 91 / 88 in the report |

## B13: the files changed since the ready record

- `KickCD.toc`
- `README.md`
- `core/KickCD.lua`
