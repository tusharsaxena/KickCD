# Summary: LibKa0s v1.131.1 -> v1.132.0

- **Tag:** v1.131.1 -> v1.132.0 (local tag, commit `0c70eaf4`, not yet on origin). Base from `CLAUDE.md:44`, confirmed by the last payload commit `7fd125b` and by the payload matching the v1.131.1 extract. Step 0: ok.
- **Span bundle:** `docs/revendor/2026-12-13-v1.131.1-v1.131.1/` (one tag, v1.131.1, vendored in `7fd125b` with no bundle).
- **Minors moved:** SkinEUI 4 -> 5, WidgetsHeader 4 -> 5, WidgetsFramePick new at 1, OptionsTabs 18 -> 19, OptionsComposeMaster 2 -> 3, Perf 18 -> 19, Sim 8 -> 9; kit revision 74 -> 75. No file removed, no floor raised, no cross-major skew.
- **Free on the copy (class A):** the perf report's `client:` line and Forever's whole-name `who:` line; the reworded Lock frame preview sentence.
- **Contract blocker:** none.
- **Icons:** `LibKa0s icons:` kept (14 names). The prune printed `sounds none (no LibKa0s sounds: line); kept 0 file(s), removed 362`, the same undeclared set as before, so nothing under `media/` changed in git. No provenance split, no README credit change, no dead stub mirror, no README provenance line.
- **Copy:** `cp -r` of both payloads; `diff -r` of both against the extract was empty before the prune. No `Only in libs/LibKa0s` line, so nothing deleted by hand.
- **Adopted:** LibKa0s#138's check (`tests/test_sim_real_name.lua`): KickCD draws no player in test or sim, so no `SampleYou` swap was needed, and the suite keeps it so.
- **LibKa0s#135 KickCD rows:** RV130-1 done (Needs tails), KC-SD-1 done (quirks sections restored), KC-G48-1 already done upstream (WowAddonStandards STD-136).
- **Declined:** W.Fold/minimize, frame picker, muted tab, SkinEUI keys: all structural, no issue (03_DECISIONS).
- **Skipped or unreached:** nothing.

## Gates (final tree)
| luacheck | Retail | WoW Forever | Seeds |
|---|---|---|---|
| 0/0, 186 files | 2005 passed, 0 failed, 1 skipped (2006) | 1995 passed, 0 failed, 11 skipped (2006) | OK (56) |

Before this run: 1999 passed on Retail. Six new cases: four real-name and two Needs-tail (kit revision 75 adds no suite to this repo). No tool was skipped.
