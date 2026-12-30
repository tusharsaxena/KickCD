-- core/KickCD.lua
-- See docs/module-map.md.
--
-- AceAddon bootstrap: turns the plain `KickCD` table that Compat / Util /
-- Database have been hanging fields on into the actual AceAddon object,
-- preserving every prior field. Registers slash commands and exposes
-- KickCD:OpenSettings().

-- ---------------------------------------------------------------------------
-- Promote the bootstrap table to an AceAddon
-- ---------------------------------------------------------------------------
--
-- Earlier core/* files have hung their fields on the private namespace table
-- NS. AceAddon accepts a pre-existing object as its first argument and adds
-- AceAddon / mixin methods directly onto it, so passing NS here gives one
-- object that has both NS.Compat / NS.Util / NS.Database (set earlier) AND
-- NS:RegisterChatCommand / SendMessage / NewModule / ... (set by the mixins).
-- Nothing is published to _G; see the note below.

local _, NS = ...

-- AceAddon stamps its mixin methods onto NS in place. NS is the private
-- namespace table WoW passes as the second vararg to every file, and the
-- core/* files loaded earlier have already hung Compat / Util / Database /
-- Const / State onto this same NS. After this call NS IS the addon object —
-- there is NO _G.KickCD rebind; the namespace stays private (architecture-§1).
-- The return value is deliberately discarded: NewAddon promotes the table it
-- is handed, so it hands back the very NS we passed in. Capturing it (as the
-- former NS.addon field did) only created a self-reference with no callers.
LibStub("AceAddon-3.0"):NewAddon(
    NS,
    "KickCD",
    "AceConsole-3.0",
    "AceEvent-3.0")

-- Public version stamp.
NS.VERSION = "2.2.0"

-- Fresh AceEvent-embedded table for a message-bus / event RECEIVER (architecture-§4).
-- Any consumer that is NOT itself an AceAddon module (which already gets its
-- own AceEvent embed) MUST own a private target from this factory rather than
-- registering on the shared addon object: CallbackHandler keys callbacks by
-- (message, target), so two receivers of one message on the SAME object would
-- silently clobber — only the last registrant would fire (AP-32 / KCD-09).
function NS.NewBusTarget()
    local AceEvent = LibStub("AceEvent-3.0", true)
    if not AceEvent then return nil end
    local t = {}
    AceEvent:Embed(t)
    return t
end

-- ---------------------------------------------------------------------------
-- Lifecycle
-- ---------------------------------------------------------------------------

function NS:OnInitialize()
    -- Database:Init() builds the AceDB instance and seeds spells from
    -- defaults/Spells.lua. After this returns, KickCD.db is the live
    -- AceDB object — a contract relied on by every module.
    if self.Database and self.Database.Init then
        self.Database:Init()
    end

    -- The skin the active profile names (core/SkinSetup.lua), right after the store exists: the
    -- owner registered at file load, before AceDB, and has worn Ka0s Default since. Before any
    -- module builds a frame (they enable at PLAYER_LOGIN), so the first paint is the profile's.
    if NS.ApplySkinChoice then NS.ApplySkinChoice() end

    -- The fade's settings (core/FadeSetup.lua): the library reads `general.fade`, `fadeIn` and
    -- `fadeOut` off the live profile at every show and hide, so this one registration covers a
    -- settings write and a profile switch, for KickCD's displays and the library's own windows.
    if NS.Fade and NS.Fade.Register then NS.Fade.Register() end

    -- The combat listener (core/State.lua). Armed here rather than at State.lua's
    -- file load because it registers through NS.RegisterEventList, which
    -- core/CoreSetup.lua defines after State.lua loads. ADDON_LOADED always
    -- precedes PLAYER_LOGIN, so the login seed is never missed.
    if NS.State and NS.State.Arm then NS.State.Arm() end

    -- Debug logging is a session-only flag (KickCD.State.debug) seeded off on
    -- every load — it is NEVER read back from SavedVariables (debug-logging-§5). No
    -- seeding here on purpose.

    -- Slash commands. Both /kickcd and /kcd dispatch to OnSlashCommand,
    -- which runs `config` when called bare and routes to the
    -- COMMANDS / DEBUG_COMMANDS dispatch tables otherwise.
    self:RegisterChatCommand("kickcd", "OnSlashCommand")
    self:RegisterChatCommand("kcd",    "OnSlashCommand")
end

-- THE FIRST-RUN SKIN PICKER WAITS FOR IDLE (performance-§13, *Never stacked on the login,
-- world-entry or regen frame*; the 2026-12-19 perf run's S-2). OnEnable runs in PLAYER_LOGIN's
-- frame, which every addon's own setup already fills, and the picker builds a window and unlocks the
-- HUD as its preview: no player action asked for it. LibKa0s-Stepper-1.0's idle queue runs it
-- IDLE_DELAY (5) seconds after PLAYER_ENTERING_WORLD, out of combat, once a session; the job asks
-- NS.MaybeShowSkinPicker(true) then, which re-reads the profile and the stand-down, and only ever
-- shows: on a seen profile it leaves a picker the player opened since alone. A profile event
-- (core/Database.lua) is the player's own act and still asks at once, and so does `/kcd skin`.
-- Without the library the picker is asked in OnEnable's frame, as before.
NS.FIRST_RUN_IDLE_KEY = "KickCD.firstRunPicker"
local function queueFirstRunPicker()
    if not NS.MaybeShowSkinPicker then return end
    local Stepper = LibStub and LibStub("LibKa0s-Stepper-1.0", true)
    if not (Stepper and Stepper.WhenIdle) then return NS.MaybeShowSkinPicker() end
    Stepper.WhenIdle(NS.FIRST_RUN_IDLE_KEY, function() NS.MaybeShowSkinPicker(true) end)
end

function NS:OnEnable()
    -- Modules register themselves via NewModule(...) and AceAddon
    -- auto-enables them.

    -- Build the options surface (settings/OptionsSetup.lua -> the library's
    -- O.CreateOptionsPanel): resolve AceGUI, validate the assembled schema,
    -- register the parent canvas category, then drain the six page builders
    -- queued by settings/<page>.lua's NS.RegisterOptionsPage calls.
    --
    -- Here rather than in a private bootstrap frame of its own, because
    -- options-ui-§5 puts registration at PLAYER_LOGIN and AceAddon's OnEnable
    -- IS PLAYER_LOGIN. The call is idempotent (the library refuses to register
    -- a second Blizzard category), so a re-enable is harmless.
    if NS.CreateOptionsPanel then NS.CreateOptionsPanel() end

    -- The launcher (core/LauncherSetup.lua): one LibDataBroker object, handed to
    -- LibDBIcon (launcher-§1). HERE rather than in OnInitialize because Register
    -- resolves `db.global.minimap` and OnInitialize is what builds the db. It is
    -- idempotent, so a re-enable costs nothing.
    if NS.Launcher then NS.Launcher:Register() end

    -- THE STORED MASTER SWITCH, TAKEN FOR THE FIRST TIME THIS SESSION
    -- (slash-commands-§7). The `disabled` hold persists by being re-taken at
    -- load from the store, which is the whole of how a disabled addon stays
    -- disabled across a /reload -- the latch itself persists nothing.
    --
    -- HERE, and it has to be here rather than in OnInitialize: AceAddon runs this
    -- function and THEN enables the modules, so the hold is taken before a single
    -- module's OnEnable runs and each of them finds NS.IsDown() already true and
    -- registers nothing. Taken in OnInitialize it would be a hold over an addon
    -- whose db had just been built and whose modules had not run at all; taken
    -- after the cascade there is no such moment to take it in.
    if NS.RefreshEnabledHold then NS.RefreshEnabledHold() end

    -- The first-run skin picker (core/SkinSetup.lua), once per session, on a profile that has not
    -- closed it (owner ruling O3), queued for the idle moment (queueFirstRunPicker, above). After the
    -- panel is registered, so its gear has the General page to open; the job reads the hold when it
    -- runs, so a disabled addon brings up no window; the stored skin was applied in OnInitialize. In
    -- combat it holds to the frame after PLAYER_REGEN_ENABLED.
    queueFirstRunPicker()
end

-- ---------------------------------------------------------------------------
-- Slash command dispatch
-- ---------------------------------------------------------------------------
--
-- Two ordered tables drive the entire slash UX: COMMANDS for top-level
-- subcommands and DEBUG_COMMANDS for /kcd debug ... Each entry is
-- {name, description, fn}. The dispatcher (a) runs `config` (the settings
-- landing page) when invoked with no args, (b) looks up by name, (c) prints help on an
-- unknown name. Help text is generated from the same tables, so adding a
-- command means adding a single row.

-- (`trim` lived here to strip the raw slash input. LibKa0s-Slash-1.0's OnSlash
-- does that itself, so the last caller went with the dispatcher.)

local function p(self, ...)
    self.Util.print(...)
end

-- A host-owned `/kcd` verb refused: the chat line `msg` is the player's, and
-- one gated line on `tag` names the guard for the pasted log (debug-logging-§8,
-- refusals: the report is "nothing happened", and the guard is the answer).
-- `sub` and `detail` (the offending word, quoted) are optional; everything is
-- formatted behind the gate. The refusals LibKa0s-Slash decides itself (an
-- unknown verb, a bad `set` value, a feature verb while disabled, a profile
-- switch in combat) are the library's `[Cmd]` lines, written through the Slash
-- descriptor's `debug` (settings/Slash.lua), and are not repeated here.
local function refuse(self, tag, verb, sub, guard, msg, detail)
    if NS.State and NS.State.debug and NS.Debug then
        NS.Debug(tag, "/kcd %s%s refused: %s%s", verb, sub and (" " .. sub) or "", guard,
            detail ~= nil and (" '" .. tostring(detail) .. "'") or "")
    end
    return p(self, msg)
end

-- A REPORT verb's read-out (debug-logging-§15, slash-commands-§4's "Chat or the console", the
-- owner's ruling of 2026-11-08, LibKa0s#79): `body(out)` writes the lines, and LibKa0s-DebugLog's
-- `D:Report` puts them in the debug console under a `/kcd <title>` header through the UNGATED
-- append (so they land with logging off, and the flag is never touched), reveals a hidden console
-- and prints exactly one chat pointer. A verb's usage or refusal line is printed by the verb BEFORE
-- it gets here, in chat, and writes no report. Without LibKa0s, core/DebugLogSetup.lua's stub
-- streams the same lines to chat with no pointer. tests/test_reports.lua pins the shape per verb.
local function report(self, tag, title, body)
    return self.DebugLog:Report(tag, title, body)
end

-- (The `version` verb reads NS.Version(), the core/EnvSetup.lua seam. The
-- six-line C_AddOns ladder that used to sit here was one of THREE inline copies
-- in this addon and one of eleven across the collection; it lives in
-- LibKa0s-Env-1.0 now, with the same TOC-then-NS.VERSION preference and the
-- same refusal to touch the deprecated global. settings/Slash.lua and
-- core/PerfSetup.lua went the same way, so the three cannot disagree.)

-- The guards before the write, as refuse's (guard, message) pair; nil when the write may go ahead.
local function lockRefusal(self, value)
    if not (self.db and self.db.profile) then
        return "db not ready", "db not initialized yet"
    end
    -- Unlocking is KickCD's preview and never runs beside a simulation (KickCD#38 H5, KC-06): unlock,
    -- toggle and the launcher's Locked entry all land here and refuse. Locking stays allowed.
    if not value and NS.Sim and NS.Sim:IsActive() then
        return "simulation running", NS.L["End the simulation first (/kcd sim stop)."]
    end
end

-- The write itself, through the seam: true when the Store took it.
local function storeLocked(self, v)
    local S = self.Settings and self.Settings.Store
    return S and S.Set and S.Set("locked", v)
end

-- Set db.profile.locked through the schema seam (NS.Settings.Store.Set), then
-- repaint an open panel's widgets (Helpers.RefreshScalars) -- the same two steps
-- Helpers.SetAndRefresh takes for `/kcd set locked true` and the General >
-- "Lock frame" checkbox, so the row's onChange and the announce fire here too.
--
-- The seam or nothing (architecture-§5, #20), and the seam is enough on the load
-- that most needs it. `locked` is composed by LibKa0s-Options-1.0's Master
-- controls block, so a library-absent load has no such row; it is on
-- NS.Settings.WRITE_THROUGH (settings/SchemaSetup.lua, options-ui-§1 route (a),
-- WS-02), and both the live Schema instance and its degradation stub store a
-- listed path with no row. So lock, unlock and toggle still work there, and
-- RefreshScalars is simply absent when no panel exists. Only a load whose
-- settings layer never came up (no Store) says so and writes nothing -- it
-- never falls back to `db.profile.locked = v` around the seam.
local function setLocked(self, value)
    local verb = value and "lock" or "unlock"
    local guard, msg = lockRefusal(self, value)
    if guard then return refuse(self, "Set", verb, nil, guard, msg) end
    local v = value and true or false
    if not storeLocked(self, v) then
        return refuse(self, "Set", verb, nil, "settings layer not ready", "Settings layer not ready yet")
    end
    local H = self.Settings.Helpers
    if H and H.RefreshScalars then H.RefreshScalars() end
    p(self, "icon grid " .. (v and "locked" or "unlocked"))
end

--- Flip the lock, through the one writer above.
---
--- Published because it has TWO callers and they must not be two
--- implementations: `/kcd toggle` below, and the launcher's options menu, whose
--- Locked entry is this function (core/LauncherSetup.lua's toggleLock).
--- launcher-§2 (v2.67.0) says in as many words that each menu entry drives the
--- addon's EXISTING switch through the same handler its slash verb uses rather
--- than holding a copy of it. This is that handler, and it holds no state: it
--- reads db.profile.locked and hands the negation to setLocked, which writes
--- through the schema seam (Store.Set, then RefreshScalars) like the
--- `Lock frame` checkbox and `/kcd set locked` do.
function NS.ToggleLock()
    local cur = NS.db and NS.db.profile and NS.db.profile.locked
    setLocked(NS, not cur)
end

--- Lock (true) or unlock (false), through the same one writer: the handler `/kcd lock` and
--- `/kcd unlock` run, published for the skin picker's eye (core/SkinSetup.lua's spec.preview,
--- R6-PV), so the picker's enter and restore, the eye, the verbs, the launcher and the `Lock frame`
--- checkbox are one write with one refusal (lockRefusal: no unlock beside a running simulation).
function NS.SetLocked(value)
    setLocked(NS, value and true or false)
end

-- Forward declarations so command tables and dispatchers can reference each
-- other without ordering pain.
local printHelp, runDebug, listSettings, getSetting, setSetting, runProfile
local runReset, runResetAll, runResetPosition, runSpells

--- Switch the addon on or off: THE handler `/kcd enable` and `/kcd disable` run.
---
--- Published for the same reason as NS.ToggleLock above: it has two callers,
--- the two verbs below and the launcher's options menu, whose Enabled entry is
--- this function (core/LauncherSetup.lua's setEnabled, launcher-§2 v2.67.0).
--- It is `/kcd set enabled <bool>` and nothing else, so the menu, the verbs and
--- the Master-controls row share one stored path, one write seam
--- (options-ui-§1) and one confirmation line. setSetting is the forward
--- declaration above, resolved at call time.
function NS.SetMasterEnabled(on)
    setSetting(NS, on and "enabled true" or "enabled false")
end

-- Published on KickCD as KickCD.COMMANDS at the bottom of this block so
-- the settings panel's main page can render the same list /kcd help
-- prints. Single-source-of-truth: a new entry surfaces in chat output AND
-- in the Settings UI without further plumbing.
-- Handlers take (rest) — everything after the verb, case and internal spacing
-- preserved — because that is what LibKa0s-Slash-1.0's dispatcher calls them
-- with (slash-commands-§3). They used to take (self, rest); `self` was always
-- NS, so each closure now names NS directly. A handler still expecting `self`
-- would read the REST of the line as its self and the argument as nil, which is
-- silently wrong rather than an error — hence the case in tests/test_slash.lua.
local COMMANDS = {
    {"help",          NS.L["List available commands"],
        function() printHelp(NS) end},
    {"version",       NS.L["Print the addon version"],
        function() p(NS, "v" .. NS.Version()) end},
    {"config",        NS.L["Open the settings panel"],
        function() NS:OpenSettings() end},
    -- `skin` is RESERVED (slash-commands-§2, LibKa0s v1.82.0's O.SkinVerb, ruling D-16): the picker
    -- a new profile shows, on demand (core/SkinSetup.lua's NS.RunSkinVerb). A feature verb: refused
    -- while the addon is disabled (NS.FEATURE_VERBS below).
    {"skin",          NS.L["Choose a skin: open the skin picker"],
        function() NS.RunSkinVerb() end},
    -- RESERVED verbs (slash-commands-§2), and ALIASES rather than a switch of
    -- their own. Every addon already carries the addon-wide `Enable KickCD`
    -- checkbox as the first row of General > Master controls (options-ui-§15);
    -- what was missing was the CLI route to it, so the answer to "turn this off
    -- without opening anything" was "find the panel first".
    --
    -- They dispatch into setSetting (through NS.SetMasterEnabled, which the
    -- launcher's menu calls too), which IS `/kcd set` -- same stored path,
    -- same single write seam (options-ui-§1), same onChange, and the slash-commands-§5 `set`
    -- confirmation line for free. So they hold NO state of their own: no second
    -- key, no session flag, no NS.enabled, and the checkbox and the verbs cannot
    -- show the player two different answers.
    --
    -- `/kcd` and these two keep working while the addon is DISABLED, and that is
    -- what stops the pair being one-way. The registration is in OnInitialize and
    -- is unconditional, and nothing in this addon tears down the chat command,
    -- this table or the dispatcher when `enabled` goes false -- the modules stand
    -- their DRAWING down and nothing else. Setup, not a feature
    -- (slash-commands-§2), and tests/test_slash_degraded.lua pins it.
    {"enable",        NS.L["Enable KickCD"],
        function() NS.SetMasterEnabled(true) end},
    {"disable",       NS.L["Disable KickCD — `/kcd enable` turns it back on"],
        function() NS.SetMasterEnabled(false) end},
    {"lock",          NS.L["Lock the icon grid in place"],
        function() NS.SetLocked(true) end},
    {"unlock",        NS.L["Unlock the icon grid for dragging"],
        function() NS.SetLocked(false) end},
    {"toggle",        NS.L["Toggle the icon grid lock state"],
        function() NS.ToggleLock() end},
    {"list",          NS.L["List every setting and its current value"],
        function() listSettings(NS) end},
    {"get",           NS.L["Print a setting's current value — `/kcd get <path>`"],
        function(rest) getSetting(NS, rest) end},
    {"set",           NS.L["Set a setting — `/kcd set <path> <value>` (try /kcd list)"],
        function(rest) setSetting(NS, rest) end},
    {"reset",         NS.L["Reset one setting to its default — `/kcd reset <path>`"],
        function(rest) runReset(NS, rest) end},
    {"resetall",      NS.L["Reset every schema-driven panel AND every spec's spell list to defaults"],
        function() runResetAll(NS) end},
    -- `profile` is a HOST verb (not on slash-commands-§2's reserved list); what it
    -- does is LibKa0s-Slash-1.0's (minor 17): bare lists the stored profiles with the
    -- current one marked, `profile <name>` switches to an EXISTING profile only
    -- (quotes stripped, case and inner spaces kept, a typo refused with the list
    -- rather than created), and a switch in combat is refused. The library reads
    -- the store through the descriptor's `profiles` field (settings/Slash.lua);
    -- the one switch line in the debug log is Database:OnProfileChanged's.
    {"profile",       NS.L["List profiles, or switch to one: profile <name>"],
        function(rest) runProfile(NS, rest) end},
    {"resetposition", NS.L["Restore the icon grids to their default screen positions"],
        function() runResetPosition(NS) end},
    {"spells",        NS.L["Spell-list editor — try `/kcd spells` for the list"],
        function(rest) runSpells(NS, rest) end},
    {"debug",         NS.L["Debug subcommands — try `/kcd debug` for the list"],
        function(rest) runDebug(NS, rest) end},
    -- `diagnostics` is RESERVED (slash-commands-§2) and live while disabled
    -- (LibKa0s-Slash-1.0 minor 16 puts it on LIVE_VERBS): the report is how a
    -- player shows what a disabled addon is doing. It writes one report into
    -- the debug console after whatever trace is already there (debug-logging-§14);
    -- `/kcd debug diagnostics` is the same report. No other name runs it: no
    -- `diag`, `dump` or `dx`, as a row, a debug word or an alias.
    {"diagnostics",   NS.L["Write a diagnostic report to the debug console, for a bug report"],
        function() NS.DebugLog:RunDiagnostics() end},
    -- `perf` is a RESERVED verb across the collection (slash-commands-§2) and
    -- must be registered by the addon, never by the library: the lib returns
    -- lines and we print them through the tagged printer.
    {"perf",          NS.L["Measure performance — try `/kcd perf` for the workflow"],
        function(rest)
            for _, line in ipairs(NS.Perf.OnCommand(rest or "")) do p(NS, line) end
        end},
    -- `sim` is the simulator's ONE row (LibKa0s-Sim-1.0's host contract H7, KickCD#38): the
    -- library's verbs (`start`, `step`, `run`, `stop`, `panel`, ...) parse the rest. No key binding.
    -- It is not the only route: preview-mode's three surfaces add the launcher's *Sim mode* entry
    -- (core/LauncherSetup.lua) and the Master controls *Sim mode* box, all onto NS.ToggleSim
    -- (core/SimSetup.lua). The major's own text still says slash-only (H7, OWNER_SCOPE C.11), which
    -- the standard overrides. NS.Sim is read at call time -- the live instance, or
    -- core/SimSetup.lua's stub, which says the simulator needs the library. A feature verb: refused
    -- while the addon is disabled (below).
    {"sim",           NS.L["Run a simulation of interrupts and cooldowns — try `/kcd sim`"],
        function(rest) NS.Sim:RunVerb(rest or "") end},
    -- `probe` is RESERVED (slash-commands-§2, Reserved sub-verbs): the WoW Forever port's probe
    -- (MKF-KC-16, modules/Probe.lua) records client facts into db.global.probe until stopped.
    -- `/kcd debug probe` stays as its alias (DEBUG_COMMANDS below), the same handler. Live while
    -- disabled (NS.EXTRA_LIVE_VERBS below): P.Start refuses on the disabled line by itself (KCD-2).
    {"probe",         NS.L["Record client facts for the WoW Forever port: probe start, stop, status or clear"],
        function(rest) NS.Probe.OnVerb(rest) end},
}

-- ---------------------------------------------------------------------------
-- The disabled state: the gate is the LIBRARY's, the judgment is ours
-- ---------------------------------------------------------------------------
--
-- While `enabled` is false, a verb that DRIVES THE ADDON'S FEATURES answers on
-- ONE tagged line naming `/kcd enable` and does nothing else (slash-commands-§2's
-- SHOULD). Acting is the wrong answer twice over -- the player asked for
-- something the addon is standing down from doing, and a silent no-op leaves
-- them with no clue why nothing happened.
--
-- THE GATE ITSELF IS NO LONGER HERE. This file used to wrap every entry in the
-- table below in a closure that checked the stored flag, because
-- LibKa0s-Slash-1.0 had no gate to hand it to. It has one now (minor 14 at v1.42.0):
-- settings/Slash.lua passes `isEnabled` and `brandName`, and the dispatcher
-- refuses the host's own feature verbs after the COMMANDS lookup -- which is one
-- behavior the host wrapper never got right, since a wrapper on the table cannot
-- tell a TYPO from a verb (a misspelling deserves `unknown command`, not "the
-- addon is disabled", which tells a player who mistyped that their spelling was
-- fine). The refusal LINE is the library's too, and deliberately: it is one
-- sentence, the collection spells it once, and eleven addons each wording it
-- their own way is exactly the drift the shared printer exists to end. So there
-- is no locale key for it here any more either.
--
-- WHAT STAYS OURS IS WHICH VERBS ARE LIVE. The library ships the standard's
-- thirteen reserved verbs (`help`, `config`, `version`, `enable`, `disable`,
-- `debug`, `diagnostics`, `perf`, `get`, `set`, `list`, `reset`, `resetall`) and
-- the bare `/kcd` opens the panel in either state. The set below is what THIS
-- addon adds to those thirteen, and settings/Slash.lua unions the two rather than
-- re-typing them -- a narrowed copy of the library's list is the one thing a host
-- MUST NOT pass.
--
-- `spells` IS THE FOURTEENTH, and it is this addon's own judgment rather than
-- the standard's list. The per-spec spell lists are stored ARRAYS, and an array
-- is addressable as a whole while its members deliberately are not -- so no
-- schema row covers them and `/kcd get|set|list|reset` cannot reach them at all.
-- `/kcd spells` is their ONLY CLI route, which makes it the schema CLI for that
-- data rather than a feature verb: refusing it would put "read and repair your
-- settings while the addon is off" out of reach for the one part of the
-- configuration that needs it most, which is the exact thing the live set exists
-- to protect. It configures; it does not drive.
--
-- `profile` IS THE FIFTEENTH, for the same reason. It is a host verb, not a
-- reserved one, so the library leaves it off LIVE_VERBS and each host decides
-- (LibKa0s-Slash-1.0 minor 17). Switching to a profile whose settings are
-- right is a repair, and a player who turned the addon off because the
-- settings were wrong is the one who needs it. The switch also re-reads the
-- master switch from the new profile (Database:OnProfileChanged), so it can
-- bring a disabled addon back up.
--
-- `probe` IS THE SIXTEENTH (KCD-7). It is reserved but not on the library's
-- thirteen, so the host decides. `status`, `stop` and `clear` read or repair a
-- record, and `start` refuses ITSELF while the addon is down (modules/Probe.lua's
-- P.Start, KCD-2), on the collection's disabled line. A library refusal on top
-- would only make `/kcd probe` answer differently from its alias `/kcd debug
-- probe`, which rides the live `debug` verb.
--
-- WHAT IS LEFT REFUSED IS SIX, and each really does drive the display. `lock`,
-- `unlock` and `toggle` flip the addon's PREVIEW SWITCH -- unlocking IS this
-- addon's preview, the launcher menu's Locked entry (launcher-§2) -- and
-- with the addon off there is no grid and no placeholder to unlock
-- (slash-commands-§8 says so in as many words). And `resetposition` re-anchors
-- the icon grids and fires CONFIG_CHANGED so the live grids move, then echoes
-- "icon grid positions reset" at a player who can see no grid: an acknowledgment
-- of something that visibly did not happen. `sim` plays simulated casts and
-- cooldowns through the live grids and cast bars, which a disabled addon has stood
-- down (the Sim major's host contract H7 makes it a refused feature verb). `skin` opens the
-- skin picker, a window a disabled addon does not bring up (ruling D-16).
NS.EXTRA_LIVE_VERBS = { "spells", "profile", "probe" }

-- THE SAME SIX, NAMED, for the one load where there is no library to union
-- with: settings/Slash.lua's degradation stub refuses exactly these while the
-- addon is disabled. It is this addon's own list of its own feature verbs, not a
-- copy of the library's reserved thirteen (slash-commands-§1 lets a stub carry one
-- library string, and it is DISABLED_LINE_FORMAT). tests/test_slash_degraded.lua pins it
-- against the live gate: COMMANDS minus the live union MUST be this list.
NS.FEATURE_VERBS = { "lock", "unlock", "toggle", "resetposition", "sim", "skin" }

NS.COMMANDS = COMMANDS

-- The optional unit word of `/kcd debug castbar` and `/kcd debug interrupt`
-- (KC-R-04): none means target, and focus is the other tracked unit. Any case;
-- anything else is nil, which the caller refuses.
local DEBUG_UNITS = { [""] = "target", target = "target", focus = "focus" }
local function parseDebugUnit(word)
    return DEBUG_UNITS[(word or ""):match("^%s*(%S*)"):lower()]
end

-- Resolve the unit word for debug sub-verb `sub`, or refuse it and return nil.
local function debugUnit(self, sub, rest)
    local unit = parseDebugUnit(rest)
    if unit then return unit end
    local word = (rest or ""):match("^%s*(%S*)"):lower()
    refuse(self, "Debug", "debug", sub, "unknown unit",
        "unknown unit '" .. word .. "', expected target or focus", word)
end

-- The unit dumps' bail as a short answer (AD-79-KC review): with no such unit the dump would
-- be one line, and a one-line answer stays in chat rather than becoming a report. Raw
-- _G.UnitExists, the same read both dumps make (they inspect the REAL client).
local function noUnit(self, unit)
    if _G.UnitExists and _G.UnitExists(unit) then return false end
    p(self, "no " .. unit)
    return true
end

local DEBUG_COMMANDS = {
    -- First, so the bare `/kcd debug` list shows the report before the topic
    -- dumps. runDebug tests the word before this table is consulted at all
    -- (debug-logging-§14); the row is here for that list.
    {"diagnostics", NS.L["Write the full diagnostic report (same as /kcd diagnostics)"],
        function(self) self.DebugLog:RunDiagnostics() end},
    -- The four topic dumps are reports: their lines go to the console (report above), and only a
    -- refusal (module missing, an unknown unit word) or a short answer (`no target` from the unit
    -- dumps, `no rejected events`) is said in chat.
    {"spells", NS.L["Write the watched spell list with cooldown state to the debug console"],
        function(self)
            local m = self:GetModule("Cooldowns", true)
            if m and m.DebugDump then report(self, "Debug", "debug spells", function(out) m:DebugDump(out) end)
            else refuse(self, "Debug", "debug", "spells", "Cooldowns module not loaded", "Cooldowns module not loaded") end
        end},
    {"castbar", NS.L["Write a unit's cast bar state to the debug console (target by default, or focus)"],
        function(self, rest)
            local unit = debugUnit(self, "castbar", rest)
            if not unit then return end
            local m = self:GetModule("Castbar", true)
            if m and m.DebugDump then
                if noUnit(self, unit) then return end
                report(self, "Debug", "debug castbar", function(out) m:DebugDump(unit, out) end)
            else refuse(self, "Debug", "debug", "castbar", "Castbar module not loaded", "Castbar module not loaded") end
        end},
    {"interrupt", NS.L["Write the UnitCastingInfo / UnitChannelInfo positions of [target|focus] (target by default) with each type + secret-tainted flag, plus what the visibility logic decides — use to diagnose 12.0 secret-value handling (to the debug console)"],
        function(self, rest)
            local unit = debugUnit(self, "interrupt", rest)
            if not unit then return end
            if NS.Compat and NS.Compat.DebugInterrupt then
                local Compat = NS.Compat
                if noUnit(self, unit) then return end
                report(self, "Debug", "debug interrupt", function(out) Compat.DebugInterrupt(unit, out) end)
            else
                refuse(self, "Debug", "debug", "interrupt", "Compat.DebugInterrupt unavailable",
                    "Compat.DebugInterrupt unavailable")
            end
        end},
    -- The WoW Forever port's probe (MKF-KC-16, modules/Probe.lua): the alias of the top-level
    -- `/kcd probe` (KCD-7), the same handler. Its own one-line answers stay in chat.
    {"probe", NS.L["Record client facts for the WoW Forever port: probe start, stop, status or clear"],
        function(_, rest) NS.Probe.OnVerb(rest) end},
    {"window", NS.L["Toggle the debug console window"],
        function(self)
            if self.DebugLog then self.DebugLog:Toggle()
            else p(self, "DebugLog module not loaded") end
        end},
    {"on",     NS.L["Enable debug logging (session only)"],
        function(self)
            if self.DebugLog then self.DebugLog:SetEnabled(true)
            else p(self, "DebugLog module not loaded") end
        end},
    {"off",    NS.L["Disable debug logging"],
        function(self)
            if self.DebugLog then self.DebugLog:SetEnabled(false)
            else p(self, "DebugLog module not loaded") end
        end},
    {"toggle", NS.L["Toggle debug logging (session only)"],
        function(self)
            if self.DebugLog then
                self.DebugLog:SetEnabled(not (self.State and self.State.debug))
            else p(self, "DebugLog module not loaded") end
        end},
    -- events-frames-taint-§1: the names NS.RegisterEventList recorded because
    -- this client raised on them. Session-only, like the list it reads.
    -- An empty list is a one-line answer and stays in chat; a list is a report.
    {"events", NS.L["List event names this client refused to register (to the debug console)"],
        function(self)
            local rejected = self.State and self.State.rejectedEvents or {}
            if #rejected == 0 then return p(self, "no rejected events") end
            report(self, "Debug", "debug events", function(out)
                for _, name in ipairs(rejected) do out("rejected event: " .. name) end
            end)
        end},
}

function printHelp(self)
    -- The header, the rows and their colors are LibKa0s-Slash-1.0's one
    -- formatter now (settings/Slash.lua). The two-space chat indent is the
    -- library's HelpRows form; the settings landing page renders the SAME rows
    -- through LandingRows, un-indented, so the two can no longer drift.
    if NS.Slash and NS.Slash.cli then return NS.Slash.cli:PrintHelp() end
    p(self, "slash help is unavailable \226\128\148 the settings layer failed to load")
end

-- The `/kcd debug` sub-verb list. Printed by the bare verb beside its console
-- toggle, and after an unknown word's refusal WITHOUT the toggle (KC-R-03).
local function printDebugList(self)
    p(self, "debug subcommands")
    for _, row in ipairs(NS.Slash.CommandRows("/kcd debug", DEBUG_COMMANDS, "  ")) do p(self, row) end
end

function runDebug(self, rest)
    -- Debug subcommands are all-lowercase identifiers. LibKa0s-Slash-1.0's
    -- SplitVerb (via NS.Slash, settings/Slash.lua) lowercases the verb and
    -- keeps the remainder's case, so callers type any case (OnSlashCommand
    -- preserves case in `rest` for schema paths).
    local sub, remainder = NS.Slash.SplitVerb(rest)
    -- The report first, before every other word and before the bare toggle
    -- (debug-logging-§14). Any case: `sub` is lowercased above. `diag` and every
    -- other near-miss fall through to the unknown-word answer below.
    if sub == "diagnostics" then return self.DebugLog:RunDiagnostics() end
    if sub == "" then
        -- Bare `/kcd debug` toggles the console window (debug-logging-§5); the flag is
        -- untouched. Print the verb list alongside so it stays discoverable.
        if self.DebugLog then self.DebugLog:Toggle() end
        return printDebugList(self)
    end
    -- The remainder goes to the row: castbar and interrupt read an optional
    -- unit word from it, every other row ignores it.
    local entry = NS.Slash.FindCommand(DEBUG_COMMANDS, sub)
    if entry then return entry[3](self, remainder) end
    -- An unknown word refuses and reprints the list; it never toggles the
    -- console, which only the bare verb does (debug-logging-§5).
    refuse(self, "Debug", "debug", nil, "unknown subcommand", "unknown debug subcommand '" .. sub .. "'", sub)
    printDebugList(self)
end

--- The entry point AceConsole's RegisterChatCommand resolves by name, kept here
--- so the registration in OnInitialize is unaffected by the dispatcher moving.
---
--- Dispatch itself is LibKa0s-Slash-1.0's (settings/Slash.lua): bare input
--- running `config`, the verb lowercasing that deliberately does NOT touch `rest` (schema
--- paths are case-sensitive and a color is several tokens), the `options` ->
--- `config` alias, and the unknown-verb line followed by the help index. NS.Slash
--- is reached at CALL time, so settings/ loading after core/ costs nothing.
function NS:OnSlashCommand(input)
    if NS.Slash and NS.Slash.OnSlash then return NS.Slash:OnSlash(input) end
    -- settings/ never loaded. Say so rather than swallowing the command.
    p(self, "slash commands are unavailable \226\128\148 the settings layer failed to load")
end

-- ---------------------------------------------------------------------------
-- Schema-driven /kcd list|get|set
-- ---------------------------------------------------------------------------
--
-- Every entry in KickCD.Settings.Schema (built up by settings/General.lua,
-- settings/Icons.lua and any future schema-driven panel) automatically
-- gets `/kcd get <path>` and `/kcd set <path> <value>` for free, plus
-- shows up in `/kcd list`. Adding a new option = one schema row; the
-- slash UI and the panel widgets are wired from the same source.

local function helpers()
    return NS.Settings and NS.Settings.Helpers
end

-- The schema CLI is LibKa0s-Slash-1.0's (settings/Slash.lua): the value
-- formatter, the `key = value` pair, the type-aware parser with its clamping and
-- enum validation, and the list/get/set verbs themselves. What used to live here
-- was ~215 lines of the same thing, one of four-plus divergent copies across the
-- collection.
--
-- Two pieces did NOT generalize and moved to settings/Slash.lua rather than
-- disappearing: the positional-{r,g,b,a} color codec, and the `valueGate` hint
-- that explains which sibling setting is gating a rejected dropdown value.

function listSettings(self)
    if NS.Slash and NS.Slash.cli then return NS.Slash.cli:CliList() end
    refuse(self, "Set", "list", nil, "settings layer not ready", "Settings layer not ready yet")
end

function getSetting(self, rest)
    if NS.Slash and NS.Slash.cli then return NS.Slash.cli:CliGet(rest) end
    refuse(self, "Set", "get", nil, "settings layer not ready", "Settings layer not ready yet")
end

function setSetting(self, rest)
    if NS.Slash and NS.Slash.cli then return NS.Slash.cli:CliSet(rest) end
    refuse(self, "Set", "set", nil, "settings layer not ready", "Settings layer not ready yet")
end

-- `/kcd profile [name]` is the library's CliProfile, like the three above. With
-- LibKa0s absent it reaches the degradation stub's CliProfile, which prints the
-- library-absent line and switches nothing.
function runProfile(self, rest)
    if NS.Slash and NS.Slash.cli then return NS.Slash.cli:CliProfile(rest) end
    refuse(self, "Set", "profile", nil, "settings layer not ready", "Settings layer not ready yet")
end

-- ---------------------------------------------------------------------------
-- /kcd reset, /kcd resetall, /kcd resetposition
-- ---------------------------------------------------------------------------
--
-- CLI parity for the panel's Defaults buttons. `/kcd reset <panel>`
-- mirrors the per-tab Defaults button; `/kcd resetall` mirrors the
-- General > "Reset all settings" popup (no confirmation in CLI — the
-- shell history IS the confirmation); `/kcd resetposition` mirrors
-- the General > "Reset position" button.

-- `/kcd reset` takes a schema PATH now, not a page. The convergence, the
-- deprecation messages for the five retired page names, and the new home of the
-- spell-database rebuild all live in settings/Slash.lua.
function runReset(self, rest)
    if NS.Slash and NS.Slash.RunReset then return NS.Slash.RunReset(rest) end
    refuse(self, "Set", "reset", nil, "settings layer not ready", "Settings layer not ready yet")
end

function runResetAll(self)
    -- Destructive while a simulation runs (KickCD#38 H5, KC-06): refuse, writing nothing.
    if NS.Sim and NS.Sim:IsActive() then
        return refuse(self, "Set", "resetall", nil, "simulation running", NS.L["End the simulation first (/kcd sim stop)."])
    end
    local H = helpers()
    if not (H and H.ResetAll) then
        return refuse(self, "Set", "resetall", nil, "settings layer not ready", "Settings layer not ready yet")
    end
    H.ResetAll()
    p(self, "all settings + spells reset to defaults")
end

function runResetPosition(self)
    local H = helpers()
    if not (H and H.ResetIconPosition) then
        return refuse(self, "Set", "resetposition", nil, "settings layer not ready", "Settings layer not ready yet")
    end
    H.ResetIconPosition()
    p(self, "icon grid positions reset")
end

-- ---------------------------------------------------------------------------
-- /kcd spells — per-class+spec spell-list editor (CLI parity for the
-- Spells panel)
-- ---------------------------------------------------------------------------
--
-- The on-disk shape is db.profile.spells[CLASS][specID] = {
--   { spellID=..., category=..., enabled=true|false }, ...
-- } in priority order. CLASS is the upper-case class file token
-- (WARRIOR, DEATHKNIGHT, …) and the spec key is Blizzard's NUMERIC
-- specialization ID — see core/Constants.lua (Const.SPEC) for the set.
--
-- At the COMMAND LINE the user still types a name, not a number: SPEC
-- accepts the English token (ELEMENTAL), the spec name in the client's
-- own language (Élémentaire), or the raw ID. Util.ResolveSpecID does the
-- conversion; output always echoes back the English token so a pasted
-- bug report reads the same in every locale (issue #8).
--
-- Every subcommand accepts an optional trailing `[CLASS SPEC]`; when
-- omitted, both default to the player's current class+spec.

local function tokenize(rest)
    local out = {}
    for w in (rest or ""):gmatch("%S+") do out[#out + 1] = w end
    return out
end

-- Normalize a user-supplied CLASS token to the casing used by
-- defaults/Spells.lua. UnitClass()'s file token is already
-- locale-independent, so this is just casing.
local function normClass(s)
    if not s or s == "" then return nil end
    return NS.Util.NormalizeClassToken(s)
end

-- Human-readable spec label for command output — English token where known
-- (see Util.SpecDisplay), never the localized name.
local function sd(spec)
    return NS.Util.SpecDisplay(spec)
end

-- Resolve [class spec] starting at args[idx]. Empty positions fall
-- back to the player's class+spec.
local function resolvePlayerClassSpec()
    local classFile
    if _G.UnitClass then
        local _, cf = _G.UnitClass("player")
        classFile = cf
    end
    return classFile, NS.Util.PlayerSpecID()
end

-- WoW Forever's [CLASS [SPEC]] (MKF-KC-13, critic C6): validated, because a list keyed by a Retail
-- token would be an orphan no character reads. The class must be a Forever class, and its one spec
-- is the list; a SPEC typed after it must name that spec. Answers (class, spec) or nil, nil and the
-- line to refuse with.
local function resolveForeverClass(args, idx)
    local pClass = resolvePlayerClassSpec()
    local class = normClass(args[idx]) or pClass
    if not class then return nil, nil, "Could not determine class" end
    if not NS.Database.IsKnownClass(class) then return nil, nil, "Unknown class " .. class end
    local spec = NS.Const.SPEC_FOREVER[class]
    local typed = args[idx + 1]
    if typed ~= nil and NS.Util.ResolveSpecID(typed, class) ~= spec then
        return nil, nil, ("Unknown spec %s for %s"):format(typed, class)
    end
    return class, spec
end

local function resolveClassSpec(args, idx)
    if NS.Util.OneSpecPerClass() then return resolveForeverClass(args, idx) end
    local class = normClass(args[idx])
    local pClass, pSpec = resolvePlayerClassSpec()
    -- Resolve the spec AGAINST the class the user gave (or their own), so a
    -- name shared by several classes ("Frost", "Holy") is unambiguous. An
    -- omitted spec falls back to the player's; a spec that was SUPPLIED but
    -- didn't resolve stays nil so the caller reports it rather than silently
    -- editing the wrong list.
    local spec
    if args[idx + 1] == nil then
        spec = pSpec
    else
        spec = NS.Util.ResolveSpecID(args[idx + 1], class or pClass)
    end
    return class or pClass, spec
end

-- These handlers READ a list through Database:GetSpellList, which never
-- creates one, and write it only through core/Database.lua's verbs (AddSpell,
-- RemoveSpell, SetSpellEnabled, SetSpellCategory, ResetSpellList,
-- ResetAllSpells). Database is the spell lists' one writer: see the Writer line
-- under docs/schema.md -> The spell-list registry (architecture-§5).

local function getSpellList(class, spec)
    if not NS.Database then return nil end
    return NS.Database:GetSpellList(class, spec)
end

-- Mutation commit: fire the closed message; the Spells panel now
-- subscribes to Ka0s_KickCD_ConfigChanged { section = "spells" } in its own
-- ensurePanel hook so a slash-driven mutation refreshes the open editor
-- without a direct cross-module call from this layer (closed-bus
-- contract — see docs/message-bus.md).
local function commitSpellsChange()
    local H = NS.Settings and NS.Settings.Helpers
    if H and H.FireConfigChanged then H.FireConfigChanged("spells") end
end

local CATEGORIES = {
    interrupt = true, stun = true, knockback = true, incapacitate = true,
    silence = true, root = true, fear = true, displace = true,
    racial = true, other = true,
}

-- Per-subcommand handlers --------------------------------------------------

-- A `/kcd spells` verb refused before it reached a Database writer. A write the
-- WRITER refuses is logged by core/Database.lua instead, once, so the Spells
-- page shares that line; the cooldown-manager refusal is core/SpellInput.lua's
-- Admissible.
local function spellsRefuse(self, sub, guard, msg, detail)
    return refuse(self, "Spells", "spells", sub, guard, msg, detail)
end

-- The spell-list resets are destructive while a simulation runs (the Sim major's host contract H5,
-- test and sim re-look 2026-12-09 TS-1), as `/kcd resetall` is: they refuse, writing nothing. The
-- check is here, in the routes, never in Database's writers, which *Reset all settings* also reaches
-- after it has stopped the session (options-ui-§15).
local function simRunning() return NS.Sim and NS.Sim:IsActive() end

local function spellsList(self, rest)
    local args = tokenize(rest)
    local class, spec, bad = resolveClassSpec(args, 1)
    if bad then return spellsRefuse(self, "list", "class/spec invalid", bad) end
    if not (class and spec) then
        return spellsRefuse(self, "list", "class/spec unresolved", NS.Util.SpellsWords("Could not determine class+spec; specify them: "
                 .. "/kcd spells list <CLASS> <SPEC>"))
    end
    local list = getSpellList(class, spec)
    if not list or #list == 0 then
        return p(self, ("no spells tracked for %s/%s")
                  :format(class, sd(spec)))
    end
    -- A report (debug-logging-§15): the list goes to the debug console with one chat pointer. The
    -- refusal and the empty answer above are chat lines and write no report.
    local Compat = self.Compat or {}
    report(self, "Spells", "spells list", function(out)
        out(("spells for %s/%s"):format(class, sd(spec)))
        for i, e in ipairs(list) do
            -- An item row (KickCD#5) lists under its key, named by the item.
            local key = NS.Items.EntryKey(e)
            local itemID = NS.Items.IDOf(key)
            local name = itemID and (NS.Items.Name(itemID) or "?")
                         or (Compat.GetSpellInfo and Compat.GetSpellInfo(e.spellID))
                         or "?"
            local flag = e.enabled == false and " (disabled)" or ""
            out(("  %2d. #%-7s %s [%s]%s"):format(
                i, tostring(key), name, e.category or "other", flag))
        end
    end)
end

-- The spell and its [CLASS SPEC] go through core/SpellInput.lua, the resolver
-- the Spells page's add box uses too: a multi-word name ("Wind Shear") is one
-- name, a trailing CLASS / SPEC is validated rather than trusted, and the
-- Blizzard Cooldown Manager gate applies on the player's live pair exactly as it
-- does on the page (KICKCD-R-05, KICKCD-R-18).
local function spellsAdd(self, rest)
    local SI = NS.SpellInput
    local id, name, class, spec = SI.ParseTail(tokenize(rest))
    if not id then return spellsRefuse(self, "add", name, name) end
    local ok, why = SI.Admissible(id, class, spec)
    if not ok then return p(self, why) end
    if not self.Database then return spellsRefuse(self, "add", "db not ready", "db not ready") end
    local result = self.Database:AddSpell(class, spec, id)
    if not result then return p(self, "db not ready") end
    commitSpellsChange()
    if result == "enabled" then
        return p(self, ("%s (#%s) already in %s/%s, re-enabled")
                  :format(name or "?", tostring(id), class, sd(spec)))
    end
    p(self, ("added %s (#%s) to %s/%s")
        :format(name or "?", tostring(id), class, sd(spec)))
end

-- The row a remove / enable / disable / category names: a spell id, or an item's `item:<id>` key
-- (KickCD#5).
local function entryKeyOf(token)
    return tonumber(token) or (NS.Items.IDOf(token) and token) or nil
end

local function spellsRemove(self, rest)
    local args = tokenize(rest)
    local id = entryKeyOf(args[1])
    if not id then
        return spellsRefuse(self, "remove", "no spell id", NS.Util.SpellsWords("Usage: /kcd spells remove <id> [CLASS SPEC]"))
    end
    local class, spec, bad = resolveClassSpec(args, 2)
    if bad then return spellsRefuse(self, "remove", "class/spec invalid", bad) end
    local list = getSpellList(class, spec)
    if not list then
        return spellsRefuse(self, "remove", "no spell list", ("No spell list for %s/%s"):format(
                  tostring(class), sd(spec)))
    end
    if not self.Database:RemoveSpell(class, spec, id) then
        return p(self, ("Spell #%s not in %s/%s"):format(tostring(id), class, sd(spec)))
    end
    commitSpellsChange()
    p(self, ("removed #%s from %s/%s"):format(tostring(id), class, sd(spec)))
end

local function spellsSetEnabled(self, rest, enabled)
    local args = tokenize(rest)
    local id = entryKeyOf(args[1])
    if not id then
        return spellsRefuse(self, enabled and "enable" or "disable", "no spell id",
                  NS.Util.SpellsWords(("Usage: /kcd spells %s <id> [CLASS SPEC]"):format(enabled and "enable" or "disable")))
    end
    local class, spec, bad = resolveClassSpec(args, 2)
    if bad then return spellsRefuse(self, enabled and "enable" or "disable", "class/spec invalid", bad) end
    local list = getSpellList(class, spec)
    if not list then
        return spellsRefuse(self, enabled and "enable" or "disable", "no spell list",
                  ("No spell list for %s/%s"):format(tostring(class), sd(spec)))
    end
    if not self.Database:SetSpellEnabled(class, spec, id, enabled) then
        return p(self, ("Spell #%s not in %s/%s"):format(tostring(id), class, sd(spec)))
    end
    commitSpellsChange()
    p(self, ("#%s %s in %s/%s"):format(
        tostring(id), enabled and "enabled" or "disabled", class, sd(spec)))
end

local function spellsSetCategory(self, rest)
    local args = tokenize(rest)
    local id = entryKeyOf(args[1])
    local cat = args[2] and args[2]:lower() or nil
    if not (id and cat) then
        return spellsRefuse(self, "category", "no spell id or category",
                  NS.Util.SpellsWords("Usage: /kcd spells category <id> <cat> [CLASS SPEC]"))
    end
    if not CATEGORIES[cat] then
        local names = {}
        for k in pairs(CATEGORIES) do names[#names + 1] = k end
        table.sort(names)
        return spellsRefuse(self, "category", "unknown category",
                  "Unknown category. Allowed: " .. table.concat(names, ", "), cat)
    end
    local class, spec, bad = resolveClassSpec(args, 3)
    if bad then return spellsRefuse(self, "category", "class/spec invalid", bad) end
    local list = getSpellList(class, spec)
    if not list then
        return spellsRefuse(self, "category", "no spell list", ("No spell list for %s/%s"):format(
                  tostring(class), sd(spec)))
    end
    if not self.Database:SetSpellCategory(class, spec, id, cat) then
        return p(self, ("Spell #%s not in %s/%s"):format(tostring(id), class, sd(spec)))
    end
    commitSpellsChange()
    p(self, ("#%s category = %s in %s/%s"):format(
        tostring(id), cat, class, sd(spec)))
end

-- Per-spec reset: rebuild this single (class, spec) list through
-- Database:ResetSpellList, the same verb the Spells panel's Defaults popup
-- (KICKCD_RESET_SPELLS) calls. Narrower than `/kcd spells resetall`
-- (Database:ResetAllSpells, which wipes every class+spec); both re-append the
-- player's racial on their own class.
local function spellsReset(self, rest)
    local args = tokenize(rest)
    local class, spec, bad = resolveClassSpec(args, 1)
    if bad then return spellsRefuse(self, "reset", "class/spec invalid", bad) end
    if not (class and spec) then
        return spellsRefuse(self, "reset", "class/spec unresolved", NS.Util.SpellsWords("Could not determine class+spec"))
    end
    if not self.Database then return spellsRefuse(self, "reset", "db not ready", "db not ready") end
    if simRunning() then
        return spellsRefuse(self, "reset", "simulation running", NS.L["End the simulation first (/kcd sim stop)."])
    end
    if not self.Database:ResetSpellList(class, spec) then
        return p(self, "db not ready")
    end
    commitSpellsChange()
    p(self, ("reset %s/%s to defaults"):format(class, sd(spec)))
end

local SPELLS_COMMANDS = {
    {"list",     NS.L["List spells to the debug console — `... list [CLASS SPEC]`"],
        function(self, rest) spellsList(self, rest) end},
    {"add",      NS.L["Add a spell or an item — `... add <id|name|item:id> [CLASS SPEC]`"],
        function(self, rest) spellsAdd(self, rest) end},
    {"remove",   NS.L["Remove a spell or an item — `... remove <id|item:id> [CLASS SPEC]`"],
        function(self, rest) spellsRemove(self, rest) end},
    {"enable",   NS.L["Enable a spell — `... enable <id> [CLASS SPEC]`"],
        function(self, rest) spellsSetEnabled(self, rest, true) end},
    {"disable",  NS.L["Disable a spell — `... disable <id> [CLASS SPEC]`"],
        function(self, rest) spellsSetEnabled(self, rest, false) end},
    {"category", NS.L["Set category — `... category <id> <cat> [CLASS SPEC]`"],
        function(self, rest) spellsSetCategory(self, rest) end},
    {"reset",    NS.L["Reset one spec to defaults — `... reset [CLASS SPEC]`"],
        function(self, rest) spellsReset(self, rest) end},
    -- The new home of `/kcd reset spells`. That verb was the odd one out in the
    -- old page-shaped reset: it never reset a settings page, it rebuilt EVERY
    -- spec's spell list. `reset` now takes a schema path, so the capability
    -- moved here, beside the single-spec `reset` above where it belongs.
    {"resetall", NS.L["Rebuild EVERY spec's list from the defaults — `... resetall`"],
        function(self)
            if not (self.Database and self.Database.ResetAllSpells) then
                return spellsRefuse(self, "resetall", "db not ready", "Database not ready")
            end
            if simRunning() then
                return spellsRefuse(self, "resetall", "simulation running", NS.L["End the simulation first (/kcd sim stop)."])
            end
            self.Database:ResetAllSpells()
            p(self, "spells reset to defaults")
        end},
}

function runSpells(self, rest)
    local sub, rem = NS.Slash.SplitVerb(rest)
    if sub == "" then
        p(self, "spells subcommands")
        -- Each row in the running client's words (MKF-KC-13): `[CLASS]` on WoW Forever.
        for _, row in ipairs(NS.Slash.CommandRows("/kcd spells", SPELLS_COMMANDS, "  ")) do
            p(self, NS.Util.SpellsWords(row))
        end
        local cls, spc = resolvePlayerClassSpec()
        if cls and spc and NS.Util.OneSpecPerClass() then
            p(self, ("  (default class when omitted: %s)"):format(cls))
        elseif cls and spc then
            p(self, ("  (default class/spec when omitted: %s/%s)"):format(cls, sd(spc)))
        end
        return
    end
    local entry = NS.Slash.FindCommand(SPELLS_COMMANDS, sub)
    if entry then return entry[3](self, rem) end
    spellsRefuse(self, sub, "unknown subcommand", "unknown spells subcommand '" .. sub .. "'")
    runSpells(self, "")
end

-- ---------------------------------------------------------------------------
-- Settings entry point
-- ---------------------------------------------------------------------------

-- Settings panel registration touches protected frames; opening it in combat
-- would taint the dropdown / category tree. Read the state both ways so every
-- entry point (slash, a /run script, a future internal caller) shares one check.
local function inCombat(self)
    return (self.State and self.State.inCombat)
        or (_G.InCombatLockdown and _G.InCombatLockdown())
end

-- Gray "notice" styling: the body is de-emphasized (this is expected, not an
-- error) while Util.print keeps the [KCD] tag full-color. This is the reason
-- the combat gate stays HERE rather than being left to the library's own
-- refusal: the library prints its shared English string, and this addon's
-- refusal is a localized line (locales/enUS.lua's "Cannot open settings during
-- combat.").
local function combatNotice(self)
    local msg = (self.L and self.L["Cannot open settings during combat."])
        or "cannot open settings during combat — Blizzard's category-switch is protected"
    return (NS.GRAY or "") .. msg .. "|r"
end

--- Open the Blizzard Settings panel to KickCD's parent page.
--
-- This function used to BE the open path: it read KickCD.Settings.main off the
-- private registry in settings/Panel.lua, called Settings.OpenToCategory itself
-- and force-expanded the category tree through SettingsPanel's private API — a
-- line-for-line second copy of LibKa0s-Options-1.0's O.OpenOptionsPanel, which
-- the addon also shipped and never called (KCD-A-09). It also carried a
-- three-attempt, 0.5s-apart retry, for the race between `/kcd config` and the
-- PLAYER_LOGIN-deferred private RegisterPanel.
--
-- Both are gone with the registry (options-ui-§5). Registration is no longer
-- deferred behind its own frame: OnEnable calls NS.CreateOptionsPanel()
-- synchronously in the same PLAYER_LOGIN turn, before any slash input can
-- arrive, so there is nothing left to race and nothing to retry into. The open
-- itself, the ID lookup and the tree expansion are the library's.
--
-- @param input slash-command tail (ignored)
function NS:OpenSettings()
    -- Each refusal names its guard in the log as well as in chat
    -- (debug-logging-§8, diagnosis): the pasted log is what a report carries.
    if inCombat(self) then
        if NS.State and NS.State.debug then NS.Debug("Open", "settings panel refused: in combat") end
        p(self, combatNotice(self))
        return
    end
    if not NS.OpenOptionsPanel then
        -- settings/OptionsSetup.lua never loaded at all. Say so rather than
        -- failing silently; the stub in that file covers "LibKa0s missing".
        if NS.State and NS.State.debug then
            NS.Debug("Open", "settings panel refused: the options layer did not load")
        end
        return p(self, "Settings not yet registered")
    end
    if NS.State and NS.State.debug then NS.Debug("Open", "settings panel") end
    NS.OpenOptionsPanel()
end

--- Open the Units page on `unit`'s `entry` ("icons", "castbar" or "label"): what a drag strip's
--- settings mark opens (AF-STRIP-KC), so the gear on Focus's cast bar lands on Focus's Cast bar
--- entry, not on the parent page. The band and the rail move through the page's own seams
--- (Helpers.SetViewedUnit, Helpers.SelectSection, which marks a hidden page owed a render), then
--- the library opens the `grid` page. Every refusal is OpenSettings', reached by falling through to
--- it: combat (checked FIRST, so nothing moves), and a settings layer that never loaded.
function NS:OpenUnitSettings(unit, entry)
    local H = self.Settings and self.Settings.Helpers
    if inCombat(self) or not (H and H.SetViewedUnit and H.SelectSection and H.OpenOptionsPanel) then
        return self:OpenSettings()
    end
    if unit then H.SetViewedUnit(unit) end
    if entry then H.SelectSection(entry) end
    if NS.State and NS.State.debug then
        NS.Debug("Open", "settings panel: %s %s", tostring(unit), tostring(entry))
    end
    H.OpenOptionsPanel("grid")
end
