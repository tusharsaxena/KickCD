# Debug coverage 2026-12-30: fix list

Eleven findings: five block a release (DC-1 to DC-5) and six do not. All apply to both clients. The newest audit
(`docs/audits/2026-12-30/`) lists none of them; its KICKCD-F-02 corrects other stale statements in the docs.

"Per session" is the change to the 90 lines of `02_COVERAGE.md`. Test names are proposals.

## Blocking

### DC-1: the cooldowns report formats a spell name that may be secret

- **Id:** `DEBUG:unsafe:modules/Cooldowns.lua:DebugDump`
- **Flow:** F3, the `cooldowns` section and `/kcd debug spells`. **Where:** `modules/Cooldowns.lua:850`.
- **Rule:** debug-logging-§4, events-frames-taint-§8, releasing-§2.B18. **Blocks:** yes (unsafe).
- **Why:** `docs/midnight-quirks.md:460` records that every field of `C_Spell.GetSpellInfo` comes back secret in combat
  against a target that can be interrupted. The name goes straight into a format call. `charges`, on the same line,
  goes through the safe stringifier, and so does the same name in the `spells` section.
- **Before:** `[Diag] section cooldowns failed: ... bad argument #2 to 'format'`, and no spell row (with the kit's
  secret stand-in).
- **After:** `[Cooldowns]   [47528] <secret> ready=true active=false cdObj=nil chargeCdObj=nil charges=nil`
- **Fires:** only when a report is run. **Per session:** 0.
- **Test:** `tests/test_debug_secrets.lua`, the dump with a secret spell name prints every row.

### DC-2: a failed simulated handler builds its error text with logging off

- **Id:** `DEBUG:unsafe:core/Events.lua:failed`
- **Flow:** F16. **Where:** `core/Events.lua:49`.
- **Rule:** debug-logging-§4 (nothing is built while logging is off), releasing-§2.B18. **Blocks:** yes (unsafe).
- **Why:** the error is stringified before the call reaches the gate. The sink stringifies its arguments itself, so the
  early call is not needed. It costs almost nothing: it runs only when a handler raises during a simulation.
- **Before and after:** the line does not change: `[Events] handler for UNIT_SPELLCAST_START failed: <error>`. With
  logging off, one stringify call becomes none.
- **Fires:** once per raise. **Per session:** 0.
- **Test:** `tests/test_event_routes.lua`, a raise with logging off calls no stringifier, and with logging on writes the
  same line.

### DC-3: a cast that starts while the cast bar may not show writes nothing

- **Id:** `DEBUG:missing:modules/Castbar_Events.lua:OnCastStart`
- **Flow:** F7. **Where:** `modules/Castbar_Events.lua:93`, `:95`, `:101`, `:103`; the outcome lines are at
  `modules/Castbar.lua:687`.
- **Rule:** debug-logging-§8 (the core flow with its no-op decisions). **Blocks:** yes (a main flow ends in nothing).
- **Why:** the cast and channel handlers return before the outcome is logged when the bar is not allowed to show. This
  was played three ways: `in_combat` mode out of combat, the cast bar switched off, and a friendly target in the interruptible
  mode. The same handlers are silent when the client returns no cast. `docs/debug.md` says the suppressed case is
  logged, and the test that covers it calls the inner function directly. That function's text also names the
  visibility mode when the real reason is that the cast bar is switched off.
- **Before:** no line.
- **After:** `[Castbar] [target] cast not shown: visibility in_combat` or `[Castbar] [target] cast not shown: cast bar
  off` or `[Castbar] [target] cast not shown: the client returned no cast`
- **Fires:** when the outcome differs from the last one for that unit, never once per cast. **Per session:** about +5;
  the steady state stays at 0.
- **Test:** `tests/test_castbar_frame.lua`, each reason through the event, then 100 repeats with one line.

### DC-4: a grid that is already hidden never says why

- **Id:** `DEBUG:missing:modules/IconGrid_Visibility.lua:RefreshVisibility`
- **Flow:** F5 and F20. **Where:** `modules/IconGrid_Visibility.lua:141`.
- **Rule:** debug-logging-§8 and §9 (the console's own change gate, which Clear and switching logging on arm again).
  **Blocks:** yes (a main flow ends in nothing).
- **Why:** the line compares with a value the grid keeps while logging is off. A player who turns logging on because the
  icons are missing gets no visibility line at all until the grid flips. `docs/debug.md` says every gate is armed
  again. While the grids are unlocked, the line also names a visibility mode that is not the reason.
- **Before:** no line; and while unlocked `[IconGrid] [target] visibility in_combat: shown`
- **After:** `[IconGrid] [target] visibility in_combat: hidden` on the first refresh after logging goes on; and while
  unlocked `[IconGrid] [target] visibility: shown (unlocked)`
- **Fires:** on a change, plus once per unit after Clear or logging on. **Per session:** about +4; the steady state stays
  at 0.
- **Test:** `tests/test_icongrid_visibility.lua`, hidden, then logging on, then one refresh gives one line per unit, and
  100 more give none.

### DC-5: a migration at login leaves no line anyone can read

- **Id:** `DEBUG:missing:core/Database_Migrations.lua:migrateDebug`
- **Flow:** F1. **Where:** `core/Database_Migrations.lua:117`, `:279`, `:320`, `:629`, `:688`; `core/Database.lua:294`,
  `:341`.
- **Rule:** debug-logging-§8 (migration, when one runs; bulk rewrites of stored data) and §1 (the at-enable queue).
  **Blocks:** yes (a main flow has no line).
- **Why:** migrations run at login, logging is always off at login, and these lines go through the plain gate. They land
  only on a profile switch made with logging on. Four steps have no line at all: the legacy unit fold, the label
  backfill, the full-skin step and the first seeding of the spell lists.
- **Before:** no line after a login.
- **After:** one held line, written when logging is next turned on: `[Migrate] at login: schema v3 -> v10; 1 color, 1 font
  flag, 2 spec keys; 40 spell lists seeded`. A failed step reads `[Migrate] at login: v6 -> v7 failed: <error>`.
- **Fires:** at most once per login, and only when something changed. **Per session:** 0, or +1 after an update.
- **Test:** `tests/test_database.lua`, migrate with logging off, turn it on, find the line; a login with nothing to do
  holds nothing.

## Not blocking

### DC-6: a changed color prints as an empty table

- **Id:** `DEBUG:missing:settings/SchemaSetup.lua:fmtSetValue:units.target.castbar.interruptible.barColor`
- **Where:** `settings/SchemaSetup.lua:76`. Every color setting is affected.
- **Rule:** debug-logging-§10 (path and value). **Blocks:** no; the flow has a line, without its value.
- **Why:** the formatter lists numbered entries only, and stored colors have the keys r, g, b and a since schema v4. The
  existing test uses the old shape.
- **Before:** `[Set] units.target.castbar.interruptible.barColor = {}`
- **After:** `[Set] units.target.castbar.interruptible.barColor = {a=1, b=0.6, g=0.4, r=0.2}`, as the report prints it.
- **Fires:** once per settled change. **Per session:** 0.
- **Test:** `tests/test_settings_log.lua`, a color with named keys.

### DC-7: icons dropped by a small grid are not in the log, and the report counts them

- **Id:** `DEBUG:missing:modules/IconGrid.lua:Layout`
- **Where:** `modules/IconGrid.lua:496`, `:539`; `modules/Diagnostics.lua:205`.
- **Rule:** debug-logging-§8 and §14. **Blocks:** no (minor flow; a chat line does say it).
- **Before:** chat only; the report says `laid out=6` for a grid that draws fewer.
- **After:** `[IconGrid] [target] layout: 2 of 6 icon(s) drawn, 4 past the 1-slot grid`, and in the report `laid out=2
  dropped=4`
- **Fires:** when the number dropped changes, per unit. **Per session:** 0, or +2 when it happens.
- **Test:** `tests/test_icongrid_layout_pass.lua` and `tests/test_diagnostics.lua`.

### DC-8: a loading screen has no line

- **Id:** `DEBUG:missing:modules/Cooldowns.lua:OnPlayerEnteringWorld`
- **Where:** `modules/Cooldowns.lua:738`; the grid, cast bar and label handlers listen to the same event.
- **Rule:** debug-logging-§8 (diagnosis: a loading screen). **Blocks:** no (minor).
- **Before:** no line, and when nothing changed no other trace either.
- **After:** `[State] loading screen: spells, grids, cast bars and labels refreshed`
- **Fires:** once per loading screen, from one handler. **Per session:** +1. The loading-screen path of step 4 then
  writes one line per loading screen, which is an event and not a repeat.
- **Test:** `tests/test_flow_traces.lua`, one event gives one line.

### DC-9: the first-run skin picker is held through combat without a line

- **Id:** `DEBUG:missing:core/SkinSetup.lua:MaybeShowSkinPicker`
- **Where:** `core/SkinSetup.lua:484`, `:497`.
- **Rule:** debug-logging-§8 (diagnosis: held work and its flush). **Blocks:** no (minor).
- **Before:** no line. `docs/debug.md` also says KickCD holds nothing until combat ends, which is wrong here.
- **After:** `[State] skin picker held: in combat`, then `[State] skin picker shown: combat ended`
- **Fires:** once per profile, for a first login in combat. **Per session:** 0.
- **Test:** `tests/test_flow_traces.lua`, hold and flush.

### DC-10: in the default mode each cast writes four lines where two would do

- **Id:** `DEBUG:noise:modules/IconGrid_Visibility.lua:logGateChange`
- **Where:** `modules/IconGrid_Visibility.lua:142`, `:262`.
- **Rule:** debug-logging-§9 (one summary per pass). **Blocks:** no (noise).
- **Why:** in the interruptible mode the grid shows and hides with the cast, and the gate line changes on the same event.
  100 casts write 400 lines; the console holds 3000.
- **Before:** `[IconGrid] [target] visibility target_casting_interruptible: shown` and `[Cast] [target] cast gate:
  interruptible on`
- **After:** `[IconGrid] [target] visibility target_casting_interruptible: shown (interruptible on)`. The separate gate
  line stays for the other modes, and when the gate changes in the middle of a cast.
- **Fires:** twice per cast, down from four times. **Per session:** about -2; 100 casts go from 400 lines to 200.
- **Test:** `tests/test_icongrid_visibility.lua`, one cast on and off gives two lines.

### DC-11: the flows left out on purpose need a ruled list

- **Id:** `DEBUG:missing:docs/debug.md:not-traced-on-purpose`
- **Where:** `docs/debug.md:127`.
- **Rule:** debug-logging-§8 (*Not traced on purpose*). **Blocks:** no.
- **Before:** a bold paragraph with no ruling date, which leaves out four of the flows.
- **After:** a `## Not traced on purpose` section dated with the ruling. It would list: target and focus swaps (their effect is a
  line), each cast start and stop (the outcome line covers the change), the 0.1 s repaint and the bar's own update (they
  decide nothing), the hold after a cast ends, a unit label shown or hidden, the glow decision for each icon, and handle
  and label positions (a screenshot shows them better). The same edit corrects the page: the version and link in its
  opening, the missing `Sim` and `TIMING` tags, and the sentence that says the debug topics write to chat.
- **Per session:** 0. **Test:** none; the documentation suite reads the page.

## Already decided, not asked again

- **Two `(gcd)` lines per global cooldown** (`modules/Cooldowns.lua:570`). GitHub #15 decided to mark them and not to hide
  them, because hiding could hide a real cooldown. The code still says so. 200 lines per 100 global cooldowns.

## For LibKa0s

Nothing to ask. One thing was looked at and is not a finding: `libs/LibKa0s/Lifecycle.lua:149`,
`libs/LibKa0s/OptionsRegistry.lua:341`, `libs/LibKa0s/Slash.lua:518` and `libs/LibKa0s/OptionsSkinPicker.lua:1402` build
their short text before the host's sink checks whether logging is on. That is the contract debug-logging-§4 writes down
(the message arrives formatted), and each fires only when a player does something.

## Side findings

None that changes behavior.
