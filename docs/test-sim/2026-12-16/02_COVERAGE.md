# Test and sim mode re-look: coverage and standards check (2026-12-16)

The matrix for the focus area: the fade (FF-1, FF-2, FF-REV; LibKa0s#98), the one release change since
`2.0.0-release` with no earlier re-look. KC-5 and KC-35 are re-checked against the 2026-12-14 result
at the end. The rest of the addon's matrix is `docs/test-sim/2026-12-09/02_COVERAGE.md`.

The marks follow the command:

| Mark | Meaning |
|---|---|
| `T` | test mode (none in KickCD) |
| `U` | the unlock preview |
| `S:<scenario>#<step>` | a scenario step |
| `S:any` | every scenario, at the setting the row names |
| `S:click` | a scenario step, but only when the player clicks steps by hand inside a fade (the default pace of 1 s outlasts the default 0.2 s fade) |
| `K:<file>:<line>` | a headless case only |
| `M:<ID>` | a smoke row |
| `—` | not covered |
| `n/a` | does not apply |

Columns: **U** the unlock preview, **S** the five scenarios, **K** the suites, **M** smoke. Retail and
WoW Forever are the same unless a cell says otherwise. Every `K` below is `tests/test_fade.lua` unless
named; every sim suite runs instant fades.

## The fade (FF-2)

| # | Row | U | S | K | M |
|---|---|---|---|---|---|
| FD1 | The Window tab: three rows, defaults on / 0.2 / 0.2, the sliders disable with the box | n/a: the settings canvas is not a display | n/a | `K::48`, `:68` | `M:FADE-1` |
| FD2 | The grid fades in to its Master alpha | U (`/kcd unlock`) | S:any (a cast's start) | `K::86` | `M:FADE-2` |
| FD3 | The grid fades out (a non-masked visibility) | U (`/kcd lock` under *In combat*, out of combat) | S:any (the closing `combat(false)` step under *In combat*) | `K::86` | `M:FADE-2` |
| FD4 | A show during a fade-out reverses it, no blink | U (unlock, lock, unlock) | S:click | `K::119`, `:236` | `M:FADE-3`, `M:FADE-6` |
| FD5 | 0 s, and the switch off: at once | U | S:any | `K::145` | `M:FADE-4`, `M:FADE-5` |
| FD6 | The grid holds its Master alpha after a visibility refresh (the FADE-2 fix) | U | S:any | `K::171` | `M:FADE-2` |
| FD7 | Masked: an uninterruptible cast's grid stays at 0 through the fade-in | n/a: unlocked is never masked | S:miss#3 | `K::184` (plain flag) | `M:FADE-7` |
| FD8 | Masked: an interruptible cast fades in; the cast's end hides at once | n/a | S:pull, S:miss#5, #7, #11 | `K::208` | `M:FADE-7` |
| FD9 | Masked: a cast turning uninterruptible **mid-fade** drops to 0 at the next step | n/a | S:click (miss#9 inside a fade-in) | — (no case flips the flag during a fade) | `M:FADE-7` |
| FD10 | The cast bar fades in on a cast, out after it, and a new cast reverses the fade-out | U (the placeholder bar) | S:any under a non-masked visibility | `K::236`, `:304` | `M:FADE-6` |
| FD11 | Masked: an uninterruptible cast's bar stays at 0 through the fade-in | n/a | S:miss#3 | `K::271` (plain flag) | `M:FADE-7` |
| FD12 | Locking an idle unlocked bar fades its preview out | U | n/a: a session refuses while unlocked | `K::320` | `M:FADE-6` |
| FD13 | A unit switched off fades its grid and bar out | U | n/a: a settings act, not an event | `K::339` | `M:FADE-10` |
| FD14 | A stand-down hides at once, no fade left running | U | n/a: a stand-down stops a session and refuses a start | `K::364` | `M:FADE-9` |
| FD15 | The step panel fades in at every start and out at its close (the library's) | n/a | S:any (every start) | the library's suite | `M:FADE-8` |
| FD16 | **The stop:** a display the real world no longer shows leaves at the stop | n/a | S:any stopped mid-cast: **wrong** outside the masked mode, the bar fades out drawing the session's spell after its strip is gone (01 §C) | — | — |
| FD17 | Retail combat: every masked fade step hands the secret flag through untouched | n/a: no combat state unlocked | n/a: a session refuses combat | `K::184`, `:271` (plain booleans, not `Kit.secret`) | `M:FADE-7` |
| FD18 | The Sim mode box reads the panel's logical state during its fade-out | n/a | S:any (close the idle panel) | `K:test_sim_checkbox.lua:155` (instant fades) | `M:FADE-8` (the Debug console box only) |

FD17 is Retail only; on WoW Forever it is `n/a` (no secrets).

## Totals

| | Rows | Seen through `U` / `S` | of which `S:click` only | Headless or smoke only | Wrong | n/a |
|---|---|---|---|---|---|---|
| Retail | 18 | 15 (FD2-FD15, FD18) | 1 (FD9) | 1 (FD17) | 1 (FD16) | 1 (FD1) |
| WoW Forever | 18 | 15 | 1 | 0 | 1 | 2 (FD1, FD17) |

**Reading it.** The fade is player-visible almost everywhere it can be: the unlock preview draws the
grid and the placeholder bar fading at the player's settings, and every scenario plays through the
fader because a session drives the real engine. What is missing is the **pairing**: no case plays a
scenario with the fader live, so a sim-only break (a step that writes alpha while a fade owns it, a
stop that leaves a fade running) would pass every suite; no smoke row asks the player to watch the
masked mode in `miss`, which is the one place a player can see FD7 and FD9 on demand; and one row is
wrong today (FD16).

## Event-driven features of the focus with no scenario step

None is missing a step: a cast's start and end, a shield going up or breaking, and combat's start and
end are already steps in `pull`, `boss`, `miss`, `leave` and `item`, and each drives the fader through
the real engine. Two need no step: the Window tab is a settings act (FD1), and a unit switched off is
one too (FD13). The step panel's fade is the library's (FD15).

## KC-5 and KC-35 since 2026-12-14

`docs/test-sim/2026-12-14/04_PLAN.md` → *Result*: IT1 to IT7 are `S:item`, IT10 is pinned, LB3 and
LB5 have their smoke step and case. Re-read against `master`: no file the `item` scenario or the label
touches changed after `dbe4feb` apart from the fade's routing in `IconGrid.lua` and `Castbar*.lua`,
which TS-1 of this bundle exercises through the same scenarios. **IT8 stays `U(real)` by design** (the
player's own list decides an item's place and the overflow; 2026-12-14 trade-offs). SIM-27 to SIM-29
are owner-marked passed 2026-12-16. Nothing new is owed on either.

## The standards check (v2.134.0)

Cited, not restated. "Compliant" means for the focus; the rest stands as the 2026-12-09 and
2026-12-14 checks found it, re-read against v2.134.0.

| Rule | Where | Finding |
|---|---|---|
| preview-mode, **A display fades in and out** | both displays routed through `core/FadeSetup.lua`; the unlock and the sim both reach them through the same calls | Compliant. |
| standalone-windows, *Fading in and out*: what fades, what does not (C8), through the fader, every show through it | `IconGrid.lua:629-636`, `Castbar_Frame.lua:357-366`; the only bare `Hide` calls are the build-time hides before the fader attaches (`IconGrid.lua:632`, `Castbar_Frame.lua:357`) | Compliant (FF-REV pinned every routed site). |
| standalone-windows, *Fading in and out*: a toggle reads the logical state (C5) | the Debug console row and the perf reveal (revendor 2026-12-15 §3g); the Sim mode box reads `IsPanelShown`, logical from SimPanelRender 8 | Compliant in KickCD. The box is **repainted** only when the library calls `panel.onShown`; for the close mark that is at the fade-out's end (FD18, upstream U-1). |
| standalone-windows, *Fading in and out*: resting alpha | the grid's `spec.alpha` is the Master alpha; the bar's is 1 | Compliant. |
| standalone-windows, *Fading in and out*: **Testing** (a live-mode case per routed toggle, pressed twice inside a fade-out) | `test_fade.lua:119`, `:236` | Compliant. The SHOULD names toggles, not the simulator; a sim case under live fades is depth (TS-2). |
| options-ui-§24, the Window tab | `settings/General.lua`, `O.FadeRows{ base = "general" }` | Compliant. Its rows are composed, so no scenario hint can be added to them (a hand-written row is anti-pattern #134); the hint goes in the docs (TS-5). |
| anti-pattern #134 | as above | Compliant. |
| preview-mode, the marker: **every HUD display drawing simulated data carries the strip**; simulator, **MUST leave the addon exactly as it was at stop** | the stop hides the strips at (a0), then the re-sync at (b) starts a fade-out of a bar still drawing the session's cast (01 §C) | **Gap** (TS-1): for up to `fadeOut` seconds, simulated content is on screen with no strip, outside the masked mode. Not new data (the session is over), so P2 rather than P1. |
| preview-mode, the fold's own mode marker (v2.133.0) | KickCD builds no `W.Fold` and no folded mode word | n/a (revendor 2026-12-15, candidate 4). |
| standalone-windows, a locked window hides its grip (v2.134.0) | KickCD builds no resizable window | n/a (revendor 2026-12-16). |
| preview-mode, the simulator: refusals, sends, SavedVariables, the step panel on every start (#126), three surfaces (#112) | unchanged | Compliant. The fade writes no SavedVariables in a session: it reads `general` and writes alpha only. |
| preview-mode, **Sample characters** rules 1 to 6 (#128) | unchanged | Compliant. |
| preview-mode, **Kept current at every release**: *Coverage* | no event-driven fade feature lacks a step; the masked fade has no smoke row on a scenario | P3 (TS-2): a smoke row and a case, so the next release answer can cite them. |
| preview-mode, *Kept current*: *Currency* and *Fidelity* | no new id; every scenario step still drives a live control and option | Compliant. Fidelity under live fades is unproven headless (TS-2). |
| client-quirks, secret values | the masked fade steps | P3 (TS-3): no `Kit.secret` case on the fade path. |
| testing, characterization and a test that cannot fail | every sim suite under instant fades | P3 (TS-2, TS-3). |
| localization | the fade adds no label of KickCD's own (the rows are the library's) | Compliant. |
| documentation (Documentation map) | `docs/test-sim/` registered (`docs/ARCHITECTURE.md:370`) | Compliant. |
| anti-patterns #80, #97, #118 | unchanged surfaces | Compliant. |
