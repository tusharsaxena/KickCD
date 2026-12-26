# KickCD: pre-release check, 2026-12-26

- Standard: v2.142.0 (sibling checkout, clean, HEAD 10ff37b = `git ls-remote origin master`)
- HEAD: eb10cc1 on master (the bump then landed on 2faa8d5, after two REL commits made by the bump's Step 2: bd7aa56 recorded a refused battery, 2faa8d5 re-set the simStartPull perf ceilings; neither touches a row below)
- Last release: 2.1.0-release (2026-12-17), 61 commits since (74 with merges)
- Run as `/dev-copilot:bump-version` Step 0b (B4 owed to Step 2, B12 to Step 4, B15 to Step 1b, B14 after the bump), `interface=120107`

Verdict: ready

Proposed version: 2.2.0 (minor, set by 1d03e7d "PIL-BLD-KC: icon settings", d09c85e "PIL-BLD-KC: cast bar and position settings", 85926ce "PIL-BLD-KC: Advanced tab and unit visibility"); the owner confirms it

Next: releasing-§4 step 4, the bump: `/dev-copilot:bump-version 2.2.0`

Blockers: 11 passed / 0 blocking / 4 owed (B4 battery, B12, B14, B15) / 1 n/a (B10) / 0 not evaluated. B11 passed by the owner's waiver for this release (00_PLAN ruling, 2026-12-26). Warnings raised: 3 (W1, W2, W3).
