# Debug coverage 2026-12-31, third pass: inventory

- **Addon:** Ka0s KickCD 2.2.0, branch `feat/2026-12-30-pre-release`
- **Standard:** v2.154.0
- **Evaluated:** f7ae000faab4e524b5a7e2f3f46c3bd9da489fa7
- **Standard's source:** the sibling checkout `../WowAddonStandards`, clean, at `e0d5927`, equal to its `origin/master`.
  `debug-logging` reads as it did at v2.153.1.
- **Clients:** `retail+forever` (`scripts/roster_clients.py`), one codebase.
- **Vendored LibKa0s:** v1.152.0 (the root `CLAUDE.md` provenance line).
- **Follows:** `docs/debug-coverage/2026-12-31-2/`. Since then its four rows are built (`f7ae000f`), and the Ready glow
  tooltips name their trigger, which touches no flow and no line.
- **Left out:** `libs/`, `tests/`, `tools/`, `docs/`.

## Flows

Main means a class debug-logging-§8 names. The coverage of each is in `02_COVERAGE.md`.

| # | Flow | Where | Main? |
|---|---|---|---|
| F1 | Login: schema migration and the first spell lists | `core/Database.lua:867`, `core/Database_Migrations.lua:86`, `core/Database.lua:296` | main |
| F2 | Which spells are watched, and which are skipped | `modules/Cooldowns.lua:449` | main |
| F3 | A watched spell goes on cooldown, comes back or disappears | `modules/Cooldowns.lua:585` | main |
| F4 | Which icons a unit's grid lists | `modules/IconGrid.lua:319` | main |
| F5 | A grid is shown or hidden | `modules/IconGrid_Visibility.lua:191` | main |
| F6 | Whether the current cast can be interrupted (glow and fade mask) | `modules/IconGrid_Visibility.lua:298` | main |
| F7 | A cast or channel starts: the cast bar shows it, or does not | `modules/Castbar_Events.lua:95`, `modules/Castbar_Events.lua:103`, `modules/Castbar.lua:689` | main |
| F8 | A setting changes; a profile is reset, copied or switched | `settings/SchemaSetup.lua:79`, `core/Database.lua:774` | main |
| F9 | A spell list is edited, or the edit is refused | `core/Database.lua`, `core/SpellInput.lua`, `settings/Spells.lua` | main |
| F10 | The addon, a unit's grid or a cast bar is turned off and on | `core/LifecycleSetup.lua:183`, `modules/IconGrid.lua:721`, `modules/Castbar.lua:891` | main |
| F11 | The settings panel opens, or is refused | `core/KickCD.lua` | main |
| F12 | Combat starts and ends | `core/State.lua` | main |
| F13 | A loading screen ends: spells, grids, bars and labels are refreshed | `modules/Cooldowns.lua:745` | minor |
| F14 | Icons past the grid's rows and columns are dropped | `modules/IconGrid.lua:520` | minor |
| F15 | The first-run skin picker waits for combat to end | `core/SkinSetup.lua:508`, `core/SkinSetup.lua:502` | minor |
| F16 | An event name the client rejects; a simulated handler that raises | `core/CoreSetup.lua`, `core/Events.lua:50` | minor |
| F17 | An optional library is absent | `core/DebugLogSetup.lua` | minor |
| F18 | Slash refusals | `core/KickCD.lua`, `settings/Slash.lua` | minor |
| F19 | Sim mode, with the `friend` scenario, the unusable kick and the empowered cast | `modules/Sim.lua`, `modules/SimDrivers.lua`, `core/SimSetup.lua` | minor |
| F20 | The unlocked preview | `modules/IconGrid_Visibility.lua:191` | minor |
| F21 | Unit labels, target and focus swaps, the 0.1 s repaint, the hold after a cast | `docs/debug.md`, *Not traced on purpose* | ruled out |
| F22 | The probe verb starts, stops or is refused | `modules/Probe.lua:530` | minor |

## Lines

| Tag | Written by | Fires |
|---|---|---|
| `Init` | `core/DebugLogSetup.lua`, `core/Database_Migrations.lua` | on switching logging on; a conversion on a profile event |
| `Migrate` | `core/Database_Migrations.lua:86` (held at login), the `migrateDebug` call sites | one line per login that changed something; on a profile event, one per step or moved key |
| `Cooldowns` | `modules/Cooldowns.lua` | a changed rebuild; one summary per poll with a material change |
| `IconGrid` | `modules/IconGrid.lua`, `modules/IconGrid_Visibility.lua:191` | a changed list; a changed number of dropped icons; a unit edge; a changed visibility or reason |
| `Cast` | `modules/IconGrid_Visibility.lua:298` | a changed gate label the visibility line has not just said |
| `Castbar` | `modules/Castbar.lua:689` | a changed cast outcome, shown or not and why; a unit edge |
| `State` | `modules/Cooldowns.lua:749`, `core/SkinSetup.lua:508` | one per loading screen; the skin picker held, then shown or not |
| `Set`, `Profile` | `settings/SchemaSetup.lua`, `core/Database.lua`, `settings/Slash.lua` | one per settled value or bulk act |
| `Spells` | `core/Database.lua`, `core/SpellInput.lua`, `settings/Spells.lua`, `core/KickCD.lua` | one per edit or refusal |
| `Combat` | `core/State.lua` | one per edge |
| `Open` | `core/KickCD.lua` | one per open or refusal |
| `Events` | `core/CoreSetup.lua`, `core/Events.lua` | a rejected name; a raise during a simulation |
| `Sim` | `modules/Sim.lua`, `core/SimSetup.lua` | one per simulated event and step |
| `Debug` | `core/KickCD.lua`, `modules/Probe.lua`; LibKa0s for its own | one per refused `/kcd debug` or `/kcd probe` word |
| `Lifecycle`, `Cmd`, `Launcher`, `Cfg` | LibKa0s, through the host's `debug` sinks | the library's own edges and refusals |

Every LibKa0s descriptor that takes a `debug` sink is handed one.

## Diagnostics sections

`modules/Diagnostics.lua`, in report order: `state`, `settings`, `units`, `spells`, `cooldowns`, `cmcache` (Retail
only), `icongrid`, `castbar`, `interrupt`, `unitlabel`, `events`, `perf`, `sim`, `timing`. Fourteen on Retail and
thirteen on WoW Forever.
