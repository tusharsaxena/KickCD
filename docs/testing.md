# Testing

A headless Lua unit harness lives under `tests/` — run `lua tests/run.lua` and `KA0S_KIT_CLIENT=forever lua tests/run.lua` from the repo root (each exits non-zero on any failure; KickCD ships on Retail and WoW Forever, so the suite is green under both kit profiles, clients-§6), and the same two sharded, `lua tests/run.lua --jobs auto` and `KA0S_KIT_CLIENT=forever lua tests/run.lua --jobs auto`, so every suite stands on its own ([Suite order and `--jobs`](#suite-order-and---jobs)); `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` must stay at 0 warnings and 0 errors — the tree is clean on both counts, so any new warning is a regression, not background noise. The suites load every source under a WoW-API mock and assert pure logic, the message bus, the full `OnInitialize → OnEnable` cascade that AceAddon fires on `PLAYER_LOGIN` (via `test_lifecycle`), and the per-frame coalescing of the chatty `SPELL_UPDATE_*` events (via `test_cooldowns`). The harness draws nothing and cannot model taint, so it complements rather than replaces the in-game checks.

## Local toolchain

`lua` (5.1-compatible) and `luacheck` on `PATH` are the whole toolchain — no build step, and the only runner beyond `tests/run.lua` is the vendored `tests/_kit/run-automated-tests.sh`, which shells out to the same two commands. Both run from the repo root and are the green commit gate, beside the seed tool's own offline Python tests ([The seed check's own tests](#the-seed-checks-own-tests)): run them before every commit, alongside the four vendored-copy diffs below (two pairs — the library and the test kit). `lizard` is a third tool, driven by that runner's `complexity` suite, which never fails a run and never gates a commit; the **tag** is gated on all four suites at `pass` plus zero functions above CCN 15 (`automated-tests-§3`), so a missing `lizard` is a skip that leaves a release NOT EVALUATED — optional for a commit, required for a release (see [Automated test records — the consolidated run](#automated-test-records--the-consolidated-run)).

Install instructions for all three, with the WSL2/Ubuntu commands that actually work, live in the root [DEPENDENCIES.md](../DEPENDENCIES.md). That file says *what to install*; this one says *how to verify*.

**Dual-path WSL.** `/home/tushar/GIT/KickCD/` and `/mnt/d/Profile/Users/Tushar/Documents/GIT/KickCD/` are the same repo via symlink; either path works for git and for file tools. Line endings are CRLF everywhere by `.gitattributes` policy — see [common-tasks.md](common-tasks.md) — which is why the vendored-copy check below is two diffs rather than one.

## What is the harness, and what is KickCD's

The registry, the assertion set, the `skip` status, the suite-inventory gate, the `--list` renderer and the source loader are the **vendored kit's** (`tests/_kit/framework.lua`, `loader.lua`, `mock_base.lua` — copied verbatim from LibKa0s, never edited here; `tests/test_vendor_sync.lua` is the byte-identity gate). `tests/run.lua` holds only what is genuinely per-addon: the `libs/LibKa0s` load list, the instance factory `T.load`, the suite list, and the two guaranteed-run fixture wrappers described below.

The vendored kit is **revision 84** (`Kit.VERSION` in `tests/_kit/framework.lua`, vendored from LibKa0s v1.152.0, the tag `CLAUDE.md` names). Besides the framework it ships ten suites of its own, which `tests/run.lua` declares with `dir = "tests/_kit/"`: `test_prose`, `test_eol`, `test_layout_cap`, `test_diagnostics_contract`, `test_lizard_sighted`, `test_skin_values`, `test_skin_switch`, `test_client_globals`, `test_toc_paths`, new at revision 68 (toc-file-§5, LibKa0s#112), and `test_foreverdb_loads`, new at revision 78 (performance-§14, LibKa0s#150). `test_toc_paths` reads every comment line of `KickCD.toc` and fails on a `core\`, `modules\` or `settings\` path that no tracked file or folder answers, so a TOC comment naming a renamed or deleted file goes red; its second case plants a stale path to prove the check can fail. `test_foreverdb_loads` fails on any own `LoadAddOn` of ForeverDB outside `libs/`; KickCD reads no large data, so it passes by finding none. The suite-inventory gate fails the run until a new kit suite is declared, so a re-vendor cannot bring one in that runs nothing.

The kit **collects, then runs**: `test()` records a case and nothing executes until the runner decides to. This file's runner used to `pcall` each case body at registration time and short-circuit it under `--list`, which made the inventory a second code path through the same function and made "what has already happened when this case runs?" depend on where in its file the case sat. `--list` is now a pure filter over the registry and cannot disagree with the run.

One thing the kit's loader does not serve, and `tests/run.lua` supplies: almost every WoW-API read in this addon is written `_G.SomeAPI` (architecture-§1 forbids the deprecated bare globals, and the `_G.` prefix is what makes a Compat-bypassing read visible in review). The kit's per-chunk environment falls through to the process's real `_G`, which holds no client API — so `run.lua` publishes one kit-built environment as `mocks._G`, per instance, and `_G.X` resolves through the same mock table a bare `X` does.

## The stand-down suite: `tests/test_disabled.lua`

`slash-commands-§7` ships its own conformance suite, and every Ka0s addon MUST carry it. It drives
this addon through `slash-commands-§7`'s ten steps in order — baseline, disable through the single
write seam, the registration set, the timers, the frames, firing everything at it anyway, the slash
surface, the launcher, re-enable, and the latch's two holds — and the reason it exists is worth
knowing before you edit it.

**It asserts on the REGISTRATION SET, never on a handler's return value.** A case written as "call
the handler and assert it returned early" would certify the draw gate it exists to catch: an early
return is exactly what a draw gate does. `mocks.__registrationSet()` (`tests/wow_mock.lua`) is the
union of the kit's `__registrations()` — the AceEvent events, the bus messages and the buckets — and
this addon's own frame registry, because KickCD's frame model is the host mock's rather than the
kit's and the kind that matters most here is a frame: the per-unit `UNIT_SPELLCAST_*` cast-filter
frames. (`core/State.lua`'s combat listener is an AceEvent target, so the kit's half sees it.) Both halves **remove on unregister**,
which is what makes "the set is empty" falsifiable in the useful direction.

**Two things in it are easy to write unfalsifiably**, and both are commented in the file:

- **`__fire` versus firing at a target directly.** `mocks.__fire(event)` reaches the LIVE registration
  set, so over an empty registry it runs nothing — "no write, no line, no frame shown" would then be
  a statement about the harness rather than about the addon. Step 6 therefore fires at the RECORDED
  targets whether or not they are still registered, which is what proves a survivor would have been
  caught. `fireAt` answers how many handlers it reached, and the case asserts every recorded
  registration was reached (`testing-§12`): a 0 would mean the harness had nothing to fire at. A
  bus message's handler is the callable taken from `mocks.__msgRegistry` while it was live, since
  unregister drops it (KCD-10).
- **The timer step arms one first.** An addon idling in a headless harness has nothing scheduled, so
  "no timer is armed after disabling" is true of a stand-down that cancels nothing at all. A
  `SPELL_UPDATE_COOLDOWN` arms Cooldowns' coalescing throttle, and the case deliberately does not
  flush the queue before asserting — a flush would fire the pending timer and empty the queue either
  way. `baseline()` records step 1's `T_on`, the armed-timer count, and the re-enable case asserts
  the stand-up comes back to it. The cast bar's hold after a cast ends has a case of its own, armed
  by ending a real cast (KICKCD-F-01).
- **The launcher's grayed entries are clicked anyway.** Step 8 checks *Locked* and *Sim mode* are
  both grayed while disabled, then `Click`s and `ForceClick`s each: zero writes, and no sim panel.

**It was proved red before it was relied on**, one mutation at a time: making `NS.RefreshEnabledHold`
a no-op (which is exactly the draw gate this addon shipped before its LibKa0s v1.42.0 re-vendor) reddens steps 3, 4, 6 and
both latch cases; dropping `NS.State.StandDown` reddens the registration set with the combat listener
named; dropping Cooldowns' `_cancelRefresh` reddens the timer step; dropping the launcher's gate
reddens step 8 with `profile.locked` named as the write; passing any `liveVerbs` list at all
reddens step 7 on `/kcd config`; and not hiding the grids reddens step 5.

## Parking shared state: `T.withFocusLink` / `T.withViewedUnit`

Most suites run against **one shared instance**, so a case that changes session
state has to put it back. Doing that on the last line of the case body does not
work: the kit `pcall`s the body, so a case that goes red never reaches its own
last line and leaves the next case reading a fixture a *failure* set up.

Both pieces of state this comes up for are parked through the runner instead:

```lua
T.withFocusLink(true, function(cfg) ... end)   -- units.focus.link, restored always
T.withViewedUnit(function() ... end)           -- the shared Unit picker, restored always
```

Each parks the value, `pcall`s the body, restores, and re-raises the original
error at level 0 so the failure still points at the assertion that raised it.

They are a guarantee, not the repair of an observed break: `units.focus.link`
defaults to `true` (`defaults/Profile.lua`, the `focus` entry under `units`) and the viewed unit is written
without restore by every unit-page fixture, so a leak out of these cases reddens
nothing measurable today. Write new cases through the wrappers anyway — the first
case to render a Focus page without seeding the flag is the one that pays.

## Suite order and `--jobs`

`lua tests/run.lua --jobs N` (or `--jobs auto`) fans the suites out to N child runs of the same runner, each with `--shard I/N` (the vendored kit's `tests/_kit/framework.lua`). Every shard loads every suite file, so whatever a suite publishes at load time is there, but runs only its own **contiguous** slice of `SUITES` in `tests/run.lua`; the driver relays the shards' output in order and adds their counts up. `auto` picks N from the machine's CPUs and free memory, so the slice boundaries move from one machine (and one load) to the next, and **every suite has to stand on its own**: it may not lean on state an earlier suite left behind, and it must not leave behind state that a later suite would trip on. The kit has an `afterSuite` hook and no before-suite one, so a suite that needs state sets it up itself.

KickCD's suites need no helper for this today. The ones that need the full `OnInitialize → OnEnable` cascade, a WoW Forever world or a stood-down addon build their own instance through `T.load(init, enable, mutate, opts)`; the cases on the shared instance park what they move through `T.withFocusLink` / `T.withViewedUnit` (above); and the diagnostics contract runs on an instance of its own. The 2026-12-17 sweep found no order dependency: every suite passed alone on both kit profiles, and `--jobs 2, 3, 4, 5, 7` and `auto` were green on both.

To check one suite alone, run it as its own shard: `lua tests/run.lua --shard I/N` (and `KA0S_KIT_CLIENT=forever lua tests/run.lua --shard I/N`), where N is the number of entries in `SUITES` and I the suite's place in it. The green gate's two `--jobs auto` runs are what catch a new order dependency; a green `auto` run proves only the boundaries that machine picked, so when a sharded run goes red, bisect it with single-suite shards before guessing at a cause.

## What the frame mock does and doesn't model

`tests/wow_mock.lua` layers KickCD's half over the shared base in `tests/_kit/mock_base.lua`, overwriting per key (it reassigns 25 of the base's 74 keys and inherits 49). **LibStub and the Ace layer are the kit's** (#21): the strict LibStub, AceAddon with `NewModule` and the lifecycle, AceEvent's two CallbackHandler registries (the `(message, target)` fan-out, string methods, the recorded and validated event half, `mocks.__msgRegistry`, `mocks.__fireEvent`), AceConsole, AceTimer and AceGUI with `Release`. So every kit revision to them reaches this suite. The mock layers only what is KickCD's: its non-Ace library fakes and its AceDB, registered into `mocks.__libs`; the `SetHighlight` recorder, wrapped onto `AceGUI:Create`; `__enableAll`, one line over `AceAddon:EnableAddon`; and a `C_Timer` queue of plain functions drained by `__flushTimers`. Its frame stub — the frame model, in `tests/wow_mock_frames.lua` (#27), which `wow_mock.lua` loads root-relative with `loadfile(...)(root)` — carries **real state** for the properties the addon's correctness depends on — visibility (`Show`/`Hide`/`SetShown`/`IsShown`, with `IsVisible` walking the parent chain), geometry (`SetPoint`/`GetPoint` round trip, size, scale with `GetEffectiveScale` as the product down the parent chain), alpha, text, color, and `StatusBar` min/max/value. Two C-side seams that accept 12.0 **secret values** are modeled deliberately, because they are the only correct way to branch on a secret: `Frame:SetAlphaFromBoolean` (which also records the raw flag, so a suite can prove the secret was passed through rather than read) and `C_CurveUtil.EvaluateColorValueFromBoolean`.

**The WoW Forever world** (`tests/wow_mock_forever.lua`, MKF-KC-02). The kit's `forever` profile changes the project constants, the build and five globals and nothing else, so under it the mock above still serves a Retail Hunter. A case that needs WoW Forever loads with `T.load(init, enable, mutate, { world = "forever" })`: the loader stamps the forever profile on that instance whatever `KA0S_KIT_CLIENT` says, then applies the world before the case's own `mutate`, so the case runs the same on both kit profiles. The world is Forever 1.60.1.71037's: nine classes at their real ids, one spec per class at its real id (1482 Mage ... 1491 Warrior) with no icon, the spec count only as `C_SpecializationInfo.GetNumSpecializationsForClassID` (the bare global absent), `GetAllClassIDs`, `GetNumClasses` answering 9 so a `1..count` loop loses Druid, `C_SpellBook` with ranked known sets taught by `mocks.__learn(ids, bank)` (each rank its own id; bank 0 the player's, 1 the pet's), the deprecated `IsPlayerSpell` / `IsSpellKnown` shims absent, no 61304, regional names (`Mock Mockwood`), and typed secrets. `T.typedSecrets` installs the typed secrets alone, from a mutate hook, on a mock of either client: a `Kit.secret` wrapper whose `type()` is the underlying value's and an `issecretvalue` that says yes for it, because the client's secrets keep their type and code that dispatches on `type()` before it asks `IsSecret` must go red here. The base mock carries `C_SpellBook` (everything known) and `Enum.SpellBookSpellBank` for both clients. The shared instance does not use the world until the addon's Forever seeds and rank resolver land; `tests/test_forever_world.lua` pins the world's shape. **The Retail-shaped world's seed** (MKF-KC-11): an instance loaded with no `world` under `KA0S_KIT_CLIENT=forever` takes every Forever branch over the Retail Hunter above, so `tests/run.lua` (`retailShapedSeed`) points its seed accessors, `Database.DefaultSpells` and `Database.RaceCastStoppers`, at the Retail tables keyed by that world's own spec ids, and answers `Util.OneSpecPerClass` false (MKF-KC-13) because those ids are Retail's specs: the absent-key seed, the per-client count and every other Forever path still run, over data the world can use. A case that loads the WoW Forever world gets the real Forever seed on both profiles (`tests/test_seed_clients.lua`). `T.ka0sDefault(opts)` pins Ka0s Default as the default skin for a case that measures its pixels, so those cases hold on both kit profiles.

**Known limitation: the hybrid default instance** (KC-REV-2). Under `KA0S_KIT_CLIENT=forever`, an instance loaded with no `world` (the shared instance, and most cases) is a state no real client has: WoW Forever's project constants over the Retail Hunter mock, with `retailShapedSeed` in `tests/run.lua` handing it the Retail seed tables and Retail spec ids and answering `Util.OneSpecPerClass` false. So `SpellRanks.Resolve`, the Cooldown Manager gate's absence and `_SeedAbsent` run there over Retail lists. Real WoW Forever behavior is covered only by the cases that load `{ world = "forever" }` (`tests/test_seed_clients.lua`, `tests/test_spell_ranks.lua`, `tests/test_sim_clients.lua`, `tests/test_spells_page_clients.lua`, `tests/test_admission_clients.lua` and the rest that opt in). Read the forever run's total as "every case holds under Forever's constants", not as that many checks of Forever behavior. The follow-up is to make the Forever world the default under the forever profile and pin the Retail-only cases (about 195) with `T.RETAIL_ONLY` or a Retail mutate hook.

**Curve evaluation reads the control points.** `__makeDurationObject(remaining, total)`'s `EvaluateRemainingDuration` / `EvaluateTotalDuration` walk the curve they are handed and return the value of the last point at or below the queried time — neither returns a constant. The separate `total` is what lets a suite tell a GCD lockout from the tail of a real cooldown, which is the distinction the icon's alpha / tint / swipe-suppression curves are actually making (`tests/test_icongrid_gcd_classify.lua`). This is load-bearing for the same reason `IsShown` is: the addon's curves are per unit and built from config, so a stub that ignores the points makes "this icon used ITS unit's curve" and "this icon used some other unit's curve" the same observation. A per-unit curve regression shipped green through exactly that hole (see `tests/test_icongrid_curve_link.lua`); the fix was to model the evaluation, not to add more assertions on the curve objects.

This fidelity is load-bearing, not convenience. Against a blanket no-op stub, `IsShown()` returns the frame — permanently truthy — so "the grid hid itself" and "the grid did nothing" are the same observation, and every visibility mode looks alike; `SetText`/`SetValue` go nowhere, so the cast bar's whole render path is unobservable. Anything **not** in that list keeps a self-returning no-op, so unmodeled chains stay inert. `CreateFrame` also records every frame it builds; `mocks.__findFrame(event)` reaches a file-local frame that has no published handle, so a suite can fire its `OnEvent` without widening the addon's public surface. AceEvent registrations (such as `core/State.lua`'s combat listener) are fired through the kit's `mocks.__fireEvent(event, ...)` instead.

Where a module's decision logic is a file-local, it is published on the module purely so the harness can reach it — the idiom `Castbar.AutoSizeLong` established. Current examples: `Castbar.{UnpackColor,TruncateName,StateConfig,ToSetPoint,Fetch*,StructureSignature,ResolveBarSize}`, `IconGrid.{VisibilityMode,ShouldBeVisible,InstanceCasting,MasterEnabled,SafeUnpackColor,UnpackGlowColor,TriggerSatisfied,PlainStateMoved,CurvesFor,CurveSignature}`, `Cooldowns.{MaterialChange,StateChanged,MasterEnabled}` and `Spells.{ValidateSpellInput,SpecOrder,SortedKeys,TitleCaseToken,ClassDisplayName,GetSelection,SeedSelectionToPlayer}`. (`Spells.MoveTo` left the list when the drag's splice became `Database:MoveSpell`, a real verb the harness calls directly.) (`Helpers.SnapToStep` was on this list; step snapping is `LibKa0s-Options-1.0`'s now, and `tests/test_options_panel.lua` asserts the name does **not** come back.) Internal call sites keep using the locals; nothing in the addon calls through these fields.

`Castbar.ResolveGridFrame` looks like it belongs in that list but does **not**: `modules/Castbar_Skin.lua` genuinely calls it to resolve the auto-size reference frame, so it is a real cross-file dependency rather than a harness hook. Its comment says so, to keep a future dead-export sweep from mistaking it for one. The same holds for `Castbar.{Instances,Cfg,ForEachEnabled,IsVisible,ApplyVisibilityMask,LogCastOutcome}`, which `modules/Castbar_Events.lua` binds at load because the event and message handlers moved there (#24).

The **authoritative test count and per-suite breakdown** live in the generated inventory at [test-cases.md](test-cases.md) — never a hand-typed number here. Regenerate it (and see the current total) with `lua tests/run.lua --list > docs/test-cases.md`. `lua tests/run.lua --list` is a non-executing listing mode: it loads every suite, prints the full inventory to stdout, and exits without running a single test.

## Testing against the vendored library

`tests/run.lua` loads every `libs/LibKa0s/*.lua` file before any addon file, in
`LibKa0s.xml`'s own order — **derived from that XML** by `Loader.xmlFiles`, not
typed in the runner. The TOC pulls the library in through the one `.xml`, which
`Loader.tocFiles` deliberately skips, so this list used to be hand-maintained in
every runner in the collection; a short list does not raise, it just leaves the
dependent major unregistered, the host's setup file falling back to its stub, and
the suite happily measuring **the stub** — green, and testing nothing
(testing-§9).

`tests/test_coresetup.lua` pins the three things the derivation cannot guarantee
on its own: that the derived list is the one the runner actually **fed** the
loader and is not empty, that every path in it resolves on disk, and that the
TOC-derived addon list leaks no `libs/` entry back in (which would load a library
file twice, and out of XML order). The suite list is the third list testing-§9
names: `Kit.run` asserts it against `tests/test_*.lua` on disk in both directions
before it loads a single case, and `test_coresetup` calls
`Kit.assertSuiteInventory` again so the gate has a name in the inventory.

The degraded path is exercised by a **real load**, never by hand-stubbing:

```lua
local inst = T.load(true, false, nil, { libFiles = {} })   -- LibKa0s absent
```

`tests/test_surface_parity.lua` carries one `Kit.assertSurfaceParity` case per
adopted seam whose degradation stub answers members — Core (the namespace and the
printer), DebugLog, Slash (both `NS.Slash` and `NS.Slash.cli`), Options and
Schema (the instance against a live instance with the two-table form, and the stub
library `NS.Settings.HostSchemaStub` against `LibKa0s-Schema-1.0` by name, with
`STRINGS` ignored because the stub's refusals are this addon's own words) —
reporting **every** divergence in one message rather than the first
(testing-§8, anti-pattern #56). The question it asks is "what does the library
export today?" rather than "what did somebody remember to list": a re-vendor that
adds a member forces a decision. A member that is live-only *on purpose* is
recorded in the case's `ignore` list, as data, with the reason — the library's
own string resolvers and the widget makers and layout constants `options-ui-§1`
forbids a host copy of.

The three library-backed seams — DebugLog, Slash and Options — call the kit's
**by-name** form, `assertSurfaceParity(stub, "LibKa0s-Options-1.0", ignore)`:

* The live half is **named, not rebuilt**. `tests/run.lua` registers it with
  `Kit.setSurfaceSource`, and it has to be explicit — each of the three stubs
  mirrors an *instance* (what `lib:New(descriptor)` returned), not the library
  table `LibStub` answers for the same major, so `Kit.expose`'s auto-wiring would
  resolve the wrong thing and report members no stub was ever meant to carry.
* Only the **public** members are walked (`Kit.publicMembers`): `MAJOR`, `MINOR`,
  `MODULES` and every `__`-prefixed key are the library talking to itself across
  its own file boundary, and a stub does not mirror them. That rule is the kit's
  now, so a re-vendor that publishes a new internal needs no edit in this repo.

Core keeps the four-argument form (`assertSurfaceParity(live, degraded, label,
ignore)`) because `NS` and `NS.Util` are this addon's own namespace, not a
major's surface: there is no name to look up.

What parity cannot catch is a stub with the right member set and a **wrong
implementation** — a hand-copied line format or ack string. That is
`debug-logging-§7`, and it stays with the source-scan cases in
`tests/test_debuglogsetup.lua`.

`tests/test_options_panel_degraded.lua` additionally pins `#NS.Settings.Schema` against
the fully-loaded environment — the only thing standing between the options stub
and a silent half-load — and exercises a **write** through the degraded settings
path (`SetAndRefresh` then `RestoreAllDefaults`), not only a read.
`tests/test_settings_log.lua` runs that degraded `RestoreAllDefaults` with debug
on and pins that it logs exactly one `[Set]` line, the profile handler's
(`debug-logging-§10`), as the live path does.

`tests/test_layers.lua` pins the frame-layering map (frame-layering, item 030). It installs the kit's
frame-layer recorder (`tests/_kit/mock_layers.lua`) on a fresh instance before any source loads,
clearing the base mock's `__level = 0` seed so a frame with no explicit level reads as parent + 1,
and asserts each frame class's strata and level against `NS.Const.LAYERS`: the icon ladder (swipe <
border < glow host < glow < text overlay, the glow started with `ICON.GLOW`), the cast bar ladder
(fill < border < spark and text overlay), the cast bar above its grid, both drag handles above the
cast bar, the label over the bar it is attached to and re-leveled after each reparent, and the sim
strip over all of it. Two static gates close it: no `SetFrameStrata` literal, and no unnamed or
absolute `SetFrameLevel`, in `core/`, `modules/` or `settings/`.

The skin (`LibKa0s-Skin-1.0`, the 2026-10-29 skinning rollout) has seven suites of its own, each on a real load
with the vendored library. `tests/test_skinsetup.lua` pins `core/SkinSetup.lua`: the owner and its
facade, the eight `skin.*` keys and their `skipRender` rows on the Skin tab, `/kcd set` refusing an
unregistered skin and reaching each half, a copy repainting once, a profile switch and reset, and the
owner handed to every `LibKa0s-Widgets-1.0` factory and tool descriptor. `tests/test_skin_settings.lua`
pins the settings pages: the AceGUI widgets the addon acquires painted past the proxy under a
non-default skin and released stock, nothing painted under the defaults, each token equal on Ka0s
Default to the literal it replaced, and the AceGUI-missing label put on the settings panel (`S.Text`'s
`panel`), so Ignore settings panel gives it back stock, live. `tests/test_skin_hud.lua` pins the HUD:
the sixteen companions and their defaults, the HUD drawing `NS.SkinResolve`'s answer (each
`LibSharedMedia` fetch is recorded), Ignore fonts drawing every HUD text's stored face and the charges
badge's `NumberFontNormal` face (LibKa0s v1.81.0), a skin switch repainting with no stored value moved
and nothing resolved while stood down (counted at `NS.SkinResolve`, since every skin's HUD face is also
its title face, which the library's tool surfaces fetch), and the one-time reset running once per
profile. `tests/test_skin_picker.lua` pins the first-run picker: its spec, the login and profile-event
showings, the combat hold, the stand-down, and the real window's title (*Choose a skin*) and owner line
(`frame.ownerLabel`, *Ka0s KickCD*), Apply, close and gear, and the eye in unlock mode (R6-PV): a picker opened with the frames locked unlocks them through `NS.SetLocked`, the eye locks and unlocks, Apply, the close control, Escape, the gear and `NS.HideSkinPicker` each relock, frames already unlocked are left alone, a `/kcd lock` made while up is not undone, a profile switch relocks the old profile and not the new one, and a reset keeps the reset profile's lock. `tests/wow_mock.lua`'s AceDB fires `OnProfileShutdown` before a switch, as AceDB-3.0 does. `tests/test_skin_notice.lua` pins the one-time skin notice on a stood-down addon: no picker at a disabled login, an unclaimed notice left unrecorded and a claimed one recorded, and no retry timer armed in combat (KCD-1); and, enabled, the combat retry the library's `O.SkinNoticeArm` owns (LIB-PCS-25, LibKa0s v1.129.0): one retry however often the notice is asked, the notice claimed once combat ends, a canceled retry asking nothing, and no hand-rolled `NOTICE_RETRY` left in `core/SkinSetup.lua`. `tests/test_skin_fonts.lua`
pins what LibKa0s v1.82.0 asks of the seam: the Font outline (`skin.outline`, stored through the write
seam and applied at load, on a profile event and on its row's write), `/kcd skin` (its row after
`config`, the spec it hands `O.SkinVerb`, the library-absent line), From skin on every Font flags row
and the one-time v6 → v7 step, and the HUD size scale (13 under Obsidian for a stored 12 on the
skin's face, 12 on its own face or under Ignore fonts), and the one-time v7 → v8 step that keeps a
picked HUD face off the skin's font (D-15). `tests/test_skin_flip.lua` pins the colors and shadows on
the skin (FS-KC-FLIP): the fifteen companions, Ka0s Default's pixels, a skin switch through spies on the
drawing setters, the shadow's font object and cache, the v8 → v9 step on stored partial profiles, gloss
on the kit's paint recorder (`tests/_kit/mock_paint.lua`, or it passes vacuously) and the Spells rows'
status mark. `tests/test_class_color_follow.lua` pins "Use class color" as it draws (FB-KC-01,
options-ui-§17): a class that resolved first, then the skin's color while its companion is on, then the
swatch (`NS.SkinHudColor` over LibKa0s `FollowColor`); the player stand-in while unlocked or in Sim mode
(`NS.ClassStandIn`) on the labels and the cast bar's fill, background and time text; and the label and
cast-bar repaint on PLAYER_TARGET_CHANGED and PLAYER_FOCUS_CHANGED. The kit's two gates (revision 50, `skinning-§1`) take this addon's facts from
`tests/skin_facts.lua`: `tests/_kit/test_skin_values.lua` fails a typed color or texture no kit category
or cause-naming row takes, and `tests/_kit/test_skin_switch.lua` flips a probe skin, whose every token
has a value of its own, and fails a declared surface that draws the same. The surfaces run on one
enabled instance, so the real `OnSkinLooksChanged` listeners do the redraw. Coverage is that list: a
surface left out of it is not tested. From kit revision 58 (LibKa0s v1.108.0) each setter family
moves on its own: the borders and the cast bar fills declare `expect = "texture"`, the fills hold their
color (a cast state, MC), and the charges badge carries a shadow probe (`expect = "shadow"`, SD-SK-KC.1).
`tests/wow_mock_frames.lua` answers `GetStatusBarTexture` only on a StatusBar, since the kit's spy walks it.
`tests/test_surface_parity.lua` holds the degraded Skin facade to the live one key for key and the
host copy `NS.SKIN_FALLBACK` to the library's Ka0s Default values. What a skin looks like in the client
is [smoke-tests.md](smoke-tests.md)'s SKIN checks.

The fade (LibKa0s#98, `core/FadeSetup.lua`) has one suite, `tests/test_fade.lua`. The kit's mock sets
`LIBKA0S_FADE_MODE = "instant"` (kit revision 76), so every other suite sees a show or a hide complete
inside its call and asserts end states unchanged. `tests/test_fade.lua` switches the fader to
`W.FadeMode("live")`, steps it with `W.FadeStep(seconds)` or ends it with `W.FadeFinish()`, and
restores the environment's mode with an explicit `W.FadeMode(nil)`. Per display family (the icon
grid, the cast bar) it pins the fade-in to the resting alpha (the grid's Master alpha), the fade-out
to hidden with the resting alpha put back, a show during a fade-out reversing it without a hide, 0 s
and the switch off as instant, and the interruptible-only mode keeping an uninterruptible cast at
alpha 0 through the fade-in (through the mock's `SetAlphaFromBoolean`) with no fade-out at the cast's
end. It also pins the Window tab's four rows (a Tool window scale write resizing the open debug
console, LibKa0s#167; its tooltip naming the windows KickCD opens, LibKa0s#179) and that `W.FadeConfig("KickCD")` reads the live
profile, and (test and sim re-look 2026-12-16, TS-3) runs the masked fade on Retail with the kit's
typed secrets (`T.retailClient`, `T.typedSecrets`): every fade step of the grid and the cast bar
hands `SetAlphaFromBoolean` the cast's very `Kit.secret`, and nothing raises. The simulator's suites
run instant fades too, apart from two live-fade blocks: `tests/test_sim_e2e.lua`'s (below) and one
`tests/test_sim_checkbox.lua` case (TS-4: the Sim mode box reads unticked, and the open page
repaints, the moment `/kcd sim panel` closes the idle panel, while its frame still fades out). What the fade looks like in the client is [smoke-tests.md](smoke-tests.md)'s FADE checks.

The settings the 2026-12-24 coverage run built (docs/settings-coverage/2026-12-24/, PIL-BLD-KC) have
one suite, `tests/test_settings_coverage.lua`. Per item it pins the three things options-ui-§28 asks
of a new setting: the default draws or acts exactly as the code did before the setting existed, the
bounds hold on `/kcd set` (and a hand-edited SavedVariable draws clamped), and the value reaches the
draw or the decision it names. For the icon grid: the countdown's offsets and the badge's anchor
point at `SetPoint`, the swipe at `SetDrawSwipe` (stubbed per icon, since the frame mock does not
record it), the text dim on the art rather than the button, the item count on the badge with a
secret count read as none, and the badge's font size read from `NumberFontNormal` at load. For
the cast bar: the time format at the per-frame text and read from the cast's cache rather than the
profile (a seam write refreshes it mid-cast), the hold armed at the cast's own end and canceled by a
new cast (with `C_Timer.NewTimer` captured, not run), and the scale and opacity at `SetScale` and the
mask's alpha. For the positions: the rows' per-unit defaults, a typed X at the grid's `SetPoint`, a
drag writing the keys the rows read, and the free cast bar's rows shown only while Free. Through the
settings rework of the same day: Unit visibility's default following General visibility on both units,
a unit's own mode reaching its grid's gate, its cast bar's gate and `Fade.Masked` while the other unit
keeps General's, placement outranking both units' own modes while unlocked and the modes ruling again once re-locked (test and sim re-look 2026-12-26, TS-4), and Frame strata at MEDIUM by default and at the set strata on the grids and cast
bars with the cast bar's band still over the grid's.

Tracked items (KickCD#5, `core/Items.lua`) have one suite, `tests/test_items.lua`. On a client
whose `C_Item` it reshapes per case, it pins the `"item:N"` key helpers, the item readers' client
ladder, the spell-list writer storing and finding item rows by key, the cooldown poll, the grid
drawing an item the player has and hiding one they do not, the bag and equipment events rebuilding
only when a listed item's possession moved, and the `/kcd spells` verbs taking `item:<id>`. The
`item` scenario's suites are the simulator's, below.

The simulator (`LibKa0s-Sim-1.0`, KickCD#38) has its own suites and a shared fixture. The first two
pin the prerequisites the seam stands on (the Compat readers and the one dispatch), the rest the
simulator itself:

| File | What it pins |
|---|---|
| `tests/test_compat_client.lua` | `core/CompatClient.lua` (MKF-KC-01; clients-§3, clients-§4, forever-quirks-§4): the client questions and the whole-name reader on a library load and a library-absent load, under the running kit profile; no other shipped file reads a `WOW_PROJECT_*` constant or `RegionalUniqueNamesEnabled`; the TOC slot between `core/Compat.lua` and `core/SimSetup.lua` |
| `tests/test_forever_world.lua` | The WoW Forever mock world (MKF-KC-02): a Forever client on both kit profiles, nine classes at their real ids and the class loop that loses Druid, one spec per class at its real id, the spec count namespaced and the bare spec globals absent, `C_SpellBook` knowing a rank only once taught and per bank, the deprecated shims absent, no 61304, First Surname names, typed secrets with the world and alone |
| `tests/test_spells_forever.lua` | WoW Forever's default lists (`defaults/Spells_Forever.lua`, MKF-KC-08): one list per class at its `Const.SPEC_FOREVER` id, the ruled membership in the ruled order (Pummel first, Gouge and Intercept, R6 and R7), interrupts leading where a class has one, the stored entry shape, War Stomp in the four Tauren classes and the one Forever racial, every shipped entry an accepted ruling in `tools/seeds/rulings_forever.json` and every accepted ruling shipped, `defaults/Spells.lua` byte-identical to the port's base (a pinned digest), the Retail tables untouched, and the TOC slot |
| `tests/test_spell_ranks.lua` | The one rank resolver (`core/SpellRanks.lua`, MKF-KC-09): `defaults/SpellRanks_Forever.lua` held id for id to the frozen seed run's rank families; on WoW Forever a row resolves to the highest known rank (the pet's bank too), usable when any known rank is (critic C3), the known set cached until `Invalidate` and never walked by a poll; every consumer (the poll, the ready flag, the icon and its dedupe, the ticker, the tooltip, the simulator's kick, the diagnostics line, the Spells page's icon and known mark, `AddSpell` storing the family); on Retail identity, byte for byte (the Forever table never read, `IsUsable` one value, two rank ids two rows, every client read asked the stored id); Feral Charge's form override (MKF-KC-10): the bear charge's cooldown and icon under the stored id, the slot kept and never ready in cat form, the base id with no form aura, a form change re-read on `UPDATE_SHAPESHIFT_FORM` routed to both rebuilds on WoW Forever and registered nowhere on Retail |
| `tests/test_seed_clients.lua` | Seeding per client (MKF-KC-11): on WoW Forever a fresh profile holds the nine Forever lists and no Retail pair, an out-of-date profile gains the absent lists and keeps its Retail pairs, an emptied list keeps its key and is never re-seeded, a Tauren Warrior's War Stomp once, the racial from Forever's table, the customized count over Forever's pairs only, the one-list reset and resetall from Forever's lists; on Retail every Retail pair seeded with the Forever tables never read, and a populated profile never re-seeded |
| `tests/test_admission_clients.lua` | Adding a spell per client (MKF-KC-12, owner ruling R8): on WoW Forever the live pair admits a known spell, any rank of a known family, a pet's spell and an unlearned spell on the class's Forever list, refuses anything else in words that name no Cooldown Manager, and `/kcd spells add` follows; another class's list takes any spell; the Cooldown Manager set, its tag, its invalidator and the `cmcache` section are absent there (the viewer API is a trap). On Retail the gate still refuses an untracked spell with its own line, and the invalidator and the section are still there. The Retail-only gate's own cases elsewhere are declared skips on the forever profile (`T.RETAIL_ONLY`) |
| `tests/test_spells_page_clients.lua` | The Spells page, the `/kcd spells` words and the class checks per client (MKF-KC-13, critic C6): on WoW Forever the spec maps reach Druid through `Compat.ClassIDs`, a spec's token is its class's and a Retail token (ARMS) is refused, an early nil spec falls back to the class's one spec, a Retail-only class is unknown, `reset` refuses a Retail token or class and writes no orphan list, a CLASS alone names its list for every verb, the words say `[CLASS]`, the picker reads `Class` with one name per row, the page opens on the player's own class, the Defaults popup speaks of a class; on Retail the picker, the tokens, the classes, the words and an unvalidated reset are as before |
| `tests/test_spec_reads.lua` | The spec reads both clients share (MKF-KC-04): a spec id of 0 or less is no spec on both clients; the spec count is the namespaced `C_SpecializationInfo` member and the deprecated bare global is never read; the per-class spec read passes the global through; the spec names and the editor's order come up on WoW Forever (Warrior 1491) and keep Blizzard's order on Retail |
| `tests/test_interrupt_flag.lua` | A cast's `notInterruptible` when the client hands nil (MKF-KC-05): on both clients a plain nil reads false in the cast and the channel record and at `SetAlphaFromBoolean`, a plain flag is kept, and a typed secret passes through untouched |
| `tests/test_debug_secrets.lua` | The two cast dumps against typed secrets (MKF-KC-06): `/kcd debug castbar` reports a secret `notInterruptible` as secret, never through the plain-value arm a secret boolean's `type()` would pick; a secret name, `UnitIsUnit` or `UnitCanAttack` renders `<secret>`, never joined or branched on; both dumps name the unit in full (First Surname on WoW Forever, the name without the realm on Retail); `/kcd debug interrupt` describes a typed secret flag as secret |
| `tests/test_compat_units.lua` | `core/Compat.lua`'s unit and cast readers (KC-01; host contract H1): each reader passing the unit through and answering the API's value (every return, nil holes included), its documented absent value with the API gone, `UnitCanAttack` asking with the player first, `NewDuration` building, setting and answering nil without raising on every failure; and every converted call site (`GetCastingInfo`, `State.IsHostileUnitCasting`, `State.ApplyInterruptibleAlpha`, `IconGrid.InstanceCasting`, the grid's interruptible resolve, `Castbar:Reevaluate`) going red if it still reads `_G` rather than the swapped `NS.Compat` members |
| `tests/test_event_routes.lua` | `core/Events.lua` (KC-02; host contract H3): `NS.DeliverEvent` running exactly the still-registered AceEvent routes (Cooldowns once, every module on `PLAYER_TARGET_CHANGED`, `core/State.lua`'s boot listener) and only the armed cast filters for an event's unit; nothing for a disarmed filter, a stood-down addon (with no latch check of its own) or an event nobody registered; a raising handler costing only itself and naming itself on the console; `NS.SafeRegisterEvent` direct registrations staying out of the routes; one record per target and per (module, unit) filter; and an unreadable AceEvent registry answering 0 once |
| `tests/test_sim_seam.lua` | `core/SimSetup.lua`: `NS.SimSeam:Unwrapped()` empty after the whole addon loads (host contract H2), the wrapped and PURE key sets, an idle member answering live, the TOC slot under its `# LOAD-BEARING:` comment, both stubs held to a live instance and the live seam in both directions (H9), and the `sim` row (H7) with the major absent, with LibKa0s absent, and while disabled |
| `tests/test_sim_world.lua` | `modules/SimWorld.lua` (host contract H1): the cooldown, GCD and charge answers and their expiry timers (fired through `NS.Sim:After`, canceled by `ClearCooldown`), the target/focus units and the client's positional cast and channel returns, `GetCastingInfo` composing from them, the idle seam answering live, the providers' `fallback(...)` with no world, `CanBuild`, the item answers (TS-1, TS-2: a listed item carried and ready, `UseItem`'s cooldown and its `BAG_UPDATE_COOLDOWN` expiry, `ClearItemCooldown`, `SetItemOwned`, a worn item equipped, an unlisted one answering live, `W.PROVIDED`'s fourteen keys), and the TOC slot after `modules/UnitLabel.lua` |
| `tests/test_sim_session.lua` | `modules/Sim.lua` (host contract H4, H5, H10): the nine scenario-free refusals, each alone and peeled off in order, and `item`'s own (TS-3: no enabled item row, a disabled one too; a list of items alone meeting the no-spell line first), each printing exactly its line and building nothing, behind the library's unknown-scenario and already-running refusals; `ResolveSpells`; a good start (the `STARTED` line, `Cooldowns:Rebuild` on the world with every watched spell ready, kick 57994 and CC 192058, the panel asked to show, `ready()`); `deliver` reaching Cooldowns' handler; the stop dropping the world and re-syncing the engine with the seam off (no `PLAYER_REGEN_ENABLED` on a `combat` stop or without simulated combat); KickCDDB byte-identical across a start, a step and a stop (H4); an unknown step kind; the panel's idle preview, step labels, step tips and `anchorTo`; the `sim.stepDelay` row (0.5 to 10 s in 0.5 s steps, default 1, a value the slider cannot make refused), `DelayAfter` reading it, and a run waiting it between steps with a change landing from the next step (R3-SIM-KC); a listed item following the player's REAL possession after the stop, whatever the session answered (TS-2); a refusal, a start and a real-world stop making no text for the log while logging is off; and the TOC slot after `modules/SimDrivers.lua` |
| `tests/test_sim_interference.lua` | The real world interfering with a session (KC-06; host contract H5, H6, H8): a REAL `PLAYER_REGEN_DISABLED`, `PLAYER_ENTERING_WORLD` and in-group `GROUP_ROSTER_UPDATE` stop it with `combat`, `world` and `group` (real combat stays set), a simulated one never reaches the watch, a profile switch stops it with `profile` and the Lock frame write with `unlocked`; `unlock`, `toggle`, `NS.ToggleLock` and `resetall` refuse with KickCDDB unchanged, and so do `spells reset`, `spells resetall` and the Spells Defaults popup (TS-1); `disable` stops the session before IconGrid suspends; a real target change and cast start are absorbed; the watch registers only while running; and the diagnostics `sim` section, idle and running |
| `tests/test_sim_drivers.lua` | `modules/SimDrivers.lua` (KC-07; design-kc-sim §5.3): one case per step kind on a running session (`Setup`, KC-08, included), spying `NS.DeliverEvent` and the printer, asserting the exact event sequence and payload, the world edit, the detail and the `[sim]` lines: `Combat` (the session's `simCombat`, `NS.State.inCombat`), `Target` / `Focus` (named from `NS.SimScenario.ENEMIES`), `CastStart` / `ChannelStart` per unit showing the enemy with a `Cast-sim-<n>` GUID, `Interruptible`, `Delay` (TS-3: `UNIT_SPELLCAST_DELAYED` per unit with the cast lengthened, `_CHANNEL_UPDATE` for a channel, nothing with no cast, and the pushed-back cast ending at its new end), every `Kick` branch (no kick, no cast, uninterruptible, on cooldown with the seconds left, lands with `_INTERRUPTED` then `_STOP` per unit, re-look 2026-12-26 TS-2; a channel; a charge spell down to none), `PartyKick` (the same pair), `Complete`, `Cc` (30 s, the 1.5 s GCD on an on-GCD spell, not on the kick; no CC; on cooldown), `Die`, `Leave` (0 handlers, the session still running), `Expire` (the timer canceled, charges restored; `spell = "item"` clearing your item's cooldown, TS-1), `ItemUse` (TS-1: the cooldown, `BAG_UPDATE_COOLDOWN` then `BAG_UPDATE_DELAYED`, a second use on cooldown, no item tracked; re-look 2026-12-26 TS-1: an unworn stack of 3 drawn on the badge with Show item count on, 2 after the use, gone and back at 2, a worn item at 1, never below 1), `ItemGone` / `ItemBack` (TS-2: `BAG_UPDATE_DELAYED` hiding and restoring the icon still cooling, `PLAYER_EQUIPMENT_CHANGED` for a worn item, no item tracked); `DRIVERS` / `EVENTS` parity, the host's `Play` and `StepTip`, and the TOC slot between `modules/SimWorld.lua` and `modules/Sim.lua` |
| `tests/test_sim_e2e.lua` | `modules/SimScenario.lua` (KC-08; OWNER_SCOPE B4): KickCD#38's four scenarios, `item` (TS-1, TS-2) and `friend` (re-look 2026-12-30) end to end on the REAL engine, one case each, started with the member `NS.Sim:Start{scenario, seed = 0}` and played with `NS.Sim:Step()`, draining the zero-delay ticks after each step (the matrix below says what each asserts); one auto-run case (`RunVerb("start pull")`, then the clock advanced by the step delay until `FINISHED`); every timeline pure (two calls equal, nothing fired, nothing printed, every kind a driver); the panel's idle preview listing exactly the first scenario's step labels; the scenario table and the party; and the TOC slot after `modules/Sim.lua` under its `# LOAD-BEARING` comment. Every scenario case ends with `FINISHED`, a stop, KickCDDB byte-identical to before the start (H4) and no live timer. A fades-live block at the end (test and sim re-look 2026-12-16, TS-1, TS-2) plays `miss` and `pull` with the fader live and a stop mid-cast (the matrix's *fades live* row). A hold block (test and sim re-look 2026-12-26, TS-2, TS-3) plays `pull` with Target's hold set: the kick's end pair keeps the held bar until the hold ends, and a stop during the hold hides the bar and leaves no timer to run `Stop` (the matrix's *hold* row). The story here is Retail's, so every case pins the Retail client (`S.load{ client = "retail" }`) and runs the same on both kit profiles |
| `tests/test_sim_clients.lua` | The simulator's story per client and the Retail-only cast routes (MKF-KC-15, critic L2): on WoW Forever the party is Mockflame (Counterspell) and Mockshield (Shield Bash), named whole, the story's kickers picked by class, and an empty party without the library (FB2-KC-01: no copy of the library's rows); the enemies cast spells Forever has; the boss story has no charge step; the pull is a dungeon pull; only Counterspell and the bear Feral Charge are off the global cooldown (`Host.KickOffGcd`), so a Warrior's Pummel shows the GCD after the prepare; the refusal speaks of a class; all four stories play to their end for a Mage and a Warrior with KickCDDB unchanged, and so do `item` with a Healthstone listed (TS-1) and `friend`, which has no empowered step there and makes every known rank of your kick unusable at once (re-look 2026-12-30). On Retail the four kickers, the casts, the two charges and every kick off the GCD are as before. The `UNIT_SPELLCAST_EMPOWER_*` routes are on both filters on Retail and absent on WoW Forever (`Util.AddClientRoutes`) |
| `tests/test_probe.lua` | `/kcd probe` (MKF-KC-16, `modules/Probe.lua`): the four verbs and the usage line, the top-level verb and its `debug probe` alias answering the same line (KCD-7), the stamp (client, version, build, addon version), the start entry's parts, each rank's answers and the resolver's pick, the GCD spell's absence on WoW Forever and presence on Retail, a target cast's flag recorded as `"nil"`, plain or `<secret>`, an untracked unit skipped, a form change, a spellbook change recorded only when its answers moved, a pull's secrecy, the cap (the start entry kept, the dropped count in the status line), `plain`'s cut and types, a raising handler recorded as an `error` entry, nothing recorded during a simulation, and a refused start, stop or word as one `[Debug]` line with its guard |
| `tests/test_client_shape.lua` | The Retail · Forever shape (MKF-KC-17; clients-§2, §4, §6): the TOC's two numbers and no gating line, the missing-globals scan armed for both clients, the README's badge and supported-clients sentence, both suite runs named in `CLAUDE.md`, `DEPENDENCIES.md` and this file, `docs/forever-quirks.md`'s vendored block and own section, the documentation map, the per-client feature table naming every feature, each per-client feature present on its own client and absent on the other, on whichever kit profile runs, and `docs/smoke-tests.md`'s Client column and WoW Forever theme (MKF-KC-18: every FOREVER check names its client and leaves its `Result:` empty, the absence words, the Retail regression checks for each R8 fix) |
| `tests/test_sim_marker.lua` | What marks a running simulation, **inverted by AD-88-KC** (ruling 2 of the 2026-11-17 adoption run, LibKa0s#88, reversing KC-02's ruling D-13, whose cases pinned no strip at all): `modules/SimStrip.lua` loads after `modules/SimScenario.lua`; a start shows a sim-flavor `W.TestStrip` docked `dock = "anchor"` on each enabled grid's drag strip (PS-KC), parented to it, the block bounded by the label above it (its text, not its 1x1 holder, at a 200 px font too: TS-6) and an anchored cast bar on its edge, a layout pass placing the hidden drag strip's stack, one more on a FREE cast bar and none on an anchored one; a CONFIG_CHANGED re-docks; a hidden grid hides its strip; a disabled unit's grid carries none; no `HUD.MARKER` slot (the level is the library's); the stop hides them all and releases the bus; with no strip constructor the session runs on the panel alone. The step panel still opens at the start (the library opens it since Sim minor 5) with its close mark hidden, off `UISpecialFrames` (so Escape leaves it), and stays up across the steps; a stop gives the close mark and the one `UISpecialFrames` entry back. The pin is the library's since LibKa0s v1.130.0 (`PANEL.close = "session"`, Sim minor 8, LG-02), and a case pins that the descriptor asks for it and that no `Host.PinPanel` / `Host.UnpinPanel` is left; the cases read the panel by its documented frame name `KickCDSimPanel` (`tests/wow_mock.lua` publishes a named frame as a global, as the client does). |
| `tests/test_sim_start_panel.lua` | Every start of the simulation shows the step panel (FB2-KC-01, decision D2; LibKa0s v1.113.0, Sim minor 5): through the real `NS:OnSlashCommand` and the real panel, `/kcd sim start <scenario>`, the bare `/kcd sim` (panel, no session), a typed start after the player closed the panel, `/kcd sim restart` after `/kcd sim panel` hid it, the panel's Start, the Master controls Sim mode box and the launcher's `NS.ToggleSim`, each running panel pinned; the panel asked once per start; a refused start (grids unlocked) shows none; and a session's panel takes General > Window's *Tool window scale*, a change while it runs included, while the grid keeps its own scale (re-look 2026-12-30, TS-5). |
| `tests/test_sim_panel_header.lua` | The step panel's two header marks never sit on each other (RV-1311, the owner's report of 2026-12-12; the fix is upstream in LibKa0s v1.131.1): on the addon's real host, the idle `/kcd sim` panel opened before any session, and again after `/kcd sim start` and `/kcd sim stop`, shows its close mark, the strip lays a slot for it, and the settings gear sits left of it on an anchor of its own. Frames record their anchors, and `Show()` leaves `__shown` alone as the client's does, so the library cannot repair a mark it left marked hidden. |
| `tests/test_sim_real_name.lua` | Test mode and the simulator never put the player's real name on screen (LibKa0s#138, kit revision 75; RV-KC). The kit's guard is installed before load, so every frame the addon builds records its text and the player-name readers answer a sentinel; the unlocked preview, all four #38 scenarios, `friend` and `item` (with a Healthstone listed) on both clients run under `T.assertNoRealName`, and a planted read proves the check can fail. KickCD draws no player in either mode, so nothing is swapped for `Sim.SampleYou`; the suite keeps it that way. |
| `tests/test_sample_names.lua` | One source of sample names (FB2-KC-01, decision D1, LibKa0s#104): a source scan of the addon's own TOC files finds no `Sample*`/`Mock*` name inside a string literal (comments are prose), the scan proved falsifiable on planted lines, and `modules/SimScenario.lua` among the scanned files. |
| `tests/sim_support.lua` | Not a suite: the fixture the simulator suites share. `S.load()` builds a fresh enabled instance as an Enhancement Shaman (Wind Shear and Capacitor Totem on the default list, every spell known) with `GetTime` on the kit clock and a Lua `C_DurationUtil.CreateDuration` fake read off it, and answers `NS`, `mocks`, `advance(sec)` (time-ordered timer firing), `flush()` and `snapshotDB()`. `S.testSession(env, steps, opts)` / `S.withTestSession` inject a `test` scenario over `steps` into the live host's `NS.SimHost.SCENARIOS` and start the addon's own `NS.Sim` on it with the member `Start` (nothing plays until a step); by default the host's `Prepare`, `Refusal` and `Play` are swapped for the fixture's for the session's life, and `opts.host = true` keeps the real ones |

Every simulator case builds its own environment: a session binds its seam for good, and an earlier
suite may have replaced a Compat member by assignment on the shared instance, which is exactly what
`Unwrapped()` reports.

### The simulator's end-to-end coverage (`tests/test_sim_e2e.lua`)

One row per KickCD#38 scenario: the engine paths each case drives, and what it asserts the real
engine produced. The Enhancement Shaman fixture's Wind Shear (57994) is "your kick" and Capacitor
Totem (192058) "your CC".

| Scenario | Engine paths | Asserted |
|---|---|---|
| `pull`, Mythic+ pull, several kickers (visibility `target_casting`) | `PLAYER_REGEN_*` into `NS.State` and `COMBAT_STATE`; `PLAYER_TARGET_CHANGED` / `PLAYER_FOCUS_CHANGED`; `UNIT_SPELLCAST_START` and `_CHANNEL_START` through both cast filters into `Castbar` and the grid's visibility gate; your kick's `SPELL_UPDATE_COOLDOWN` through `Cooldowns` to `SPELL_STATE`; the party's `UNIT_SPELLCAST_INTERRUPTED` / `_CHANNEL_STOP`; the CC's 1.5 s GCD on every other on-GCD spell; a death clearing the target | `inCombat` on the pull; the target bar's `inst.current` and the target grid shown on the cast; after your kick `StateFor(57994).isActive`, the target bar stopped and `IconGrid:OnSpellState` reached; the focus bar on a channel, then stopped by Samplehunter; the kick still cooling and Mockflame's `[sim]` line; the CC active and each other watched spell active with a 1.5 s total; `UnitExists("target")` false and the bar stopped after the death; `inCombat` false at the end |
| `boss`, boss kick rotation | `Setup`'s `SPELL_UPDATE_CHARGES`; `UseCharge` and the recharge lockout through `GetSpellCharges` / `GetSpellCooldown`; cast 4's `UNIT_SPELLCAST_DELAYED` into `Castbar:OnCastDelayed` (TS-3); the compressed `Expire` | `StateFor(57994).charges` 2, then 1 (not locked), then 0 with `isActive` true; the target bar's record re-read at the pushed-back length; back to 2 and not active after `Expire`; 1 again after the fifth kick, the cast ended |
| `miss`, kick on cooldown, uninterruptible cast | an uninterruptible `UNIT_SPELLCAST_START`; the refused kick (nothing delivered); `UNIT_SPELLCAST_INTERRUPTIBLE` into `Castbar:OnInterruptibilityChanged`; a kick refused on cooldown; `UNIT_SPELLCAST_NOT_INTERRUPTIBLE` as the shield comes up mid-cast (TS-4) and a kick refused by it; `UNIT_SPELLCAST_SUCCEEDED` / `_STOP` for a completed cast; `Expire` | `inst.current.notInterruptible` true; the shielded kick delivers nothing; the interruptibility handler ran once for `target`; the kick lands; the next kick answers `on cooldown` and delivers nothing; the handler's second run is `_NOT_INTERRUPTIBLE` and the bar's record turns uninterruptible; the kick after it answers `uninterruptible`, delivers nothing and leaves the cast on the bar; `UNIT_SPELLCAST_SUCCEEDED` delivered for `target` and the bar stopped; the kick ready after `Expire` |
| `leave`, party member leaves mid-pull | `GROUP_ROSTER_UPDATE` with no KickCD handler; a focus clear; a target swap onto a cast in progress, snapped through `Castbar:Reevaluate`; your kick on it | the roster update delivered to 0 handlers, the session still running; the focus cleared; `Reevaluate` reached and the target bar on Bonecaller's cast; the kick active and the bar stopped |
| `item`, your item beside your kick (TS-1, TS-2; a Healthstone listed that the live client does not carry) | the world's item answers through `Items.Owned` / `Items.Cooldown`; `ItemUse`'s `BAG_UPDATE_COOLDOWN` through `Cooldowns`; `ItemGone` / `ItemBack`'s `BAG_UPDATE_DELAYED` through both modules' `OnItemsChanged`; the item `Expire`; the stop's bag-event cleanup | the item's icon drawn and ready from the first step, and its step label naming the item; cooling after the use; icon and watched state gone, then back still cooling; your kick landing beside it; ready after the expiry; no icon once the session stops |
| `friend`, a friendly caster, then a kick you cannot use (re-look 2026-12-30, TS-1 to TS-3; visibility `target_casting_interruptible`, glow trigger *Always*) | a friendly unit's `UNIT_SPELLCAST_START` into the visibility gate and `Castbar`; `SPELL_UPDATE_USABLE` through `Cooldowns`' refresh to the ready glow; Retail's `UNIT_SPELLCAST_EMPOWER_START` / `_STOP` through both cast filters | the grid hidden and no bar for the healer's cast, both up for the enemy's; your kick not ready, not active and its glow out while unusable; the refused kick delivering nothing and leaving the cast; ready and glowing again, then landing; the empowered cast on the bar as a channel, ended by `_EMPOWER_STOP` on a party kick and on its own time |
| fades live (TS-1, TS-2 of the test and sim re-look 2026-12-16; the fader live at 1 s each way, stepped with `W.FadeStep`, restored with `W.FadeMode(nil)`) | `miss` under the interruptible-only visibility; `pull` under *Always*; `/kcd sim stop` mid-cast under both; the stop's step (d) finishing the re-sync's fade-outs | `miss`: the grid and the target bar at alpha 0 through the uninterruptible cast's fade-in, at 1 after the shield breaks, ramping on the second cast and dropping to 0 at the step after the shield comes up mid-fade, hidden with no fade-out at the completion; `pull`: the first cast's bar fading in from 0 and the kick fading it out to hidden; the stop: the bar hidden, no fade running and no strip, under *Always* (red before step (d)) and the masked mode |
| hold (TS-2, TS-3 of the test and sim re-look 2026-12-26; Target's `holdAfterEnd` 1.5 or 3 s, visibility *Always*) | `pull` to its first kick: `UNIT_SPELLCAST_INTERRUPTED` then `_STOP` into `Castbar:EndCast` (PBR-KC-1); the hold's `C_Timer.NewTimer`; `/kcd sim stop` during the hold | both end events delivered for `target` in that order, `holdTimer` kept and the frame shown after the pair, gone after the hold; after the stop no `holdTimer`, the frame hidden, and the canceled timer calling no `Stop` |
| every scenario | the session's end | `FINISHED` on the last step; KickCDDB byte-identical after the stop (H4); no live timer once the stop has drained and the grid's lazy ticker has passed; `timeline(def, {seed = 0})` pure |

## Verifying the vendored copies

```
diff -r --strip-trailing-cr ../LibKa0s/LibKa0s libs/LibKa0s   # content — empty vs the CLAIMED tag
diff -r ../LibKa0s/LibKa0s libs/LibKa0s                       # bytes  — SHOULD be empty
diff -r --strip-trailing-cr ../LibKa0s/testkit tests/_kit      # content — empty vs the CLAIMED tag
diff -r ../LibKa0s/testkit tests/_kit                          # bytes  — SHOULD be empty
```

### When these diffs are supposed to be non-empty

They compare against the sibling checkout's **working tree** — whatever `../LibKa0s` happens to have
checked out — which is a different question from *"is the vendored payload the release this addon
claims?"*. The two questions give the same answer only while the library has tagged nothing newer
than the tag this addon has taken.

Between a library release and the re-vendor that carries it they disagree, and that disagreement is
the normal state rather than a defect. Re-vendoring to quiet them would be the actual mistake — it
would pull an untested library release for the sake of a clean diff. The two agree — `../LibKa0s`
checked out at the tag [`CLAUDE.md`](../CLAUDE.md) names, and all four commands above reporting
nothing — only in the window between a re-vendor and the library's next tag. That agreement is a
coincidence of timing, not the stronger guarantee the block below states.

**The authoritative comparison is against the tag `CLAUDE.md` names**, and that one must be empty at
every commit:

```sh
tag=$(grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9]+\.[0-9]+\.[0-9]+' CLAUDE.md \
        | grep -oE 'v[0-9]+\.[0-9]+\.[0-9]+')
rm -rf "/tmp/libka0s-$tag" && mkdir -p "/tmp/libka0s-$tag"
git -C ../LibKa0s archive "$tag" | tar -x -C "/tmp/libka0s-$tag"
diff -r --strip-trailing-cr "/tmp/libka0s-$tag/LibKa0s" libs/LibKa0s   # MUST be empty
diff -r --strip-trailing-cr "/tmp/libka0s-$tag/testkit" tests/_kit     # MUST be empty
```

One kind of line is expected in the first diff and is not a fork: `Only in
/tmp/libka0s-$tag/LibKa0s/media/icons: <name>` lines for the icons this addon does not declare.
From LibKa0s v1.75.0 the copy ships only the names on `CLAUDE.md`'s `LibKa0s icons:` line, directly
under the provenance line, so those lines are the declaration working; the kit's vendor_sync case
gates `media/icons` against the line (declared present and byte-identical, undeclared absent).

`tests/test_vendor_sync.lua` asks exactly this question inside the suite — it greps the tag out of
`CLAUDE.md` and reads that blob out of git — so **a green suite has already answered it**, and the
block above is only the by-eye version for when you want to see the hunks. Which leaves the
working-tree diffs above answering a real but different question: *how far behind the library is
this addon?* That is release planning, not a gate.

The tag lives in root `CLAUDE.md`'s provenance line (`Bundles [LibKa0s](…) vX.Y.Z (MIT).`,
documentation-§2) and nowhere else: there is no fallback to `README.md`, so a stale line is a red
suite rather than a silent one. **That line moves in the same commit as the vendored bytes**, never
as a follow-up.


The payload carries **art as well as code** now: `libs/LibKa0s/media/` holds the shared
icon set, pruned after the copy to the `LibKa0s icons:` line by the tag's own
`tools/prune-icons.lua` (LibKa0s v1.75.0 on), and the JetBrains Mono face (this addon shipped its own copy of that face under
`media/fonts/` until the LibKa0s-Media adoption; it does not any more). `diff -r` recurses
into it, and `--strip-trailing-cr` is meaningless on a `.tga` or a `.ttf` — the plain
byte diff is the one that matters for those, so a re-vendor that dropped a texture shows
up in the second command and not the first.

Run **both** halves before every commit — they are different findings. Nothing about
"the tests are green" will tell you the copies have diverged: the library's suite
passes against the library, and this addon's passes against a stale copy that still
works.

**Content differs** → a real fork in `libs/`, the forbidden state. Name every hunk.

**Bytes differ but content matches** → a line-ending divergence, not a fork. Both repos pin
`* text=auto eol=crlf` with LF blobs, so a working tree holding *either* ending reads clean to
`git status` and neither side's cleanliness proves anything. Establish which side drifted
(`file -b <path>`, and `git cat-file -p HEAD:<path> | file -b -` for what git stores) and
renormalize it. **Re-vendoring will not converge it, and the fix is never an edit to `libs/`** —
that makes a fork nobody knows about, which the next re-vendor reverts silently. Not
hypothetical: the bare single-diff gate this block used to publish produced a false accusation
against the one consumer whose checkout was actually correct.

## The seed check's own tests

`tools/seeds/seeds.py` (the seed check, [validate-seeds.md](validate-seeds.md)) carries its own
offline tests beside it: `python3 -m unittest discover -s tools/seeds -p 'test_*.py'`. They build a
tiny DB2 fixture in a temporary directory, so they need no network and no cache, and they cover the
seed parser, each reach source and spec gate, the evidence rules, every flag kind, both candidate
groups, the rulings guard and the writer (layout, CRLF, the corrected-id slot, idempotence).
`test_refuses_while_unruled` was mutation-checked on 2026-11-15: with `plan_apply`'s unruled guard
disabled it goes red, and restored it passes. They are part of `CLAUDE.md`'s green gate (SF-GATE-01), written
exactly as the contract's `## Gate` writes them, so they run before every commit.

`tools/seeds/test_forever.py` covers the `forever` flavor (`tools/seeds/forever.py`, MKF-KC-07) on
a tiny WoW Forever fixture: the flavor's files and product, the per-class reach (a tree line by its
`SkillRaceClassInfo` mask, never-learned rows and shared rune lines kept out, a talent through
`SkillLineXTraitTree`, a pet gated on its summon, both racial-line names), one candidate per rank
family at its `Rank 1` id (a same-name variant is no rank, a shipped rank suppresses the family),
the hand candidates (a racial reached as a racial), a first apply into empty lists (interrupts
first, the default layout), the bundle-flavor guard, the reports' names, and that the committed
`docs/seed-research/*-forever` bundle is fully ruled.

## Automated test records — the consolidated run

All four out-of-game suites go through one vendored runner, and every run is recorded
(`automated-tests`):

```sh
tests/_kit/run-automated-tests.sh                            # all four, writes a bundle
tests/_kit/run-automated-tests.sh --suite complexity          # a subset
tests/_kit/run-automated-tests.sh --suite lint --suite tests --no-bundle   # the green gate; writes nothing
```

There are **two checkpoints** — the run/commit and the tag — and a suite's answer differs between
them, so the table names both:

| Suite | Command | Gates the run and the commit? | Gates the tag? |
|---|---|---|---|
| `lint` | `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` | **yes** | **yes** |
| `tests` | `lua tests/run.lua` | **yes** | **yes** |
| `perf` | `lua tests/perf.lua` | no — recorded only | **yes** |
| `complexity` | `bash tests/_kit/run-automated-tests.sh --suite complexity` (lizard over the kit's sighted shadow, with function-count parity; kit revision 35; from kit 41 a crashed or bounded lizard run is a complexity fail with zeroed figures and a crashed bucket (`crashedFiles`), never a pass) | no — recorded only | **yes** |

**`perf` and `complexity` never fail a run and never block a commit** — they are measured, recorded
and diffed, not thresholded. A threshold that fails a run teaches everyone to reach for
`--no-verify`, after which the gate protects nothing and the habit remains. They contribute `amber`,
which is a signal rather than a stop.

**They do gate the tag.** The release gate requires all four suites at `pass` plus zero functions
above CCN 15, evaluated by `/dev-copilot:bump-version` from the `manifest.json` the release run writes
— not by the runner, whose exit code is unchanged. **A missing tool is a skip recorded with its
reason**, never a pass: at the release gate a `skip` is NOT EVALUATED rather than passed, so install
the tool and re-run.

The runner is **vendored** from `LibKa0s`'s `testkit/`; never edit `tests/_kit/`. A kit fix goes
upstream and is re-vendored.

**At release, not at commit.** A full bundle is produced as part of every version bump, before the
tag, with an `ANALYSIS.md` write-up. Commits are gated on lint + tests only; the **tag** is gated on
all four suites at `pass` plus zero functions above CCN 15.

Results live in [`automated-tests/`](./automated-tests/): `RESULTS.md` is one row per run across all
four suites plus the current complexity watch list — **one file, overwritten in place**, so its git
history is the trend line — and each `<YYYYMMDD-HHMMSS>/` is a frozen bundle of that run's raw
output. Bundles are never edited and never pruned.

`docs/complexity.md` was this addon's standalone complexity report through standard v2.18.0; it is
**retired** — its raw output is each bundle's `complexity.txt` and its trend line is `RESULTS.md`.

## The source-scan guard

Most suites here assert on *behavior* — drive the real code, inspect what it produced. `tests/test_slash_style.lua` also does something different, and it's worth knowing why before writing another guard like it.

It enforces the no-trailing-colon chat rule (slash-commands-§4, see [common-tasks.md](common-tasks.md#chat-output)) two ways:

1. **Behaviorally** — drive `/kcd help`, `debug`, `spells`, and the three diagnostic dumps, then inspect every line that reached `DEFAULT_CHAT_FRAME`. New sub-headers under those paths are covered without anyone adding a case.
2. **By reading the sources** — scan every `.lua` under `core/`, `modules/`, `settings/`, `defaults/`, `locales/` for a string literal ending in `:` that closes a call.

The second exists because the first has a hole that is not fixable by adding more cases: **the mock's `UnitExists` returns false**, so both `Castbar:DebugDump` and `Compat.DebugInterrupt` take their early-return branch and their deep section headers are unreachable headlessly. Five real violations lived in exactly those branches. A behavior-only guard would have passed on all five, and the 2026-07-18 audit's grep missed them too because it only inspected the help printers.

The scan needs no exemption list. The one legitimate `:`-terminated literal closing a call is a **separator** argument (`table.concat(parts, ":")`), and it is distinguishable structurally: a separator is *exactly* `":"` with nothing before the colon, while a chat header always carries text. Flag a non-empty prefix and `curveSignature`'s concat stays legal on its own merits — no filename or function-name whitelist to rot.

`tests/test_perfsetup.lua` carries the second guard of this shape, for the **`L` trap**, and it is the sharper example of when the shape is mandatory. Every LibKa0s module taking an `L` override resolves the descriptor's table before its own `STRINGS`; `NS.L` answers *every* key with a string (the standard's mandated metatable fallback), so `L = NS.L` in a descriptor renders raw SCREAMING_SNAKE keys for every key at once — and only in game. **This addon shipped it**: a perf panel titled `Ka0s KickCDPANEL_TITLE_SUFFIX`. There is nothing to drive: a descriptor field is not observable after `lib:New` returns, so behavioral coverage is not merely inconvenient here, it is impossible.

The guard scans the five seam files, and the interesting part is what it matches on. It flags any `L =` whose value can **evaluate to** the locale table, not one spelling of it:

```
L = NS.L                     -- the table itself                        OFFENDER
L = NS.L or { ... }          -- NS.L is always truthy, so: the table    OFFENDER
L = NS.L and { ... } or nil  -- evaluates to the plain table            fine
```

That third form is this addon's real descriptor at `settings/Slash.lua`, so an `and` → `or` typo yields the live trap. The original pattern anchored `L = NS.L` to end-of-line and never looked at that line at all. Three inline assertions drive the matcher against all three spellings, because a matcher nothing tests can be narrowed back to a single anchored form while still reporting green — which is exactly how it got there.

That guard is no longer alone: every adopted major now carries the same shape in its own suite — `tests/test_slash.lua`, `tests/test_debuglogsetup.lua`, `tests/test_coresetup.lua` and `tests/test_options_panel.lua` alongside `tests/test_perfsetup.lua`. The Options one is shaped differently on purpose, and the difference is worth copying: `libs/LibKa0s/Options.lua` never reads a descriptor `L` at all, so the trap is not *expressible* for that major today and there is no rendered string to assert on. What it pins instead is that absence, by scanning every file of the major — **five** at LibKa0s v1.39.0: `Options.lua`, `OptionsWidgets.lua`, `OptionsTabs.lua`, `OptionsCompose.lua`, `OptionsScroll.lua` — so a future minor that grows an `L` hook reddens here rather than inheriting the trap silently. The list is **derived from the vendored XML**, not typed (`testing-§9`), and the count is asserted beside it: a typed list does not redden when a file joins the major, it just stops covering it, which is exactly what happened when `OptionsCompose.lua` and then `OptionsTabs.lua` arrived. `OptionsWidgets.lua` is in that sweep because it is where the rendered labels actually come from, which makes it the likeliest of the five to grow one.

`tests/test_source_style.lua` joined them on 2026-09-08, and it is the one where the shape is not a fallback but the *only* option. It reads the standing `_G.` list out of [common-tasks.md](common-tasks.md#global-lookup-form) and fails on a bare read of any name on it. There is nothing to drive: `tests/run.lua` publishes each instance's mock table as `mocks._G` on purpose, so `_G.UnitExists` and `UnitExists` resolve through the same table — the two spellings are indistinguishable at runtime, in the harness and in the client alike. The rule's entire value is that a reader skimming a file can see which reads might find nothing there, so the only instrument that can measure it is one that reads. The violations it now guards sat under 845 green cases until the 2026-09-07 review opened the files.

It is also narrower than the doc's rule, deliberately, and the narrowing is recorded in the doc rather than hidden here: the "guarded somewhere → `_G.X` everywhere" half is advisory, because `LibStub`, `Settings`, `GameTooltip` and four more are guarded and bare at some seventy sites. A gate is worth having only where the tree can be green today and stay green; a gate that ships red teaches everyone to read past it.

`tests/test_locale.lua` grew the fourth of these on 2026-09-08 (M4-21, KICKCD-R-03), and it is the one whose *direction* is the point. The obvious locale gate is a `gmatch` for `L["…"]` over the sources checked against `locales/enUS.lua` — four repositories in the collection had one, and everything such a scan can find is by construction already wrapped, so the one thing it exists to catch is the one thing it cannot see. What is here instead lexes the TOC-derived source list for string **literals** and asks two questions in opposite directions: every literal that *is* an `L[…]` subscript must be defined in `locales/enUS.lua`, and every literal in `settings/` that is *not* one and reads as prose must be recorded, with a declared class, in the residue register at the foot of the file. Both directions are pinned — an unrecorded bare sentence is red, and so is a register entry whose literal has since been wrapped, reworded or deleted, which is what keeps the register from becoming a mute button.

It lexes rather than `gmatch`es because this repo's comments are prose and quote strings freely, so a naive `"(.-)"` scan reports a paragraph *about* a string as a string — and it handles long brackets rather than skipping them, because `settings/Spells_Rows.lua` holds two `[[Interface\…]]` texture paths (`SPELL_KNOWN_ICON`, `SPELL_NOT_KNOWN_ICON`) and a lexer that walked past `[[` would misread the next apostrophe as a string opener and lose the rest of the file. Two limits are stated rather than papered over. The prose floor is two adjacent alphabetic words, so a one-word label is invisible to it. And the residue half reads `settings/` **only**: `/kcd` command output in `core/KickCD.lua` (about a hundred prose literals) and the debug-console text in `modules/Castbar_Debug.lua` and `modules/Cooldowns.lua` are still bare English and are a known gap this gate does not close. The key-coverage half has no such fence — it reads every file the TOC loads outside `libs/`.

The fifth was `tests/test_spelling.lua`, added on 2026-09-08 (M4c-02), and it is the one that exists because a *sweep* was not enough. `M4-13` ran `localization-§5`'s published `BRITISH` / `ALLOWED` pair over this tree and left it clean — one line survived, a deliberate quote in the smoke doc. Eight commits later the same scan found fifteen lines, put back by five different items that had no way to know: a TOC comment, two comments about where the icon grid sits relative to the screen's center, two more in the smoke doc, and a locale-lexer transplanted from PrettyChat and ConsumableMaster whose residue taxonomy spelled one of its eleven class names the British way in every entry that carried it. Nothing here could see any of it — `luacheck` does not read English, and every other suite reads behavior — so the sweep would have been re-run forever. The gate carries both published lists **whole**, because a private subset is a gate whose green tells a reader nothing about which spellings it covers, and it derives its candidate set from `git ls-files` rather than a hand-typed list, for the reason `tests/_kit/test_eol.lua` gives about its own: a typed list is a list the next document quietly falls out of. On 2026-09-22 (`2cee93f`, the v1.54.2 re-vendor) it gave way to the kit's `tests/_kit/test_prose.lua`, because `localization-§5` allows the kit's gate or your own, never both. The kit's gate keeps both properties above, both lists whole (in `tests/_kit/prose_lists.lua`) and the candidate set from git, and adds one: it fails rather than skips when it cannot look. This repo's per-file, per-word waivers are in `tests/prose_waivers.lua`, and the exclusions are listed in [common-tasks.md](common-tasks.md#us-english).

`tests/test_lintconfig.lua` is the sixth, added on 2026-09-08 (`M4c-06`), and it guards the *lint configuration* rather than the code — because `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` reporting 0/0 is only worth reading if the config it obeyed was not the thing doing the silencing. `.luacheckrc` here carried `ignore = { "212/self", "212/event", "211/addonName" }`, and the trap is that those entries are in the narrow `<code>/<variable>` SPELLING while sitting at the top level, which is the widest SCOPE there is: every file in the tree, including every file with no business producing them. Removing the three lines took the tree from 0/0 to 61 warnings, 32 of them defects — 29 `local addonName, NS = ...` headers over an unread folder name, two named-and-unread receivers in the test tree, and a `NS.Slash:PrintHelp` forwarder nothing called, which under a silenced receiver read like the third member of a trio. Four cases hold the line: no top-level `ignore`; no warning class switched off wholesale (`unused_args = false` and eight relatives, which is `ignore` spelled as a switch); no `files[...]` ignore that is neither keyed to one `.lua` file nor narrowed to a variable; and no bare `-- luacheck: ignore` in any tracked `.lua`. All four were watched red in the working tree before the commit landed.

It loads `.luacheckrc` **as Lua**, under a sandbox whose `__index` auto-creates tables the way luacheck's own config loader does, rather than scanning it as text — Lua has half a dozen ways to write the same assignment, and a text scan loses to all of them. What this gate reads is therefore the table luacheck obeys. It fails rather than skips when it cannot look — no config, no `io.popen`, no git, a chunk that will not compile — the same bargain `tests/test_doc_structure.lua` and `tests/_kit/test_eol.lua` strike.

Reach for this shape when a rule must hold in code the harness cannot enter — combat-only paths, branches gated on live game state, anything behind an API the mock stubs to a constant, and anything consumed by a library before it becomes observable. It is not a substitute for behavioral coverage; it is what you add when you can prove coverage is structurally impossible. Pair it with an in-game check where one exists — smoke check PANEL-28 in [smoke-tests.md](smoke-tests.md) is the `L` trap's.

## Keeping the inventory & badge in sync

`docs/test-cases.md` and the README `Tests` badge are hand-maintained-in-lockstep coverage artifacts (Ka0s WoW Addon Standard, testing-§5). Whenever the suite changes — a case is added, removed, or renamed, or the pass count moves (i.e. whenever a failing test is resolved) — regenerate the inventory via `lua tests/run.lua --list > docs/test-cases.md` **and** update the README `Tests-X/Y_passing` badge count in the **same change**, never as a deferred follow-up. Verify the inventory is in sync with `diff <(lua tests/run.lua --list) docs/test-cases.md` (no output = clean).

The README's other static badge follows the same rule (documentation-§1): `[WoW]` moves with
`KickCD.toc`'s `## Interface:` on every patch bump, in the same change, and both MUST show the same
client version.

For end-to-end test scenarios — fresh install, visibility modes, lock/drag, cast bar auto-size, spec/talent/pet rebuilds, profile lifecycle, secret-value safety, etc. — see [smoke-tests.md](smoke-tests.md). The matrices below catalog what each slash and debug command produces; they're the reference the smoke tests lean on.

## Slash command coverage

- `/kcd help` — print the slash command help. Bare `/kcd` runs `config` instead and opens the settings panel on its landing page. `/kickcd` is a long-form alias that routes to the same handler. Every printed line should carry a cyan `[KCD]` prefix (added by `Util.print`); each help row should show the slash invocation in yellow and the description in white.
- `/kcd version` — print the addon version on its own line (`v<X.Y.Z>`), read from the TOC manifest with the in-code `NS.VERSION` stamp as fallback. Covered headlessly by `test_version`.
- `/kcd config` — open the settings panel. Refuses during combat (the Blizzard category-switch is protected); user gets a one-line print instead. `/kcd options` is an alias.
- `/kcd enable` / `/kcd disable` — the addon-wide switch, as **reserved aliases** (`slash-commands-§2`). Both dispatch into `setSetting(NS, "enabled <bool>")`, which IS `/kcd set`: same stored path, same single write seam, same `onChange`, and §5's `set` confirmation line. They hold no state of their own. `/kcd`, `help`, `config`, `version` and `enable` keep answering while the addon is disabled — the dispatcher is setup, not a feature — so the pair is never one-way. Covered headlessly in `test_launcher`.
- `/kcd lock` / `/kcd unlock` / `/kcd toggle` — exercise the shared icon grid + cast bar lock state. They **refuse on one line naming `/kcd enable` while the addon is disabled** (`slash-commands-§2`, and the line is the library's — see [slash-dispatch.md](slash-dispatch.md#the-disabled-state-the-gate-is-the-librarys-the-judgment-is-ours)), so turn it on first. `toggle` is published as `NS.ToggleLock`, because the minimap button's left click is its second caller (`launcher-§2` rung (b)). Routes through `Helpers.SetAndRefresh("locked", ...)` so the General → "Lock frame" checkbox refreshes. With no `locked` row to write through, it prints "Settings layer not ready yet" and changes nothing (covered headlessly in `test_slash`).
- `/kcd list` — dump every schema-driven setting grouped by panel, with current values. Useful for "did the panel/slash share state?" spot checks.
- `/kcd get <path>` / `/kcd set <path> <value>` — type-aware CLI for every schema row. `path` is the dotted `db.profile` path (`enabled`, `units.target.icons.primarySize`, `units.target.icons.cooldownTint` …). `set` parses by `def.type`: bool accepts `true/false/on/off/1/0`; number is clamped to `[min, max]`; string must match a `values[i].value` (rejection prints the option list, plus `(depends on <gate> = ...)` when the row carries a `valueGate`); color takes 3–4 floats (`r g b [a]`, each clamped to `[0, 1]`). On success, any open panel re-syncs its widgets via `Helpers.RefreshScalars()` — a value write changes what a widget *shows*, so it must never rebuild the page under a slider or swatch mid-drag; `RefreshAllPanels` is reserved for structural changes (a profile switch, and the `units.focus.link` row's `onChange` when the link actually moves).
- `/kcd reset <path>` — reset **one setting** to its default, through the same `Helpers.SetAndRefresh` write seam `set` uses (a table default is `DeepCopy`'d, so two profiles resetting to the same RGBA don't share a table). Page-scoped reset lives only on each panel's **Defaults** button now; the five retired page names (`general` / `icons` / `castbar` / `label` / `spells`) each answer with a line naming where their capability went rather than a bare "Setting not found".
- `/kcd resetall` — reset the **active profile** to the shipped defaults (`options-ui-§12`): every panel, every anchor, every unit's `link` flag and every spec's spell list come back with it, because all of them live in the profile. Mirrors the General → "Reset all settings" popup but with no CLI confirmation prompt. Other profiles are never touched, and the profile *list* is untouched.
- `/kcd profile [name]` — bare, list the stored profiles with the current one marked; with a name, switch to that **existing** profile (`LibKa0s-Slash-1.0`'s `CliProfile`, through the descriptor's `profiles` field). Quotes are stripped and case and inner spaces kept; an unknown name is refused with the list and never created; a switch in combat is refused. Live while the addon is disabled. Covered headlessly by `test_slash_profile` (row and order, list, switch with the handler's `[Profile]` line, quotes, unknown, did-you-mean, already current, combat, disabled, degraded) and by the live lists in `test_slash` and `test_disabled`.
- `/kcd resetposition` — restore every unit's icon grid (target and focus) to its default screen position; a free-moving cast bar keeps its place. Mirrors the General → "Reset position" button.
- `/kcd spells <subcmd>` — per-class+spec spell-list editor (CLI parity for the Spells panel). Subcommands: `list`, `add`, `remove`, `enable`, `disable`, `category`, `reset`, `resetall`. Every subcommand accepts an optional trailing `[CLASS SPEC]`; both default to the player's current spec when omitted. Note: `/kcd spells reset` rebuilds **one** spec's list, while `/kcd spells resetall` (the new home of the old `/kcd reset spells`) calls `Database:ResetAllSpells` and rebuilds every spec's.
- `/kcd diagnostics` — write the diagnostic report into the debug console (`debug-logging-§14`), appended after the trace, whether logging is on or off and whether the addon is enabled or not; one chat line gives the line count. A run that finds logging off turns it on for the session first (`debug-logging-§14`), so a `debug logging ON` line precedes it; a `/reload` turns it off again. The console's orange **Diagnostics** link runs the same report. `/kcd debug diagnostics` is the same report, and there is no `diag` alias. Covered headlessly by `test_diagnostics` (sections, order, budget, read-only, stood down, the chat lines and the flag turned on), the kit's `test_diagnostics_contract` run against `/kcd`'s dispatcher (logging turned on for the session, no second enable line when it is already on), and `test_disabled` (both forms while disabled). The sections are in [debug.md](debug.md#kcd-diagnostics-the-report-debug-logging-14).
- `/kcd sim` — the simulator's one row (`LibKa0s-Sim-1.0`, KickCD#38), `NS.Sim:RunVerb(rest)`. A feature verb: it refuses on the library's one line while the addon is disabled, and it has no key binding. The launcher's *Sim mode* entry and the Master controls *Sim mode* box share its acts through `NS.IsSimMode` / `NS.ToggleSim` (`test_sim_checkbox`: the row, the shared pair, tick and untick, the live read, the listener refresh, the reset walk, and R7-SIM's "panel shown or sim running" rule with the panel's show / hide refresh through the descriptor's `onShown`, and no host script hook on the library's window, and the box unticking at once while the panel fades out, TS-4). With the major absent it prints `The simulator needs LibKa0s-Sim-1.0.` The grammar after it (`start <scenario>`, `run`, `step`, `pause`, `resume`, `restart`, `stop`, `status`, `panel` and the bare usage) is the library's. Covered headlessly by `test_sim_seam` and `test_slash_degraded` (the row, absent and disabled), `test_sim_session` (the ten start refusals, `item`'s among them, `start`, `stop`), `test_sim_interference` (`unlock`, `toggle`, `resetall` and the spell-list resets refused while a session runs, `disable` stopping it) and `test_sim_e2e` (the six scenarios through `start` and `step`, and `RunVerb("start pull")` playing on its own to `FINISHED`).
- `/kcd perf` — the guided A/B performance capture (`LibKa0s-Perf-1.0`, wired in `core/PerfSetup.lua`), driven from a clickable step panel. `perf` is a **reserved verb across the collection** and is registered by the addon, never by the library: the lib returns lines and `core/KickCD.lua` prints them through the tagged printer. Records land in the `KickCDPerfDB` saved variable, stamped with the TOC version so a capture is attributable once it leaves the session. The instrumented paths are the poll and emit chain and, since KickCD#9, the `cdText` ticker pass that owns the icons' time-varying render; `NS.Perf.suspended` is consulted by the two show decisions so a capture doesn't measure itself.

## Debug subcommands

Continuous debug output does **not** go to the chat frame. It routes through the `NS.Debug(tag, fmt, ...)` sink (gated on the session flag `NS.State.debug`) into the on-screen debug console — the DIALOG-strata "KickCD — Debug" window `LibKa0s-DebugLog-1.0` builds from the descriptor in `core/DebugLogSetup.lua`. The enabled flag is session-only: default off, never persisted to SavedVariables (there is no `db.profile.debugLog` field and no General → "Debug" checkbox), and it resets each `/reload`. The structured `spells|castbar|interrupt|events` topics below, and `/kcd spells list`, are reports: each is written into the console through `D:Report` with one chat pointer (`debug-logging-§15`, AD-79-KC; `tests/test_reports.lua`). The diagnostics report, which runs the first three for both units, is written into the console too.

- `/kcd debug window` — toggle the on-screen debug console window (ScrollingMessageFrame, a title-bar `copy` / `clear` / `close` trio drawn from the shared LibKa0s icon set, header Debug:ON/OFF toggle, the JetBrains Mono face out of the vendored LibKa0s payload). This is where `NS.Debug` output lands.
- `/kcd debug on` / `/kcd debug off` / `/kcd debug toggle` — set / clear / flip the session-only debug flag `NS.State.debug` via the single write seam `DebugLog:SetEnabled(on)`. Off by default; not persisted; resets each `/reload`.
- `/kcd debug diagnostics` — the diagnostic report, the same call as `/kcd diagnostics` (above). Tested before every other `debug` word.
- `/kcd debug spells` — dump (to the console) the watched cooldown list with `ready / active / cdObj / chargeCdObj / charges` per spell (spells first by id, then tracked items as `[item:N]`, KickCD#5). `cdObj=yes` means a full-cooldown duration object is held; `chargeCdObj=yes` means a charge-recharge timer is ticking while the spell is still castable. We deliberately do NOT print remaining time — `:GetRemainingDuration()` is secret in combat and `tostring` would error in tainted scope; charges are also secret-safed via a `safeStr` placeholder.
- `/kcd debug castbar [target|focus]` — write (to the console) one unit's cast state plus the configured/live per-state colors and `notInterruptible`'s type/secret-status (`Castbar:DebugDump(unit)`, defaulting to `target`). Uses `type()` and `issecretvalue()` rather than `tostring` so a secret-tainted record doesn't error the dump.
- `/kcd debug interrupt [target|focus]` — dump (to the console) every `UnitCastingInfo` / `UnitChannelInfo` position with `type()` and `issecretvalue()` flag, plus what `NS.State.IsHostileUnitCasting(unit)` (`target` by default) and the addon-wide visibility / glow-trigger logic decided. The reference for diagnosing 12.0 secret-value handling drift (especially regressions in the `target_casting_interruptible` mode where `notInterruptible` cannot be inspected from Lua). Reads safely via the `safeRender` helper that short-circuits secret values to `NS.SECRET` (`<secret>`).

## In-game spot checks

The end-to-end scenarios that used to live here — interrupt-on-hostile, visibility-mode matrix, drag/reload persistence, spec / talent / pet rebuilds, cast bar auto-size — are now part of the comprehensive suite in [smoke-tests.md](smoke-tests.md). Run that file before claiming a non-trivial change works.
