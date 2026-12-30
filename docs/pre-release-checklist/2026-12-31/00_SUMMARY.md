# KickCD: release checklist, 2026-12-31

- Moment: check
- Standard: v2.153.1 (the sibling checkout, clean at 2a41941, equal to `git ls-remote origin master`)
- HEAD: cdbd2c0 on `feat/2026-12-30-pre-release`
- Last release: 2.2.0-release (2026-12-26), 20 commits since (merges left out)

Verdict: blocked by B4, B7, B8, B13, B15, B17, B18, and by 56 open questions that change files or block the release (6 of them block it)

Proposed version: 2.3.0 (minor, set by 656c7e8 "RV-KC: re-vendor LibKa0s v1.148.0 and add Tool window scale"). The owner confirms it.

Next: releasing-§4 step 2: the owner answers the open questions and runs the smoke rows in `02_OWED.md`, then `/dev-copilot:wow-pre-release KickCD` runs again to build the accepted work, record the battery and rewrite this record.

Blockers: 7 passed / 7 blocking / 2 owed / 2 n/a / 0 not evaluated. Warnings raised: 5 (W1, W2, W3, W6, W7).
