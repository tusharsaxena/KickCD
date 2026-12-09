# Settings rework 2026-12-09: plan and ledger

Phase 2b of `/dev-copilot:wow-settings-rework` for Ka0s KickCD. `01_INVENTORY.md`,
`02_PROPOSAL.md` and `APPROVAL.md` are frozen from approval on; only the ledger below moves.

**Branch.** The work lands on `feat/2026-12-09-addon-polish`, the collection run's branch
(`Ka0sAddonsCommonTasks/docs/2026-12-09-ADDON_POLISH/00_PLAN.md`, *Fences*), not on a
`feat/<date>-settings-rework` branch. That repo-local convention takes precedence over the command's.

## The approved layout

- **General** (key `general`): `Master controls | Simulator | Skin`. The `sim.stepDelay` row is
  declared ahead of the eight `skin.*` rows, so the library's host tab (`O.AppearanceTab`, key
  `Appearance`) takes the last slot (`skinning-§3`). D1.
- **Units > Cast bar**, both state tabs: `Fill | Spell name | Background | Border`. The first block
  is headed *Fill*, not *Bar*, and the Spell name block moves ahead of Background (`options-ui-§16`).
  D4.
- **Units > Cast bar > Text > Spell name**: *Show spell name*'s tooltip says the color is set under
  Spell name on the Interruptible and Non-interruptible tabs. D3.
- **Units > Text label > Font**: the color row reads *Font color* (the `labels` override dropped),
  and its `colorFromSkin` companion names *Font color*. Q2 (a).
- **Units > Icons > Annotations**: the name stays, ratified by a `docs/ARCHITECTURE.md` register row
  against `options-ui-§16` citing the owner's 2026-10-24 `KIC-L15` decline. Q1 (a).
- No schema path, default, page key or `SCHEMA_VERSION` moves. Spells, Profiles, the Units band and
  the rail are unchanged.

## The owner's answers (as `APPROVAL.md` records them, approve-amended)

- **Q1:** (a), keep *Annotations* and write the register row. The Icons rail tooltip, PANEL-33 and
  the GRID step paths at `docs/smoke-tests.md:608` and `:629` stay unchanged. The owner may switch
  to (b) at merge review.
- **Q2:** (a), *Font color*; the companion at `settings/Label.lua:218` follows; the *Label color*
  key goes. PANEL-35 owes a new sign-off.
- **D1 comments:** the `sim.stepDelay` comment and the file header (S1) say three tabs, Simulator
  before Skin, Skin last.
- **S2:** PANEL-8 and PANEL-9 marked superseded with pointers to PANEL-31 to PANEL-36.
- **S3:** *Suppress GCD swipe and text*'s tooltip says *opacity* and *1.6 seconds*.
- **The *Bar* key:** removed only if nothing else uses it.

## Claude's calls

- **The *Bar* key is removed.** `tests/test_locale.lua`'s unused-key case (*no dead keys*) scans
  only the slash-row and probe section, so it cannot speak for `L["Bar"]`. The case that does decide
  is *every L[...] key the addon subscripts is defined*: it stays green with the key gone, and no
  `L["Bar"]` or `L.Bar` remains outside `libs/` and `tests/_kit/`. The same holds for *Label color*.
- **The new *Fill* key** takes *Bar*'s slot in the locale file's settings-revamp block.
- **S3's wording:** "The icon body still returns to its ready opacity and tint regardless of this
  setting." *pops back* became *returns* in the same sentence.
- **PANEL-31, PANEL-34 and PANEL-35** keep their text history and end on an empty `Result:` with a
  line saying what the earlier pass covered, as PANEL-23 does. **SKIN-4**, **SIM-15** and **LABEL-8**
  keep their sign-offs with updated step paths.
- **The strip-order case** reads the drawn tab buttons' labels (`__ka0sTabTipLabel`), so it pins
  what the player sees, `Master controls | Simulator | Skin`, rather than the schema partition alone.
  It was seen red with `settings/General.lua` put back to `HEAD`.

## Side findings left alone

- **D2** (Simulator is a one-row tab), **D6** (the one-row *Tooltip* subsection) and **D8** (*Text
  label > Font* against the *Text* naming) stay with upstream, as the proposal's section 7 and the
  approval say.
- **The library's `collectTabs`** gives a host tab its group's slot and ignores `before` for it, so
  D1 is held by declaration order alone (`02_PROPOSAL.md`, section 7). Already in the gap ledger.

## Ledger

| # | Step | Status | Commit |
|---|---|---|---|
| 1 | Plan (this file) | done | the rework commit |
| 2 | Rows: Simulator ahead of Skin; state-tab blocks reordered, *Bar* to *Fill* | done | the rework commit |
| 3 | Hooks: none move (no `afterGroup` on a moved group) | n/a | none |
| 4 | Duplicates: none | n/a | none |
| 5 | Words: Show spell name pointer, *Font color*, S3 tooltip, locale keys, file headers | done | the rework commit |
| 6 | Tests: `STRIP`, `SUBSECTIONS`, the degraded General case, the strip-order case, the pointer case, inventory and badge | done | the rework commit |
| 7 | Docs: settings-panel, module-map, ARCHITECTURE register row, smoke rows (PANEL-8, 9, 31, 34, 35; SKIN-4, SIM-15, LABEL-8) | done | the rework commit |
| 8 | Gate: luacheck 0/0, Retail and Forever runs 0 failed, seed tests | done | the rework commit |

## Smoke rows owed

PANEL-31 (General strip), PANEL-34 (the state tabs' block order and the pointer) and PANEL-35
(*Font color*) each owe a new sign-off.
