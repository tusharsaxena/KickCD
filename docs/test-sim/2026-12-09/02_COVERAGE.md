# Test and sim mode re-look: coverage matrix and standards check (2026-12-09)

**Marks.**

| Mark | Meaning |
|---|---|
| `U` | The unlock preview draws the state on demand. |
| `U(real)` | The unlock preview draws the state, but only when the player's own list or settings produce it. The grid has no placeholder data: it is the real list. |
| `S:<scenario>#<step>` | A scenario step drives the state. |
| `K:<file>` | A headless case covers the state. |
| `M:<ID>` | A smoke row checks the state in game. |
| `—` | Not covered. |
| `n/a` | Cannot apply. |

KickCD has no test mode (the preview-mode exception), so there is no `T` column, and no showcase, so
there is no `P`. The **Class** column buckets each row for the totals: **VIS** (`U` or `S`), **K**
(K or M only), **—**, **n/a**, given as Retail / Forever where the two differ.

Step numbers are 1-based positions in the Retail timeline. On Forever, `boss` has no `Setup` step,
so its numbers shift down by one.

## Icon grid (G), per unit

| # | Feature or state | U | S | K | M | Class |
|---|---|---|---|---|---|---|
| G1 | Ready icons, the typical list | U | S:all | K:test_icongrid_buildlist | M:GRID-1 | VIS |
| G2 | No usable spell: the grid kept at primary size | U(real) | (the start is refused: `no spell`) | K:test_icongrid_layout_pass, K:test_sim_session | M:CAST-16 | VIS |
| G3 | One icon (primary only) | U(real) | — | K:test_icongrid_layout | | VIS |
| G4 | Exactly full (rows × cols) | U(real) | — | K:test_icongrid_layout | | VIS |
| G5 | Overflow: secondaries hidden, one chat warning | U(real) | — | K:test_icongrid_layout_pass:140 | M:GRID-2 | VIS |
| G6 | Your kick cooling: swipe and countdown | — | S:pull#6, S:boss#7, S:miss#6 | K:test_sim_e2e | M:SIM-10 | VIS |
| G7 | Your CC cooling | — | S:pull#12 | K:test_sim_e2e | M:SIM-10 | VIS |
| G8 | Cooldown tint and alpha against ready alpha; class-color tint | U (ready side) | S:pull#6 | K:test_icongrid_curves | | VIS |
| G9 | Countdown past a minute | — | S:pull#12 at a step delay of 2.5 s or more (30 s × pace) | K:test_icongrid_render | | VIS |
| G10 | The GCD a CC puts on other icons; `suppressGCDSwipe` | — | S:pull#12 | K:test_icongrid_gcd_classify, K:test_sim_clients | M:SIM-10 | VIS |
| G11 | Charges badge 2 → 1 → 0, recharge, back to 2 | — | S:boss#1, #7, #11, #12 (Retail) | K:test_sim_e2e | M:SIM-11 | VIS / n/a (no kick with charges on Forever) |
| G12 | Off cooldown but unusable (no resource, pet away): not drawn ready | — | — (`P.IsSpellUsable` always answers usable, `SimWorld.lua:299-302`) | — | | — |
| G13 | Ready glow, trigger `always` | U | S:all | K:test_icongrid_glow_knobs | | VIS |
| G14 | Ready glow, trigger `target_casting` | — | S:pull#4 | K:test_icongrid_glowgate | M:GRID-18 | VIS |
| G15 | Ready glow, trigger `target_casting_interruptible`: on for an interruptible cast, off for a shielded one | — | S:pull#4, S:miss#3, S:miss#5 | K:test_icongrid_glowgate | | VIS |
| G16 | Glow styles (button, proc, pixel, autocast) and their knobs | U (with `always`) | S | K:test_icongrid_glow_knobs | | VIS |
| G17 | Sizes, gap, zoom, border, 13 anchors × 8 grow directions | U | S | K:test_icongrid_layout | | VIS |
| G18 | Hover tooltip (locked only) | — | S (a session is always locked) | K:test_icongrid_handle | | VIS |
| G19 | A pet spell hidden until the pet is out | U(real) | n/a (design D4: spell identity stays live) | K:test_icongrid_buildlist | | VIS |
| G20 | A talent or spec change rebuilds the list | U(real) | n/a (design D4) | K:test_cooldowns_refresh | M:SPELLS | VIS |

## Visibility (V)

| # | Feature or state | U | S | K | M | Class |
|---|---|---|---|---|---|---|
| V1 | `always` | U | S:all | K:test_icongrid_visibility | M:STATE | VIS |
| V2 | `in_combat` | — | S:all#1 (the simulated combat edge) | K:test_icongrid_visibility | | VIS |
| V3 | `target_casting` | — | S:pull#4 | K:test_icongrid_visibility | M:SIM-10 | VIS |
| V4 | `target_casting_interruptible` masks a shielded cast | — | S:miss#3 | K:test_state | M:SIM-2 | VIS |
| V5 | A friendly caster does not open the grid | — | — (the world has `hostile = false`, `SimWorld.lua:85-95`; no step uses it) | K:test_state | M:SIM-2 | K |
| V6 | Master scale and opacity | U | S | K:test_icongrid_apply | | VIS |
| V7 | A unit disabled (Focus off) | U | S | K:test_sim_marker:259 | M:SIM-12 | VIS |
| V8 | The addon stood down | n/a (it draws nothing) | (the start is refused) | K:test_disabled | | n/a |
| V9 | Unlocked overrides the mode | U | n/a | K:test_icongrid_visibility | M:STATE-11 | VIS |

## Cast bar (C), per unit

| # | Feature or state | U | S | K | M | Class |
|---|---|---|---|---|---|---|
| C1 | The placeholder: `?` icon, `KickCD castbar`, `0.0 / 0.0`, half fill | U | n/a | K:test_castbar_frame | M:STATE-7 | VIS |
| C2 | An interruptible cast filling, the spark, the time | — | S:pull#4 | K:test_sim_e2e | M:SIM-10 | VIS |
| C3 | **The uninterruptible look** (bar, background, border, name color) | — (the placeholder draws the interruptible look alone, `Castbar.lua:576-586`) | S:miss#3 | K:test_castbar_frame | M:SIM-11 | VIS (only in a session) |
| C4 | The shield breaks mid-cast | — | S:miss#5 | K:test_sim_e2e | M:SIM-11 | VIS |
| C5 | The shield comes up mid-cast (NOT_INTERRUPTIBLE) | — | — (the driver branch exists, `SimDrivers` `DRIVERS.Interruptible`; no step) | — | | — |
| C6 | A channel draining | — | S:pull#8, S:boss#8 | K:test_sim_e2e | M:SIM-14 | VIS |
| C7 | Interrupted by your kick or a party kick | — | S:pull#6, #7 | K:test_sim_e2e | M:SIM-14 | VIS |
| C8 | Completed, and run out on time | — | S:miss#9; every cast's end timer | K:test_sim_e2e | M:SIM-16 | VIS |
| C9 | Pushback (DELAYED / CHANNEL_UPDATE) | — | — | — (no case drives `OnCastDelayed`) | | — |
| C10 | A failed cast (FAILED) | — | — (the same `OnCastStop` handler as STOP, `Castbar.lua:125`) | — | | — |
| C11 | An empowered cast | — | — | K:test_sim_clients ("Cast routes") | M:CAST-14 | K / n/a (Forever declares no EMPOWER route) |
| C12 | A target swap onto a cast under way | — | S:leave#7 | K:test_sim_e2e:410 | M:SIM-12 | VIS |
| C13 | Target and focus casting at once | — | S:pull#5 | K:test_sim_e2e | M:SIM-14 | VIS |
| C14 | The target dies: the bar and the unit clear | — | S:pull#13 | K:test_sim_drivers | | VIS |
| C15 | Name and time shown or hidden, positions, offsets, font block | U | S | K:test_castbar_frame | | VIS |
| C16 | A long name truncated (UTF-8) | U (only when `nameTruncate` < 14) | — (the casts have short names) | K:test_castbar_helpers | M:LOC | VIS |
| C17 | Orientation, grow direction, size, `autoSize`, FREE / PRIMARY, icon position | U | S | K:test_castbar_skin | M:CAST | VIS |
| C18 | Class-colored name text | U (`NS.ClassStandIn`) | S | K:test_class_color_follow | M:LABEL-16 | VIS |
| C19 | A cast with no duration object is skipped | — | — | K:test_castbar_frame:237 | | K |
| C20 | An unknown or uncached spell (no name) | — | — | — | | — |

## Text label (L), per unit

| # | Feature or state | U | S | K | M | Class |
|---|---|---|---|---|---|---|
| L1 | Text, show, per unit | U | S | K:test_unitlabel | M:LABEL | VIS |
| L2 | Attach, anchor, offsets, rotation, justify, font | U | S | K:test_unitlabel_apply | M:LABEL | VIS |
| L3 | The class color | U (`NS.ClassStandIn`) | S | K:test_unitlabel_apply | M:LABEL-16 | VIS |
| L4 | Long or non-ASCII text | U(real: the player types it) | — | K:test_unitlabel | | VIS |

## Lock chrome (D)

| # | Feature or state | U | S | K | M | Class |
|---|---|---|---|---|---|---|
| D1 | Drag handles on the grid and on a free cast bar, the help mark | U | n/a (a session is locked) | K:test_icongrid_handle | M:LAYER-6, M:GLYPH-1 | VIS |

## Sim marker and step panel (SM)

| # | Feature or state | U | S | K | M | Class |
|---|---|---|---|---|---|---|
| SM1 | The cyan strip on each enabled grid | n/a | S:all | K:test_sim_marker:117 | M:SIM-12, M:SIM-23 | VIS |
| SM2 | The strip on a free cast bar | n/a | S (with FREE set) | K:test_sim_marker:208 | M:SIM-19 | VIS |
| SM3 | The strip flips under the display at the screen's top | n/a | S (with the grid placed at the top) | K (the library's docking) | M:SIM-19, M:SIM-23 | VIS |
| SM4 | The strip hides with its grid between casts; the panel stays | n/a | S:pull (with `target_casting`) | K:test_sim_marker:244 | M:SIM-12 | VIS |
| SM5 | The step panel on every start route | n/a | S | K:test_sim_start_panel | M:SIM-21 | VIS |
| SM6 | The panel pinned while running; the close mark back when idle | n/a | S | K:test_sim_marker:307-349 | M:SIM-13 | VIS |
| SM7 | Step labels name the real spells; step tooltips | n/a | S | K:test_sim_session:378, :396 | M:SIM-4 | VIS |

## Chat and narration (CH)

| # | Feature or state | U | S | K | M | Class |
|---|---|---|---|---|---|---|
| CH1 | `[sim]` lines, the refused branches included (no cast, uninterruptible, on cooldown) | n/a | S:miss#4, #8 | K:test_sim_drivers | M:SIM-16 | VIS |
| CH2 | Each start refusal, one line | n/a | — | K:test_sim_session:144 | M:SIM-5 | K |
| CH3 | Each stop line (combat, world, group, profile, unlocked, stand-down) | n/a | — | K:test_sim_interference | M:SIM-6, 7, 8 | K |
| CH4 | Retail party names: first name, spec in the client's words | n/a | S:pull#7, #9, #11, S:leave#5 | K:test_sim_clients | M:SIM-20, M:SIM-22 | VIS / n/a |
| CH5 | Forever party names: `First Surname`, Counterspell and Shield Bash | n/a | S:pull (Forever) | K:test_sim_clients | M:SIM-22 | n/a / VIS |

## Diagnostics (DX)

| # | Feature or state | U | S | K | M | Class |
|---|---|---|---|---|---|---|
| DX1 | The `[Sim]` section, idle and running | n/a | — | K:test_sim_interference:278 | M:SIM-9 | K |

## Combat and secret values (CB)

| # | Feature or state | U | S | K | M | Class |
|---|---|---|---|---|---|---|
| CB1 | Real combat stops a session | n/a | — | K:test_sim_interference:84 | M:SIM-6 | K |
| CB2 | The simulated combat edge (`in_combat`, the stop's REGEN_ENABLED) | n/a | S:all#1, last step | K:test_sim_session:310-322 | | VIS |
| CB3 | Secret `notInterruptible` on the cast bar | n/a | n/a | K:test_castbar_frame:328 (hand-rolled trap) | M:COMBAT | K / n/a |
| CB4 | Secret DurationObject getters in the countdown | n/a | n/a | K:test_icongrid_render:316 (hand-rolled) | | K / n/a |
| CB5 | Secret charge counts | n/a | n/a | K:test_cooldowns:341, K:test_icongrid_render:187 | | K / n/a |
| CB6 | Secret interruptibility in the glow gate | n/a | n/a | K:test_icongrid_glowgate:103 | | K / n/a |
| CB7 | Secret visibility mask (`SetAlphaFromBoolean`) | n/a | n/a | K:test_state:244, K:test_castbar_frame:483 | | K / n/a |
| CB8 | A secret cast name through truncation | n/a | n/a | K:test_castbar_helpers:140 | | K / n/a |
| CB9 | A secret spell texture skipped | n/a | n/a | K:test_icongrid_buildlist | | K / n/a |

## Totals

| | Rows | VIS (`U`/`S`) | of which `U(real)` only | K only | `—` | n/a |
|---|---|---|---|---|---|---|
| Retail | 76 | 55 | 7 (G2-G5, G19, G20, L4) | 14 | 5 (G12, C5, C9, C10, C20) | 2 |
| WoW Forever | 76 | 54 | 7 | 6 | 5 (G12, C5, C9, C10, C20) | 11 |

## Event-driven features with no scenario step

| Feature | Step that would exercise it, or why not |
|---|---|
| A cast pushed back (DELAYED, CHANNEL_UPDATE) | A new `Delay` step kind: lengthen the held cast and fire the event on every unit showing it. Fits `boss` ("the Hollow King's cast is pushed back"). TS-3. |
| The shield coming **up** mid-cast | The existing `Interruptible` kind with `interruptible = false`, added to `miss`. TS-4. |
| An empowered cast (Retail) | Needs the channel tuple to carry the empowered positions and an EMPOWER_* step kind. Retail only. TS-5. |
| A friendly caster | A `Target` step onto an enemy added with `hostile = false`. TS-6. |
| Off cooldown but unusable | A world flag answered by `P.IsSpellUsable` and a step that clears it. TS-7. |
| A failed cast | Not proposed: it reaches `OnCastStop`, the same handler `S:miss#9` and every end timer already drive (`Castbar.lua:125`). |
| A talent, spec or pet change | Not a scenario: design D4 keeps the player's class, spec, list and spell identity live, so the world cannot change them. The unlocked grid shows the result once the player makes the change (G19, G20). |
| A real group roster change | `S:leave#5` delivers a simulated GROUP_ROSTER_UPDATE for fidelity. KickCD has no handler for it (`SimDrivers` `DRIVERS.Leave`). |

## Standards check (standard v2.128.0)

preview-mode has no numbered subsections, so it is cited by heading. Neighbors are cited as `filename-§N`.

### preview-mode, the test mode

| Rule | Finding |
|---|---|
| preview-mode, the **exception** (unlocking is the preview, *Lock frame* is the switch, no *Test mode* row or `test` verb) | **Compliant.** `docs/scope.md`, `settings/General.lua:28`, `core/LauncherSetup.lua:155`. |
| preview-mode, the **marker** (anti-patterns #97, #118) | **Not applicable.** The rule covers the explicit test mode only, and the exception applies. |
| preview-mode, cleared on **re-lock** | **Compliant.** `Castbar:Stop` hides the placeholder when locked (`Castbar.lua:715-722`), and the grids go back to the visibility mode (`IconGrid_Visibility.lua:67`). |
| preview-mode, the **same render path** (SHOULD) | **Compliant.** The grid draws the real list. The placeholder runs `Reskin` and overlays its fields. |
| preview-mode, the launcher drives the same switch; launcher-§2 | **Compliant.** The *Locked* entry is `NS.ToggleLock`. |
| preview-mode, the skin picker enters the mode; skinning-§10 | **Compliant.** The eye is `NS.SetLocked` (SKIN-47, SKIN-48). |

### preview-mode, the in-game simulator

| Rule | Finding |
|---|---|
| Built on `LibKa0s-Sim-1.0` | **Compliant.** `core/SimSetup.lua:102`, `modules/Sim.lua:465`. |
| Compat routing; `Unwrapped()` asserted empty (H1, H2) | **Compliant.** `test_sim_seam.lua:67`. The TOC slot carries a LOAD-BEARING comment (`KickCD.toc:51-53`). |
| Refusals: stood down (slash-commands-§7), test mode (here, unlocked), combat, instance, group | **Compliant.** Nine CHECKS (`modules/Sim.lua`), each pinned (`test_sim_session.lua:144-192`). A refused box tick leaves the box unticked (`test_sim_start_panel.lua:152`). |
| MUST NOT send, act on a real player, or write SavedVariables | **Compliant.** `guarded = {}` because KickCD sends nothing; `KickCDDB` stays byte-identical (`test_sim_session.lua:334`). |
| Leaves the addon as it was at stop | **Compliant.** Five `OnStop` steps and a re-sync through `DeliverForCleanup` (`modules/Sim.lua:491-524`); timers through `sim:After` (`SimWorld.lua:49`). |
| Marks the session: the step panel on screen for the whole session; the cyan strip on each HUD display, docked by the library (v2.110.0) | **Compliant.** `modules/SimStrip.lua:95-98` (`W.DockTestStrip`); the panel is pinned while running (`test_sim_marker.lua:307-349`). The pin reaches the library's private `closeButton`: upstream item U-1, gap row 2. |
| The step panel on **every** start route (anti-pattern #126; binds at LibKa0s v1.113.0, vendored v1.129.0) | **Compliant.** `test_sim_start_panel.lua:69-152`. |
| Three surfaces onto one handler, the *Sim mode* box (anti-pattern #112); options-ui-§15 *Sim mode* beside *Lock frame* where there is no *Test mode*; launcher-§2 | **Compliant.** `core/SimSetup.lua:131-153`, `test_sim_checkbox.lua`. |
| Host members off the library instance (C.4) | **Compliant.** `NS.SimHost`, `NS.SimSeam`; `session.simCombat` sits on the session table. |
| Sim document host contract **H5**: "Destructive host commands (a purge, a reset, a delete) refuse while a session is active" | **Finding (TS-1).** `/kcd resetall` refuses (`core/KickCD.lua:677-678`). `/kcd spells reset`, `/kcd spells resetall` and the Spells page's Defaults popup (`KICKCD_RESET_SPELLS`) do not (`core/KickCD.lua:944-990`). |
| H8: a `sim` section in diagnostics, a `Sim` debug tag | **Compliant.** `test_sim_interference.lua:278`; the descriptor's `debug`. |
| H10: the panel position is session-only | **Compliant.** The descriptor passes no `store`. |

### preview-mode, the sample characters

| Rule | Finding |
|---|---|
| Rules 1 to 5 (binding since the sample adoption, AD-87-KC) | **Compliant** for every person. Retail uses `Name-Realm` rows with `specID`; Forever uses `First Surname` with no realm. Specs are named by the client (`SimDrivers` `member`). Names never pass through `NS.L`. |
| Rule 6, every name from the library (anti-pattern #128; binds at LibKa0s v1.113.0, vendored) | **Compliant.** `Sim.Sample()` only, no copy (`SimScenario.lua:80-85`); `test_sample_names.lua` asserts no person literal outside `tests/`. |
| Enemy NPC names through `NS.L` | **Standard is silent** (gap row 3). Not graded. |

### preview-mode, *Kept current at every release*

| Count | Finding |
|---|---|
| **Coverage** | The matrix above: 5 `—` rows, each with a fix row or a reason. |
| **Currency** | Every spell id exists on the client that draws it, at the frozen builds that pin the TOC's interfaces (01_INVENTORY 1.4). No season content is named. |
| **Fidelity** | No step sets an option or drives a control. Every field the drivers write is read by a provider the engine calls (`test_sim_world`). Every scenario plays to its end headless on both clients (`test_sim_e2e`, `test_sim_clients`). The placeholder's fields are all still read (`ShowPreview`). |
| **The release record** | No `## Preview and simulation data` section exists yet. KickCD's next release is the first that owes one (automated-tests-§5). `/dev-copilot:bump-version` asks Step 1b's question; this bundle is the evidence. |

### Neighbors

| Rule | Finding |
|---|---|
| slash-commands-§2, §7, §8: `sim` a feature verb refused while disabled; `lock` / `unlock` / `toggle` refused while disabled | **Compliant.** `NS.FEATURE_VERBS` (`core/KickCD.lua:448`), `test_sim_seam.lua:165`. |
| events-frames-taint-§11: sends under the simulator | **Not applicable.** KickCD sends nothing. |
| localization: new labels through the locale table, names never | **Compliant.** Every step label and line goes through `NS.L`; the party names are data. |
| savedvariables: session-only stores | **Compliant.** The world lives on `NS.SimHost`, and the Sim mode box is session state. |
| testing-§15: bounded runner; the case inventory and badge | **Compliant.** The baseline is green on both clients. |
| documentation: `docs/test-sim/` in the Documentation map | **Owed in Phase 2b** (step 6), registered once as a repo-own frozen store. |
