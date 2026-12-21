local addonName, NS = ...

-- core/DebugLogSetup.lua — wires the addon into LibKa0s-DebugLog-1.0.
--
-- The console window, the copy window, the two formatters, the line buffer,
-- the scrollbar sync, the line counter and the enable seam live in
-- libs/LibKa0s/DebugLog.lua, and the diagnostics report's plumbing (markers,
-- identity header, per-section pcall, cap) in DebugLogDiagnostics.lua beside it;
-- both are shared across every Ka0s addon. This file supplies only the part that
-- is ours: the frame-name prefix, the title, the monospace font, where the debug
-- flag actually lives, what the [Init] session summary says, and where the
-- report's sections come from (modules/Diagnostics.lua).
--
-- It replaces modules/DebugLog.lua (518 lines), which is deleted. That file was
-- the cleanest win in the repo: BOTH its formatters were already byte-identical
-- to the library's, down to the muted timestamp color, the tan tag and the
-- escaped `||` separator, and its window was the same 700x344 DIALOG-strata
-- frame. Seven such consoles existed across the collection; the color codes
-- agreed and the scrollbar behavior did not.
--
-- (The hex codes themselves are deliberately not quoted anywhere in this file —
-- tests/test_debuglogsetup.lua greps for them to prove the degradation stub
-- carries no copy of the format, and a comment would satisfy that grep.)
--
-- TOC POSITION. It sits in core/ rather than modules/ and after
-- core/CoreSetup.lua, which pins three things:
--   * core/Constants.lua has run, so NS.Const.FONT_MONO resolves;
--   * core/State.lua has run, so NS.State.debug — the flag — exists;
--   * core/CoreSetup.lua has run, so NS.Util.print and NS.SafeToString exist.
-- Everything that calls NS.Debug loads after it. Moving the console out of
-- modules/ costs nothing here because nothing in modules/ was borrowing its
-- skin or its close button — the sibling addons where that inversion bites do
-- not apply.

-- THE FONT REGISTRATION MOVED, it did not go away. It used to sit here, above the
-- library guard, on the argument that exposing the face to other addons is not the
-- console's to skip just because the console is missing (debug-logging-§2). That
-- argument still holds and the registration is still unconditional on DebugLog —
-- it just is not this file's job any more. The face ships in the LibKa0s payload,
-- so core/MediaSetup.lua registers it, guarded on the library that owns the bytes.
-- This file only READS the resolved path, below, out of NS.Const.FONT_MONO.

local lib = LibStub and LibStub("LibKa0s-DebugLog-1.0", true)

--- Run `fn(...)` bracketed by the console's open timer (DebugLogTiming 1, LibKa0s#149;
--- performance-§13): one [TIMING] line in `/kcd debug` per call while logging is on, checked
--- against the owner's budget for `kind` ("open" 50 ms, "transition" 16 ms), and counted for the
--- diagnostics report's timing section whether logging is on or not. NS.DebugLog is read at call
--- time, so the degraded stub below (whose timer measures nothing) serves it too. A raise in `fn`
--- writes no line and propagates.
function NS.TimeOpen(label, kind, fn, ...)
    local D = NS.DebugLog
    local t = D and D.OpenTimer and D:OpenTimer(label, kind)
    fn(...)
    if t then t:Done() end
end

if not lib then
    -- A missing vendored lib must degrade, not error at load. The stub covers
    -- EVERY member the addon calls — core/KickCD.lua's `/kcd debug` verbs,
    -- settings/General.lua's console checkbox, and the buffer introspection the
    -- suites drive — because a stub that omits one is not a fallback, it is a
    -- crash moved to a rarer code path.
    --
    -- The flag itself still works: NS.State.debug is ours, and a user who types
    -- `/kcd debug on` must not be told nothing happened. What is lost is the
    -- WINDOW, and the stub says so once, honestly.
    --
    -- WHAT IS NOT HERE, AND WHY. debug-logging-§3 forbids reproducing the line
    -- format OR its color codes in a fallback, and the format is the half that
    -- matters: a log pasted from any Ka0s addon parses the same way by eye
    -- BECAUSE one library renders it. A stub that re-spells the library's
    -- timestamp / separator / bracketed-tag line has forked that guarantee
    -- whether or not it also copied the hexes — and this file used to do
    -- exactly that while its own comment claimed the opposite, arguing only
    -- about color. The shape is deliberately not quoted here either: a grep for
    -- a hand-copied format must not find one in the very file that swore off it.
    --
    -- So the stub renders NO line. It has no console to render one into, and
    -- inventing a shape here would be a second format to keep in step with the
    -- library's. FormatPlain / FormatColored answer the member (surface parity
    -- is what debug-logging-§7 asks for) and hand back the message unchanged.
    -- The state words in the ack below are likewise uncolored: the ON/OFF hexes
    -- are the library's string, not this file's to copy.
    -- The cause half is core/CoreSetup.lua's shared clause (NS.LIBKA0S_MISSING);
    -- only the consequence is this seam's. Do not re-spell the cause here.
    local missing = NS.LIBKA0S_MISSING .. ", so the debug console window is unavailable."
    local announced = false
    local function sayOnce()
        if announced then return end
        announced = true
        if NS.Util and NS.Util.print then NS.Util.print(missing) end
    end

    local D
    D = {
        buffer = {},
        Add             = function() end,
        Debug           = function() end,
        -- The change gates and the at-enable queue (DebugLogGates, LibKa0s
        -- v1.65.0). No console, so nothing is written and each answers false,
        -- as the live members do when they write nothing.
        DebugOnce       = function() return false end,
        DebugChanged    = function() return false end,
        DebugForget     = function() end,
        DebugAtEnable   = function() return false end,
        Clear           = function() end,
        Show            = function() sayOnce() end,
        Hide            = function() end,
        Toggle          = function() sayOnce() end,
        IsShown         = function() return false end,
        IsEnabled       = function() return NS.State and NS.State.debug or false end,
        RefreshHeader   = function() end,
        ShowCopy        = function() sayOnce() end,
        UpdateScrollBar = function() end,
        UpdateStatus    = function() end,
        BufferSize      = function() return 0 end,
        LastLine        = function() return nil end,
        FindLine        = function() return nil end,
        MakeCloseButton = function() return nil end,
        -- The diagnostics report (DebugLog 14.1, debug-logging-§14). With no
        -- console there is nowhere to write it, so the stub says so in the
        -- collection's library-absent line, writes nothing and answers 0.
        RunDiagnostics  = function()
            if NS.Util and NS.Util.print and NS.L then
                NS.Util.print(NS.L["%s is unavailable: the LibKa0s library did not load."]
                    :format("/kcd diagnostics"))
            end
            return 0
        end,
        BuildDiagnostics = function()
            return { lines = {}, dropped = 0, capped = false, capsHit = false }
        end,
        -- The report seam and its serializer (DebugLog 23, DebugLogDiagnostics 11,
        -- LibKa0s#79). With no console the report streams to chat with no pointer
        -- line, the library-absent arm of the 2026-11-08 ruling, and answers the
        -- line count; a serialize answers one line. Shape from the DebugLog
        -- version-23.11.1.5 API document's "What a host owes at its re-vendor".
        Report          = function(_, _, _, fn)
            local n = 0
            if type(fn) == "function" then
                fn(function(line)
                    n = n + 1
                    if NS.Util and NS.Util.print then NS.Util.print(NS.SafeToString(line)) end
                end)
            end
            return n
        end,
        -- The stepped fill's cancel (DebugLog 26, DebugLogDiagnostics 18, LibKa0s v1.137.0): no
        -- console, no fill to drop, so it answers 0 as the library's own console stub contract says.
        CancelReport    = function() return 0 end,
        -- The open timer (DebugLogTiming 1, LibKa0s v1.137.0; performance-§13). With no console there
        -- is nowhere to log a timing: the timer marks nothing and its Done answers nil (no clock),
        -- the watcher arms nothing, and the timing section adds no line.
        OpenTimer       = function()
            return { Mark = function() end, Done = function() return nil end }
        end,
        TimingNote      = function() end,
        Timings         = function() return {} end,
        TimingSection   = function(out) return out end,
        WatchLongFrames = function() end,
        Serialize       = function(_, v)
            return { NS.SafeToString(type(v) == "table" and "<table>" or v) }
        end,
        -- The library's routing of the `debug` words: `diagnostics`, `on` and
        -- `off` answer true, anything else false so the caller keeps its own
        -- fallback.
        DebugVerb       = function(_, rest)
            local word = (type(rest) == "string" and rest or ""):match("^%s*(%S*)"):lower()
            if word == "diagnostics" then D:RunDiagnostics(); return true end
            if word == "on" or word == "off" then D:SetEnabled(word == "on"); return true end
            return false
        end,
        -- The message, verbatim. NOT the library's line — see the note above.
        -- Nothing in this addon calls these; they exist so the stub's surface
        -- matches the live instance's, which is what the parity case asserts.
        FormatPlain     = function(_ts, _tag, msg) return tostring(msg) end,
        SetEnabled      = function(_, on)
            on = not not on
            if NS.State then NS.State.debug = on end
            if NS.Util and NS.Util.print then
                -- Uncolored on purpose: the green/red state hexes are the
                -- library's, and copying them is the same defect as copying
                -- the line format. The ACK itself is required (debug-logging-§7).
                NS.Util.print("debug logging " .. (on and "ON" or "OFF"))
            end
            if on then sayOnce() end
        end,
        ConsoleCheckbox = function()
            return {
                label   = "Debug console",
                tooltip = missing,
                get     = function() return false end,
                set     = function() sayOnce() end,
            }
        end,
    }
    D.FormatColored = D.FormatPlain
    NS.DebugLog = D
    NS.Debug = D.Debug
    return
end

--- The [Init] line's rejected-events clause: empty when nothing was refused, so
--- the common case stays byte-identical to the line before the clause existed.
local function rejectedClause()
    local n = NS.State and NS.State.rejectedEvents and #NS.State.rejectedEvents or 0
    if n == 0 then return "" end
    return (", %d rejected event(s)"):format(n)
end

NS.DebugLog = lib:New({
    -- Seeds KickCDDebugWindow / KickCDDebugCopyWindow / KickCDDebugCopyScroll —
    -- the three globals modules/DebugLog.lua spelled out by hand, reproduced
    -- exactly, so a saved frame position and ESC-to-close behave as before.
    name  = addonName,
    -- THE FOLDER NAME, which is a different question from the one above even though
    -- this addon answers both with the same string. `name` seeds those frame globals;
    -- `addonName` is what the library builds a texture path from, so the title bar's
    -- own copy, clear and close controls draw this collection's art instead of two
    -- words and a multiplication sign. A vendored library cannot work that out for
    -- itself — there is no one path to it — and a host where the two strings diverge
    -- would hand it a path into nowhere, which draws nothing and raises nothing.
    -- Passed explicitly for that reason rather than left to the library to infer.
    addonName = addonName,
    -- The library appends its own " — Debug", giving "KickCD — Debug". A window title
    -- bar reads the addon's name without the brand word (WT-KC, the owner's ruling of
    -- 2026-12-18); the brand stays on `brandName` below, the diagnostics markers.
    title = "KickCD",
    -- The brand the diagnostics report's two markers carry (debug-logging-§14).
    -- Spelled out rather than left to fall back on `title`, so a later change
    -- to the window's title cannot move the markers a pasted report is found by.
    brandName = "Ka0s KickCD",
    -- The report's sections (`/kcd diagnostics`), from modules/Diagnostics.lua.
    -- Called by the library each time a report runs, never at New: that module
    -- loads after this file, and resolving it here would capture a nil.
    diagnostics = function()
        return NS.Diagnostics and NS.Diagnostics.Sections and NS.Diagnostics.Sections() or {}
    end,
    font  = NS.Const and NS.Const.FONT_MONO,
    slash = "/kcd",
    -- fontSize omitted: 10 is the library's default and was this addon's value.

    -- The flag stays ours. NS.State.debug is session-only (never in
    -- SavedVariables) and is read by the settings panel and by `/kcd debug`, so
    -- a second copy inside the library would be a second truth.
    isEnabled  = function() return NS.State and NS.State.debug or false end,
    setEnabled = function(on) if NS.State then NS.State.debug = on end end,

    -- Both resolved at CALL time rather than captured. core/CoreSetup.lua has
    -- already run, so a captured reference would in fact be correct here — but
    -- the forwarder costs nothing and is what keeps this file's correctness from
    -- depending on a TOC line staying where it is (anti-patterns #36).
    print        = function(line) NS.Util.print(line) end,
    safeToString = function(v) return NS.SafeToString(v) end,

    -- The [Init] line the console brackets a session with. The library owns WHEN
    -- it is emitted — on enable, because the flag is off at login and a
    -- load-time summary would always be gated off — and only we can know what it
    -- says. Byte-identical to what modules/DebugLog.lua composed when this
    -- client refused no event name; a session that did lose one says how many
    -- (events-frames-taint-§1), and `/kcd debug events` names them.
    initSummary = function()
        local ver     = NS.VERSION or "?"
        local schema  = NS.db and NS.db.global and NS.db.global.schemaVersion or "?"
        local profile = NS.db and NS.db.GetCurrentProfile and NS.db:GetCurrentProfile() or "?"
        return ("KickCD v%s, schema v%s, profile '%s'"):format(
            NS.SafeToString(ver), NS.SafeToString(schema), NS.SafeToString(profile))
            .. rejectedClause()
    end,

    -- The General page's "Debug console" checkbox mirrors the window's
    -- visibility, so a console closed with ESC or opened from `/kcd debug` has
    -- to move the checkbox on a settings panel that is already open.
    onVisibilityChanged = function()
        local H = NS.Settings and NS.Settings.Helpers
        if H and H.RefreshAllPanels then H.RefreshAllPanels() end
    end,
})

-- The addon-wide gated sink (debug-logging-§4), published under the name every
-- existing call site already uses. Bound BARE rather than wrapped: it is a plain
-- function precisely so `NS.Debug("Cast", "unit=%s", unit)` keeps working with
-- no self and no allocation when the flag is off.
NS.Debug = NS.DebugLog.Debug

-- The long-frame watch (DebugLogTiming 1, performance-§13): while logging is on, a frame past
-- LONG_FRAME_MS (100) writes one line naming the last timed work. The library sets its OnUpdate
-- only while the flag is on, so this costs nothing per frame with logging off.
NS.DebugLog:WatchLongFrames(true)

-- The optional libraries a feature degrades without, and what degrades: the
-- icon glows (LibCustomGlow-1.0) and the fonts and textures (LibSharedMedia-3.0).
-- The minimap button's two (LibDataBroker-1.1, LibDBIcon-1.0) are not here: the
-- launcher writes its own state lines, through the same queue
-- (core/LauncherSetup.lua's `debugAtEnable`).
local OPTIONAL_LIBS = {
    { "LibCustomGlow-1.0",  "no icon glows" },
    { "LibSharedMedia-3.0", "stock fonts and textures only" },
}

-- debug-logging-§8, diagnosis: a dependency found or missing, once, at enable.
-- The flag is session-only and off at load, so each line goes to the console's
-- at-enable queue (D.DebugAtEnable, LibKa0s v1.65.0), which holds it and writes
-- it after the `[Init]` summary the first time logging is turned on. It used to
-- be a `, missing <names>` clause on that summary, the one line that did land.
-- Every library above sits in the TOC's libs block, so all are resolved here.
for _, entry in ipairs(OPTIONAL_LIBS) do
    if not (LibStub and LibStub(entry[1], true)) then
        NS.DebugLog.DebugAtEnable("Init", "%s absent; %s", entry[1], entry[2])
    end
end
