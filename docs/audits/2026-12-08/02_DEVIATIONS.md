# KickCD — Deviations (2026-12-08)

**Addon:** Ka0s KickCD 1.5.0 · **HEAD:** `534191f` · **Standard:** **v2.127.0 (2026-12-07)**
**Prefix:** `KICKCD-`. Rows carried over from earlier runs keep their ids. Rows new in this run use
the `KICKCD-E-` series.

## The two tallies, and their basis

| Tally | Count | Basis |
|---|---|---|
| **Headline (roots only)** | **12** | One row per independent cause. No row in this run is `derived from` another. |
| **Total including dependents** | **12** | 12 roots + 0 dependents |
| **MUST failures, roots only** | **8** | `E-01`, `E-02`, `E-03`, `E-04`, `E-05`, `E-07`, `E-08`, `C-15` |
| **MUST failures including dependents** | **8** | The same eight, because there are no dependents |
| **SHOULD failures** | **1** | `E-06` |

**By impact grade, roots only:** High **0** · Medium **2** · Low **7** · Info **3**.
**By impact grade, including dependents:** High **0** · Medium **2** · Low **7** · Info **3**.

**What the grades mean here.** No row breaks a default session or a default profile. The two
Mediums are stand-down gaps (`slash-commands-§7`). Each one is reachable only behind an uncommon act:
a probe started by hand, or a `/kcd disable` inside a few seconds of a combat login or a settings
write. The seven Lows are MUST or SHOULD failures in docs, tests or structure, graded under
`AUDIT.md` step 5 (*"a doc-only or config-only failure is Low or Info even when the rule it fails is
a MUST"*). Each one still names its rule.

**Verdict: minor deviations.**

## Movement since 2026-10-07 (v2.76.1)

The previous run filed 7 roots. **5 are closed. 2 recur:** `C-15` (one site) and `B-04` (Info).
**10 rows are new**, `E-01` to `E-10`, almost all from rules added between v2.77.0 and v2.127.0.
2 recurring + 10 new = 12.

| Prior id | Status today | Evidence |
|---|---|---|
| `KICKCD-C-01` | **Closed.** 79 tags vendored since the 2026-08-25 horizon, all 79 recorded. The vendored-but-unrecorded set is empty. | E6 |
| `KICKCD-C-08` | **Closed.** The four stale inventories now state rules instead of counts: `.luacheckrc:25-28` (*"Which files read the name is a rule, not a count"*) and `docs/compat-layer.md:81` (*"its combat listener, an AceEvent target"*). The `.pkgmeta` count is gone. | E12 |
| `KICKCD-C-15` | **Recurs, one site.** `tests/test_switched_sections.lua:7` reads `(§22, …)` after line 1 qualified `options-ui-§22`. | E12 |
| `KICKCD-D-01` | **Closed.** `NS.SCHEMA_VERSION = 10` (`core/Database.lua:51`). | E8 |
| `KICKCD-B-04` | **Recurs (Info)**, with new drift. | E7 |
| `KICKCD-D-02` | **Closed.** #11 has a 2026-10-07 "Superseded by #10" comment. | E13 |
| `KICKCD-D-03` | **Closed.** `docs/test-cases.md:2447` reads `**1954**`, which equals the passed count. The file is byte-identical to `--list`. | E2 |

## Recorded deviations: accepted, not re-filed, not counted

`docs/ARCHITECTURE.md:584-592` has **eight** rows. For each one this run did three things, which
are `audit-review-history`'s three MUSTs: it resolved the cited rule against v2.127.0, it evaluated
the re-check trigger against HEAD, and it resolved every evidence id.

| Rule | Decided | Rule changed since the row? | Trigger fired? | Status |
|---|---|---|---|---|
| `savedvariables-§1`: five shape-driven migrators plus four record-gated steps | 2026-07-16 (re-checked 2026-10-29) | No change to the part cited | No. Still five shape-driven steps (`core/Database.lua:791-793`, `:881-887`). The vendored LibKa0s ships no per-profile migration runner: the only files matching `Migrat` are `Callout.lua` and `CalloutRoute.lua`. | **Accepted** |
| `savedvariables-§1`: `units.<unit>` restructure | 2026-07-15 | No | No. There is still no third tracked unit. | **Accepted** |
| `options-ui-§1`: host `LSMValues` / `AnchorValues` / `AnchorOrder` | 2026-08-05 | No | No. `settings/Icons.lua:61-62` and `settings/Castbar.lua:214-215` still evaluate them at file load. | **Accepted** |
| `options-ui-§15`: the visibility value list | 2026-09-02 | No | No. `libs/LibKa0s/OptionsComposeMaster.lua:187` still hard-codes `values = VISIBILITY_VALUES`. | **Accepted** |
| `options-ui-§13`: Units-page Defaults scoped to the band's unit | 2026-09-26 | No. §13 still bounds a railed page's Defaults by "the set the folded sub-page's own button restored" and is silent on an instance band. | No | **Accepted** |
| `events-frames-taint-§8`: `safeRender` | 2026-08-05 | **Yes, v2.127.0 (P-05).** §8's SHOULD NOT now covers only non-localized debug and diagnostic text. The change narrows the rule and does not reach a dump's value column. | No. Core publishes no `Describe`/`RenderValue`. `safeRender`'s only callers are in the `/kcd debug interrupt` dump (`core/Compat.lua:532-628`). | **Accepted.** The rule change is reported here under the register's second MUST. |
| `options-ui-§14`: the two-row Spells band | 2026-09-22 | v2.127.0 added `PageBanner{ acts }`, which places acts beside the picker. It does not admit a second row for a create control. | No. `OptionsIdList.lua` has no compact form. | **Accepted** |
| `architecture-§5`: spell-entry `enabled` / `category` | 2026-09-12 | No | No | **Accepted** |

**Declines that owe no row.** #12 (Widgets) and #11 (RenderGrid) were superseded by adoption. #14
(Item) and #23 (RenderTabbedSchema opts) are module and option declines, which library-stack-§7
counts as compliance. This run files **no issue** for any adoption decline.

---

## Medium

| ID | Section | Grade | Deviation | Fix direction |
|---|---|---|---|---|
| **KICKCD-E-01** | `slash-commands-§7` (*What MUST stand down*: every registration genuinely unregistered, every timer canceled, no SavedVariables write from a game event while disabled), MUST | Medium | **A running probe survives the stand-down.** `standDown()` (`core/LifecycleSetup.lua:118-139`) suspends the modules, State, the Spells page, SpellInput and the skin picker. It never calls `NS.Probe.Stop`. `/kcd debug probe start` is reachable while disabled, because `debug` is a live verb. Once started, the probe's private frame keeps 12 events registered (`modules/Probe.lua:47-53`, `:418`) and its `NewTimer` reads stay armed (`:345-347`). Each fire writes `db.global.probe` (`:122`), **including on `PLAYER_REGEN_DISABLED`** (`:368-371`, `:381`). The same holds if the addon is disabled while a probe runs. `tests/test_disabled.lua` never starts a probe, so its baseline `R_on` cannot see these registrations. Graded Medium rather than High: only a player who starts the owner's probe by hand reaches it, and the writes are the record that player asked for. The addon is still not inert. | Make the probe a stand-down participant. Call `P.Stop()` from `standDown()` (or have Probe register an `OnStandDown`), and refuse `probe start` while `NS.IsDown()` with the one refusal line, picked by hold. Add a `test_disabled.lua` case that starts the probe, disables, asserts an empty registry and fires `PLAYER_REGEN_DISABLED` with zero writes. |
| **KICKCD-E-02** | `slash-commands-§7` (*"A `C_Timer.After` whose callback can run after a stand-down is a timer the stand-down cannot cancel, and is the finding whatever its body checks"*, v2.127.0), MUST | Medium | **Two one-shot `C_Timer.After` callbacks can fire after a stand-down.** (1) The skin-notice combat retry, `core/SkinSetup.lua:519-524`. v2.127.0 names this as the known instance in KickCD. If it fires stood down, its body calls `O.SkinNotice(nil, noticeStore, true)` (`:512-515`), which records the notice through `noticeStore.set` → `db.global.skinNotice` (`:506`). That is a SavedVariables write from a timer while disabled. (2) The set-log debounce, `settings/SchemaSetup.lua:104`. `/kcd disable` is a schema write, so it arms this callback 0.3 s before the stand-down it causes, and the callback then runs on a stood-down addon. It writes a debug line only. Neither returns a handle, so neither can be canceled. | Arm both on a cancelable handle, `C_Timer.NewTimer` or the `NS.Settings.ScheduleTimer` helper (`settings/OptionsSetup.lua:119-120`), keep the handle, and cancel it in `standDown()`. For the debounce, flushing at stand-down (`NS.Settings.FlushPendingSets`) is the alternative. Add a step-4 case that arms each one before the disable. |

## Low: MUST failures

| ID | Section | Grade | Deviation | Fix direction |
|---|---|---|---|---|
| **KICKCD-E-03** | `events-frames-taint-§1` (AceEvent MUST, exactly two private-frame carve-outs), MUST | Low | **The probe carries ordinary event traffic on a private `CreateFrame("Frame")`.** `modules/Probe.lua:398-401` creates the frame and its `OnEvent`. `:418` `RegisterEvent`s twelve events on it, most of them non-unit (`SPELLS_CHANGED`, `PLAYER_REGEN_DISABLED`, `PLAYER_ENTERING_WORLD`, …). That is neither the unit-filter frame (`RegisterUnitEvent` only) nor the boundary watcher, which is reserved for an addon that embeds no AceEvent, and KickCD embeds AceEvent. No player is affected: the frame exists only while a probe runs. | Give the probe an AceEvent target (`NS.NewBusTarget()`, as `core/SkinSetup.lua:480` does) and register through `NS.SafeRegisterEvent` on it. `Stop` calls `UnregisterAllEvents` on the target. This is the same change as `E-01`'s stand-down. |
| **KICKCD-E-04** | `slash-commands-§2` (*`probe` is a reserved verb, a **top-level** entry in `NS.COMMANDS`; `debug probe` may stay as an alias*, v2.127.0), MUST | Low | **The probe is only `/kcd debug probe`.** It is a `DEBUG_COMMANDS` row (`core/KickCD.lua:465`, `:505`), and the 21-row `COMMANDS` table (`core/KickCD.lua:277`) has no `probe`. v2.127.0 names KickCD as one of the three addons that owe the move. The read-out is compliant: the probe records under `db.global.probe` and every verb answers one chat line (`modules/Probe.lua:466-487`), which `debug-logging-§15` keeps in chat. | Add a top-level `{"probe", …}` row dispatching `NS.Probe.OnVerb`, and keep `debug probe` as an alias. Update `docs/slash-dispatch.md:343`, `docs/forever-probes.md`, the probe's usage strings (`modules/Probe.lua:469`, `:486`) and `docs/test-cases.md` by regeneration. Decide whether `probe` is in `NS.EXTRA_LIVE_VERBS` and pin that decision in `test_disabled.lua` step 7. |
| **KICKCD-E-05** | `documentation-§3` (*Not applicable is a valid state, and it MUST be stated*; Tier 2 registers in `### Conditional`), MUST | Low | **The Documentation map misfiles one Tier 2 doc and omits two *Not applicable* rows.** (1) `forever-probes.md` is registered under `### Addon-specific (Tier 3)` (`docs/ARCHITECTURE.md:568`). v2.127.0 made it Tier 2, and its trigger has fired: Clients includes Forever and every `Result:` line in `docs/forever-probes.md` is empty. (2) `### Conditional` (`:537-548`) has no row for `known-limitations.md` and none for `taint.md`. Neither trigger has fired, since the hub sections are 6 and 2 lines (`:506-513`, `:502-505`), so each owes a *Not applicable* row carrying its trigger. (3) The `midnight-quirks.md` trigger cell reads "Always" (`:542`). Since v2.117.0 the trigger is "Clients includes Retail". Every `.md` under `docs/` outside the frozen stores is registered exactly once (25 files), and there are no dangling rows. | One sync pass on the map. Move the `forever-probes.md` row into `### Conditional` as `Present`, with the trigger "Clients includes Forever and at least one probe is unanswered". Add `known-limitations.md` and `taint.md` as *Not applicable*, each citing the ~60-line spill trigger. Restate the `midnight-quirks.md` trigger as the Clients rule. |
| **KICKCD-E-07** | `architecture-§5` (named non-setting state: storage key, owner module and every writer, named in Settings Schema or `docs/schema.md`), MUST | Low | **Two `db.global` keys are written and named nowhere.** `db.global.probe` is recorded data the addon builds. It is created at `modules/Probe.lua:122`, cleared at `:442`, and written through `P.Record`. `db.global.skinNotice` is the one-time skin-notice record, written through `noticeStore.set` (`core/SkinSetup.lua:506`), which the library calls. `docs/schema.md:12-46` lists `db.global` as `schemaVersion` plus `minimap` only, and the Settings-schema naming paragraphs (`docs/ARCHITECTURE.md:255`, `:265`) cover the frame anchors and the perf ring. The probe key is mentioned in prose (`docs/debug.md:343`, `docs/ARCHITECTURE.md:57`) without owner and writers. Doc-only, so Low. | Add both keys to `docs/schema.md`'s `db.global` block, and add one "Named non-setting state" sentence each, giving storage key, owner module (`modules/Probe.lua`, `core/SkinSetup.lua`) and every writer (`P.Record`, `P.Clear`, `P.Start`'s stamp; `noticeStore.set` via `O.SkinNotice`). No register row is needed. |
| **KICKCD-E-08** | `slash-commands-§7` (*The conformance test every addon ships*, steps 1, 6, 8), `testing-§12`, MUST | Low | **`tests/test_disabled.lua` covers the ten steps but three only in part.** **Step 6:** `fireAt` returns the dispatch result (`:278-282`), but the loop discards it (`:307`, `:312`), so no assertion shows each fire reached a handler. The suite would pass against a harness that dispatched nothing (`testing-§12`). **Step 8:** the right-click case asserts *Enabled* live and *Locked* grayed (`:479-505`), but never the roster's third entry, *Sim mode* (`core/LauncherSetup.lua:161-162`). **Step 1:** `baseline()` (`:186-192`) captures `R_on` and the step-5 case captures `F_on`, but no case takes a `T_on` baseline. Step 4 arms its own timer instead (`:239-240`). The suite is green, and nothing a player sees changes. | Assert the count `fireAt` returns, at least 1 per event, with a `-- red under:` comment. Add `m:Find("Sim mode").enabled == false` and a click with zero writes to the right-click case. Capture `T_on` in `baseline()`. Also fold in `E-01`'s probe case and `E-02`'s timer cases. |
| **KICKCD-C-15** | Index *Reading this document* (`filename-§N` is the only cross-reference form), `documentation-§5`, MUST | Low | **One bare `§N` remains.** `tests/test_switched_sections.lua:7` reads `(§22, "Hidden is not disabled")`. The file states `options-ui-§22` on line 1 and drops the prefix six lines later, in a new paragraph. The other `§N` hits in scope are same-sentence continuations (`skinning-§1, §2`), another document's own sections (`design-kc-sim §5.3`, `SYNTHESIS.md §5`) or the frozen bundles (E12). | Write `options-ui-§22` at `tests/test_switched_sections.lua:7`. |

## Low: SHOULD failure

| ID | Section | Grade | Deviation | Fix direction |
|---|---|---|---|---|
| **KICKCD-E-06** | `documentation-§3` (*"The whole file SHOULD stay under roughly 400 lines"*), SHOULD | Low | **`docs/ARCHITECTURE.md` is 661 lines.** The mandated content sections spill, but the addon-added `## Skins` section runs **170 lines** (`:332-501`), about a quarter of the hub. It is not one of the ten mandated sections. | Move `## Skins` into a Tier 3 `docs/skins.md`, registered under `### Addon-specific`, and leave a three-line pointer in the hub. That brings the hub to roughly 495 lines. Then check whether `## Frame layering` (`:310-331`) or `## Settings schema` (`:237-285`) should follow it. |

## Info

| ID | Section | Grade | Note |
|---|---|---|---|
| **KICKCD-B-04** | `automated-tests-§4`, `automated-tests-§3` (*The release gate*), AP #51 | Info | **The record is 110 commits stale and has drifted past the release gate.** The newest bundle, `20261104-042110`, measured `d88fbe5` (clean): max CCN 15, 0 warnings, 2 files in the band. Today's sighted `--no-bundle` run reports **1 warning, max CCN 18**, 5594 funcs, 40,299 NLOC. The warned function is `fitBlock` (`modules/IconGrid_Handle.lua:133-150`), added by `0346533` (PS-KC). Its CCN is dense `and`/`or` **guarding and defaulting** (`label(...) or (bar and edge == "TOP" and (...)) or nil`), not tangled control flow. Two files entered the 1000–1500 band: `core/KickCD.lua` (1079) and `modules/IconGrid_Render.lua` (1090). The two Accepted watch-list rows have carried the disposition across fewer than three release runs (the last release is `1.5.0-release`, 2026-10-09), so AP #53 does not fire. The checkpoint is **release**, so this is not filed against the addon. The next release run is blocked until `fitBlock` is at or under CCN 15 or has a ruling. |
| **KICKCD-E-09** | `audit-review-history` (labels are the store) | Info | **#38 is CLOSED but labeled `state:triaged`.** The simulator shipped. The label should be `state:done`. Fix: relabel it. This is a stray, not a decline, and owes no new issue. |
| **KICKCD-E-10** | `documentation-§5` (config comments kept in sync), `packaging` (v2.127.0) | Info | **`.pkgmeta:15-20`'s comment gives a reason v2.127.0 retired.** It says the `.claude`/`.superpowers` lines are owed because *"packaging MUSTs every root dot-entry present in the repo be named or justified, tracked or not"*. Since v2.127.0, an untracked, git-ignored dot-directory owes no line, and a line for one is not a false claim. The lines can stay. The stated reason is out of date. |
