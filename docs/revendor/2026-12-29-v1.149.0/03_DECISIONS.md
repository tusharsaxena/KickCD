# Decisions

Decided by Ka0sAddonsCommonTasks `docs/2026-12-29-ISSUE_BATCH_2/` (`03_SPEC.md` section 4), so nothing was asked again and
no decline is filed.

| Candidate | Decision |
|---|---|
| Scale tooltip | Adopted now |
| `debugEnabled` | Not used here: no verdict host |
| Charts `valueW` | Not used here: no charts |
| ForeverDB reads | Not used here: `LibKa0s forever: no.` |

## The windows Tool window scale names

The library windows that take the scale are the ones that call `W.ApplyToolScale`. Which of them this addon opens:

| Key | Here | Evidence |
|---|---|---|
| `debugConsole` | yes | `core/DebugLogSetup.lua:212` builds it, `core/KickCD.lua:609` toggles it (`/kcd debug`) |
| `copy` | yes | The console's own Copy button (`libs/LibKa0s/DebugLog.lua`, `EnsureCopyWindow`) |
| `export` | no | No `LibKa0s-Export-1.0` in `core`, `modules` or `settings` |
| `simulator` | yes | `modules/Sim.lua:516` hands the step panel's fields to `LibKa0s-Sim-1.0`; `core/KickCD.lua:390` runs `/kcd sim` |
| `performance` | yes | `core/PerfSetup.lua:62` builds it, `core/KickCD.lua:379` opens it (`/kcd perf`) |
| `icon` | no | No `LibKa0s-IconBrowser-1.0` in `core`, `modules` or `settings`; `IconChooser` is only named in the library-absent stub (`settings/OptionsSetup.lua:433`) |
| `skinPicker` | yes | `core/SkinSetup.lua:557` (`/kcd skin`), and `:502` for a new profile |

`masterScale = true`: Master controls compose a row labelled "Master scale" (path `scale`), read from the running schema.
