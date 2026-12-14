# Candidates: LibKa0s v1.132.0 -> v1.133.0

Sources: the four LK-139 commits (01_DELTA 3a), the tag's `CHANGELOG.md` block `## v1.133.0 — 2026-12-14`, and `docs/api/DebugLog/version-24.17.2.6-docs.md` at the tag.

## Class A: reached KickCD on the re-vendor alone (delivered, not offered)

1. **DebugLogWindow minor 6, the console's minimize mark and fold (LK-139, LibKa0s#139, ruling D9).** `/kcd debug window` opens a console whose title bar reads Copy | Clear | minimize | settings | close and folds to its title bar. KickCD's share is the icon declaration (`expand`, `minimise`) and its library-drawn-marks test. Smoke DIAG-51.

## Class B: host change required

None. The rule (standalone-windows, WowAddonStandards STD-31) has no KickCD surface to adopt: the icon grids, cast bars and labels are HUDs with no permanent title band (their drag strips show only while unlocked), carved out by the M6 rule; the reset and Defaults popups are confirms (D7). The copy window (D7) and the sim/perf step panel (D9) are carved out in the library itself.

## Class C: whole-module adoption

None: no major is new.
