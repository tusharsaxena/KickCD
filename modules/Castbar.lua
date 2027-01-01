-- modules/Castbar.lua
--
-- NOTE (KCD-19, layout-§1): this file sat in the 1000–1500 LOC "on notice" band.
-- Two peels kept it under the 1500 hard cap: debug diagnostics
-- (Castbar:DebugDump) to modules/Castbar_Debug.lua, and the config-driven
-- re-skin (Castbar:Reskin — sizing, orientation, insets, spark, fonts, text
-- anchors, per-state textures/colors/borders) to modules/Castbar_Skin.lua.
-- A third took the event and message handlers (OnCastStart ... OnGridLayout) to
-- modules/Castbar_Events.lua (#24, KC-ATS-01), and a fourth the lock / drag /
-- anchor code and the frame build (EnsureFrame) to modules/Castbar_Frame.lua
-- (#24), which took the file out of the band. What remains is the instance
-- model, the per-cast paint (RenderCast), the OnUpdate loop and the lifecycle
-- (EnableUnit ... OnDisable). The handler descriptions below still hold; the
-- code that implements them moved.
--
-- Per-unit instance manager. Owns one cast-bar frame PER TRACKED UNIT
-- (target / focus); each instance mirrors ITS unit's cast / channel. Target's
-- frame keeps the exact legacy global name KickCDCastbar; Focus is
-- KickCDCastbarFocus. In Phase 2 only the target unit enables (Focus defaults
-- disabled), so behavior is identical to the former singleton. Each bar is a
-- custom-drawn StatusBar with icon, spell name, and remaining-time text.
-- Independently movable from the icon grid; visibility is gated on the unit's
-- resolved castbar.enabled (sub-module enable) AND NS.Units.IsEnabled(unit)
-- (master enable + the unit's own enable) AND db.profile.visibility (the
-- addon-wide "General visibility" mode also honored by IconGrid; in
-- "in_combat" mode the bar additionally requires KickCD.State.inCombat = true).
-- Drag-lock follows db.profile.locked, the same global lock the icon
-- grid honors.
--
-- Listens to the UNIT_SPELLCAST_* family per-instance via one
-- Util.NewUnitCastFilter frame (fires only for the instance's unit; the handler
-- resolves instances[unit]): START/CHANNEL_START/EMPOWER_START begin a
-- cast/channel, STOP/FAILED/INTERRUPTED/CHANNEL_STOP/EMPOWER_STOP hide,
-- DELAYED/CHANNEL_UPDATE/EMPOWER_UPDATE re-evaluate,
-- INTERRUPTIBLE/_NOT_INTERRUPTIBLE re-apply per-state visuals.
-- The global unit-change events register at module level (plain RegisterEvent),
-- each refreshing only its own unit's instance if live:
--   PLAYER_TARGET_CHANGED        -> re-evaluate the target bar
--   PLAYER_FOCUS_CHANGED         -> re-evaluate the focus bar
--
--   Ka0s_KickCD_ConfigChanged  -> "castbar" reskins/relays the bar; "general"
--                             re-applies lock + anchor; other sections ignored.
--   Ka0s_KickCD_ProfileChanged -> re-anchor + reskin + re-evaluate.
--   Ka0s_KickCD_GridLayout     -> re-anchor (in PRIMARY anchor mode the primary
--                             icon button reference may have changed) and
--                             re-apply auto-size (the grid frame may have
--                             resized).
--   Ka0s_KickCD_CombatState    -> re-evaluate / Stop (drives "in_combat" mode).
--
-- This file fires no messages. The bar is a strict subscriber.
--
-- 12.0 secret-value strategy:
--   The previous Castbar implementation (removed at commit 59fb5c0) read
--   raw startTimeMS / endTimeMS out of UnitCastingInfo and did `now -
--   start` / `(end - start)` arithmetic in OnUpdate. Those positions are
--   "secret values" in tainted (addon) scope in combat for protected
--   interrupts; arithmetic / compare / format / tostring on a secret
--   number errors out (see core/Compat.lua line 28).
--
--   This rewrite never reads the secret timestamps. KickCD.Compat
--   exposes the cast's CastingDuration object via UnitCastingDuration /
--   UnitChannelDuration; the object's :GetTotalDuration /
--   :GetElapsedDuration / :GetRemainingDuration methods all return
--   PLAIN numbers in combat. The OnUpdate loop drives the bar entirely
--   off those numbers — no secret arithmetic anywhere in the module.
--   The spell `name` / `texture` may themselves be secret in combat,
--   but FontString:SetText / Texture:SetTexture accept secret args
--   without erroring (Blizzard's protection is on arithmetic, not on
--   UI render calls).

local _, NS = ...
local Castbar = NS:NewModule("Castbar", "AceEvent-3.0")
-- Perf bracket upvalue (performance-§2 / anti-patterns #43): resolved ONCE at
-- file load, never through an NS lookup on the hot path. core/PerfSetup.lua
-- loads before modules/, so this is always the real instance or its stub.
local Perf = NS.Perf
-- The fade seam (core/FadeSetup.lua, LibKa0s#98), loaded before modules/.
local Fade = NS.Fade
local L       = NS.L

-- ---------------------------------------------------------------------------
-- Per-unit instances
-- ---------------------------------------------------------------------------
--
-- Each tracked unit (target/focus) owns its own instance. Formerly these were
-- file-local singletons (`frame`, `current`, `lastGridLayout`); the instance
-- model lets a second unit coexist without any shared mutable state. Fields:
--   inst.frame          — the cast-bar Frame; created lazily in EnsureFrame.
--   inst.current        — active cast record (nil when idle). Built from
--                         Compat.GetCastingInfo / GetChannelInfo at cast start;
--                         OnInterruptibilityChanged MUTATES
--                         inst.current.notInterruptible in place to a plain Lua
--                         bool when *_INTERRUPTIBLE / *_NOT_INTERRUPTIBLE fires
--                         (the field may be secret-tainted in 12.0). See the
--                         "plain-after-flip invariant" comment near
--                         OnInterruptibilityChanged (modules/Castbar_Events.lua)
--                         and docs/midnight-quirks.md.
--   inst.lastGridLayout — cached Ka0s_KickCD_GridLayout refs for THIS unit's
--                         grid (gridFrame/primaryIcon); ApplyAnchor / Reskin
--                         prefer these over the public accessors. Fallback to
--                         IconGrid:GetGridFrame(unit) / :GetPrimaryIcon(unit)
--                         covers the first tick after enable / empty payloads.
--   inst.castFilter     — the ONE private UNIT_SPELLCAST_* filter frame
--                         (Util.NewUnitCastFilter): built on first enable,
--                         armed / disarmed thereafter, never rebuilt.
--   inst.onUpdateScript — THIS unit's OnUpdate handler, built once in
--                         EnsureFrame and installed by Start / torn down by
--                         Stop. It has to be per-instance rather than one
--                         file-scope function because onUpdate takes the
--                         instance while a WoW OnUpdate handler is called with
--                         the frame; the closure IS that binding. One per unit
--                         for the session, against one per cast start before
--                         M4-22 — see tests/perf.lua's castStart scenario.
local instances = {}   -- [unit] = instance

-- The cast filter's FIXED event set -> handler. FILE SCOPE so an enable
-- allocates nothing (anti-patterns #43). EMPOWER_* is an Evoker's empowered
-- cast: the client reports it through UnitChannelInfo (so OnChannelStart's
-- Compat.GetChannelInfo reads it, and OnCastDelayed's GetCastingInfo falls
-- through to the channel shim) but fires its own start/update/stop, not CHANNEL_*.
-- Retail's alone: the three EMPOWER_* routes join by declaration on Retail and are
-- never registered on WoW Forever, which has no Evoker (clients-§4; the Forever
-- port's critic L2, MKF-KC-15).
local CASTBAR_CAST_ROUTES = NS.Util.AddClientRoutes({
    UNIT_SPELLCAST_START             = "OnCastStart",
    UNIT_SPELLCAST_STOP              = "OnCastStop",
    UNIT_SPELLCAST_FAILED            = "OnCastStop",
    UNIT_SPELLCAST_INTERRUPTED       = "OnCastStop",
    UNIT_SPELLCAST_DELAYED           = "OnCastDelayed",
    UNIT_SPELLCAST_CHANNEL_START     = "OnChannelStart",
    UNIT_SPELLCAST_CHANNEL_STOP      = "OnCastStop",
    UNIT_SPELLCAST_CHANNEL_UPDATE    = "OnCastDelayed",
    UNIT_SPELLCAST_INTERRUPTIBLE     = "OnInterruptibilityChanged",
    UNIT_SPELLCAST_NOT_INTERRUPTIBLE = "OnInterruptibilityChanged",
}, {
    UNIT_SPELLCAST_EMPOWER_START     = "OnChannelStart",
    UNIT_SPELLCAST_EMPOWER_UPDATE    = "OnCastDelayed",
    UNIT_SPELLCAST_EMPOWER_STOP      = "OnCastStop",
}, { "retail" })

local function newInstance(unit)
    return {
        unit           = unit,
        frame          = nil,
        current        = nil,
        lastGridLayout = { gridFrame = nil, primaryIcon = nil },
        castFilter     = nil,
        enabled        = false,
        onUpdateScript = nil,
        -- The cast outcome line is change-gated on the console (D.DebugChanged,
        -- keyed per unit), not on a field here, so a Clear re-arms it.
    }
end

function Castbar:GetInstance(unit)
    unit = unit or "target"
    local inst = instances[unit]
    if not inst then inst = newInstance(unit); instances[unit] = inst end
    return inst
end

--- Read-only accessor for a unit's cast bar frame (or nil if that unit has
--- no live instance). Unlike GetInstance it never creates one — UnitLabel
--- anchors to whatever exists and hides otherwise.
function Castbar:GetCastbarFrame(unit)
    local inst = instances[unit or "target"]
    return inst and inst.frame
end

--- The unit's instance or nil, never creating one (`/kcd diagnostics`).
function Castbar:PeekInstance(unit)
    return instances[unit or "target"]
end

-- Combat state lives in KickCD.State.inCombat (core/State.lua) — a shared,
-- single-owner flag driven off PLAYER_REGEN_* in one place, fanned out via the
-- Ka0s_KickCD_CombatState message this module subscribes to. (InCombatLockdown()
-- lags the regen events by a frame, so the event-driven flag is the source of
-- truth.) This module just reads the shared one.

local LSM = LibStub and LibStub("LibSharedMedia-3.0", true)


-- ---------------------------------------------------------------------------
-- Helpers
-- ---------------------------------------------------------------------------

-- FORWARD DECLARATION. onUpdate is defined far below, beside RenderCast and
-- ApplyState where the render path reads as one story. EnsureFrame, which builds
-- the per-instance handler around it (leaving the closure in Start is the
-- allocation M4-22 removed), now lives in modules/Castbar_Frame.lua and takes it
-- off Castbar._OnUpdate at load; the declaration stays so the definition below
-- keeps its place.
local onUpdate

local function cfg(inst)
    return NS.Units.Castbar(inst.unit)
end

-- Iterate every currently-enabled instance in LIST order. Handlers that fan out
-- to "all live bars" (config / profile / combat / world changes) route through
-- here so the enable-gating lives in one place. Mirrors IconGrid's forEachEnabled.
local function forEachEnabled(fn)
    for _, u in ipairs(NS.Units.LIST) do
        local inst = instances[u]
        if inst and inst.enabled then fn(inst) end
    end
end

-- Resolve `inst`'s icon-grid parent grid frame. Prefers the ref cached from
-- this unit's most recent Ka0s_KickCD_GridLayout (CR-29); falls back to
-- IconGrid:GetGridFrame(inst.unit) for the first tick after enable / empty
-- payloads. Passing inst.unit means a focus bar resolves the focus grid.
-- GetModule(name, true) is the AceAddon optional-accessor idiom — silent on
-- missing, so a disabled IconGrid yields nil.
local function resolveGridFrame(inst)
    if inst.lastGridLayout.gridFrame then return inst.lastGridLayout.gridFrame end
    local m = NS:GetModule("IconGrid", true)
    if m and m.GetGridFrame then return m:GetGridFrame(inst.unit) end
    return nil
end

-- Resolve `inst`'s icon-grid primary (first-laid-out) icon button. Same
-- payload-preferred / accessor-fallback policy as resolveGridFrame. The cache
-- holds nil after an empty-grid announcement, and the accessor then reports
-- nil too, so ApplyAnchor falls through to the grid frame.
local function resolvePrimaryIcon(inst)
    if inst.lastGridLayout.primaryIcon then return inst.lastGridLayout.primaryIcon end
    local m = NS:GetModule("IconGrid", true)
    if m and m.GetPrimaryIcon then return m:GetPrimaryIcon(inst.unit) end
    return nil
end

-- Honors the addon-wide visibility mode (db.profile.visibility) for inst.unit:
--   * "always"      — usual behavior (bar shows during the unit's casts).
--   * "in_combat"   — additionally requires KickCD.State.inCombat = true (a cast
--                     that starts while out of combat is suppressed).
--   * "target_casting" — equivalent to "always" here (the bar already only shows
--                     during the unit's casts), so it adds no extra restriction.
--   * "target_casting_interruptible" — show during ANY hostile cast on the unit;
--                     an alpha mask (ApplyVisibilityMask, via SetAlphaFromBoolean)
--                     then hides the bar for uninterruptible casts. The two-step
--                     gate is required because 12.0 secret-taints notInterruptible
--                     — Lua can't make the boolean call but the C-side
--                     SetAlphaFromBoolean accepts the secret directly. Friendly /
--                     self casts are excluded by IsHostileUnitCasting.
-- While unlocked the visibility mode is ignored — the user is moving the bar.
local function isVisible(inst)
    -- Step 0: a STOOD-DOWN addon shows nothing, for either reason it can be
    -- down -- the player disabled it, or the perf harness suspended it. At the
    -- SOURCE rather than by hiding frames from the stand-down, because a hidden
    -- frame comes back on the next combat transition or target swap and the
    -- addon is then visibly running while it claims to be off
    -- (slash-commands-§7, performance-§6).
    if NS.IsDown and NS.IsDown() then return false end
    local profile = NS.db and NS.db.profile
    if not (NS.Units.IsEnabled(inst.unit) and cfg(inst).enabled ~= false) then return false end
    if profile and profile.locked == false then return true end
    local mode = NS.Units.VisibilityMode(inst.unit)   -- SC-8: the unit's own, else General's
    if mode == "in_combat" then
        return NS.State.inCombat
    elseif mode == "target_casting_interruptible" then
        return NS.State.IsHostileUnitCasting
           and NS.State.IsHostileUnitCasting(inst.unit)
           or false
    end
    return true
end

--- Apply the per-cast interruptibility alpha mask to the bar frame.
--- For "target_casting_interruptible" mode + active hostile cast, the
--- frame's alpha is driven by SetAlphaFromBoolean(notInterruptible, 0, 1)
--- — a C-side method that accepts the 12.0-secret notInterruptible flag
--- without needing Lua-side comparison. Other modes / no-cast / unlocked
--- (so the user can drag the bar regardless of cast state) → alpha 1.
--- Called whenever the bar shows OR the interruptibility flag flips.
---
--- `alpha` (default 1) is the alpha an interruptible cast shows at: the bar fader's alpha writer
--- (EnsureFrame, core/FadeSetup.lua) passes each fade step's, so a fade-in re-applies the mask
--- from the cast's live flag and an uninterruptible cast stays at 0 through the ramp. A fade under
--- way owns the alpha until it ends (`barFrame.kcdFader`): a write from a show or a flag flip then
--- waits for the fader's next step, which reads the flag again.
local function ApplyVisibilityMask(barFrame, unit, alpha)
    if not barFrame then return end
    if alpha == nil and Fade.Fading(barFrame.kcdFader) then return end
    -- SC-26: the bar's resting opacity (Castbar:Reskin caches it on the frame), 1 by default.
    alpha = alpha or barFrame.kcdAlpha or 1
    local profile = NS.db and NS.db.profile
    local unlocked = profile and profile.locked == false
    local mode = NS.Units.VisibilityMode(unit)        -- SC-8: the unit's own, else General's
    if not unlocked
       and mode == "target_casting_interruptible"
       and NS.State.ApplyInterruptibleAlpha
       and NS.State.ApplyInterruptibleAlpha(barFrame, unit, alpha) then
        return
    end
    barFrame:SetAlpha(alpha)
end

--- Hide the bar: a fade-out (LibKa0s#98), at once in the secret-mask mode (core/FadeSetup.lua,
--- THE SECRET MASK: the hide follows the cast's end, when no flag is left to mask by).
local function hideBar(inst)
    local frame = inst.frame
    if not frame then return end
    if Fade.Masked(inst.unit) then Fade.HideNow(inst.fader, frame) else Fade.Hide(inst.fader, frame) end
end

local function unpackColor(c, fr, fg, fb, fa)
    if not c then return fr or 1, fg or 1, fb or 1, fa or 1 end
    return NS.Util.Unpack(c)
end

-- Auto-size math: convert the icon grid's on-screen long-axis extent into
-- the cast bar's OWN coordinate space. The grid frame carries the master
-- scale (IconGrid:ApplyGeneral SetScale); the cast bar frame does not, so a
-- raw GetWidth()/GetHeight() copy (frame-local, scale-independent) overshoots
-- at any master scale != 1 — that's why "Auto-size to icon grid" only matched
-- the grid width at scale 1. Multiplying by the effective-scale ratio makes
-- the bar's on-screen extent equal the grid's at every scale. Pure/exposed
-- (Castbar.AutoSizeLong) for unit testing; the mock's frames are no-ops.
local function autoSizeLong(gridLong, gridEffScale, barEffScale, fallback)
    if not (gridLong and gridLong > 0) then return fallback end
    local gs = (gridEffScale and gridEffScale > 0) and gridEffScale or 1
    local bs = (barEffScale  and barEffScale  > 0) and barEffScale  or 1
    return math.floor(gridLong * gs / bs)
end

local function fetchStatusBarTexture(name)
    if LSM and LSM.Fetch then
        local t = LSM:Fetch("statusbar", name or "Blizzard", true)
        if t then return t end
    end
    -- Default Blizzard status-bar texture path that ships with the client.
    return "Interface\\TargetingFrame\\UI-StatusBar"
end

local function fetchBorderTexture(name)
    if LSM and LSM.Fetch then
        local t = LSM:Fetch("border", name or "Blizzard Tooltip", true)
        if t then return t end
    end
    -- Fallback: the flat edge or none for the two keys no file backs (core/MediaSetup.lua), else
    -- a Blizzard-shipped tooltip-style border texture.
    return (NS.BORDER_EDGES and NS.BORDER_EDGES[name]) or "Interface\\Tooltips\\UI-Tooltip-Border"
end

-- The first `cap` characters of a UTF-8 string, or the string itself when it
-- is no longer than that. A character starts at every byte outside
-- 0x80-0xBF (continuation bytes belong to the character before them), so a
-- cut always lands on a code-point boundary. Pure Lua because strlenutf8 is
-- absent from the headless harness; mirrors MultiMeters' utf8Truncate.
local function utf8Prefix(s, cap)
    local chars = 0
    for i = 1, #s do
        local b = s:byte(i)
        if b < 0x80 or b > 0xBF then
            chars = chars + 1
            if chars > cap then return s:sub(1, i - 1) end
        end
    end
    return s
end

-- Apply the user's spell-name truncate cap, returning a string fit
-- to hand to FontString:SetText. `0` (or nil) means "no truncation".
--
-- Length is counted in characters (UTF-8 lead bytes), matching the
-- "Maximum characters (0 = no limit)" label: a name of exactly `maxChars`
-- characters is never cut, whatever its byte length, and a cut never
-- splits a code point.
--
-- Secret-value handling: `rec.name` from Compat.GetCastingInfo can
-- be secret-tainted in combat for protected casts (per the module
-- header). `#` / byte access on a secret may error in tainted scope,
-- so this short-circuits with `Compat.IsSecret` before measuring and
-- passes the raw secret straight through to SetText (which accepts
-- secret args via its C-side argument path). Losing the truncation
-- for that one frame is preferable to throwing a Lua error, so
-- utf8Prefix is never called on a secret.
local function truncateName(name, maxChars)
    if not name then return "" end
    if not maxChars or maxChars <= 0 then return name end
    if NS.Compat.IsSecret(name) then return name end
    local cut = utf8Prefix(name, maxChars)
    if cut == name then return name end
    return cut .. "…"
end

local function fetchFont(name)
    if LSM and LSM.Fetch then
        local f = LSM:Fetch("font", name or "Ka0s Prototype", true)
        if f then return f end
    end
    -- Fall back to whatever GameFontNormal points at — guaranteed to exist.
    local fobj = _G.GameFontNormal
    if fobj and fobj.GetFont then
        local path = fobj:GetFont()
        if path then return path end
    end
    return "Fonts\\FRIZQT__.TTF"
end

-- ---------------------------------------------------------------------------
-- Lock / drag / anchor and the frame build: modules/Castbar_Frame.lua (#24)
-- ---------------------------------------------------------------------------
-- dragAllowed, the drag scripts, saveAnchor, toSetPoint, Castbar:ApplyAnchor,
-- Castbar:ApplyLock and Castbar:EnsureFrame. It reads cfg, resolvePrimaryIcon,
-- resolveGridFrame, isVisible and onUpdate off the exposure block at the end of
-- this file.

-- ---------------------------------------------------------------------------
-- Per-state config resolution
-- ---------------------------------------------------------------------------
--
-- Shared by ApplyState here and by the whole re-skin in
-- modules/Castbar_Skin.lua, which reads them off the module table
-- (Castbar.StateConfig / .INT_FALLBACK / .UNINT_FALLBACK). They stay in this
-- file because ApplyState — the hot per-cast path — is the more frequent
-- caller and this file loads first.

-- Default sub-config used when a profile is missing the per-state nested
-- block (safety net against malformed saved-vars).
local function stateConfig(c, key, fallback)
    local sc = c[key]
    if type(sc) == "table" then return sc end
    return fallback
end

-- The fallbacks ARE the shipped defaults, read straight off the one
-- declaration site (defaults/Profile.lua, savedvariables-§2). They used to be
-- a second hardcoded copy of the same two tables, and the copy had drifted:
-- it stored its colors POSITIONALLY where the defaults tree stores them keyed
-- (the v3→v4 color-shape migration's whole subject), and it disagreed about
-- the interruptible border. A fallback that disagrees with the default it
-- claims to mirror renders a malformed profile differently from a fresh one,
-- which is exactly the bug the single-declaration rule exists to prevent.
--
-- Captured at load: the TOC loads `# Defaults` before `# Modules`. Read-only
-- for every consumer (ApplyState and Castbar_Skin's Reskin both only read), so
-- sharing the tables rather than deep-copying cannot write back into defaults.
local INT_FALLBACK   = NS.CASTBAR_DEFAULT and NS.CASTBAR_DEFAULT.interruptible   or {}
local UNINT_FALLBACK = NS.CASTBAR_DEFAULT and NS.CASTBAR_DEFAULT.uninterruptible or {}


--- Per-cast paint of the bar widgets. Sets the spell icon texture, the
--- truncated spell name, seeds both stacked StatusBars' ranges + values
--- from the cast's CastingDuration object, and re-applies per-state
--- visuals via ApplyState.
---
--- This is the cast-record-driven half of the CR-17 split: Reskin owns
--- the structural / config-driven work and runs on every config flip;
--- RenderCast owns the per-cast work and runs on Castbar:Start (and on
--- OnConfigChanged when a cast is active so the new structural layout
--- shows the right texture / name for the current cast).
---
--- @param rec table  cast record (current); must carry texture, name,
---                   isChannel, duration. Methods on duration may return
---                   secret-tainted numbers in combat — pass them
---                   directly as args to Blizzard C methods, never bind
---                   to Lua locals.
function Castbar:RenderCast(inst, rec)
    local frame = inst.frame
    if not (frame and rec) then return end
    local c = cfg(inst)

    -- name / texture may themselves be secret in combat for protected
    -- casts, but Texture:SetTexture / FontString:SetText accept secret
    -- args without erroring. Pass them through.
    if c.iconSize and c.iconSize > 0 and rec.texture then
        frame.icon:SetTexture(rec.texture)
    end
    if c.showName ~= false then
        frame.nameText:SetText(truncateName(rec.name, c.nameTruncate))
    else
        frame.nameText:SetText("")
    end

    -- Seed both bars from the duration object so we don't flash a 0% bar
    -- before the first OnUpdate tick. SetMinMaxValues runs here once per
    -- cast (and again from OnCastDelayed if the duration changes mid-cast)
    -- — onUpdate's hot path no longer touches the range. Pass duration
    -- methods directly to the StatusBar C methods; never bind to locals.
    local d = rec.duration
    if d then
        frame.bar.interruptible:SetMinMaxValues(0, d:GetTotalDuration())
        frame.bar.uninterruptible:SetMinMaxValues(0, d:GetTotalDuration())
        if rec.isChannel then
            frame.bar.interruptible:SetValue(d:GetRemainingDuration())
            frame.bar.uninterruptible:SetValue(d:GetRemainingDuration())
        else
            frame.bar.interruptible:SetValue(d:GetElapsedDuration())
            frame.bar.uninterruptible:SetValue(d:GetElapsedDuration())
        end
    end

    -- Per-state alpha + name color from the (possibly secret) notInterruptible.
    self:ApplyState(inst)
end

-- ---------------------------------------------------------------------------
-- Cast tracking
-- ---------------------------------------------------------------------------
--
-- Animation strategy:
--   * `current` is the record returned by Compat.GetCastingInfo / GetChannelInfo.
--     The record carries the cast's CastingDuration object (`current.duration`)
--     whose :GetTotalDuration / :GetElapsedDuration / :GetRemainingDuration
--     methods return secret-tainted numbers in combat for protected casts —
--     same protection rule as CooldownDuration. We NEVER bind those return
--     values to a Lua local; we pass them DIRECTLY as arguments to Blizzard
--     C methods (StatusBar:SetMinMaxValues / SetValue, FontString:
--     SetFormattedText) which accept secret args without erroring. This is
--     the one and only safe pattern — see docs/castbar.md.
--
--   * Bar fills 0 → total for casts, drains total → 0 for channels. We feed
--     d:GetElapsedDuration() vs d:GetRemainingDuration() to SetValue based
--     on `current.isChannel` (a plain boolean).
--
--   * The spark sits at the right edge of the bar's status texture. Blizzard
--     resizes the inner status texture C-side as the bar value changes, and
--     the spark is anchored to that texture's RIGHT — so it follows the
--     fill edge automatically without any per-frame Lua arithmetic.
--
--   * Stop on UNIT_SPELLCAST_STOP / FAILED / INTERRUPTED / CHANNEL_STOP.
--     We can't detect cast end from OnUpdate (would need `if remaining <= 0`,
--     which is a secret comparison), so the events are the sole source of
--     truth for "cast finished".

-- Hot path. Runs every frame while a cast is active. Constraints:
--   * No table lookups for config — `current.showTime` is cached on cast
--     start (see Castbar:Start) and re-cached on Ka0s_KickCD_ConfigChanged.
--   * No SetMinMaxValues — the duration object's total only changes at
--     cast start / on UNIT_SPELLCAST_DELAYED / UNIT_SPELLCAST_CHANNEL_UPDATE.
--     Both transitions go through Castbar:Start (initial) or
--     Castbar:OnCastDelayed (mid-cast). Setting the same range every frame
--     is pure waste.
--   * d:Get*Duration() returns may be secret in combat for protected
--     casts; pass them DIRECTLY as arguments to Blizzard C methods
--     (SetValue / SetFormattedText) and never bind to a Lua local.
-- Per-frame work shrinks from ~6 method calls (2 SetMinMaxValues + 2
-- SetValue + 1 SetFormattedText + 1 cfg() table lookup) to 2-3
-- (SetValue × 2 + (conditional) SetFormattedText × 1).
function onUpdate(inst)
    local __t0 = Perf.on and debugprofilestop()
    local frame   = inst.frame
    local current = inst.current
    local d = current and current.duration
    if not d then
        frame:SetScript("OnUpdate", nil)
        -- Close the bracket on THIS exit too. This is the frame that tears the
        -- OnUpdate handler down at the end of every cast, so it is taken once
        -- per cast — leaving it unclosed under-counts `castTick.calls` by one
        -- per cast and hides the cost of the teardown frame itself.
        if __t0 then Perf.Note("castTick", debugprofilestop() - __t0) end
        return
    end

    -- Both stacked StatusBars get the same value every frame so their
    -- inner textures stay in sync — only one of them is alpha-visible
    -- at a time (curve-switched in ApplyState off current.notInterruptible).
    if current.isChannel then
        frame.bar.interruptible:SetValue(d:GetRemainingDuration())
        frame.bar.uninterruptible:SetValue(d:GetRemainingDuration())
    else
        frame.bar.interruptible:SetValue(d:GetElapsedDuration())
        frame.bar.uninterruptible:SetValue(d:GetElapsedDuration())
    end

    if current.showTime then
        -- SC-3: the format is chosen from the cached plain flag, never from the (possibly
        -- secret) durations, which go straight to the C side either way.
        if current.timeRemaining then
            frame.timeText:SetFormattedText("%.1f", d:GetRemainingDuration())
        else
            frame.timeText:SetFormattedText(
                "%.1f / %.1f", d:GetRemainingDuration(), d:GetTotalDuration())
        end
    end
    -- The spark's position is driven by Blizzard reanchoring the
    -- interruptible bar's inner status texture; nothing to do here.
    if __t0 then Perf.Note("castTick", debugprofilestop() - __t0) end
end

--- The per-state bar OPACITY, clamped to 0..1. A settings row rather than a
--- constant since options-ui-§16 made "Bar opacity" one of the four mandated
--- bar rows; it multiplies nothing, it IS the alpha the curve switches to.
local function barAlpha(sc)
    local a = tonumber(sc.barAlpha)
    if not a then return 1 end
    if a < 0 then return 0 end
    if a > 1 then return 1 end
    return a
end

--- One state's spell name color as drawn: class, then the skin's, then the state's swatch.
local function nameColor(sc, unit)
    return NS.SkinHudColor(sc.nameTextColor, sc.useClassColorNameTextColor, unit,
        sc.nameTextColorFromSkin, "HudTextColor")
end

--- Preview / no-cast: show interruptible visuals; the uninterruptible side is
--- fully alpha=0. No curve involved — there is no flag to switch on yet.
local function applyPreviewVisuals(frame, intCfg, intBorderShow, unit)
    frame.bgInterruptible:SetAlpha(1)
    frame.bgUninterruptible:SetAlpha(0)
    frame.bar.interruptible:SetAlpha(barAlpha(intCfg))
    frame.bar.uninterruptible:SetAlpha(0)
    frame.borderInterruptible:SetAlpha(intBorderShow)
    frame.borderUninterruptible:SetAlpha(0)
    frame.nameText:SetTextColor(nameColor(intCfg, unit))
end

--- Active cast. `nint` may be plain or secret. Pass it (and the per-channel
--- color values) to C_CurveUtil; pipe each result straight into a Blizzard C
--- method without binding it to a local.
---
--- `unit` is the RENDERING unit, so a linked Focus resolves its class colors on
--- FOCUS even though every table here came out of Target's config
--- (options-ui-§17).
local function applyLiveVisuals(frame, nint, intCfg, unintCfg, intBorderShow, unintBorderShow, unit)
    -- RESOLVED BEFORE THE CURVE, never inside it: NS.ResolveColor reads
    -- RAID_CLASS_COLORS and the companion flag, both of which are plain addon
    -- values, and the result is four plain numbers the curve can switch between.
    local ur, ug, ub, ua = nameColor(unintCfg, unit)
    local ir, ig, ib, ia = nameColor(intCfg, unit)

    frame.bgInterruptible:SetAlpha(
        _G.C_CurveUtil.EvaluateColorValueFromBoolean(nint, 0, 1))
    frame.bgUninterruptible:SetAlpha(
        _G.C_CurveUtil.EvaluateColorValueFromBoolean(nint, 1, 0))

    -- Bar OPACITY folds into the curve's parameters exactly as the border show
    -- toggles below do, and for the same reason: multiplying a secret curve
    -- result afterwards would raise. 0 in the other slot still disables that
    -- side outright.
    frame.bar.interruptible:SetAlpha(
        _G.C_CurveUtil.EvaluateColorValueFromBoolean(nint, 0, barAlpha(intCfg)))
    frame.bar.uninterruptible:SetAlpha(
        _G.C_CurveUtil.EvaluateColorValueFromBoolean(nint, barAlpha(unintCfg), 0))

    -- Border show toggles fold INTO the curve params, not as a separate
    -- multiplication afterwards (multiplying a secret curve result would
    -- error). 0 in the relevant slot disables that side regardless.
    frame.borderInterruptible:SetAlpha(
        _G.C_CurveUtil.EvaluateColorValueFromBoolean(nint, 0, intBorderShow))
    frame.borderUninterruptible:SetAlpha(
        _G.C_CurveUtil.EvaluateColorValueFromBoolean(nint, unintBorderShow, 0))

    frame.nameText:SetTextColor(
        _G.C_CurveUtil.EvaluateColorValueFromBoolean(nint, ur, ir),
        _G.C_CurveUtil.EvaluateColorValueFromBoolean(nint, ug, ig),
        _G.C_CurveUtil.EvaluateColorValueFromBoolean(nint, ub, ib),
        _G.C_CurveUtil.EvaluateColorValueFromBoolean(nint, ua, ia))
end

--- Apply the secret-bool-driven visuals: alpha-switch the dual bg / bar /
--- border widgets and update the spell-name color, all driven off
--- `current.notInterruptible` via C_CurveUtil.EvaluateColorValueFromBoolean.
--- The curve evaluator accepts a (possibly secret) boolean as its first
--- arg and returns the second or third value accordingly. The result may
--- itself be tainted; we pass it directly to a Blizzard C method
--- (SetAlpha / SetTextColor) without binding to a local.
function Castbar:ApplyState(inst)
    local frame = inst.frame
    if not frame then return end
    local c        = cfg(inst)
    local intCfg   = stateConfig(c, "interruptible",   INT_FALLBACK)
    local unintCfg = stateConfig(c, "uninterruptible", UNINT_FALLBACK)

    local intBorderShow  = intCfg.borderShow   and 1 or 0
    local unintBorderShow = unintCfg.borderShow and 1 or 0

    if not inst.current then
        applyPreviewVisuals(frame, intCfg, intBorderShow, inst.unit)
        return
    end
    applyLiveVisuals(frame, inst.current.notInterruptible,
        intCfg, unintCfg, intBorderShow, unintBorderShow, inst.unit)
end

--- The outcome of a cast start, logged only when it differs from the last one
--- this unit logged (debug-logging-§8's no-op reasons, §9's quiet steady state).
--- A target casting every few seconds for a whole dungeon is one `shown` line,
--- not one per cast; the line that matters is the edge -- the first cast the
--- visibility mode suppressed, or the first one the client gave no duration for.
--- The reason is read only behind the gate, and only for a cast that is not shown: the cast bar's
--- own switch when that is off, else the visibility mode. Castbar_Events.lua's start handlers call
--- it too, for a cast they never hand to Start.
local function logCastOutcome(inst, outcome)
    if not (NS.State and NS.State.debug) then return end
    local changed, key = NS.DebugLog.DebugChanged, "Castbar.outcome." .. inst.unit
    if outcome == "suppressed" and cfg(inst).enabled == false then
        changed(key, "Castbar", "[%s] cast not shown: cast bar off", inst.unit)
    elseif outcome == "suppressed" then
        changed(key, "Castbar", "[%s] cast not shown: visibility %s", inst.unit,
            NS.Units.VisibilityMode(inst.unit))
    elseif outcome == "nocast" then
        changed(key, "Castbar", "[%s] cast not shown: the client returned no cast", inst.unit)
    elseif outcome == "noduration" then
        changed(key, "Castbar", "[%s] cast skipped: the client returned no duration object", inst.unit)
    else
        changed(key, "Castbar", "[%s] cast shown", inst.unit)
    end
end

--- Cache the cast's per-frame config on its record, so onUpdate reads no profile table: whether
--- the time shows (CR-10) and, SC-3, whether it reads remaining alone. Called at Start, on a
--- pushback re-query and on a config change mid-cast (Castbar_Events.lua), and a profile switch
--- reaches it through Reevaluate -> Start.
local function cacheCastConfig(inst)
    local current = inst.current
    if not current then return end
    local c = cfg(inst)
    current.showTime = (c.showTime ~= false)
    current.timeRemaining = (c.timeFormat == "remaining")
end

--- SC-9: the seconds a bar holds after its cast's own end, clamped to the row's 0..3.
local function holdSeconds(c)
    local s = tonumber(c and c.holdAfterEnd)
    if not s or s <= 0 then return 0 end
    if s > 3 then return 3 end
    return s
end

--- SC-9: cancel the hold's timer, where one is armed. The handle on `inst.holdTimer` is what says
--- a bar is held, and it is a NewTimer because a stand-down must be able to cancel it
--- (slash-commands-§7); C_Timer.After hands back nothing to cancel.
local function cancelHold(inst)
    local timer = inst.holdTimer
    if not timer then return end
    inst.holdTimer = nil
    timer:Cancel()
end

function Castbar:Start(inst, rec)
    cancelHold(inst)   -- SC-9: a new cast replaces a held bar at once
    if not rec then return self:Stop(inst) end
    if not rec.duration then
        -- No CastingDuration object available — pre-12.0 client, or the API
        -- failed for some reason. We don't try to fake it; just skip.
        logCastOutcome(inst, "noduration")
        return self:Stop(inst)
    end
    self:EnsureFrame(inst)
    inst.current = rec
    -- Cache showTime (and SC-3's format) on the cast record so onUpdate doesn't have to hit
    -- the cfg() table every frame. Refreshed on Ka0s_KickCD_ConfigChanged via
    -- OnConfigChanged when the section is "castbar".
    cacheCastConfig(inst)

    -- CR-17: cast start no longer re-skins the bar. Reskin runs only on
    -- config flips / grid layout / profile change — the structural setup
    -- doesn't depend on the cast record. RenderCast does the cast-specific
    -- work (texture, name, seed bar values, ApplyState).
    self:RenderCast(inst, rec)

    if isVisible(inst) then
        logCastOutcome(inst, "shown")
        -- Through the fader (LibKa0s#98): a fade-in, or a fade-out reversed by the next cast.
        Fade.Show(inst.fader, inst.frame)
        ApplyVisibilityMask(inst.frame, inst.unit)
        inst.frame:SetScript("OnUpdate", inst.onUpdateScript)
    else
        logCastOutcome(inst, "suppressed")
    end
end

--- SC-9: the cast's own end (STOP, FAILED, INTERRUPTED, CHANNEL_STOP). With a hold above 0 the
--- bar stays, frozen where the cast ended, for that long, then Stop runs; a new cast (Start) or
--- any other Stop (a target change, a stand-down) cancels the hold's timer (cancelHold). At 0,
--- and while unlocked or stood down, it is Stop, as before. The client ends an interrupted or
--- failed cast with a pair of end events (INTERRUPTED or FAILED, and STOP, in either order), so a
--- bar already held ignores the pair's second: only Start or another Stop drops the hold (PBR-KC-1).
function Castbar:EndCast(inst)
    if inst.holdTimer then return end
    local hold = inst.current and inst.frame and holdSeconds(cfg(inst)) or 0
    local locked = NS.db and NS.db.profile and NS.db.profile.locked ~= false
    if hold <= 0 or not locked or (NS.IsDown and NS.IsDown()) or not _G.C_Timer then
        return self:Stop(inst)
    end
    inst.current = nil
    inst.frame:SetScript("OnUpdate", nil)
    inst.holdTimer = _G.C_Timer.NewTimer(hold, function()
        inst.holdTimer = nil
        self:Stop(inst)
    end)
end

function Castbar:Stop(inst)
    cancelHold(inst)
    inst.current = nil
    local frame = inst.frame
    if not frame then return end
    frame:SetScript("OnUpdate", nil)
    frame.bar.interruptible:SetValue(0)
    frame.bar.uninterruptible:SetValue(0)

    -- Keep the preview visible while unlocked so the user can still drag
    -- the empty bar around. Otherwise hide it.
    local locked = NS.db and NS.db.profile and NS.db.profile.locked
    if (not locked) and isVisible(inst) then
        self:ShowPreview(inst)
    else
        hideBar(inst)
    end
end

--- Show a placeholder bar so the user has something to grab while
--- repositioning. Used while the cast bar is unlocked and no target is
--- currently casting.
---
--- CR-17: depends on config (orientation, fonts, sizes, anchors,
--- per-state colors), so we run a full Reskin and then layer a minimal
--- preview-state branch on top — placeholder icon, label, fixed-mid-bar
--- value. RenderCast is NOT used here because there's no real cast
--- record (no duration object, no texture etc.).
function Castbar:ShowPreview(inst)
    local frame = inst.frame
    if not frame then return end
    self:Reskin(inst)    -- runs ApplyState (no-cast branch → interruptible visuals)
    local c = cfg(inst)
    if c.iconSize and c.iconSize > 0 then
        frame.icon:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")
    end
    if c.showName ~= false then
        frame.nameText:SetText(truncateName(L["KickCD castbar"], c.nameTruncate))
    else
        frame.nameText:SetText("")
    end
    if c.showTime ~= false then
        frame.timeText:SetText(c.timeFormat == "remaining" and "0.0" or "0.0 / 0.0")
    else
        frame.timeText:SetText("")
    end
    -- Reset both bars' ranges — a previous Start() may have left them at
    -- the last cast's totalDuration, and we want the preview to show a
    -- fixed mid-bar regardless of that.
    frame.bar.interruptible:SetMinMaxValues(0, 1)
    frame.bar.interruptible:SetValue(0.5)
    frame.bar.uninterruptible:SetMinMaxValues(0, 1)
    frame.bar.uninterruptible:SetValue(0.5)
    -- Preview is only shown while unlocked (caller's invariant), so the
    -- visibility mode is ignored — alpha 1, the fader's resting alpha. Through
    -- the fader (LibKa0s#98): it fades in, and while a fade runs the fader
    -- owns the alpha, so the plain write is only for a bar no fade is moving.
    Fade.Show(inst.fader, frame)
    if not Fade.Fading(inst.fader) then frame:SetAlpha(frame.kcdAlpha or 1) end
end

function Castbar:Reevaluate(inst)
    -- Through NS.Compat at call time (host contract H1), so the simulator's seam answers.
    if not NS.Compat.UnitExists(inst.unit) then return self:Stop(inst) end
    if NS.Compat.UnitIsDead(inst.unit) then return self:Stop(inst) end
    local rec = NS.Compat.GetCastingInfo(inst.unit)
    if rec then
        self:Start(inst, rec)
    else
        self:Stop(inst)
    end
end

-- ---------------------------------------------------------------------------
-- Module lifecycle
-- ---------------------------------------------------------------------------

-- Bring a unit's instance online: build + skin its frame, apply the lock,
-- arm the per-instance UNIT_SPELLCAST_* filter, and snap to any live cast.
function Castbar:EnableUnit(unit)
    local inst = self:GetInstance(unit)
    self:EnsureFrame(inst)
    -- force: EnsureFrame may have just built the widgets, which start with no
    -- geometry, while the instance can still carry a matching structure
    -- signature from before it was disabled. Once per enable, so free.
    self:Reskin(inst, true)
    self:ApplyLock(inst)

    -- UNIT_SPELLCAST_* registrations ride ONE filter frame per unit
    -- (Util.NewUnitCastFilter) that fires only when the event unit IS this
    -- instance's unit (vanilla RegisterEvent would run the handler for every
    -- party/raid/nameplate cast and early-return). INTERRUPTIBLE /
    -- NOT_INTERRUPTIBLE are dynamic mid-cast events; the initial value still
    -- comes from Compat.GetCastingInfo. Built once, re-armed on every later
    -- enable (events-frames-taint-§1); DisableUnit / Suspend disarm it.
    inst.castFilter = inst.castFilter
        or NS.Util.NewUnitCastFilter(self, unit, CASTBAR_CAST_ROUTES)
    inst.castFilter.Arm()
    inst.enabled = true
    -- The per-unit enable edge (debug-logging-§8, diagnosis): one line, since
    -- ReconcileUnits calls this only on a want-vs-live mismatch.
    if NS.State and NS.State.debug then NS.Debug("Castbar", "[%s] unit enabled", unit) end

    -- Snap to the unit's current state on enable in case we logged in staring
    -- at a casting mob.
    self:Reevaluate(inst)
end

-- Tear a unit's instance down: disarm its cast filter, stop any active
-- cast, hide its bar. Used by OnDisable and (Phase 3) runtime enable-gating.
function Castbar:DisableUnit(unit)
    local inst = instances[unit]
    if not inst then return end
    if inst.castFilter then inst.castFilter.Disarm() end
    self:Stop(inst)
    hideBar(inst)
    -- Only a live instance going down is an edge; OnDisable walks every unit.
    if inst.enabled and NS.State and NS.State.debug then
        NS.Debug("Castbar", "[%s] unit disabled", unit)
    end
    inst.enabled = false
    if NS.State and NS.State.debug then NS.DebugLog.DebugForget("Castbar.outcome." .. unit) end
end

--- Reconcile every tracked unit's live enable-state against its desired
--- state (NS.Units.IsEnabled). Mirrors IconGrid:ReconcileUnits. Called from
--- OnEnable and from OnConfigChanged for the "general"/"units" sections so
--- toggling the master enable OR a per-unit enable brings the bar into the
--- right state without a /reload — including reviving a unit that was
--- disabled by master-enable being off. EnableUnit already snaps to any
--- live cast via Reevaluate, so a mid-cast focus enable shows immediately.
--- Idempotent: Enable/DisableUnit only run on an actual want-vs-live
--- mismatch.
function Castbar:ReconcileUnits()
    -- While the latch is down the desired state is "nothing runs"; without this
    -- the next CONFIG_CHANGED would re-arm every unit's cast filter on
    -- an addon that is off -- and a settings change is exactly what a player does
    -- while it is off.
    if NS.IsDown and NS.IsDown() then return end
    for _, u in ipairs(NS.Units.LIST) do
        local inst = instances[u]
        local want = NS.Units.IsEnabled(u)
        if want and not (inst and inst.enabled) then
            self:EnableUnit(u)
        elseif not want and inst and inst.enabled then
            self:DisableUnit(u)
        end
    end
end

-- The module's GAME events, as `{ event, method }` rows for NS.RegisterEventList.
-- FILE SCOPE so a stand-up allocates nothing (anti-patterns #43), and one name a
-- future client retires costs only its own row (events-frames-taint-§1).
local LIFECYCLE_EVENTS = {
    { "PLAYER_ENTERING_WORLD",         "OnPlayerEnteringWorld" },
    -- The two GLOBAL unit-change events register at MODULE level via plain
    -- RegisterEvent (NOT NewUnitCastFilter, which is for UNIT_SPELLCAST_*).
    -- Each handler re-evaluates only its own unit's instance if live.
    { "PLAYER_TARGET_CHANGED",         "OnTargetChanged" },
    { "PLAYER_FOCUS_CHANGED",          "OnFocusChanged" },
}

--- The module's GAME-event registrations, split out of OnEnable so a perf
--- Resume can re-arm the same set without re-running the rest of the enable
--- path. Idempotent: AceEvent keys on (event, target).
function Castbar:RegisterLifecycleEvents()
    NS.RegisterEventList(self, LIFECYCLE_EVENTS)
end

--- Make this module INERT -- for either reason the latch can be down: a perf
--- capture's second arm, or a player who switched the addon off
--- (slash-commands-§7). One teardown, because two would drift.
---
--- `inst.enabled` is left alone (it is the user's setting) and Resume rebuilds
--- from the CURRENT set. Everything that costs anything goes: the module's game
--- events, its bus subscriptions, the private per-unit cast filters, and any
--- in-flight cast animation -- Stop() nils the per-frame OnUpdate, which is this
--- addon's only true 60 Hz handler and therefore the thing most worth silencing.
---
--- MESSAGES GO TOO, which they did not while this was a perf-only suspend: a
--- subscription is a registration, and Resume is called by the latch directly
--- rather than reached through a republish on the bus.
function Castbar:Suspend()
    self:UnregisterAllEvents()
    self:UnregisterAllMessages()
    for _, u in ipairs(NS.Units.LIST) do
        local inst = instances[u]
        if inst then
            if inst.castFilter then inst.castFilter.Disarm() end
            self:Stop(inst)
            -- At once, never faded: a stand-down leaves nothing running (performance-§6).
            if inst.frame then Fade.HideNow(inst.fader, inst.frame) end
        end
    end
end

--- ONE WAY UP, and OnEnable is not it -- this is (slash-commands-§7). The
--- module's whole start-up lives here so the login path and the stand-up path
--- cannot drift, and it restores from CURRENT state rather than from a snapshot
--- taken on the way down, so a unit toggled while the addon was off comes back
--- correctly (performance-§6).
function Castbar:Resume()
    -- Combat transitions arrive via the Ka0s_KickCD_CombatState message (State
    -- owns the only PLAYER_REGEN_* registration, so the flag write and the
    -- visibility refresh stay ordered by construction), not raw events here.
    self:RegisterMessage(NS.MSG.CONFIG_CHANGED,  "OnConfigChanged")
    self:RegisterMessage(NS.MSG.PROFILE_CHANGED, "OnProfileChanged")
    self:RegisterMessage(NS.MSG.GRID_LAYOUT,     "OnGridLayout")
    self:RegisterMessage(NS.MSG.COMBAT_STATE,    "OnCombatStateChanged")

    self:RegisterLifecycleEvents()
    -- Suspend left `enabled` true while disarming the filters, so ReconcileUnits
    -- would consider each instance already reconciled and never re-arm them.
    for _, u in ipairs(NS.Units.LIST) do
        local inst = instances[u]
        if inst and inst.enabled and not (inst.castFilter and inst.castFilter.armed) then
            inst.enabled = false
        end
    end
    self:ReconcileUnits()
end

function Castbar:OnEnable()
    -- The latch may ALREADY be down when AceAddon gets here: NS:OnEnable takes
    -- the stored `disabled` hold, and AceAddon enables the addon before its
    -- modules. Registering here and being torn down a moment later would be a
    -- brief, invisible window in which a disabled addon watched the client.
    if NS.IsDown and NS.IsDown() then return end
    self:Resume()
end

function Castbar:OnDisable()
    self:UnregisterAllMessages()
    self:UnregisterAllEvents()
    for _, u in ipairs(NS.Units.LIST) do
        self:DisableUnit(u)
    end
end

-- ---------------------------------------------------------------------------
-- Exposed for /kcd debug + unit testing
-- ---------------------------------------------------------------------------
--
-- These are pure file-locals with no frame dependency. Publishing them on the
-- module is the established idiom for making that logic reachable from the
-- headless harness (AutoSizeLong set the precedent); nothing inside the addon
-- calls them through these fields.
-- Castbar.DragAllowed / .SaveAnchor / .ToSetPoint, which Castbar_Handle.lua and
-- the suites read, are published by modules/Castbar_Frame.lua beside their code.
Castbar.AutoSizeLong  = autoSizeLong
Castbar.UnpackColor   = unpackColor
Castbar.TruncateName  = truncateName
Castbar.StateConfig   = stateConfig
Castbar.FetchStatusBarTexture = fetchStatusBarTexture
Castbar.FetchBorderTexture    = fetchBorderTexture
Castbar.FetchFont     = fetchFont
Castbar.INT_FALLBACK   = INT_FALLBACK
Castbar.UNINT_FALLBACK = UNINT_FALLBACK

-- Not a test hook: modules/Castbar_Skin.lua genuinely calls this to resolve the
-- auto-size reference frame, and the payload-preferred / accessor-fallback
-- policy must stay in exactly one place.
Castbar.ResolveGridFrame = resolveGridFrame

-- For modules/Castbar_Events.lua, whose handlers resolve an instance and gate it
-- exactly as they did when they lived here. Same file-locals, same identities:
-- `instances` is the one table this file mutates, never reassigned, so the peel
-- holds the live map rather than a copy. Taken off this table once, at load.
Castbar.Instances           = instances
Castbar.Cfg                 = cfg
Castbar.ForEachEnabled      = forEachEnabled
Castbar.IsVisible           = isVisible
Castbar.ApplyVisibilityMask = ApplyVisibilityMask
Castbar.CacheCastConfig     = cacheCastConfig
Castbar.LogCastOutcome      = logCastOutcome
Castbar.HoldSeconds         = holdSeconds
Castbar.HideBar             = hideBar

-- For modules/Castbar_Frame.lua (#24): the primary-icon resolver ApplyAnchor
-- prefers, and the per-frame loop EnsureFrame wraps once per instance.
Castbar.ResolvePrimaryIcon  = resolvePrimaryIcon
Castbar._OnUpdate           = onUpdate
