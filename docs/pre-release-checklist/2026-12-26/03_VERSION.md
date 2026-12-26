# KickCD: version proposal, 2026-12-26

Base: 2.1.0 (TOC `## Version:` at 2.1.0-release). Proposed: **2.2.0 (minor)**; the owner confirms it.

## Commits that set the level

- 1d03e7d PIL-BLD-KC: icon settings (SC-1, SC-2, SC-4, SC-7, SC-27, SC-31): minor, new settings (default keys chargesAnchor, chargesColor, chargesColorFromSkin, chargesFlags, chargesFont, chargesFontFromSkin, ...).
- d09c85e PIL-BLD-KC: cast bar and position settings (SC-3, SC-5, SC-9, SC-26): minor, new settings (alpha, holdAfterEnd, scale, timeFormat).
- 85926ce PIL-BLD-KC: Advanced tab and unit visibility (SC-6, SC-8): minor, new per-unit visibility setting.

## Levels changed from the commit words

- 3f51348 README: Usage in feature sub-sections: the helper read it as minor; it is a README restructure with nothing new a player can use, so patch at most. The level stays minor on the three commits above.

## The rest

Every other commit is patch or none: re-vendors (LibKa0s v1.137.0 to v1.142.0), the settings review fixes
(PIL-REV), the perf/loads fixes (PL-R), window titles (WT-KC), icon art crop 0.08 (IR-R), the test and sim
re-look (TS3: sim item stack, kick INTERRUPTED then STOP, tooltips naming the scenario), the standard
re-stamp to v2.142.0, docs and smoke rows. No `proposal.flags` (no default key removed). No breaking change
found: no stored setting removed or renamed, no slash verb removed (the Simulator tab moved into General >
Advanced; `/kcd sim` unchanged), no `NS.API.v1` change.
