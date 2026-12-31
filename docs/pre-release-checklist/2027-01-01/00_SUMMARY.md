# KickCD: release checklist, 2027-01-01

- Moment: check
- Standard: v2.154.0 (the sibling checkout, clean at e0d5927, equal to `git ls-remote origin master`)
- HEAD: d74ded9 on `feat/2026-12-30-pre-release`
- Last release: 2.2.0-release (2026-12-26), 56 commits since (merges left out)

Verdict: blocked by B7, B8, B11, B13, and by 3 open questions that change files or block the release (1 of them blocks it)

Proposed version: 2.3.0 (minor, set by 656c7e8 "RV-KC: re-vendor LibKa0s v1.148.0 and add Tool window scale" and b890203 "Sim: a friendly caster, a kick you cannot use and an empowered cast"). The owner confirms it.

Next: releasing-§4 step 2: the owner answers the three questions, runs the smoke rows and takes or waives the capture in `02_OWED.md`, then `/dev-copilot:wow-pre-release KickCD` runs again.

Blockers: 11 passed / 4 blocking / 2 owed / 1 n/a / 0 not evaluated. Warnings raised: 3 (W1, W2, W3).
