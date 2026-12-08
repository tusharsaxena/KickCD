# Test and sim mode re-look: inventory (2026-12-09)

Phase 1 of `/dev-copilot:wow-test-sim-mode-data` on Ka0s KickCD v1.5.0, branch
`feat/2026-12-09-addon-polish`. Read-only on addon code. This bundle is frozen after approval:
only `04_PLAN.md`'s ledger moves after that.

**Inputs**
- **Standard:** v2.128.0 (2026-12-08), fetched from raw GitHub (`standards/STANDARDS.md`, then
  preview-mode and its neighbors through the Sections list).
- **Sim document:** `LibKa0s-Sim-1.0` at the vendored tag v1.129.0, read from
  `git -C ../LibKa0s show v1.129.0:docs/api/Sim/version-7.3.12.5-docs.md`. That file matches the vendored
  `libs/LibKa0s/Sim.lua` minor 7 and `SimPanel.lua` minor 12.
- **Clients:** `retail+forever` (`## Interface: 120105, 16001`). Every table below has a Retail column
  and a Forever column.
- **Ratified deviations:** `docs/ARCHITECTURE.md` → `## Documented deviations` has no row about the
  preview, the simulator or the sample data.
- **Earlier re-looks:** no `docs/test-sim/` bundle exists. No `docs/automated-tests/<run>/ANALYSIS.md`
  has a `## Preview and simulation data` section: the newest run is `20261104-042110`, and
  `docs/audits/2026-12-08/05_EXECUTION_PLAN.md` says KickCD's next release is the first that owes the
  section. Nothing is carried forward as Deferred.

KickCD takes **the preview-mode exception**: unlocking is its preview, and *Lock frame* is the switch
(`docs/scope.md` *A separate test mode*; `settings/General.lua:28`; `core/LauncherSetup.lua:155`). So
it has no test mode, no *Test mode* row, no `test` verb and no test-mode marker. Its in-game
simulator, on `LibKa0s-Sim-1.0`, is the other half of this re-look.

## 1.1 What the addon draws

Rows are taken from the render code (`modules/`) and the settings schema (`docs/schema.md`,
`defaults/Profile.lua`), not from `docs/scope.md` or the smoke list. `02_COVERAGE.md` numbers every
row (G, V, C, L, D, SM, CH, DX, CB).

- **Icon grid, one per unit** (`KickCDIconGrid`, `KickCDIconGridFocus`; `modules/IconGrid*.lua`). It
  draws the player's own watched spells: the first is the primary icon, the rest are secondaries in
  a block of `secondaryRows` × `secondaryCols`.
  - **Amount:** no icons (kept at primary size so it can still be dragged, `IconGrid.lua:509-517`),
    one, typical, exactly full, and overflow (secondaries past the cap hidden, plus one chat warning,
    `IconGrid.lua:526-531`).
  - **Per-icon states:** ready, cooling (swipe and countdown text), the cooldown tint and alpha against
    the ready alpha, the GCD swipe and its suppression, the charges badge, the four ready-glow styles
    and their knobs under four triggers, usable or not (`Cooldowns.lua:178-197`), the border and
    zoom, and the hover tooltip (shown only while locked).
  - **Options that change rendering:** every `units.<unit>.icons.*` key in `docs/schema.md`,
    including the 13 anchors × 8 grow directions, sizes, gap, offsets, every color with its
    class-color companion, and the skin's font, border and color stand-ins.
- **Cast bar, one per unit** (`modules/Castbar*.lua`). Its states:
  - the unlocked placeholder (`Castbar.lua:734-765`);
  - an interruptible cast, an uninterruptible one, and a flip between them mid-cast;
  - a channel;
  - each way a cast ends: interrupted, completed, run out, failed, or the unit dead;
  - pushback (DELAYED / CHANNEL_UPDATE);
  - an empowered cast (Retail only, `Castbar.lua:115-136`);
  - a cast with no duration object, which is skipped.

  Its options: orientation, grow direction, size, `autoSize`, anchor mode (FREE / PRIMARY), icon
  position, spark, name and time show and position, `nameTruncate` (counted in UTF-8 characters),
  the font block, and the four per-state groups for interruptible and uninterruptible.
- **Text label, one per unit** (`modules/UnitLabel.lua`): show, text, attach (cast bar or grid),
  anchor, offsets, rotation, justify, font, shadow, color and class color.
- **Lock chrome:** each grid's drag handle and a free cast bar's drag strip, with the help mark,
  shown while unlocked (`IconGrid_Handle.lua`, `Castbar_Handle.lua`).
- **Visibility:** the addon-wide `visibility` mode (`always`, `in_combat`, `target_casting`,
  `target_casting_interruptible`), master scale and opacity, the per-unit enable, the stand-down.
  Unlocking overrides the mode (`IconGrid_Visibility.lua:67`, `Castbar.lua:256`).
- **The simulator's own surfaces:** the cyan sim strip on each HUD display a session plays on
  (`modules/SimStrip.lua`), the library's step panel (title `KickCD - SIM`), the `[sim]` chat
  narration, the refusal and stop lines, and the diagnostics `[Sim]` section.
- **Event-driven features, in the player's words:**
  - your kick or CC going on cooldown and coming back;
  - a charge spent and recharging;
  - the GCD a CC puts on your other spells;
  - an enemy starting a cast or channel, and the grid opening because of it;
  - the shield on a cast breaking, or coming up;
  - a cast interrupted, completed, run out, failed or pushed back;
  - a target or focus swap onto a cast already under way;
  - the target dying;
  - entering and leaving combat;
  - a talent, spec or pet change rebuilding the list.

## 1.2 Inventory of test and sim data

Discovery ran both of the command's greps over tracked files outside `libs/`, `tests/_kit/` and `docs/`.
The name grep found `core/SimSetup.lua`, `modules/Sim*.lua`, `tests/sim_support.lua`,
`tests/test_sim_*.lua`, `tests/test_sample_names.lua` and the mocks. The code grep found the sim
row, the launcher's `toggleSim` and the strip. No `Mock*` data file and no test-mode builder exist.

### A. Test mode

None. This is the preview-mode exception: `settings/General.lua:28` passes no `testModePath`, there is
no `/kcd test` verb, and `core/LauncherSetup.lua:155` declares no `isTestMode` / `toggleTestMode`.
The original TestMode module was removed at commit `59fb5c0` (`docs/scope.md`).

### B. The unlock preview

- **Switch:** `db.profile.locked`, through one writer, `setLocked` (`core/KickCD.lua:212-246`). The
  routes into it are `/kcd lock|unlock|toggle`, the launcher's *Locked* entry (`NS.ToggleLock`), the
  General → *Lock frame* row and the skin picker's eye (`NS.SetLocked`, SKIN-47).
- **What it draws:**
  - every enabled grid, whatever the visibility mode, holding the player's **real** list in its real
    cooldown state;
  - each cast bar as a static placeholder: a question-mark icon, the localized `KickCD castbar`, the
    time `0.0 / 0.0`, a half-filled bar, and the interruptible look only (`applyPreviewVisuals`,
    `Castbar.lua:576-586`);
  - the labels;
  - the drag handles.
- **Fed through the same render path:** the grid needs no sample, because its data is real. The cast
  bar runs `Reskin` and then overlays its placeholder fields.
- **Data set:** none, apart from the cast bar's three literals. The run is deterministic.
- **Re-locking** hides the placeholder (`Castbar:Stop`, `Castbar.lua:707-723`).
- **Exclusion:** `unlock` refuses while a session runs (`core/KickCD.lua:185-191`). Unlocking from the
  panel stops a session (`IconGrid.lua:855-868`). A start refuses while the grids are unlocked
  (`modules/Sim.lua`, the `unlocked` check).

### C. The simulator

- **Setup file:** `core/SimSetup.lua`, straight after `core/Compat.lua` and `core/CompatClient.lua`
  under a LOAD-BEARING TOC comment (`KickCD.toc:51-53`). It runs `Sim:NewSeam(NS.Compat, { pure = 11
  members, guarded = {} })`. KickCD sends nothing, so it guards nothing (design D6).
- **Descriptor** (`modules/Sim.lua:465-483`):
  - `name = "KickCD"`, `slash = "/kcd sim"`;
  - `deliver` → `NS.DeliverEvent`;
  - `isStoodDown`, `prepare`, `play`;
  - `refusal`, nine checks: stood down or perf, perf, unlocked, combat, instance, group, no unit, no
    spell, no durations;
  - `stepDelay` → `sim.stepDelay`, 0.5 to 10 s;
  - `stopText` (six reasons), `L.STARTED`;
  - `panel` (title, `stepLabel`, `stepTip`, `startTip`, `stopTip`, `anchorTo`, `onShown`, `check`).

  There is no `gate` (nothing settles) and no `close` (see the upstream items in `03_FIX_LIST.md`).
- **World:** `modules/SimWorld.lua`, with providers for 11 keys (`SimWorld.lua:355-359`):
  - cooldowns, charges and the GCD;
  - usable, which always answers usable, `SimWorld.lua:299-302`;
  - unit existence, hostility and death;
  - cast and channel info and their durations.

  Spell identity stays live (design D4).
- **Drivers** (`modules/SimDrivers.lua`): 14 step kinds. Combat, Setup, Target, Focus, CastStart,
  ChannelStart, Interruptible, Kick, PartyKick, Complete, Cc, Die, Leave and Expire each have a
  timeline step. The Interruptible kind's `interruptible = false` branch, the shield coming **up**, has
  no timeline step.
- **Scenarios** (`modules/SimScenario.lua:199-307`), listed on both clients:

| Scenario | Label (Retail / Forever) | Steps R / F | What it drives |
|---|---|---|---|
| `pull` | Mythic+ pull / Dungeon pull, several kickers | 14 / 14 | combat, target + focus casting together, a channel on the focus, your kick, three party kicks, the CC and its GCD, a death |
| `boss` | Boss kick rotation | 15 / 14 | Retail: `Setup` gives your kick 2 charges (2 → 1 → 0, recharge, expiry); Forever: no `Setup`, the second kick meets the first one's cooldown |
| `miss` | Kick on cooldown, uninterruptible cast | 11 / 11 | a shielded cast refusing a kick, the shield breaking, a kick landing, a cast completing, the kick coming back |
| `leave` | Party member leaves mid-pull | 9 / 9 | a roster update no handler reads, clearing the focus, a target swap onto a cast already under way |

  **Per client:** party kicks are Counter Shot 147362, Rebuke 96231, Counterspell 2139 and Pummel 6552
  on Retail, and Counterspell 2139 and Shield Bash 72 on Forever. Enemy casts are Shadow Bolt 686,
  Mind Flay 15407, Fear 5782, Drain Life 234153 and Chaos Bolt 116858 on Retail; Forever swaps in
  Drain Life 689 and Fireball 133. The off-GCD kick rule is per client (`Sim.lua` `Host.KickOffGcd`).
  No scenario errors on either client (`test_sim_e2e`, and `test_sim_clients` "all four stories play
  to their end").
- **Three surfaces, one handler:**
  - the `/kcd sim` row (`core/KickCD.lua:363-364`);
  - the launcher's *Sim mode* entry (`core/LauncherSetup.lua:161-162`);
  - the Master controls *Sim mode* box (`settings/General.lua:109-110`).

  All three go through `NS.IsSimMode` / `NS.ToggleSim` (`core/SimSetup.lua:131-153`).
- **Pinning:** the step panel is pinned only while a session runs, by hand (`Host.PinPanel` /
  `Host.UnpinPanel`, `modules/Sim.lua:377-415`).
- **Pace:** the story's times are scaled by the pace (`SimDrivers.lua` `D.Pace`).

### D. One-shot previews and showcases

- **The skin picker's preview:** a pick repaints the HUD live, and the picker's eye drives the unlock
  (`core/SkinSetup.lua:385`, SKIN-23 and SKIN-47). It uses no data of its own.
- No `debug hold` and no showcase.

### E. Sample people

- **The party:** `Sim.Sample()` rows whose class has a kick on the running client
  (`SimScenario.lua:80-109`). On Retail that is Samplehunter, Sampleblade, Mockflame and Mockshield,
  named by first name; on Forever, Mockflame Samplewick and Mockshield Sampleforge, named
  `First Surname`. Specs are named by the client from `specID` (`SimDrivers.lua` `member`). No crowd
  is used.
- **Without the library** the party is empty. KickCD keeps no copy of the rows (`SimScenario.lua:47-50`).
- **No person literal** sits in shipped code (`tests/test_sample_names.lua`), and there is no real
  realm or `Name-Realm` pair.
- **Enemy NPC names:** `Shadowcaster`, `Bonecaller` and `Hollow King` go through `NS.L`
  (`SimScenario.lua:135-142`, `locales/enUS.lua:332-337`). They are not people. The standard is
  silent on them (gap row 3).

### F. Suites

| Suite | What it pins | Red if the data stopped reaching the renderer? |
|---|---|---|
| `test_sim_seam` | `Unwrapped()` empty (H2), wrapped and pure keys, idle pass-through, stub parity, verb refused while disabled | n/a (seam) |
| `test_sim_world` | provider answers, expiry timers, GCD, charges, cast tuples on target and focus | yes: asserts the client positions the engine reads |
| `test_sim_session` | nine refusals, start, deliver, stop re-sync, `KickCDDB` byte-identical (H4), panel labels and tips, step delay | yes (the deliver case runs Cooldowns' handler) |
| `test_sim_drivers` | one case per step kind and branch | yes: asserts the events fired and the world |
| `test_sim_e2e` | the four scenarios end to end on the real engine; pace at 4 s | yes: asserts the grid, the badge and the cast bar state |
| `test_sim_clients` | the Forever party, enemies and kicks; the boss story per client; off-GCD per client; the four stories on a Forever Mage and Warrior | yes |
| `test_sim_interference` | real combat, world and group stops; profile and unlock stops; unlock, toggle and resetall refuse; disable stops first; diagnostics section | n/a (control flow) |
| `test_sim_marker` | the strip on each grid and on a free bar, stacking, hide with the grid, the library's level, stop, pinned panel | yes: asserts strips parented to and docked on the live frames |
| `test_sim_start_panel` | the panel on every start route (bare, start, typed after close, restart, panel Start, box, launcher), none on a refused start | yes |
| `test_sim_checkbox` | the Sim mode box's live state and acts, Reset all stops a session | n/a (control) |
| `test_sample_names` | no `Sample`/`Mock` person literal in shipped code; the scan is falsifiable | n/a |
| the unlock preview | `test_castbar_frame` (preview visuals), `test_icongrid_visibility` (unlocked bypass), `test_icongrid_handle` | yes |

### G. Smoke rows

All in `docs/smoke-tests.md` → `## SIM`, both clients.

- **Signed off:** SIM-1 to 9, 11, 13, 17 and 18.
- **Owed:**
  - SIM-10 is *not run*: SF-KC-1 changed the steps.
  - SIM-12 and SIM-19 are *not run*: AD-88-KC.
  - SIM-14's amendment is *pending*, and so is SIM-20.
  - SIM-15 and SIM-16 are *not run*.
  - SIM-21, SIM-22 and SIM-23 have a blank Result.
- **Unlock-preview rows:** STATE-6, 7 and 11, LABEL-16, LAYER-6, SKIN-47 and SKIN-48, GLYPH-1.

This command fills no Result.

### H. Docs

- **README.md:** the *Simulator* paragraph (line 45) and the FAQ row (line 117).
- **Other docs:** `docs/scope.md` (*A separate test mode*), `docs/slash-dispatch.md` (the sim row and
  its refusals), `docs/debug.md` (the `[Sim]` section), `docs/testing.md` (the sim suite table,
  lines 230-253), `docs/module-map.md`, `docs/ARCHITECTURE.md` (load order, the deliver path).
- **The documentation map** does not yet register `docs/test-sim/`. That is Phase 2b's step 6.

## 1.4 The client split

| | Retail | WoW Forever |
|---|---|---|
| Party | 4 kickers, first names | 2 kickers (the Mage and the Warrior), `First Surname` |
| `boss` | 2 kick charges (`Setup`) | no kick has charges (research CA 2): cooldown only |
| GCD on your kick | off on every kick | on, except Counterspell 2139 and Feral Charge 1238122 / 16979 |
| Empowered casts | routed (EMPOWER_*) | absent by declaration (`Castbar.lua:115-121`) |
| Secret values | in combat (client-quirks) | none modeled for the sim's paths |
| Spell ids | all 9 present in Retail DB2 12.1.5.70783 | all 7 present in Forever DB2 1.60.1.71037 |

**Currency.** Every id the scenarios name was checked offline against the frozen `SpellName.csv.gz`
of `docs/seed-research/2026-11-15-retail/raw/` and `docs/seed-research/2026-11-23-forever/raw/`. The
Retail table's 9 ids are all present in Retail. Of the Forever table's 7 ids, all are present in
Forever. Retail-only 147362, 96231, 234153 and 116858 are absent from Forever, which is why Forever
swaps them out. Those builds are the seed contract's frozen pins for the TOC's `120105` and `16001`
(clients, the section on validating seed data). No season content (dungeon list, item level) is
named: the `pull` is a generic Mythic+ pull on Retail and a dungeon pull on Forever.

## 1.5 Secret values and combat

The simulator refuses in combat (CHECKS), and real combat stops a session (`Host.WATCH`). Unlocking
carries no combat rule. No sim view can show a Retail combat secret: the providers answer plain
values. Per surface:

| Path | Value secret in Retail combat | Case with a secret | Trap kind |
|---|---|---|---|
| Cast bar per-state look | `notInterruptible` | `test_castbar_frame.lua:328-336`, `:483` | hand-rolled metatable (`__eq`, `__tostring`, `__concat`, `__len`) |
| Cast bar name truncation | spell name | `test_castbar_helpers.lua:140` | hand-rolled |
| Grid countdown | DurationObject getters | `test_icongrid_render.lua:316-331` | hand-rolled (`__eq`, `__lt`, `__le`, `__add`, `__tostring`) |
| Charges badge | charge count | `test_cooldowns.lua:341`, `test_icongrid_render.lua:187` | hand-rolled |
| Glow gate | interruptibility | `test_icongrid_glowgate.lua:103-142` | `issecretvalue` stub |
| Visibility mask | `notInterruptible` via `SetAlphaFromBoolean` | `test_state.lua:213-244` | hand-rolled |
| Spell texture | texture | `test_icongrid_buildlist.lua` | `issecretvalue` stub |

No case uses the kit's `Kit.secret` / `Kit.installSecretValue` (`tests/run.lua:537` exposes it; only
`tests/wow_mock_forever.lua` uses it). The hand-rolled traps miss indexing and calling, and some
miss arithmetic, all of which the kit traps.

**Combat transitions:**
- Real combat stopping a session: `test_sim_interference.lua:84`, SIM-6.
- A simulated combat edge through the seam: every scenario's `Combat` step (`SimDrivers` `DRIVERS.Combat`).
- The session's stop re-syncs, and ends a simulated combat unless real combat ended it
  (`test_sim_session.lua:286-322`).

**Restriction model:** none. KickCD sends nothing.

## 1.7 Baseline

Each gate ran once through `~/.claude/dev-copilot/bin/ka0s-bounded`, with output to the scratchpad:

| Gate | Result |
|---|---|
| `luacheck .` | 0 warnings / 0 errors in 183 files |
| `lua tests/run.lua` (Retail) | 1981 passed, 0 failed, 1 skipped (1982) |
| `KA0S_KIT_CLIENT=forever lua tests/run.lua` | 1971 passed, 0 failed, 11 skipped (1982) |
| `python3 -m unittest discover -s tools/seeds -p 'test_*.py'` | 56 tests OK |

Green. Phase 2 does not wait on a red baseline.
