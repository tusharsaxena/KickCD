# KickCD: Current State (2026-12-30)

**Addon:** Ka0s KickCD 2.2.0 (`KickCD.toc:5`) · **HEAD:** `cef4f19d46856b554971fb52eb49aa09d75ac0cd`
(branch `feat/2026-12-30-pre-release`, clean tree) · 225 commits after the previous audit's HEAD `534191f`
**Standard:** **Ka0s WoW Addon Standard v2.153.1 (2026-12-30)**
**Source of the rules:** the sibling checkout `../WowAddonStandards` at
`2a41941c8c3a2b9353ee26bb52b428234448a5c8`, not a network fetch. `git status --porcelain` printed
nothing there, and `rev-parse HEAD` equals `ls-remote origin refs/heads/master`. No fetched copy
exists, so there was no `diff -rq` to run. The playbook is `AUDIT.md` from the same checkout.
**Kind:** **Addon**. The detector reported `kind=addon`, and `standards/ADDONS.md` lists KickCD
(Clients `Retail · Forever`; launcher entries Enabled, Locked, Sim mode; preview `unlock`).
**Previous audit:** `docs/audits/2026-12-08/` (v2.127.0). The prefix `KICKCD-` is kept; new rows take
the `KICKCD-F-` series.

**What was read, and what was not.** `AUDIT.md` was read in full. The section files were not each read
end to end: the run measured the 2026-12-08 baseline again, read most of the changelog entries after
v2.127.0 (some only in part), and opened the section passages each check cites. A rule that is older
than v2.127.0, was passed by the previous audit and has no mechanical check was not re-derived.

Evidence ids (E*n*) point into `03_EVIDENCE.md`.

## Layout and TOC (`layout`, `toc-file`, `clients`)

- 193 authored Lua files, 73,445 lines. None is over the 1500-line cap; ten are in the 1000 to 1500
  band (E4). The census heading in `docs/ARCHITECTURE.md` says nothing is over, which matches.
- `## Interface: 120107, 16001`, the `Retail · Forever` shape. `IconTexture` is an uncompressed
  128 x 128, 32-bit TGA. `X-Curse-Project-ID` is present.
- `WOW_PROJECT_*` is read only in `core/CompatClient.lua`.

## Libraries (`library-stack`)

- `CLAUDE.md:44` names LibKa0s v1.150.0, `:45` the icons, `:46` `forever: no`. `README.md` has none
  of these. The ship folder and `tests/_kit` match the tag, apart from undeclared icons and the
  opted-out Forever data files (E2).
- Core, DebugLog, Options, Slash, Perf, Lifecycle, Launcher, Skin, Media, Pool, Glow, Env, Schema,
  Sim, Bus, Compat, Stepper and Widgets are all consumed through a descriptor or a `LibStub` lookup.
  No private console, widget toolkit, dispatcher, perf harness or test framework exists (E2).

## Settings (`options-ui`, `savedvariables`)

- Pages: General (Master controls, Advanced, Window, Skin), Units, Spells, Profiles. The *Window* tab
  is composed by `H.FadeRows` (`settings/General.lua:366`). Confirmations refuse in combat through
  `RefuseInCombat`.
- `docs/settings-review/2026-12-25/findings.md` reads `Status: fixed`. The register
  `## Fixed by design` is present; two of its rows cite a line that is not the thing named (E5).
- `db.global.probe` and `db.global.skinNotice` are named in `docs/schema.md:51-59`.

## Slash and the disabled state (`slash-commands`)

- 22 top-level verbs, `probe` and `diagnostics` among them (`core/KickCD.lua:300`).
- One latch with the holds `disabled` and `perf`. Every event, message and unit filter found has an
  unregister path, and the probe, the skin notice and the `[Set]` debounce now stop with it.
- **One feature timer cannot be canceled:** the cast bar's hold, `modules/Castbar.lua:770`
  (`KICKCD-F-01`, E1).
- While disabled, the reserved verbs, the bare `/kcd` and the schema CLI answer normally.
- `tests/test_disabled.lua` covers all ten steps, each with its falsification comment, but step 4
  never arms the hold.

## Events, frames, skins, marks

- Bus names are constants in `core/Constants.lua:42-50`. The probe listens through `NS.NewBusTarget`,
  so the private frame is gone. Strata and levels come from `LAYERS`.
- Icon art is cropped through `NS.CropIcon`, `NS.IconText` and `NS.IconFloor`. No private copy of a
  library icon exists, and no control outside the settings panel draws a word, glyph or Blizzard
  atlas where the catalog has a mark.
- Title bars read "KickCD" without the brand word.

## Tests, lint, complexity, performance

- Retail suite 2190 passed, 0 failed, 1 skipped. Forever suite 2180 passed, 0 failed, 11 skipped.
  Lint 0 / 0 in 193 files. Seed tool tests 56 OK. Budgets: 57 checks, 0 over (E3).
- Complexity: 0 warnings, max CCN 15, 6435 functions. The newest bundle, `20261226-113815`, is 21
  commits behind HEAD; the band holds the same ten files (E4).
- **Seven band files have been "Accepted" for three release runs** (`KICKCD-F-03`, E4).

## Packaging, line endings, docs

- The `.pkgmeta` checks print nothing. `.gitattributes` equals the canonical 85-line client-bound
  body, and no tracked file disagrees with its pin (E6).
- README: H1 `# KickCD (Retail and Forever)`, two-line badge row, linked License, Standard and Tests
  badges, Usage 876 words with no sub-section over 300. The Tests badge matches the measured 2190.
- `docs/`: Tier 1 complete, Tier 2 rows complete, both quirks blocks byte-identical to the v2.153.1
  catalogs (E6). `docs/ARCHITECTURE.md` is 525 lines (`KICKCD-E-06`). Several live statements are
  stale, and the map does not name `docs/pre-release-checklist/` (`KICKCD-F-02`).
- Forever probe `Result:` lines are all blank, so no agent filled one.

## Deviation register

Nine rows in `docs/ARCHITECTURE.md` `## Documented deviations`, each accepted here
(`02_DEVIATIONS.md`, *Recorded deviations*).

## Issue store

`gh issue list --state all` was read. The four `state:will-not-do` issues (#11, #12, #14, #23) decline
a library module or option, not a rule of the standard, so they owe no register row. #14's stated
premise (*"a spell-cooldown addon with no item concept"*) no longer holds: KickCD#5 added items. The
addon's own item reading is one guarded client call (`core/Items.lua:197`), not a copy of the module,
so this is an observation and not a deviation.
