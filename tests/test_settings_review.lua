-- tests/test_settings_review.lua — the fixes the 2026-12-25 settings panel review ruled in
-- (docs/settings-review/2026-12-25/findings.md, PIL-REV).
--
-- The review was read from code (options-ui-§35, v2.139.0): these cases pin what it found, row by
-- row. Dependent rows are grayed while their parent is off and carry the 'Needs ...' tail
-- (options-ui-§21, §32), a class-color pair is never grayed (options-ui-§17), and the library's own
-- dimming (a picker under its `<key>FromSkin` companion) still holds. A `red under:` line names the
-- change each case dies under.

local T = _G.KICKCD_TEST
local test, assertTrue, assertFalse = T.test, T.assertTrue, T.assertFalse

local inst = T.load(true, true)
local NS = inst.NS
local L = NS.L
local Store = NS.Settings.Store

--- Is `path`'s row drawn disabled? Resolved the way LibKa0s OptionsWidgets' isDisabled does: a
--- predicate is called with the row, a string is a settings path read through the seam.
local function dimmed(path)
    local row = assert(Store.FindRow(path), "no row at " .. path)
    local cond = row.disabledIf
    if type(cond) == "function" then return cond(row) and true or false end
    if type(cond) == "string" then return Store.Get(cond) and true or false end
    return false
end

--- Set each path for one case, restoring every one afterwards.
local function with(values, fn)
    local before = {}
    for path, v in pairs(values) do
        before[path] = Store.Get(path)
        Store.Set(path, v)
    end
    local ok, err = pcall(fn)
    for path, v in pairs(before) do Store.Set(path, v) end
    if not ok then error(err, 0) end
end

local function tip(path)
    local row = assert(Store.FindRow(path), "no row at " .. path)
    return row.desc or row.tooltip or ""
end

local function endsWith(s, tail) return s:sub(-#tail) == tail end

local I = "units.target.icons."
local C = "units.target.castbar."
local LB = "units.target.label."

-- ── PF-14: the Cooldown text font block needs Show cooldown text ──────────────────────────────
--
-- red under: the Cooldown text FontGroup composed without `needs`, or not passed through
-- H.GrayWhile, or its skin companions left without the tail.
test("PF-14: the countdown's font block grays and says Needs Show cooldown text, the pair excepted", function()
    local block = { "cooldownTextFont", "cooldownTextSize", "cooldownTextFlags", "cooldownTextShadow",
        "cooldownTextFontFromSkin", "cooldownTextColorFromSkin", "cooldownTextShadowFromSkin" }
    with({ [I .. "showCooldownText"] = false }, function()
        for _, leaf in ipairs(block) do assertTrue(dimmed(I .. leaf), leaf .. " grays while the text is off") end
        assertFalse(dimmed(I .. "cooldownTextColor"), "the swatch is never grayed (options-ui-§17)")
        assertFalse(dimmed(I .. "useClassColorCooldownText"), "nor its Use class color")
    end)
    with({ [I .. "showCooldownText"] = true, [I .. "cooldownTextFontFromSkin"] = false }, function()
        assertFalse(dimmed(I .. "cooldownTextFont"), "the picker is live while the text shows and the skin's font is off")
        assertFalse(dimmed(I .. "cooldownTextSize"), "the size is live while the text shows")
    end)
    with({ [I .. "showCooldownText"] = true, [I .. "cooldownTextFontFromSkin"] = true }, function()
        assertTrue(dimmed(I .. "cooldownTextFont"), "the library's own rule still holds under Use the skin's font")
    end)
    for _, leaf in ipairs(block) do
        assertTrue(endsWith(tip(I .. leaf), " " .. L["Needs %s."]:format(L["Show cooldown text"])),
            leaf .. " ends with the Needs tail: " .. tip(I .. leaf))
    end
end)

-- ── PF-15: the charges offsets and the Charges font block need Show charges ───────────────────
--
-- red under: the charges offsets without a disabledIf or the tail, the Charges font block not
-- through H.GrayWhile, or its skin companions without the tail.
test("PF-15: the charges offsets and font block gray while Show charges is off, each with its tail", function()
    local rows = { "chargesOffsetX", "chargesOffsetY", "chargesFont", "chargesSize", "chargesFlags",
        "chargesShadow", "chargesFontFromSkin", "chargesColorFromSkin", "chargesShadowFromSkin" }
    with({ [I .. "showCharges"] = false }, function()
        for _, leaf in ipairs(rows) do assertTrue(dimmed(I .. leaf), leaf .. " grays while charges are off") end
        assertFalse(dimmed(I .. "chargesColor"), "the swatch is never grayed")
        assertFalse(dimmed(I .. "useClassColorCharges"), "nor its Use class color")
    end)
    with({ [I .. "showCharges"] = true }, function()
        assertFalse(dimmed(I .. "chargesOffsetX"), "the offsets are live while charges show")
        assertFalse(dimmed(I .. "chargesSize"), "the size is live while charges show")
    end)
    for _, leaf in ipairs(rows) do
        assertTrue(endsWith(tip(I .. leaf), " " .. L["Needs %s."]:format(L["Show charges"])),
            leaf .. " ends with Needs Show charges.: " .. tip(I .. leaf))
    end
end)

-- ── PF-16: Show tooltip on hover needs Lock frame ─────────────────────────────────────────────
--
-- red under: the row left live while the frames are unlocked, or its tail dropped.
test("PF-16: Show tooltip on hover grays while the frames are unlocked and names Lock frame", function()
    with({ locked = false }, function() assertTrue(dimmed(I .. "showTooltip"), "grayed while unlocked") end)
    with({ locked = true }, function() assertFalse(dimmed(I .. "showTooltip"), "live while locked") end)
    assertTrue(endsWith(tip(I .. "showTooltip"),
        " " .. L["Needs %s (%s)."]:format(L["Lock frame"], L["the General page > Master controls"])),
        tip(I .. "showTooltip"))
end)

-- ── PF-20: every Cast bar row grays while Enable cast bar is off ──────────────────────────────
--
-- red under: a Cast bar row (hand-written or composed, skin companions included) left live while
-- the bar is off, or a class-color pair grayed.
test("PF-20: every Cast bar row but Enable cast bar and the class-color pairs grays while the bar is off", function()
    local n = 0
    with({ [C .. "enabled"] = false }, function()
        for _, def in ipairs(NS.Settings.Helpers.SchemaForPanel("castbar", "target")) do
            if def.path ~= C .. "enabled" and def.unit == "target" then
                if def.classColorSource ~= nil then
                    assertFalse(dimmed(def.path), def.path .. " is half of a class-color pair and stays live")
                else
                    n = n + 1
                    assertTrue(dimmed(def.path), def.path .. " grays while Enable cast bar is off")
                end
            end
        end
    end)
    assertTrue(n >= 50, "the sweep reached " .. n .. " rows")
    with({ [C .. "enabled"] = true }, function()
        for _, leaf in ipairs({ "orientation", "showSpark", "holdAfterEnd", "height", "anchorMode",
            "showName", "showTime", "fontSize", "interruptible.barAlpha", "uninterruptible.borderShow" }) do
            assertFalse(dimmed(C .. leaf), leaf .. " is live while the bar is on")
        end
    end)
end)

-- ── PF-21: width and height under Auto-size to icon grid ──────────────────────────────────────
--
-- red under: the width or height slider live while Auto-size overrides it, or dimmed on the
-- other axis; or Auto-size's tooltip not naming the rows it overrides.
test("PF-21: Cast bar width grays under Auto-size while horizontal, height while vertical", function()
    with({ [C .. "autoSize"] = true, [C .. "orientation"] = "HORIZONTAL" }, function()
        assertTrue(dimmed(C .. "width"), "a horizontal auto-sized bar does not read its width")
        assertFalse(dimmed(C .. "height"), "but reads its height")
    end)
    with({ [C .. "autoSize"] = true, [C .. "orientation"] = "VERTICAL" }, function()
        assertFalse(dimmed(C .. "width"), "a vertical auto-sized bar reads its width")
        assertTrue(dimmed(C .. "height"), "and not its height")
    end)
    with({ [C .. "autoSize"] = false }, function()
        assertFalse(dimmed(C .. "width"), "width live without Auto-size")
        assertFalse(dimmed(C .. "height"), "height live without Auto-size")
    end)
    local t = tip(C .. "autoSize")
    assertTrue(t:find(L["Cast bar width (px)"], 1, true) ~= nil and t:find(L["Cast bar height (px)"], 1, true) ~= nil,
        "Auto-size's tooltip names both rows it overrides: " .. t)
end)

-- ── PF-23: Icon size needs an Icon position ───────────────────────────────────────────────────
--
-- red under: Icon size live while Icon position is Off.
test("PF-23: Icon size grays while Icon position is Off", function()
    with({ [C .. "iconPosition"] = "OFF" }, function() assertTrue(dimmed(C .. "iconSize"), "Off hides the icon") end)
    with({ [C .. "iconPosition"] = "LEFT" }, function() assertFalse(dimmed(C .. "iconSize"), "live at Left") end)
end)

-- ── PF-24: each text's placement needs its Show row ───────────────────────────────────────────
--
-- red under: a Spell name or Cast time placement row live while its text is off, or its tail
-- missing or after the Enable cast bar tail.
test("PF-24: each text's anchor, offsets and length gray while its Show row is off, tails in order", function()
    local name = { "namePosition", "nameOffsetX", "nameOffsetY", "nameTruncate" }
    local time = { "timeFormat", "timePosition", "timeOffsetX", "timeOffsetY" }
    with({ [C .. "showName"] = false, [C .. "showTime"] = true }, function()
        for _, leaf in ipairs(name) do assertTrue(dimmed(C .. leaf), leaf .. " grays without the spell name") end
        for _, leaf in ipairs(time) do assertFalse(dimmed(C .. leaf), leaf .. " stays live") end
    end)
    with({ [C .. "showName"] = true, [C .. "showTime"] = false }, function()
        for _, leaf in ipairs(time) do assertTrue(dimmed(C .. leaf), leaf .. " grays without the cast time") end
        for _, leaf in ipairs(name) do assertFalse(dimmed(C .. leaf), leaf .. " stays live") end
    end)
    local cb = L["Needs %s (%s)."]:format(L["Enable cast bar"], L["Cast bar > General"])
    for _, set in ipairs({ { name, L["Show spell name"] }, { time, L["Show cast time"] } }) do
        for _, leaf in ipairs(set[1]) do
            assertTrue(endsWith(tip(C .. leaf), " " .. L["Needs %s."]:format(set[2]) .. " " .. cb),
                leaf .. " closes with its own Needs, then Enable cast bar's: " .. tip(C .. leaf))
        end
    end
end)

-- ── PF-29: every Text label row grays while Show label is off ─────────────────────────────────
--
-- red under: a Text label row left live while the label is off, or the class-color pair grayed.
test("PF-29: every Text label row but Show label and the class-color pair grays while the label is off", function()
    local n = 0
    with({ [LB .. "show"] = false }, function()
        for _, def in ipairs(NS.Settings.Helpers.SchemaForPanel("label", "target")) do
            if def.path ~= LB .. "show" and def.unit == "target" then
                if def.classColorSource ~= nil then
                    assertFalse(dimmed(def.path), def.path .. " stays live (options-ui-§17)")
                else
                    n = n + 1
                    assertTrue(dimmed(def.path), def.path .. " grays while Show label is off")
                end
            end
        end
    end)
    assertTrue(n >= 15, "the sweep reached " .. n .. " rows")
    with({ [LB .. "show"] = true }, function()
        assertFalse(dimmed(LB .. "text"), "Label text is live while the label shows")
        assertFalse(dimmed(LB .. "style.offsetY"), "a placement row is live while the label shows")
    end)
end)

test("PF-29: a linked Focus's Label text follows Target's Show label, as the label itself does", function()
    -- red under: the predicate reading units.focus.label.show raw, which a linked Focus never draws by
    with({ ["units.focus.link"] = true, [LB .. "show"] = false, ["units.focus.label.show"] = true }, function()
        assertTrue(dimmed("units.focus.label.text"), "a linked Focus hides its label with Target's")
    end)
    with({ ["units.focus.link"] = true, [LB .. "show"] = true, ["units.focus.label.show"] = false }, function()
        assertFalse(dimmed("units.focus.label.text"), "and shows it with Target's")
    end)
end)
