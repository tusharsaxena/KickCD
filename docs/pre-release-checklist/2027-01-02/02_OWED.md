# KickCD: owed before the release, 2027-01-02

Carried from the record of 2027-01-01: nothing but documents changed since.

Nothing is owed in game for this release. The owner passed REL-LOAD-1 and the 17 open checks on 2027-01-01, and waived the B11 capture.

## The owner, a decision

- The version: 2.3.0 (`03_VERSION.md`).
- Warnings to read: W1 (68 older smoke checks still without a pass, SKIN-37 failed among them; ids in `01_CHECKLIST.md`), W2 (#2),
  W3 (screenshots).

No question is open: all 70 in the attempt file are answered, and the accepted work is done.

## A command

- `/dev-copilot:wow-screenshot-showcase`: W3, only if the owner wants new screenshots.

## The bump

- B12: `/dev-copilot:bump-version 2.3.0`, which `/dev-copilot:wow-release` runs.

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply` (releasing-§4 step 6), then `/dev-copilot:wow-release-checklist after-bump`.
