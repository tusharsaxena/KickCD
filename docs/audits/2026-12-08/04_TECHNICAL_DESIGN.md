# KickCD — Technical Design (2026-12-08)

How to close the 12 rows in `02_DEVIATIONS.md`. Nothing here needs a re-vendor: every fix is host
code, host tests or host docs on the vendored `LibKa0s v1.124.1`.

## 1. The probe becomes a stand-down participant on an AceEvent target (`E-01`, `E-03`, `E-04`)

All three rows are in `modules/Probe.lua` and its dispatch row, so they land as one change.

- **Target, not frame (`E-03`).** Replace `frame()` (`modules/Probe.lua:398-403`) with a lazily made
  AceEvent target, `state.target = NS.NewBusTarget()`, the same helper `core/SkinSetup.lua:480`
  uses. `P.Start` registers `P.EVENTS` through `NS.SafeRegisterEvent(state.target, event, P.OnEvent, state.rejected)`.
  AceEvent hands the handler `(event, ...)`, so `P.OnEvent`'s signature is unchanged. `P.Stop`
  calls `state.target:UnregisterAllEvents()`. The rejected-name record is kept.
- **Stand-down (`E-01`).** Add `if NS.Probe and NS.Probe.IsRunning and NS.Probe.IsRunning() then NS.Probe.Stop() end`
  to `standDown()` in `core/LifecycleSetup.lua`, after the sim stop. Stop rather than suspend: the
  probe is a session the owner starts, and standing up must not silently resume recording. Then
  refuse `start` while `NS.IsDown()`, with the refusal line chosen by hold (`slash-commands-§7`,
  *Which refusal, by hold*): the disabled line under `disabled`, *Not available during a performance
  capture.* under `perf` alone. `status` and `clear` stay live, because they write nothing from a
  game event.
- **Verb (`E-04`).** Add a top-level `{"probe", L["Record client facts for the WoW Forever port: …"], function(self, rest) NS.Probe.OnVerb(rest) end}`
  row to `COMMANDS` (`core/KickCD.lua:277`), after `diagnostics`. Keep the `DEBUG_COMMANDS` row as
  the alias. Change the usage and acknowledgment strings to `/kcd probe …`
  (`modules/Probe.lua:469`, `:486`). The slash descriptor needs nothing more, since `probe` is a
  reserved word and the dispatcher reads `COMMANDS`.
- **Risk.** The `COMMANDS` order drives the help index and the landing page's rows. A new row moves
  them, and `docs/test-cases.md` regenerates. The suite's surface checks (`tests/test_slash.lua`,
  the step-7 cases) pick the new verb up automatically, because they iterate `NS.COMMANDS`.

## 2. One-shot timers get handles the stand-down cancels (`E-02`)

- **Skin-notice retry.** In `core/SkinSetup.lua:519-524`, arm `noticeTimer = NS.Settings.ScheduleTimer and …`.
  `NS.Settings` loads after `core/`, so prefer `_G.C_Timer.NewTimer(NOTICE_RETRY, fn)` directly.
  Keep the handle and expose `NS.CancelSkinNoticeRetry()`, which does `noticeTimer:Cancel()`,
  clears `noticeWaiting` and nils the handle. Call it from `NS.HideSkinPicker()`, which `standDown()`
  already reaches, so no new latch line is needed. Stand-up already re-asks through
  `MaybeShowSkinPicker` on the next login.
- **Set-log debounce.** In `settings/SchemaSetup.lua:104`, either keep a per-path `NewTimer` handle
  in `setGen`'s place and cancel all of them in a new `NS.Settings.CancelPendingSets()`, or simply
  call the existing `NS.Settings.FlushPendingSets()` from `standDown()` and have `logSet` early-arm
  nothing while `NS.IsDown()`. The flush is the smaller change. It logs the `enabled = false` line
  synchronously, which is the more useful order.
- **Ordering constraint.** Do this together with `E-08`'s step-4 additions, so the new cases go red
  against the current `After` calls before the fix lands (`testing-§12`).

## 3. Conformance suite completed (`E-08`)

In `tests/test_disabled.lua`:

- **Step 6 reach.** Have `fireAt` return the handler count (the host `_fire` returns its dispatch
  count, and `__fireUnconditional` returns its own). Assert `>= 1` per recorded event, with
  `-- red under: a harness whose _fire dispatches nothing`.
- **Step 8 Sim mode.** After the `Locked` assertions, add `assertEqual(m:Find("Sim mode").enabled, false)`,
  a `Click`/`ForceClick` on it, and zero writes, zero shows and `NS.IsSimMode() == false`.
- **Step 1 `T_on`.** Have `baseline()` return `#inst.mocks.__timers()` as `T_on` (the 0.1 s ticker
  and any OnUpdate armed by `PLAYER_LOGIN`). Step 4 then asserts the set went from `T_on` to 0, as
  well as covering its own armed coalescer.
- **New cases.** Probe started, then disable: empty registry and `PLAYER_REGEN_DISABLED` fired with
  zero writes to `db.global.probe` (`E-01`). Skin-notice retry armed (in combat at login, a mocked
  `SkinNotice` answering `"combat"`) and a set-log debounce armed (one `/kcd set`), then disable:
  `#__timers() == 0` (`E-02`).

## 4. Documentation (`E-05`, `E-06`, `E-07`, `C-15`, `E-10`)

One `/dev-copilot:sync-docs` pass:

- **`E-05`.** In `docs/ARCHITECTURE.md` → `## Documentation map`, move the `forever-probes.md` row
  from `### Addon-specific` into `### Conditional` as `Present`, with the trigger "Clients includes
  Forever and at least one probe is unanswered (every `Result:` line is empty today)". Add
  `known-limitations.md` (*Not applicable*: the hub's Known limitations section is under ~60 lines)
  and `taint.md` (*Not applicable*: Taint notes under ~60 lines). Restate `midnight-quirks.md`'s
  trigger as "Clients includes Retail (`Retail · Forever`)".
- **`E-06`.** `git mv` nothing. Create `docs/skins.md` from `docs/ARCHITECTURE.md:332-501`, leave a
  pointer paragraph under `## Skins` in the hub, and register `skins.md` under `### Addon-specific`.
  Re-measure with `wc -l` and quote the figure dated.
- **`E-07`.** `docs/schema.md` → `db.global` block: add
  `probe = { entries = {...}, dropped = <n>, client, version, build, started, stopped, rejected }`
  and `skinNotice = <number>`. Add two "Named non-setting state" paragraphs under
  `docs/ARCHITECTURE.md` → `## Settings schema`, each giving storage key, owner module and writers:
  for the probe, `modules/Probe.lua`, written by `P.Record`, `P.Start` (stamp) and `P.Clear`; for
  the notice, `core/SkinSetup.lua`, written by `noticeStore.set` when `LibKa0s-Options-1.0`'s
  `SkinNotice` records the version.
- **`C-15`.** Write `options-ui-§22` at `tests/test_switched_sections.lua:7`.
- **`E-10`.** Reword `.pkgmeta:15-20` to v2.127.0's reason: the two lines are kept as a harmless
  forward declaration, because an untracked, ignored directory owes no line and a line for one is
  not a false claim.

## 5. Record and release (`B-04`, `E-09`)

- **`B-04`.** Before the next tag, bring `fitBlock` (`modules/IconGrid_Handle.lua:133-150`) to CCN
  15 or below without hiding it in a meaningless helper (AP #52). The natural seam is the two
  symmetric edge lookups. A named local `edgeRegion(bar, edge, want, fnName)` returning the label
  frame or the bar for one edge takes both `top` and `bottom` through one function and drops about
  six decisions. Pin the current behavior first with a characterization case covering label
  present or absent, bar present or absent, and edge TOP, BOTTOM or nil (`testing-§13`). Then run
  the release record (`bash tests/_kit/run-automated-tests.sh --release <ver>`) so `RESULTS.md`
  gains a row at HEAD. Give the two new band files a Disposition.
- **`E-09`.** `gh issue edit 38 --remove-label state:triaged --add-label state:done`. No new issue.
  This audit opens no issue for any adoption decline either.

## Risks

- `E-01`'s refusal while disabled changes what `/kcd debug probe start` prints for a disabled
  addon. `docs/forever-probes.md`'s instructions should say to enable the addon first.
- The `E-02` flush path writes the `enabled = false` debug line before the stand-down's own
  Lifecycle line. Check `tests/test_settings_log.lua` and `tests/test_library_lines.lua` for
  order-sensitive assertions.
