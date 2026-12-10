# Analysis — 20261210-120710

- **Addon:** KickCD 1.5.0 (record schema 2, client interface 16001 — WoW Forever)
- **Record validated:** dump `addon` = `KickCD`, the repository this bundle sits in; dump `version` =
  `1.5.0`, matching `## Version: 1.5.0` at `KickCD.toc:5`; dump `schema` = 2, matching the vendored
  `libs/LibKa0s/Perf.lua:54` (`lib.SCHEMA = 2`); dump `interface` 16001 is the Forever half of the
  TOC's `## Interface: 120105, 16001` (`KickCD.toc:1`). Both arms have frames (6634 and 6455), so the
  delta was computed rather than zeroed. Every rounded figure in [`report.md`](report.md) reconciles
  with the four-decimal figure in [`dump.json`](dump.json): the arms (38.7 s / 171.4 fps / 5.83 ms,
  33.7 s / 191.6 fps / 5.22 ms, +0.61), and all eight bucket rows' calls, total ms, ms/s (`totalMs`
  over 38.6960 s) and max ms. The one row worth a word is `iconApply`'s max: the dump's `0.0595`
  prints as `0.059`, which is `%.3f` rounding a binary value just under 0.0595, not a mismatch.
  `dump.json` is byte-identical to the dump line in the paste. Nothing failed.
- **Captured:** 2026-12-10 12:07 local (the record's `timestamp` 1796884630, which is when the run
  finished), label `2026-12-10 12:05`
- **Who / where:** Traxex (realm blank in the record), level 48 Hunter (the record's `spec` reads
  `Hunter`; Forever has no talent specs) · Desolace (no subzone) · solo
- **Delta:** +0.61 ms/frame — **nominally above the 0.5 line, and not attributable to the addon**
  (see The arms)
- **Previous capture:** [20260909-014035](../20260909-014035/ANALYSIS.md)

## Headline

The first KickCD capture on WoW Forever, and the first on 1.5.0, which is also the first capture of
the post-KickCD#9 emit contract (`ee541b1`). The addon's bracketed code cost **2.145 ms per second of
combat** (83.0029 ms of Lua over a 38.696 s arm, [`dump.json`](dump.json)), **0.0125 ms of a
5.83 ms frame**, and 84% of that is the cooldown poll's two API-bound `PollSpell` calls per pass. The
run exercised the poll path and the icon grids but **never the cast path**: `castEvent` and `castTick`
never fired, so no hostile unit cast anything the addon saw, and `rebuildEmit` never fired either.
The +0.61 ms/frame delta is about 49 times what the buckets account for, on arms shorter than the
ones the floor was calibrated on, so it is the environment rather than a cost. Nothing here needs a
code change; the actionable gaps are about what the next run exercises.

## The arms

Both figures come from [`dump.json`](dump.json)'s `fps` block; the rounded forms are in
[`report.md`](report.md).

| Arm | Seconds | Frames | Avg fps | ms/frame |
|---|---|---|---|---|
| active (addon running) | 38.6960 | 6634 | 171.4389 | 5.8330 |
| suspended (addon inert) | 33.6910 | 6455 | 191.5942 | 5.2194 |
| **delta** (active − suspended) | +5.0050 | +179 | −20.1553 | **+0.6136** |

The magnitude clears the ~0.5 ms/frame line at which `performance-§8` says a delta starts to carry
information, so "unresolved" is not quite the word. "Not attributable" is, for three reasons:

1. **The buckets account for almost none of it.** The addon's Lua cost 0.0125 ms/frame in arm A
   (83.0029 ms over 6634 frames). The delta is about 49 times that. Whatever the 0.61 ms is, it is
   not the Lua the brackets cover, and those brackets cover every hot path the addon declares.
2. **The ±0.3 ms/frame floor was calibrated on 60–80 s arms.** These ran 38.7 s and 33.7 s, roughly
   half that, so the run-to-run spread here is wider by an amount no capture has measured. On these
   arms the 0.5 ms line is not a calibrated threshold, and a 0.61 reading sits too close to it to
   mean anything on its own. (On Forever, arms of this length are what the owner can get, so this
   is a property of every Forever capture rather than a flaw in this one.)
3. **The two previous captures read −0.17 and +0.04 ms/frame**, both with the grids live. A cost
   that appears only on one client and one run is more likely the fight.

The one thing suspend removes that the buckets cannot see is the engine's cost of drawing the grids.
The post-run diagnostics (taken after the run, with debug turned on at 12:07:11; they are not
capture output) report `visibility=always`, a non-default mode (the default is
`target_casting_interruptible`, `settings/General.lua:92`), so both grids were on screen for the
whole of arm A with two active icons each, and the latch hid them for arm B
(`modules/IconGrid_Visibility.lua:64`). Four icons with cooldown swipes are not a credible
0.6 ms/frame, so this is a possibility, not an explanation. At 171–192 fps the frame is short, and
any fixed per-frame engine cost weighs more against it than it did at the previous capture's 72 fps.

The arms differ by 12.9% in length (B shorter) and ran 15 s apart. The suspended arm was faster, so
the sign is not backwards; the magnitude is the problem.

## The buckets — what the addon actually cost

Every figure from [`dump.json`](dump.json)'s `buckets`; `ms/s` is `totalMs` over the **active** arm's
38.6960 s, as [`report.md`](report.md) computes it. Buckets nest — **do not sum the column**.

| Bucket | Calls | Total ms | ms/s | Max ms | Parent |
|---|---|---|---|---|---|
| `spellPoll` | 735 | 77.2968 | 1.9975 | 0.2837 | none declared — a root (`core/PerfSetup.lua:104`) |
| `pollSpell` | 1470 | 69.3368 | 1.7918 | 0.1937 | declares `within: spellPoll`, `observedWithin: spellPoll` — **observed** |
| `stateEmit` | 6 | 0.3300 | 0.0085 | 0.0943 | declares `within: spellPoll`, `observedWithin: spellPoll` — **observed** |
| `spellState` | 6 | 0.2936 | 0.0076 | 0.0869 | declares `within: stateEmit`, `observedWithin: stateEmit` — **observed** |
| `iconApply` | 12 | 0.2608 | 0.0067 | 0.0595 | declares `within: spellState`, `observedWithin: spellState` — **observed** |
| `cdText` | 44 | 5.5651 | 0.1438 | 0.2257 | none declared — a root (`core/PerfSetup.lua:109`) |
| `glowGate` | 5 | 0.0700 | 0.0018 | 0.0187 | none declared — a root (`core/PerfSetup.lua:111`) |
| `visibility` | 7 | 0.0710 | 0.0018 | 0.0161 | none declared — a root (`core/PerfSetup.lua:112`) |
| `castEvent` | — | — | — | — | declared at `core/PerfSetup.lua:110`, **absent: never fired** |
| `castTick` | — | — | — | — | declared at `core/PerfSetup.lua:113`, **absent: never fired** |
| `rebuildEmit` | — | — | — | — | declared at `core/PerfSetup.lua:114`, **absent: never fired** |

**Total accounted cost: 2.145 ms per second of combat**: 83.0029 ms of Lua across the four roots that
fired (`spellPoll` + `cdText` + `glowGate` + `visibility`) over 38.6960 s. That is 0.0125 ms per frame
against a 5.8330 ms frame, or 0.21%. The four nested buckets are not added: each was observed inside
its declared parent, and no bucket carries `observedMixed`.

**The root sum is exact here, not a bound.** Two things could have made it one, and neither happened:

- `glowGate` and `visibility` run inside `castEvent` on one of their call sites
  (`modules/IconGrid_Visibility.lua:138-146`), which is why neither declares a parent
  (`core/PerfSetup.lua:164-175`). `castEvent` never fired, so in this run the two never overlapped
  another root.
- `observedWithin` alone does not prove every call was nested. `Perf.Note` ignores a nil
  `parentKey` (`libs/LibKa0s/Perf.lua:705`), so an unbracketed caller would add calls silently
  without setting `observedMixed`: `Cooldowns:Rebuild` polls with no parent
  (`modules/Cooldowns.lua:362`), and `Icon:Apply`'s other two callers pass none
  (`modules/IconGrid_Render.lua:868-872`). The **counts** close that gap: `pollSpell` is exactly
  2 × 735 `spellPoll` passes, and `iconApply` is exactly 2 × 6 `spellState` calls, so every call
  ran inside its parent. `rebuildEmit` never firing agrees: no Rebuild ran in the window.

The ratios that survive a change of combat duration:

- **2.000 `PollSpell` calls per pass**: two watched spells. The post-run diagnostics list four entries
  on this hunter's list, two of them (Scatter Shot, War Stomp) unlearned, so only Intimidation and
  Freezing Trap were in the watched set.
- **18.99 poll passes per second, 0.111 per frame.** `Cooldowns:Refresh` (`modules/Cooldowns.lua:576`)
  runs from a zero-delay coalescer (`modules/Cooldowns.lua:667`) fed by `SPELL_UPDATE_COOLDOWN`,
  `_USABLE` and `_CHARGES` (`modules/Cooldowns.lua:612-614`), so one pass per frame in which the client
  fired any of them.
- **0.1052 ms per pass**, of which 0.0943 ms is the two `PollSpell` calls (**0.0472 ms each**) and
  **0.0104 ms is the bare loop** (`spellPoll − pollSpell − stateEmit` = 7.6300 ms over 735 passes),
  the split `stateEmit` was added to make possible (`core/PerfSetup.lua:140-156`). `PollSpell`'s cost
  is the API round-trips in `buildSpellState`; there is no Lua slack in it to take.
- **0.0082 emits per pass** (6 / 735): one `SPELL_STATE` publish per ~122 passes. This is the KickCD#9
  contract working: `StateChanged` (`modules/Cooldowns.lua:306`) emits only on a material change
  (ready, isActive, handle presence, plain charges; `MaterialChange` at `modules/Cooldowns.lua:261`),
  where 1.2.1 re-emitted every spell parked on a cooldown on every pass.
- **2.000 icon applies per state change** (12 / 6): two grids enabled, target and focus, each holding
  an icon for the changed spell (`modules/IconGrid.lua:829-853`).
- **Per publish:** 0.0550 ms in `stateEmit`, of which 0.0489 ms is the subscriber `spellState`, which
  in turn holds two `iconApply` calls at 0.0217 ms each. Dispatch plus payload table is 0.0061 ms per
  emit. Six samples.
- **`cdText`: 44 ticks, 1.14 per second, 0.1265 ms per tick, 0.2257 ms worst.** The shared ticker
  (`modules/IconGrid_Ticker.lua:182-208`, a `C_Timer.NewTicker(0.1)` at `:217`) runs only while an
  icon is on a cooldown and cancels itself when the set empties. 44 ticks is about 4.4 s of ticker
  life in a 38.7 s arm, so a watched spell was on cooldown for only a small part of the fight. Since
  KickCD#9 this bucket times the whole time-varying render (curves and text, the comment at
  `modules/IconGrid_Ticker.lua:178-181`), not only the text it timed in 1.2.1.
- **`glowGate` 5 calls (0.0140 ms each), `visibility` 7 calls (0.0101 ms each).** With `castEvent`
  silent, these came from the other call sites. Five target or focus swaps would give five of each
  (`OnTargetChanged` / `OnFocusChanged`, `modules/IconGrid_Visibility.lua:152-170`), and one combat
  edge would add two `visibility` calls and no glow (`OnCombatStateChanged`,
  `modules/IconGrid.lua:984`, once per enabled grid). The counts are consistent with that; the record
  cannot confirm it.
- **Worst single call anywhere: 0.2837 ms** (`spellPoll`), 4.9% of one 5.83 ms frame.

### What the run did not exercise

- **The cast path: `castEvent` and `castTick` never fired.** `IconGrid:OnUnitCastEvent`
  (`modules/IconGrid_Visibility.lua:138`) runs on `UNIT_SPELLCAST_*` for the target and focus units,
  and the cast bar's `onUpdate` (`modules/Castbar.lua:524`) runs only while a cast is up. The
  post-run diagnostics say the cast bars were enabled for target and focus, so the silence says the
  mobs in both arms cast nothing the addon saw. The interrupt half of an interrupt tracker is
  unmeasured on Forever.
- **The glow triggers.** The post-run diagnostics report glow triggers set to `never`, so
  `glowGate`'s five calls are the gate's own reads (`modules/IconGrid_Visibility.lua:266-286`), and
  no LibCustomGlow start or stop was ever reached.
- **A Rebuild.** `rebuildEmit` absent: no `SPELLS_CHANGED`, `TRAIT_CONFIG_UPDATED` or Forever
  `UPDATE_SHAPESHIFT_FORM` reached the addon while the probe was on.
- **Visibility gating.** With `visibility=always` (post-run diagnostics), `shouldBeVisible` returns at
  `modules/IconGrid_Visibility.lua:79` for every call and the default mode's hostile-cast check never
  ran.

## What the capture did not hold constant

From the context block and run log in [`report.md`](report.md):

- **Arm length.** A ran 38.696 s, B ran 33.691 s, 12.9% shorter. Both are about half the 60–80 s the
  resolution floor was measured on.
- **The pulls.** Nothing ties the two arms to the same mob. A 15 s gap separates them (`Experiment A
  ENDED` 12:06:08, `Experiment B RECORDING` 12:06:23), with the suspend landing at 12:06:21.
- **No `/reload` and no zone change.** One `run started` banner and no world transition in the log.
  The `where:` line is taken once, at 12:05:17, so arm B's zone is inferred from the absence of a
  transition.
- **Solo, open world, both arms.** Desolace is a quiet zone, which is what `performance-§7` asks for,
  but it is not a training dummy on a fixed rotation.
- **The suspend is clean in the log.** `addon SUSPENDED — inert` before arm B armed and `addon
  RESUMED — events and frames restored` before the save. The brackets record in both windows
  (`P.on` is set at each window's open, `libs/LibKa0s/PerfSampler.lua:228`), and `dump.json` carries
  one aggregate `buckets` object for the run, so "arm B contributed nothing" is the latch's design
  (`Cooldowns:Suspend` drops every registration, `modules/Cooldowns.lua:689`) rather than something
  this record shows.
- **Debug logging was off during the run.** Every line in the run is `[Perf]`; the post-run notes put
  the debug toggle at 12:07:11, after the report. That matches the previous capture, so the
  console-state confound named in 20260909-014035 does not apply between these two.
- **Non-default settings.** `visibility=always` kept both grids drawn through arm A. The record does
  not carry settings, so this is known only from the post-run diagnostics.

## What moved

Compared against [20260909-014035](../20260909-014035/dump.json) on `ms/s` and per-call ratios. This
comparison is **weak**, and the table should be read with that in mind: different client (Forever
16001 against Retail 120100), different addon version (1.5.0 against 1.2.1, with the KickCD#9 emit
contract `ee541b1`, the `stateEmit` bracket and observed nesting `70b17b1`, and `rebuildEmit` `3ae30cf`
all landing between them), different class (hunter against Protection paladin), solo against a party
of five, two watched spells against three, and 171 fps against 72.

| Figure | 20260909 | 20261210 | Movement |
|---|---|---|---|
| Accounted cost (roots) | 3.674 ms/s | 2.145 ms/s | −42% |
| `spellPoll` ms/s | 3.134 | 1.998 | −36% |
| poll passes per second | 12.06 | 18.99 | +58% |
| poll passes per frame | 0.167 | 0.111 | −33% |
| ms per poll pass | 0.2599 | 0.1052 | −60% |
| `PollSpell` calls per pass | 3.025 | 2.000 | watched spells 3 → 2 |
| ms per `PollSpell` | 0.0406 | 0.0472 | +16% |
| emits per pass | 1.963 | 0.0082 | the KickCD#9 contract |
| icon applies per state change | 2.030 | 2.000 | units unchanged: target + focus |
| ms per `spellState` | 0.0508 | 0.0489 | −4% |
| ms per `iconApply` | 0.0228 | 0.0217 | −5% |
| `cdText` ticks per second | 8.53 | 1.14 | far less time on cooldown |
| ms per `cdText` tick | 0.0441 | 0.1265 | bucket scope changed; not comparable |
| ms per `visibility` | 0.0265 | 0.0101 | −62% |
| worst `spellPoll` | 9.6400 ms | 0.2837 ms | −97% |

- **The fall in poll cost is the emit contract, not the client.** 1.2.1 re-emitted about two spells on
  every pass and each emit fanned out into two applies, all inside `spellPoll`. Now a pass almost
  never emits, so a pass is two polls and a 0.0104 ms loop. The nearest 1.2.1 equivalent of that loop
  (`spellPoll − pollSpell − spellState`, since `stateEmit` did not exist) was 0.0374 ms per pass, and
  it still carried the publish dispatch and payload allocation of nearly two emits.
- **`PollSpell` itself got 16% dearer per call**, on a different client's API. That is the one figure
  here that is mostly like-for-like (same function, same lookups), and it moved only a little.
- **The per-apply and per-handler costs held** (`iconApply` −5%, `spellState` −4%) across two clients
  and four versions, though now on 12 and 6 samples.
- **The 9.64 ms outlier did not recur.** That is one capture without it, on different code and a
  different client, not evidence that the cause is gone. `stateEmit`'s worst call here is 0.0943 ms.
- **`cdText`'s per-tick cost cannot be compared**: since KickCD#9 the bucket times the whole
  time-varying render (`core/PerfSetup.lua:109`). This is its first reading under the new scope, on
  44 ticks.
- **`castEvent` and `castTick` fired in 20260909 and are absent here**, so the cast path has no
  Forever reading at all to compare.
- **20260909's actions:** Action 1 (instrument the outlier) is **closed**: `70b17b1` added
  `stateEmit` and declared `glowGate`, both of which fired here. Action 2 (thread `parentKey`) is
  **closed**: all four nested buckets are observed in this record. Action 3 (training dummy, solo,
  known console state) is **partly met**: solo and console off, but open-world mobs rather than a
  dummy. Action 4 (bump `## Interface`) is **closed**: the TOC now reads `120105, 16001`.

## Actions

1. **Take a capture where the mobs cast.** `castEvent` and `castTick` never fired, so neither the
   cast-event handler (`modules/IconGrid_Visibility.lua:138`) nor the cast bar's per-frame
   `onUpdate` (`modules/Castbar.lua:524`) has a Forever reading. Pull caster mobs during both arms,
   with the cast bars enabled as they were here. Until then the store has no in-game evidence for the
   addon's interrupt path on Forever. **New here.**
2. **Put a long cooldown inside arm A.** `cdText` ran 44 ticks, about 4.4 s of ticker life in a
   38.7 s arm. Casting Intimidation or Freezing Trap early in the arm would give the post-KickCD#9
   ticker (`modules/IconGrid_Ticker.lua:182`) a steady-state reading rather than a few seconds'
   worth. **New here.**
3. **Name the non-default settings in the run label.** The record does not carry settings, and this
   run's `visibility=always` and glow triggers `never` are known only from diagnostics taken after it.
   `/kcd perf start <label>` can say it (for example `forever-hunter-always-noglow`), so the next
   reader does not need the paste's notes. **New here.**
4. **Take a Retail capture on 1.5.0.** The only Retail captures are on 1.2.1, before the KickCD#9
   emit contract, so the −60% per-pass drop above cannot yet be separated from the change of client.
   A Retail run on the current code would settle it. **New here.**
5. **Only if a later Forever capture repeats a delta above 0.5 ms/frame with buckets this small, look
   at the grids' draw cost under `visibility=always`.** The grids are the only thing suspend removes
   that the buckets cannot see. Not recommended on this evidence, because the two earlier captures
   showed no such delta with the grids live. **New here.**
6. **Keep watching `spellPoll`'s `maxMs`.** 20260909's 9.64 ms pass did not recur, and `stateEmit` now
   splits publish from loop, so a repeat would be locatable. Carried forward from 20260909's Action 1,
   whose instrumentation half is done.

**Baseline for Forever (poll path and grids, no cast path):** 2.145 ms/s accounted cost, 0.1052 ms
per poll pass, 0.0472 ms per `PollSpell`, 0.0104 ms bare loop per pass, 0.0082 emits per pass,
0.1265 ms per `cdText` tick, 0.2837 ms worst call.
