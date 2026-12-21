-- settings/Spells_Header.lua
--
-- The Spells page's chrome-block builders, peeled out of settings/Spells.lua (#28,
-- layout-§1), mirroring settings/Spells_Rows.lua: the class display name, color
-- and icon, the spec icon cache, the merged spec entries, and buildSpellsHeader
-- (the Specialization picker and the add box). Publishes Spells.BuildHeader,
-- which the page's renderRows calls at render time, never at file load, plus the
-- TitleCaseToken / ClassDisplayName test exports.
--
-- The page's own file-locals the builder used reach it through
-- Spells.__headerDeps, which settings/Spells.lua fills at its file end, read at
-- CALL time through the forwarders below. Its mutable state is never copied: the
-- selection is read through Spells:GetSelection and written through
-- deps().setSelection. The widgets it draws are children of the library's band
-- group and are released by the library. The only load order this file needs is
-- its TOC line's: after settings/Spells.lua, whose Spells table it takes as a
-- file-scope upvalue.

local _, NS = ...

local L      = NS.L      or setmetatable({}, { __index = function(_, k) return k end })

local Spells = NS.Settings.SpellsPanel

-- Forwarders onto the page's file-locals, rebound under their old names so the
-- moved code below reads as it did in place.
local function deps() return Spells.__headerDeps end
local function sortedKeys(t) return deps().sortedKeys(t) end
local function specOrder(classFile) return deps().specOrder(classFile) end
local function currentSpellIds(...) return deps().currentSpellIds(...) end
local function addFromBox(...) return deps().addFromBox(...) end
local function currentItemIds(...) return deps().currentItemIds(...) end
local function addItemFromBox(...) return deps().addItemFromBox(...) end

-- Title-cases a SCREAMING_TOKEN like "DEATHKNIGHT" or "BLOOD" into "Deathknight"
-- / "Blood". Splits compound class tokens that appear glued together
-- ("DEATHKNIGHT" -> "Death Knight", "DEMONHUNTER" -> "Demon Hunter") so the
-- merged dropdown reads naturally.
local CLASS_DISPLAY_OVERRIDES = {
    DEATHKNIGHT = "Death Knight",
    DEMONHUNTER = "Demon Hunter",
}

local function titleCaseToken(token)
    if not token then return "" end
    local s = token:lower():gsub("^%l", string.upper)
    return s
end

local function classDisplayName(classFile)
    if CLASS_DISPLAY_OVERRIDES[classFile] then return CLASS_DISPLAY_OVERRIDES[classFile] end
    if LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[classFile] then
        return LOCALIZED_CLASS_NAMES_MALE[classFile]
    end
    return titleCaseToken(classFile)
end

local function classColorHex(classFile)
    local c = RAID_CLASS_COLORS and RAID_CLASS_COLORS[classFile]
    if not c then return "ffffffff" end
    if c.colorStr then return c.colorStr end
    return ("ff%02x%02x%02x"):format(
        math.floor((c.r or 1) * 255 + 0.5),
        math.floor((c.g or 1) * 255 + 0.5),
        math.floor((c.b or 1) * 255 + 0.5))
end

-- The icon rule's inline arm (R5-ICON; LibKa0s docs/api/README.md, "Icon art: the rule"): Blizzard
-- icon art in |T markup is cropped to 5..59 of its 64 a side, the 0.078 the library's W.IconText
-- writes. Markup takes no edge. The class atlas, when the client has one, is exempt.
local ICON_CROP = ":64:64:5:59:5:59"

local function classIconMarkup(classFile)
    if CreateAtlasMarkup then
        local atlas = "classicon-" .. classFile:lower()
        local ok, markup = pcall(CreateAtlasMarkup, atlas, 16, 16)
        if ok and markup then return markup end
    end
    return ("|TInterface\\Icons\\ClassIcon_%s:16:16:0:0" .. ICON_CROP .. "|t"):format(classFile:lower())
end

-- [classFile] = { [specID] = iconFileID }. Built lazily from
-- GetSpecializationInfoForClassID, which hands back the specID directly --
-- no name round-trip, so nothing here depends on the client's locale. Both
-- spec reads go through NS.Compat (MKF-KC-04): the bare count global is a
-- deprecated alias WoW Forever does not load.
local specIconCache

local function buildSpecIconCache()
    local cache = {}
    local Compat = NS.Compat
    if not (GetNumClasses and GetClassInfo and Compat) then
        return cache
    end
    -- Compat.ClassIDs (MKF-KC-13): the count loop on Retail, GetAllClassIDs on WoW Forever.
    for _, classID in ipairs(Compat.ClassIDs()) do
        local _, classFile = GetClassInfo(classID)
        if classFile then
            cache[classFile] = {}
            local nSpecs = Compat.GetNumSpecializationsForClassID(classID)
            for i = 1, nSpecs do
                local specID, _, _, icon = Compat.GetSpecializationInfoForClassID(classID, i)
                if specID and icon then
                    cache[classFile][specID] = icon
                end
            end
        end
    end
    return cache
end

local function specIconMarkup(classFile, specID)
    if not specIconCache then specIconCache = buildSpecIconCache() end
    local byClass = specIconCache[classFile]
    local icon = byClass and byClass[specID]
    if icon then
        return ("|T%s:16:16:0:0" .. ICON_CROP .. "|t"):format(tostring(icon))
    end
    return ""
end

-- WoW Forever has one spec per class, named for the class and carrying no icon, so a picker row
-- there is the class alone: its icon and its name, once (MKF-KC-13). Retail's rows are as before.
local function onForever()
    return NS.Util.OneSpecPerClass()
end

local function entryLabel(classFile, specID, cIcon, hex, className)
    if onForever() then return ("%s |c%s%s|r"):format(cIcon, hex, className) end
    -- The dropdown VALUE carries the numeric specID (locale-free);
    -- the LABEL is the spec's name in the player's own language, so
    -- a French user reads "Élémentaire" while the key stays 262.
    local specName = NS.Util.SpecDisplayName(specID)
    local sIcon    = specIconMarkup(classFile, specID)
    return ("%s %s |c%s%s %s|r"):format(cIcon, sIcon, hex, className, specName)
end

local function buildSpecEntries()
    local entries = {}
    -- The running client's lists (core/Database.lua): Forever's nine on WoW Forever.
    local source = NS.Database.DefaultSpells()
    if type(source) ~= "table" then return entries end

    local classOrder = sortedKeys(source)
    for _, classFile in ipairs(classOrder) do
        local hex       = classColorHex(classFile)
        local cIcon     = classIconMarkup(classFile)
        local className = classDisplayName(classFile)
        for _, specID in ipairs(specOrder(classFile)) do
            local label = entryLabel(classFile, specID, cIcon, hex, className)
            entries[#entries + 1] = {
                value     = classFile .. "/" .. specID,
                label     = label,
                classFile = classFile,
                specID    = specID,
            }
        end
    end
    return entries
end

--- The page-wide chrome block's contents: which spec is being edited, and the
--- act of adding a spell to it (options-ui-§14).
---
--- IT IS DRAWN ABOVE THE STRIP, not in the scroll, and that is the rule rather
--- than a preference: choosing which thing the page edits and creating a new one
--- both apply to every tab, so a control for either that sits under one tab
--- reads as belonging to that tab and vanishes the moment the reader clicks a
--- different one. `group` is the AceGUI SimpleGroup H.PageHeader hands over with
--- `layout = "List"` (LibKa0s v1.130.0, OptionsHeader minor 2, LG-06): the library
--- parents it to the band, shows it (AceGUI's pool can hand one back hidden),
--- sizes it, re-flows it on a resize and releases it one render late, so a
--- re-render the picker's own callback starts never pools the picker under it.
--- Everything drawn here is the group's child, and nothing is the page's to release.
local function buildSpellsHeader(AceGUI, headerCtx, group)
    local H = NS.Settings and NS.Settings.Helpers
    -- No group without AceGUI, and then the page draws its AceGUI-missing line instead.
    if not group then return end
    local selectedClass, selectedSpec = Spells:GetSelection()

    local entries = buildSpecEntries()
    local items, order = {}, {}
    for i, e in ipairs(entries) do
        items[e.value] = e.label
        order[i]       = e.value
    end

    local specDD = Spells.Acquire(AceGUI, "Dropdown")
    specDD:SetLabel(Spells.PickerLabel())
    specDD:SetList(items, order)
    if selectedClass and selectedSpec then
        specDD:SetValue(selectedClass .. "/" .. selectedSpec)
    end
    specDD:SetCallback("OnValueChanged", function(_, _, value)
        local classFile, specID = value:match("^([^/]+)/(%d+)$")
        if classFile and specID then
            deps().setSelection(classFile, tonumber(specID))
            Spells:RefreshRows()
        end
    end)
    -- THE PICKER SHARES ITS ROW WITH THE ADD BOX'S TYPE (KickCD#5): Spell or Item. Two labeled
    -- dropdowns are one height (AceGUI's SetLabel sets 40 on both), so side by side they line up
    -- caption to caption and box to box, and the band stays two rows (the options-ui-§14 deviation
    -- in docs/ARCHITECTURE.md is unchanged). The Type changes what the box below resolves and adds;
    -- the page re-renders so the box is rebuilt for the new kind.
    local pickRow = Spells.Acquire(AceGUI, "SimpleGroup")
    pickRow:SetLayout("Flow")
    pickRow:SetFullWidth(true)
    specDD:SetRelativeWidth(0.72)
    pickRow:AddChild(specDD)
    local typeDD = Spells.Acquire(AceGUI, "Dropdown")
    typeDD:SetLabel(L["Add type"])
    typeDD:SetList({ spell = L["Spell"], item = L["Item"] }, { "spell", "item" })
    typeDD:SetValue(deps().getAddKind())
    typeDD:SetRelativeWidth(0.26)
    typeDD:SetCallback("OnValueChanged", function(_, _, value)
        deps().setAddKind(value)
        -- The band alone: the rows do not change with the add kind (the 2026-12-19 perf run, fix 2).
        Spells:RefreshBand()
    end)
    if H and H.AttachTooltip then
        H.AttachTooltip(typeDD, L["Add type"],
            L["Whether the box below adds a spell or an item (a trinket, a potion, a healthstone). Items track your own cooldown only, never a party member's. /kcd sim start item shows one in a made-up fight."])
    end
    pickRow:AddChild(typeDD)
    group:AddChild(pickRow)

    -- THE LIBRARY'S ADD CONTROL, where a Button and a StaticPopup used to be. What the popup
    -- could not do, and this does: resolve a typed NAME through the client, take a shift-clicked
    -- spell link, suggest as the player types (the spellbook, plus the ids this spec already
    -- lists), tell two spells of one name apart by rank, and answer a bad entry on a status line
    -- under the box instead of a chat line behind the dialog.
    --
    -- STACKED UNDER THE PICKER, NOT BESIDE IT (owner, from the live panel, 2026-09-22). Side by
    -- side, the two blocks could not be made to line up: each is a caption over a control, and the
    -- two controls are different heights, so aligning the captions left the controls off and
    -- aligning the controls left the captions off. Stacking removes the question -- each block
    -- owns a full row and has nothing to line up with -- and it gives the box the whole width,
    -- which is what a box for typing names wants anyway. The band pays one more row for it.
    --
    -- The gap between the rows is a spacer because List adds none of its own (AceGUI-3.0.lua's
    -- "List" layout); HEADER_ROW_GAP is the term settings/Spells.lua's band height sum names.
    -- O.IdInput ends in `group:AddChild(row)`, so the add row lands third.
    H.AddSpacer(group, deps().HEADER_ROW_GAP)

    -- Item mode (KickCD#5): the library's own item kind, the bags as its suggestion source and the
    -- item tooltip, plus the items this spec already lists. No Cooldown Manager tag: that gate is
    -- about spells.
    if deps().getAddKind() == "item" then
        H.IdInput(headerCtx, group, {
            kind       = "item",
            label      = L["Add an item"],
            tooltip    = L["Type an item id or a name and pick from the list, or shift-click an item link into the box, then press Enter or Add. Items track your own cooldown only, never a party member's."],
            strings    = deps().ITEM_ADD_STRINGS,
            candidates = currentItemIds,
            onAdd      = addItemFromBox,
        })
        return
    end

    H.IdInput(headerCtx, group, {
        -- THE LIBRARY'S OWN SPELL KIND, by name rather than a host table. A named kind needs no
        -- `base` because it IS the base: it comes with the spellbook as its suggestion source, the
        -- rank rows that tell two spells of one name apart, the client tooltip, and the name
        -- lookup. A host table would have to declare `base = "spell"` to get any of that back, and
        -- this page needs nothing a host table is for.
        kind       = "spell",
        -- WARN BEFORE THE CLICK. The Cooldown Manager refusal below fires at the ADD, in chat --
        -- correct, but after the player has chosen. This marks the row while they are still
        -- choosing. It works here precisely because the spells in question ARE in the spellbook,
        -- so they appear as suggestions; the same tag on a page whose ids are typed as digits
        -- would cover almost nothing.
        suggestTag = Spells.SuggestTag,
        label      = L["Add a spell"],
        tooltip    = L["Type a spell id or a name and pick from the list, or shift-click a spell link into the box, then press Enter or Add."],
        strings    = deps().ADD_STRINGS,
        -- What this spec already lists, so a player retyping a spell they disabled sees it
        -- offered rather than hunting the id. The spellbook comes with `kind = "spell"` and is
        -- not repeated here.
        candidates = currentSpellIds,
        onAdd      = addFromBox,
    })
end

--- The picker's caption: "Class" on WoW Forever, where a class has one list (MKF-KC-13), "Class and
--- specialization" everywhere else.
function Spells.PickerLabel()
    if onForever() then return L["Class"] end
    return L["Class and specialization"]
end

Spells.BuildHeader       = buildSpellsHeader
Spells.SpecEntries       = buildSpecEntries
Spells.TitleCaseToken    = titleCaseToken
Spells.ClassDisplayName  = classDisplayName
