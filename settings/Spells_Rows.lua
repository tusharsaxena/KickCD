-- settings/Spells_Rows.lua
--
-- The Spells page's AceGUI row builders, peeled out of settings/Spells.lua
-- (layout-§1) so the page file sits back down in the 1000-1500 band. The move
-- is mechanical: every body and every comment below reads as it did in place.
-- Publishes Spells.BuildRow and Spells.ROW_HEIGHT on NS.Settings.SpellsPanel;
-- the page reads both at render time, never at file load.
--
-- The page's own file-locals the builders used (writer, commitSoon,
-- getSpellName, getSpellIcon, categoryList) reach them through
-- Spells.__rowDeps, which settings/Spells.lua fills at its file end. Each is
-- read at CALL time through the thin forwarders below, so the only order this
-- file needs is the one its TOC line states: after settings/Spells.lua, whose
-- Spells table it takes as a file-scope upvalue.

local _, NS = ...

local L      = NS.L      or setmetatable({}, { __index = function(_, k) return k end })
local Compat = NS.Compat or {}

local Spells = NS.Settings.SpellsPanel

-- Forwarders onto the page's file-locals, rebound under their old names so the
-- moved code below reads exactly as it did in place.
local function deps() return Spells.__rowDeps end
local function writer(verb, ...) return deps().writer(verb, ...) end
local function commitSoon() return deps().commitSoon() end
-- An edit the row has already drawn (settings/Spells.lua's commitInPlace): no page rebuild.
local function commitInPlace() return deps().commitInPlace() end
local function getSpellName(id) return deps().getSpellName(id) end
local function getSpellIcon(id) return deps().getSpellIcon(id) end
local function categoryList() return deps().categoryList() end
-- The key every writer verb takes for a row: its spellID, or "item:N" for an item row (core/Items.lua,
-- KickCD#5).
local function keyOf(entry) return NS.Items.EntryKey(entry) end

-- The item rows drawn before the client had loaded the item's name ("#item:N"), as `{ label, key }`:
-- the page keeps its tree across a hide (the 2026-12-19 perf run's fix 4), so the next show names
-- them in place (Spells.NameRows). Spells resolve in the same frame and never land here. Cleared with
-- the glyph records (Spells.ForgetRowState, below).
local unnamed = {}

-- Status-glyph textures for the "known to the player?" indicator on each
-- row. Matches the In-bags / Not-in-bags glyphs ConsumableMaster uses
-- (Interface\RaidFrame\ReadyCheck-Ready / -NotReady) so the visual
-- vocabulary is consistent across the user's addons. That is the stock look:
-- with the Scope's Ignore settings panel cleared the glyph is the Ka0s tick or
-- cross in the skin's sem.good or sem.bad (Spells.StatusGlyphMark, cause L6). The
-- color says known or not, so it keeps its meaning under every skin.
local SPELL_KNOWN_ICON     = [[Interface\RaidFrame\ReadyCheck-Ready]]
local SPELL_NOT_KNOWN_ICON = [[Interface\RaidFrame\ReadyCheck-NotReady]]

-- ---------------------------------------------------------------------------
-- AceGUI rows
-- ---------------------------------------------------------------------------

--- Line an Icon's ART up with the other controls in its row, not its FRAME.
---
--- AceGUI's Flow stacks a row's children on one alignment line: each child is placed so that
--- `child.alignoffset` -- or half its frame height when it names none -- lands on that line
--- (AceGUI-3.0.lua's Flow layout). For a CheckBox that is the right answer, because its art fills
--- its frame from the top (`checkbg:SetPoint("TOPLEFT")` at the frame's own height), so half the
--- frame IS the middle of the art.
---
--- An Icon is different, and it is the difference that made these rows look crooked: its texture is
--- hung 5px below the frame's top (`image:SetPoint("TOP", 0, -5)`, libs/AceGUI-3.0/widgets/AceGUIWidget-Icon.lua)
--- and is SMALLER than the frame, so the art's middle sits at `5 + art/2` -- 15 in a 24px frame
--- carrying 20px of art, where the frame's own middle is 12. Every Icon in the row therefore rode
--- three pixels lower than the checkbox and the dropdown beside it.
---
--- Naming that point as the alignoffset puts the ART on the line instead of the frame. It changes
--- no size, so nothing has to fit a taller row: the library's own rule for this is a frame of
--- art + 10, which would want 30px in a 28px row.
local function alignIconArt(widget, artHeight)
    widget.alignoffset = 5 + artHeight / 2
    return widget
end

-- Builds a row action button (today only Remove) as an AceGUI Icon widget, so
-- the row matches the other Ka0s list editors' iconography rather than a text
-- "X". opts.image is a texture path -- normally a LibKa0s catalog mark through
-- NS.Icon -- and wins when given. opts.atlas is a Blizzard atlas drawn through
-- the inner texture's SetAtlas, for the degraded install only, where NS.Icon
-- answers nil (library-stack-§8, AP #63). opts.tint {r, g, b} colors the
-- button's art: catalog marks are white in the alpha and carry no color of
-- their own. Every button is enabled: the gray "disabled" arm this builder
-- carried had no caller and is gone rather than given a token (D7).
local WHITE = { 1, 1, 1 }

-- A row's own hint (the Remove button, the known glyph) titled in the skin's
-- tooltip title color: gtip.title, NORMAL_FONT_COLOR on Ka0s Default, which is
-- the color GameTooltip:SetText draws a line it is handed no color for (X8,
-- D5). The frame stays Blizzard's (skinning-§7). Read at hover time, so a skin
-- switch reaches the next hover.
local function showHint(owner, text)
    GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
    GameTooltip:SetText(text, NS.SkinColor("gtip.title"))
    GameTooltip:Show()
end

local function makeRowIconBtn(AceGUI, opts)
    local btn = Spells.Acquire(AceGUI, "Icon")
    alignIconArt(btn, 22)
    btn:SetImageSize(22, 22)
    btn:SetWidth(30)
    btn:SetHeight(26)
    if opts.image then
        btn:SetImage(opts.image)
    elseif opts.atlas and btn.image and btn.image.SetAtlas then
        btn.image:SetAtlas(opts.atlas)
    end
    if btn.image then
        if btn.image.SetDesaturated then btn.image:SetDesaturated(false) end
        local tint = opts.tint or WHITE
        if btn.image.SetVertexColor then btn.image:SetVertexColor(tint[1], tint[2], tint[3]) end
    end
    btn:SetCallback("OnClick", opts.onClick)
    if opts.tooltip then
        btn:SetCallback("OnEnter", function(widget) showHint(widget.frame, opts.tooltip) end)
        btn:SetCallback("OnLeave", function() GameTooltip:Hide() end)
    end
    return btn
end

-- One builder per row widget, below. buildRow itself then reads as the column
-- order it renders — and AddChild ORDER *is* that column order, spacer
-- included, so the sequence of calls at the bottom is the layout.

-- THE ICON RULE (R5-ICON of Ka0sAddonsCommonTasks docs/2026-11-03-SMOKE_ROUND5; LibKa0s
-- docs/api/README.md, "Icon art: the rule"). A spell icon on a settings page is cropped by the
-- library's ICON_CROP (0.08, the owner's R10 of 2026-12-21, which replaced R5-ICON's 0.07) a side
-- and edged 1 px in the skin's icon.outline. The crop rides in SetImage's own texcoords, which
-- AceGUI's Icon resets to 0..1 on its next SetImage, so the pooled widget needs no undo. The edge is
-- NOT recorded on `icon.image`: AceGUI pools that Texture across every addon and never hides it, so
-- an edge there would outlive the row. It hangs on a plain frame of this file's own, laid over the
-- image while the row is drawn and handed back on the widget's release, as LibKa0s's O.IdList does.
-- Only while the settings pages wear the skin: under "Ignore settings panel" the page stays stock.
local SPELL_ICON_CROP = { NS.ICON_CROP, 1 - NS.ICON_CROP, NS.ICON_CROP, 1 - NS.ICON_CROP }
local SPELL_ICON_EDGE = { fromSkin = true, zoom = false }
local iconEdges = {}

local function spellIconEdgeBack(w)
    local e = w.__kcdIconEdge
    if not e then return end
    w.__kcdIconEdge = nil
    e:Hide()
    e:ClearAllPoints()
    iconEdges[#iconEdges + 1] = e
end

--- Lay this file's edge frame over a row icon's art. Answers the frame, or nil when the page is
--- stock or the widget has no Texture to edge.
function Spells.SpellIconEdge(icon)
    local tex = icon.image
    if type(tex) ~= "table" or type(tex.GetObjectType) ~= "function" then return nil end
    if not NS.SkinPanelPainted() then return nil end
    -- Popped by hand: the page's guard reads a table.remove here as a spell-list write.
    local e = iconEdges[#iconEdges]
    if e then iconEdges[#iconEdges] = nil else e = CreateFrame("Frame") end
    e:SetParent(icon.frame)
    e:ClearAllPoints()
    e:SetAllPoints(tex)
    e:Show()
    NS.Skin.IconBorder(e, SPELL_ICON_EDGE)
    icon.__kcdIconEdge = e
    NS.SkinOnRelease(icon, spellIconEdgeBack)
    return e
end

-- The spell icon, plus the two tooltip closures the name label reuses so
-- hovering either one shows the same spell tooltip.
local function rowSpellIcon(AceGUI, entry)
    local icon = Spells.Acquire(AceGUI, "Icon")
    icon:SetImage(getSpellIcon(keyOf(entry)) or 134400, unpack(SPELL_ICON_CROP))
    Spells.SpellIconEdge(icon)
    alignIconArt(icon, 20)
    icon:SetImageSize(20, 20)
    icon:SetWidth(28)
    icon:SetHeight(24)
    icon:SetCallback("OnClick", function() end)
    if icon.image and icon.image.SetDesaturated then
        icon.image:SetDesaturated(entry.enabled == false)
    end
    local function showSpellTooltip(widget)
        local itemID = type(entry.itemID) == "number" and entry.itemID
        if not (entry.spellID or itemID) then return end
        GameTooltip:SetOwner(widget.frame, "ANCHOR_RIGHT")
        if itemID then
            NS.Items.SetTooltip(GameTooltip, itemID)
        else
            GameTooltip:SetSpellByID(NS.SpellRanks.Resolve(entry.spellID))
        end
        GameTooltip:Show()
    end
    local function hideSpellTooltip() GameTooltip:Hide() end
    icon:SetCallback("OnEnter", showSpellTooltip)
    icon:SetCallback("OnLeave", hideSpellTooltip)
    return icon, showSpellTooltip, hideSpellTooltip
end

-- An InteractiveLabel, not a Label with hooks on its frame: AceGUI pools that
-- frame process-wide and a hook cannot be taken off, so the hooks the name
-- used to lay on label.frame followed the frame into other addons' panels as a
-- stray KickCD spell tooltip and a label that ate clicks (KICKCD-R-02). Widget
-- callbacks are cleared by Release.
local function rowNameLabel(AceGUI, entry, showSpellTooltip, hideSpellTooltip)
    local label = Spells.Acquire(AceGUI, "InteractiveLabel")
    local key = keyOf(entry)
    local name = getSpellName(key)
    if not name and type(entry.itemID) == "number" then unnamed[#unnamed + 1] = { label = label, key = key } end
    label:SetText(name or ("#" .. tostring(key)))
    -- Was 190 (trimmed from 220 to make room for the known/unknown
    -- status glyph). Bumped 25% to 238 to take advantage of the empty
    -- space on the right of each row — long spell names like
    -- "Counterspell" or "Shockwave (talented)" no longer truncate.
    label:SetWidth(238)
    -- No hover highlight: the name is not a button.
    label:SetHighlight(nil)
    label:SetCallback("OnEnter", function(w) showSpellTooltip(w) end)
    label:SetCallback("OnLeave", hideSpellTooltip)
    return label
end

-- The enable checkbox. It desaturates the icon it was handed, which is why the
-- icon has to be built first.
local function rowEnableCheck(AceGUI, entry, icon)
    local check = Spells.Acquire(AceGUI, "CheckBox")
    check:SetLabel("")
    check:SetValue(entry.enabled ~= false)
    check:SetWidth(40)
    check:SetCallback("OnValueChanged", function(_, _, value)
        writer("SetSpellEnabled", keyOf(entry), value)
        if icon.image and icon.image.SetDesaturated then
            icon.image:SetDesaturated(not value)
        end
        commitInPlace()
    end)
    return check
end

-- "Known to the player?" status glyph. Reads Compat.IsSpellAvailable
-- (the same predicate IconGrid:BuildActiveList and Cooldowns:PollSpell
-- use to decide whether to render the spell), so the green check ↔
-- red X toggle is the user-facing reflection of "this row will / will
-- not appear on the icon grid right now."
--
-- The check is global to the logged-in player, not scoped to the
-- selected (class, spec) in the dropdown — so when the user is
-- browsing another class's spec list, every spell will read as red,
-- which is the correct fact ("you can't cast any of these"). The
-- glyph is informational only; it doesn't gate enable/disable.
---
--- The mark lives on a texture of AceGUI's shared pool, so the release takes it off the skin's
--- replay and gives the tint back. Answers true when a texture took it. `remark` is an in-place
--- update of a glyph already marked (Spells.RefreshGlyphs): its release hook is already chained,
--- and a second would run twice.
function Spells.StatusGlyphMark(statusIcon, known, remark)
    local tex = statusIcon.image
    if not tex then return false end
    local stockArt = known and SPELL_KNOWN_ICON or SPELL_NOT_KNOWN_ICON
    NS.Skin.Mark(tex, {
        art   = NS.Icon and NS.Icon(known and "confirm" or "close") or nil,
        token = known and "sem.good" or "sem.bad",
        panel = true,
        stock = function(t) t:SetTexture(stockArt) end,
    })
    if remark then return true end
    NS.SkinOnRelease(statusIcon, function(w)
        NS.SkinForget(tex)
        if w.image and w.image.SetVertexColor then w.image:SetVertexColor(1, 1, 1, 1) end
    end)
    return true
end

--- Whether the row's spell is known: the resolver's availability (core/SpellRanks.lua, MKF-KC-09),
--- so on WoW Forever a row whose rank 2 alone is known reads known, and Feral Charge reads known in
--- every form.
--- @return boolean
function Spells.RowKnown(entry)
    -- An item row reads "known" while the player has it, carried or equipped (KickCD#5): the same
    -- question the icon grid asks before it draws the item.
    if type(entry.itemID) == "number" then return NS.Items.Owned(entry.itemID) end
    return Compat.IsSpellAvailable ~= nil and NS.SpellRanks.IsAvailable(entry.spellID) or false
end

--- The status glyph's hint: a spell's known / not known, an item's carried / not carried, the
--- item's saying it tracks the player alone (KickCD#5).
local function knownHint(entry, known)
    if type(entry.itemID) == "number" then
        return known and L["Item carried. Items track your own cooldown only."]
            or L["Item not carried. It shows on the grid once you have it. Items track your own cooldown only."]
    end
    return known and L["Spell known"] or L["Spell not known"]
end

-- THE GLYPHS ON THE PAGE NOW, so a spellbook event can update them where they stand (the
-- 2026-12-19 perf run, 01_AUDIT.md KickCD fix 3): SPELLS_CHANGED and TRAIT_CONFIG_UPDATED change
-- what the player knows, which is the glyph and nothing else on a row. One record a row, `{ widget,
-- entry, known }`, made as the row is built; settings/Spells.lua forgets them whenever the rows are
-- drained, before a widget goes back to AceGUI's pool.
local glyphs = {}

--- Drop the records of the rows about to be drained.
function Spells.ForgetRowState()
    if #glyphs > 0 then glyphs = {} end
    if #unnamed > 0 then unnamed = {} end
end

--- Whether a drawn item row is still waiting for its name.
function Spells.NamesPending() return #unnamed > 0 end

--- Name the drawn item rows whose names have loaded since, in place: a SetText each, nothing built,
--- so a show may ask in combat and an item the client never names costs a lookup, not a rebuild
--- (PL-R-KickCD review). Answers how many were named.
function Spells.NameRows()
    local named, left = 0, {}
    for _, rec in ipairs(unnamed) do
        local name = getSpellName(rec.key)
        if name then
            rec.label:SetText(name)
            named = named + 1
        else
            left[#left + 1] = rec
        end
    end
    unnamed = left
    return named
end

--- Read each row's known state again and repaint the glyphs that changed: the art, the skin's mark
--- and the hint (read at hover time from the record). Builds nothing. Answers how many changed.
function Spells.RefreshGlyphs()
    local changed = 0
    for _, rec in ipairs(glyphs) do
        -- A pooled row past the list's end is hidden and holds no entry (row.index nil).
        local live = not rec.row or rec.row.index ~= nil
        local known = live and Spells.RowKnown(rec.entry)
        if live and known ~= rec.known then
            rec.known = known
            rec.widget:SetImage(known and SPELL_KNOWN_ICON or SPELL_NOT_KNOWN_ICON)
            Spells.StatusGlyphMark(rec.widget, known, true)
            changed = changed + 1
        end
    end
    return changed
end

local function rowKnownGlyph(AceGUI, entry)
    local known = Spells.RowKnown(entry)
    local statusIcon = Spells.Acquire(AceGUI, "Icon")
    statusIcon:SetImage(known and SPELL_KNOWN_ICON or SPELL_NOT_KNOWN_ICON)
    Spells.StatusGlyphMark(statusIcon, known)
    alignIconArt(statusIcon, 20)
    statusIcon:SetImageSize(20, 20)
    -- Box width hugs the 20 px image (1 px padding each side instead of 4).
    -- AceGUI's Icon widget anchors the texture to TOP center, so a narrower
    -- box pulls the visible glyph closer to the checkbox on its left —
    -- which is the "reduce spacing before the icon" half of the request.
    statusIcon:SetWidth(22)
    statusIcon:SetHeight(24)
    -- No OnClick — the glyph is purely informational. AceGUI's Icon
    -- still renders a clickable region without a callback, but the
    -- click is a no-op which matches what we want.
    local rec = { widget = statusIcon, entry = entry, known = known }
    glyphs[#glyphs + 1] = rec
    statusIcon:SetCallback("OnEnter", function(widget) showHint(widget.frame, knownHint(entry, rec.known)) end)
    statusIcon:SetCallback("OnLeave", function() GameTooltip:Hide() end)
    return statusIcon
end

-- Empty-text Label as a fixed-width spacer — the "increase spacing after
-- the icon" half. AceGUI's Flow layout has no inter-widget gap of its
-- own, so the canonical way to inject horizontal whitespace between two
-- adjacent widgets is an invisible filler. Width covers the lost
-- padding from the narrowed icon box plus the requested extra gap
-- before the category dropdown.
local function rowSpacer(AceGUI, width)
    local spacer = Spells.Acquire(AceGUI, "Label")
    spacer:SetText("")
    spacer:SetWidth(width)
    return spacer
end

local function rowCategoryDropdown(AceGUI, entry)
    local dd = Spells.Acquire(AceGUI, "Dropdown")
    dd:SetList(categoryList())
    dd:SetValue(entry.category or "other")
    dd:SetWidth(120)
    dd:SetCallback("OnValueChanged", function(_, _, value)
        if writer("SetSpellCategory", keyOf(entry), value) then commitInPlace() end
    end)
    -- Through the widget's callbacks, not a hook on dd.frame: that frame is
    -- pooled, and AceGUI never mouse-enables it, so the old hook both leaked
    -- and never fired (KICKCD-R-02).
    local H = NS.Settings and NS.Settings.Helpers
    if H and H.AttachTooltip then
        H.AttachTooltip(dd, L["Category"],
            L["Category for future filtering. Currently informational only."])
    end
    return dd
end

-- The catalog's white "close" mark, tinted in the skin's close-hot red so it
-- still reads as "remove": close.hot, { 1, 0.3, 0.3 } on Ka0s Default, the
-- literal it replaced (sem.danger would have moved a pixel). Read at build
-- time, and every skin switch re-renders the page. The Blizzard atlas is the
-- degraded install's fallback only, and it is red already, so it takes no tint.
local function removeTint()
    local r, g, b = NS.SkinColor("close.hot")
    if r == nil then return nil end
    return { r, g, b }
end

-- `keyAtClick` answers the id of the row the button stands on, read at click time.
local function rowRemoveButton(AceGUI, keyAtClick)
    local mark = NS.Icon and NS.Icon("close")
    return makeRowIconBtn(AceGUI, {
        image   = mark,
        atlas   = not mark and "transmog-icon-remove" or nil,
        tint    = mark and removeTint() or nil,
        tooltip = L["Remove"],
        -- By the spellID the row showed, read at click time. The row's index is
        -- only valid until the list moves, so a stale click past the end of a
        -- list that has since shrunk reads nil and removes nothing.
        onClick = function()
            local removedId = keyAtClick()
            if writer("RemoveSpell", removedId) then commitSoon() end
        end,
    })
end

-- Every row in this list is the SAME height, and that is a requirement rather
-- than a tidy coincidence: ReorderPool computes the drop position as arithmetic
-- on the stride, never as a hit test, so a list of unequal rows drops in the
-- wrong place (options-ui-§18).
local ROW_HEIGHT = 28

--- Build row `index` of `list`, into `into` when given (KickCD#10: the full-width Flow group
--- H.RenderGrid hands a wide item, which is then the one group the scroll's List layout stacks),
--- or into a group of its own otherwise (a pooled row's, Spells.BindPoolRow). Nil when the entry is
--- gone. `keyAtClick`, when given, answers the Remove button's id at click time; by default it is
--- `list[index]`'s.
local function buildRow(AceGUI, list, index, into, keyAtClick)
    local entry = list[index]
    if not entry then return end

    local row = into or Spells.Acquire(AceGUI, "SimpleGroup")
    row:SetLayout("Flow")
    row:SetFullWidth(true)
    row:SetHeight(ROW_HEIGHT)

    -- The drag handle owns a fixed gutter at the row's FAR LEFT and the row's
    -- contents start beyond it (options-ui-§8's `handle gutter`). The width is
    -- read off the library rather than restated, for the reason every layout
    -- constant is: a host copy is the copy that goes stale.
    local W = LibStub and LibStub("LibKa0s-Widgets-1.0", true)
    row:AddChild(rowSpacer(AceGUI, (W and W.ROW_BOX and W.ROW_BOX.HANDLE_W) or 30))

    local icon, showSpellTooltip, hideSpellTooltip = rowSpellIcon(AceGUI, entry)
    row:AddChild(icon)
    row:AddChild(rowNameLabel(AceGUI, entry, showSpellTooltip, hideSpellTooltip))
    row:AddChild(rowEnableCheck(AceGUI, entry, icon))
    row:AddChild(rowKnownGlyph(AceGUI, entry))
    row:AddChild(rowSpacer(AceGUI, 14))
    row:AddChild(rowCategoryDropdown(AceGUI, entry))
    row:AddChild(rowRemoveButton(AceGUI, keyAtClick or function()
        return list[index] and keyOf(list[index])
    end))

    return row
end
Spells.BuildRow   = buildRow
Spells.ROW_HEIGHT = ROW_HEIGHT

-- ---------------------------------------------------------------------------
-- The pooled rows (LibKa0s#161, IR-R-KickCD)
-- ---------------------------------------------------------------------------
--
-- The list draws through LibKa0s-Widgets' ReorderPool: the library owns one row frame a data row,
-- with its handle and box, made once and bound again on every repaint. Each pooled row carries one
-- of the Flow groups buildRow makes -- the same AceGUI widgets, skinned by NS.SkinPaintAce through
-- Spells.Acquire, so the rows look as they did -- built on the row's FIRST bind and rebound in place
-- on every later one (rebindRow). A list change (an add, a remove, a drop, a spec pick, a reset)
-- is therefore a rebind, not a rebuild: no widget is made unless the list grew past the pool.
--
-- The builders' closures read the row's CURRENT entry, through a proxy (poolEntry), so a click, a
-- hover or the enable box always acts on what the row shows now. The group is never a child of an
-- AceGUI container: settings/Spells.lua releases it when it drops the pool (Spells.DropPoolRow).

--- An entry stand-in whose fields read the row's current entry.
local function poolEntry(row)
    return setmetatable({}, { __index = function(_, k)
        local e = row.__kcdEntry
        return e and e[k]
    end })
end

--- The width the Flow group needs to hold its children on one line: their widths, read back.
local function rowContentWidth(group)
    local w = 0
    for _, kid in ipairs(group.children or {}) do
        w = w + ((kid.frame and kid.frame.width) or kid.width or 0)
    end
    return w + 8
end

--- Dress a pooled row's widgets for `entry`, in place. Nothing is built.
local function rebindRow(row, entry)
    local kids = row.__kcdGroup.children
    local icon, label, check, glyph, dd = kids[2], kids[3], kids[4], kids[5], kids[7]
    local key = keyOf(entry)
    icon:SetImage(getSpellIcon(key) or 134400, unpack(SPELL_ICON_CROP))
    if icon.image and icon.image.SetDesaturated then icon.image:SetDesaturated(entry.enabled == false) end
    local name = getSpellName(key)
    if not name and type(entry.itemID) == "number" then unnamed[#unnamed + 1] = { label = label, key = key } end
    label:SetText(name or ("#" .. tostring(key)))
    check:SetValue(entry.enabled ~= false)
    local rec = row.__kcdGlyph
    local known = Spells.RowKnown(entry)
    if rec and known ~= rec.known then
        rec.known = known
        glyph:SetImage(known and SPELL_KNOWN_ICON or SPELL_NOT_KNOWN_ICON)
        Spells.StatusGlyphMark(glyph, known, true)
    end
    dd:SetValue(entry.category or "other")
end

--- ReorderPool's `bind` for the Spells list: row `index` of `list`. The first bind of a pooled row
--- builds its group (through Spells.BuildRow, which tests/perf.lua counts); every later one rebinds
--- it. Answers the row's spec: the drag ghost's text.
function Spells.BindPoolRow(AceGUI, row, list, index)
    local entry = list and list[index]
    row.__kcdEntry, row.__kcdList = entry, list
    if not entry then return nil end
    local group = row.__kcdGroup
    if group then
        rebindRow(row, entry)
    else
        local before = #glyphs
        group = Spells.BuildRow(AceGUI, { poolEntry(row) }, 1, nil, function()
            local l, i = row.__kcdList, row.index
            return l and i and l[i] and keyOf(l[i])
        end)
        if not group then return nil end
        row.__kcdGroup = group
        if #glyphs > before then
            row.__kcdGlyph = glyphs[#glyphs]
            row.__kcdGlyph.row = row
        end
        group:SetFullWidth(false)
        group:SetWidth(rowContentWidth(group))
        local f = group.frame
        f:SetParent(row)
        f:ClearAllPoints()
        f:SetPoint("TOPLEFT", row, "TOPLEFT", 0, 0)
        f:Show()
        if group.DoLayout then group:DoLayout() end
        -- The group's first child is the gutter spacer, an empty Label that takes no mouse, so the
        -- library's handle on the row's left edge stays the one control there.
    end
    local key = keyOf(entry)
    return { ghostText = getSpellName(key) or ("#" .. tostring(key)) }
end

--- Give a pooled row's group back to AceGUI (the pool is being dropped).
function Spells.DropPoolRow(row)
    local group = row.__kcdGroup
    row.__kcdGroup, row.__kcdGlyph, row.__kcdEntry, row.__kcdList = nil, nil, nil, nil
    if group then group:Release() end
end

--- Forget the unnamed item rows before a rebind names them again. The glyph records stay with the
--- pooled rows they belong to.
function Spells.ForgetNames()
    if #unnamed > 0 then unnamed = {} end
end
