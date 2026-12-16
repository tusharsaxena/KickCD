# Test and sim mode re-look, 2026-12-16: Phase 2b plan

Phase 2b of `/dev-copilot:wow-test-sim-mode-data` (dev-copilot 2.31.2), executing
[03_FIX_LIST.md](03_FIX_LIST.md) on `feat/2026-12-16-pre-release`. Files 01 to 03 are frozen from the
approval on; only the ledger below moves. Standard v2.134.0; Sim document 9.3.13.8 (LibKa0s v1.135.0).

## Approval

Recorded in 03_FIX_LIST.md → *Owner approval*: the owner's instruction of 2026-12-16 ("update test/sim
mode data (we'll be releasing changes soon) for all addons that support it"), applied by the run lead.
**Approved:** TS-1 to TS-5, every row on the focus (the fade, FF-2). **Deferred:** D-1 to D-4 (older,
unchanged features). The open decisions are 03_FIX_LIST.md's *Claude's calls*, kept as written apart
from the refinements below.

## The approved rows

| ID | Priority | Fix | Clients |
|---|---|---|---|
| TS-1 | P2 | A last `OnStop` step (d) in `modules/Sim.lua` finishes every grid and cast-bar fade-out the re-sync started (`NS.Fade.HideNow`), as a stand-down does; a live-fade case and SIM-31 | both |
| TS-2 | P3 | A fades-live block in `tests/test_sim_e2e.lua`: `miss` in the masked mode, `pull` under *Always*; SIM-30 | both |
| TS-3 | P3 | A Retail-pinned `Kit.secret` case: every masked fade step of the grid and the cast bar hands `SetAlphaFromBoolean` the same secret | Retail |
| TS-4 | P3 | A live-fade case in `tests/test_sim_checkbox.lua`: after `HidePanel`, `NS.IsSimMode` reads false while the panel still fades, and the page repaints at once; a SIM-30 step | both |
| TS-5 | P3 | Docs: README *Simulator*, `docs/scope.md`, `docs/testing.md`, the FADE intro's pointer to SIM-30, `docs/test-cases.md` and the README badge | both |

## Claude's calls made while executing

- **TS-1's cases live in `tests/test_sim_e2e.lua`, not `test_sim_session.lua`.** The stop has to meet
  a real scenario's cast (`pull`'s first), and the e2e suite already plays scenarios on the real
  engine; the fades-live block (TS-2) shares its helper (`withLiveFades`, 1 s each way, restored with
  `W.FadeMode(nil)` whatever happens).
- **Step (d) acts only on a fader that reads `Fading == "out"`,** through `PeekInstance`, so it builds
  no instance and leaves a fade-in to real data alone (03's call 1).
- **TS-2's `pull` case settles the idle bars first.** The target and focus steps re-evaluate the
  bars, which starts a fade-out of the empty bar; a cast meeting that fade-out reverses it from
  where it was (FD4), so the case finishes those fades before the first cast to assert a ramp from 0.
  The `miss` case asserts the mid-fade drop at the step after the flip, as 03 wrote it.

## Rows left for later

D-1 to D-4, as 03_FIX_LIST.md → *Deferred carry-overs* gives them, with its reasons. Upstream U-1 (the
step panel's close mark notifies the host late) and U-2 (the Sim document's relabeled entries) are the
library's, to be filed on LibKa0s.

## Ledger

| ID | Fix | Status | Commit |
|---|---|---|---|
| TS-1 | The stop finishes the fade-outs it started | done: the *Always* case red before step (d) (`the bar outlived the stop`); the masked-mode case a characterization, green before; SIM-31 added | 07f97ac |
| TS-2 | Fades-live `miss` and `pull` | done: two characterization cases (the fade is already right; no fix owed), each seen red under its mutant (scratch edits, reverted): the grid's fader attached without its `setAlpha` writer (`miss`: the grid at 0.5 half way through the uninterruptible cast's fade-in) and `Castbar:Start` showing with a plain `frame:Show()` (`pull`: no fade-in); no step count moved; SIM-30 added | e4bc1ae |
| TS-3 | Masked fade steps on `Kit.secret` | done: suite-only, Retail-pinned (`T.retailClient` + `T.typedSecrets`) in `tests/test_fade.lua`; a characterization (no fix owed), seen red under a `Compat.InterruptFlag` that coerces a secret (`flag and true or false`: `call 1 handed true`; a scratch edit, reverted); no smoke row (FADE-7 is the in-game check) | dce8b7c |
| TS-4 | The Sim mode box during the panel's fade-out | done: suite-only in `tests/test_sim_checkbox.lua`, both clients; a characterization (KickCD's logical read is already right; no fix owed), seen red under an `NS.IsSimMode` that reads the panel frame's `IsShown()` (a scratch edit, reverted; every instant-fade case stayed green under it); SIM-30 gains the close step. U-1 (the close mark's late notify) stays upstream | this commit |
| TS-5 | Docs, test-cases and badge | pending | |
