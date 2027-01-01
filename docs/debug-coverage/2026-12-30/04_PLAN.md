Status: closed

# Debug coverage 2026-12-30: plan

## Rulings

The owner answered every question on 2026-12-31, in `docs/pre-release-checklist/attempt.json` under the step `debug`:
yes, as recommended.

| Row | Id | Ruling | Date |
|---|---|---|---|
| DC-1 | `DEBUG:unsafe:modules/Cooldowns.lua:DebugDump` | yes, as recommended | 2026-12-31 |
| DC-2 | `DEBUG:unsafe:core/Events.lua:failed` | yes, as recommended | 2026-12-31 |
| DC-3 | `DEBUG:missing:modules/Castbar_Events.lua:OnCastStart` | yes, as recommended | 2026-12-31 |
| DC-4 | `DEBUG:missing:modules/IconGrid_Visibility.lua:RefreshVisibility` | yes, as recommended | 2026-12-31 |
| DC-5 | `DEBUG:missing:core/Database_Migrations.lua:migrateDebug` | yes, as recommended | 2026-12-31 |
| DC-6 | `DEBUG:missing:settings/SchemaSetup.lua:fmtSetValue:units.target.castbar.interruptible.barColor` | yes, as recommended | 2026-12-31 |
| DC-7 | `DEBUG:missing:modules/IconGrid.lua:Layout` | yes, as recommended | 2026-12-31 |
| DC-8 | `DEBUG:missing:modules/Cooldowns.lua:OnPlayerEnteringWorld` | yes, as recommended | 2026-12-31 |
| DC-9 | `DEBUG:missing:core/SkinSetup.lua:MaybeShowSkinPicker` | yes, as recommended | 2026-12-31 |
| DC-10 | `DEBUG:noise:modules/IconGrid_Visibility.lua:logGateChange` | yes, as recommended | 2026-12-31 |
| DC-11 | `DEBUG:missing:docs/debug.md:not-traced-on-purpose` | yes, as recommended | 2026-12-31 |

## Ledger

One commit, because the rows share `docs/debug.md` and several test files.

| Row | Test | Smoke row | Commit |
|---|---|---|---|
| DC-1 | `tests/test_debug_secrets.lua` | DIAG-56 | `fd1f66c8` |
| DC-2 | `tests/test_event_routes.lua` | none; it runs only when a simulated handler raises | `fd1f66c8` |
| DC-3 | `tests/test_flow_traces.lua` | DIAG-52 | `fd1f66c8` |
| DC-4 | `tests/test_icongrid_visibility.lua` | DIAG-54 | `fd1f66c8` |
| DC-5 | `tests/test_database.lua` | DIAG-55 | `fd1f66c8` |
| DC-6 | `tests/test_settings_log.lua` | none; the test reads the whole line | `fd1f66c8` |
| DC-7 | `tests/test_icongrid_layout_pass.lua`, `tests/test_diagnostics.lua` | none; the tests read the line and the report | `fd1f66c8` |
| DC-8 | `tests/test_flow_traces.lua` | DIAG-55 | `fd1f66c8` |
| DC-9 | `tests/test_skin_picker.lua` | none; it needs a new profile logged in during combat | `fd1f66c8` |
| DC-10 | `tests/test_icongrid_visibility.lua` | DIAG-53 | `fd1f66c8` |
| DC-11 | none; the documentation suite reads the page | none | `fd1f66c8` |

## Counts

The after counts are the ones of `docs/debug-coverage/2026-12-31/02_COVERAGE.md`, from the same script. The report's
one extra line is not from these rows: the branch added it between this check and the build.

| | Before | After |
|---|---|---|
| Lines in a normal session (Retail / WoW Forever) | 90 / 90 | 102 / 102 |
| Lines in a steady state of 100 passes | 0 / 0 | 0 / 0; a loading screen is now one line each |
| 100 casts in the default mode | 400 / 400 | 200 / 200 |
| Lines in the diagnostics report, running | 90 / 87 | 91 / 88 |
