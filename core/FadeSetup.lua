-- core/FadeSetup.lua
--
-- The LibKa0s fade seam (LibKa0s#98; Ka0sAddonsCommonTasks docs/2026-12-15-FADE_AND_FOLDED_MARKER,
-- calls C1-C5, C8). KickCD's HUD displays, the icon grids and the cast bars, fade in on show and
-- out on hide through the library's fader (LibKa0s-Widgets-1.0, WidgetsFade.lua), with the three
-- settings the General page's Window tab writes: `general.fade`, `general.fadeIn` and
-- `general.fadeOut` (settings/General.lua, defaults/Profile.lua). The same table answers Tool window
-- scale, `general.toolScale` (LibKa0s#167), the size of the library's own windows.
--
-- WHAT THIS FILE OWNS
--   NS.Fade.Register()     W.RegisterFade("KickCD", <the profile's general table>), from
--                          NS:OnInitialize. The source is a function, read at every show and hide,
--                          so a settings write or a profile switch needs nothing else. The
--                          library's own windows (debug console, copy and export windows, perf
--                          panel, sim step panel) follow the same three settings from then on.
--   NS.Fade.Attach(frame, spec)
--                          One fader per display, attached when the display is built. `spec.alpha`
--                          is the display's resting alpha (a number or fn() -> one: the icon grid
--                          states its Master alpha). `spec.setAlpha(a)` is the display's own alpha
--                          writer, for a display whose alpha a secret mask owns (below).
--   NS.Fade.Show / Hide / HideNow / Shown / Fading
--                          The calls the displays route through. Each takes the fader (nil on the
--                          degraded path) and the frame; with no fader they are plain Show / Hide.
--
-- THE SECRET MASK. In the "When the tracked unit is casting an interruptible spell" visibility
-- mode, while locked, the grid's and the cast bar's alpha is SetAlphaFromBoolean on the cast's
-- secret notInterruptible flag (core/State.lua ApplyInterruptibleAlpha): 0 for an uninterruptible
-- cast, the resting alpha for an interruptible one. Lua can neither read that alpha nor ramp to
-- it, so a plain fader would put the icons of an uninterruptible cast on screen for the length of
-- the fade, and leave them there at its end. Such a display hands the fader its own alpha writer
-- (`spec.setAlpha`): the fader drives the PROXY below, whose SetAlpha(a) re-applies the mask at
-- alpha `a` from the cast's live flag, so a fade-in ramps 0 -> resting for an interruptible cast
-- and stays at 0 for an uninterruptible one. A fade-OUT in that mode is not offered (the callers
-- use HideNow): it starts when the cast ends, when there is no flag left to mask with, and a ramp
-- from the resting alpha would flash an uninterruptible cast's icons on its way out.
--
-- Neither display is protected (plain CreateFrame("Frame") on UIParent), so both fade both ways;
-- the library still treats a protected frame as fade-in only (C4). Frames shown or hidden inside a
-- display -- icons, glows, the label, the drag strips, the sim strips -- are parented to it and
-- fade with it; they are never routed themselves (C8).

local addonName, NS = ...

local W = LibStub and LibStub("LibKa0s-Widgets-1.0", true)
local hasFader = W ~= nil and type(W.Fader) == "function"

local Fade = {}
NS.Fade = Fade

--- The fade owner: the addon's folder name, as every LibKa0s descriptor's `addonName`.
Fade.OWNER = addonName

--- The three keys the Window tab writes, read by the library at every show and hide.
local function config()
    local p = NS.db and NS.db.profile
    return p and p.general or nil
end

--- Register the owner's fade settings with the library (NS:OnInitialize).
function Fade.Register()
    if W and type(W.RegisterFade) == "function" then W.RegisterFade(addonName, config) end
end

--- The fader's view of a display whose alpha its own writer owns: Show, Hide and IsShown are the
--- frame's, SetAlpha is the writer's. Never protected.
local function proxyFor(frame, setAlpha)
    return {
        Show        = function() frame:Show() end,
        Hide        = function() frame:Hide() end,
        IsShown     = function() return frame:IsShown() end,
        SetAlpha    = function(_, a) setAlpha(a) end,
        GetAlpha    = function() return 1 end,
        IsProtected = function() return false end,
    }
end

--- Attach a fader to `frame`. `spec.alpha`: the resting alpha (number or fn() -> one), default 1.
--- `spec.setAlpha`: fn(a) that writes the display's alpha itself (the secret mask, above).
--- @return table|nil  the fader; nil without LibKa0s-Widgets-1.0's fader
function Fade.Attach(frame, spec)
    if not (hasFader and frame) then return nil end
    spec = spec or {}
    local target = frame
    if type(spec.setAlpha) == "function" then target = proxyFor(frame, spec.setAlpha) end
    local alpha = spec.alpha
    if alpha == nil then alpha = 1 end
    local resting = alpha
    if type(alpha) == "function" then resting = function() return alpha() end end
    return W.Fader(target, { owner = addonName, alpha = resting, secure = false })
end

--- Show with a fade-in (or reverse a fade-out). Plain Show without a fader.
function Fade.Show(fader, frame)
    if fader then return fader:Show() end
    if frame then frame:Show() end
    return true
end

--- Hide with a fade-out (or reverse a fade-in). Plain Hide without a fader.
function Fade.Hide(fader, frame)
    if fader then return fader:Hide() end
    if frame then frame:Hide() end
    return true
end

--- Hide at once: any fade under way completes first, so nothing the fader runs later re-shows or
--- re-alphas the frame. The secret-mask mode's hide (above), and a stand-down's.
function Fade.HideNow(fader, frame)
    if fader then fader:Finish() end
    if frame then frame:Hide() end
    return true
end

--- The LOGICAL shown state: false from the start of a fade-out (C5).
function Fade.Shown(fader, frame)
    if fader then return fader:IsShown() end
    return frame ~= nil and frame:IsShown() == true
end

--- "in" or "out" while a fade runs, else nil. A caller that writes the display's alpha itself
--- leaves it alone while a fade runs: the fader owns it until the fade ends.
function Fade.Fading(fader)
    return fader and fader:IsFading() or nil
end

--- Whether the secret interruptible mask owns the HUD displays' alpha: locked, in the
--- "target_casting_interruptible" visibility mode. Mirrors the two mask appliers' own condition
--- (modules/IconGrid_Visibility.lua ApplyInterruptibilityMask, modules/Castbar.lua
--- ApplyVisibilityMask). `unit` names whose mode (SC-8, NS.Units.VisibilityMode); with none, or
--- before core/Units.lua answers, General visibility's.
function Fade.Masked(unit)
    local p = NS.db and NS.db.profile
    if not p or p.locked == false then return false end
    local mode = (NS.Units and NS.Units.VisibilityMode) and NS.Units.VisibilityMode(unit)
        or p.visibility or "always"
    return mode == "target_casting_interruptible"
end
