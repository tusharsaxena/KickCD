local addonName, NS = ...
NS.Util = NS.Util or {}
local Util = NS.Util

-- core/CoreSetup.lua — wires the addon into LibKa0s-Core-1.0.
--
-- The secret-safe stringifier and the prefixed chat printer are identical in
-- every Ka0s addon and wrong in slightly different ways in several of them, so
-- they now live in libs/LibKa0s/Core.lua. What stays here is only the part that
-- is ours: which tag the lines carry, and what happens when the library is not
-- installed.
--
-- WHAT THIS REPLACED, and why it was worth replacing. core/Util.lua's printer
-- ran `tostring(v)` over its arguments and handed the result to `table.concat`
-- with NO secret guard at all. A 12.0 combat-protected value survives tostring
-- AND the `..` operator and raises only inside table.concat, so any Unit*-derived
-- value reaching a chat line raised on its way out — and when that happened on a
-- repeating ticker it killed the ticker, freezing the display until /reload.
-- Three correct guards already existed elsewhere in this addon (core/Compat.lua,
-- the retired modules/DebugLog.lua, since replaced by core/DebugLogSetup.lua,
-- and modules/Cooldowns.lua); the shared printer was the one
-- place that had none.
--
-- TOC POSITION. Two constraints bind, and only two:
--   * after core/Constants.lua, which defines NS.PREFIX. Belt and braces: the
--     prefix is passed as the FUNCTION form anyway, so it is re-read on every
--     call and a later change to NS.PREFIX is never frozen out.
--   * after core/Util.lua, whose `NS.Util = Util` assignment would otherwise
--     replace the table this file publishes into. (`NS.Util or {}` above makes
--     the reverse order survivable, but the TOC states the real order.)
-- Nothing downstream constrains it: unlike the other addons in the collection,
-- NO file in KickCD takes the printer as a load-time upvalue. Every one of the
-- ~20 call sites resolves it at call time as `NS.Util and NS.Util.print`, so the
-- swap cannot silently no-op.
--
-- PUBLISHED AS NS.Util.print, NEVER NS.Print. core/KickCD.lua embeds
-- AceConsole-3.0 into NS via AceAddon:NewAddon, which stamps AceConsole's own
-- `:Print` onto the namespace. Publishing the printer at NS.Print would put it
-- directly in that mixin's path (anti-patterns #36): every call would render
-- `|cff33ff99<msg>|r:` — green, trailing colon, no cyan tag — with no error and
-- nothing to say so. Keeping the key at NS.Util.print sidesteps the collision
-- entirely, which is why this addon has no reclaim line and does not need one.

-- The ONE cause clause, shared by every seam that has to explain the same
-- absence: this file, core/DebugLogSetup.lua, core/PerfSetup.lua,
-- core/LauncherSetup.lua, settings/SchemaSetup.lua and
-- settings/OptionsSetup.lua. Each appends its own "so <what> is unavailable"
-- (or, here, "running on reduced built-in fallbacks") and its own terminal
-- punctuation, so a degraded install says the same thing about WHY in every
-- seam and a different thing about WHAT each time. settings/Slash.lua is not a
-- reader: its stub prints slash-commands-§1's own library-absent line.
-- tests/test_coresetup.lua counts the six readers.
--
-- Converging on this wording — rather than KickCD's five separate sentences —
-- is the user's decision (adoption 2026-08-01, item 8), taken so a player with a
-- broken install reads the same sentence whichever Ka0s addon they have.
-- AbsorbTracker established the shape in its PLAN-04; ConsumableMaster follows
-- it. Keep the phrasing byte-identical across the collection apart from the
-- addon name.
--
-- Set OUTSIDE the branch below because the seams that read it are reached on
-- both paths — a half-vendored libs/LibKa0s can have Core.lua present and
-- DebugLog.lua missing — and set HERE because core/CoreSetup.lua loads ahead of
-- every seam that reads it: core/DebugLogSetup.lua, core/PerfSetup.lua,
-- core/LauncherSetup.lua, settings/SchemaSetup.lua and settings/OptionsSetup.lua.
-- (settings/Slash.lua's stub prints the standard's own library-absent line
-- instead, slash-commands-§1.) Named rather than cited by TOC
-- line: the line numbers this comment used to carry had drifted by six and this
-- item's annotations move them again.
NS.LIBKA0S_MISSING = "The LibKa0s library is missing from this installation of KickCD " ..
    "(expected in libs/LibKa0s)"

local lib = LibStub and LibStub("LibKa0s-Core-1.0", true)

--- Register every `{ event, handler }` row of `list` on `target` through
--- NS.SafeRegisterEvent, so one name the client refuses costs only its own row
--- (events-frames-taint-§1). A refused name lands once in NS.State.rejectedEvents
--- and says so on the debug console the first time.
---
--- Defined ABOVE the branch because both arms publish it: the helper is the
--- host's, and only the three SafeRegister members under it differ. NS.Debug is
--- read at call time -- core/DebugLogSetup.lua publishes it after this file runs.
---
--- The lists are FILE-SCOPE constants at every call site, so a stand-up
--- allocates nothing (anti-patterns #43).
function NS.RegisterEventList(target, list)
    -- Record the route for NS.DeliverEvent (core/Events.lua). Resolved at call time:
    -- that file loads after this one, and this runs only at runtime.
    if NS.EventRoutes then NS.EventRoutes.RecordList(target, list) end
    local rejected = NS.State.rejectedEvents
    for i = 1, #list do
        local event, before = list[i][1], #rejected
        NS.SafeRegisterEvent(target, event, list[i][2], rejected)
        if #rejected > before then NS.Debug("Events", "rejected %s", event) end
    end
end

-- THE ICON CROP SEAM (IR-R-KickCD; LibKa0s Core 22.3.1 CoreIcon 1 and Widgets 35, the owner's R10
-- and R11 of 2026-12-21; skinning-§11, anti-pattern #140). Game icon art -- a spell or item icon by
-- fileID or an Interface\Icons\ path -- is cropped by the library's ICON_CROP (0.08) through these
-- four names and never through a constant typed here or at a call site. Defined ABOVE the branch so
-- both arms publish them (tests/test_surface_parity.lua compares the whole namespace). The library
-- is read at CALL time for Widgets, which loads after Core. With no Core, or a Core older than
-- v1.138.0, the fallback is the documented one: feature-detect and crop 0.08 (LibKa0s
-- docs/api/README.md, "Icon art: the rule").
--
--   NS.ICON_CROP          the crop, 0.08.
--   NS.CropIcon(tex, z)   SetTexCoord inset z a side (ICON_CROP by default).
--   NS.IconFloor(z)       a player's zoom floored at ICON_CROP at draw time; nothing saved moves.
--   NS.IconText(icon, n)  inline |T markup cropped exactly 8..92 of 100 (W.IconText).
local hasIconApi = lib and type(lib.ICON_CROP) == "number" and type(lib.CropIcon) == "function"
    and type(lib.IconFloor) == "function"
NS.ICON_CROP = hasIconApi and lib.ICON_CROP or 0.08

function NS.IconFloor(z)
    if hasIconApi then return lib.IconFloor(z) end
    if type(z) ~= "number" or z ~= z then return NS.ICON_CROP end
    return math.max(z, NS.ICON_CROP)
end

function NS.CropIcon(tex, z)
    if hasIconApi then return lib.CropIcon(tex, z) end
    if type(tex) ~= "table" or type(tex.SetTexCoord) ~= "function" then return false end
    z = type(z) == "number" and z or NS.ICON_CROP
    tex:SetTexCoord(z, 1 - z, z, 1 - z)
    return true
end

function NS.IconText(icon, size)
    local W = LibStub and LibStub("LibKa0s-Widgets-1.0", true)
    if W and type(W.IconText) == "function" then return W.IconText(icon, size) end
    if icon == nil then return "" end
    size = tonumber(size) or 0
    local lo = math.floor(NS.ICON_CROP * 100 + 0.5)
    return ("|T%s:%d:%d:0:0:100:100:%d:%d:%d:%d|t"):format(tostring(icon), size, size, lo, 100 - lo, lo, 100 - lo)
end

if not lib then
    -- A missing vendored lib must degrade, not error at load. Silence is not an
    -- option the way it is for a diagnostics harness: ~20 call sites across
    -- core/, modules/ and settings/ print through this seam, and a nil printer
    -- would take `/kcd` and the schema validator's error reporting with it.
    --
    -- So the fallbacks WORK — they are the pre-library implementations, kept
    -- short — and the honest "it is not installed" line is said ONCE, on the
    -- first line the addon prints, rather than stapled to every one of them.
    --
    -- The guard is reproduced here even though the stub "must not re-implement
    -- the library's rendering", because a concat probe is not rendering: it is
    -- the difference between a chat line and a Lua error on a repeating ticker.
    -- What is deliberately NOT copied is any formatter — no row shape, no
    -- key/value coloring, no console line format.
    local function probeConcat(v) return table.concat({ v }) end

    -- The secret sentinel (Core minor 9 `lib.SECRET`). This arm is the ONE
    -- place the literal may be spelled (events-frames-taint-§8): every other
    -- reader -- the stringifier below, core/Compat.lua's safeRender -- reads
    -- NS.SECRET, so a pasted log spells the condition one way on both paths.
    NS.SECRET = "<secret>"

    function NS.IsConcatSafe(v)
        return (pcall(probeConcat, v))
    end

    function NS.SafeToString(v)
        if v == nil then return "nil" end
        if type(v) == "boolean" then return tostring(v) end
        if NS.IsConcatSafe(v) then return tostring(v) end
        return NS.SECRET
    end

    -- The degraded branch owes the caller the same NAME the live half publishes,
    -- because tests/test_surface_parity.lua is right that a member which exists on
    -- one path and not the other is a nil-call waiting for a half-vendored install.
    -- nil is the honest answer: the art is inside the payload that is missing, and
    -- every caller already treats a nil close button as "do without one".
    function NS.MakeCloseButton() return nil end

    -- The class-color resolver (options-ui-§17). Rule 2 of the library's three
    -- is the whole degraded answer: an unresolvable class falls through to the
    -- STORED SWATCH, never to white and never to a substitute hue -- and with no
    -- library, no class is ever resolvable. So this is not a second
    -- implementation of the lookup, it is the one branch of it that survives.
    -- The stored alpha travels with it, exactly as rule 1 requires.
    function NS.ResolveColor(stored)
        return NS.Util.Unpack(stored)
    end

    -- The ladder (FB-KC-01), degraded: no class is ever resolvable, so rung 1 is skipped and the
    -- skin rung is whatever the (degraded) facade member answers, else the stored swatch.
    function NS.FollowColor(stored, _, _, fromSkin, skinReader, token)
        local r, g, b, a = NS.Util.Unpack(stored)
        if fromSkin == true and type(skinReader) == "function" then
            local sr, sg, sb, sa = skinReader(token)
            if type(sr) == "number" then return sr, sg, sb, type(sa) == "number" and sa or a end
        end
        return r, g, b, a
    end

    -- The pcalled event registration helper (Core version 8). ONE-RUNG bodies,
    -- as that version's Degradation note requires: the pcall and the
    -- rejected-list append, no IsEventValid front gate and no probe frame. The
    -- pcall alone is what keeps one bad name from taking its block down; the
    -- front gate is the library's, and copying it here would be a second
    -- implementation. On an AceEvent target it inherits the first-registrant
    -- blind spot the library document describes.
    local function safeRegister(method, target, event, rejected, ...)
        if pcall(method, target, event, ...) then return true end
        if type(rejected) == "table" then
            for i = 1, #rejected do if rejected[i] == event then return false end end
            rejected[#rejected + 1] = event
        end
        return false
    end
    function NS.SafeRegisterEvent(target, event, handler, rejected)
        return safeRegister(target.RegisterEvent, target, event, rejected, handler)
    end
    -- `...` is `unit1[, unit2]`, passed through exactly as given.
    function NS.SafeRegisterUnitEvent(frame, event, rejected, ...)
        return safeRegister(frame.RegisterUnitEvent, frame, event, rejected, ...)
    end
    function NS.SafeRegisterEvents(target, events, handler, rejected)
        local n = 0
        for _, event in ipairs(events) do
            if safeRegister(target.RegisterEvent, target, event, rejected, handler) then n = n + 1 end
        end
        return n
    end

    local announced = false
    function Util.print(...)
        if not DEFAULT_CHAT_FRAME then return end
        if not announced then
            announced = true
            DEFAULT_CHAT_FRAME:AddMessage(NS.SafeToString(NS.PREFIX) .. " " ..
                NS.LIBKA0S_MISSING .. "; running on reduced built-in fallbacks.")
        end
        local parts = { NS.SafeToString(NS.PREFIX) }
        for i = 1, select("#", ...) do parts[i + 1] = NS.SafeToString((select(i, ...))) end
        DEFAULT_CHAT_FRAME:AddMessage(table.concat(parts, " "))
    end
    return
end

NS.IsConcatSafe = lib.IsConcatSafe
NS.SafeToString = lib.SafeToString
-- The library's secret sentinel (Core minor 9), the same string lib.SafeToString
-- renders. core/Compat.lua's safeRender reads it at call time.
NS.SECRET       = lib.SECRET

-- The pcalled event registration helper (Core minor 8, events-frames-taint-§1),
-- handed over whole: IsEventValid front gate, probe frame, pcall, and the
-- caller-owned rejected list. NS.RegisterEventList above is the one host caller.
NS.SafeRegisterEvent     = lib.SafeRegisterEvent
NS.SafeRegisterUnitEvent = lib.SafeRegisterUnitEvent
NS.SafeRegisterEvents    = lib.SafeRegisterEvents

-- ONE RESOLVER for every "use class color" companion in the addon
-- (options-ui-§17). Handed over rather than wrapped: the library's signature IS
-- the one every call site wants -- (stored, on, unit) in, four channels out --
-- and it already owns the three rules a host would otherwise re-decide per
-- surface: the stored ALPHA always applies, an unresolvable class falls through
-- to the stored swatch, and the swatch is therefore never disabled.
--
-- `unit` is the token the SURFACE DESCRIBES, never the unit whose settings table
-- the value was read from: the cast bar and the label pass their tracked unit,
-- the icon grid passes nil because it draws the player's own cooldowns. On a
-- linked Focus that distinction is load-bearing -- the appearance table is
-- Target's, the unit being drawn is Focus, and it is the RENDERING unit whose
-- class the reader is looking at.
NS.ResolveColor = lib.ResolveColor
-- The ladder every HUD color follows (LibKa0s Core minor 20, options-ui-§17): a class color that
-- resolved, then the skin's while its companion is on, then the swatch. core/SkinSetup.lua's
-- NS.SkinHudColor is its one caller, with the preview stand-in.
NS.FollowColor = lib.FollowColor

-- WRAPPED, TO SAY WHO IS ASKING — and the only seam here that is wrapped rather
-- than handed over. LibKa0s draws this collection's own `close` mark when it is
-- told which addon FOLDER to build a texture path from, and it cannot work that
-- out for itself: the library is vendored, so there is no one path to it and a
-- copy cannot know which folder it was copied into. `addonName` is that answer,
-- and this file has it as its first vararg.
--
-- ONE WRAPPER, so every close control this addon builds gets the same mark
-- instead of each call site remembering. A passthrough that dropped the third
-- argument would be green in every suite and wrong on screen: the library falls
-- back to a multiplication sign, which is what a degraded install should get and
-- not what a working one should (anti-pattern #64).
--
-- NO CALL SITE TODAY, recorded here rather than left to be rediscovered.
-- core/PerfSetup.lua's `decorate` hook was the last one and M4-16 deleted it: the
-- perf panel's close control now comes from libs/LibKa0s/PerfPanel.lua's own else
-- arm, which calls the same library factory with the folder name that
-- descriptor's `addonName` supplies, and the debug console's controls were always
-- the library's. The wrapper STAYS, for two reasons. It is the live half of a
-- two-sided seam — the degradation branch above publishes the same name, and
-- tests/test_surface_parity.lua compares the whole namespace across the two loads,
-- so deleting one side means deleting both. And the first close control this addon
-- draws itself must come through here rather than reaching for lib.MakeCloseButton
-- and dropping the argument again, which is exactly how the perf panel wore a
-- multiplication sign through a green suite. If a dead-export sweep reaches this
-- before such a control arrives, deleting the pair is the right answer.
NS.MakeCloseButton = function(parent, onClick)
    return lib.MakeCloseButton(parent, onClick, addonName)
end

-- The prefix is handed over as a FUNCTION rather than as the value of NS.PREFIX.
-- It reads the same here, where core/Constants.lua has already run — but the
-- printer is built once at load, and the function form is what keeps a later
-- change to NS.PREFIX (a profile-driven retag, a test swapping it) from being
-- frozen out. `sep` is left at its default single space: NS.PREFIX is
-- "|cff00ffff[KCD]|r" with no trailing space of its own.
local printer = lib:New({
    prefix = function() return NS.PREFIX end,
})

Util.print = printer.Print
