# KickCD: Current State (2026-12-31)

**Addon:** Ka0s KickCD 2.2.0 (`KickCD.toc:5`) · **HEAD:** `963ac4cf915003752fa4af0cb8cb3ec682fca72c`
(branch `feat/2026-12-30-pre-release`, clean tree)
**Standard:** **Ka0s WoW Addon Standard v2.154.0 (2026-12-31)**
**Source of the rules:** the sibling checkout `../WowAddonStandards` at
`e0d5927ba4b214e60a2c6542a2f2ed0e1246ba60`, not a network fetch. `git status --porcelain` printed
nothing there, and `rev-parse HEAD` equals `ls-remote origin refs/heads/master`. No fetched copy
exists, so there was no `diff -rq` to run. The playbook is `AUDIT.md` from the same checkout.
**Kind:** **Addon**. The detector reported `kind=addon`, and `standards/ADDONS.md` lists KickCD
(Clients `Retail · Forever`; launcher entries Enabled, Locked, Sim mode; preview `unlock`).
**Previous audit:** `docs/audits/2026-12-30/` (v2.153.1, HEAD `cef4f19`). The prefix `KICKCD-` is
kept; new rows take the `KICKCD-G-` series.

**What was read, and what was not.** `AUDIT.md` was read in full. The section files were not each read
end to end: the run read what changed between v2.153.1 and v2.154.0, reviewed the addon's code diff
since the previous audit, ran the mechanical checks again, and opened the section passages each check
cites. An older rule that the previous audit passed, and that has no mechanical check, was not
re-derived.

Evidence ids (E*n*) point into `03_EVIDENCE.md`.

## Layout and TOC (`layout`, `toc-file`, `clients`)

- 193 authored Lua files, 74,443 lines. None is over the 1500-line cap; ten are in the 1000 to 1500
  band, the same ten as yesterday (E4).
- `## Interface: 120107, 16001`, the `Retail · Forever` shape. `IconTexture` is an uncompressed
  128 x 128, 32-bit TGA. `X-Curse-Project-ID` is present.
- `WOW_PROJECT_*` is read only in `core/CompatClient.lua`.

## Libraries (`library-stack`)

- `CLAUDE.md:44` names LibKa0s v1.152.0, followed by the icons line and `forever: no`. `README.md`
  has none of these. The ship folder and `tests/_kit` match the tag, apart from what the addon
  declares it leaves out (E2).
- The console, options toolkit, dispatcher, perf harness, latch, launcher and simulator are LibKa0s
  modules reached through setup files with degraded stubs. `tests/test_surface_parity.lua` compares
  the stubs with the live surfaces. No private copy of any of them exists.

## Settings and windows (`options-ui`, `savedvariables`, `standalone-windows`)

- Pages: General, Units, Spells, Profiles.
- **Save boxes** (new in v2.154.0): KickCD owns no titled window with a stored text box, so nothing is
  owed. Its one stored text field is on a settings page (`settings/Label.lua:135`) (E6).
- Window title bars read "KickCD" without the brand word.

## Slash and the disabled state (`slash-commands`)

- 22 top-level verbs. One latch with the holds `disabled` and `perf` (`core/LifecycleSetup.lua:177`).
- The cast bar's hold is now a cancelable timer, canceled from `Start` and `Stop`, so no feature timer
  outlives a stand-down on a client with `C_Timer.NewTimer` (E1).
- `tests/test_disabled.lua` covers all ten steps, and step 4 now arms the hold (E1).

## Events, frames, skins, marks

- Bus names are constants in `core/Constants.lua`. Strata and levels come from `LAYERS`, and every HUD
  display takes the player's *Frame strata* through `NS.Util.HudStrata`.
- No private copy of a library icon exists. No control outside the settings panel draws a word, a
  glyph or a Blizzard atlas where the catalog has a mark.

## Tests, lint, complexity, performance

- Retail suite 2218 passed, 0 failed, 1 skipped. Forever suite 2208 passed, 0 failed, 11 skipped.
  Lint 0 / 0 in 193 files. Seed tool tests 56 OK. Budgets: 58 checks, 0 over (E3).
- Complexity: 0 warnings, max CCN 15, 6505 functions. The newest bundle, `20261226-113815`, is 51
  commits behind HEAD, with no drift in warnings or in the band's membership (E4).

## Packaging, line endings, docs

- `.gitattributes` pins CRLF with both carve-outs, and no tracked file disagrees with it. Every
  tracked file is packaged or ignored by `.pkgmeta` (E5).
- README: H1 `# KickCD (Retail and Forever)`, two-line badge row, linked License, Standard and Tests
  badges, Usage 879 words with no sub-section over 300. The Tests badge matches the measured 2218.
- `docs/`: Tier 1 complete, Tier 2 rows complete, every page mapped once, both quirks blocks equal to
  the v2.154.0 catalogs. `docs/ARCHITECTURE.md` is 438 lines, down from 525.
- One hub statement is false: it denies the *Frame strata* setting (`KICKCD-G-01`, E7).

## Deviation register and issue store

Nine rows in `docs/ARCHITECTURE.md` `## Documented deviations`, each accepted here. `gh issue list
--state all` was read: the `state:will-not-do` issues (#3, #4, #11, #12, #14, #23) decline features or
library modules, not rules of the standard, so they owe no register row.
