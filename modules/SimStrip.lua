local addonName, NS = ...
-- modules/SimStrip.lua — the simulation strip on each HUD display a session plays on (AD-88-KC of
-- Ka0sAddonsCommonTasks docs/2026-11-17-LIBKA0S_V1_105_ADOPTION, ruling 2; LibKa0s#88;
-- WowAddonStandards v2.110.0, preview-mode's *Where the strip sits*).
--
-- While a simulation runs, every icon grid it plays on, and every cast bar the player positions on
-- its own, carries LibKa0s-Widgets-1.0's mode strip in its sim flavor: a cyan band that says the
-- cooldowns and casts under it are not the player's. The library places it, docked `dock = "anchor"`
-- on the display's drag strip (PS-KC, LibKa0s#120: Widgets minor 31, WidgetsDragPlace 1): beyond the
-- strip on the strip's side, as wide as it, in the strip's slot while the strip is hidden (always,
-- here: see below), and flipped with it when the stack would leave the screen, one chrome level band
-- over the display. Nothing here anchors it. The step panel stays up as well (modules/Sim.lua's
-- `PANEL.close = "session"`, LibKa0s Sim minor 8): the strip does not replace it.
--
-- THIS REVERSES RULING D-13 (KC-02 of the 2026-10-30 skin fonts run, image-46), which removed
-- KC-09's floating strip: it was parented to UIParent, so while the grid hid between casts
-- (`target_casting`) it was a cyan bar over nothing. A docked strip is PARENTED TO ITS DISPLAY and
-- hides with it; the panel marks the session while no display shows.
--
-- WHICH DISPLAYS. One strip per enabled unit's grid (`<unit>:icons`). A cast bar on `anchorMode`
-- FREE is a display of its own and carries its own (`<unit>:castbar`); one anchored to its grid's
-- primary icon (PRIMARY, the default) is part of the grid's display, so the grid's strip marks both.
-- WHAT IT CLEARS. The drag strip's place spec measures the unit's block (NS.Util.FitHandleBlock):
-- a grid's spans the label and an anchored cast bar on either edge, a free bar's the label on
-- either edge, so the sim strip in the drag strip's slot clears them as the drag strip does. Through
-- PS-KC this file named a `clear` frame per display for `dock = "hud"`. The drag strips never show
-- during a session (modules/Sim.lua refuses a sim unlocked and stops one on unlock), so each place
-- here is forced through the module's PlaceHandle, which places a hidden strip's stack too.
--
-- BUILT LAZILY, on the first start: an idle addon holds no strip frame and no bus registration
-- (tests/test_disabled.lua's registration set). While a session runs the strips re-dock on
-- GRID_LAYOUT and CONFIG_CHANGED (a unit enabled, a label moved, a bar set free); the stop hides
-- them and releases both. Without the library's strip there is no strip and no error, and the
-- session runs marked by its panel.

local L = NS.L

local WIDGETS = "LibKa0s-Widgets-1.0"

NS.SimStrip = NS.SimStrip or {}
local SimStrip = NS.SimStrip

--- The strips, built on first use: { ["<unit>:icons" | "<unit>:castbar"] = strip }.
SimStrip.__strips = SimStrip.__strips or {}

--- The library's Widgets when it can dock a strip (minor 27), else nil.
local function widgets()
    local W = LibStub and LibStub(WIDGETS, true)
    if W and type(W.TestStrip) == "function" and type(W.DockTestStrip) == "function" then return W end
    return nil
end

local function module(name) return NS.GetModule and NS:GetModule(name, true) or nil end

--- The running scenario's label (its def's `label`, else its name).
local function scenarioLabel()
    local status = NS.Sim and NS.Sim.Status and NS.Sim:Status() or {}
    local name = status.scenario
    local defs = NS.SimHost and NS.SimHost.SCENARIOS and NS.SimHost.SCENARIOS.defs
    local def = defs and name and defs[name]
    return tostring(def and def.label or name or "?")
end

local function anchored(unit) return (NS.Units.Castbar(unit).anchorMode or "PRIMARY") == "PRIMARY" end

--- The displays `unit` shows a strip on, as { key, frame, handle, place } rows (`handle` the
--- display's drag strip, `place` the call that places its stack); empty while it is disabled.
local function displaysOf(unit)
    if not NS.Units.IsEnabled(unit) then return {} end
    local IconGrid, Castbar = module("IconGrid"), module("Castbar")
    local grid = IconGrid and IconGrid:GetGridFrame(unit) or nil
    local bar = Castbar and Castbar.GetCastbarFrame and Castbar:GetCastbarFrame(unit) or nil
    local rows = {}
    if grid then
        local inst = IconGrid:GetInstance(unit)
        rows[#rows + 1] = { key = unit .. ":icons", frame = grid, handle = inst.handle,
            place = function() IconGrid:PlaceHandle(inst, true) end }
    end
    if bar and not anchored(unit) then
        local inst = Castbar:GetInstance(unit)
        rows[#rows + 1] = { key = unit .. ":castbar", frame = bar, handle = bar.dragHandle,
            place = function() if Castbar.PlaceHandle then Castbar.PlaceHandle(inst, true) end end }
    end
    return rows
end

--- Dock `row`'s strip on its display's drag strip, building it on first use; nil when the library
--- cannot. A display with no placing drag strip (a library copy without the place spec) docks on
--- the display's top edge, as before PS-KC.
local function dock(W, row)
    local strip = SimStrip.__strips[row.key]
    local h = row.handle
    local spec = (h and h.Place) and { dock = "anchor", handle = h } or { dock = "hud", target = row.frame }
    if strip and strip:GetParent() == row.frame then
        W.DockTestStrip(strip, spec)
        return strip
    end
    strip = W.TestStrip(row.frame, {
        kind = "sim",
        -- The skin owner (skinning-§1): the strip's legibility follows KickCD's skin; cyan stays
        -- the library's meaning color under every skin (skinning-§7).
        owner = addonName,
        text = "",
        icon = NS.Icon and NS.Icon("info") or nil,
        dock = spec.dock, handle = spec.handle, target = spec.target,
    })
    SimStrip.__strips[row.key] = strip
    return strip
end

--- Dock and show a strip on every display the session plays on; hide the rest. No-op while idle.
function SimStrip:Place()
    if not (NS.Sim and NS.Sim:IsActive()) then return end
    local W = widgets()
    if not W then return end
    local text = L["Simulation: %s - /kcd sim stop ends it."]:format(scenarioLabel())
    local live = {}
    for _, unit in ipairs(NS.Units.LIST) do
        for _, row in ipairs(displaysOf(unit)) do
            local strip = dock(W, row)
            if strip then
                strip.text:SetText(text)
                strip:Show()
                -- A layout or config pass may have moved the display: place the drag strip's stack.
                row.place()
                live[row.key] = true
            end
        end
    end
    for key, strip in pairs(self.__strips) do
        if not live[key] then strip:Hide() end
    end
end

local function onBus() SimStrip:Place() end

--- Show the strips iff a simulation runs (and subscribe), else hide them.
function SimStrip:Refresh()
    if not (NS.Sim and NS.Sim:IsActive()) then return self:Hide() end
    if not widgets() then return end   -- no docking strip: the panel marks the session
    self:Place()
    self.__bus = self.__bus or NS.NewBusTarget()
    if self.__bus then
        self.__bus:RegisterMessage(NS.MSG.GRID_LAYOUT, onBus)
        self.__bus:RegisterMessage(NS.MSG.CONFIG_CHANGED, onBus)
    end
end

--- Hide every strip and release the bus subscriptions.
function SimStrip:Hide()
    for _, strip in pairs(self.__strips) do strip:Hide() end
    if self.__bus then self.__bus:UnregisterAllMessages() end
end
