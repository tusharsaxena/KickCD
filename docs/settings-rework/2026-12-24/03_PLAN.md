# Settings rework 2026-12-24: plan

Executed on the run's existing branch `feat/2026-12-24-settings-release` (the coverage run's), not a
`feat/<date>-settings-rework` branch: the rulings hand both items to this command inside one run.

## Approved layout

`02_PROPOSAL.md`, unchanged.

## Claude's calls

- **R-1.** Unit visibility's section is `general`, so the grid's and the cast bar's general branches
  re-evaluate visibility, as a General visibility change does. The label follows its grid (it is
  parented to it), so it needs nothing of its own.
- **R-2.** The mode is resolved per call through `NS.Units.VisibilityMode(unit)` where
  `profile.visibility` was read before (the grid's gate, the cast bar's gate and mask, `Fade.Masked`,
  the debug lines). Those reads are on cast, combat and config events and a fade's steps, never on the
  0.1 s ticker or the cast bar's `OnUpdate`, and the cost is one more table read beside the one already
  there. Not cached, because suites write `profile.visibility` directly; flagged for the owner against
  options-ui-§29 in case a fade step counts as a hot path.
- **R-3.** Frame strata is applied only when it differs from the frame's current strata (so the default
  makes no new call), then the band root's level is set again (frame-layering-§3). The label re-sets its
  own level on every CONFIG_CHANGED.
- **R-4.** *General visibility*'s tooltip gains one sentence naming the override: "A unit's own Unit
  visibility (Units > Icons > Visibility) can override it."

## Side findings left alone

- The ratified options-ui-§16 deviation row on *Annotations* describes three subsections; the tab now
  has four (Charges font, SC-2). The row is the owner's; left for the settings review.

## Ledger

| Step | Status | Commit |
|---|---|---|
| Rows (Advanced, Visibility) | done | PIL-BLD-KC: Advanced tab and unit visibility (SC-6, SC-8) |
| Words (locale, Defaults tooltip, General visibility tooltip) | done | same |
| Tests (strip pins, tab classification, linked Focus, layout guard, perf checks) | done | same |
| Docs (settings-panel, schema, smoke, testing, test-cases, badge) | done | same |
| Gate | done | same |
