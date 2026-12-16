# Test and sim mode re-look: inventory (2026-12-16)

Phase 1 of `/dev-copilot:wow-test-sim-mode-data` (dev-copilot 2.31.2) on Ka0s KickCD, branch
`feat/2026-12-16-pre-release`, from `d6502ee` (the merge of `feat/2026-12-16-owner-feedback-r9`).
Read-only on addon code. Files 01 to 03 freeze at approval; a `04_PLAN.md` ledger is the only thing
that moves after.

**Why now.** The owner, 2026-12-16: "update test/sim mode data (we'll be releasing changes soon) for
all addons that support it". The release carries everything on `master` since the tag
`2.0.0-release`.

**Focus area: what the release adds.** From `git log 2.0.0-release..HEAD` and the feature commits'
diffs:

| Change | Commits | Player-visible | Earlier re-look |
|---|---|---|---|
| **KC-5 (KickCD#5):** the player's own items tracked beside the spells | `ae89207`, `e9efd64` | yes | `docs/test-sim/2026-12-14/`, executed (TS-1 to TS-7: the `item` scenario, its drivers, the stop's item reset, cases, SIM-27 to SIM-29) |
| **KC-35 (KickCD#35):** a large Text Label font grows up, never down into the grid | `fea380f` | yes | 2026-12-14, executed (TS-6, TS-8) |
| **RV-KC:** no real character name in test or sim (LibKa0s#138); *Needs* tails on Cast bar and Text label tooltips (LibKa0s#135) | `b3ac18e` | the tooltips only | 2026-12-14 §E (`tests/test_sim_real_name.lua`, SIM-26) |
| **FF-1 / FF-2 / FF-REV (LibKa0s#98):** the icon grids and cast bars fade in and out; the General page's **Window** tab (`general.fade`, `fadeIn`, `fadeOut`); the library's windows (the sim step panel among them) fade with it; the grid now holds its Master alpha after a visibility refresh; the grid starts hidden at build | `d924b8e`, `f08a42c`, `3572b4c` | yes | **none**: landed after 2026-12-14 |
| **FF-1:** the fold's own mode marker (WidgetsHeader 6) | `d924b8e` | no: KickCD builds no `W.Fold` (revendor 2026-12-15 candidate 4) | n/a |
| **R8B-RV1:** LibKa0s v1.135.0, a locked library window hides its resize grip | `89f1e6c` | the library's windows only; KickCD builds no grip (revendor 2026-12-16) | n/a |
| **R9-SMOKE:** smoke checks since the tag owner-marked passed | `2d7d3db` | no | n/a |

So the one release feature with no test/sim re-look is **the fade**. The focus rows below are the
fade's. KC-5 and KC-35 are re-checked against the 2026-12-14 bundle's result, not re-derived.

The command's rule holds: a focus narrows the matrix, never the inventory or the standards check.
Where nothing changed since 2026-12-14 the inventory says so and cites that bundle.

**Inputs**
- **Standard:** v2.134.0 (2026-12-16). Read from the sibling `../WowAddonStandards` checkout, which
  is clean and whose HEAD (`4d318fe`) equals `git ls-remote origin master`: `standards/STANDARDS.md`,
  then preview-mode and its neighbors through the Sections list (options-ui, launcher,
  slash-commands, skinning, standalone-windows, frame-layering, compat, clients, client-quirks,
  forever-quirks, events-frames-taint, localization, savedvariables, library-stack, testing,
  automated-tests, documentation, anti-patterns). Since 2026-12-14 (v2.132.0) three releases moved
  what this command checks: v2.133.0 (`41803bb`, preview-mode's *A display fades in and out*,
  standalone-windows' *Fading in and out*, options-ui-§24, anti-pattern #134, the fold's own mode
  marker) and v2.134.0 (`2d37881`, a locked window hides its grip).
- **Sim document:** `LibKa0s-Sim-1.0` at the vendored tag v1.135.0 (root `CLAUDE.md:44`), read with
  `git -C ../LibKa0s show v1.135.0:docs/api/Sim/version-9.3.13.8-docs.md`. It matches the vendored
  minors (`Sim.lua` 9, `SimTimeline.lua` 3, `SimPanel.lua` 13, `SimPanelRender.lua` 8). Its one
  change from 9.3.13.7 is *the step panel fades*: `ShowPanel`, `HidePanel`, the close mark and the
  toggle go through the fader for the descriptor's `addonName`, and `IsPanelShown` answers the
  logical state. The host contract (H1 to H10), the descriptor table and *Sample characters* are
  unchanged.
- **Clients:** `retail+forever` (`roster_clients.py KickCD`; TOC `## Interface: 120107, 16001`).
- **Ratified deviations:** `docs/ARCHITECTURE.md` → `## Documented deviations` has no row about the
  preview, the simulator, the sample data or the fade.
- **Earlier re-looks:** `docs/test-sim/2026-12-09/` and `docs/test-sim/2026-12-14/`, both executed,
  their ledgers closed. The newest release answer is still
  `docs/automated-tests/20261210-233344/ANALYSIS.md` → `## Preview and simulation data`:
  **Refreshed**, citing the 2026-12-09 bundle. 2026-12-14 deferred D-1 to D-4 (older features); they
  are carried forward in `03_FIX_LIST.md`.

KickCD still takes **the preview-mode exception**: unlocking is its preview, *Lock frame* is the
switch, and there is no test mode, no `test` verb and no test-mode marker. Its simulator is on
`LibKa0s-Sim-1.0`, and it refuses while the grids are unlocked (README.md:58).

## 1.1 What the addon draws (focus rows: the fade)

The whole addon's row list is `docs/test-sim/2026-12-09/01_INVENTORY.md` §1.1, plus the KC-5 and
KC-35 rows of `docs/test-sim/2026-12-14/01_INVENTORY.md` §1.1. Every surface there is unchanged in
what it draws; what the fade changed is **how each display arrives and leaves**.

### The seam (`core/FadeSetup.lua`)

- `NS.Fade.Register()` (`core/FadeSetup.lua:59`, called from `core/KickCD.lua:73`) registers the
  profile's `general` table as the `KickCD` fade owner, read at every show and hide.
- `NS.Fade.Attach(frame, spec)` (`:79`): one fader per display. `spec.alpha` is the resting alpha;
  `spec.setAlpha` routes every fade step through the display's own alpha writer, through a proxy
  (`:65-75`).
- `Show`, `Hide`, `HideNow` (`fader:Finish()` then `Hide`), `Shown` (logical), `Fading`, and
  `Masked()` (locked, in the `target_casting_interruptible` mode, `:129-133`).

### The two displays routed

- **The icon grid** (`modules/IconGrid.lua:629-636`). Built hidden; its fader rests at the Master
  alpha (`IconGrid.MasterAlpha`) and writes through `IconGrid._WriteAlpha`, which applies the secret
  interruptible mask when `Fade.Masked()` (`modules/IconGrid_Visibility.lua:104-113`).
  - `RefreshVisibility` (`:135-158`): a show fades in; a hide fades out, or goes at once
    (`HideNow`) in the masked mode.
  - `ApplyInterruptibilityMask` (`:120-123`) now writes the Master alpha, not 1 (the FADE-2 fix), and
    leaves the alpha alone while a fade runs.
  - `DisableUnit` (`IconGrid.lua:695-696`) fades out (at once when masked); a stand-down
    (`:732`) hides at once.
- **The cast bar** (`modules/Castbar_Frame.lua:357-366`). Built hidden; its fader rests at 1 and
  writes through `Castbar.ApplyVisibilityMask` (`modules/Castbar.lua:284-298`), which skips a write
  while a fade runs (`:285`).
  - `Start` (`:715-719`) fades in; `Stop` (`:726-742`) zeroes the bar's values and either shows the
    unlocked preview or calls `hideBar` (`:301-305`): a fade-out, or `HideNow` when masked. The
    name, icon and timer text are **not** cleared on a stop.
  - `ShowPreview` (`:782-783`) fades in; `DisableUnit` (`:840`) and the stand-down (`:916`).
- **Not routed (C8):** icons, glows, the unit label, the drag strips and the sim strips. They are
  children of a display and fade with it.

### Settings that change the fade

| Row | Path | Values that draw differently |
|---|---|---|
| *Fade windows and displays* (Window tab, `O.FadeRows`) | `general.fade` | on / off |
| *Fade-in duration (s)* | `general.fadeIn` | 0 (no fade) to 1, default 0.2 |
| *Fade-out duration (s)* | `general.fadeOut` | 0 to 1, default 0.2 |
| General visibility | `visibility` | the masked mode `target_casting_interruptible` (default: no fade-out, the mask on every fade step) against `always`, `in_combat`, `target_casting` (a fade both ways) |
| Master alpha | `alpha` | the grid's resting alpha |
| Lock frame | `locked` | unlocked is never masked |

### States per display

- **Fading in:** from hidden to the resting alpha (the grid's Master alpha; the bar's 1).
- **Fading out:** from the resting alpha to hidden, with the resting alpha put back.
- **Reversed:** a show during a fade-out comes back from the reached alpha without a hide.
- **0 s and the switch off:** at once, as before the fade.
- **Masked:** an uninterruptible cast's grid and bar stay at 0 for the whole fade-in; an
  interruptible cast ramps; the cast's end hides at once; a cast turning uninterruptible mid-fade
  drops to 0 at the next step.
- **A stand-down:** at once, no fade left running.
- **Retail combat:** the mask's flag is secret; every fade step hands it to `SetAlphaFromBoolean`
  through `Compat.InterruptFlag` (`core/Compat.lua:522-526`), never comparing it.

### Event-driven features of the focus, in the player's words

- A hostile cast starts and the grid and bar fade in (`UNIT_SPELLCAST_START`,
  `UNIT_SPELLCAST_CHANNEL_START`).
- The cast ends, is kicked or the target changes, and they fade out, or vanish at once in the
  interruptible-only mode (`UNIT_SPELLCAST_STOP`, `_INTERRUPTED`, `PLAYER_TARGET_CHANGED`).
- A shield goes up or breaks mid-cast, and the masked grid and bar drop to 0 or come up
  (`UNIT_SPELLCAST_NOT_INTERRUPTIBLE`, `_INTERRUPTIBLE`).
- Combat starts or ends under *In combat* visibility, and the grid fades in or out
  (`PLAYER_REGEN_DISABLED`, `_ENABLED`).
- The step panel fades in at every start and out at its close (the library's, Sim document
  9.3.13.8).

## 1.2 Inventory of test and sim data

Both discovery greps were run over tracked files outside `libs/`, `tests/_kit/` and `docs/`. They
found the same files as on 2026-12-14: `core/SimSetup.lua`, `modules/Sim{,Drivers,Scenario,Strip,World}.lua`,
`tests/sim_support.lua`, `tests/test_sim_*.lua`, `tests/test_sample_names.lua`, the mocks, and the
showcase captures (screenshots, not data). The fade added no data file and no scenario.

### A. Test mode

None (the preview-mode exception). Unchanged since 2026-12-09 §A.

### B. The unlock preview

Unchanged in mechanism. For the focus: `/kcd unlock` is a show, so each grid and the placeholder cast
bar **fade in** at the player's settings, at the Master alpha; `/kcd lock` fades them out (or keeps
them where the visibility rule shows them); a second toggle mid-fade reverses it (FADE-3). Unlocked
is never masked (`Fade.Masked()`), so the unlock preview cannot show the masked fade. The skin
picker's eye drives the same unlock (SKIN-4, amended by FF-2).

### C. The simulator

Unchanged since 2026-12-14 §C apart from the `item` scenario that bundle added:

- the seam (`core/SimSetup.lua`, `Unwrapped()` empty), the descriptor, the refusals
  (`modules/Sim.lua`), the three surfaces onto one handler, the pin (`close = "session"`);
- the world (`modules/SimWorld.lua`, 14 provided keys since TS-1);
- `SC.NAMES = { "pull", "boss", "miss", "leave", "item" }` (`modules/SimScenario.lua:324`), all on
  both clients.

| Scenario | Steps R / F | What it draws through the fader |
|---|---|---|
| `pull` | 14 / 14 | each cast's grid and bar arriving and leaving; in the masked mode the end of each cast at once |
| `boss` | 16 / 15 | the same, with a pushed-back cast |
| `miss` | 13 / 13 | step 3 an **uninterruptible** cast (masked: the grid and bar at 0 through the fade-in); step 5 the shield breaks (they come up); step 9 the shield goes up (at once to 0); step 11 the cast completes (gone at once in the masked mode) |
| `leave` | 9 / 9 | the same as `pull` |
| `item` | 11 / 11 | the grid held open by an 8 s channel while the item steps run |

**The stop** (`modules/Sim.lua:521-557`), in registration order: (a) the world is dropped; (a0) the
cyan strips hide (`SimStrip:Hide`); (a2) the watch unregisters; (b) the re-sync delivers
`PLAYER_TARGET_CHANGED`, `PLAYER_FOCUS_CHANGED`, the cooldown and bag events with the seam off;
(c) a simulated combat ends. **New with the fade:** in step (b) a bar or grid the real world no longer
shows goes through `Castbar:Stop` → `hideBar` or `RefreshVisibility` → `Fade.Hide`. Outside the
masked mode that is a **fade-out**, which starts after (a0) has already hidden the strip. A stop
during a simulated cast (`/kcd sim stop`, or the step panel's Stop) therefore leaves the cast bar
drawing the session's spell name and icon, its bar emptied, for up to the fade-out's length (0.2 s
by default, 1 s at most), with no strip. By code reading; no case drives it (every sim suite runs
the kit's instant fades).

No step and no scenario changed for the fade. The pace is `sim.stepDelay`, 1 s by default, so at the
default 0.2 s fades every fade ends before the next step; a player sees a mid-fade flip only by
clicking steps by hand or by setting the fades long.

### D. One-shot previews and showcases

Unchanged: the skin picker's preview drives the unlock. No `debug hold`. The showcase is screenshots.

### E. Sample people

Unchanged since 2026-12-14 §E (the party from `Sim.Sample()`; no person literal in shipped code,
`tests/test_sample_names.lua`; no real name, `tests/test_sim_real_name.lua`). The fade adds no
person.

### F. Suites (focus)

| Suite | What it pins | Red if the data stopped reaching the renderer? |
|---|---|---|
| `tests/test_fade.lua` (14 cases, the fader live and stepped by hand) | the Window tab rows and defaults (`:48`); the owner's config (`:68`); the grid's fade-in to Master alpha and fade-out (`:86`); a reversal (`:119`); 0 s and the switch off (`:145`); the Master alpha after a refresh (`:171`); the masked fade-in of an uninterruptible cast (`:184`) and of an interruptible one, its end at once (`:208`); the cast bar's fade both ways and reversal (`:236`); its masked fade-in (`:271`); a cast start (`:304`); locking the preview (`:320`); a unit off (`:339`); a stand-down (`:364`) | yes |
| every `test_sim_*` suite | runs under the kit's `LIBKA0S_FADE_MODE = "instant"`: every show and hide completes inside its call | no, for the fade: **no case plays a scenario with the fader live** |
| `tests/test_sim_checkbox.lua` | the Sim mode box against the panel and the session (`:112`, `:155`), instant fades | — |

**Gaps in the suites:**
- No case plays a scenario under live fades: not the masked `miss` steps, not a stop mid-fade.
- No case flips a cast's flag **during** a fade-in (`:184` and `:208` set the flag before the show).
- The masked fade cases feed a plain boolean flag (`casting(mocks, true)`, `test_fade.lua:37-44`).
  None hands the fade's writer a `Kit.secret` flag.

### G. Smoke rows (focus)

- **FADE-1 to FADE-10** (`docs/smoke-tests.md:2198-2251`), both clients, all owner-marked passed
  2026-12-16 (R9-SMOKE). FADE-7 checks the masked mode live, against a real dummy or boss. FADE-8
  checks the step panel's fade (`/kcd sim panel`), but not the Sim mode box during it.
- **No SIM row** mentions the fade. No row plays a scenario with long fades, and none stops a session
  mid-cast with the fade on.
- KC-5 and KC-35 rows (SIM-27 to SIM-29, SPELLS-25 to SPELLS-29, LABEL-18) are owner-marked passed
  2026-12-16.

### H. Docs

- **README.md:58,** the *Simulator* paragraph, names the five scenarios and says nothing of the fade.
  The README's *Fading* line (FF-2) says nothing of the simulator.
- **`docs/testing.md:230-240`** describes `tests/test_fade.lua` and the kit's instant mode.
- `docs/scope.md`, `docs/slash-dispatch.md`, `docs/debug.md`, `docs/module-map.md`
  (`core/FadeSetup.lua`): none links the fade and the simulator.
- `docs/ARCHITECTURE.md:370` registers `docs/test-sim/` in the Documentation map.

## 1.4 The client split (focus)

| | Retail | WoW Forever |
|---|---|---|
| The fader, the Window tab, the routing | the same code path | the same code path |
| The masked mode's flag | a secret in combat, through `SetAlphaFromBoolean` | plain (or nil, read false by `Compat.InterruptFlag`); the mask is `assumed`, not probed (`docs/forever-quirks.md:99`) |
| Scenarios | the five, all on both clients | the same |
| `tests/test_fade.lua` | 14 run | 14 run (none skipped) |

**Currency.** The fade adds no id to any data. No scenario changed, so the 2026-12-14 currency
check stands: the `item` scenario names no id, and its one printed id (`item:5512`) reaches no
client read.

## 1.5 Secret values and combat (focus)

| Path | Value secret in Retail combat | Case with a secret | Trap kind |
|---|---|---|---|
| Grid fade step → `_WriteAlpha` → `State.ApplyInterruptibleAlpha` → `SetAlphaFromBoolean` | `notInterruptible` | none on the fade path (`test_fade.lua:184`, `:208`, `:271` feed plain booleans) | a recording `SetAlphaFromBoolean` mock |
| Cast bar fade step → `ApplyVisibilityMask` → the same | `notInterruptible` | none on the fade path | the same |
| `Compat.InterruptFlag` | the flag | `tests/test_interrupt_flag.lua` (not through a fade) | `Kit.secret` |
| The fade's alpha, the Window tab values | none (settings and numbers) | n/a | n/a |

**The combat transition.** The library finishes every fade-out under way when combat starts
(standalone-windows, *Fading in and out*, the secure bullet). Neither display is protected, so both
fade both ways in combat. The simulator refuses combat and stops on real combat (unchanged), so no
session shows a Retail combat secret; the masked mode in a session runs on plain world booleans.

## 1.7 Baseline

Each gate ran once through `~/.claude/dev-copilot/bin/ka0s-bounded`, with output to the scratchpad:

| Gate | Result |
|---|---|
| `luacheck .` | 0 warnings / 0 errors in 190 files |
| `lua tests/run.lua` (Retail) | 2063 passed, 0 failed, 1 skipped (2064) |
| `KA0S_KIT_CLIENT=forever lua tests/run.lua` | 2053 passed, 0 failed, 11 skipped (2064) |

Green. Phase 2 does not wait on a red baseline.
