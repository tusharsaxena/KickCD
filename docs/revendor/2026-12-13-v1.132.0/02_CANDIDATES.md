# Candidates: LibKa0s v1.131.1 -> v1.132.0

Sources: `git -C ../LibKa0s log --oneline v1.131.1..v1.132.0` (ten commits, 01_DELTA 3a), the tag's `CHANGELOG.md` block `## v1.132.0 — 2026-12-13`, and the moved majors' API documents at the tag (`docs/api/Options/version-41.5.48.4.7.2.9.19.3.2.4.22.3.13.7.5.8.8.13.3.1.2.5.2-docs.md`, `docs/api/Widgets/version-32.4.7.19.3.8.8.8.5.2.3.1-docs.md`, `docs/api/Skin/version-19.1.28.11.20.19.2.1.21.1.5.10-docs.md`, `docs/api/Sim/version-9.3.13.7-docs.md`, `docs/api/Perf/version-19.1.1.14-docs.md`, `docs/api/testkit/version-75-docs.md`). No contract blocker (01_DELTA 3g).

## Class A: reached KickCD on the re-vendor alone (delivered, not offered)

1. **Perf minor 19, the `client:` line (LK-136, LibKa0s#136).** Every capture records `context.client`, and `/kcd perf report` leads its context with `client:`; on Forever `who:` names the whole character. KickCD's perf harness (`core/PerfSetup.lua`) reaches it through the library's own verbs. Smoke DIAG-50.
2. **OptionsComposeMaster minor 3, the Lock frame preview sentence (LK-135).** KickCD passes `lockIsPreview = true`; its Lock frame tooltip now reads the reworded sentence. KickCD's unlocked view is placeholder content, so the new "or your own content" clause is true of it too (the first branch).

## Class B: host change required

1. **Sim minor 9 + kit revision 75, the sample "you" (LK-138, LibKa0s#138).** The run's brief asks every roster addon to draw `Sim.SampleYouAs(nil, <real classFile>, <real spec>)` wherever test or sim would name the player, and to wrap those fixtures in `T.assertNoRealName`. Roster grep over `core modules settings locales defaults tests` for `UnitName("player")`, `UnitFullName`, `GetRealmName`, `GetNormalizedRealmName`, `CharacterKey`, `RealmKey`: the only player-name read is `core/CompatClient.lua`'s `UnitCharacterName` stub, called by `Compat.DebugInterrupt` (`core/Compat.lua:624`) and `modules/Castbar_Debug.lua:87`, both debug dumps of the REAL client for a target or focus unit, not test or sim drawing. `CharacterKey`/`RealmKey` appear only in `tests/test_surface_parity.lua:285` as unwired names. The unlocked preview is placeholder icons, a static bar and the label's own text; the simulator's party and enemies are the library's sample people. **Nothing draws the player in test or sim, so there is nothing to swap.** The kit's check is still worth adopting as a guard.
2. **WidgetsHeader 5 (`spec.minimize`, `W.Fold`).** KickCD's windows are library windows (console, copy, perf, step panel) and HUD strips; none is a host window with a minimize control. Not applicable.
3. **WidgetsFramePick 1.** KickCD anchors its cast bar to its own grid or frees it; it attaches to no foreign frame. Not applicable.
4. **OptionsTabs 19 (`muted`).** KickCD has no section switch whose tab should gray. Not applicable.
5. **SkinEUI 5 (`borderInset`/`hover`).** KickCD passes neither to `S.Checkbox`. Not applicable.

## Class C: whole-module adoption

None: no major is new in this range.
