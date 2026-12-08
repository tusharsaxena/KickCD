# 01 — Findings (KickCD full-scope review, 2026-12-08)

**Verdict: minor issues.** Nothing is Critical or High. Four Medium findings. One is a real
stand-down defect on a normal install: a disabled KickCD can still show the first-run skin notice,
because its guard asks for a member this addon never defines. One is a release blocker: a function
is now above CCN 15, which the tag gate refuses. One is a measurement gap: the offline perf runner
crashes on the Forever profile. The last is the Forever probe, which keeps recording while the
addon is disabled. Six Low findings follow.

**Resolved scope:** the whole repository (`all`), on branch `feat/2026-12-08-collection-sweep` at
`534191f`, with a clean tree. Profile: `wow`, kind `addon`, Clients `retail+forever`
(`roster_clients.py KickCD` → `retail+forever`). The review covered the authored source: the 63 tracked
shipping `*.lua` files outside `libs/` and `tests/` (`git ls-files '*.lua' | grep -vE '^(libs/|tests/)' | wc -l`
→ 63), the test tree as evidence, the TOC, `.luacheckrc`, `.gitattributes`, `tools/seeds/` and the docs.
Vendored `libs/` and `tests/_kit/` were checked for sync only. 274 commits have landed since the last
review (`git log --oneline --since=2026-10-07 | wc -l`), most of them the WoW Forever port
(`core/CompatClient.lua`, `core/SpellRanks.lua`, `defaults/*_Forever.lua`, `modules/Probe.lua`) and
the simulator (`modules/Sim*.lua`), so those got the closest reading.

**Standards cross-check:** Ka0s WoW Addon Standard **v2.127.0 (2026-12-07)**, read from the sibling
checkout `../WowAddonStandards` at `969d90b`. All three sibling checks passed: `git status --porcelain`
was empty, and `HEAD` equals `git ls-remote origin refs/heads/master`. No network fetch was needed.

## Measurement run (Step 0b — every suite re-run today, from scratch)

Every Lua and lint run used `~/.claude/dev-copilot/bin/ka0s-bounded` and wrote to a scratch path
outside the repo. Nothing in the repo was regenerated.

| Suite | Command (repo root) | Result |
|---|---|---|
| luacheck | `ka0s-bounded luacheck .` | **pass**: `0 warnings / 0 errors in 182 files` |
| Headless tests (Retail) | `ka0s-bounded lua5.1 tests/run.lua` | **pass**: `1954 passed, 0 failed, 1 skipped, 1955 total`. The skip is the kit's diagnostics-contract opt-out case |
| Headless tests (Forever) | `KA0S_KIT_CLIENT=forever ka0s-bounded lua5.1 tests/run.lua` | **pass**: `1944 passed, 0 failed, 11 skipped, 1955 total`. The ten extra skips are the declared `T.RETAIL_ONLY` Cooldown Manager cases |
| `--list` inventory (Retail) | `ka0s-bounded lua5.1 tests/run.lua --list` → scratch | **matches** `docs/test-cases.md` byte for byte after CR-normalization (`diff <(tr -d '\r' < docs/test-cases.md) <(tr -d '\r' < $scratch/list_retail.md)` is empty); Total **1954**, Skipped 1, the same as the README badge (`README.md:7`) |
| `--list` inventory (Forever) | `KA0S_KIT_CLIENT=forever … --list` → scratch | Total **1944**, Skipped 11. It differs from the committed file only in the ten Retail-only skip annotations. That is expected: the committed inventory is the Retail profile's |
| Offline perf (Retail) | `ka0s-bounded lua5.1 tests/perf.lua` | **ran**, 7 scenarios, v1.5.0, 6 spells, 2 units: `spellPoll` 18.0 api / 4992.2 B per iter; `spellState` 0.0 / 1.5; `iconApply` 0.0 / 0.0; `probeOverheadOff` 0.0 / 0.0; `probeOverheadOn` 0.0 / 0.1; `castStart` 0.0 / 208.3; `cdText` 2.0 / 800.0. Its call-count assertions held (exit 0) |
| Offline perf (Forever) | `KA0S_KIT_CLIENT=forever ka0s-bounded lua5.1 tests/perf.lua` | **fail (exit 1)**: `tests/perf.lua:91: the target grid has no active icons — the default spell list did not seed`. See **F-003** |
| Complexity (sighted) | `ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` | **pass (recorded, non-gating)**: `1 warnings`, max CCN **18**, 5594 functions, 40299 NLOC, no blind or crashed files reported (kit revision 68). The warned function is `modules/IconGrid_Handle.lua:133 fitBlock`, 18 CCN, 15 NLOC. It was named by repeating the runner's shadow step and its fixed `lizard` invocation in scratch. See **F-002** |
| Seed tool tests | `timeout 300 python3 -m unittest discover -s tools/seeds -p 'test_*.py'` | **pass**: `Ran 56 tests … OK` (the fourth green-gate command named in `CLAUDE.md`) |
| `make test` | — | **not applicable**: no root `Makefile` |
| Vendor sync | `git -C ../LibKa0s archive v1.124.1 LibKa0s testkit` → scratch, then `diff -rq --strip-trailing-cr` against `libs/LibKa0s` and `tests/_kit` | **clean**. No file differs, in `libs/LibKa0s/` or in `tests/_kit/`. The only `Only in` lines are the source's icons and `media/sounds/callout`, which this consumer prunes (its icon manifest is the `LibKa0s icons:` line in `CLAUDE.md`). The tag is the one `CLAUDE.md`'s provenance line names (`v1.124.1`). The library's newest tag is `v1.128.0`, which is a re-vendor question, not drift |
| Cross-addon, class 1 (slash tokens) | the two roster loops over each addon's TOC load list, 21 roster addons | **clean**: 40 roots, no duplicate. KickCD holds `kcd` and `kickcd`. No raw `SLASH_*` assignment in any loaded file |
| Cross-addon, class 2 (minors) | the `local MAJOR, MINOR` loop over `*/libs/LibKa0s` | **split, latent, not a KickCD finding**. 19 addons agree at the v1.124.1 minors. LootHistory (`v1.128.0`) and TradeCraft (`v1.127.0`) carry `Feed:5`, `ForeverDB:5` and `Recipes:1` against `Feed:4` and `ForeverDB:4`. The minors differ, so LibStub picks the higher one: this is the expected mid-sweep state, not same-minor-different-bytes. KickCD wires none of Feed, ForeverDB or Recipes |
| Cross-addon, class 3 (payload bytes) | `diff -rq AbsorbTracker/libs/LibKa0s <addon>/libs/LibKa0s` | **clean for KickCD**: 0 differing files against the reference AbsorbTracker (202 files there, 203 here). The one `Only in` is icon pruning |
| Cross-addon, class 4 (`## Interface:`) | the TOC loop, `tr -d '\r'` | **clean per slot**: one Retail value, `120105`, and one Forever value, `16001`. KickCD carries `120105, 16001`, which is right for `retail+forever` |

**Committed artifacts that disagree with today's run:**

- `docs/automated-tests/RESULTS.md:101`, *"Current as of `20261104-042110` … Max CCN **15** across 4821
  functions, **0** of them warned on; 2 file(s) in the 1000–1500 band"*. Today: max CCN **18**, 5594
  functions, **1** warned (`fitBlock`). In the default scope (`git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)' | tr '\n' '\0' | xargs -0 wc -l | awk '$2!="total" && $1>1000 && $1<=1500'`)
  there are **4** files in the band: `core/KickCD.lua` 1079, `modules/IconGrid.lua` 1055,
  `modules/IconGrid_Render.lua` 1090 and `tests/test_schema.lua` 1057. The runner says that bundle
  is *"110 commit(s) behind HEAD"*. Stale, which is not the same as non-compliant. See F-002.
- `docs/test-cases.md`: **agrees** (above).
- `docs/performance.md`: agrees on the asserted quantities. `spellPoll` makes *"exactly 3 WoW API calls
  per watched spell"*, which is 18.0 over 6 spells, and `cdText` makes *"exactly 2"*. It says nothing
  about the Forever profile, and that is the gap F-003 records.

In-client checks are absent here on purpose. They are in `03_SMOKE_TESTS.md`.

## Conventions detected (checks applied only where present)

- **Single write seam:** `NS.Settings.Store.Set` / `Helpers.SetAndRefresh`. A census of direct
  `db.profile.<path> =` writes over the 63 shipping files finds one: `core/Database.lua:372`,
  `self.db.profile.spells = {}`, inside `ResetAllSpells`. That is the registry writer itself
  (architecture-§5, deviation #17), so it is not a bypass.
- **Chat printer:** `NS.Util.print`. No bare `print(` appears in shipping files
  (`grep -nE '(^|[^.:A-Za-z_])print\('` → 0).
- **Layers table:** no literal `SetFrameStrata("…")` and no numeric `SetFrameLevel(<n>)` in shipping files (0 hits).
- **Client detection:** `WOW_PROJECT_*` is read only in `core/CompatClient.lua:34-40`. `GetBuildInfo`
  is read only as a stamp, in `modules/Probe.lua:129` (`local build = all(_G.GetBuildInfo) or {}`), which
  that file says is never a test.
- **Wired LibKa0s majors:** each setup file in `core/*Setup.lua`, plus `settings/OptionsSetup.lua`,
  `settings/Slash.lua` and `settings/SchemaSetup.lua`. Kit revision 68.
- **Lifecycle latch:** `NS.IsDown()` (`core/LifecycleSetup.lua:229`) is the one stood-down question.
  F-001 turns on this name.

## Medium

### F-001: The skin-notice path asks `NS.IsStoodDown`, which KickCD never defines, so a disabled addon can show the picker `[correctness]` `[ux]`

- **Where:** `core/SkinSetup.lua:512`, `if NS.IsStoodDown and NS.IsStoodDown() then`. The addon's
  stood-down question is `NS.IsDown` (`core/LifecycleSetup.lua:229`, `function NS.IsDown()`). A search
  for a definition of `NS.IsStoodDown` across `core modules settings` finds none. The same block has a
  dead fallback at `core/SkinSetup.lua:500`, `local d = NS.db or (NS.addon and NS.addon.db)`:
  `core/KickCD.lua:29` records that the `NS.addon` field was removed.
- **Problem:** the guard is always false. A stood-down KickCD therefore never takes the record-only
  branch, `O.SkinNotice(nil, noticeStore, true)`. Instead it calls `O.SkinNotice(spec, noticeStore)`
  (`:518`), which opens the skin picker when this account's `db.global.skinNotice` is below
  `SKIN_NOTICE_VERSION` (1) and no other addon has claimed the notice this session
  (`libs/LibKa0s/OptionsSkinPicker.lua:1331-1351`). In combat the same branch arms
  `C_Timer.After(NOTICE_RETRY, …)` (`:521`), which runs every 5 s until combat ends, all while the
  addon is disabled.
- **Impact:** a player who turned KickCD off is shown its skin picker window at login. That breaks
  slash-commands-§7's "every owned frame hidden" and the comment at `core/KickCD.lua:121-124`, which
  promises that *"a disabled addon brings up no window"*. A combat `/reload` also leaves a timer
  re-arming on a stood-down addon. `NS.HideSkinPicker()` in `standDown`
  (`core/LifecycleSetup.lua:139`) does not help, because the hold is taken at `core/KickCD.lua:119`,
  before `NS.MaybeShowSkinPicker()` runs at `:125`.
- **Reachability:** any player who has set KickCD to disabled and logs in on an account whose KickCD
  global has not yet recorded the notice, when no Ka0s addon that loads earlier has claimed it
  this session. Examples are KickCD installed alone, or with only later-loading Ka0s siblings. It
  happens once per account, because the claim writes `skinNotice`. The retry timer is reached by the
  same player on a `/reload` in combat.
- **Coverage:** the suite does not cover this path. `grep -rn 'SkinNotice\|MaybeShowSkinNotice\|standdown' tests/*.lua`
  returns nothing. `tests/test_disabled.lua` drives the first-run picker but not the notice in front of it.
- **Note:** this block was copied from a sibling shape (SG-L3). In the siblings `NS.IsStoodDown` is
  defined. The same grep finds no definition in PanelMaster or PrettyChat either. That was not checked
  further and is out of scope here. It is noted so their own reviews look.
- Severity is Medium, not High: the defect is a functional bug on a normal install, but it shows one
  window, once per account, and writes nothing beyond the claim record.

### F-002: `fitBlock` is now at CCN 18, which blocks the next tag, and two more files have entered the 1000–1500 band `[complexity]`

- **Where:** `modules/IconGrid_Handle.lua:133`, `local function fitBlock(inst)`. Today's sighted run
  gives 15 NLOC and **18 CCN**. The committed watch list (`docs/automated-tests/RESULTS.md:101`) gives
  max CCN 15 and nothing warned.
- **Problem:** the CCN comes from dense `and`/`or` defaulting, not tangled control flow. Lines 145-148
  pick `top`/`bottom` as `label(...) or (bar and edge == "TOP" and (label(...) or bar)) or nil`. The
  function also builds a `label` closure on every call. The function was rewritten after the
  `20261104-042110` bundle, for PS-KC (LibKa0s#120) and the unit-label block.
- **Impact:** automated-tests-§3 gates the **tag** on zero functions above CCN 15, so the next
  `/dev-copilot:bump-version` will refuse. The band census also moved from 2 files to 4
  (`core/KickCD.lua` 1079 and `modules/IconGrid_Render.lua` 1090 are new). Neither has a Disposition yet.
- **Reachability:** the maintainer, at the next release. There is no runtime effect.

### F-003: The offline perf runner cannot run on the Forever profile, so the Forever hot path has no measurement `[tests]` `[perf]`

- **Where:** `tests/perf.lua:91`, `assert(SPELL_ID, "the target grid has no active icons — the default spell list did not seed")`.
  The runner loads only `tests/wow_mock.lua` (`tests/perf.lua:28`). It never applies `tests/wow_mock_forever.lua`'s
  world, as `tests/run.lua:161-165` does for `{ world = "forever" }`. Under `KA0S_KIT_CLIENT=forever`
  the mock's Retail Hunter world takes Forever's constants and the Forever seed, finds no known spell,
  and stops at the assertion.
- **Problem:** on WoW Forever, every pass of the poll and of the 0.1 s ticker goes through
  `core/SpellRanks.lua` (`Ranks.Resolve`, `Ranks.IsUsable`, which loops over every known rank, and
  `Ranks.IsAvailable`). Since KickCD#9 these are the only per-tick paths. `docs/performance.md` and
  every committed number describe the Retail profile only.
- **Impact:** whatever the rank resolver allocates or calls per tick is unmeasured. That covers the
  `IsSpellUsable` calls `Ranks.IsUsable` makes for each known rank on a cooldown icon, and
  `UPDATE_SHAPESHIFT_FORM` → `Cooldowns:Rebuild` (`modules/Cooldowns.lua:628-630`) on every druid
  shift. The zero-overhead claim (performance-§2) is pinned only on Retail. **Unverified** on
  Forever, by construction.
- **Reachability:** today, a maintainer who runs the runner under the Forever profile. The unmeasured
  cost is reached by every Forever player in combat.

### F-004: The Forever probe keeps recording to SavedVariables, and arming timers, while the addon is stood down `[correctness]`

- **Where:** `modules/Probe.lua:151`, `if not state.running or simActive() then return nil end`. It
  has no `NS.IsDown()` rung. `core/LifecycleSetup.lua:118-140` (`standDown`) stops the sim, the State,
  the four modules, the Spells page, SpellInput and the skin picker, but not `NS.Probe`. The probe
  registers 12 game events on a private frame (`modules/Probe.lua:418`), unfiltered by unit, and
  `playerCast` arms a `C_Timer.NewTimer` on every player cast (`:347`).
- **Problem:** after `/kcd debug probe start` followed by `/kcd disable` (or a perf suspend), every
  target or focus cast, player cast, form change, pull and zone-in still writes an entry under
  `db.global.probe` and still schedules timers.
- **Impact:** this is the shape slash-commands-§7 forbids: game events still registered, and
  SavedVariables writes reached from game events, on a disabled addon. The probe is also documented
  as *"not a capture path"*, yet during a perf suspend it records the suspended arm's session.
- **Reachability:** only an owner or tester who started the probe (a `/kcd debug` verb, documented
  in `docs/forever-probes.md`) and then disables the addon or runs a perf capture in the same session.
  That is a developer-only verb, so the finding is capped at Medium.

## Low

### F-005: The probe's timer list grows by one handle per player cast and is pruned only on stop `[perf]`

- **Where:** `modules/Probe.lua:347`, `state.timers[#state.timers + 1] = timer.NewTimer(P.AFTER_CAST, function()`.
  A timer that has fired is never removed. Only `cancelTimers()` (`:333-339`) empties the list, and it
  runs from `P.Stop`.
- **Impact:** a probe left running through a raid night keeps thousands of dead timer handles. The
  memory is small, but it grows without bound for as long as the probe runs.
- **Reachability:** only an owner who leaves `/kcd debug probe start` running. The memory goes back
  at `stop` or `/reload`.

### F-006: The probe's spellbook signature hard-codes the Spell Lock ids, and `clear` keeps the old signature `[design]`

- **Where:** `modules/Probe.lua:361`, `local sig = table.concat({ tostring(pet[19244]), tostring(pet[19647]), tostring(level), tostring(feral) }, ",")`.
  `P.SPELL_LOCK` (`:42`) is the list the loop at `:359` walks. `P.Clear` (`:440-448`) recreates the
  store without resetting `state.lastBook`.
- **Impact:** if `P.SPELL_LOCK` gains a rank, the signature will not cover it, and a change to that
  rank will never be recorded. After `clear`, the first unchanged spellbook event records nothing,
  so the fresh record has no spellbook baseline until something actually moves.
- **Reachability:** only an owner using the probe. The first half needs a future edit to happen.

### F-007: The Spells page's events are registered while the addon is stood down when page registration is parked for combat `[correctness]`

- **Where:** `settings/Spells.lua:831`, `Spells.RegisterPanelEvents()`, inside `ensurePanel`, which
  `Build` calls when the page queue drains. `core/KickCD.lua:100` drains it before the hold at `:119`,
  so the normal order is safe. Under `InCombatLockdown()`, however, `O.CreateOptionsPanel` parks the
  registration until combat ends (`libs/LibKa0s/OptionsRegistry.lua:224-230`). Then `Build` runs
  after the `disabled` hold, and `RegisterPanelEvents` adds 3 game events and 2 messages to a
  stood-down addon. `Spells.StandUp` (`:960-962`) re-registers them even if the page was never built.
- **Impact:** a small slash-commands-§7 leak. The handlers only repaint a shown page, so nothing
  is written.
- **Reachability:** a player with KickCD disabled who `/reload`s in combat. It lasts until the next
  enable/disable edge or reload.

### F-008: The TOC comment and the smoke checklist still call the Units page "Grid" `[naming]`

- **Where:** `KickCD.toc:209`, `# registration order, so the tree reads General, Grid, Spells, Profiles.`.
  `docs/smoke-tests.md:256`, `**PANEL-3. The Grid page's shape.** Open Grid → …`. The page has been
  titled `L["Units"]` since KIC-L06 (`settings/Grid.lua:29`, `H.CreatePanel("KickCDGridPanel", L["Units"], {`).
- **Impact:** an owner running the smoke checklist is told to open a page that does not exist under
  that name. The TOC comment misnames the order it is guarding.
- **Reachability:** doc text only, with no runtime effect.

### F-009: The `/kcd debug` help rows and the probe's chat lines bypass `NS.L`, while their neighbors route `[locale]`

- **Where:** `core/KickCD.lua:469` routes its row (`NS.L["Write the full diagnostic report (same as /kcd diagnostics)"]`).
  The rows that follow do not: `:474` (`"Write the watched spell list with cooldown state to the debug console"`),
  `castbar`, `interrupt`, `probe` (`:505`), `window`, `on`, `off`, `toggle` and `events`. Neither do the
  probe's chat lines (`modules/Probe.lua:469`, `say("probe started; /kcd debug probe stop ends it. …")`, and `:470-486`).
- **Impact:** the addon routes (localization-§3 *Routed* state), so these strings are coverage gaps
  that will surface the first time a locale lands. They also give the bare `/kcd debug` list mixed
  provenance.
- **Reachability:** any player who types `/kcd debug`. Text only. The enUS output is correct today.

### F-010: The sim's first refusal check dereferences `NS.Slash.cli` with no guard `[error-handling]`

- **Where:** `modules/Sim.lua:137`, `return NS.Slash.cli:DisabledLine(), "stood down"`. Elsewhere this
  addon guards the same object (`core/KickCD.lua:546`, `if NS.Slash and NS.Slash.cli then`).
- **Impact:** on a load where the settings layer failed (`printHelp`'s *"the settings layer failed to
  load"* path), starting a simulation while stood down raises inside `Host.Refusal` instead of
  printing a refusal.
- **Reachability:** nobody on a normal install. It needs LibKa0s-Sim present while
  `settings/Slash.lua` failed to load.

## Not filed (and why)

- **Prior review (2026-10-07) items.** F-001 (stale primary anchor) is fixed: `modules/Castbar_Events.lua`
  now copies `primaryIcon` verbatim. Spot checks found the rest either addressed or unchanged in
  the same narrow form, and they are not re-filed. They are tracked in that bundle.
- **`Util.Throttle` still allocates a `fire` closure per burst** (`core/Util.lua:187`). The per-call
  args table is gone (the zero-arg `EMPTY_ARGS` path). One closure per coalesced burst is not worth
  a finding.
- **Bar colors read back in `Castbar_Debug.lua:23-27`** (`r or 0`). The fills are set from plain
  config values (`modules/Castbar_Skin.lua:444-452`) and only the alpha is driven by the secret, so
  `GetStatusBarColor` answers plain numbers.
- **`UISpecialFrames` edits in `Host.PinPanel` / `UnpinPanel`** (`modules/Sim.lua:371-404`) add and
  remove this addon's own frame name, the standard `UISpecialFrames` idiom. No protected path reads
  a field the addon wrote.
- **The `CompatClient.lua` stubs repeat the library's bodies.** That is the documented parity-stub
  shape for the client questions, not a stale formatter copy.
- **Cross-addon class 2 split.** This is mid-sweep state between v1.124.1 and v1.127.0/v1.128.0
  consumers, the minors differ, and KickCD wires none of the differing majors.

## Upstream findings

None. Vendor sync is clean at v1.124.1, and no defect was traced into `libs/` or `tests/_kit/`.
