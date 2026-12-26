# KickCD: owed before the release, 2026-12-26

## The owner, a decision

- Confirm the proposed version 2.2.0 (minor), see 03_VERSION.md (owner go-ahead given for the check's proposals, 2026-12-26).
- W1: 67 older smoke checks not cleared (59 blank, 7 no Result line, 1 failed SKIN-37), listed in 01_CHECKLIST.md.
- W2: 1 open enhancement, #2 Cast bar background animation.
- W3: screenshots (2026-12-12) older than the settings and look changes since the tag.
- B11 was waived by the owner for this release (no fresh in-game capture); the next release reads B11 from this tag.

## A command

- W3: `/dev-copilot:wow-screenshot-showcase`.

## The bump

- B4 (battery), B12 (version everywhere), B15 (test and sim re-look): `/dev-copilot:bump-version 2.2.0`.

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply` once the bump commit is on master and pushed (releasing-§4 step 6), then a re-run of `/dev-copilot:wow-pre-release-check commit`.
