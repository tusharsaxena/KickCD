# Execution plan: LibKa0s v1.124.1 -> v1.129.0 (KickCD)

One commit per adopted candidate, each behind the full gate (`ka0s-bounded luacheck .` 0/0, `ka0s-bounded lua tests/run.lua` and `KA0S_KIT_CLIENT=forever` green, the seed tests OK).

## B1: `O.SkinNoticeArm`
- Touches `core/SkinSetup.lua` (the notice block), `docs/ARCHITECTURE.md`, `docs/slash-dispatch.md`, `docs/testing.md`.
- Characterization first, against the host block: `tests/test_skin_notice.lua` gains, enabled and in combat, one retry however often the notice is asked; the retry claiming the notice once combat ends; a canceled retry asking nothing. All green before and after the swap. The existing KCD-1 / KCD-3 cases (stood down: no picker, record-only, no timer; the stand-down cancels the retry) hold too.
- Proof of the swap: a source case, no `NOTICE_RETRY` or `noticeTimer` left and `O.SkinNoticeArm(` called.
- No player-visible change, so no smoke row.

## B2: Sim `panel.onShown`
- Touches `modules/Sim.lua` (`PANEL.onShown`, `Host.WatchPanel` deleted), `docs/module-map.md`, `docs/settings-panel.md`, `docs/testing.md`.
- Characterization: the existing R7-SIM case in `tests/test_sim_checkbox.lua` (one repaint on the first show, one on the hide, one on the reopen; hooks laid once) is green before and after. New: a source case holding `modules/Sim.lua` to no `HookScript`.
- No player-visible change.

## B3: Slash `isPerfHeld`
- Touches `settings/Slash.lua` (descriptor), `core/LifecycleSetup.lua` (`NS.HOLD_PERF` off the library), `docs/slash-dispatch.md`, `docs/smoke-tests.md`.
- Test first in `tests/test_disabled.lua` (*PERF HOLD*): enabled, the perf hold alone, `/kcd unlock` answers one line equal to `PERF_HELD_LINE` (pinned with `Kit.assertLibraryConstant`), no disabled line, no SavedVariables write; both holds: the disabled line. Seen red before the change (the verb acted: `icon grid unlocked`).
- Player-visible: smoke SLASH-25 added (Result blank), SIM-5's perf bullet amended.
