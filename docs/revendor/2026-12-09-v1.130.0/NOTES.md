# Notes: gap-triage consumer items and the standards refresh (2026-12-09)

Written 2026-12-09 by the LG consumer pass of the 2026-12-09 addon polish (Ka0sAddonsCommonTasks
`docs/2026-12-09-ADDON_POLISH/GAPS.md`), on `feat/2026-12-09-addon-polish`, after standard v2.129.0
and LibKa0s v1.130.0. Nothing pushed, no GitHub write. This run's `docs/test-sim/2026-12-09/` (every
ledger row done, last in `c82c955`) and `docs/settings-rework/2026-12-09/` (Phase 2b landed in
`8cea666`) bundles are complete, so they are frozen (documentation-§3 from v2.129.0). This pass
records its outcomes here instead.

## Per-item outcome

Every GAPS cluster whose consumer list or member rows name KickCD, plus the *Late rows* table.

| Gap | Consumer note for this addon | Outcome |
|---|---|---|
| G-02 | No code change; the `sim.stepDelay` row and launcher entry are now endorsed. Re-check the host spec and confirm the library-absent sample path draws no named person | Done by the re-vendor (class A, `98452ef`, 05_SUMMARY). The refusal table in `docs/slash-dispatch.md` (*`/kcd sim` refusals*) already covers combat, an instance and a group on every surface. The library-absent path draws no named sample person. No doc here restates the old H7, H8 or C.11 text. |
| G-05 | Already conforms (one-row Simulator tab); close the gap row | Nothing owed. options-ui-§13's new exception and options-ui-§21's placement sentence describe `settings/General.lua`'s one-row *Simulator* tab as it stands. |
| G-11 | Pick up the composer's `default = false` on re-vendor | Nothing owed. KickCD is an unlock-is-preview host and has no Test mode row (05_SUMMARY, class A). |
| G-13 | TS-2: a section-following placeholder or a note naming `/kcd sim start miss`; record the choice under *Preview and simulation data* at the next release | The note was chosen and landed in `6523f9f` (TS-2): the Non-interruptible Bar color tooltip names `/kcd sim start miss`, which is preview-mode's Coverage SHOULD. No `unlock <state>` was added. The release record is owed at the **next release**: that run's `ANALYSIS.md`, under `## Preview and simulation data` (automated-tests-§5), names the choice. This pass bumps no version and records no run. |
| G-14 | Already compliant on localization; optionally check that Shadowcaster, Bonecaller and Hollow King are not names the game itself uses | Checked as far as client data reaches. The Retail `Creature` DB2 (wago.tools CSV, 23,493 rows, fetched 2026-12-09; a client-side subset of the game's creatures) has no creature named exactly any of the three. *Shadowcaster* appears only inside longer names (*Twilight Shadowcaster*, *Ogre Shadowcaster*), and *Bonecaller* and *Hollow King* not at all. The names stay as they are. A server-only creature cannot be ruled out from client data, and the SHOULD asks for no more. |
| G-21 | Re-vendor, pass `close = "session"`, delete `Host.PinPanel` / `Host.UnpinPanel` | Done by the re-vendor: `44743a8`. |
| G-23 | Add `docs/settings-rework/` to the Documentation map's out-of-scope sentence | Done by the re-vendor: `bac9870`. Kit revision 73 skips both stores, and there was no local waiver to retire. |
| G-28 | Already conforms; no change | Nothing owed. The Units page's Defaults tooltip (`settings/Grid.lua`) opens with the fixed sentence and adds the follow-on sentences options-ui-§13 now allows. |
| G-33 | No code change. Keep the label's Font tab, cite options-ui-§16, drop any deviation row or audit finding about the tab name | Done in this pass, comment only: the tab-strip comment in `settings/Label.lua` cites options-ui-§16's text-only surface clause (v2.129.0). There was no deviation row for it to drop (`docs/ARCHITECTURE.md` *Documented deviations* has none for the label). The audit bundles are frozen and keep their wording. |
| G-36 | Adopt `O.PageHeader{ layout = "List" }` for the Spells band | Done by the re-vendor: `2de9f1e`. |
| G-37 | Settings-page StaticPopup sweep (named in the cluster's sweep) | Done by the re-vendor: `08c934d`. |
| G-43 | Declined upstream; no consumers | Nothing owed. Skin stays last because `settings/General.lua` declares the Simulator group before the skin rows. The settings rework's strip-order case (`03_PLAN.md`, step 6) pins it. |
| G-02 (late row, joined) | Names AbsorbTracker only | Nothing owed beyond the G-02 row above. |
| G-48 (late row) | The simulator's test-mode refusal under the unlock-is-preview exception | Done in this pass, docs only. KickCD is an unlock-is-preview host. preview-mode (*The in-game simulator*, v2.129.0) now lets a session start and run while the display is unlocked, or lets a host whose unlocked view cannot give way refuse while unlocked, if its simulator spec says so. KickCD keeps the refusal (`modules/Sim.lua`, the `unlocked` check). Its unlocked view cannot give way: `Castbar:Stop` redraws the placeholder bar whenever the grids are unlocked (`modules/Castbar.lua`). `docs/slash-dispatch.md` (*`/kcd sim` refusals*) now says so, and adds that the `unlocked` stop is the other half of the same choice. The clause's sentence "Unlocking or re-locking during a session neither stops it nor restarts it" sits on the run-while-unlocked branch. Read alone, it would grade KickCD's stop as a deviation. That reading is side-findings row `KC-G48-1` (low). |

Also named in GAPS.md, but with nothing for KickCD: G-20 cites KickCD's `IconGrid:ApplyLock` only as a contrast for QuickComms. G-29's composer `needs` was declined at the re-vendor as `RV130-1`.

## Standards refresh (`/dev-copilot:wow-revendor-standards`, this repo only)

- Standard resolved: **v2.129.0, 2026-12-09**, fetched from the run branch
  (`https://raw.githubusercontent.com/tusharsaxena/WowAddonStandards/feat/2026-12-09-addon-polish`),
  because v2.129.0 is not on `master` yet. Fetched: `STANDARDS.md` and the 32 section files its
  Sections list links.
- 3a, the three-place reference: these already match documentation-§6, so nothing was edited. The TOC
  `## X-Standard:` URL is at `KickCD.toc:12`. The README badge at `README.md:6` is the bare image. The
  `CLAUDE.md` *Standards compliance (read first)* block keeps the stop-and-flag directive and the
  two-way classification. None of the three carries a version, and none should.
- 3b sweep: `grep -rEn '§[0-9]+\.[0-9]' . --exclude-dir=.git --exclude-dir=libs --exclude-dir=_kit
  --exclude-dir=audits --exclude-dir=reviews --exclude-dir=automated-tests` gives 6 hits. All 6
  cite the addon's own simulator design (`design-kc-sim §5.1-5.3`), not the standard:
  `docs/module-map.md:494-495`, `docs/testing.md:252`, `modules/SimDrivers.lua:2`,
  `modules/SimWorld.lua:3`, `tests/test_sim_drivers.lua:3`. Not touched. Range check: 172 distinct
  `filename-§N` citations outside `libs/`, `tests/_kit/` and the frozen audit, review and
  automated-test stores. Each was checked against its fetched file's `### N.` heading count, and none
  is out of range, malformed or for an unknown file. The one other match is the literal placeholder
  `filename-§N`.
- 3c: the root holds `README.md`, `CLAUDE.md` and `DEPENDENCIES.md` beside `LICENSE`. All of
  `docs/`'s required members are present, and no retired file exists.
- 3d: the roster Clients value is `retail+forever` (`roster_clients.py`). Both vendored blocks were
  already byte-identical to client-quirks and forever-quirks at v2.129.0, so each was only restamped
  from v2.127.0 to v2.129.0: `docs/midnight-quirks.md:5` and `docs/forever-quirks.md:5`. Nothing was
  pruned, nothing was misfiled, and no file is present that the Clients value does not call for.
- 3f: `docs/testing.md` and `docs/automated-tests/README.md` (*What gates at which checkpoint*)
  already name both checkpoints. The `docs/automated-tests/RESULTS.md` lead-in is runner-generated
  (`tests/_kit/run-automated-tests.sh`), so this sweep did not touch it. Any fix there comes from
  LibKa0s.
- 3g: `.gitattributes` carries the client pin `* text=auto eol=crlf`, both shebang carve-outs and the
  binary markings. The straggler count from the command's `git ls-files -z | xargs -0 sh -c ...`
  check is 0. No renormalization was run.
