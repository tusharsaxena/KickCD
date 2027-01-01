# KickCD: release checklist, 2027-01-01

- Moment: check
- Standard: v2.154.0 (the sibling checkout, clean at e0d5927, equal to `git ls-remote origin master`)
- HEAD: a12910b on `feat/2026-12-30-pre-release`
- Last release: 2.2.0-release (2026-12-26), 65 commits since (merges left out)

Verdict: blocked by B4 (not evaluated). No question is open.

B4 is the only blocker left. Its battery is green and still covers the tree, but the commit gate was not run at HEAD, because this
run was told to run no suite.

Proposed version: 2.3.0 (minor, set by 656c7e8 "RV-KC: re-vendor LibKa0s v1.148.0 and add Tool window scale" and b890203 "Sim: a friendly caster, a kick you cannot use and an empowered cast"). The owner confirms it.

Next: `/dev-copilot:wow-release-checklist commit` again with the commit gate of `CLAUDE.md` allowed to run. When that is ready, `/dev-copilot:wow-release` (releasing-§4).

Blockers: 13 passed / 1 blocking (B11, waived by the owner) / 2 owed / 1 n/a / 1 not evaluated. Warnings raised: 3 (W1, W2, W3).

This replaces the record made earlier the same day (at b8261a0). Since then the owner passed the open in-game checks (B7, B8; a12910b)
and waived the in-game capture (B11; 45fcda3).
