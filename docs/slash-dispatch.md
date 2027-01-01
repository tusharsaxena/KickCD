# Slash dispatch

Three ordered tables in `core/KickCD.lua` drive the entire slash UX:

- `COMMANDS` — top-level subcommands.
- `DEBUG_COMMANDS` — `/kcd debug ...`.
- `SPELLS_COMMANDS` — `/kcd spells ...`.

`/kickcd` and `/kcd` are both registered via `RegisterChatCommand` and dispatch to the same `OnSlashCommand` handler — `/kickcd` is the long-form alias, all help text and docs use the short form.

Each row is `{ name, description, fn }`. The dispatcher:

- Bare `/kcd` (empty or whitespace-only) → runs the `config` row, which opens the settings panel on its landing page (slash-commands-§4). The library-absent stub in `settings/Slash.lua` does the same.
- `/kcd help` → `printHelp` (iterates `COMMANDS`).
- `/kcd <known>` → executes that row's `fn`.
- `/kcd debug` → `runDebug("")` toggles the on-screen debug console window (`DebugLog:Toggle`) **and** prints the verb list for `DEBUG_COMMANDS`.
- `/kcd debug <known> [rest]` → executes that row's `fn` with the rest of the line; `castbar` and `interrupt` read an optional `target` / `focus` unit word from it, and every other row ignores it.
- `/kcd debug <unknown>` → "unknown debug subcommand" + the verb list, through the same `printDebugList` the bare verb uses, but **without** the console toggle.
- `/kcd spells` → `runSpells("")` prints the help index for `SPELLS_COMMANDS` plus the player's resolved class/spec defaults.
- `/kcd spells <known>` → executes that row's `fn`.
- `/kcd <unknown>` → "unknown command" + help.
- `/kcd options` is aliased to `/kcd config` for backward compat.

`/kcd config` (and the `OpenSettings()` API behind `NS:OpenSettings`) lands the user on the **Ka0s KickCD parent page** (logo + slash-command list) with the subcategory tree expanded in the left nav so all four sibling pages (General / Units / Spells / Profiles) are visible. Implementation: `NS:OpenSettings` delegates to `NS.OpenOptionsPanel`, the `settings/OptionsSetup.lua` forwarder onto LibKa0s-Options-1.0's `O.OpenOptionsPanel`. The `Settings.OpenToCategory` call, the category-ID lookup and the defensive tree expansion (`SettingsPanel:GetCategoryList():GetCategoryEntry(main):SetExpanded(true)`, wrapped in `pcall` because those are Blizzard private API) all live there. This addon used to carry a line-for-line second copy of that path against its own private page registry, plus a three-attempt, 0.5s-apart retry for the race between `/kcd config` and the `PLAYER_LOGIN`-deferred `RegisterPanel`; both went with the registry (KCD-A-09) — registration is synchronous in `OnEnable` now, so there is nothing left to race. The combat-lockdown check stays in `OpenSettings` itself (not the `/kcd config` callback) so every entry point — slash, a `/run` script, any future caller — shares the gate, and it short-circuits ahead of the library's own refusal because this one is localized; it prefers `NS.State.inCombat` (the regen-event flag, which leads `InCombatLockdown()` by a frame) and falls back to `InCombatLockdown()` only when `core/State.lua` hasn't loaded yet. On a hit the user gets a one-line `L["Cannot open settings during combat."]` print and nothing downstream runs.

`OnSlashCommand` lowercases only the command name and preserves case in the rest of the input, so schema paths like `units.target.icons.primarySize` survive unchanged through `/kcd set ...`. `runDebug` and `runSpells` split their own subcommand through `NS.Slash.SplitVerb` (`LibKa0s-Slash-1.0`'s `lib.SplitVerb`, Slash minor 19): the verb is lowercased and the remainder keeps its case, so `/kcd spells ADD Wind Shear` adds *Wind Shear*. They look it up through `NS.Slash.FindCommand` (`lib.FindCommand`). Both are read off `NS.Slash` at call time, because `settings/Slash.lua` loads after `core/KickCD.lua`.

## Chat output

Every chat line emitted by the addon flows through `Util.print` — `LibKa0s-Core-1.0`'s secret-safe printer, published at `NS.Util.print` by `core/CoreSetup.lua` — which prepends a single cyan `|cff00ffff[KCD]|r` banner. Call sites pass plain text — they don't include their own prefix. The help printers render every row through `LibKa0s-Slash-1.0`'s one `FormatRow`, so the invocation is yellow (`|cFFFFFF00…|r`), then an em dash, then the description in white (`|cFFFFFFFF…|r`): `printHelp` through `NS.Slash.cli:PrintHelp()`, and `runDebug`'s and `runSpells`'s no-arg branches through `NS.Slash.CommandRows("/kcd debug" | "/kcd spells", …, "  ")`, so the two sub-levels and the top level cannot drift. `tests/test_slash.lua` pins the sub-help bytes and source-scans `core/KickCD.lua` for a second row formatter, verb split or lookup. The schema-error path in `settings/Panel.lua` also routes through `Util.print` so it shares the `[KCD]` banner; only the inner `schema error:` token is colored red.

## The disabled state

**`slash-commands-§7`: *disabled* does not mean hidden, quiet, or skipping a repaint — it means NOT
RUNNING.** A player who unticks *Enable KickCD* has asked for the same outcome they would get by
unticking the addon in Blizzard's own AddOns list, minus the `/reload`.

This addon implemented it as a **draw gate** until it re-vendored LibKa0s v1.42.0: `enabled = false`
hid the grid and the bar, and every registration stayed — so the client went on walking KickCD's
registration list on every `SPELL_UPDATE_COOLDOWN`, building the argument frame, entering Lua, and
running the comparison that decided to leave. It had not stopped watching; it had stopped
**reacting**. From outside, the two look identical, which is how the shape survived several audits
(`anti-patterns` #85).

### Two holds, one latch

The capability to go inert already existed here: `core/PerfSetup.lua`'s suspend/resume arm, built for
a capture's Experiment B. Writing a second teardown beside it for *disable* is the anti-pattern
rather than an implementation detail — two mechanisms that both mean "be inert" drift, and the day
they disagree the addon is half down. So both reasons are **named holds on one latch**,
`LibKa0s-Lifecycle-1.0`, wired in **`core/LifecycleSetup.lua`**:

| Hold | Taken by | Lifetime |
|---|---|---|
| `disabled` | the stored `enabled` path, through `NS.RefreshEnabledHold()` | **persisted**, by being re-taken at load |
| `perf` | `LibKa0s-Perf-1.0`'s suspended arm — the host never spells this one | **session-only** |

The addon is **stood down whenever at least one hold is taken, and stands up only when the last one
is released**. There is no `:StandUp()` to call: releasing a hold is the only route out, which is
what stops a perf run that ends mid-`disable` from resurrecting an addon the player switched off, and
a `/kcd enable` typed mid-capture from un-suspending the run. `NS.Perf.suspended` still answers and
still means the same thing — it is a **view** of the `perf` hold now rather than a boolean beside it,
and assigning to it raises.

`NS.RefreshEnabledHold()` is called from exactly three places, and between them they cover every way
the stored value can change: **the single write seam** (`Store.Set`, which the checkbox,
`/kcd set enabled` and the `enable` / `disable` verbs all land on — the `enabled` row's `onChange` in
`settings/General.lua`, run before the announce, or the seam's `announce` for a written-through
`enabled` on a library-less load), **`core/Database.lua`'s
profile handler** (a switch, copy or reset can flip the path with nothing else touched — which is why
`slash-commands-§7` keeps AceDB's callbacks alive), and the end of **`NS:OnEnable`**, where the stored value is taken
for the first time in the session. That last one runs *before* AceAddon enables the modules, so each
module's `OnEnable` finds `NS.IsDown()` already true and registers nothing.

### What stands down

`standDown` releases, and `standUp` rebuilds **from current state** (never from a snapshot — a
setting changed while the addon was off has to come back as it is now):

- **`core/State.lua`'s combat listener** — `UnregisterAllEvents()` on its AceEvent target. Gone,
  not gated. The stand-up restores only the `PLAYER_REGEN_*` pair and re-seeds the flag from
  `InCombatLockdown()`; `PLAYER_LOGIN` never comes back, because the first hold is taken inside
  `OnEnable`, which is `PLAYER_LOGIN`, so no stand-up can precede it.
- **`Cooldowns`, `IconGrid`, `Castbar`, `UnitLabel`** — each module's `Suspend` drops its game
  events, its **bus subscriptions**, and its private per-unit `UNIT_SPELLCAST_*` cast filter (disarmed, kept for the next arm).
  Each module's `Resume` **is** its start-up path, and `OnEnable` is a two-line front door onto it, so
  the login path and the stand-up path cannot drift.
- **Every timer** — Cooldowns' coalescing throttle (which is why `Util.Throttle` hands back a
  canceller), IconGrid's 0.1s cooldown ticker, the cast bar's hold after a cast ends (up to 3 s, a
  `C_Timer.NewTimer` handle `Castbar:Stop` cancels), and the cast bar's `OnUpdate`, this addon's one
  true 60 Hz handler. Two one-shots outside the modules go too, both on cancelable handles
  because `C_Timer.After` returns none to cancel (KCD-3): the skin notice's 5 s combat retry, armed
  by the library's `O.SkinNoticeArm` (LibKa0s v1.129.0) and put out by its `Cancel`
  (`NS.CancelSkinNotice`, `core/SkinSetup.lua`), and the debug log's debounced `[Set]` lines
  (`NS.Settings.FlushPendingSets`, `settings/SchemaSetup.lua`), which are logged at once rather than
  left armed.
- **`settings/Spells.lua`'s seven subscriptions** (two bus messages, five game events) — the
  editor's refreshers — and **`core/SpellInput.lua`'s two**, the Cooldown Manager cache
  invalidator. The **page** survives; its reaction to game events does not. A page built while the
  addon is already down registers none of the seven: after a combat `/reload` the library parks the
  options build past the disabled hold and replays it at combat's end, so
  `Spells.RegisterPanelEvents` asks `NS.IsDown` first and the up edge's `Spells.StandUp` registers
  them (KCD-11).
- **The WoW Forever probe** (`modules/Probe.lua`) — a running `/kcd probe` stops: its twelve
  events (on its own AceEvent target), its pending post-cast reads and its `db.global.probe` writes go,
  and the record stays. While down, `/kcd probe start` (and its alias `/kcd debug probe start`) refuses on the disabled line (the perf
  line during a capture) and an entry is dropped (KCD-2).
- **Visibility is enforced at the source.** The show ladders' first rung is `NS.IsDown()`, so nothing
  — a combat transition, a target swap, a settings change — can re-show a grid behind the latch's
  back. Frames are not hidden imperatively, because a hidden frame comes back.

**Nothing is held pending for `PLAYER_REGEN_ENABLED`.** `slash-commands-§7` permits a disabled addon to keep exactly
one registration: a secure or attribute teardown that combat lockdown refused. KickCD owns no secure
frame, no attribute driver and no state driver, so it has nothing to hold and keeps nothing — the
disabled registration set is **empty**, and `tests/test_disabled.lua` asserts that by count and by
name. An addon that grows a secure frame must hold its teardown pending rather than extend
`standDown`.

### What survives, because it is setup

The chat command, the dispatcher and `COMMANDS`; the settings-category registration and the panel
body; the AceDB handle, the single write seam and AceDB's three profile callbacks; the launcher's
registration. None of it is a feature, all of it is how the player gets the addon back. What the
**slash surface** does while disabled is [the section below](#the-disabled-state-the-gate-is-the-librarys-the-judgment-is-ours);
what the **launcher click** does is below.

### The launcher while disabled

The button stays on the minimap and the broker row stays in the display — `minimap.hide` is a
per-installation display preference and says nothing about whether the addon is running. Since
Launcher version 4 (`launcher-§2`, standard v2.67.0) **left-click opens the settings panel** in either
state: the panel is setup that `slash-commands-§7` keeps standing, and it is one of the two routes §7
nominates for reaching the panel of an addon that is off. **Right-click opens the options menu**:
*Enabled* stays live and is the way back on; *Locked* drives the preview switch, a feature, so the
library grays it (`Locked (enable the addon first)`) and a click on it calls nothing and writes no
SavedVariables. *Sim mode* and *Open skin selector* gray the same way; *Open settings* stays live.

## The disabled state: the gate is the library's, the judgment is ours

`slash-commands-§7` makes *disabled* **total** — every registration actually unregistered, every
timer canceled, every frame hidden at the source, nothing written from a game event. That half is
[The disabled state](#the-disabled-state) above. This section is
the other half: what the **command surface** does while the addon is off.

**It does not narrow.** Every reserved verb answers normally — `help`, `config`, `version`,
`enable`, `disable`, `debug`, `diagnostics`, `perf` and the whole schema CLI `get` / `set` / `list` / `reset` /
`resetall` — and the bare `/kcd` opens the settings panel exactly as it does when the addon is
running. A player must be able to read and repair settings, and reach the panel, while the addon is
off, which is precisely when they are most likely to need to; and `enable` above all, or the switch
only goes one way. The dispatcher and the settings registration are **setup, not features**: they
come up on load in either state.

> The standard narrowed this surface to `enable` and `help` at v2.56.0 and **reversed it at
> v2.57.0**, the same day. It failed on the first thing anyone tried: `/kcd` on a disabled addon
> answered with a refusal instead of opening the panel — the one surface a player uses to switch it
> back on by hand. The round trip is recorded rather than erased, upstream and here.

**The one refusal is `slash-commands-§2`'s SHOULD**, and this addon takes it: a verb that *drives
the addon's features* answers on **one** tagged line naming `/kcd enable` and does nothing else.

**The gate is no longer this addon's code.** `LibKa0s-Slash-1.0` carries it (minor 14, vendored at v1.42.0):
`settings/Slash.lua` passes `isEnabled` (asked at dispatch time, never cached, so the command after
an `enable` works) and `brandName`, and the dispatcher refuses the host's own feature verbs *after*
the `COMMANDS` lookup. That ordering is a behavior the host-side wrapper this replaced never got
right: a **typo** is not a refusal — nothing was refused, the addon genuinely did not understand —
so a misspelling still gets `unknown command '<verb>'` and the index.

**Which refusal, by hold** (slash-commands-§7; Slash minor 24, LibKa0s v1.129.0). The descriptor also
passes `isPerfHeld`, which asks the latch for the perf harness's hold (`NS.HOLD_PERF`,
`core/LifecycleSetup.lua`). While that hold alone is taken a feature verb answers exactly one line,
`Not available during a performance capture.` (the library's `PERF_HELD_LINE`), never the disabled
line, which names a `/kcd enable` that would change nothing; with `disabled` taken too, the disabled
line wins. The reserved verbs, `perf` above all, keep answering. `tests/test_disabled.lua` (*PERF
HOLD*) pins both cases; smoke SLASH-25.

The **refusal line is the collection's, not this addon's**: one sentence, built by the library from
`lib.DISABLED_LINE_FORMAT`, the brand name and the slash. There is no locale key for it here and a
descriptor `L` override deliberately does not reach it. The launcher prints no refusal of its own
since Launcher version 4 (`launcher-§2`, v2.67.0): its left click opens the panel in either state,
and its options menu grays *Locked* while the addon is off and calls nothing for it, the same answer
the gated `/kcd toggle` gives.

The **live set** is a union, built in `settings/Slash.lua` and never a typed copy:

* the library's thirteen, which are the standard's reserved verbs, `diagnostics` among them since
  Slash minor 16 (LibKa0s v1.60.0). A host MUST NOT refuse any of them, and building from
  `lib.LIVE_VERBS` means a verb arriving in a later LibKa0s tag is live the day it is vendored
  rather than silently refused, which is how `diagnostics` arrived;
* **plus `spells`, which is this addon's own call** (`NS.EXTRA_LIVE_VERBS`, `core/KickCD.lua`). The
  per-spec spell lists are stored **arrays**: an array is addressable as a whole while its members
  deliberately are not, so no schema row covers them and `get` / `set` / `list` / `reset` cannot
  reach them at all. `/kcd spells` is their only CLI route, which makes it the schema CLI for that
  data rather than a feature verb. It configures; it does not drive;
* **plus `profile`, for the same reason.** It is a host verb, not a reserved one, so
  `LibKa0s-Slash-1.0` (minor 17) leaves it off `lib.LIVE_VERBS` and each host decides. Switching to
  a profile whose settings are right is a repair, and a player who turned the addon off because the
  settings were wrong is the one who needs it. The switch re-reads the master switch from the new
  profile (`Database:OnProfileChanged`), so it can bring a disabled addon back up;
* **plus `probe`** (KCD-7). It is reserved (`slash-commands-§2`, Reserved sub-verbs) but not on the
  library's thirteen, so the host decides. `status`, `stop` and `clear` read or repair a record, and
  `start` refuses **itself** while the addon is down (`P.Start`, KCD-2) on the collection's disabled
  line, so a library refusal on top would only make `/kcd probe` answer differently from its alias
  `/kcd debug probe`, which rides the live `debug` verb.

What is left refuses: **`lock`, `unlock`, `toggle`** — the preview switch, since `launcher-§2` puts
unlocking *is* this addon's preview (the launcher menu's *Locked* entry), and with the addon off there is no
grid to unlock — and **`resetposition`**, which re-anchors the grids, fires `CONFIG_CHANGED` so the
live grids move, and then echoes *icon grid positions reset* at a player who can see no grid —
and **`sim`**, which plays simulated casts and cooldowns through the live grids and cast bars that a
disabled addon has stood down (the `LibKa0s-Sim-1.0` host contract H7 makes it a refused feature verb) —
and **`skin`**, which opens the skin picker, a window a disabled addon does not bring up (LibKa0s
v1.82.0's `O.SkinVerb`, ruling D-16).

`isEnabled` reads `NS.MasterEnabled()` (`core/LifecycleSetup.lua`), which is the addon's **one**
reader of `db.profile.enabled` — the same function the stand-down latch takes its hold from, so the
gate and the teardown can never disagree about whether the addon is on. It defaults to true on a
missing profile, because the `enabled` row is **composed** and a load without LibKa0s has no row to
resolve; a gate that silently refused every feature verb on that load would be worse than the
failure it guards against.

Pinned by `tests/test_slash_degraded.lua` and, end to end with the stand-down, by `tests/test_disabled.lua`.

## `/kcd sim` refusals

A `/kcd sim start <scenario>` (and the step panel's Start) that cannot run prints exactly one line
and starts nothing: no world, no rebuild, no panel. The library refuses an unknown scenario and a
second session first; then the host's `refusal` (`NS.SimHost.Refusal`, `modules/Sim.lua`), run
inside `NS.SimSeam:Live` so every read answers the real client, checks these in order and prints
the first that holds. The guard is the word its `Sim` debug line names.

| # | Condition | Line | Guard |
|---|---|---|---|
| 1 | The addon is stood down (`NS.IsDown()`) | The library's disabled line, `NS.Slash.cli:DisabledLine()`; while a perf capture holds the latch, the perf line below instead | `stood down` / `perf capture` |
| 2 | A perf capture is running (`NS.Perf.on`) | `A performance capture is running: finish it first (/kcd perf finish).` | `perf capture` |
| 3 | The grids are unlocked (`locked = false`): unlocking is KickCD's preview | `Lock the grids first (/kcd lock): unlocking is KickCD's preview.` | `unlocked` |
| 4 | In combat (`NS.State.inCombat`, or `InCombatLockdown()`) | `A simulation cannot start in combat.` | `combat` |
| 5 | In an instance (`IsInInstance()`) | `A simulation cannot start in an instance.` | `instance` |
| 6 | In a group (`IsInGroup()`) | `A simulation cannot start in a group.` | `group` |
| 7 | Neither the Target nor the Focus grid is enabled | `Enable the Target or the Focus grid first: the simulation plays on them.` | `no unit` |
| 8 | The current spec's list has no enabled spell the player can use | `Your current spec tracks no spell you can use: add one with /kcd spells add, then start again.` | `no spell` |
| 9 | The scenario is `item` and the list has no enabled item row (`Host.ResolveItem()`; test and sim re-look 2026-12-14, TS-3) | `Your list tracks no item: add one with /kcd spells add item:5512 (a Healthstone), then start again.` | `no item` |
| 10 | The client cannot build a duration object (`NS.SimWorld.CanBuild()`) | `This client cannot build simulated cooldowns, so the simulator cannot run.` | `no durations` |

The library's own backstop, the stand-down, runs after these. Pinned by `tests/test_sim_session.lua`,
each condition alone and the scenario-free nine peeled off in order; row 9, the one per-scenario
prerequisite, has its own cases.

Row 3 is the refusal preview-mode (*The in-game simulator*, the test-mode refusal, standard v2.129.0)
lets an unlock-is-preview host keep. The standard lets a session start and run while the display is
unlocked, but only where the unlocked view gives way to the engine's data. KickCD's does not:
`Castbar:Stop` puts the placeholder bar back whenever the grids are unlocked (`modules/Castbar.lua`),
so between two simulated casts the placeholder would return mid-session. KickCD therefore refuses
while unlocked, and the `unlocked` stop below is the other half of that choice. Unlocking during a
session either refuses (the CLI) or stops it (the *Lock frame* checkbox), so the placeholder and a
session never draw together.

## While a simulation runs: what stops it, what refuses

A session stops by itself when the real world interferes (KickCD#38, KC-06), printing the stop line
for its reason:

| Reason | What happens | Raised by | Line |
|---|---|---|---|
| `combat` | A REAL `PLAYER_REGEN_DISABLED` | the watch target `NS.SimHost.watch` (`modules/Sim.lua`) | `Simulation stopped: you entered combat.` |
| `world` | A REAL `PLAYER_ENTERING_WORLD` (a loading screen) | the watch target | `Simulation stopped: a loading screen.` |
| `group` | A REAL `GROUP_ROSTER_UPDATE` while `IsInGroup()` (read live) | the watch target | `Simulation stopped: you joined a group.` |
| `profile` | A profile switch, copy or reset | `Database:OnProfileChanged` (`core/Database.lua`), first line | `Simulation stopped: the profile changed.` |
| `unlocked` | A General edit that leaves `locked = false` (the *Lock frame* checkbox) | `IconGrid:OnConfigChanged` (`modules/IconGrid.lua`) | `Simulation stopped: the grids were unlocked.` |
| `standDown` | `disable`, or a perf capture taking the latch | `standDown()` (`core/LifecycleSetup.lua`), its **first** step | `Simulation stopped: the addon stood down.` |

The watch is its own AceEvent target, registered in the session's prepare and released in its stop,
so it holds nothing while idle. It registers through `NS.SafeRegisterEvent` directly, never
`NS.RegisterEventList`, so it is not a deliver route: an event the simulation fires through
`NS.Sim:Fire` never reaches it. A `combat` stop delivers no cleanup `PLAYER_REGEN_ENABLED`, so the
real combat flag stays set. A real target change or cast start is not watched: the seam answers
every read its handlers make from the simulated world, so it is absorbed.

The destructive CLI verbs refuse instead, with `End the simulation first (/kcd sim stop).` and a
`[Set]` debug line naming the guard `simulation running`: `unlock`, `toggle` and the launcher's
*Locked* entry (all through `setLocked`, when the write would unlock) and `resetall`. The three
spell-list resets refuse with the same line, under a `[Spells]` debug line: `/kcd spells reset`,
`/kcd spells resetall` and the Spells page's **Defaults** popup, checked at its **Yes** (test and sim
re-look 2026-12-09, TS-1). `lock` still runs. Pinned by `tests/test_sim_interference.lua`.

The settings panel's **Reset all settings** is the one destructive route that does not refuse: it
stops the session and then resets, as options-ui-§15 asks of the *Sim mode* row
(`tests/test_sim_checkbox.lua`, SIM-17). `/kcd resetall` refuses, which is the host contract H5
reading for a typed verb.

## Degraded verbs: a load without LibKa0s

`/kcd` is registered unconditionally, so a load whose `libs/LibKa0s/` is missing still answers it,
through the degradation stub at the top of `settings/Slash.lua`. Its shape is the one
`slash-commands-§1` (standard v2.65.0, WS-02) and `LibKa0s-Slash-1.0`'s version-15 document ("The
degradation stub") prescribe:

* **Minimal dispatch, with the same gate.** Bare `/kcd` runs `config`; a known verb runs its row; an
  unknown one gets `unknown command '<verb>'` and a plain help list. While the addon is disabled, a
  verb on `NS.FEATURE_VERBS` (`lock`, `unlock`, `toggle`, `resetposition`, `sim`, `skin`, listed in
  `core/KickCD.lua`) is refused with `DisabledLine`. That is the same six the live gate refuses:
  the stub cannot read `lib.LIVE_VERBS`, and re-typing the reserved verbs would be a second library
  copy, so it names the host's own feature verbs instead. `tests/test_slash_degraded.lua` pins the list
  against the live union (`COMMANDS` minus the live set).
* **One library string, verbatim and pinned.** The stub carries `DISABLED_LINE_FORMAT`'s bytes as a
  local, exposed as `NS.Slash.cli.__disabledLineFormat` (the `__` prefix keeps it outside the
  surface-parity gate), and `tests/test_slash_degraded.lua` pins it with `Kit.assertLibraryConstant`. The
  degraded `DisabledLine` is therefore the live line, brand and `/kcd enable` included. It is the
  only library string the stub carries.
* **No formatter, parser or key/value copy.** Help rows render plainly as `/kcd <verb>  <desc>`: two
  spaces, no color escapes and no em-dash separator.
* **The sub-command vocabulary, at its minimum.** The stub defines `SplitVerb` (verb lowercased,
  remainder verbatim), a guarded `FindCommand` and a `CommandRows` that returns the same plain
  `/kcd <verb>  <desc>` rows, and `settings/Slash.lua` publishes all three on `NS.Slash` on both paths.
  Degraded `/kcd debug` and `/kcd spells` therefore print plain sub-lists, like degraded `/kcd help`.
  The stub's `LandingRows` / `HelpRows` and its verb lookup are built on the same three.
* **Composed-row verbs take route (a).** `enable` / `disable` still dispatch into `/kcd set
  enabled <bool>`. The stub's `CliSet` accepts a path on `NS.Settings.WRITE_THROUGH` (`enabled`,
  `locked`) with a bool literal (`true` / `false` / `on` / `off`), writes it through the Schema stub's
  `Store.Set`, and echoes `<path> = <bool>`. The Schema announce takes the disabled hold on an
  `enabled` write, so `disable` stands the addon down and `enable` brings it back. `lock` / `unlock`
  / `toggle` write `locked` through `Store.Set` in `setLocked` and confirm as usual.
* **Everything else prints the library-absent line.** `list`, `get`, `reset`, `resetall`, and `set`
  for any other path or value, print the one sentence `slash-commands-§1` fixes, through the locale:
  `/kcd list is unavailable: the LibKa0s library did not load.` Nothing is written and nothing
  raises. The stub also carries `CliProfile` and `ProfileSwitch`, because `LibKa0s-Slash-1.0`
  minor 17 put both on the live instance; each prints the same line for `/kcd profile` and
  switches nothing, since with no library there is no store adapter to trust.

Pinned on a real library-less load (`T.load(..., { libFiles = {} })`) by `tests/test_slash.lua`, `tests/test_slash_degraded.lua`,
`tests/test_disabled.lua` and `tests/test_options_panel_degraded.lua`.

## Top-level commands

| Command | Purpose | Notes |
|---|---|---|
| `help` | Print the help index. | Iterates `COMMANDS`. |
| `version` | Print the addon version. | `v<X.Y.Z>` from `C_AddOns.GetAddOnMetadata` with the `NS.VERSION` stamp as fallback (slash-commands-§3). |
| `config` | Open the settings panel. | Combat-gated; lands on the parent page with the subcategory tree expanded in the left nav. |
| `skin` | Choose a skin: open the skin picker. | **Reserved** (`slash-commands-§2`, LibKa0s v1.82.0, ruling D-16): `NS.RunSkinVerb` (`core/SkinSetup.lua`) hands `O.SkinVerb` this addon's picker spec (`NS.SkinPickerSpec()`), so it shows the picker a new profile shows whatever `skin.pickerSeen` says; a close marks the profile seen. The help text is the library's `SKIN_PICKER_STRINGS.VERB_HELP`. In combat the library prints its gray refusal on every call. A **feature verb**: refused while the addon is disabled, and on `NS.FEATURE_VERBS`. Without LibKa0s the Options stub answers `nil, "absent"` and the verb prints the library-absent line. Pinned by `tests/test_skin_fonts.lua`. |
| `enable` / `disable` | Turn the addon on / off. | **Reserved aliases** (`slash-commands-§2`), never a second switch. Both dispatch into `setSetting(NS, "enabled <bool>")` — which IS `/kcd set` — so they write the Master-controls `Enable KickCD` row's own stored path through the same single write seam the checkbox writes through (`options-ui-§1`), run the same `onChange`, and get `slash-commands-§5`'s `set` confirmation line for free. They hold **no state of their own**: no second key, no session flag, no `NS.enabled`. `/kcd` and every verb on the live set keep working while the addon is **disabled** — `RegisterChatCommand` is unconditional in `OnInitialize` and nothing tears down `COMMANDS` or the dispatcher, so the pair is never one-way. Pinned by `tests/test_launcher.lua` and `tests/test_slash_degraded.lua`. |
| `lock` / `unlock` / `toggle` | Set / clear / flip `db.profile.locked`. | **Refuses while the addon is disabled** (see above). **`unlock`, and a `toggle` that would unlock, refuse while a simulation runs** (`End the simulation first (/kcd sim stop).`; unlocking is KickCD's preview, [While a simulation runs](#while-a-simulation-runs-what-stops-it-what-refuses)); `lock` still runs. Writes through the schema seam, `NS.Settings.Store.Set("locked", ...)`, then `Helpers.RefreshScalars` when a panel exists — the same two steps `Helpers.SetAndRefresh` takes for the General → "Lock frame" checkbox — so the checkbox repaints and any onChange wired onto the schema row fires. A LibKa0s-less load composes no `locked` row, and `locked` is on the seam's `writeThrough` list (`settings/SchemaSetup.lua`, `options-ui-§1` route (a)), so the degraded stub still stores it ([Degraded verbs](#degraded-verbs-a-load-without-libka0s)). Only when there is no `Store` at all does it print "Settings layer not ready yet" and write nothing; there is no direct-write fallback. `toggle` is published as **`NS.ToggleLock`**, because the launcher menu's *Locked* entry is its second caller — `launcher-§2` drives the addon's EXISTING preview switch through the same handler rather than holding a copy of it. `enable` / `disable` likewise run **`NS.SetMasterEnabled`**, the menu's *Enabled* entry. |
| `list` | Dump every schema-driven setting grouped by panel, with current values. | Schema-driven. |
| `get <path>` | Print one setting's current value. | Schema-driven; the descriptor's `findRow` and `get` are the schema seam's `Store.FindRow` and `Store.Get`. |
| `set <path> <value>` | Type-aware write to one setting. | Schema-driven; clamps numbers, validates dropdown values, parses `r g b [a]` for colors, then writes through `Helpers.SetAndRefresh` (`Store.Set`). A path no schema row declares is refused and never stored (`Setting not found: <path>`), and a refusal the seam answers with `false, err, why` is printed instead of an echo (LibKa0s-Slash-1.0 minor 15). On invalid string values, surfaces the option list — and if the schema row carries `valueGate`, also reports the gating sibling and its current value (e.g. `units.target.castbar.growDirection` reporting that the option list depends on `units.target.castbar.orientation = VERTICAL`). |
| `reset <path>` | Reset **one setting** to its default. | `LibKa0s-Slash-1.0`'s `CliReset`, through the schema seam's `Store.ApplyDefault` (outside any bulk bracket, so `/kcd reset global.minimap.shown` still resets the one row every sweep leaves alone). **Breaking change:** this used to take a page (`general`/`icons`/`castbar`/`label`/`spells`). A page is a property of a settings panel, not of the data, so page-scoped reset now lives only on each panel's **Defaults** button, and the every-spec spell rebuild moved to `/kcd spells resetall`. Each retired page name is answered with a line naming its replacement rather than a bare "Setting not found". |
| `resetall` | Reset the **active profile** to the shipped defaults — panels, anchors, `link` flags and every spec's spell list, all of which live in the profile (`options-ui-§12`). | Calls `Helpers.ResetAll`, the same helper behind the General → "Reset all settings" popup, which is now one `db:ResetProfile()`. No CLI confirmation. **Refuses while a simulation runs** (`End the simulation first (/kcd sim stop).`), writing nothing ([While a simulation runs](#while-a-simulation-runs-what-stops-it-what-refuses)). |
| `profile [name]` | List the stored profiles, or switch to an existing one. | `LibKa0s-Slash-1.0`'s `CliProfile` (minor 17), through the descriptor's `profiles = function() return NS.db end`. Bare lists every stored profile, sorted case-insensitively, the current one marked `(current)`, then a `/kcd profile <name>` hint. With a name it strips one pair of surrounding quotes and keeps case and inner spaces, so `/kcd profile "My Raid"` works. An exact match switches (`Switched to profile '<name>'.`); the current profile answers `Already on profile '<name>'.`; an unknown name is refused (`No profile named '<name>'.`, a did-you-mean when exactly one stored name matches case-insensitively, then the list) and is **never created**; a switch in combat is refused. **Live while disabled** (see above). The switch fires AceDB's `OnProfileChanged`, so `Database:OnProfileChanged` logs the one `[Profile] switched to '<name>'` line and rebuilds, as for a switch on the Profiles page. With LibKa0s absent it prints the library-absent line and switches nothing. Pinned by `tests/test_slash_profile.lua`. |
| `resetposition` | Restore the icon grids to their default screen positions. | **Refuses while the addon is disabled** (see above). Calls `Helpers.ResetIconPosition`. |
| `spells <subcmd>` | Per-class+spec spell-list editor (CLI parity for the Spells panel). | See subtable below. |
| `debug <subcmd>` | Diagnostic subcommands. | See subtable below. |
| `diagnostics` | Write the diagnostic report into the debug console. | **Reserved** (`slash-commands-§2`) and live while disabled (`LibKa0s-Slash-1.0` minor 16). Calls `NS.DebugLog:RunDiagnostics()`; the library writes the markers, the identity header and the cap, and `modules/Diagnostics.lua` supplies the sections (`debug-logging-§14`). A run turns debug logging on for the session first when it is off. `/kcd debug diagnostics` is the same report, tested before every other `debug` word. No other name runs it. |
| `perf [args]` | Guided A/B performance capture. | `LibKa0s-Perf-1.0`'s (`core/PerfSetup.lua`), driven from a clickable step panel; records persist in the `KickCDPerfDB` saved variable. `perf` is a **reserved verb across the collection** (slash-commands-§2) and must be registered by the addon, never the library: `NS.Perf.OnCommand(rest)` returns lines and `core/KickCD.lua` prints them through the tagged printer. |
| `sim [args]` | Run a simulation of interrupts and cooldowns. | The simulator's **one** row (`LibKa0s-Sim-1.0`'s host contract H7, KickCD#38): `NS.Sim:RunVerb(rest)`, read at call time, and the library's verbs parse the rest. A **feature verb**: refused while the addon is disabled (see above), and on `NS.FEATURE_VERBS` so the degraded stub refuses it too. No key binding (the major's own ruling). The launcher's *Sim mode* entry (Launcher minor 7) and the General page's Master controls *Sim mode* box (compose minor 19, R6-SIM) are its two other doors: both take the one pair `NS.IsSimMode` / `NS.ToggleSim` (`core/SimSetup.lua`), which read *on* while the sim step panel is shown or a sim runs (R7-SIM): from off the toggle is the bare verb, which opens the panel, and from on it runs `stop` if a sim runs and hides the panel. `modules/Sim.lua` builds the live `NS.Sim`, and its host refuses a start for the reasons in [`/kcd sim` refusals](#kcd-sim-refusals); with `LibKa0s-Sim-1.0` absent, `NS.Sim` stays `core/SimSetup.lua`'s reference stub, which prints `The simulator needs LibKa0s-Sim-1.0.` Pinned by `tests/test_sim_seam.lua` and `tests/test_slash_degraded.lua`. |
| `probe [start\|stop\|status\|clear]` | Record client facts for the WoW Forever port. | **Reserved** (`slash-commands-§2`, Reserved sub-verbs, KCD-7) and live while disabled (see above): `NS.Probe.OnVerb(rest)` (`modules/Probe.lua`, MKF-KC-16). `/kcd debug probe` is its alias, the same handler and the same line; the [debug subtable](#kcd-debug-subcmd) has what each word does. Pinned by `tests/test_probe.lua` and `tests/test_disabled.lua`. |

`list`, `get`, and `set` gain new entries automatically as schema rows are added — see [settings-panel.md](settings-panel.md). Adding a regular command is a one-row append; help text is generated from the same rows that drive dispatch.

## `/kcd spells <subcmd>`

Edits the per-class+spec spell list at `db.profile.spells[CLASS][specID]`. CLASS is the upper-case class file token (`WARRIOR`, `DEATHKNIGHT`, …); the stored spec key is Blizzard's **numeric** specialization ID (see `Const.SPEC` in `core/Constants.lua`), matching the keys in `defaults/Spells.lua`.

At the command line SPEC is still typed as a name: `Util.ResolveSpecID` accepts the English token (`ELEMENTAL`), the spec name in the client's own language (`Élémentaire`), or the raw ID, resolving against the given class so names shared by several classes (`FROST`, `HOLY`, `PROTECTION`, `RESTORATION`) are unambiguous. Output always echoes the English token so a pasted bug report reads identically in every locale. Every subcommand accepts an optional trailing `[CLASS SPEC]`; when omitted, both default to the player's current class+spec.

| Subcommand | Purpose |
|---|---|
| `list [CLASS SPEC]` | Write the watched list with index, spell ID (an item row's `item:N` key, KickCD#5), name, category, and disabled flag to the debug console, as a report under a `/kcd spells list` header with one chat pointer (`debug-logging-§15`). An unresolved class/spec is refused in chat, and an empty list is the one chat line `no spells tracked for <CLASS>/<SPEC>`; neither writes to the console. |
| `add <id\|name\|item:id> [CLASS SPEC]` | Append a spell. Re-enables an existing entry rather than duplicating. Accepts spell name as well as ID. `item:<id>` or a whole item link appends the player's own item instead (KickCD#5); an id the game does not have is refused. |
| `remove <id\|item:id> [CLASS SPEC]` | Drop a spell, or with `item:<id>` an item, from the list. `enable`, `disable` and `category` take `item:<id>` the same way. |
| `enable <id> [CLASS SPEC]` / `disable <id> [CLASS SPEC]` | Flip the entry's `enabled` flag. This reuse of the reserved pair is allowed; see [below](#spells-enable-and-disable-are-not-the-reserved-verbs). |
| `category <id> <cat> [CLASS SPEC]` | Re-categorize an entry. Allowed: `interrupt`, `stun`, `knockback`, `incapacitate`, `silence`, `root`, `fear`, `displace`, `racial`, `other`. |
| `reset [CLASS SPEC]` | Rebuild one `(CLASS, SPEC)` list from `NS.DefaultSpells`, plus the player's racial cast-stopper when it is their own class, through `Database:ResetSpellList`, the same verb the Spells panel's Defaults popup calls. Intentionally narrower than `/kcd spells resetall` (which wipes every spec via `Database:ResetAllSpells`). Both refuse while a simulation runs ([While a simulation runs](#while-a-simulation-runs-what-stops-it-what-refuses)). |
| `resetall` | Rebuild **every** spec's list from the defaults through `Database:ResetAllSpells`, and answer `spells reset to defaults`. The home of what `/kcd reset spells` used to do; `reset` now takes a schema path. |

Every mutating subcommand fires `Ka0s_KickCD_ConfigChanged { section = "spells" }`. The Spells panel subscribes to that message in `ensurePanel` and re-renders rows when it arrives, so the open editor stays in sync after a CLI write — no direct cross-module call from the slash dispatch into the panel module.

### `spells enable` and `disable` are not the reserved verbs

`/kcd spells enable|disable` stays as it is. `slash-commands-§2` reserves `enable` and `disable` for the addon-wide switch, and the standard (v2.65.0, WS-06) rules that the reservation binds the **top level** only: under a feature noun's sub-tree the pair **MAY** toggle that noun's own items, because the first token already says which switch is meant. The standard names `/kcd spells enable <spellID>` as its worked case. The limit is the one the rule states: `enable` / `disable` taking a feature name as their first argument (`/kcd enable spells`) would be a top-level reuse and is forbidden, and KickCD has none. This closes audit finding KICKCD-A-27 by rule, with no rename.

## `/kcd debug <subcmd>`

| Subcommand | Purpose |
|---|---|
| `diagnostics` | Write the diagnostic report into the debug console, exactly as `/kcd diagnostics` does. `runDebug` tests this word first, before every other word and before the bare toggle, and it heads `DEBUG_COMMANDS`. No other word runs the report: `debug diag` is an ordinary unknown word. What the report holds is in [debug.md](debug.md#kcd-diagnostics-the-report-debug-logging-14). |
| `window` | Toggle the on-screen debug console window — the DIALOG-strata "KickCD — Debug" panel (`LibKa0s-DebugLog-1.0`, wired in `core/DebugLogSetup.lua`) with a ScrollingMessageFrame, a title-bar trio of `copy` / `clear` / `close` marks from the shared LibKa0s icon set, a header Debug:ON/OFF toggle, and the JetBrains Mono face that ships in the vendored LibKa0s payload. This is where continuous `NS.Debug(tag, fmt, ...)` output lands (gated on `NS.State.debug`), not the chat frame. |
| `on` / `off` / `toggle` | Set / clear / flip the session-only debug flag `NS.State.debug` via the single write seam `DebugLog:SetEnabled(on)`. Default off; never persisted to SavedVariables; resets each `/reload`. |
| `spells` | Dump the watched cooldown list (`Cooldowns:DebugDump`), written to the debug console as a report with one chat pointer (`debug-logging-§15`; the report's `cooldowns` section runs the same dump). Prints `ready / active / cdObj / chargeCdObj / charges` per spell. Charges are `safeStr`-ed because they're secret-tainted in combat for charged spells; remaining time is deliberately not printed (`:GetRemainingDuration()` is secret in combat). |
| `castbar` | Write (to the debug console, as a report with one chat pointer) one unit's current cast state plus configured/live per-state colors and `notInterruptible`'s type/secret flag (`Castbar:DebugDump(unit)`). `/kcd debug castbar [target|focus]`: the unit defaults to `target`, and any other word is refused (`unknown unit '<word>', expected target or focus`) in chat with no dump and nothing in the console. With no such unit the verb answers `no target` (or `no focus`) in chat and writes no report: the dump would only be its one-line bail. Uses `type()` and `issecretvalue()` rather than `tostring` so a secret-tainted record doesn't error the dump. |
| `interrupt` | `/kcd debug interrupt [target|focus]`, unit parsed, and a missing unit answered in chat, as for `castbar`. Dump (to the debug console, as a report with one chat pointer) `UnitCastingInfo` / `UnitChannelInfo` positions with their `type` and `issecretvalue()` flag, plus what `NS.State.IsHostileUnitCasting` and the addon-wide visibility/glow logic decided. The reference for diagnosing 12.0 secret-value handling drift (added during the visibility-mode rework). |
| `probe` | The alias of the top-level `/kcd probe` (KCD-7), the same handler. `start`, `stop`, `status` (also the bare word) or `clear`: the WoW Forever port's probe (`modules/Probe.lua`, MKF-KC-16). While started it records client facts into `db.global.probe`, capped at 500 entries, session-only, never during a simulation and never while the addon stands down (the start refuses on the disabled line, or the perf line during a capture, and the stand-down stops a running probe); each verb answers one chat line, and any other word prints the usage line. What it records is in [forever-probes.md](forever-probes.md). |
| `events` | List every event name this client refused to register this session, one `rejected event: <NAME>` line each, to the debug console as a report with one chat pointer; an empty list is the one chat line `no rejected events`. The list is `NS.State.rejectedEvents` (session-only), filled by `NS.RegisterEventList` (`core/CoreSetup.lua`) through LibKa0s-Core's `SafeRegisterEvent`, so one retired name costs only its own row of a registration block (events-frames-taint-§1). A non-empty list also adds `, N rejected event(s)` to the debug console's `[Init]` line. |
