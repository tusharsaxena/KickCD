# KickCD: release checklist, 2027-01-01

- Moment: check
- Standard: v2.154.0 (the sibling checkout, clean at e0d5927, equal to `git ls-remote origin master`)
- HEAD: 136beb7 on `feat/2026-12-30-pre-release`
- Last release: 2.2.0-release (2026-12-26), 66 commits since (merges left out)

Verdict: ready. No question is open.

Proposed version: 2.3.0 (minor, set by 656c7e8 "RV-KC: re-vendor LibKa0s v1.148.0 and add Tool window scale" and b890203 "Sim: a friendly caster, a kick you cannot use and an empowered cast"). The owner confirms it.

Next: `/dev-copilot:wow-release` (releasing-§4), when the owner asks for the release.

Blockers: 14 passed / 1 blocking (B11, waived by the owner) / 2 owed (B12, B14, both after the bump) / 1 n/a / 0 not evaluated. Warnings raised: 3 (W1, W2, W3).

This replaces the record made earlier the same day (at a12910b), which was blocked only because the commit gate had not been run at
HEAD. It has now run, and is green (B4).
