# Debug surfaces

KickCD has three kinds of debug output:

- **The debug console** is `LibKa0s-DebugLog-1.0`'s window. Continuous, tagged `NS.Debug` lines land
  there while the session flag is on.
- **The diagnostics report**, `/kcd diagnostics`, is one structured snapshot of the addon's state,
  appended to the same console after whatever trace is already there. It is what a bug report
  carries (`debug-logging-§14`). Running it turns debug logging on for the session.
- **The report verbs** (`/kcd spells list` and the four debug topics, `/kcd debug spells`,
  `castbar`, `interrupt`, `events`) are narrower one-shot read-outs. Each is written into the
  console through `LibKa0s-DebugLog-1.0`'s `D:Report` (`debug-logging-§15`, AD-79-KC): ungated, so
  it lands whether the debug flag is on or off and never changes it, under a `/kcd <verb>` header,
  the console revealed, and exactly one chat line pointing at it. The first three topics are also
  sections of the report.

The report and the topics are why this page exists (`documentation-§3`, Tier 2: debug surfaces
beyond the LibKa0s default console). The console and the report's frame are the library's, and
their contract lives in LibKa0s's
[`docs/api/DebugLog/version-28.19.2.7.1-docs.md`](https://github.com/tusharsaxena/LibKa0s/blob/master/docs/api/DebugLog/version-28.19.2.7.1-docs.md)
(DebugLog minor 28, with its diagnostics file at minor 19, its gates file at minor 2, its window file
at minor 7 and its timing file at minor 1, as vendored at LibKa0s v1.152.0). This page
covers only what KickCD adds on top.

## The console

| Command | Effect |
|---|---|
| `/kcd debug` | Toggles the console window and prints the `/kcd debug` verb list. |
| `/kcd debug window` | Toggles the console window: "KickCD — Debug", `KickCDDebugWindow`. |
| `/kcd debug on` / `off` / `toggle` | Sets, clears or flips the debug flag through `DebugLog:SetEnabled`, and confirms on one chat line. |

What KickCD supplies, all in `core/DebugLogSetup.lua`:

- **The flag is ours, and session-only.** It is `NS.State.debug`: off at login, never written to
  SavedVariables, and reset by every `/reload`. There is no schema row for it. The General page's
  "Debug console" checkbox shows and hides the window; it does not set the flag.
- **The buffer is the library's** (`lib.MAX_BUFFER`, 3000 lines at LibKa0s v1.152.0). The copy
  window pastes out of it, so a long capture keeps only its newest lines. Nothing in this addon sets
  or repeats the number.
- **The `[Init]` line** opens a session when the flag goes on:
  `KickCD v<version>, schema v<n>, profile '<name>'`. When this client refused an event name it adds
  `, N rejected event(s)`; `/kcd debug events` lists them, and so does the report's `events` section.
- **Dependency lines wait for the first enable.** An optional library that did not load is one
  line, written at load into the console's at-enable queue (`D.DebugAtEnable`, LibKa0s v1.65.0) and
  landing after the `[Init]` summary the first time logging is turned on:
  `[Init] LibCustomGlow-1.0 absent; no icon glows`, `[Init] LibSharedMedia-3.0 absent; stock fonts
  and textures only`. The launcher's state lines (`[Launcher] registered`, or LibDataBroker-1.1 /
  LibDBIcon-1.0 absent) take the same queue through its descriptor's `debugAtEnable`. Each held line
  is written once, not on every enable edge.
- **What the login changed waits there too.** Migrations run at login, when logging is off, so
  `Database:Init` holds one line in the same queue:
  `[Migrate] at login: schema v3 -> v10; 1 color, 1 font flag, 2 spec keys; 40 spell lists seeded`,
  with `v6 -> v7 failed: <error>` in it when a step raised. A new install reads
  `schema v0 -> v10` and its seeded lists. A login that changed nothing holds nothing.
- **The sink is `NS.Debug(tag, fmt, ...)`**, bound bare to the library's gated `Debug`. A call with
  the flag off does nothing and allocates nothing.
- **The report's brand and sections.** The descriptor's `brandName` is `Ka0s KickCD`, which both
  report markers carry, and its `diagnostics` field hands the library `NS.Diagnostics.Sections()`
  (`modules/Diagnostics.lua`), resolved each time a report runs rather than at load.

On a load without LibKa0s the flag still works and `on` / `off` still confirm. The window is gone,
and the stub says so once. It renders no line of its own (`debug-logging-§3`).

### Tags in use

| Tag | Emitted by | What it logs |
|---|---|---|
| `Init` | `core/DebugLogSetup.lua`, `core/Database_Migrations.lua` | The session summary; an optional library that did not load (held for the first enable); the color and font-flag migrations |
| `Migrate` | `core/Database_Migrations.lua` | What the login changed, one line held for the first enable; with logging on, on a profile switch, copy or reset: each step that changed something, the spec-key migration (each resolved, unresolved or colliding entry), the spell lists seeded, and a step that raised |
| `Set` | `settings/SchemaSetup.lua`, `core/Database.lua`, `core/KickCD.lua`, `settings/Slash.lua` | Every schema write (`<path> = <value>`, debounced), bulk-reset brackets, profile reset and copy; a host `/kcd lock`, `unlock`, `list`, `get`, `set`, `profile`, `reset`, `resetall` or `resetposition` refused because the db or the settings layer is not ready, or a `/kcd reset` given a retired page word |
| `Profile` | `core/Database.lua` | Profile switches |
| `Debug` | `core/KickCD.lua`, `modules/Probe.lua` | A `/kcd debug` word refused: an unknown subcommand (naming it), or a topic whose module is missing (`spells` with no Cooldowns module, `castbar` with no Castbar module, `interrupt` with no `Compat.DebugInterrupt`); a `/kcd probe` start, stop or word refused (`/kcd probe start refused: already running`) |
| `Spells` | `core/Database.lua`, `core/KickCD.lua`, `core/SpellInput.lua`, `settings/Spells.lua` | Spell-list edits and resets, a spell-list write or `/kcd spells` verb refused (naming the guard), a skipped cooldown-manager check, the cooldown-manager set each time it is built (with the site and message of any viewer call that raised), and an add the cooldown-manager gate refused |
| `Cooldowns` | `modules/Cooldowns.lua` | Each watched-list rebuild (watched and skipped counts), a rebuild that watched nothing and why, and material state changes |
| `IconGrid` | `modules/IconGrid.lua`, `modules/IconGrid_Visibility.lua` | Visibility decisions per unit, with the cast gate in the interruptible mode; the per-unit list summary (drawn, not castable, duplicate IDs skipped); the icons a small grid dropped; a unit enabled or disabled |
| `Cast` | `modules/IconGrid_Visibility.lua` | The interruptible cast gate per unit, when the visibility line has not just said it |
| `Castbar` | `modules/Castbar.lua` | A cast's outcome per unit when it changes: `cast shown`, `cast not shown: <reason>` (`visibility <mode>`, `cast bar off` or `the client returned no cast`), or skipped for no duration object; a unit enabled or disabled |
| `Lifecycle` | LibKa0s-Lifecycle-1.0, through `core/LifecycleSetup.lua`'s `debug` sink | The addon standing down or up: `stood down: added <hold> (holds: <set>)`, `stood up: released <hold> (holds: none)` |
| `Cmd` | LibKa0s-Slash-1.0, through `settings/Slash.lua`'s `debug` sink | A `/kcd` verb the dispatcher refused, `refused <verb>[ <arg>]: <guard>`: a feature verb while disabled, an unknown verb, `get` / `set` / `reset` usage or not-found, a `set` value it could not parse or the seam refused, a reset with no default, a profile switch refused (unavailable, already current, in combat, unknown profile) |
| `Combat` | `core/State.lua` | Entering and leaving combat |
| `State` | `modules/Cooldowns.lua`, `core/SkinSetup.lua` | A loading screen; the first-run skin picker held in combat, then shown (or why it was not) |
| `Open` | `core/KickCD.lua` | The settings panel opening, or refused (in combat, or the options layer did not load) |
| `Events` | `core/CoreSetup.lua`, `core/Events.lua` | Each event name the client refused to register; during a simulation, a delivered handler that raised, `handler for <event> failed: <error>`, and once per session `deliver: AceEvent registry unreadable` when the delivery cannot read AceEvent's registry |
| `Launcher` | LibKa0s-Launcher-1.0, through `core/LauncherSetup.lua`'s `debug` and `debugAtEnable` sinks | Launcher registration (or the missing library that skipped it), held for the first enable, and the minimap button shown or hidden |
| `Cfg` | LibKa0s-Options-1.0, through `settings/OptionsSetup.lua`'s `debug` sink | The settings panel opening and registering, including an open refused, a register parked in combat and its `register flushed (combat ended)`; each act the combat lock refuses, `<what> refused (in combat)`, once per combat (a write, Defaults, a button, a tab; the Units page's `section <key>` and `defaults grid/<entry>` among them) |
| `Sim` | `modules/Sim.lua`, and LibKa0s-Sim-1.0 through the `debug` sink it and `core/SimSetup.lua` pass | What the simulator could not do: a step, a scenario's timeline or a panel callback that raised |
| `TIMING` | LibKa0s-DebugLog-1.0's timing file, for this addon's timed opens (`settings/Spells.lua`) and long-frame watch (`core/DebugLogSetup.lua`) | Each timed open with its milliseconds, parts and heap; each long frame, with the last work before it |

A new tag is a one-word string at the call site. Add its row here in the same change. The report's
own tags are listed with its sections below; the report writes them through the ungated append, not
through `NS.Debug`.

### Coverage

What the console records, by flow, so a pasted log can be read back into what happened
(`debug-logging-§8`), and how each repeating path stays quiet when nothing changed
(`debug-logging-§9`). Every line is one gated `NS.Debug` call; its string-building sits behind the
flag.

**Four tags are the library's**, not this addon's: `Cmd` (LibKa0s-Slash-1.0), `Lifecycle`
(LibKa0s-Lifecycle-1.0), `Cfg` (LibKa0s-Options-1.0) and `Launcher` (LibKa0s-Launcher-1.0). The
library decides those refusals and edges, and writes their lines through the `debug` sink each
descriptor is passed, which is `NS.Debug`. No host code writes them, and none repeats one: a
refusal or an edge is one line, not two.

**The change gates are the console's.** The watched-list, icon-list, dropped-icon, cast-gate and
cast-bar lines go through `NS.DebugLog.DebugChanged(key, tag, fmt, ...)` (LibKa0s-DebugLog-1.0's
gates file), keyed per unit where the line is per unit, and a unit disabled forgets its key. The
visibility line uses `DebugOnce`, forgotten when the shown state or its reason changes, so that a
gate flip in the middle of a cast stays the `Cast` line's. Clearing the console
or turning logging on re-arms every gate, so the first pass after either writes where things stand
even when nothing changed: a grid that was already hidden says so on its next refresh.

| Flow | Tag | Emitted when | Repeating path? |
|---|---|---|---|
| Session | `Init` | Logging is switched on: version, schema, profile, rejected events; then each optional library that did not load, held from load in the at-enable queue | No |
| Migration | `Init`, `Migrate` | At login, one held line saying what changed; on a profile event with logging on, a step that ran, converted something or raised, and the lists seeded | No |
| Settings | `Set`, `Profile` | Every schema write (debounced per path), a bulk reset or copy, a profile reset, copy or switch; a host settings verb refused (`/kcd <verb> refused: <guard>`) | Debounced, one line per settled value |
| Spell list | `Spells` | An add, remove, move, enable, category change or reset; a write the writer refused (`<act> <id> in <class>/<spec> refused: <guard>`, from `core/Database.lua`, so the Spells page and `/kcd spells` share it); a `/kcd spells` verb refused before it reached the writer (`/kcd spells <verb> refused: <guard>`: parse, usage, no list, unknown category or subcommand, db not ready); an add the cooldown-manager gate refused; the gate skipped off the live spec or with no viewer API | No, user-driven |
| Cooldown Manager | `Spells` | The set is built after a login, talent swap or spec change: its size, how many viewer calls raised, and each distinct `site: message` among them (up to three, then a `+N more` count) | No, memoized |
| Watched list | `Cooldowns` | A rebuild whose class, spec, watched or skipped IDs differ from the last one logged, or a rebuild that watched nothing (no class/spec, no stored list) | Yes: change-gated on the console (`DebugChanged`) |
| Cooldown state | `Cooldowns` | A poll that found a material change (ready, active, dropped), marked `(gcd)` when the global cooldown explains all of it | Yes: silent on a poll with no material change |
| Icon list | `IconGrid` | A rebuild whose drawn, not-castable or duplicate IDs differ from the last one this unit logged, or a rebuild with no spec or no stored list | Yes: change-gated per unit on the console (`DebugChanged`) |
| Icons dropped | `IconGrid` | The number of icons past the grid's rows and columns changes, and when all fit again | Yes: change-gated per unit on the console (`DebugChanged`) |
| Visibility | `IconGrid` | A unit's grid flips between shown and hidden, or the reason changes (`visibility <mode>`, or `visibility: shown (unlocked)` for the preview); in the interruptible mode the line ends in the gate, `shown (interruptible on)` | Yes: once per state and reason on the console (`DebugOnce`) |
| Cast gate | `Cast` | A unit's interruptible gate label changes; in the interruptible mode only for a flip in the middle of a cast, since the visibility line says the rest | Yes: change-gated per unit on the console (`DebugChanged`) |
| Cast bar | `Castbar` | A unit's cast outcome changes: shown, not shown with the reason, skipped for no duration object | Yes: change-gated per unit on the console (`DebugChanged`) |
| Unit edges | `IconGrid`, `Castbar` | A unit is enabled or disabled (reconcile acts only on a mismatch) | No |
| Stand-down | `Lifecycle` (library) | The addon stands down or back up, naming the hold that did it (`disabled`, or a perf hold) and the resulting set; a call that changes nothing writes nothing | No |
| Slash refusals | `Cmd` (library) | A `/kcd` verb the dispatcher refused, naming the verb and the guard (the disabled gate, an unknown verb, `get` / `set` / `reset` usage, not-found or parse, a profile switch in combat) | No, user-driven |
| Combat | `Combat` | `PLAYER_REGEN_DISABLED` / `_ENABLED` | No, one line per edge |
| Loading screen | `State` | `PLAYER_ENTERING_WORLD`, from the tracker alone, for the four modules that refresh on it | No, one line per loading screen |
| Held work | `State` | The first-run skin picker asked for in combat, and what became of it on the frame after combat | No |
| Settings panel | `Open`, `Cfg` (library) | The panel opens, registers, or is refused (in combat, or the options layer missing); a registration parked in combat and flushed at its end; an act on an open panel the combat lock refused | No, once per combat per act |
| Debug verbs | `Debug` | A `/kcd debug` word refused: an unknown subcommand, or a topic whose module is missing; a `/kcd probe` start or stop refused, with its guard, or an unknown probe word | No, user-driven |
| Events | `Events` | The client refuses an event name, once per name per session; a simulated delivery's handler raises (one line per raise), or the delivery cannot read AceEvent's registry (once per session) | No, simulation-driven only |
| Launcher | `Launcher` (library) | The minimap button shown or hidden; its state lines (`registered`, a broker library absent, no minimap table), written at login and held in the at-enable queue until logging is first turned on | No |

**Nothing to write a line for:**

- **`ADDON_RESTRICTION_STATE_CHANGED`.** KickCD does not register it; secret values are handled
  per read (see [midnight-quirks.md](midnight-quirks.md)).
- **The settings panel's parked registration.** Its hold and its flush are the library's `Cfg` lines.
- **`/kcd debug on`, `off`, `toggle` or `window` with the DebugLog module missing.** That module is
  the log, so there is nowhere to write the refusal; the chat line is the record.

## Not traced on purpose

The owner ruled these flows out on 2026-12-31 (`debug-logging-§8`;
[debug-coverage/2026-12-30](debug-coverage/2026-12-30/03_FIX_LIST.md), DC-11). A line for any of them
would flood the log or repeat one that is already there.

| Flow | Why it has no line |
|---|---|
| Target and focus swaps | Their effect is a line: the visibility line, the cast gate and the cast bar's outcome all move on what the swap did. A line per swap would be one per tab-target in combat |
| Each cast start and stop | The outcome line covers the change. A target casting every few seconds through a dungeon would push everything else out of the buffer |
| The 0.1 s cooldown repaint and the cast bar's `OnUpdate` | They repaint and decide nothing |
| The hold after a cast ends | A setting with a fixed length; the bar's outcome is already logged |
| A unit label shown or hidden | It follows its display, whose own line says why |
| Each icon's glow decision | It follows the cooldown and cast gate lines; one line per icon would flood the log |
| Handle and label positions | Drawing geometry, which a screenshot shows better |

## `/kcd diagnostics`: the report (`debug-logging-§14`)

Run it **after** reproducing the problem, not before. It is appended below whatever the console
already holds, so the trace you just produced and the state it left behind travel in one **Copy**.
That is what the README's *Reporting a bug* steps do.

**Two forms, no third.** `/kcd diagnostics` and `/kcd debug diagnostics` (either case, and through
`/kickcd` as well as `/kcd`) are the same call. The first is its own `diagnostics` row in
`NS.COMMANDS` (`core/KickCD.lua`); the second is tested in `runDebug` before every other `debug`
word and before the bare toggle. Both end in `NS.DebugLog:RunDiagnostics()`. There is no `diag`,
`dump` or `dx` alias: `/kcd diag` gets the library's `unknown command 'diag'` line and the help
index, and `/kcd debug diag` is an ordinary unknown `debug` word, answered like any other (the
unknown-word line, then the bare `/kcd debug` toggle and verb list). The console's title bar
carries a third way in: the orange **Diagnostics** link just right of the `Debug: ON` / `Debug: OFF`
label, which runs the same `RunDiagnostics()`.

**It turns logging on for the session.** Running the report, by either form or the link, turns
debug logging on first when it is off (`debug-logging-§14`, DebugLogDiagnostics 2), through the
flag's one seam, `NS.DebugLog:SetEnabled(true)`, exactly as `/kcd debug on` would. So chat prints
`debug logging ON`, and the `[Debug] logging enabled` line and the `[Init]` summary land just ahead
of the report, whose header then reads `debug logging: on`. It never turns logging off, and with
logging already on it writes no second enable line. A `/reload` turns it off again, as it always
does. KickCD keeps the library's default: its descriptor does not set
`diagnosticsEnablesLogging = false`. The sections themselves read state only and never touch the
flag; only the run does.

**What it does to the console.** It writes through the library's raw append, not the gated sink
`NS.Debug`, so the whole report lands whatever the flag read before the run. It never clears the
console, and it shows the console if it was hidden. Then it prints one chat line: *Diagnostic report
written to the debug console: N lines. Use Copy to share it.* A run that found logging off has
printed the `debug logging ON` line just before it.
`debug` and `diagnostics` are both reserved verbs (`slash-commands-§2`) on the library's live set,
so both forms answer while the addon is **disabled**.

**The shape.** The library writes the frame; `modules/Diagnostics.lua` writes the sections, in this
order. The markers and the identity header carry the `[Diag]` tag; each section's lines carry the
tag shown.

| Part | Tag | Written by | What it holds |
|---|---|---|---|
| Begin marker | `Diag` | the library | `==== Ka0s KickCD diagnostics begin ====` |
| Identity header | `Diag` | the library | The `[Init]` summary line, the client version, build, date and interface, the locale, the debug flag, the two combat reads, and every LibKa0s file **running** in the client with its minor (running, because under LibStub another addon's newer copy may be the one loaded) |
| `state` | `State` | this addon | **Lifecycle first**: the stored `enabled`, whether the latch has stood the addon down, the Lifecycle holds; the schema version stored and in code; the profile and `locked` (unlocked is the placement preview); `State.inCombat` and the viewed unit |
| `settings` | `Set` | this addon | Every schema row that differs from its default as `path = value (default)`, plus the always-print rows whatever their value: `enabled`, `locked`, `visibility`, `scale`, `alpha`, `units.focus.link`, and per unit its `enabled`, both glow triggers and the cast bar's `enabled`, orientation, grow direction, auto-size and anchor mode. Then how many rows printed |
| `units` | `Units` | this addon | Per unit: stored enable, linked, and whether it is wanted now |
| `spells` | `Spells` | this addon | The class and spec, the current spec's list with `off` on a disabled row and `unlearned` on a spell the player does not know (a tracked item, KickCD#5, prints as `item:N <name>`, with `not carried` while the player has none), and how many stored lists exist and how many differ from their defaults |
| `cooldowns` | `Cooldowns` | this addon | The `/kcd debug spells` dump, routed into the report |
| `cmcache` | `CMCache` | this addon | The Cooldown Manager cache's state and its spell count, read from the memo. Retail only: on WoW Forever the gate is absent and so is the section (MKF-KC-12) |
| `icongrid` | `IconGrid` | this addon | Per unit: enabled, shown, active and free icons, how many are laid out and how many the grid dropped, handle; the saved anchor against the live one; the last visibility decision and the three cached glow-gate scalars (`casting`, `interruptible`, and `any`, the raw cast state the `target_casting` trigger reads) |
| `castbar` | `Castbar` | this addon | Per unit: enabled, shown, casting; the anchor mode and the saved anchor against the live one; then the `/kcd debug castbar` dump for that unit |
| `interrupt` | `Interrupt` | this addon | The `/kcd debug interrupt` dump, once for `target` and once for `focus` |
| `unitlabel` | `UnitLabel` | this addon | Per unit: show, text, attach point, shown |
| `events` | `Events` | this addon | `rejected events: <names>`, or `rejected events: -` when there are none |
| `perf` | `Perf` | this addon | Whether a perf capture is running and whether it is suspended |
| `sim` | `Sim` | this addon | `sim: idle`, or while a simulation runs one line each: the scenario, the step `pos/total`, the events fired, the kick and CC spell ids, and simulated combat `on`/`off` (KickCD#38 H8) |
| `timing` | `TIMING` | the library, by this addon's call | `LibKa0s-DebugLog-1.0`'s `TimingSection`: every open timer this session (the Spells page's *Spells page*, *Spells rows* and *Spells band*) with its count and its first, last and largest time, and the long frames the watch caught (`WatchLongFrames(true)`, core/DebugLogSetup.lua) |
| `truncated` line | `Diag` | the library | Only when a cap bit: `truncated: N line(s) omitted, per-list caps hit=yes/no` |
| End marker | `Diag` | the library | `==== Ka0s KickCD diagnostics end: N line(s) ====`, counting both markers |

**The topics are reused, not copied.** `Cooldowns:DebugDump(emit)`, `Castbar:DebugDump(unit, emit)`
and `Compat.DebugInterrupt(unit, emit)` take an optional line sink. A slash topic
passes the one `D:Report` hands it, which writes into the console ([The report
verbs](#the-report-verbs-debug-logging-15)); the report passes one that writes into the report under
the section's tag.
One dump backs both surfaces, so they cannot drift apart.

**Reading it.** Start with `state`. `stood down=true` means the addon is off, and the runtime
sections below it say so rather than describe released machinery. Then:

- An icon missing, stuck ready or stuck on cooldown: compare `spells` (what the list holds, and
  whether the spell is `off` or `unlearned`) with `cooldowns` (what the tracker actually watches).
  A spell in the first and not the second was filtered at rebuild.
- A grid or cast bar in the wrong place: the `anchor saved=… live=…` lines. `live=not built` means
  no frame exists for that unit.
- A grid or bar that never shows: `units` (`wanted=false`), then the `icongrid` last-visibility and
  cast-gate line, then `interrupt` for what the client returned.
- A wrong cast bar color: the configured and live colors at the end of that unit's `castbar` lines.

**Stood down.** While the addon is disabled every section still runs. `cooldowns`, `icongrid`,
`castbar` and `unitlabel` each print one `stood down: …` line rather than an empty list that reads
like a bug. `state`, `settings`, `units`, `spells`, `cmcache`, `interrupt`, `events`, `perf`, `sim`
and `timing` print in full.

**Caps.**

- The whole report: at most `min(lib.DIAG_MAX_LINES, lib.MAX_BUFFER - 100)` lines, markers
  included. That is **1200** at LibKa0s v1.152.0 (`min(1200, 3000 - 100)`), so a full report leaves at
  least 1800 lines of trace above it in a full console. Two lines stay reserved for the `truncated`
  line and the end marker, so a capped report still ends properly. KickCD's report is far smaller:
  its suite holds it to 200 lines on a default profile.
- The spell list: 40 entries, the library's default, then `(+N more)`.
- A list line (the spell list, the rejected events, the running minors) wraps onto indented
  continuation lines at 200 characters rather than being cut.

**What it deliberately never does.** It takes or releases no Lifecycle hold, registers no event,
arms no timer, writes no setting and builds no instance or frame. Instances are read through
`PeekInstance`, never `GetInstance`; spell lists through `Database:GetSpellList`, never
`EnsureSpellList`; the Cooldown Manager set through `SpellInput.CooldownManagerCacheState`, never
`CooldownManagerSet`, which would force the category walk. The cast record is described by type
only: no cast name, texture, spell ID or `notInterruptible` value is printed, and no remaining
duration is read. Nothing compares or adds a value read from a frame or the client; frame points
and `IsShown` are read under `pcall` and printed, never compared. It calls no protected API, so it
is safe in combat. Every value reaches a line through the library's `out:add`, which stringifies it
through `SafeToString` before any format sees it, so a secret value prints as `<secret>` instead of
raising. The library runs each section under its own `pcall`, and `icongrid`, `castbar` and
`interrupt` run each unit under another, so one that raises costs exactly one line
(`section <name> failed: <err>`) and the next one still prints.

**Without LibKa0s** there is no console to write into: both forms print
`/kcd diagnostics is unavailable: the LibKa0s library did not load.` and write nothing
(`core/DebugLogSetup.lua`'s degraded arm).

Nothing is redacted: the report goes to the maintainer privately with a bug report, so it prints
what reproducing a bug needs. Report lines are English diagnostic text and do not go through `NS.L`;
the one chat line is the library's.

**Adding a section.** Write a read-only function `X.<Name>(out)` in `modules/Diagnostics.lua`, add
it to `X.Sections()` in report order, add its row to the table above, and cover it in
`tests/test_diagnostics.lua` (the section-order case names every section).

## The report verbs (`debug-logging-§15`)

`/kcd spells list` and the four topics below are **reports** (the owner's ruling of 2026-11-08,
LibKa0s#79). Each goes through the one helper `report` in `core/KickCD.lua`, which is
`NS.DebugLog:Report(tag, title, body)`:

- The body is written into the console under a `/kcd <title>` header (tag `Debug` for the topics,
  `Spells` for `spells list`) through the library's ungated append, so it lands with logging off and
  leaves the flag as it was.
- A hidden console is shown, and chat prints exactly one pointer:
  `<title>: N lines written to the debug console. Use Copy to share it.`
- A refusal or usage line (`unknown unit 'x', expected target or focus`, `Could not determine
  class+spec ...`, `Cooldowns module not loaded`) is printed in chat by the verb before the report,
  and writes nothing to the console. A one-line answer stays in chat too: `no rejected events`,
  `no spells tracked for <CLASS>/<SPEC>`, and `no target` / `no focus` when `castbar` or `interrupt`
  names a unit that does not exist (the dump would be its one-line bail, so no report is written).
- Without LibKa0s, `core/DebugLogSetup.lua`'s stub streams the report to chat, each line tagged
  `[KCD]`, with no pointer.

Not reports: `/kcd list` (the reserved schema list, kept in chat by the ruling), the `/kcd debug`
and `/kcd spells` sub-verb lists (help), `/kcd debug window|on|off|toggle` (acknowledgments) and
`/kcd profile` (the library's). `/kcd diagnostics` and the perf report write to the console through
their own library helpers. `tests/test_reports.lua` pins the shape per verb.

## The debug topics

Each topic writes to the console as a report (above), whether or not logging is on. None of them `tostring`s or formats a value that may be secret in combat: they print a value's
`type()`, its secret flag, or the shared `<secret>` placeholder (`NS.SafeToString`) instead. See
[midnight-quirks.md](midnight-quirks.md) for why that matters. For a bug report, run the report
instead: it carries the first three topics for both units, and everything around them.

### `/kcd debug spells`

`Cooldowns:DebugDump` (`modules/Cooldowns.lua`). It prints a header,
`Cooldowns: class=<TOKEN> spec=<SPEC> (<specID>)`, then one line per watched spell, sorted by ID:
`[id] name ready= active= cdObj= chargeCdObj= charges=`. Tracked items (KickCD#5) follow the
spells, sorted by key, as `[item:N] name ...`; an item has no charges, so `chargeCdObj=nil`. `cdObj=yes` means a full-cooldown duration
object is held. `chargeCdObj=yes` means a charge is recharging while the spell is still castable.
Remaining time is deliberately left out, because `:GetRemainingDuration()` is secret in combat.

**Use it when** an icon is missing, stuck ready or stuck on cooldown. It shows what the tracker
actually watches for the player's class and spec, as against what the Spells page lists. A spell the
page lists but the dump lacks was filtered at rebuild; the `Cooldowns` rebuild line in the console
says why.

### `/kcd debug castbar [target|focus]`

`Castbar:DebugDump` (`modules/Castbar_Debug.lua`), on `target` unless the slash command names
`focus` (the report runs it for both units). Any other unit word is refused with `unknown unit
'<word>', expected target or focus`, and nothing is dumped. It prints the unit's name, whether it is the player, and whether it
can be attacked. If no cast is tracked, it says so, and flags a record that `Compat.GetCastingInfo`
still returns, since that points to a missed event. With a cast tracked it prints `isChannel`,
`notInterruptible`'s type and secret flag (and how the bar resolved it), the types of `duration`,
`texture`, `spellID` and `name`, the per-state colors the profile holds, and the colors actually
live on the two status bars.

**Use it when** the cast bar shows the wrong color or border, or stays hidden while the target is
visibly casting. Configured and live colors disagreeing means a write did not reach the reskin.

### `/kcd debug interrupt [target|focus]`

`Compat.DebugInterrupt` (`core/Compat.lua`), on `target` unless the slash command names `focus` (the
report runs it for both units). The unit word is parsed and refused exactly as for `castbar`. It
prints every positional return of `UnitCastingInfo` and `UnitChannelInfo` with its `type()` and
secret flag, rendered through `safeRender`, which spells a secret as the shared `NS.SECRET` sentinel (`<secret>`). Then it prints what `NS.State.IsHostileUnitCasting`
decided, the addon-wide visibility mode, and the primary and secondary glow triggers.

**Use it when** the `target_casting_interruptible` visibility mode or an interrupt glow misbehaves,
or when a client patch may have moved or newly secreted a cast-info position. It is the reference
dump for 12.0 secret-value drift.

### `/kcd debug events`

The `events` row in `core/KickCD.lua`. It prints one `rejected event: <NAME>` line per event name
this client refused to register this session, or `no rejected events`. The list is
`NS.State.rejectedEvents`, filled by `NS.RegisterEventList` (`core/CoreSetup.lua`) through
LibKa0s-Core's `SafeRegisterEvent`. A refused name costs only its own row of a registration block
(`events-frames-taint-§1`). The report's `events` section prints the same list.

**Use it when** the `[Init]` line reports rejected events, or when a feature goes quiet after a
client patch that may have retired an event it listens to.

### `/kcd debug probe start|stop|status|clear`

The alias of the top-level `/kcd probe` (KCD-7; `slash-commands-§2` reserves `probe` at the top
level): the `probe` rows of `core/KickCD.lua`'s `COMMANDS` and `DEBUG_COMMANDS`, both answered by `modules/Probe.lua` (the WoW Forever port,
MKF-KC-16). It is not a report: it records client facts into `db.global.probe` inside `KickCDDB`
while started, on a private AceEvent target that no simulated event reaches, and each verb answers one chat
line (`probe: running, 12 entries (cap 500), forever 1.60.1 71037`). A refused start, stop or word is
also one `Debug` line in the log. The kinds it records and the
probes they answer are in [forever-probes.md](forever-probes.md). It stands down with the addon: disabling stops it, and a start while disabled refuses on the disabled line.

**Use it when** a WoW Forever fact the port shipped a safe default for needs its answer from the
live client.

## Where else this is pinned

The command rows are in [slash-dispatch.md](slash-dispatch.md#kcd-debug-subcmd), and the
`diagnostics` row is in its [top-level commands](slash-dispatch.md#top-level-commands). The
chat-output checks for all four topics (sub-header color, the `[KCD]` banner) are described in
[testing.md](testing.md). The suites are `tests/test_diagnostics.lua` (the report's sections,
order, budget, read-only and stood-down behavior), the kit's shared `test_diagnostics_contract.lua`
run against `/kcd`'s own dispatcher, `tests/test_disabled.lua` (both forms while disabled),
`tests/test_debuglog.lua`, `tests/test_debuglogsetup.lua`, `tests/test_castbar_debug.lua`,
`tests/test_compat_debug.lua`, `tests/test_events.lua` and `tests/test_reports.lua` (the report verbs). The in-game checks are DIAG-27 – 33,
DIAG-39 – 40, DIAG-17, DIAG-49, DIAG-52 – 56, COMBAT-11, GRID-14, DEGRADED-9 and DEGRADED-17 of [smoke-tests.md](smoke-tests.md).
