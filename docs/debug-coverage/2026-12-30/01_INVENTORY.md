# Debug coverage 2026-12-30: inventory

- **Addon:** Ka0s KickCD 2.2.0, branch `feat/2026-12-30-pre-release`
- **Standard:** v2.153.1
- **Evaluated:** a162799ca2c82351fc38bb8ff2676570ea453fec
- **Standard's source:** the sibling checkout `../WowAddonStandards`, clean, at `2a41941`, equal to `origin/master`.
- **Clients:** `retail+forever` (`scripts/roster_clients.py`), one codebase.
- **Vendored LibKa0s:** v1.150.0 (the root `CLAUDE.md` provenance line).
- **Follows:** nothing. This is the first `docs/debug-coverage/` bundle.
- **Left out:** `libs/`, `tests/`, `tools/`, `docs/`.

## Flows

Main means a class debug-logging-§8 names. The coverage of each is in `02_COVERAGE.md`.

| # | Flow | Where | Main? |
|---|---|---|---|
| F1 | Login: schema migration and the first spell lists | `core/Database_Migrations.lua:653`, `core/Database.lua:294`, `:341` | main |
| F2 | Which spells are watched, and which are skipped | `modules/Cooldowns.lua:442`, `:458` | main |
| F3 | A watched spell goes on cooldown, comes back or disappears | `modules/Cooldowns.lua:570` | main |
| F4 | Which icons a unit's grid lists | `modules/IconGrid.lua:310` | main |
| F5 | A grid is shown or hidden | `modules/IconGrid_Visibility.lua:136` | main |
| F6 | Whether the current cast can be interrupted (glow and fade mask) | `modules/IconGrid_Visibility.lua:258` | main |
| F7 | A cast or channel starts: the cast bar shows it, or does not | `modules/Castbar_Events.lua:91`, `:99`, `modules/Castbar.lua:687` | main |
| F8 | A setting changes; a profile is reset, copied or switched | `settings/SchemaSetup.lua:76`, `core/Database.lua:749` | main |
| F9 | A spell list is edited, or the edit is refused | `core/Database.lua:489`, `core/SpellInput.lua:319`, `settings/Spells.lua:411` | main |
| F10 | The addon, a unit's grid or a cast bar is turned off and on | `core/LifecycleSetup.lua:184`, `modules/IconGrid.lua:694`, `modules/Castbar.lua:876` | main |
| F11 | The settings panel opens, or is refused | `core/KickCD.lua:1107` | main |
| F12 | Combat starts and ends | `core/State.lua:172` | main |
| F13 | A loading screen ends: spells, grids, bars and labels are refreshed | `modules/Cooldowns.lua:738`, `modules/IconGrid.lua:1045`, `modules/Castbar_Events.lua:81`, `modules/UnitLabel.lua:286` | minor |
| F14 | Icons past the grid's rows and columns are dropped | `modules/IconGrid.lua:496` | minor |
| F15 | The first-run skin picker waits for combat to end | `core/SkinSetup.lua:477` | minor |
| F16 | An event name the client rejects; a simulated handler that raises | `core/CoreSetup.lua:94`, `core/Events.lua:49` | minor |
| F17 | An optional library is absent | `core/DebugLogSetup.lua:310` | minor |
| F18 | Slash refusals | `core/KickCD.lua:179`, `settings/Slash.lua:246`, `:516` | minor |
| F19 | Sim mode | `modules/Sim.lua:256`, `core/SimSetup.lua:50` | minor |
| F20 | The unlocked preview | `modules/IconGrid_Visibility.lua:136` | minor |
| F21 | Unit labels, target and focus swaps, the 0.1 s repaint, the hold after a cast | `modules/UnitLabel.lua:303`, `modules/Castbar_Events.lua:45` | minor |

## Lines

| Tag | Written by | Fires |
|---|---|---|
| `Init` | `core/DebugLogSetup.lua`, `core/Database_Migrations.lua:279`, `:320` | on switching logging on; a conversion |
| `Migrate` | `core/Database_Migrations.lua:117` (12 call sites) | once for each migration step or moved key |
| `Cooldowns` | `modules/Cooldowns.lua:442`, `:458`, `:578` | a changed rebuild; one summary per poll with a material change |
| `IconGrid` | `modules/IconGrid.lua:310`, `:694`, `:711`, `modules/IconGrid_Visibility.lua:142` | a changed list; a unit edge; a visibility flip |
| `Cast` | `modules/IconGrid_Visibility.lua:262` | a changed gate label |
| `Castbar` | `modules/Castbar.lua:687`, `:876`, `:893` | a changed cast outcome; a unit edge |
| `Set`, `Profile` | `settings/SchemaSetup.lua:103`, `:124`, `core/Database.lua:749` to `:755`, `settings/Slash.lua:246` | one per settled value or bulk act |
| `Spells` | `core/Database.lua`, `core/SpellInput.lua`, `settings/Spells.lua`, `core/KickCD.lua:179` | one per edit or refusal |
| `Combat` | `core/State.lua:172`, `:175` | one per edge |
| `Open` | `core/KickCD.lua:1107` to `:1137` | one per open or refusal |
| `Events` | `core/CoreSetup.lua:94`, `core/Events.lua:49`, `:79` | a rejected name; a raise during a simulation |
| `Sim` | `modules/Sim.lua:72`, `core/SimSetup.lua:50` | one per simulated event and step |
| `Lifecycle`, `Cmd`, `Launcher`, `Cfg`, `Debug` | LibKa0s, through the `debug` sinks at `core/LifecycleSetup.lua:184`, `settings/Slash.lua:516`, `core/LauncherSetup.lua:175` (and `debugAtEnable`, `:181`), `settings/OptionsSetup.lua:160` | the library's own edges and refusals |

Every LibKa0s descriptor that takes a `debug` sink is handed one.

## Diagnostics sections

`modules/Diagnostics.lua`, in report order: `state`, `settings`, `units`, `spells`, `cooldowns`, `cmcache` (Retail
only), `icongrid`, `castbar`, `interrupt`, `unitlabel`, `events`, `perf`, `sim`, `timing`. Fourteen on Retail and
thirteen on WoW Forever.
