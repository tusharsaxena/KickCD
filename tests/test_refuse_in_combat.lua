-- tests/test_refuse_in_combat.lua — the settings pages' own confirmations refuse in combat
--
-- options-ui-§2 makes the combat lock the library's. A StaticPopup a settings control opens sits at
-- DIALOG, above the page's combat cover, so a popup opened out of combat can be accepted mid-pull,
-- past the write seam. LibKa0s v1.130.0 publishes the library's refusal as O.RefuseInCombat (Options
-- minor 41, LG-07, G-37), and a host asks it on the press and again at the top of OnAccept. Both
-- presses here are the library's own controls and already refuse (the Defaults forwarder, and the
-- Master controls button pair's `button Reset all settings`), so each popup asks only at its Yes.
--
-- The first two cases, and the press case, are CHARACTERIZATION, green before the guards.

local T = _G.KICKCD_TEST
local test, assertEqual, assertTrue, assertFalse =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse

local SHAMAN_CLASS_ID = 7
local ELEMENTAL = 262

--- A fully-enabled Elemental Shaman, every settings page shown, the Spells editor on the player's spec.
local function instance()
    local inst = T.load(true, true, function(mocks)
        mocks.UnitClass = function() return "Shaman", "SHAMAN", SHAMAN_CLASS_ID end
        mocks.__setPlayerSpec(SHAMAN_CLASS_ID, 1)
    end)
    for _, ctx in ipairs(inst.NS.Settings.Helpers.__panels()) do ctx.panel:Show() end
    inst.NS.Settings.SpellsPanel:SeedSelectionToPlayer()
    return inst
end

local function inCombat(inst, on)
    inst.mocks.InCombatLockdown = function() return on end
end

local function accept(inst, which)
    inst.mocks.StaticPopupDialogs[which].OnAccept()
end

--- The selected spec's list, cut to one disabled entry: a state only a reset puts back.
local function mangleSpells(inst)
    local l = inst.NS.Database:GetSpellList("SHAMAN", ELEMENTAL)
    for i = #l, 2, -1 do table.remove(l, i) end
    l[1].enabled = false
    return l
end

local function castbarEnabled(inst)
    return inst.NS.db.profile.units.target.castbar.enabled
end

local function findButton(w, text, depth)
    depth = depth or 0
    if type(w) ~= "table" or depth > 8 then return nil end
    if w.text == text and w.callbacks then return w end
    for _, child in ipairs(w.children or {}) do
        local hit = findButton(child, text, depth + 1)
        if hit then return hit end
    end
    return nil
end

--- General's drawn Reset all settings button.
local function resetAllButton(inst)
    local iH = inst.NS.Settings.Helpers
    local ctx = iH.__panelFor("general")
    ctx.activeTab = iH.MASTER_GROUP
    iH.RefreshPanel(ctx, true)
    return findButton(ctx.scroll, "Reset all settings")
end

-- ── characterization: out of combat, both popups reset ─────────────────────

test("out of combat, Reset all settings' Yes resets the profile", function()
    local inst = instance()
    inst.NS.db.profile.units.target.castbar.enabled = false
    accept(inst, "KICKCD_RESET_ALL")
    assertEqual(castbarEnabled(inst), true, "the cast bar is back to its default")
end)

test("out of combat, the Spells page's Yes rebuilds the selected spec", function()
    local inst = instance()
    mangleSpells(inst)
    accept(inst, "KICKCD_RESET_SPELLS")
    local l = inst.NS.Database:GetSpellList("SHAMAN", ELEMENTAL)
    assertTrue(#l > 1, "the defaults are back")
end)

-- ── in combat, both refuse through the library ─────────────────────────────

test("in combat, Reset all settings' Yes writes nothing", function()
    local inst = instance()
    inst.NS.db.profile.units.target.castbar.enabled = false
    inCombat(inst, true)
    -- red under: KICKCD_RESET_ALL's OnAccept without O.RefuseInCombat (a whole-profile reset mid-pull)
    accept(inst, "KICKCD_RESET_ALL")
    inCombat(inst, false)
    assertEqual(castbarEnabled(inst), false, "the profile is untouched")
end)

test("in combat, the Spells page's Yes leaves the list as it was", function()
    local inst = instance()
    local l = mangleSpells(inst)
    inCombat(inst, true)
    -- red under: KICKCD_RESET_SPELLS's OnAccept without O.RefuseInCombat
    accept(inst, "KICKCD_RESET_SPELLS")
    inCombat(inst, false)
    assertEqual(#inst.NS.Database:GetSpellList("SHAMAN", ELEMENTAL), 1, "one entry, as mangled")
    assertFalse(l[1].enabled, "still disabled")
end)

test("in combat, the library refuses the Reset all settings press: no popup, one line", function()
    local inst = instance()
    local btn = resetAllButton(inst)
    assertTrue(btn ~= nil and btn.callbacks.OnClick ~= nil, "the button is drawn with a click")
    local shown = {}
    inst.mocks.StaticPopup_Show = function(which) shown[#shown + 1] = which end
    local D = inst.NS.DebugLog
    D:SetEnabled(true)
    D:Clear()
    inCombat(inst, true)
    -- red under: the library's button pair no longer refusing in combat, which would leave the
    -- popup's own guard below as the only one.
    btn.callbacks.OnClick()
    btn.callbacks.OnClick()
    inCombat(inst, false)
    assertEqual(#shown, 0, "no popup in combat")
    local n = 0
    for _, line in ipairs(D.buffer) do if tostring(line):find("refused (in combat)", 1, true) then n = n + 1 end end
    assertTrue(D:FindLine("[Cfg] button Reset all settings refused (in combat)"), "the library's line names the act")
    assertEqual(n, 1, "one line per refused act, not one per press")
    D:SetEnabled(false)
    btn.callbacks.OnClick()
    assertEqual(shown[1], "KICKCD_RESET_ALL", "out of combat the press still asks")
end)

test("the host reaches the published refusal, never the library's internal name", function()
    -- red under: any settings file still calling Helpers.__combatRefused, the `__` member a host
    -- does not reach (library-stack-§7) now that Options minor 41 publishes the same function.
    local root = _G.KICKCD_TEST_ROOT or "."
    for _, rel in ipairs({ "settings/General.lua", "settings/Spells.lua", "settings/Panel_Render.lua" }) do
        local f = assert(io.open(root .. "/" .. rel, "r"))
        local src = f:read("*a")
        f:close()
        assertFalse(src:find("__combatRefused", 1, true) ~= nil, rel .. " reaches __combatRefused")
        assertTrue(src:find("RefuseInCombat", 1, true) ~= nil, rel .. " asks RefuseInCombat")
    end
end)
