# KickCD: owed before the release, 2027-01-01

## The owner, in game

- REL-LOAD-1 (`docs/smoke-tests.md:2764`, Result at `:2768`): load and `/reload` on Retail, then on WoW Forever, with Lua
  errors on. Its passes are dated 2026-12-25, before the last release; B7 wants each client dated 2026-12-26 or later.

The 17 blank rows new since the tag (B8). Each is run in game or ruled by the owner:

- SPELLS-30 (`docs/smoke-tests.md:1208`): new since tag, blank. Retail. Supernova on Fire and Frost Mage
- SPELLS-31 (`docs/smoke-tests.md:1211`): new since tag, blank. Retail. Gouge on every Rogue spec
- SPELLS-32 (`docs/smoke-tests.md:1214`): new since tag, blank. Retail. Thunderstorm on Enhancement Shaman
- SPELLS-33 (`docs/smoke-tests.md:1217`): new since tag, blank. Retail. Repentance, Silence (Discipline) and Psychic Horror gone
- SPELLS-34 (`docs/smoke-tests.md:1221`): new since tag, blank. Retail. No Nightborne racial
- SIM-34 (`docs/smoke-tests.md:1525`): new since tag, blank. Both clients. A friendly caster and a kick you cannot use
- SIM-35 (`docs/smoke-tests.md:1537`): new since tag, blank. Retail. An empowered cast in `friend`
- DIAG-52 (`docs/smoke-tests.md:1794`): new since tag, blank. A cast that shows no bar says why
- DIAG-53 (`docs/smoke-tests.md:1799`): new since tag, blank. One line at each end of a cast
- DIAG-54 (`docs/smoke-tests.md:1804`): new since tag, blank. A grid already hidden says so
- DIAG-55 (`docs/smoke-tests.md:1808`): new since tag, blank. What an update changed, at login
- DIAG-56 (`docs/smoke-tests.md:1812`): new since tag, blank. The cooldowns report in combat
- FADE-13 (`docs/smoke-tests.md:2377`): new since tag, blank. The Tool window scale tooltip names KickCD's windows
- SREV-11 (`docs/smoke-tests.md:2749`): new since tag, blank. Both clients. Auto cast frequency sliders reach 0.125
- SREV-12 (`docs/smoke-tests.md:2750`): new since tag, blank. Both clients. Hold label and Enable cast bar tooltip
- SREV-13 (`docs/smoke-tests.md:2751`): new since tag, blank. Both clients. Text label placement wording
- SREV-14 (`docs/smoke-tests.md:2760`): new since tag, blank. Both clients. Ready glow rows name their trigger

A capture (B11): `/kcd perf start`, a fight against casters with the cast bar and the icon grid showing, `/kcd perf finish`,
then `/dev-copilot:wow-perf-analysis` with the report and the JSON. It covers `modules/Castbar_Events.lua`
(`OnCastStart`, `OnChannelStart`), `modules/Castbar.lua` (`Start`, `EndCast`, `Stop`) and
`modules/IconGrid_Visibility.lua` (`RefreshVisibility`, `RefreshAllGlows`). The owner may waive B11 instead, with a reason.

## The owner, a decision

- The version: 2.3.0 (`03_VERSION.md`).
- Capture or waive B11, as above.
- Warnings to read: W1 (68 older smoke checks, SKIN-37 failed among them, and SIM-4 at `docs/smoke-tests.md:1247` to run again), W2 (#2),
  W3 (screenshots).

3 open questions. All three change files, so each needs an answer before the verdict can be ready:

- `BAND:modules/Castbar.lua` (`docs/automated-tests/RESULTS.md:196`): Track modules/Castbar.lua (1071 lines) under KICKCD-F-03 with you as owner, now that 2.3.0 is the third release running to carry it as Accepted (automated-tests-§4)? Recommendation: Yes, the same as you ruled for the seven other files on 2026-12-31. It does not hold up 2.3.0, and only the record changes.
- `BAND:tests/test_settings_spells_editor.lua` (`docs/automated-tests/RESULTS.md:203`): Track tests/test_settings_spells_editor.lua (1050 lines) under KICKCD-F-03 with you as owner, now that 2.3.0 is the third release running to carry it as Accepted (automated-tests-§4)? Recommendation: Yes, the same as you ruled for the seven other files on 2026-12-31. It does not hold up 2.3.0, and only the record changes.
- `DOCS:source comments:line citations` (`modules/IconGrid_Handle.lua:27`) **blocks the release**: Correct 22 source comments that cite a line number which no longer holds what they name (releasing-§2.B13)? Recommendation: Yes. Nine of these were in the 2026-12-31 record but never put to you as a question. The files are outside docs/, so the release battery has to run again, about two minutes. Answering no also clears B13 and keeps today's battery.

## A command

- `/dev-copilot:wow-apply-fixes`: the B13 comments and the two `BAND:` rows, as answered.
- `/dev-copilot:wow-automated-tests release=2.3.0 commit`: again, if the B13 comments are changed, because they are outside
  `docs/`.
- `/dev-copilot:wow-screenshot-showcase`: W3, if the owner wants new screenshots.

`/dev-copilot:wow-pre-release KickCD` runs the first two in order.

## The bump

- B12: `/dev-copilot:bump-version 2.3.0`, which `/dev-copilot:wow-release` runs.

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply` (releasing-§4 step 6), then `/dev-copilot:wow-release-checklist after-bump`.
