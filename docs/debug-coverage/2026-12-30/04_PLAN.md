Status: awaiting rulings

# Debug coverage 2026-12-30: plan

## Rulings

None yet. The questions are in `docs/pre-release-checklist/attempt.json`, under the step `debug`.

| Row | Id | Ruling | Date |
|---|---|---|---|
| DC-1 | `DEBUG:unsafe:modules/Cooldowns.lua:DebugDump` | | |
| DC-2 | `DEBUG:unsafe:core/Events.lua:failed` | | |
| DC-3 | `DEBUG:missing:modules/Castbar_Events.lua:OnCastStart` | | |
| DC-4 | `DEBUG:missing:modules/IconGrid_Visibility.lua:RefreshVisibility` | | |
| DC-5 | `DEBUG:missing:core/Database_Migrations.lua:migrateDebug` | | |
| DC-6 | `DEBUG:missing:settings/SchemaSetup.lua:fmtSetValue:units.target.castbar.interruptible.barColor` | | |
| DC-7 | `DEBUG:missing:modules/IconGrid.lua:Layout` | | |
| DC-8 | `DEBUG:missing:modules/Cooldowns.lua:OnPlayerEnteringWorld` | | |
| DC-9 | `DEBUG:missing:core/SkinSetup.lua:MaybeShowSkinPicker` | | |
| DC-10 | `DEBUG:noise:modules/IconGrid_Visibility.lua:logGateChange` | | |
| DC-11 | `DEBUG:missing:docs/debug.md:not-traced-on-purpose` | | |

## Ledger

| Row | Test | Smoke row | Commit |
|---|---|---|---|

## Counts

| | Before | After |
|---|---|---|
| Lines in a normal session (Retail / WoW Forever) | 90 / 90 | |
| Lines in a steady state of 100 passes | 0 / 0 | |
| Lines in the diagnostics report, running | 90 / 87 | |
