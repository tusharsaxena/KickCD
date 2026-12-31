# Debug coverage 2026-12-31, third pass: coverage

## Each flow

| Flow | Line | Section | What is not covered |
|---|---|---|---|
| F1 login, migration, seeding | `Migrate` at login (held), `Init` | `state` (schema stamp), `spells` (list counts) | none |
| F2 watched spells | `Cooldowns` rebuild | `cooldowns` | none; a spec change is this line with the new spec |
| F3 cooldown changes | `Cooldowns` changed | `cooldowns` | none; a secret name prints as `<secret>` |
| F4 icon list | `IconGrid` list | `icongrid`, `spells` | none |
| F5 grid shown or hidden | `IconGrid` visibility | `icongrid` | none |
| F6 interruptible gate | `IconGrid` visibility in the default mode, `Cast` otherwise | `icongrid`, `interrupt` | none |
| F7 cast bar | `Castbar` | `castbar`, `interrupt` | none |
| F8 settings and profiles | `Set`, `Profile` | `settings` | none |
| F9 spell list edits | `Spells` | `spells` | none |
| F10 turned off and on | `Lifecycle`, `IconGrid`, `Castbar` | `state`, `units` | none |
| F11 settings panel | `Open`, `Cfg` | `timing` | none |
| F12 combat | `Combat` | header | none |
| F13 loading screen | `State` | none needed | none |
| F14 icons past the grid | `IconGrid` layout | `icongrid` (`laid out`, `dropped`) | none |
| F15 first-run picker held | `State` | none needed | none |
| F16 events | `Events` | `events` | none |
| F17 optional libraries | `Init`, held for the enable edge | header | none |
| F18 slash refusals | `Cmd`, `Spells`, `Debug`, `Set` | none | none |
| F19 sim mode | `Sim` | `sim` | none |
| F20 unlocked preview | `IconGrid` visibility, `Set locked` | `state` | none |
| F21 labels, swaps, repaint, hold | none | `unitlabel` | ruled out on 2026-12-31 (`docs/debug.md`, *Not traced on purpose*) |
| F22 probe verb | `Debug`, a refusal | none | none; what it records is in its own saved record |

## Bug reports tried

The same reports as in the last bundle: GitHub has no newer bug, and the CurseForge journal holds no comment for KickCD.

| Report | What the log and the report say | Enough? |
|---|---|---|
| #8 no icons on a French Elemental Shaman | The rebuild line names the class, the spec, its number and zero watched; `spells` shows an empty list | Yes |
| #7 casts that cannot be interrupted show in the interruptible mode | The visibility line ends in the gate (on, off, secret), and `interrupt` prints what the client returned | Yes |
| #15 the global cooldown fills the log | Lines the global cooldown explains end in `(gcd)` | Yes, as decided then |
| #3 no swipe while a charge recharges | `chargeCdObj` and `charges` in the `cooldowns` section, in combat too | Yes |
| #34 and #35 a handle or a label is in the wrong place | The anchors and each label setting that differs from its default | Partly, and ruled so: a screenshot shows drawing geometry better |
| "my cast bar never shows" | `cast not shown:` with the visibility mode, `cast bar off` or no cast | Yes |
| "my icons never show" | The hidden line with its mode on the first refresh after logging goes on | Yes |
| "my colors changed after an update" | `[Migrate] at login: schema v3 -> v10; ...`, when logging is turned on in that same session | Yes |

## Counts

Headless, with the addon's own loader and mocks, so these are counts from fakes and not from a dungeon. Every count is
the one the last bundle recorded.

| | Retail | WoW Forever |
|---|---|---|
| Lines in a normal session (steps 1 to 3) | 102 | 102 |
| Lines in a steady state, five paths run 100 times each (step 4) | 0 | 0 |
| 100 loading screens | 100 | 100 |
| Diagnostics report, running | 91 | 88 |
| Diagnostics report, stood down | 71 | 70 |
| The report's cap (`lib.DIAG_MAX_LINES`) | 1200 | 1200 |
| Lines with logging off | 0 | 0 |

| Session step, both clients | Lines |
|---|---|
| Debug on | 4 |
| Loading screen, nothing changed | 4 |
| Target acquired, not casting | 1 |
| Cast, visibility always | 3 |
| Cast, in_combat mode, out of combat | 6 |
| Combat entered | 3 |
| Cast in combat | 3 |
| Combat left | 3 |
| Cast, cast bar switched off | 8 |
| Cast, interruptible mode, friendly target | 4 |
| Cast, interruptible mode, hostile target | 3 |
| Cast, no duration object | 6 |
| One cooldown on and off | 2 |
| One global cooldown | 2 |
| One color changed | 1 |
| Unlock and lock | 12 |
| Console cleared while the grid is hidden, then a refresh | 3 |
| Back to always | 3 |
| Grid too small (1 slot) | 6 |
| Spell added and removed | 8 |
| Each settings page opened | 6 |
| Stand down and up | 8 |

**Report lines per section** (Retail running / stood down; WoW Forever differs only where noted): Diag 19 / 19, State
4 / 4, Set 25 / 25, Units 2 / 2, Spells 3 / 3, Cooldowns 7 / 1 (Forever 5 / 1), CMCache 1 / 1 (Forever none), IconGrid
6 / 1, Castbar 9 / 1, Interrupt 9 / 9, UnitLabel 2 / 1, Events 1 / 1, Perf 1 / 1, Sim 1 / 1, TIMING 1 / 1.

**The quiet paths:** cooldown poll, bag update, spells changed, target changed, general section applied again. A loading
screen writes one line each time, on purpose.

**Paths that change every time,** each played 100 times on both clients: a cast start and stop in `always` mode 201
lines; the same in the default interruptible mode 200; the global cooldown on and off 200;
one cooldown on and off 200.

**Logging off.** The buffer stays empty and nothing is built for a line that is not written. The counts are from the
second script below, the same on both clients:

| Where | Played | Before (the last bundle) | Now |
|---|---|---|---|
| `modules/IconGrid.lua`, the list line | 100 `SPELLS_CHANGED` events, two units | 400 `tostring` calls, 200 joined strings | 0 |
| `modules/Cooldowns.lua`, the rebuild line | the same 100 events | 600 ids collected (400 on WoW Forever) | 0 |
| `modules/Sim.lua`, three lines | one simulation started, then ended by combat | 3 `tostring` calls | 0 |

These counts see text and the two id lists, not every table, so each call of the sink, of its gates and of the addon's
own wrappers was also read by hand, with what runs before its gate. None builds anything there. Two texts are made with
logging off on purpose: the one line a login that changed something holds for later, and the message of a failed
migration, which chat prints. The other text calls the script lists are look and layout signatures, the chat warning for
dropped icons, and the library's own.

**Sim mode, played apart**, all steps: Retail boss 66 lines over 16 steps, friend 43 over 12, item 49 over 11, leave 39
over 9, miss 43 over 13, pull 52 over 14. WoW Forever boss 53 over 15, friend 39 over 10, the others the same.

**The probe, played apart:** a stop while stopped, a second start and an unknown word write one line each; a start and a
stop that work write none; with logging off there is no line.

**Not measured:** the skin editor and the performance panel (the library's own windows), what the probe records, and
anything that depends on real secret values.

## Gate

On `f7ae000f`: Retail 2223 passed, 0 failed, 1 skipped; WoW Forever 2213 passed, 0 failed, 11 skipped (both with
`--jobs 1` and `--jobs 4`); `luacheck` 0 warnings and 0 errors in 193 files; seeds tools 56 tests OK; no function above
CCN 15; the performance budgets 58 of 58 within.

## The measuring script

The same script as in the last bundle, unchanged. Run from the addon's root:
`~/.claude/dev-copilot/bin/ka0s-bounded lua <scratch>/measure.lua`, and again with `KA0S_KIT_CLIENT=forever`. `V=1`
prints the lines too.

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

What is built with logging off, and the probe (its last lines now play the verbs):

```lua
-- Played with logging OFF: what the three places build for a debug line that is never written.
arg = { [0] = "./tests/run.lua" }
local f = assert(io.open("tests/run.lua")); local src = f:read("*a"):gsub("\r\n", "\n"); f:close()
local cut = assert(src:find("\n-- Shared instance", 1, true))
local load_, Kit, Loader = assert(loadstring(src:sub(1, cut) .. "\nreturn loadInstance, Kit, Loader", "@run-head"))()
local FOREVER = os.getenv("KA0S_KIT_CLIENT") == "forever"
local inst = load_(true, true, FOREVER and function(m) m.__learn({ 19503, 19577, 1499, 20549 }, 0) end or nil,
  FOREVER and { world = "forever" } or nil)
local NS, M = inst.NS, inst.mocks; NS.Util.print = function() end
M.__fireEvent("PLAYER_LOGIN"); M.__flushTimers()
print("logging", tostring(NS.State.debug))
local C, G = NS:GetModule("Cooldowns"), NS:GetModule("IconGrid")
local real, n, ids = C._logRebuild, 0, 0
C._logRebuild = function(s, a, b, c, w, k) n = n + 1; ids = ids + #w + #k; return real(s, a, b, c, w, k) end
local ts, hits, on = tostring, {}, false
_G.tostring = function(...) if on then local i = debug.getinfo(2, "Sl"); local s = i.short_src:gsub("^%./", "") .. ":" .. i.currentline
  hits[s] = (hits[s] or 0) + 1 end return ts(...) end
on = true
for _ = 1, 100 do NS.DeliverEvent("SPELLS_CHANGED"); M.__flushTimers() end
on = false
print("100 SPELLS_CHANGED: rebuilds " .. n .. ", ids collected " .. ids); for s, c in pairs(hits) do print(c, s) end
hits = {}
_G.KICKCD_TEST = { root = ".", load = load_, Kit = Kit, Loader = Loader }
local SS = dofile("tests/sim_support.lua"); local env = SS.load({ client = FOREVER and "forever" or nil }); env.advance(100)
env.NS.Util.print = function() end; env.NS.db.profile.locked = true
print("sim logging", ts(env.NS.State.debug)); on = true
local ok = env.NS.Sim:Start({ scenario = "pull", seed = 0 }); env.advance(0)
env.NS.SimHost.OnWatchEvent("PLAYER_REGEN_DISABLED"); on = false
print("sim started", ts(ok)); for s, c in pairs(hits) do if s:find("Sim") then print(c, s) end end
local N = env.NS; N.Sim:Stop(); env.advance(0); N.DebugLog:SetEnabled(false); N.DebugLog:Clear()
local function verbs() for _, w in ipairs({ "stop", "start", "start", "nonsense", "stop" }) do N.Probe.OnVerb(w) end end
verbs(); print("probe, logging off: lines", #N.DebugLog.buffer)
N.DebugLog:SetEnabled(true); N.DebugLog:Clear(); verbs()
for _, l in ipairs(N.DebugLog.buffer) do print("probe", l) end
```
