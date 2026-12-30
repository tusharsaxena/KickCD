# KickCD: owed before the release, 2026-12-31

## The owner, in game

- REL-LOAD-1 (`docs/smoke-tests.md:2695`, Result at `:2699`): load and `/reload` on Retail, then on WoW Forever, with Lua
  errors on. Its passes are dated 2026-12-25, before the last release; B7 wants each client dated 2026-12-26 or later.
- SIM-34 (`docs/smoke-tests.md:1508`, both clients): blank, new since the tag. A friendly caster and a kick you cannot use.
- SIM-35 (`docs/smoke-tests.md:1520`, Retail): blank, new since the tag. An empowered cast in `friend`.
- FADE-13 (`docs/smoke-tests.md:2337`): blank, new since the tag. The Tool window scale tooltip names KickCD's windows.

Accepted code changes may add rows, so run these after the second pass. No capture is owed (B11).

## The owner, a decision

- The version: 2.3.0 (`03_VERSION.md`).
- Warnings to read: W1 (68 older smoke checks, SKIN-37 failed among them, and SIM-4 to run again), W2 (#2), W3
  (screenshots), W6 (KICKCD-F-02, KICKCD-F-03), W7 (six debug rows).
- The nine stale line citations of B13 (`01_CHECKLIST.md`) have no question in the attempt file. `sync-docs` corrects a
  source comment only on the owner's word, so say yes to them together with KICKCD-F-02, or rule them out.

59 open questions; 6 block the release, and 56 change files or block it, so each of those needs an answer.

### Audit (4)

- `KICKCD-F-01` (`modules/Castbar.lua:770`) **blocks the release**: Fix the cast bar's hold timer so turning KickCD off cancels it (05_EXECUTION_PLAN.md row P1; slash-commands-§7, a failed MUST, graded Medium)? Recommendation: Yes. It is a small change and the only audit finding that blocks the release.
- `KICKCD-F-02` (`docs/ARCHITECTURE.md:191`): Correct six stale statements in the docs and code comments, and name one missing folder in the documentation map (05_EXECUTION_PLAN.md row P3; documentation-§5 and documentation-§3, a failed MUST, graded Low)? Recommendation: Yes. Text and comments only.
- `KICKCD-F-03` (`docs/automated-tests/RESULTS.md:193`): Turn the seven watch-list files that have been Accepted for three releases into tracked entries under the id KICKCD-F-03 with you as owner (05_EXECUTION_PLAN.md row P2; automated-tests-§4 and performance-§10, a failed MUST, graded Low)? Recommendation: Yes, before the next release run. If you prefer GitHub issues, file them and the cells will point there.
- `KICKCD-E-06` (`docs/ARCHITECTURE.md:244`): Shorten docs/ARCHITECTURE.md by moving its Settings schema and Module map detail into the docs that already cover them (05_EXECUTION_PLAN.md row P4; documentation-§3, a missed SHOULD, graded Low)? Recommendation: Yes, but it can wait until after the release.

### Debug coverage (11)

- `DEBUG:unsafe:modules/Cooldowns.lua:DebugDump` (`modules/Cooldowns.lua:850`) **blocks the release**: Print the spell name in the cooldowns report through the safe stringifier, because it can be a secret value in combat (DC-1)? Recommendation: Yes. One small change; an unsafe line always blocks the release.
- `DEBUG:unsafe:core/Events.lua:failed` (`core/Events.lua:49`) **blocks the release**: Stop building the error text of a failed simulated handler while logging is off (DC-2)? Recommendation: Yes. The cost is almost nothing today, but the rule has no exception and the fix is one argument.
- `DEBUG:missing:modules/Castbar_Events.lua:OnCastStart` (`modules/Castbar_Events.lua:93`) **blocks the release**: Log why the cast bar did not show when a cast starts (DC-3)? Recommendation: Yes. It answers "my cast bar never shows", and docs/debug.md already claims it is logged.
- `DEBUG:missing:modules/IconGrid_Visibility.lua:RefreshVisibility` (`modules/IconGrid_Visibility.lua:141`) **blocks the release**: Log a grid's visibility on the first refresh after logging is turned on, and name the unlocked preview as the reason (DC-4)? Recommendation: Yes. It answers "my icons never show"; it still writes only on a change after that.
- `DEBUG:missing:core/Database_Migrations.lua:migrateDebug` (`core/Database_Migrations.lua:117`) **blocks the release**: Keep a one-line summary of a migration at login and write it when logging is next turned on (DC-5)? Recommendation: Yes. It is the only trace of what an update did to a profile.
- `DEBUG:missing:settings/SchemaSetup.lua:fmtSetValue:units.target.castbar.interruptible.barColor` (`settings/SchemaSetup.lua:76`): Print the value when a color setting changes (DC-6)? Recommendation: Yes. It affects every color setting.
- `DEBUG:missing:modules/IconGrid.lua:Layout` (`modules/IconGrid.lua:539`): Log the icons a small grid drops, and show them in the diagnostics report (DC-7)? Recommendation: Yes.
- `DEBUG:missing:modules/Cooldowns.lua:OnPlayerEnteringWorld` (`modules/Cooldowns.lua:738`): Write one line per loading screen (DC-8)? Recommendation: Yes. The standard asks for a line at each state change the addon reacts to.
- `DEBUG:missing:core/SkinSetup.lua:MaybeShowSkinPicker` (`core/SkinSetup.lua:484`): Log when the first-run skin picker waits for combat to end, and when it then shows (DC-9)? Recommendation: Yes.
- `DEBUG:noise:modules/IconGrid_Visibility.lua:logGateChange` (`modules/IconGrid_Visibility.lua:262`): Join the cast gate line into the visibility line in the default visibility mode (DC-10)? Recommendation: Yes. It halves the busiest lines in normal play and loses nothing.
- `DEBUG:missing:docs/debug.md:not-traced-on-purpose` (`docs/debug.md:127`): Agree to leave these flows without a line and list them in docs/debug.md: target and focus swaps, each cast start and stop, the repaint ticks, the hold after a cast, a unit label shown or hidden, each icon's glow decision, and handle and label positions (DC-11)? Recommendation: Yes. Lines for these would flood the log or repeat a line that is already there.

### Settings panel (5)

- `SETTINGS:words:Units.Icons/Ready glow` (`core/Constants.lua:126`): Let the two Auto cast frequency sliders move in steps of 0.025, so a player can drag back to the default (D-1)? Recommendation: Yes. A one-number change with its test and a smoke row.
- `SETTINGS:words:Units.Cast bar/General` (`settings/Castbar.lua:228`): Shorten one label and clarify one tooltip on Units > Cast bar > General (D-2)? Recommendation: Yes. Wording only.
- `SETTINGS:words:Units.Text label/Placement` (`settings/Label.lua:160`): Reword the three attach and anchor rows on Units > Text label > Placement so they stop saying 'widget' (D-3)? Recommendation: Yes. Wording only.
- `SETTINGS:move:Units.Icons/Size and layout` (`settings/Icons.lua:175`): Rename the heading Size to 'Size and crop' on Units > Icons > Size and layout, because Icon crop (%) sits under it (D-4)? Recommendation: Leave. The row is easy to find where it is, and a player would not notice the change.
- `SETTINGS:words:LibKa0s/composed rows` (`libs/LibKa0s/OptionsCompose.lua:751`): Report on LibKa0s that some tooltips it writes for every addon are thin (D-5)? A yes files one issue there, unless one is already open. Recommendation: Yes. It affects every addon, and it does not hold up this release.

### README (1)

- `README:Tool window scale` (`README.md:138; settings/General.lua:366`): Add one sentence about Tool window scale to the README's Fading paragraph, which describes the General page's Window tab? Recommendation: Yes. It is one sentence about a setting this release adds.

### Simulator, for LibKa0s (2)

- `SIM:2026-12-16:U-1` (`libs/LibKa0s/SimPanel.lua:716`): Should the simulator panel's late close notice be reported to LibKa0s as an issue? Recommendation: Yes: a yes means reporting it upstream, done by the main session. KickCD needs no change and can release without it.
- `SIM:2026-12-16:U-2` (`../LibKa0s/docs/api/Sim/version-9.3.14.9-docs.md:236`): Should the wrong version labels in LibKa0s's simulator document be reported to LibKa0s as an issue? Recommendation: Yes: a yes means reporting it upstream, done by the main session. It is documentation only and does not hold a release.

### Seed lists (36)

- `SEED:retail:DEATHKNIGHT:252:91797` (`tools/seeds/rulings_retail.json:10`): Add Monstrous Blow (91797) to the Retail default list for Unholy Death Knight? Recommendation: No. It is the ghoul's own stun and the sheet does not list it.
- `SEED:retail:DEATHKNIGHT:252:91800` (`tools/seeds/rulings_retail.json:14`): Add Gnaw (91800) to the Retail default list for Unholy Death Knight? Recommendation: No. It is the ghoul's own stun and the sheet does not list it.
- `SEED:retail:DEATHKNIGHT:252:91802` (`tools/seeds/rulings_retail.json:18`): Add Shambling Rush (91802) to the Retail default list for Unholy Death Knight? Recommendation: No. It interrupts, but only from a ghoul in Dark Transformation, and Mind Freeze already leads the list.
- `SEED:retail:HUNTER:253:355589` (`tools/seeds/rulings_retail.json:22`): Add Wailing Arrow (355589) to the Retail default list for Beast Mastery Hunter? Recommendation: Leave it until you have checked in game which Wailing Arrow a Dark Ranger casts. DB2 shows 355589 only on the class line and puts 392060 on no talent node.
- `SEED:retail:HUNTER:254:355589` (`tools/seeds/rulings_retail.json:26`): Add Wailing Arrow (355589) to the Retail default list for Marksmanship Hunter? Recommendation: Leave it until you have checked in game which Wailing Arrow a Dark Ranger casts. DB2 shows 355589 only on the class line and puts 392060 on no talent node.
- `SEED:retail:HUNTER:255:355589` (`tools/seeds/rulings_retail.json:30`): Add Wailing Arrow (355589) to the Retail default list for Survival Hunter? Recommendation: Leave it until you have checked in game which Wailing Arrow a Dark Ranger casts. DB2 shows 355589 only on the class line and puts 392060 on no talent node.
- `SEED:retail:MAGE:63:157980` (`tools/seeds/rulings_retail.json:34`): Add Supernova (157980) to the Retail default list for Fire Mage? Recommendation: Yes. The talent node is open to this spec, the Arcane list ships the same id, and KickCD hides it when it is not talented.
- `SEED:retail:MAGE:64:157980` (`tools/seeds/rulings_retail.json:38`): Add Supernova (157980) to the Retail default list for Frost Mage? Recommendation: Yes. The talent node is open to this spec, the Arcane list ships the same id, and KickCD hides it when it is not talented.
- `SEED:retail:PALADIN:65:10326` (`tools/seeds/rulings_retail.json:50`): Add Turn Evil (10326) to the Retail default list for Holy Paladin? Recommendation: No. It works only on undead, aberrations and demons, and Turn Undead was rejected for WoW Forever's lists for the same reason.
- `SEED:retail:PALADIN:65:162056` (`tools/seeds/rulings_retail.json:58`): Add Jailer's Judgment (162056) to the Retail default list for Holy Paladin? Recommendation: No. DB2 has only a class-line row for it, so it is most likely a leftover no paladin can learn.
- `SEED:retail:PALADIN:66:10326` (`tools/seeds/rulings_retail.json:62`): Add Turn Evil (10326) to the Retail default list for Protection Paladin? Recommendation: No. It works only on undead, aberrations and demons, and Turn Undead was rejected for WoW Forever's lists for the same reason.
- `SEED:retail:PALADIN:66:162056` (`tools/seeds/rulings_retail.json:70`): Add Jailer's Judgment (162056) to the Retail default list for Protection Paladin? Recommendation: No. DB2 has only a class-line row for it, so it is most likely a leftover no paladin can learn.
- `SEED:retail:PALADIN:70:10326` (`tools/seeds/rulings_retail.json:74`): Add Turn Evil (10326) to the Retail default list for Retribution Paladin? Recommendation: No. It works only on undead, aberrations and demons, and Turn Undead was rejected for WoW Forever's lists for the same reason.
- `SEED:retail:PALADIN:70:162056` (`tools/seeds/rulings_retail.json:82`): Add Jailer's Judgment (162056) to the Retail default list for Retribution Paladin? Recommendation: No. DB2 has only a class-line row for it, so it is most likely a leftover no paladin can learn.
- `SEED:retail:PRIEST:256:205364` (`tools/seeds/rulings_retail.json:86`): Add Dominate Mind (205364) to the Retail default list for Discipline Priest? Recommendation: No. The sheet does not list it, and it is a long control rather than a quick stop. Say yes if you want it beside Mind Control, which all three priest lists ship.
- `SEED:retail:PRIEST:257:205364` (`tools/seeds/rulings_retail.json:94`): Add Dominate Mind (205364) to the Retail default list for Holy Priest? Recommendation: No. The sheet does not list it, and it is a long control rather than a quick stop. Say yes if you want it beside Mind Control, which all three priest lists ship.
- `SEED:retail:PRIEST:258:205364` (`tools/seeds/rulings_retail.json:102`): Add Dominate Mind (205364) to the Retail default list for Shadow Priest? Recommendation: No. The sheet does not list it, and it is a long control rather than a quick stop. Say yes if you want it beside Mind Control, which all three priest lists ship.
- `SEED:retail:ROGUE:259:1776` (`tools/seeds/rulings_retail.json:110`): Add Gouge (1776) to the Retail default list for Assassination Rogue? Recommendation: Yes. It is a talent this spec can take that stops a cast, and you accepted Gouge for WoW Forever's Rogue list.
- `SEED:retail:ROGUE:260:1776` (`tools/seeds/rulings_retail.json:114`): Add Gouge (1776) to the Retail default list for Outlaw Rogue? Recommendation: Yes. It is a talent this spec can take that stops a cast, and you accepted Gouge for WoW Forever's Rogue list.
- `SEED:retail:ROGUE:261:1776` (`tools/seeds/rulings_retail.json:118`): Add Gouge (1776) to the Retail default list for Subtlety Rogue? Recommendation: Yes. It is a talent this spec can take that stops a cast, and you accepted Gouge for WoW Forever's Rogue list.
- `SEED:retail:SHAMAN:263:51490` (`tools/seeds/rulings_retail.json:186`): Add Thunderstorm (51490) to the Retail default list for Enhancement Shaman? Recommendation: Yes. The talent node is open to Enhancement and the Elemental and Restoration lists ship the same id.
- `SEED:retail:WARLOCK:265:6358` (`tools/seeds/rulings_retail.json:222`): Add Seduction (6358) to the Retail default list for Affliction Warlock? Recommendation: No. The lists track the Felhunter and Felguard only, and Seduction was also turned down on WoW Forever.
- `SEED:retail:WARLOCK:266:6358` (`tools/seeds/rulings_retail.json:226`): Add Seduction (6358) to the Retail default list for Demonology Warlock? Recommendation: No. The lists track the Felhunter and Felguard only, and Seduction was also turned down on WoW Forever.
- `SEED:retail:WARLOCK:267:6358` (`tools/seeds/rulings_retail.json:234`): Add Seduction (6358) to the Retail default list for Destruction Warlock? Recommendation: No. The lists track the Felhunter and Felguard only, and Seduction was also turned down on WoW Forever.
- `SEED:retail:shipped:unreachable:HUNTER:253:392060` (`defaults/Spells.lua:145`): Remove Wailing Arrow (392060) from the Retail default list for Beast Mastery Hunter? Recommendation: Leave it until you have checked in game which Wailing Arrow a Dark Ranger casts. DB2 shows 355589 only on the class line and puts 392060 on no talent node.
- `SEED:retail:shipped:unreachable:HUNTER:254:392060` (`defaults/Spells.lua:152`): Remove Wailing Arrow (392060) from the Retail default list for Marksmanship Hunter? Recommendation: Leave it until you have checked in game which Wailing Arrow a Dark Ranger casts. DB2 shows 355589 only on the class line and puts 392060 on no talent node.
- `SEED:retail:shipped:category:MONK:268:198898` (`defaults/Spells.lua:192`): Retag Song of Chi-Ji (198898) from fear to incapacitate in the Retail default list for Brewmaster Monk? Recommendation: No. The category is informational only, so nothing a player sees depends on it.
- `SEED:retail:shipped:category:MONK:270:198898` (`defaults/Spells.lua:199`): Retag Song of Chi-Ji (198898) from fear to incapacitate in the Retail default list for Mistweaver Monk? Recommendation: No. The category is informational only, so nothing a player sees depends on it.
- `SEED:retail:shipped:category:MONK:269:198898` (`defaults/Spells.lua:206`): Retag Song of Chi-Ji (198898) from fear to incapacitate in the Retail default list for Windwalker Monk? Recommendation: No. The category is informational only, so nothing a player sees depends on it.
- `SEED:retail:shipped:unreachable:PALADIN:65:20066` (`defaults/Spells.lua:214`): Remove Repentance (20066) from the Retail default list for Holy Paladin? Recommendation: Yes. Two builds in a row give no paladin any way to learn it. Keeping it is harmless too, since KickCD hides a spell the player does not know.
- `SEED:retail:shipped:unreachable:PALADIN:66:20066` (`defaults/Spells.lua:222`): Remove Repentance (20066) from the Retail default list for Protection Paladin? Recommendation: Yes. Two builds in a row give no paladin any way to learn it. Keeping it is harmless too, since KickCD hides a spell the player does not know.
- `SEED:retail:shipped:unreachable:PALADIN:70:20066` (`defaults/Spells.lua:227`): Remove Repentance (20066) from the Retail default list for Retribution Paladin? Recommendation: Yes. Two builds in a row give no paladin any way to learn it. Keeping it is harmless too, since KickCD hides a spell the player does not know.
- `SEED:retail:shipped:unreachable:PRIEST:256:15487` (`defaults/Spells.lua:234`): Remove Silence (15487) from the Retail default list for Discipline Priest? Recommendation: Yes. Two builds in a row grant Silence to Shadow only, and the Shadow list keeps it.
- `SEED:retail:shipped:unreachable:PRIEST:256:64044` (`defaults/Spells.lua:237`): Remove Psychic Horror (64044) from the Retail default list for Discipline Priest? Recommendation: Yes. Two builds in a row put it on no talent node. Keeping it is harmless too, since KickCD hides a spell the player does not know.
- `SEED:retail:shipped:unreachable:PRIEST:258:64044` (`defaults/Spells.lua:247`): Remove Psychic Horror (64044) from the Retail default list for Shadow Priest? Recommendation: Yes. Two builds in a row put it on no talent node. Keeping it is harmless too, since KickCD hides a spell the player does not know.
- `SEED:retail:shipped:no-evidence:RACE:Nightborne:260364` (`defaults/Spells.lua:348`): Remove Arcane Pulse (260364) as the Nightborne racial in the Retail defaults? Recommendation: Yes. DB2 shows damage and a slow, and slows are outside what the lists track.

## A command

- `/dev-copilot:wow-apply-fixes`: KICKCD-F-01 (B17), once accepted; also KICKCD-F-02, KICKCD-F-03 and KICKCD-E-06 as answered.
- `/dev-copilot:wow-debug-coverage fix`: DC-1 to DC-5 (B18), once accepted; DC-6 to DC-11 as answered.
- `/dev-copilot:sync-docs`: the B13 comment findings, once the owner confirms them:
- `core/LifecycleSetup.lua:113`: counts five Spells page subscriptions (two messages, three game events); there are seven, two messages and the five events of `PANEL_EVENTS` in `settings/Spells.lua` (KICKCD-F-02)
- `KickCD.toc:182`: names `/kcd debug probe`, the alias, where `/kcd probe` is the verb (KICKCD-F-02)
- `KickCD.toc:184`: says probe events reach a private frame that is gone (KICKCD-F-02)
- `modules/IconGrid_Handle.lua:27` cites `modules/IconGrid.lua:493-497`; the "small invisible square" comment is at `:522`
- `modules/IconGrid_Handle.lua:39` cites `modules/IconGrid.lua:576`; `SetMovable(true)` is at `:622`
- `modules/IconGrid_Handle.lua:50` cites `settings/Panel_Render.lua:133`; the Target / Focus pick is at `:137`
- `modules/IconGrid_Handle.lua:69` cites `modules/IconGrid.lua:528-529`; `SetAlpha` is at `:566`
- `modules/IconGrid_Handle.lua:79` cites `modules/IconGrid.lua:537`; `onDragStart` is at `:575`
- `modules/Castbar_Handle.lua:56` cites `settings/Panel_Render.lua:133`; the same pick, at `:137`
- `tests/test_icongrid_handle.lua:7` cites `modules/IconGrid.lua:493-497`; as above
- `tests/test_icongrid_handle.lua:290` cites `modules/IconGrid.lua:537`; as above
- `.luacheckrc:160` cites `settings/Slash.lua:323`; `SlashLib:New(d)` is at `:354`
- `/dev-copilot:wow-automated-tests release=2.3.0 commit`: the battery (B4) and the record of the re-look (B15), after the
  accepted work is built.
- `/dev-copilot:wow-screenshot-showcase`: W3, if the owner wants new screenshots.

`/dev-copilot:wow-pre-release KickCD` runs the first four in order.

## The bump

- B12: `/dev-copilot:bump-version 2.3.0`, which `/dev-copilot:wow-release` runs.

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply` (releasing-§4 step 6), then `/dev-copilot:wow-release-checklist after-bump`.
