-- tests/test_settings_review.lua — the fixes the 2026-12-25 settings panel review ruled in
-- (docs/settings-review/2026-12-25/findings.md, PIL-REV).
--
-- The review was read from code (options-ui-§35, v2.139.0): these cases pin what it found, row by
-- row. Dependent rows are grayed while their parent is off and carry the 'Needs ...' tail
-- (options-ui-§21, §32), a class-color pair is never grayed (options-ui-§17), and the library's own
-- dimming (a picker under its `<key>FromSkin` companion) still holds. A `red under:` line names the
-- change each case dies under.

local T = _G.KICKCD_TEST
local test, assertEqual, assertTrue, assertFalse =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse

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

-- ── PF-31: every host-written row says its default, before its tails ──────────────────────────
--
-- options-ui-§32: a tooltip says 'Default: <value>.' and then the fixed tails, Needs first. Host rows
-- are the ones written with `desc` (composed rows carry the library's `tooltip`, and their default
-- sentence is LibKa0s#168's, PF-32). The skin.* rows are drawn by the library's Skin tab, in its words,
-- and the Window tab's three rows are O.FadeRows', the library's words (options-ui-§24).
--
-- red under: a host row written without its Default sentence, or a Needs tail before it.
test("PF-31: every host-written row carries 'Default: <value>.', before any Needs tail", function()
    local missing, order, n = {}, {}, 0
    for _, row in ipairs(NS.Settings.Schema) do
        local path = tostring(row.path)
        if type(row.desc) == "string" and not path:find("^skin%.") and row.section ~= "window" then
            n = n + 1
            local d = row.desc:find("Default: ", 1, true)
            local needs = row.desc:find(" Needs ", 1, true)
            if not d then missing[#missing + 1] = path
            elseif needs and needs < d then order[#order + 1] = path end
        end
    end
    assertTrue(n >= 150, "the sweep reached " .. n .. " host rows")
    assertTrue(#missing == 0, "host rows with no Default sentence: " .. table.concat(missing, ", "))
    assertTrue(#order == 0, "host rows whose Needs tail comes before the default: " .. table.concat(order, ", "))
end)

-- ── the reworded rows, pinned by finding ───────────────────────────────────────────────────────
--
-- red under: any of these labels, readouts or sentences reverting to the words the review found.
test("PF-1: Master scale and Master opacity say the cast bars keep their own", function()
    local scale, alpha = Store.FindRow("scale"), Store.FindRow("alpha")
    assertTrue(endsWith(scale.tooltip, L["The cast bars keep their own Cast bar scale (Units > Cast bar > Size and position)."]), scale.tooltip)
    assertTrue(endsWith(alpha.tooltip, L["The cast bars keep their own Cast bar opacity (Units > Cast bar > Size and position)."]), alpha.tooltip)
end)

test("PF-3: Frame strata opens with the displays it sets, keeps the library's tiers and ends on its default", function()
    local t = tip("general.strata")
    assertEqual(t:sub(1, #L["Which layer the icon grids, cast bars and labels draw in, all three together. A higher layer draws over a lower one."]),
        L["Which layer the icon grids, cast bars and labels draw in, all three together. A higher layer draws over a lower one."])
    local lib = NS.Settings.Helpers.StrataTooltip and NS.Settings.Helpers.StrataTooltip(NS.Const.LAYERS.STRATA.CHOICES) or ""
    assertTrue(lib == "" or t:find(lib, 1, true) ~= nil, "the library's strata tooltip is kept whole (frame-layering-§1)")
    assertTrue(endsWith(t, " " .. L["Default: Medium."]), t)
end)

test("PF-6 to PF-12: the Icons rows read in the glossary's words, with percent readouts", function()
    local want = {
        [I .. "gap"] = L["Icon spacing (px)"],
        [I .. "zoom"] = L["Icon crop (%)"],
        [I .. "secondarySize"] = L["Secondary size (% of primary)"],
        [I .. "secondaryOffsetY"] = L["Y offset (px)"],
        [I .. "cooldownTint"] = L["Cooldown color"],
    }
    for path, label in pairs(want) do assertEqual(Store.FindRow(path).label, label, path) end
    for _, leaf in ipairs({ "zoom", "secondarySize", "readyAlpha", "cooldownAlpha" }) do
        assertTrue(Store.FindRow(I .. leaf).isPercent == true, leaf .. " reads as a percent")
    end
    assertTrue(tip(I .. "secondaryOffsetY"):find("down", 1, true) ~= nil, "the inverted sign moved to the tooltip")
    assertFalse(tip(I .. "readyAlpha"):find("alpha", 1, true) ~= nil, "no 'alpha' in an opacity tooltip")
    assertEqual(Store.FindRow(I .. "zoom").default, 0.10, "the stored fraction is unchanged")
end)

test("PF-13: Suppress GCD swipe and text says it reads the cooldown's whole length", function()
    assertTrue(tip(I .. "suppressGCDSwipe"):find("1.6 seconds long or shorter", 1, true) ~= nil, tip(I .. "suppressGCDSwipe"))
end)

test("PF-18: the glow's line length and lap rates carry their units", function()
    assertEqual(Store.FindRow(I .. "primaryGlowPixelLength").label, L["Primary length (px, 0 = automatic)"])
    assertEqual(Store.FindRow(I .. "secondaryGlowPixelLength").label, L["Secondary length (px, 0 = automatic)"])
    assertEqual(Store.FindRow(I .. "primaryGlowPixelFrequency").label, L["Primary frequency (laps per second)"])
    assertEqual(Store.FindRow(I .. "secondaryGlowAutocastFrequency").label, L["Secondary frequency (laps per second)"])
end)

test("PF-22, PF-25, PF-26: the cast bar's anchor points and the spell name's length", function()
    assertEqual(Store.FindRow(C .. "anchorPoint").label, L["Icon anchor point"])
    assertEqual(Store.FindRow(C .. "castbarPoint").label, L["Cast bar anchor point"])
    assertEqual(Store.FindRow(C .. "namePosition").label, L["Anchor point"])
    assertEqual(Store.FindRow(C .. "timePosition").label, L["Anchor point"])
    assertEqual(Store.FindRow(C .. "nameTruncate").label, L["Maximum characters (0 = no limit)"])
    assertFalse(tip(C .. "anchorPoint"):find("only used when", 1, true) ~= nil, "no state the player never sees")
end)

test("PF-30: the label's two alignments say what they line up", function()
    assertTrue(tip(LB .. "style.justifyH"):find("Which side of the label", 1, true) == 1, tip(LB .. "style.justifyH"))
    assertTrue(tip(LB .. "style.justifyV"):find("Which edge of the label", 1, true) == 1, tip(LB .. "style.justifyV"))
end)

-- ── The 2026-12-30 settings review (docs/settings/2026-12-30/) ────────────────────────────────

-- red under: Const.GLOW_KNOBS' AutocastFrequency back at a step of 0.05, whose stops skip its
-- default of 0.125, or any later number row whose default sits between two of its own stops.
test("SR-1: every slider can be dragged back to its own default", function()
    for _, unit in ipairs({ "target", "focus" }) do
        for _, slot in ipairs({ "primary", "secondary" }) do
            local row = Store.FindRow("units." .. unit .. ".icons." .. slot .. "GlowAutocastFrequency")
            assertEqual(row.step, 0.025)
            assertEqual(row.default, 0.125, "the default is unchanged")
            assertEqual(row.min, 0.05, "the range is unchanged")
            assertEqual(row.max, 2, "the range is unchanged")
        end
    end
    local seen = 0
    for _, row in ipairs(NS.Settings.Schema) do
        if row.type == "number" and row.step and row.step > 0 and row.min and type(row.default) == "number" then
            local stops = (row.default - row.min) / row.step
            assertTrue(math.abs(stops - math.floor(stops + 0.5)) < 1e-6, row.path .. "'s default is off its own steps")
            seen = seen + 1
        end
    end
    assertTrue(seen > 100, "the number rows were walked, saw " .. seen)
end)

-- red under: either label back at "Hold after a cast ends (seconds, 0 = hide at once)", 50
-- characters, or any row label in the schema grown past the budget of options-ui-§35.
test("SR-2: the cast bar's hold row fits the label budget, and so does every other row", function()
    for _, unit in ipairs({ "target", "focus" }) do
        assertEqual(Store.FindRow("units." .. unit .. ".castbar.holdAfterEnd").label,
            L["Hold after a cast (seconds, 0 = off)"])
    end
    for _, row in ipairs(NS.Settings.Schema) do
        -- Characters, not bytes: count every byte that does not continue a UTF-8 sequence.
        local _, chars = tostring(row.label or ""):gsub("[^\128-\191]", "")
        assertTrue(chars <= 40, row.path .. "'s label is " .. chars .. " characters: " .. tostring(row.label))
    end
end)

-- red under: the tooltip back at "Show this unit's cast bar.", which does not say what stops.
test("SR-3: Enable cast bar says what stops while it is off", function()
    for _, unit in ipairs({ "target", "focus" }) do
        assertEqual(tip("units." .. unit .. ".castbar.enabled"),
            L["Turn this unit's cast bar on. While it is off, no bar is drawn and the other Cast bar settings do nothing. Default: on."])
    end
end)

-- red under: any of the three tooltips or the middle label back at the programmer's word "widget".
test("SR-4: the label's attach and anchor rows name the display it is pinned to", function()
    for _, unit in ipairs({ "target", "focus" }) do
        local S = "units." .. unit .. ".label.style."
        assertEqual(Store.FindRow(S .. "attach").label, L["Attach to"])
        assertEqual(Store.FindRow(S .. "relPoint").label, L["Attached display anchor point"])
        assertEqual(Store.FindRow(S .. "point").label, L["Label anchor point"])
        for leaf, want in pairs({
            attach   = L["Which display the label is attached to, the icon grid or the cast bar. Default: Icon grid."],
            relPoint = L["The point of the display chosen in Attach to that the label is pinned to. Default: Top."],
            point    = L["The point of the label pinned to that display. Default: Bottom."],
        }) do
            assertTrue(tip(S .. leaf):find(want, 1, true) == 1, leaf .. " reads: " .. tip(S .. leaf))
        end
    end
    for _, row in ipairs(NS.Settings.Schema) do
        local words = (tostring(row.label or "") .. " " .. tostring(row.desc or row.tooltip or "")):lower()
        assertFalse(words:find("widget", 1, true) ~= nil, row.path .. " says 'widget' to a player")
    end
end)

-- ── The 2026-12-31 settings review, second pass (docs/settings/2026-12-31-2/) ─────────────────

-- red under: any Ready glow row but the triggers without its own slot's tail, the other slot's
-- trigger named instead, or a tail before the default sentence. Never is the default trigger, so on a
-- new profile the knobs are gray with their style already picked.
test("Ready glow: every row under a trigger ends by naming its own slot's trigger", function()
    for _, unit in ipairs({ "target", "focus" }) do
        local prefix = "units." .. unit .. ".icons."
        local seen = { primary = 0, secondary = 0 }
        for _, row in ipairs(NS.Settings.Schema) do
            local path = tostring(row.path)
            if row.group == L["Ready glow"] and path:sub(1, #prefix) == prefix
                and not path:find("GlowTrigger$") then
                local slot = path:lower():find("secondary", 1, true) and "secondary" or "primary"
                local trigger = L[slot == "primary" and "Primary glow trigger" or "Secondary glow trigger"]
                local t = tip(path)
                assertTrue(endsWith(t, " " .. L["Needs %s."]:format(trigger)), path .. " reads: " .. t)
                assertFalse(t:find("Not read while " .. trigger, 1, true) ~= nil, path .. " says it one way only")
                seen[slot] = seen[slot] + 1
            end
        end
        -- The style, the color with its two companions, and the thirteen knobs.
        assertEqual(seen.primary, 17, unit .. "'s primary rows")
        assertEqual(seen.secondary, 17, unit .. "'s secondary rows")
    end
    assertEqual(tip(I .. "primaryGlowPixelLines"),
        "Number of lines running around the icon. Pixel style only. Default: 8. Needs Primary glow trigger.")
end)
