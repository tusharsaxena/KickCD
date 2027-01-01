# KickCD: release checklist, 2027-01-01

- Moment: check
- Standard: v2.154.0 (the sibling checkout, clean at e0d5927, equal to `git ls-remote origin master`)
- HEAD: b8261a0 on `feat/2026-12-30-pre-release`
- Last release: 2.2.0-release (2026-12-26), 62 commits since (merges left out)

Verdict: blocked by B7, B8 and B11. No question is open.

Proposed version: 2.3.0 (minor, set by 656c7e8 "RV-KC: re-vendor LibKa0s v1.148.0 and add Tool window scale" and b890203 "Sim: a friendly caster, a kick you cannot use and an empowered cast"). The owner confirms it.

Next: releasing-§4 step 2: the owner runs or rules the smoke rows and takes or waives the capture in `02_OWED.md`, then `/dev-copilot:wow-pre-release KickCD` runs again. Nothing is left that a command can clear before the bump.

Blockers: 12 passed / 3 blocking / 2 owed / 1 n/a / 0 not evaluated. Warnings raised: 3 (W1, W2, W3).

This replaces the record made earlier the same day (at d74ded9). The owner has answered its three questions since, and the work is done:
2b58437 corrected the source comments of B13, 0ce14cd and 34770e4 track the two long files, and b8261a0 is the new battery.
