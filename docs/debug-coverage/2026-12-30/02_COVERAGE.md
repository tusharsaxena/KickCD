# Debug coverage 2026-12-30: coverage

## Each flow

| Flow | Line | Section | What is not covered |
|---|---|---|---|
| F1 login, migration, seeding | `Init`, `Migrate` | `state` (schema stamp), `spells` (list counts) | No migration line can be read after a login (DC-5). Seeding, the legacy unit fold, the label backfill and the full-skin step have no line at all |
| F2 watched spells | `Cooldowns` rebuild | `cooldowns` | none; a spec change is this line with the new spec |
| F3 cooldown changes | `Cooldowns` changed | `cooldowns` | none in the log. In combat the section can lose its spell rows (DC-1) |
| F4 icon list | `IconGrid` list | `icongrid`, `spells` | what the layout dropped (DC-7) |
| F5 grid shown or hidden | `IconGrid` visibility | `icongrid` | a grid that was already hidden when logging was turned on; the unlocked preview as a reason (DC-4) |
| F6 interruptible gate | `Cast` | `icongrid`, `interrupt` | none; it repeats the visibility line in the default mode (DC-10) |
| F7 cast bar | `Castbar` | `castbar`, `interrupt` | a cast that starts while the bar may not show (DC-3) |
| F8 settings and profiles | `Set`, `Profile` | `settings` | the value of a color (DC-6) |
| F9 spell list edits | `Spells` | `spells` | none |
| F10 turned off and on | `Lifecycle`, `IconGrid`, `Castbar` | `state`, `units` | none |
| F11 settings panel | `Open`, `Cfg` | `timing` | none |
| F12 combat | `Combat` | header | none |
| F13 loading screen | none of its own | none | the edge itself (DC-8) |
| F14 icons past the grid | chat only | `icongrid` counts them as laid out | DC-7 |
| F15 first-run picker held | none | none | DC-9 |
| F16 events | `Events` | `events` | none; one string is built early (DC-2) |
| F17 optional libraries | `Init`, held for the enable edge | header | none |
| F18 slash refusals | `Cmd`, `Spells`, `Debug`, `Set` | none | none |
| F19 sim mode | `Sim` | `sim` | none |
| F20 unlocked preview | `Set locked` | `state` | DC-4 |
| F21 labels, swaps, repaint, hold | none | `unitlabel` | on purpose, not yet ruled (DC-11) |

## Bug reports tried

From the closed bugs on GitHub (read with `gh`). The CurseForge journal holds no comment for KickCD.

| Report | What the log and the report say | Enough? |
|---|---|---|
| #8 no icons on a French Elemental Shaman | The rebuild line names the class, the spec, its number and zero watched; `spells` shows an empty list | Yes |
| #7 casts that cannot be interrupted show in the interruptible mode | The gate line names the state (on, off, secret, none) and `interrupt` prints what the client returned | Yes |
| #15 the global cooldown fills the log | Lines the global cooldown explains end in `(gcd)` | Yes, as decided then |
| #3 no swipe while a charge recharges | `chargeCdObj` and `charges` in the `cooldowns` section | Yes out of combat. In combat DC-1 can take it away |
| #34 and #35 a handle or a label is in the wrong place | `handle=true`, the anchors, and each label setting that differs from its default. No handle or label position | Partly. Both are drawing geometry that a screenshot shows better |
| Tried as well: "my cast bar never shows" | Nothing is written when the cast starts | **No** (DC-3) |
| Tried as well: "my icons never show" | With logging turned on after the grid was hidden, no line until it flips | **No** (DC-4) |
| Tried as well: "my colors changed after an update" | No migration line after a login | **No** (DC-5) |

## Counts

Headless, with the addon's own loader and mocks, so these are counts from fakes and not from a dungeon.

| | Retail | WoW Forever |
|---|---|---|
| Lines in a normal session (steps 1 to 3) | 90 | 90 |
| Lines in a steady state, six paths run 100 times each (step 4) | 0 | 0 |
| Diagnostics report, running | 90 | 87 |
| Diagnostics report, stood down | 70 | 69 |
| The report's cap (`lib.DIAG_MAX_LINES`) | 1200 | 1200 |
| Lines with logging off | 0 | 0 |

| Session step | Lines, both clients |
|---|---|
| Logging on | 3 |
| Loading screen | 3 |
| Target taken, not casting | 0 |
| A cast, visibility `always` | 3 |
| A cast in `in_combat` mode, out of combat | 5, none about the cast bar |
| Combat entered, a cast, combat left | 3, 2, 3 |
| A cast with the cast bar switched off | 7, none about the cast bar |
| A cast by a friendly target, interruptible mode | 3, none about the cast |
| A cast by a hostile target, interruptible mode | 4 |
| A cast with no duration object | 6 |
| One cooldown on and off; one global cooldown | 2; 2 |
| One color changed | 1, value `{}` |
| Unlock and lock | 12 |
| Console cleared while the grid is hidden, then a refresh | 1, none about the grid |
| Back to `always` | 3 |
| Grid cut to one slot and back | 2, none about the dropped icons |
| A spell added and removed | 8 |
| Settings opened, four pages | 6 |
| Stand-down and stand-up | 8 |

**Report lines per section** (Retail running / stood down; WoW Forever differs only where noted): Diag 18 / 18, State
4 / 4, Set 25 / 25, Units 2 / 2, Spells 3 / 3, Cooldowns 7 / 1 (Forever 5 / 1), CMCache 1 / 1 (Forever none), IconGrid
6 / 1, Castbar 9 / 1, Interrupt 9 / 9, UnitLabel 2 / 1, Events 1 / 1, Perf 1 / 1, Sim 1 / 1, TIMING 1 / 1.

**The quiet paths:** cooldown poll, bag update, spells changed, target changed, general section applied again, loading
screen. **Paths that change every time,** each played 100 times on both clients: a cast start and stop in `always` mode
201 lines; the same in the default interruptible mode 400; the global cooldown on and off 200; one cooldown on and off
200.

**Logging off.** The buffer stays empty. Every `string.format`, `table.concat` and `tostring` call of the same session
was counted by its call site. In the addon none of them serves a debug line: they are look and layout signatures
(`modules/Castbar_Skin.lua`, `modules/IconGrid.lua:394`, `modules/IconGrid_Handle.lua`, `modules/IconGrid_Render.lua`,
`modules/UnitLabel.lua:259`) and the chat warning at `modules/IconGrid.lua:506`. In the library, `Lifecycle.lua:149`
and `OptionsRegistry.lua:341` build their debug text while logging is off (see `## For LibKa0s` in
`03_FIX_LIST.md`). The session does not raise inside a simulated handler; played apart, `core/Events.lua:49` made one
`SafeToString` call with logging off (DC-2).

**Sim mode, played apart** (a fresh Enhancement Shaman with one tracked item, all steps): Retail boss 76 lines over 16
steps, item 51 over 11, leave 41 over 9, miss 45 over 13, pull 58 over 14. WoW Forever boss 61 over 15, the others the
same as Retail. About half are `[Sim]` lines, one per simulated event, which is what a stepped simulation is for.

**Probes played apart:**

- A migration from schema 3 with a positional color and a `NONE` font flag: both were converted and the stamp went to
  10. The console then held 0 lines, and switching logging on wrote no `Migrate` line and no conversion line.
- `GetSpellInfo` answering the kit's secret stand-in: the report printed `section cooldowns failed` and no spell row,
  while `spells` printed the secret marker for each name and carried on. The kit's stand-in raises in a format call;
  what a live client does there is an open question in client-quirks-§6, and the rule holds either way.
- A grid with one slot: chat said 4 icons were dropped, and the report said `laid out=6`.
- The picker asked for in combat, then combat ended: only `[Combat] left` was written.

**Not measured:** the skin editor and the performance panel (the library's own windows), the probe verb, and anything
that depends on real secret values.

## Gate

Before the bundle was written, on `a162799`: Retail 2190 passed, 0 failed, 1 skipped; WoW Forever 2180 passed, 0
failed, 11 skipped (both plain and with `--jobs auto`); `luacheck` 0 warnings and 0 errors in 193 files; seeds tools 56
tests OK.

## The measuring script

Run from the addon's root: `~/.claude/dev-copilot/bin/ka0s-bounded lua <scratch>/measure.lua`, and again with
`KA0S_KIT_CLIENT=forever`. `V=1` prints the lines too.

```lua
-- Plays one normal session headless. Run from the addon root; KA0S_KIT_CLIENT=forever for Forever.
arg = { [0] = "./tests/run.lua" }
local f = assert(io.open("tests/run.lua")); local src = f:read("*a"):gsub("\r\n", "\n"); f:close()
local cut = assert(src:find("\n-- Shared instance", 1, true))
local load_, Kit, Loader = assert(loadstring(src:sub(1, cut) .. "\nreturn loadInstance, Kit, Loader", "@run-head"))()
local FOREVER = os.getenv("KA0S_KIT_CLIENT") == "forever"
local VERBOSE = os.getenv("V")
local function dur() return { GetTotalDuration = function() return 3 end,
  GetElapsedDuration = function() return 1 end, GetRemainingDuration = function() return 2 end,
  EvaluateTotalDuration = function() return 1 end, EvaluateRemainingDuration = function() return 1 end } end
local sites, counting = {}, false
local function wrap(t, k) local real = t[k]
  t[k] = function(...) if counting then local i = debug.getinfo(2, "Sl")
    if i.what == "tail" then i = debug.getinfo(3, "Sl") i.short_src = "(tail, from) " .. i.short_src end
    local s = i.short_src:gsub("^%./", "") .. ":" .. i.currentline; sites[s] = (sites[s] or 0) + 1 end
    return real(...) end end
wrap(string, "format"); wrap(table, "concat"); wrap(_G, "tostring")

local function session(on)
  local inst = load_(true, true, FOREVER and function(m) m.__learn({ 19503, 19577, 1499, 20549 }, 0) end or nil,
    FOREVER and { world = "forever" } or nil)
  local NS, M = inst.NS, inst.mocks
  NS.Util.print = function() end
  M.__fireEvent("PLAYER_LOGIN"); M.__flushTimers()
  local D, P = NS.DebugLog, NS.db.profile
  local rows, last, cleared = {}, 0, 0
  local function step(name, fn)
    local ok, err = pcall(fn); M.__flushTimers()
    local n = #D.buffer
    rows[#rows + 1] = { name, n - last, ok and "" or ("RAISED " .. tostring(err)) }
    if VERBOSE and on then print("== " .. name .. (ok and "" or " !! " .. tostring(err)))
      for i = last + 1, n do print("   " .. D.buffer[i]) end end
    last = n
  end
  local function cast(name, nint) M.UnitCastingInfo = function(u) if u == "target" and name then
      return name, name, 1, 0, 3000, false, "id", nint or false, 686 end end
    M.UnitCastingDuration = function() return name and dur() or nil end end
  local deliver = NS.DeliverEvent
  local function oneCast(n) cast("Bolt", n); deliver("UNIT_SPELLCAST_START", "target", "id", 686)
    M.__flushTimers(); cast(nil); deliver("UNIT_SPELLCAST_STOP", "target", "id", 686); M.__flushTimers() end
  local ids = {}; for id in pairs(NS:GetModule("Cooldowns").watched or {}) do ids[#ids + 1] = id end
  table.sort(ids, function(a, b) return tostring(a) < tostring(b) end)
  local function cd(list, active) for _, id in ipairs(list) do
      M.spellCooldowns[id] = active and { startTime = 1, duration = 1.5, isActive = true, isEnabled = true } or nil end
    deliver("SPELL_UPDATE_COOLDOWN"); M.__flushTimers() end
  local gcd = {}; for _, v in ipairs(ids) do gcd[#gcd + 1] = v end; gcd[#gcd + 1] = 61304
  NS.Settings.Store.Set("locked", true); NS.Settings.Store.Set("visibility", "always"); M.__flushTimers()
  counting = not on
  step("debug on", function() if on then D:SetEnabled(true) end end)
  step("loading screen, nothing changed", function() deliver("PLAYER_ENTERING_WORLD") end)
  step("target acquired, not casting", function() M.UnitExists = function(u) return u == "target" end
    deliver("PLAYER_TARGET_CHANGED") end)
  step("cast, visibility always", function() oneCast() end)
  step("cast, in_combat mode, out of combat", function() NS.Settings.Store.Set("visibility", "in_combat"); oneCast() end)
  step("combat entered", function() deliver("PLAYER_REGEN_DISABLED") end)
  step("cast in combat", function() oneCast() end)
  step("combat left", function() deliver("PLAYER_REGEN_ENABLED") end)
  step("cast, cast bar switched off", function() NS.Settings.Store.Set("visibility", "always")
    NS.Settings.Store.Set("units.target.castbar.enabled", false); oneCast()
    NS.Settings.Store.Set("units.target.castbar.enabled", true) end)
  step("cast, interruptible mode, friendly target", function()
    NS.Settings.Store.Set("visibility", "target_casting_interruptible")
    M.UnitCanAttack = function() return false end; oneCast(); M.UnitCanAttack = function() return true end end)
  step("cast, interruptible mode, hostile target", function() oneCast() end)
  step("cast, no duration object", function() NS.Settings.Store.Set("visibility", "always")
    cast("Bolt"); M.UnitCastingDuration = function() return nil end
    deliver("UNIT_SPELLCAST_START", "target"); cast(nil); deliver("UNIT_SPELLCAST_STOP", "target") end)
  step("one cooldown on and off", function() cd({ ids[1] }, true); cd({ ids[1] }, false) end)
  step("one global cooldown", function() cd(gcd, true); cd(gcd, false) end)
  step("one color changed", function() local p = "units.target.castbar.interruptible.barColor"
    NS.Settings.Store.Set(p, { r = 0.2, g = 0.4, b = 0.6, a = 1 }) end)
  step("unlock and lock", function() NS.Settings.Store.Set("visibility", "in_combat")
    M.__flushTimers(); NS.SetLocked(false); M.__flushTimers(); NS.SetLocked(true)
    M.__flushTimers(); NS.Settings.Store.Set("visibility", "always") end)
  step("console cleared while the grid is hidden, then a refresh", function()
    NS.Settings.Store.Set("visibility", "in_combat"); M.__flushTimers(); local b = #D.buffer
    if on then D:Clear() end; NS.Settings.Helpers.FireConfigChanged("general"); M.__flushTimers()
    cleared = cleared + b; last = 0 end)
  step("back to always", function() NS.Settings.Store.Set("visibility", "always") end)
  step("grid too small (1 slot)", function() NS.Settings.Store.Set("units.target.icons.secondaryCols", 1)
    M.__flushTimers(); NS.Settings.Store.Set("units.target.icons.secondaryCols", 6) end)
  step("spell added and removed", function() local _, c = M.UnitClass("player"); local s = NS.Util.PlayerSpecID()
    NS.Database:AddSpell(c, s, 1766); NS.Settings.Helpers.FireConfigChanged("spells")
    NS.Database:RemoveSpell(c, s, 1766); NS.Settings.Helpers.FireConfigChanged("spells") end)
  step("each settings page opened", function() NS:OpenSettings()
    for _, k in ipairs({ "general", "grid", "spells", "profiles" }) do
      local H = NS.Settings.Helpers; if H.OpenOptionsPanel then H.OpenOptionsPanel(k) end end end)
  step("stand down and up", function() NS.SetMasterEnabled(false); M.__flushTimers(); NS.SetMasterEnabled(true) end)
  local total = #D.buffer + cleared
  -- steady state
  if VERBOSE and on then print("== STEADY") end
  local steady = {}
  local function rep(name, fn) local b, raw = #D.buffer, nil
    local ok, err = pcall(function() for _ = 1, 100 do fn(); M.__flushTimers() end end)
    steady[#steady + 1] = { name, #D.buffer - b, ok and "" or "RAISED " .. tostring(err) }; last = #D.buffer
    if VERBOSE and on then for i = b + 1, math.min(b + 5, #D.buffer) do print("   " .. name .. ": " .. D.buffer[i]) end end end
  NS:GetModule("Cooldowns"):Rebuild(); deliver("PLAYER_TARGET_CHANGED"); M.__flushTimers()
  rep("cooldown poll", function() deliver("SPELL_UPDATE_COOLDOWN") end)
  rep("bag update", function() deliver("BAG_UPDATE_DELAYED") end)
  rep("spells changed", function() deliver("SPELLS_CHANGED") end)
  rep("target changed", function() deliver("PLAYER_TARGET_CHANGED") end)
  rep("general section re-applied", function() NS.Settings.Helpers.FireConfigChanged("general") end)
  rep("loading screen", function() deliver("PLAYER_ENTERING_WORLD") end)
  rep("NOT steady: cast start and stop, always", function() oneCast() end)
  NS.Settings.Store.Set("visibility", "target_casting_interruptible"); M.__flushTimers()
  rep("NOT steady: cast start and stop, interruptible", function() oneCast() end)
  NS.Settings.Store.Set("visibility", "always"); M.__flushTimers()
  rep("NOT steady: global cooldown on and off", function() cd(gcd, true); cd(gcd, false) end)
  rep("NOT steady: one cooldown on and off", function() cd({ ids[1] }, true); cd({ ids[1] }, false) end)
  counting = false
  return inst, rows, total, steady
end
local function tab(rows) for _, r in ipairs(rows) do print(("%5d  %s %s"):format(r[2], r[1], r[3])) end end
print("client: " .. (FOREVER and "forever" or "retail"))
local inst, rows, total, steady = session(true)
print("-- LOGGING ON: lines per step"); tab(rows); print("total steps 1-3: " .. total)
print("-- 100 repeats each"); tab(steady)
local NS = inst.NS
local function rep(label) local b = NS.DebugLog:BuildDiagnostics(); local by, order = {}, {}
  for _, l in ipairs(b.lines) do if not by[l[1]] then by[l[1]] = 0; order[#order + 1] = l[1] end by[l[1]] = by[l[1]] + 1 end
  local s = {}; for _, t in ipairs(order) do s[#s + 1] = t .. " " .. by[t] end
  print(("-- report, %s: %d lines (%s)"):format(label, #b.lines, table.concat(s, ", ")))
  if VERBOSE then for _, l in ipairs(b.lines) do print("   [" .. tostring(l[1]) .. "] " .. tostring(l[2])) end end end
rep("running"); NS.SetMasterEnabled(false); rep("stood down")
print("DIAG_MAX_LINES " .. tostring(inst.mocks.LibStub("LibKa0s-DebugLog-1.0").DIAG_MAX_LINES))
-- sim mode, played apart
_G.KICKCD_TEST = { root = ".", load = load_, Kit = Kit, Loader = Loader }
local SS = dofile("tests/sim_support.lua")
local env = SS.load({ client = FOREVER and "forever" or nil }); env.advance(100)
local SN = env.NS; SN.Util.print = function() end; SN.db.profile.locked = true
do local _, c = env.mocks.UnitClass("player"); SN.Database:AddSpell(c, SN.Util.PlayerSpecID(), "item:5512")
  SN.Settings.Helpers.FireConfigChanged("spells"); env.advance(0) end
SN.DebugLog:SetEnabled(true)
local names = {}; for k in pairs(SN.SimHost.SCENARIOS.defs) do names[#names + 1] = k end; table.sort(names)
for _, name in ipairs(names) do SN.DebugLog:Clear()
  local ok, line = SN.Sim:Start({ scenario = name, seed = 0 }); env.advance(0)
  local n = 0; while ok and n < 200 and SN.Sim:Step() do n = n + 1; env.advance(0) end
  SN.Sim:Stop(); env.advance(0)
  local by = {}; for _, l in ipairs(SN.DebugLog.buffer) do local t = l:match("%[(.-)%]"); by[t] = (by[t] or 0) + 1 end
  local s = {}; for t, k in pairs(by) do s[#s + 1] = t .. " " .. k end; table.sort(s)
  print(("-- sim %s: started=%s, %d steps, %d lines (%s) %s"):format(name, tostring(ok), n, #SN.DebugLog.buffer,
    table.concat(s, ", "), ok and "" or tostring(line)))
  if VERBOSE then for _, l in ipairs(SN.DebugLog.buffer) do print("   " .. l) end end
end
local off, r2, t2, s2 = session(false)
print("-- LOGGING OFF: buffer " .. #off.NS.DebugLog.buffer .. " lines; format/concat/tostring call sites:")
local list = {}; for s, n in pairs(sites) do list[#list + 1] = { s, n } end
table.sort(list, function(a, b) return a[1] < b[1] end)
for _, e in ipairs(list) do if not e[1]:find("tests/") and not e[1]:find("measure") then print(("%6d  %s"):format(e[2], e[1])) end end
```
