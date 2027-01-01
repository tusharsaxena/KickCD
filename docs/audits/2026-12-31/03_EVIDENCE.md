# KickCD: Evidence (2026-12-31)

All commands ran at HEAD `963ac4c`. Long `lua` and `luacheck` runs went through
`~/.claude/dev-copilot/bin/ka0s-bounded`. Unless a line says otherwise, the scope of a Lua count is
`git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)'`.

## E1. The disabled state

| Cited line | What it says |
|---|---|
| `core/LifecycleSetup.lua:177` | `name      = addonName,` in the latch's descriptor |
| `modules/Castbar.lua:729` | `local function cancelHold(inst)` |
| `modules/Castbar.lua:784` | `inst.holdTimer = _G.C_Timer.NewTimer(hold, function()` |
| `core/Util.lua:211` | `C.After(delay, fire)`: the throttle's fallback, reached only on a client with no `NewTimer` |

`tests/test_disabled.lua`, step by step (`slash-commands-§7`):

| Step | Lines |
|---|---|
| 1 baseline, non-empty | `:200` |
| 2 disable through the write seam | `setEnabled`, which calls `Helpers.SetAndRefresh` |
| 3 registration set empty, by count and name | `:210` |
| 4 no timer armed | `:223`, `:253`, `:271`, `:287` (the hold; "red under: arm the hold with C_Timer.After again", `:292`) |
| 5 frames hidden | `:328` |
| 6 every former event fired, reach asserted | `:369` |
| 7 live verbs answer, feature verbs refuse | `:460`, `:493`, `:522`, `:553` |
| 8 launcher | `:589`, `:608` |
| 9 re-enable | `:696`, `:772` |
| 10 the two holds, both orders | `:830`, `:850`, `:867` |

What survives a stand-down: AceDB's profile callbacks and the settings drag timer, both setup.

## E2. Vendored payload

`diff -r --strip-trailing-cr` against `git archive v1.152.0` of the sibling LibKa0s:

- Ship folder: only `Only in <LibKa0s>` lines, for the Forever data files (`forever: no`),
  `media/sounds/callout` and icons the `LibKa0s icons:` line does not declare. No `differ` line.
- `testkit` against `tests/_kit`: no output.
- `grep -n 'Bundles \[LibKa0s\]' CLAUDE.md README.md`: one hit, `CLAUDE.md:44`, v1.152.0.

## E3. Suites, lint, budgets

| Command | Result |
|---|---|
| `lua tests/run.lua --jobs 4` | 2218 passed, 0 failed, 1 skipped, 2219 total, exit 0 |
| `KA0S_KIT_CLIENT=forever lua tests/run.lua --jobs 4` | 2208 passed, 0 failed, 11 skipped, 2219 total, exit 0 |
| `luacheck .` | 0 warnings / 0 errors in 193 files |
| the seed tool's own tests | 56 OK |
| `lua tests/perf.lua` | 58 checks, 0 over (factor 2), exit 0 |

## E4. Complexity and size

`bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle`: pass, 0 warnings, 47,090
NLOC, 6505 functions, max CCN 15, average 2.1. The newest bundle `20261226-113815` measured `2faa8d5`
(6426 functions, max 15, `crashedFiles` 0). `git rev-list --count 2faa8d5..HEAD`: 51.

193 files, 74,443 lines, none over 1500. The 1000 to 1500 band: `core/KickCD.lua` 1140,
`locales/enUS.lua` 1191, `modules/Castbar.lua` 1071, `modules/IconGrid.lua` 1143,
`modules/IconGrid_Render.lua` 1160, `settings/Spells.lua` 1289, `tests/perf.lua` 1081,
`tests/test_castbar_frame.lua` 1045, `tests/test_schema.lua` 1167,
`tests/test_settings_spells_editor.lua` 1050.

## E5. Line endings, packaging, docs

- The straggler check of `AUDIT.md`, scope `git ls-files -z` with no exclusion: **0**.
- `.pkgmeta` walk: nothing tracked is unaccounted for.
- `wc -l docs/ARCHITECTURE.md`: 438. Every `docs/*.md` page has one map row.
- The quirks blocks, extracted between their markers and compared with `client-quirks.md` and
  `forever-quirks.md`: the only difference is that each catalog's own line showing the marker comment
  was dropped by the extraction. Both stamps read v2.154.0.
- `lua tests/run.lua --list` total 2218 passing cases plus 1 skipped; `docs/test-cases.md` total and
  the README Tests badge both read 2218.

## E6. Save boxes (`standalone-windows`, `options-ui-§36`)

A search of `core/`, `modules/` and `settings/` for edit boxes found one stored field,
`settings/Label.lua:135` (`dialogControl = "EditBox", maxLetters = 32,`), which is on a settings page.
The other hits are skin rows (`settings/General.lua:413`, `:417`) and a widget-name list
(`core/SkinSetup.lua:591`).

## E7. The false strata sentence (`KICKCD-G-01`)

| Cited line | What it says |
|---|---|
| `docs/ARCHITECTURE.md:265` | `KickCD has no player-chosen strata setting.` |
| `docs/ARCHITECTURE.md:251` | ``- **HUD (`MEDIUM`)**, one band per unit over `UIParent`, …`` |
| `settings/General.lua:317-318` | `path     = "general.strata", type = "string",` / `label    = L["Frame strata"],` |
| `defaults/Profile.lua:469` | `fade = true, fadeIn = 0.2, fadeOut = 0.2, strata = "MEDIUM",` |
| `core/Util.lua:33` | `function Util.HudStrata(default)` |
| `modules/IconGrid.lua:586` | `grid:SetFrameStrata(NS.Util.HudStrata(NS.Const.LAYERS.STRATA.HUD))` |
| `modules/Castbar_Frame.lua:190` | `frame:SetFrameStrata(NS.Util.HudStrata(LAYERS.STRATA.HUD))` |
| `docs/schema.md:174` | ``## `general.strata` — Frame strata (General > Advanced)`` |
| `docs/settings-panel.md:499` | `SC-6 … Frame strata: Background, Low, Medium, High; …` |

`git log -S`: `fc5688b` wrote the sentence, and `85926ce` (2026-12-24) added the setting without
changing it.
