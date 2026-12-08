# Summary: LibKa0s v1.124.1 -> v1.129.0 (KickCD)

Item RV-KickCD of Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/` (M6).

- **Tag:** v1.124.1 -> v1.129.0. Base from the provenance line (`CLAUDE.md:44`), agreeing with the last payload commit `5f026c5`. Step 0: ok. No span bundle (3h empty), no base correction. Per-file minors: `01_DELTA.md` (46 files moved, 6 new, none removed, no skew, no floor rise). Kit 68 -> 72.
- **Blockers:** none (3g). Three degradation stubs owed new members for the kit's surface-parity gate, fixed in the re-vendor commit: Slash `PerfHeldLine` (through a new enUS key, not a second verbatim library copy), Options `SkinNoticeArm`, the Skin facade's `Escape`.
- **Icons:** `LibKa0s icons:` kept (14 names). The prune removed every undeclared icon and `media/sounds/callout` (362 files at the copy). README credits unchanged (Open Iconic, Phosphor). No provenance split, no dead stub mirror.
- **Class A:** the Skin tab note's 8 px gap (OptionsAppearance 8), the secret-number readers (Core 21, WidgetsDragHandle 19), kit 72's cheaper `__fire`.
- **Adopted:**
  - `ccf6119` the re-vendor (with the stub members);
  - `a835ecf` B1 `O.SkinNoticeArm` (mandated, LIB-PCS-25);
  - `0634cc2` B2 Sim `panel.onShown` (LIB-ABT-13);
  - `b4523c2` B3 Slash `isPerfHeld` (smoke SLASH-25).
- **Declined:** B4 to B14, C1 and C2 (13 rows in the run's `plan-data/declines/KickCD.md`, collated into `DECLINES.md`; no GitHub issue, owner ruling). The notable one is B4, Sim `panel.close = false`: it pins the idle panel too, so the composed session-only pin stays.
- **Skipped or unreached:** none.
- **Gates:** every commit ran `ka0s-bounded luacheck .` (0 warnings / 0 errors in 183 files), `ka0s-bounded lua tests/run.lua` and `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` (0 failed) and the seed tests (OK). Final: Retail 1979 passed, 0 failed, 1 skipped (1980); Forever 1969 passed, 0 failed, 11 skipped (1980). `docs/test-cases.md` regenerated and the README badge at 1979/1979.
