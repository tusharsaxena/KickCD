# KickCD — Evidence (2026-12-08)

Every command below was run from the repo root at `534191f`, clean tree, on 2026-12-08. Outputs are
pasted as seen. Each count states the scope it covered. Every cited `file:line` was re-read before
it was written, and the cited text is quoted beside it.

## E1 — Vendored LibKa0s payload and kit (`library-stack-§7`, AP #45/#48/#59/#95)

The tag comes from the provenance line, not from the sibling's `HEAD`:

```
$ grep -n 'Bundles \[LibKa0s\]' CLAUDE.md README.md
CLAUDE.md:44:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.1 (MIT).
$ grep -n -A1 'Bundles \[LibKa0s\]' CLAUDE.md
44:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.1 (MIT).
45-LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, ph:question, reset, segment, settings, volume-high.
```

The sibling `../LibKa0s` is at `v1.128.0-1-ge61a8c7c`. Tag `v1.124.1` exists. Both diffs ran
against `git archive v1.124.1 LibKa0s testkit` in scratch:

```
$ diff -r <tag>/LibKa0s libs/LibKa0s | wc -l                         -> 1647
$ ... | grep -c '^Only in <tag>/lk/LibKa0s/media/icons'              -> 1646
$ ... | grep -v 'media/icons'
Only in <tag>/lk/LibKa0s/media/sounds: callout
$ ... | grep 'media/icons' | grep -v '^Only in <tag>/lk/LibKa0s/media/icons'   -> (nothing)
$ diff -r <tag>/testkit tests/_kit                                   -> (nothing), exit 0
```

There is no `LibKa0s sounds:` line, so the sound declaration is `none`, and the `callout` line is
the declaration working. Shipped icons (`find libs/LibKa0s/media/icons -type f`) are the 14 declared
`.tga` files plus `CREDITS.txt`, `LICENSE-open-iconic.txt` and `phosphor/LICENSE-phosphor.txt`.
README credits: `README.md:163` (*"from [Phosphor](https://phosphoricons.com) by Phosphor Icons (MIT…"*)
and `:164` (*"[Open Iconic](https://github.com/iconic/open-iconic) by Waybury, MIT"*). Result:
**compliant**. No drift, no partial vendoring, no undeclared icon.

## E2 — Lint and the harness, through `ka0s-bounded`

```
$ ~/.claude/dev-copilot/bin/ka0s-bounded luacheck .
Total: 0 warnings / 0 errors in 182 files                      exit=0
$ ~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua
1954 passed, 0 failed, 1 skipped, 1955 total                   exit=0
$ KA0S_KIT_CLIENT=forever ~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua
1944 passed, 0 failed, 11 skipped, 1955 total                  exit=0
$ ka0s-bounded lua tests/run.lua --list > scratch; diff docs/test-cases.md scratch    -> (nothing)
```

`.luacheckrc:11` reads `exclude_files = { "libs/", "docs/audits/", "_dev/", "tests/_kit/", "docs/reviews/" }`,
which is no wider than the lint template. There is no top-level `ignore` (`grep -nE '^\s*ignore'`
finds only per-file stanzas, `.luacheckrc:121-186`). `files["tests/"]` carries `_G.KICKCD_TEST`
(`:88-89`). `docs/test-cases.md:2447` reads `| **Total** | **1954** |`. `README.md:7` reads
`Tests-1954%2F1954_passing`. The Forever skips are Retail-only Cooldown Manager cases, each with a
reason (*"Retail-only feature (the WoW Forever port, R8)"*).

## E3 — Line endings (`line-endings`)

```
$ tr -d '\r' < .gitattributes | grep -n '^\* text=auto eol=\(crlf\|lf\)$'      -> 26:* text=auto eol=crlf
$ tr -d '\r' < .gitattributes | grep -nE '^\*\.(sh|py) text eol=lf$'           -> 36:*.sh text eol=lf / 37:*.py text eol=lf
$ tr -d '\r' < .gitattributes | grep -c ' binary$'                              -> 20
$ sed -n 164,247p ../WowAddonStandards/standards/standards/line-endings.md > canon (84 lines)
$ tr -d '\r' < .gitattributes | diff canon -                                     -> (nothing): BODY-IDENTICAL
```

Working tree against the pin, run with the agent spec's byte-counting check (scope: the whole
tracked set, `git ls-files -z`, with no exclusions):

```
$ git ls-files -z | xargs -0 sh -c '… check-attr text eol … tr -dc "\r" | wc -c …' sh | tr -cd "\0" | wc -c
0
```

The gate is wired: `{ name = "test_eol", dir = "tests/_kit/" }` at `tests/run.lua:341`, kit revision 68.

## E4 — Event registration, the bus, hooks, chat

Scope: the **TOC-derived load list** (63 authored `.lua` files, `libs/` excluded). The list was
built with the spec's `loadlist()` and saved to scratch.

- `core/CoreSetup.lua:174` reads `function NS.SafeRegisterEvent(target, event, handler, rejected)`,
  and `:213` reads `NS.SafeRegisterEvent     = lib.SafeRegisterEvent`. Every module registers
  through `NS.RegisterEventList` (`modules/Castbar.lua:870`, `modules/Cooldowns.lua:637`,
  `modules/IconGrid.lua:801`, `modules/UnitLabel.lua:309`, `core/State.lua:207`, `:243`).
- Bus literal grep, `grep -rnE '(Send|Register)Message\("Ka0s_' …`: one hit, a `-- red under:`
  comment at `tests/test_bus.lua:202`. The constants are at `core/Constants.lua:42-50`
  (`"Ka0s_KickCD_SpellState"` … `"Ka0s_KickCD_CombatState"`), all PascalCase.
- `grep -nE 'RegisterCallback|EventRegistry|AddTooltipPostCall|hooksecurefunc|HookScript|RegisterSkin'`
  over the load list finds `core/Database.lua:915-918`, which is AceDB's profile callbacks, kept
  by `slash-commands-§7` (*"The addon MUST re-evaluate the switch on those callbacks while
  disabled"*). It also finds `modules/Sim.lua:423-424`, `frame:HookScript("OnShow", refreshScalars)`
  on the library sim panel's own frame.
- `grep -rnE 'SendChatMessage|macrotext' core modules settings` finds nothing, so
  `events-frames-taint-§11` does not apply.
- **`KICKCD-E-03`:** `modules/Probe.lua:400` reads `state.frame = _G.CreateFrame("Frame")`, `:401`
  reads `state.frame:SetScript("OnEvent", function(_, event, ...) P.OnEvent(event, ...) end)`, and
  `:418` reads `for _, event in ipairs(P.EVENTS) do NS.SafeRegisterEvent(f, event, nil, state.rejected) end`.
  `P.EVENTS` (`:47-53`) includes `"SPELLS_CHANGED", "UNIT_PET", "PLAYER_LEVEL_UP", "TRAIT_CONFIG_UPDATED", "PLAYER_REGEN_DISABLED", "PLAYER_ENTERING_WORLD"`.

## E5 — Packaging (`packaging`)

The spec's three checks, run with `bash -s`:

```
entries: .luacheckrc .pkgmeta .gitignore .gitattributes docs tests _dev CLAUDE.md DEPENDENCIES.md tools media/screenshots
(no NOT IGNORED, no UNACCOUNTED, no FALSE CLAIM lines)
```

`.claude` and `.superpowers` are present, untracked and ignored, so check (a) skipped them, and
`.pkgmeta` still lists both (`:21-22`), which v2.127.0 says is not a false claim. `.pkgmeta:29`
reads `  - CLAUDE.md` and `:30` reads `  - DEPENDENCIES.md`. **`KICKCD-E-10`:** `.pkgmeta:18-19`
reads *"They are listed because packaging MUSTs every root / dot-entry present in the repo be named
or justified, tracked or not"*.

## E6 — Re-vendor bundles (`audit-review-history`), closes `C-01`

The `AUDIT.md` step-4 loop ran verbatim, with `horizon=2026-08-25`:

```
vendored=79 recorded=79
--- vendored, unrecorded:
(nothing)
```

The newest bundles are `2026-12-01-v1.124.0` and `2026-12-02-v1.124.1`.

## E7 — Complexity, band and record (`automated-tests`, `layout-§1`), `B-04`

```
$ ~/.claude/dev-copilot/bin/ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle
KickCD 1.5.0 — automated tests — 20261208-011245
  complexity  pass  — 1 warnings (fun rate 0.00), 40299 NLOC / 5594 funcs, avg NLOC 6.7, avg CCN 2.1 (max 18), avg tokens 55.7 (recorded, non-gating)
  verdict: green
  record:  newest bundle 20261104-042110 measured d88fbe5, 110 commit(s) behind HEAD — its figures describe a tree this one is no longer
exit=0
```

To name the warned function without writing into this repo, the same runner was run with a bundle
inside a scratch clone (`git clone . <scratch>/clone`). Its `complexity.txt` reads
`15     18    165      1      18 fitBlock@133-150@./modules/IconGrid_Handle.lua` under
`!!!! Warnings (cyclomatic_complexity > 15 …) !!!!`. `modules/IconGrid_Handle.lua:133` reads
`local function fitBlock(inst)`. The body is `and`/`or` defaulting (`:145-148`,
`local top = label("FrameAbove", "icons") or (bar and edge == "TOP" and (label("FrameAbove", "castbar") or bar)) or nil`).
`git log -- modules/IconGrid_Handle.lua` shows `0346533 PS-KC` as the last change.

Newest bundle `manifest.json` (`20261104-042110`): `release None`, `blindFiles 0`,
`crashedFiles 0`. `git rev-list --count d88fbe5..HEAD` = **110**. `RESULTS.md` row:
``| [`20261104-042110`](20261104-042110/) | `d88fbe5` | clean | 1.5.0 | 0/0 | 158 | 1669/1/1670 | pass | 34997 | 4821 | 6.8 | 2.1 | 15 | 0 | **green** |``.
Release bundles: `20260910-234511` (1.3.0), `20260927-030444` (1.4.0) and `20261009-191808` (1.5.0).
The last release tag is `1.5.0-release` (2026-10-09), which predates v2.87.0 (2026-10-23), so it
owes no `## Preview and simulation data` section.

Band census (scope: `layout-§1`'s default, `git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)' | xargs wc -l`,
with `tests/` in and no generated-data exemption declared):

```
1055 modules/IconGrid.lua
1057 tests/test_schema.lua
1079 core/KickCD.lua
1090 modules/IconGrid_Render.lua
65013 total
```

The watch list (`docs/automated-tests/RESULTS.md:121-122`) lists only `modules/IconGrid.lua` and
`tests/test_schema.lua`, both "Accepted".

## E8 — SavedVariables

`core/Database.lua:51` reads `NS.SCHEMA_VERSION = 10`, which closes `D-01`. The shape-driven
migrators are at `:791-793` (`self:MigrateSpecKeys(self.db)`, `self:MigrateColorShape(self.db)`,
`self:MigrateFontFlags(self.db)`) and again at `:881-887`.

**`KICKCD-E-07`:** `modules/Probe.lua:122` reads
`if g.probe == nil and create then g.probe = { entries = {}, dropped = 0 } end`, and `:442` reads
`if g then g.probe = nil end`. `core/SkinSetup.lua:506` reads
`set = function(v) local g = noticeGlobal(); if g then g.skinNotice = v end end,`.
`grep -rn 'skinNotice' docs/*.md` finds nothing. `docs/schema.md:12-46` lists only `schemaVersion`
and `minimap` under `db.global = {`.

## E9 — Slash surface and the probe verb (`slash-commands-§2`), `E-04`

`core/KickCD.lua:277` opens `local COMMANDS = {`. Its first-column verbs, from
`grep -nE '^\s*\{"[a-z]+",' core/KickCD.lua`, are:
`help version config skin enable disable lock unlock toggle list get set reset resetall profile resetposition spells debug diagnostics perf sim`.
That is 21, and `probe` is not among them. `core/KickCD.lua:465` opens `local DEBUG_COMMANDS = {`,
and `:505` reads `{"probe", "Record client facts for the WoW Forever port: probe start, stop, status or clear",`.
`modules/Probe.lua:486` reads `say("usage: /kcd debug probe start, stop, status or clear")`.

## E10 — Diagnostics (`debug-logging-§14`)

`grep -n '"diagnostics"' settings/*.lua core/*.lua` finds `core/KickCD.lua:349` (COMMANDS),
`:469` (DEBUG_COMMANDS) and `:566`, plus `core/DebugLogSetup.lua:144`. The grep for
`"(diag|dump|dx)"` finds nothing. `grep -n 'diagnosticsEnablesLogging' core/*.lua` finds nothing
(the default). The `SetEnabled` hits are the `debug on|off|window` handlers (`core/KickCD.lua:514`,
`:519`, `:525`) and do not wrap `RunDiagnostics`. The README has `## Reporting a bug` between
`## Troubleshooting` and `## Issues and feature requests`, with three `- ` bullets.

## E11 — Quirks blocks (`client-quirks-§1`, `forever-quirks-§1`)

```
$ awk '/<!-- BEGIN VENDORED/{f=1;next} /<!-- END VENDORED/{f=0} f' docs/midnight-quirks.md | diff standards/client-quirks.md -   -> (nothing)
$ awk '…' docs/forever-quirks.md | diff standards/forever-quirks.md -                                                          -> (nothing)
```

The stamps are `<!-- BEGIN VENDORED: quirks catalog v2.127.0 (source: WowAddonStandards) -->` and
`<!-- BEGIN VENDORED: forever quirks catalog v2.127.0 …`. `grep -c Result: docs/forever-probes.md` gives 16:
one hit is the instruction at `:10`, and every one of the other 15 is empty (for example `:109` reads `Result:`).

## E12 — Documentation shape, citations and notation (`documentation-§3/§5/§6`)

- **Doc register.** Scope is `git ls-files 'docs/*.md'` minus the frozen stores `documentation-§3`
  names (`docs/audits/`, `docs/reviews/`, `docs/automated-tests/<run>/`, `docs/perf-analysis/<run>/`,
  `docs/revendor/`, `docs/seed-research/`, `docs/superpowers/`). That leaves 25 files, each
  registered once. **`KICKCD-E-05`:** `docs/ARCHITECTURE.md:568` reads
  ``| `forever-probes.md` | The WoW Forever port's in-game probes: …`` under `### Addon-specific (documentation-§3, Tier 3)` (`:561`).
  `:542` reads ``| `midnight-quirks.md` | Present | Always: carries the vendored client-quirks catalog …``.
  `grep -n '`taint.md`\|`known-limitations.md`' docs/ARCHITECTURE.md` finds nothing. The hub's
  `## Taint notes` is `:502-505` and `## Known limitations` is `:506-513`.
- **Hub shape, `KICKCD-E-06`.** `wc -l docs/ARCHITECTURE.md` gives 661. `## Skins` starts at `:332`
  and `## Taint notes` at `:502`.
- **In-repo `path:line` citations** (scope: the 25 live docs; `docs/test-cases.md`, the generated
  inventory, is excluded):
  `xargs grep -noE '[A-Za-z_/]+\.(lua|toc|md):[0-9]+' | wc -l` gives **0**.
- **Bare `§N`, `C-15`** (scope: 215 tracked `.lua`, `.md`, `.toc`, `.py` and `.sh` files plus
  `.luacheckrc`/`.pkgmeta`, excluding `libs/`, `tests/_kit/`, every frozen store and both quirks
  files, whose vendored blocks are the standard's own text):
  `xargs grep -nP '(?<![A-Za-z0-9-])§[0-9]+'` gives 39 hit lines. Classified: same-sentence
  continuations of a qualified citation (`skinning-§1, §2`, `debug-logging-§8 … §9`, the register
  rows whose Rule cell is the qualified form); other documents' own section numbers
  (`design-kc-sim §5.3`, `design-glow §8`, `SYNTHESIS.md §5`, `design §4`); and **one** bare
  standard citation, `tests/test_switched_sections.lua:7`:
  `-- A column inside a shown group keeps `disabledIf` (§22, "Hidden is not disabled").` Line 1 of
  that file reads `(options-ui-§22, LibKa0s#67)`.
- **`C-08` closed.** `.luacheckrc:28` reads *"Which files read the name is a rule, not a count:
  docs/ARCHITECTURE.md states it."* `docs/compat-layer.md:81` reads *"Called only from that file:
  its combat listener, an AceEvent target armed by `State.Arm` …"*.
- **Retired docs.** `ls docs/conventions.md docs/file-index.md docs/complexity.md docs/perf-runs`
  reports "No such file" for all four.
- **`docs/superpowers/`.** None of the 9 tracked files was added after 2026-10-07
  (`git log --diff-filter=A --format=%cs`).

## E13 — Issue store (`audit-review-history`)

`gh issue list --state all --limit 200 --json number,title,state,labels` returned 39 issues. Open,
all `state:triaged`: #1, #2, #3, #4, #5, #34, #35. `ls docs/pending` reports "No such file". No
title carries a `[status]` prefix. #38 reads `CLOSED	enhancement,state:triaged,severity:low	In-game simulator (like Drop Watcher's /dw sim)`
(`KICKCD-E-09`). The #11 comment of 2026-10-07 reads *"Superseded by #10 (KickCD@e0da04c), which
adopted LibKa0s `H.RenderGrid` …"*. The #12 comment of 2026-09-24 reads *"Superseded: KickCD now
consumes LibKa0s-Widgets-1.0 twice."*

## E14 — Logo

```
$ od -An -tu1 -N18 media/logos/kickcd.logo.128.tga
   0   0   2   0   0   0   0   0   0   0   0   0 128   0 128   0  32   8
```

Type 2 (uncompressed), width 128, height 128, 32 bpp.

## E15 — Client detection (`clients-§3`)

Scope: code only, `libs/` and `tests/` excluded, comments excluded.
`grep -rnE 'WOW_PROJECT_|GetBuildInfo' --include='*.lua' .` gives `core/CompatClient.lua:34`
(`local camelot = _G.WOW_PROJECT_CAMELOT`), `:35`, `:39`, `:40`, and
`modules/Probe.lua:129` (`local build = all(_G.GetBuildInfo) or {}`), which stamps the record. The
`ForeverDB` grep from `AUDIT.md` (`clients-§11`) finds nothing.

## E16 — Close buttons, layering, skin and widget greps

- `grep -rn 'MakeCloseButton(' --include='*.lua' . | grep -v '/libs/' | grep -v '/tests/'` gives
  `core/CoreSetup.lua:136` (`function NS.MakeCloseButton() return nil end`, the degraded twin),
  `core/CoreSetup.lua:263` (`return lib.MakeCloseButton(parent, onClick, addonName)`) and
  `core/PerfSetup.lua:251`, a comment.
- `grep -rn 'SetFrameStrata("'` over `core modules settings` finds nothing. `SetFrameLevel\([0-9]`
  finds nothing. The relative hits are offsets off the parent with named constants, for example
  `modules/Castbar_Frame.lua:269` (`frame.bar:SetFrameLevel(frame:GetFrameLevel() + BAR_LEVEL.CONTAINER)`)
  and `modules/IconGrid.lua:596` (`grid:SetFrameLevel(UIParent:GetFrameLevel() + NS.Const.LAYERS.LEVEL.HUD.GRID)`).
- `stockDefault`, `EllesmereUIDB`, `LSM30_`, `DevTools_Dump` (outside `libs/`),
  `Create("Keybinding")|SetBinding(|SaveBindings` and person-name `"(Sample|Mock)…"` literals
  outside `libs/` and `tests/` all find nothing. `ls -d libs/AceGUI-3.0-SharedMediaWidgets` reports
  that it does not exist.
- Tooltips: `modules/IconGrid_Render.lua:418` (`GameTooltip:SetOwner(self, "ANCHOR_NONE")`, placed
  by the Tooltip major). The `settings/Spells_Rows.lua:85`, `:174` `ANCHOR_RIGHT` hits are on a
  settings page in Blizzard's canvas, which is out of scope.

## E17 — The stand-down (`slash-commands-§7`), `E-01`, `E-02`, `E-08`

- **Latch:** `core/LifecycleSetup.lua:50` reads `local Lifecycle = LibStub and LibStub("LibKa0s-Lifecycle-1.0", true)`.
  `:118` reads `local function standDown()`. Its body (`:121-139`) stops the sim, then calls
  `NS.State.StandDown()`, `m:Suspend()` per module, `sp.StandDown()`, `NS.SpellInput.StandDown()`
  and `NS.HideSkinPicker()`. **There is no Probe call.** `core/PerfSetup.lua:200` reads
  `lifecycle = NS.Lifecycle,`.
- **Probe survives (`E-01`):** `modules/Probe.lua:381` reads `PLAYER_REGEN_DISABLED = combatStart,`,
  `:368` reads `local function combatStart()`, and `:347` reads
  `state.timers[#state.timers + 1] = timer.NewTimer(P.AFTER_CAST, function()`. `debug` is live
  while disabled (`tests/test_disabled.lua:357-358`: `"help", "config", "version", "enable", "disable", "debug", …`).
- **One-shot timers (`E-02`):** `core/SkinSetup.lua:521` reads
  `_G.C_Timer.After(NOTICE_RETRY, function()`, and `:514` reads `O.SkinNotice(nil, noticeStore, true)`
  inside the `NS.IsStoodDown` branch. `settings/SchemaSetup.lua:104` reads
  `_G.C_Timer.After(SET_LOG_DEBOUNCE, function()`. The load-list timer census
  (`grep -nE 'C_Timer\.(After|NewTimer|NewTicker)|ScheduleTimer|…'`) finds these two `After` calls
  and otherwise only handle-returning `NewTimer`/`NewTicker` and `OnUpdate` that the suspend clears
  (`modules/IconGrid_Ticker.lua:217`, `settings/OptionsSetup.lua:120`, `modules/Castbar.lua:530`,
  `:711`).
- **Conformance suite (`E-08`):** `tests/run.lua:323` reads `"test_disabled",`. Steps 1-10 map to
  `:198`, `:207` (with `-- red under:` at `:212`), `:220`, `:250`, `:284` (with `-- red under:` at
  `:294`), `:362`/`:395`, `:460`/`:479`, `:511`/`:547`, and `:605`/`:625` (with `-- red under:` at
  `:610`). The gaps: `:307` reads `fireAt(inst, reg.target, reg.event, reg.unit or "target")` and
  `:312` reads `for _, reg in ipairs(recorded) do fireAt(inst, reg.target, ev) end`, both discarding
  the return. `:492-493` assert only `"Enabled"` and `"Locked (enable the addon first)"`.
  `core/LauncherSetup.lua:161-162` read `isSimMode = NS.IsSimMode,` / `toggleSim = NS.ToggleSim,`.
- **What passes:** the skin picker's combat deferral is torn down. `core/SkinSetup.lua:443` reads
  `if pickerTarget then pickerTarget:UnregisterAllEvents(); pickerTarget = nil end`, reached from
  `NS.HideSkinPicker` in `standDown()` (`core/LifecycleSetup.lua:139`).

## Cross-artifact reconciliation

Figures that appear in more than one artifact were checked against each other: 12 roots, 0
dependents, 8 MUST, 1 SHOULD, Medium 2 / Low 7 / Info 3, 110 commits, CCN 18, 21 verbs, 25
registered docs, 8 register rows, 1954/1955 tests, 1647 diff lines. They are the same in
01/02/03/05.
