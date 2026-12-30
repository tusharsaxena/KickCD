# KickCD: version proposal, 2026-12-31

- Base: 2.2.0 (2.2.0-release, 2026-12-26)
- Level: minor
- Proposed: **2.3.0**. The owner confirms it. The attempt file holds no number or notes from the owner.
- Range: `git log --no-merges 2.2.0-release..HEAD`, 20 commits

| Commit | Subject | Level | Reason |
|---|---|---|---|
| cdbd2c0 | README: name the spell icon as optional and Master opacity by its label | patch | player files changed, nothing new named |
| 89bc9c1 | docs: sync docs with the code (2026-12-30) | none | touches only paths .pkgmeta ignores |
| b890203 | Sim: a friendly caster, a kick you cannot use and an empowered cast | minor | a sixth simulator scenario, `friend`, that a player can start (raised from patch, the helper reads the subject only) |
| 5bc518b | docs: correct one debug coverage question (three steps, not four) | none | touches only paths .pkgmeta ignores |
| 8821506 | docs: debug coverage check 2026-12-30, awaiting rulings | none | touches only paths .pkgmeta ignores |
| a162799 | Seeds (forever): re-validated against 1.60.1.71619 (2026-12-30) | patch | player files changed, nothing new named |
| 4dd6fec | Seeds (retail): re-validated against 12.1.7.71586 (2026-12-30) | patch | player files changed, nothing new named |
| 6c30459 | docs: settings review 2026-12-30, awaiting rulings | none | touches only paths .pkgmeta ignores |
| 4edf8d6 | docs: standards audit 2026-12-30 against v2.153.1 | none | touches only paths .pkgmeta ignores |
| cef4f19 | Re-vendor LibKa0s v1.150.0 | none | touches only paths .pkgmeta ignores |
| ce8b9e5 | Docs: quirks catalog at standard v2.153.1, with the right AbbreviateNumbers call | none | touches only paths .pkgmeta ignores |
| f96452c | R2-KC: re-vendor LibKa0s v1.149.0 and name this addon's own tool windows | patch | reads as a fix, re-vendor or wording change |
| 7a03568 | Smoke: the owner passed the 2 checks of the 2026-12-28 issue batch | none | touches only paths .pkgmeta ignores |
| 656c7e8 | RV-KC: re-vendor LibKa0s v1.148.0 and add Tool window scale | minor | adds the `toolScale` default and its settings row; the helper also lists `fade`, which is only the same line re-wrapped |
| 68df94c | Link the README's License, Standard and Tests badges (LibKa0s#174) | patch | player files changed, nothing new named |
| 3c3d3aa | Re-vendor LibKa0s v1.145.0: no change in game | patch | reads as a fix, re-vendor or wording change |
| 6ebb7ed | Re-vendor LibKa0s v1.144.0: WebP is binary, no change in game | none | touches only paths .pkgmeta ignores |
| 49c151e | Showcase: publish to CurseForge | patch | player files changed, nothing new named |
| beee393 | Showcase: render the deck | none | touches only paths .pkgmeta ignores |
| cc98577 | Re-vendor LibKa0s v1.143.0: no visible change | patch | reads as a fix, re-vendor or wording change |

Flags (default keys removed over the range): none. No stored setting, slash verb or public API member was removed or renamed,
so nothing calls for a major version. W4 does not hold: player files changed.

## Release notes

Drafted by this chain's version step from the commits above, with the `/humanize` pass run there. They cover what is
committed now; a player-visible change accepted later needs its own line.

- Added Tool window scale on the General page's Window tab. It makes the debug console and the copy, simulator, performance and skin picker windows bigger or smaller, from half to double size, and leaves your grids alone<br>- The simulator gained a `friend` scenario: a friendly healer's cast you can't kick, then a kick that is off cooldown but not usable. On Retail it ends with an Evoker's empowered cast<br>- More settings tooltips now say what the default is, including the font, border and texture rows and the Master controls

Perf sentence: none. The repo ships `tests/perf.lua`, and the suite ran in the trial battery.
