# KickCD — Current State (2026-12-08)

**Addon:** Ka0s KickCD 1.5.0 (`KickCD.toc:5`) · **HEAD:** `534191f` (branch `feat/2026-12-08-collection-sweep`, clean tree)
**Standard:** **Ka0s WoW Addon Standard v2.127.0 (2026-12-07)**, read from the sibling checkout
`../WowAddonStandards` at `969d90b85ff0d81d1f0e1d3cd3eb2d8ef96cd27f`. That checkout passed all three
sibling checks: `git status --porcelain` printed nothing, and `rev-parse HEAD` equals
`ls-remote origin refs/heads/master` (`969d90b…`). No network copy was fetched, so there was no third
diff to run. The playbook is `AUDIT.md` from the same checkout.
**Kind:** **Addon**. `dev-copilot-profile` reported `profile=wow kind=addon reason=toc:## Interface`.
`standards/ADDONS.md:26` lists it in the addon table. The detector and the roster agree, so the
whole addon rule set applies.
**Roster row:** `| Ka0s KickCD | ../../KickCD/ | … | Retail · Forever | Enabled · Locked · Sim mode | unlock | next to Lock frame |`.
**Previous audit:** `docs/audits/2026-10-07/` (v2.76.1, prefix `KICKCD-`). This run keeps the prefix.
New rows take the `KICKCD-E-` series.

Section by section, what the addon does today. Evidence ids (E*n*) point into `03_EVIDENCE.md`.

## Layout (`layout`)

- Root: `KickCD.toc`, `README.md`, `CLAUDE.md`, `DEPENDENCIES.md`, `LICENSE`, plus `core/`,
  `defaults/`, `locales/`, `modules/`, `settings/`, `libs/`, `media/`, `tests/`, `tools/` and `docs/`.
  There is no `Bindings.xml`, which is correct: the launcher column lists no *Show window*.
- Authored Lua census (`git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)'`): 65,013 lines in
  total. No file is over the 1500 cap. **Four** files sit in the 1000–1500 on-notice band:
  `modules/IconGrid.lua` (1055), `tests/test_schema.lua` (1057), `core/KickCD.lua` (1079) and
  `modules/IconGrid_Render.lua` (1090) (E7).
- The census heading `### Files over the 1500-line cap` exists (`docs/ARCHITECTURE.md:623`) and
  reads "Nothing is over the cap today", which matches the tree. The kit gate
  `{ name = "test_layout_cap", dir = "tests/_kit/" }` is declared (`tests/run.lua:344`).
- The authored generator `tools/seeds/seeds.py` is under `tools/`, is in no load list, and is
  `.pkgmeta`-ignored (`tools`). That is compliant.

## TOC (`toc-file`, `clients`)

- `## Interface: 120105, 16001` with no load-gating line. That is the `Retail · Forever` shape
  (`toc-file-§3`).
- `## IconTexture: Interface\AddOns\KickCD\media\logos\kickcd.logo.128.tga`. The TGA header reads
  type 2 (uncompressed), 128×128, 32 bpp (E14).
- `X-Curse-Project-ID: 1530802`, with a commented explanation of the absent Wago id (`KickCD.toc:13-16`).
- `## OptionalDeps` lists `EllesmereUI`. Nothing loads in `## Dependencies`.
- `libs\LibKa0s\LibKa0s.xml` is listed once, after Ace3 (`KickCD.toc:28`).
- Every load-bearing position in `# Core`, `# Modules` and `# Settings` carries a comment naming
  what resolves. Each group states its conventional default. The kit's `test_toc_paths` (kit
  revision 68) is declared and green (`tests/run.lua:357`, E2).
- `WOW_PROJECT_*` is read only in `core/CompatClient.lua:34-40`, the one file the TOC comment names
  for it. `modules/Probe.lua:129` calls `GetBuildInfo` to stamp the probe record, which is a fact the
  probe records and not a client branch (E15).

## Libraries (`library-stack`)

- The provenance line is in root `CLAUDE.md:44`: `Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.1 (MIT).`
  The next non-blank line, `CLAUDE.md:45`, is the icons declaration. `README.md` has neither.
- `diff -r` of `LibKa0s@v1.124.1:LibKa0s` against `libs/LibKa0s` printed 1,647 lines. 1,646 are
  `Only in <tag>/LibKa0s/media/icons` for undeclared icons. The other is
  `Only in <tag>/LibKa0s/media/sounds: callout`, which is correct because there is no
  `LibKa0s sounds:` line, so the declaration is `none`. `diff -r` of `testkit` against `tests/_kit` is
  **empty** (E1).
- The icon subset is exactly the 14 declared icons plus `CREDITS.txt`, `LICENSE-open-iconic.txt` and
  `phosphor/LICENSE-phosphor.txt` (E1). The library-drawn names `close`, `copy`, `clear` and `info`
  are all declared.
- Ace3 is used throughout (AceAddon, AceEvent, AceDB, AceDBOptions, AceConsole, AceGUI, AceConfig).
  The unused Ace modules were removed (`docs/ARCHITECTURE.md:185`).

## Shared subsystems: descriptor plus stub, not addon code

- **Core:** `core/CoreSetup.lua` publishes the `SafeRegister*` family (`:174-185`, library
  `:213-215`), the printer and the `MakeCloseButton` wrapper (`:263`, with the degraded twin at
  `:136`). The close-button grep finds only the wrapper and its twin (E16).
- **DebugLog:** `core/DebugLogSetup.lua`. `diagnostics` is reachable in both forms
  (`core/KickCD.lua:349-350`, `:469-470`, `core/DebugLogSetup.lua:144`). There is no host
  `SetEnabled` around `RunDiagnostics`.
- **Options:** `settings/OptionsSetup.lua` and `settings/Panel.lua` (the load-completing stub).
- **Slash:** `settings/Slash.lua`, with the `COMMANDS` table in `core/KickCD.lua:277` (21 top-level
  verbs, E9).
- **Lifecycle:** `core/LifecycleSetup.lua:50` looks up `LibKa0s-Lifecycle-1.0`. The library-absent
  stub has two holds and one latch (`:179-211`). `core/PerfSetup.lua:200` passes `NS.Lifecycle`
  into the perf descriptor, so `disable` and the perf hold share one latch.
- **Launcher:** `core/LauncherSetup.lua`. `label = "Ka0s KickCD"` (`:126`). The descriptor passes
  `isEnabled`/`setEnabled`, `isLocked`/`toggleLock` and `isSimMode`/`toggleSim` (`:149-162`), and
  `debug` (`:175`). It has no `onTooltipShow` of its own.
- **Skin, Media, Pool, Glow, Env, Sim** are each wired in their `core/*Setup.lua` seam
  (`KickCD.toc` `# Core`).

## Settings (`options-ui`, `architecture-§5`, `savedvariables`)

- Pages are General, Units (key `grid`, with a nav rail of Icons, Cast bar and Text Label under a
  unit band), Spells and Profiles. Master controls are composed by the library (`settings/General.lua:84-110`).
  *Sim mode* passes `isSimMode`/`toggleSim` (`settings/General.lua:107-108`).
- The minimap row path is `global.minimap.shown` (`settings/General.lua:84`, `:192`).
- `NS.SCHEMA_VERSION = 10` (`core/Database.lua:51`). The runner owns the stamp. This closes prior
  `KICKCD-D-01`.
- `db.global` holds `schemaVersion` and `minimap`, both documented in `docs/schema.md:7-46`. It also
  holds **two keys that no doc names**: `probe` (`modules/Probe.lua:122`) and `skinNotice`
  (`core/SkinSetup.lua:506`) (`KICKCD-E-07`).

## Slash (`slash-commands`)

- The 21 top-level verbs are `help version config skin enable disable lock unlock toggle list get
  set reset resetall profile resetposition spells debug diagnostics perf sim` (E9).
- **`probe` is only reachable as `/kcd debug probe`.** It is a row in `DEBUG_COMMANDS`
  (`core/KickCD.lua:465`, `:505`), not a top-level `COMMANDS` row (`KICKCD-E-04`).
- **Disabled state.** The latch (`core/LifecycleSetup.lua:118-139`) suspends every module, State,
  the Spells page's subscriptions, the Cooldown Manager invalidator and the skin picker's combat
  deferral. **It does not stop a running probe** (`KICKCD-E-01`), and two one-shot
  `C_Timer.After` callbacks cannot be canceled by it (`KICKCD-E-02`).
- The surface while disabled: every reserved verb plus `spells` and `profile` stays live. Feature
  verbs refuse on one line (`tests/test_disabled.lua:357-422`).

## Debug (`debug-logging`)

- `diagnostics` exists in both forms, with no alias (E10). Report verbs write to the console with
  one pointer (AD-79-KC). The probe's verbs each answer one chat line, which `debug-logging-§15`
  keeps in chat.

## Events, frames, taint (`events-frames-taint`)

- Every registration goes through `NS.SafeRegister*` / `NS.RegisterEventList`. Rejected names are
  kept for `/kcd debug events` (E4).
- The bus messages are constants in `core/Constants.lua:42-50`, five of them, all PascalCase. There
  is no literal at any call site.
- `hooksecurefunc` has no hit. `HookScript` is used only on the library sim panel's own frame
  (`modules/Sim.lua:423-424`).
- No chat is sent as the player (`SendChatMessage` and `macrotext` have no hit), so
  `events-frames-taint-§11` does not apply.
- **`modules/Probe.lua:398-401` creates a private `CreateFrame("Frame")` and `RegisterEvent`s twelve
  events on it** (`:47-53`, `:418`). That fits neither carve-out (`KICKCD-E-03`).

## Frame layering, skinning, localization

- Levels are relative and named (`NS.Const.LAYERS`, `HUD_LEVEL`, `BAR_LEVEL`, `ICON_LEVEL`). No
  `SetFrameStrata("…")` literal and no absolute `SetFrameLevel` (E16).
- Skins are adopted (`core/SkinSetup.lua`). The kit's `test_skin_values` and `test_skin_switch`
  suites are declared and fed (`tests/run.lua:353-354`, `:580-581`). There is no `stockDefault`, no
  `EllesmereUIDB` and no `LSM30_` (E16).
- The only display characters outside ASCII are the em dash, which is in the `localization-§7` safe
  set.

## Tests, lint, complexity (`testing`, `lint`, `automated-tests`)

- `luacheck .`: **0 warnings / 0 errors in 182 files** (E2). `.luacheckrc` has no top-level `ignore`.
  Every forced receiver has its own per-file stanza (`.luacheckrc:121-186`). `exclude_files` is
  narrower than the template (`.luacheckrc:11`).
- `lua tests/run.lua` (Retail): **1954 passed, 0 failed, 1 skipped, 1955 total**. Under
  `KA0S_KIT_CLIENT=forever`: **1944 passed, 0 failed, 11 skipped, 1955 total** (E2).
  `docs/test-cases.md` is byte-identical to `--list`. The README badge reads `1954/1954` (`README.md:7`).
- Kit `Kit.VERSION = 68` (`tests/_kit/framework.lua:20`). `test_lizard_sighted`, `test_eol`,
  `test_vendor_sync`, `test_layout_cap`, `test_toc_paths` and `test_diagnostics_contract` are all
  declared.
- Complexity, measured with `bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle`:
  **1 warning, max CCN 18**, 5594 funcs. The warned function is `fitBlock` at
  `modules/IconGrid_Handle.lua:133-150`. The newest bundle, `20261104-042110`, measured `d88fbe5`,
  **110 commits behind HEAD**, with max CCN 15 and 0 warnings (E7).
- `tests/test_disabled.lua` exists, is listed (`tests/run.lua:323`) and covers the ten steps.
  Step 6 has no reach assertion and step 8 omits the *Sim mode* entry (`KICKCD-E-08`).

## Performance (`performance`)

- `/kcd perf` is wired through `core/PerfSetup.lua`. The capture store is `docs/perf-analysis/`
  (two bundles) and its `README.md` exists.

## Packaging (`packaging`)

- All three checks are clean: no `NOT IGNORED`, no `UNACCOUNTED` and no `FALSE CLAIM` (E5).
  `CLAUDE.md` and `DEPENDENCIES.md` are ignored (`.pkgmeta:29-30`).

## `.gitattributes` (`line-endings`)

- Present. Pin `* text=auto eol=crlf` (`:26`). `*.sh` and `*.py` carve-outs (`:36-37`). 20 `binary`
  lines. The body is byte-identical to the 84-line canonical client-bound body. The working-tree
  disagreement count is **0**, and the `test_eol` gate is wired (E3).

## Root docs (`documentation-§1/§2/§7`)

- `README.md`: the `![Standard](…)` badge is bare (`:6`). No logo image, no numbered list, no font
  credit, no library inventory. `## Usage` names `/kcd skin` (`:39`). `## Reporting a bug` sits
  between Troubleshooting and Issues. `## Credits` credits Phosphor and Open Iconic.
- `CLAUDE.md` is a stub with `## Standards compliance (read first)` and the provenance and icons
  lines.
- `DEPENDENCIES.md` lists Lua, luacheck, lizard and python3.

## `docs/` (`documentation-§3`)

- Tier 1: all six are present.
- Tier 2: `slash-dispatch`, `midnight-quirks`, `forever-quirks`, `compat-layer`, `message-bus`,
  `profiles`, `debug`, `perf-analysis/README` and `forever-probes` are present. `known-limitations`
  and `taint` are absent, and their triggers have not fired (the hub sections are 6 and 2 lines).
  **Neither has a *Not applicable* row, and `forever-probes.md` is registered under Tier 3**
  (`KICKCD-E-05`).
- Both quirks files open with their own catalog's vendored block, stamped v2.127.0. Each is
  byte-identical to the standard's section file (E11).
- `docs/forever-probes.md`: every `Result:` line is empty, so no agent filled one.
- Hub: `docs/ARCHITECTURE.md` is **661 lines**. Its `## Skins` section runs 170 lines (`:332-501`)
  (`KICKCD-E-06`).
- No retired docs (`conventions`, `file-index`, `complexity`, `perf-runs`).
- No file was added under `docs/superpowers/` after 2026-10-07.
- No in-repo `path:line` citation appears in any live doc (E12).

## Deviation register (`documentation-§3`, `audit-review-history`)

`docs/ARCHITECTURE.md:584-592` has **eight** rows. Each was read against v2.127.0, its trigger was
evaluated against HEAD, and its evidence was resolved. All eight are accepted. One cited rule,
`events-frames-taint-§8`, changed in v2.127.0 (P-05), and the change does not reach the row (see
`02_DEVIATIONS.md`).

## Issue store

`gh issue list` returned 39 issues. Seven are open, all `state:triaged`. `docs/pending/LEDGER.md` is
absent. No `[status]` title prefix remains. #38 is CLOSED but still labeled `state:triaged` (E13).

## Adoption declines on record

These declines are on record and need no register row: #12 (Widgets, superseded 2026-09-24),
#14 (Item), #23 (RenderTabbedSchema opts) and #11 (RenderGrid, superseded 2026-10-07). This audit
files no issue for any adoption decline. A decline that needs recording goes to the collection's
documentation collation, not to a new issue.
