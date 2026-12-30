-- tests/test_savebox.lua
--
-- The save box (LibKa0s v1.151.0, OptionsSaveBox minor 1) on this addon's one text row a page draws:
-- Units > Text label > General > Label text, one per unit. The box itself is the library's and is
-- pinned in its own suites. What is pinned here is what this addon owes it: the unsaved text finds
-- its place through the descriptor's `get` (it survives a redraw and never crosses to the other
-- unit), and it is forgotten where the text it was typed for goes away: a profile switched, copied or
-- reset (NS.RefreshOptionsPanel), and the Units page's own Defaults (Helpers.RestoreGridSection).
--
-- The kit's AceGUI fake has no edit frame, on which the library keeps the plain box, so this suite
-- gives its EditBox one that behaves as the client's does where the save box depends on it.

local T = _G.KICKCD_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

--- hooksecurefunc's method form: run `hook` after the method.
local function hookAfter(owner, name, hook)
    if type(owner) ~= "table" then return end
    local real = owner[name]
    owner[name] = function(...)
        if real then real(...) end
        hook(...)
    end
end

--- Give frame `f` a text, chained scripts and insets.
local function clientEditBox(f)
    local text, scripts = "", {}
    rawset(f, "SetScript", function(_, name, fn) scripts[name] = fn end)
    rawset(f, "GetScript", function(_, name) return scripts[name] end)
    rawset(f, "HookScript", function(_, name, fn) hookAfter(scripts, name, fn) end)
    rawset(f, "SetTextInsets", function() end)
    rawset(f, "GetText", function() return text end)
    rawset(f, "SetText", function(self, v)
        text = tostring(v or "")
        if scripts.OnTextChanged then scripts.OnTextChanged(self, false) end
    end)
    return f
end

--- The Units page on `unit`'s Text label, on an instance whose edit boxes are real enough.
local function env()
    local inst = T.load(true, true, function(m)
        m.hooksecurefunc = hookAfter
        m.KickCDDB = { global = { schemaVersion = 5 }, profiles = { Default = {}, Alt = {} } }
        local gui = m.__libs["AceGUI-3.0"]
        gui.WidgetRegistry = gui.WidgetRegistry or {}
        gui.WidgetRegistry.EditBox = function()
            local w = m.__makeAceGUIWidget("EditBox")
            local eb = clientEditBox(m.CreateFrame("EditBox"))
            w.editbox = eb
            w.SetText = function(_, v) eb:SetText(v) end
            w.GetText = function() return eb:GetText() end
            return w
        end
    end)
    local NS, H = inst.NS, inst.NS.Settings.Helpers
    local P = { NS = NS, H = H }

    --- The Label text box on screen now.
    function P.box()
        local made = inst.mocks.__aceGUI.__created
        for i = #made, 1, -1 do
            local w = made[i]
            if w.type == "EditBox" and not w.__released and w.labelText == NS.L["Label text"] then return w end
        end
        error("no Label text box on screen", 2)
    end
    function P.show(unit)
        H.SetViewedUnit(unit)
        assertTrue(H.SelectSection("label", NS.L["General"]), "Text label > General did not open")
        return P.box()
    end
    function P.type(text)
        P.box().editbox:SetText(text)
        assertEqual(H.SaveBoxState(P.box()), "unsaved", "typed text is not stored yet")
    end
    function P.stored(unit) return NS.db.profile.units[unit].label.text end
    --- The box shows `text`, and it is the stored one.
    function P.expectStored(text, why)
        assertEqual(P.box():GetText(), text, why)
        assertEqual(H.SaveBoxState(P.box()), "saved", why)
    end

    H.__panelFor("grid").panel:Show()
    P.show("target")
    return P
end

test("Label text is a save box: typing stores nothing, Enter stores it", function()
    -- red under: the row losing dialogControl = "EditBox", or a write seam that stops answering true
    local P = env()
    P.expectStored("Target", "the box opens on the stored text")
    P.type("Kick me")
    assertEqual(P.stored("target"), "Target", "typing alone stores nothing")
    P.box():__fire("OnEnterPressed", "Kick me")
    assertEqual(P.stored("target"), "Kick me", "Enter stores it")
    assertEqual(P.H.SaveBoxState(P.box()), "justSaved")
end)

test("Label text: unsaved text survives a redraw, on its own unit alone", function()
    -- red under: the descriptor's get answering anything but the table for `units.<unit>.label`
    local P = env()
    P.type("Kick me")
    P.H.RefreshAllPanels()
    assertEqual(P.box():GetText(), "Kick me", "a structural refresh keeps the typed text")
    P.show("focus")
    assertEqual(P.box():GetText(), P.stored("focus"), "Focus never shows Target's typed text")
    P.show("target")
    assertEqual(P.box():GetText(), "Kick me", "it is still there on Target")
    assertEqual(P.stored("target"), "Target", "and still not stored")
end)

for _, act in ipairs({
    { "switched", function(NS) NS.db:SetProfile("Alt") end },
    -- The harness's AceDB fires nothing on a copy, so the callback is called as AceDB calls it.
    { "copied over", function(NS) NS.Database:OnProfileChanged("OnProfileCopied", NS.db, "Alt") end },
    { "reset", function(NS) NS.db:ResetProfile() end },
}) do
    test("Label text: unsaved text is forgotten when the profile is " .. act[1], function()
        -- red under: NS.RefreshOptionsPanel not calling O.DropSaveDrafts
        local P = env()
        local drops, real = 0, P.H.DropSaveDrafts
        P.H.DropSaveDrafts = function(rows)
            if rows == nil then drops = drops + 1 end
            return real(rows)
        end
        P.type("Kick me")
        act[2](P.NS)
        assertEqual(drops, 1, "the profile handler drops every draft, once")
        P.expectStored(P.stored("target"), "the box shows the profile's own text")
        if act[1] == "switched" then
            P.NS.db:SetProfile("Default")
            P.expectStored("Target", "and nothing waits on the profile it was typed in")
        end
    end)
end

test("Label text: the Units page's Defaults forgets the unsaved text of the rows it resets", function()
    -- red under: Helpers.RestoreGridSection resetting the rows without O.DropSaveDrafts, which the
    -- library's own page reset calls: the typed text would stay over the default.
    local P = env()
    P.show("focus")
    P.type("Mine")
    P.show("target")
    P.type("Kick me")
    P.H.RestoreGridSection(P.H.__panelFor("grid"))
    P.expectStored("Target", "Defaults puts the default text back on screen")
    P.show("focus")
    assertEqual(P.box():GetText(), "Mine", "the other unit's typed text is not this reset's")
end)
