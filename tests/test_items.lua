-- tests/test_items.lua — tracked items beside the spells (KickCD#5).
--
-- An item row is `{ itemID = N, ... }` in a spell list, and everything downstream of the list keys
-- it as the string "item:N" (core/Items.lua). Pinned here: the key helpers, the item readers'
-- client ladder, the writer storing and finding item rows by key, the cooldown poll, the grid
-- drawing an item the player has and hiding one they do not, the bag events rebuilding only when a
-- listed item's possession moved, and the slash verbs taking `item:<id>`.
local T = _G.KICKCD_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local HEALTHSTONE = 5512

--- A fresh enabled instance whose client carries `items`: { [itemID] = { count, equipped, cd = {start,
--- duration, enable}, icon, name } }. The C_Item member reads the table at call time, so a case
--- may reshape it after load. `mutate(mocks)` reshapes the client before the addon loads.
local function withItems(items, mutate)
    local inst = T.load(true, true, mutate)
    local m = inst.mocks
    m.C_Item = {
        GetItemCooldown = function(id)
            local it = items[id]
            local cd = it and it.cd
            if not cd then return 0, 0, 1 end
            return cd[1], cd[2], cd[3]
        end,
        GetItemInfoInstant = function(id)
            local it = items[id]
            if not it then return nil end
            return id, "Consumable", "Potion", "", it.icon or 1000 + id
        end,
        GetItemNameByID = function(id) local it = items[id]; return it and it.name end,
        RequestLoadItemDataByID = function() end,
        GetItemCount = function(id) local it = items[id]; return it and it.count or 0 end,
        IsEquippedItem = function(id) local it = items[id]; return it and it.equipped or false end,
    }
    m.C_DurationUtil = {
        CreateDuration = function()
            local d = {}
            function d.SetTimeFromStart(self, s, dur) self.start, self.duration = s, dur end
            return d
        end,
    }
    return inst, items
end

--- A Retail client with the kit's typed secrets (T.typedSecrets): a T.secret answers Compat.IsSecret
--- and traps every compare, arithmetic and concatenation, so a read that compares before it asks
--- IsSecret raises here as it would in the client (test and sim re-look 2026-12-14, TS-4).
local function retailSecrets(m)
    T.retailClient(m)
    T.typedSecrets(m)
end

local function hunterList(NS)
    return NS.db.profile.spells.HUNTER[NS.Const.SPEC.BEASTMASTERY]
end

-- ── the key ──────────────────────────────────────────────────────────────────────────────────

test("Items: an item travels as 'item:N'; a spell keeps its number", function()
    local Items = T.NS.Items
    assertEqual(Items.Key(HEALTHSTONE), "item:5512")
    assertEqual(Items.IDOf("item:5512"), HEALTHSTONE)
    assertNil(Items.IDOf(5512), "a spell's number is not an item key")
    assertNil(Items.IDOf("item:0"))
    assertNil(Items.IDOf("item:12x"))
    assertEqual(Items.EntryKey({ itemID = HEALTHSTONE }), "item:5512")
    assertEqual(Items.EntryKey({ spellID = 57994 }), 57994)
    assertNil(Items.EntryKey(nil))
end)

test("Items.ParseKey takes the key or a whole item link, anchored at both ends", function()
    local Items = T.NS.Items
    local link = "|cffffffff|Hitem:5512::::::::80:::::|h[Healthstone]|h|r"
    assertEqual((Items.ParseKey(link)), "item:5512")
    assertEqual((Items.ParseKey("item:5512")), "item:5512")
    -- red under: an unanchored match, which would swallow a trailing CLASS into the item.
    assertNil(Items.ParseKey(link .. " HUNTER"), "a link followed by more text is not one item")
    assertNil(Items.ParseKey("|cffffffff|Hspell:1766|h[Kick]|h|r"), "a spell link is not an item")
end)

test("Items.ParseKey takes a Retail link, whose color is |cnIQ<n>: rather than hex (KC-REV)", function()
    local Items = T.NS.Items
    -- red under the hex-only color pattern: every shift-clicked Retail link fell through to the
    -- spell resolver and `/kcd spells add <link>` answered "Unknown spell".
    local retail = "|cnIQ1:|Hitem:5512::::::::80:267::::::::|h[Healthstone]|h|r"
    assertEqual((Items.ParseKey(retail)), "item:5512")
    assertNil(Items.ParseKey(retail .. " HUNTER"), "still anchored at the end")
end)

-- ── the readers ──────────────────────────────────────────────────────────────────────────────

test("Items.Cooldown: running only with enable, a start and a duration", function()
    local inst, items = withItems({ [HEALTHSTONE] = { count = 1, cd = { 100, 60, 1 } } })
    local Items = inst.NS.Items
    local active, handle = Items.Cooldown(HEALTHSTONE)
    assertTrue(active, "a started 60 s cooldown runs")
    assertTrue(handle ~= nil and handle.duration == 60, "the handle carries the duration")
    items[HEALTHSTONE].cd = { 100, 60, 0 }
    assertFalse((Items.Cooldown(HEALTHSTONE)), "enable 0 is a cooldown the client is not counting")
    items[HEALTHSTONE].cd = { 0, 0, 1 }
    assertFalse((Items.Cooldown(HEALTHSTONE)), "a zero start is a finished cooldown")
end)

test("Items.Cooldown (Retail): a secret start or duration (Kit.secret) reads as not running, without raising", function()
    -- red under: an Items.running that compares the start or the duration before it asks IsSecret
    -- (Kit.secret traps the compare; the identity IsSecret stub this replaces trapped nothing)
    local s = T.secret
    local inst, items = withItems({ [HEALTHSTONE] = { count = 1, cd = { 100, 60, 1 } } }, retailSecrets)
    for _, cd in ipairs({ { s(100), 60, 1 }, { 100, s(60), 1 }, { s(100), s(60), s(1) } }) do
        items[HEALTHSTONE].cd = cd
        local ok, active = pcall(inst.NS.Items.Cooldown, HEALTHSTONE)
        assertTrue(ok, "a compare on a secret: " .. tostring(active))
        assertFalse(active)
    end
end)

test("Items.Owned and Items.Texture (Retail): a secret count or icon reads as none, without raising", function()
    -- red under: a `count > 0` (or an icon handed on) before the IsSecret test
    local s = T.secret
    local inst = withItems({ [HEALTHSTONE] = { count = s(3), icon = s(538745) } }, retailSecrets)
    local ok, owned = pcall(inst.NS.Items.Owned, HEALTHSTONE)
    assertTrue(ok, "a compare on a secret count: " .. tostring(owned))
    assertFalse(owned, "a secret count reads not carried")
    assertNil(inst.NS.Items.Texture(HEALTHSTONE), "a secret icon is refused")
end)

test("The ticker's item path (Retail) draws a secret item cooldown as ready, without raising", function()
    -- red under: a liveHandle item branch that reads the cooldown triple itself and compares it
    local s = T.secret
    local inst, items = withItems({ [HEALTHSTONE] = { count = 1, cd = { 100, 60, 1 } } }, retailSecrets)
    local NS = inst.NS
    NS.db.profile.spells.HUNTER[NS.Const.SPEC.BEASTMASTERY] = {
        { itemID = HEALTHSTONE, category = "stun", enabled = true },
    }
    local IconGrid = NS:GetModule("IconGrid")
    local gi = IconGrid:GetInstance("target")
    IconGrid:BuildActiveList(gi)
    local btn = gi.pool.active["item:5512"]
    assertTrue(btn ~= nil, "sanity: the carried item is drawn")
    items[HEALTHSTONE].cd = { s(100), s(60), s(1) }
    btn._cdEnded = false
    local ok, err = pcall(btn._TickCooldown, btn, 1)
    assertTrue(ok, "the tick raised on a secret: " .. tostring(err))
    assertTrue(btn._cdEnded, "a secret item cooldown draws ready")
end)

test("Items.Cooldown: a secret enable flag is tested for secrecy before any boolean test (KC-REV)", function()
    -- A boolean test on a secret raises in the client and cannot be trapped in Lua 5.1 (the kit's
    -- secrets.lua), so this pins the ORDER: a secret `enable` must read as not running. Red under a
    -- `not enable` that runs first, which a truthy stand-in passes straight through to "running".
    local secretEnable = {}
    local inst = withItems({ [HEALTHSTONE] = { count = 1, cd = { 100, 60, secretEnable } } })
    inst.NS.Compat.IsSecret = function(v) return v == secretEnable end
    assertFalse((inst.NS.Items.Cooldown(HEALTHSTONE)))
end)

test("Items.Owned: carried or equipped", function()
    local inst = withItems({ [1] = { count = 2 }, [2] = { equipped = true }, [3] = {} })
    local Items = inst.NS.Items
    assertTrue(Items.Owned(1))
    assertTrue(Items.Owned(2))
    assertFalse(Items.Owned(3))
    assertFalse(Items.Owned(4))
end)

test("Compat item readers answer fixed values with no client API", function()
    local inst = T.load(true, true)
    local C = inst.NS.Compat
    inst.mocks.C_Item, inst.mocks.C_Container, inst.mocks.GetItemCooldown = nil, nil, nil
    local s, d, e = C.GetItemCooldown(1)
    assertEqual(s, 0); assertEqual(d, 0); assertEqual(e, false)
    assertNil(C.GetItemIcon(1))
    assertNil(C.GetItemName(1))
    assertEqual(C.GetItemCount(1), 0)
    assertEqual(C.IsEquippedItem(1), false)
end)

-- ── the writer ───────────────────────────────────────────────────────────────────────────────

test("Database:AddSpell stores an item key as an item entry, and finds it by key", function()
    local inst = withItems({ [HEALTHSTONE] = { count = 1 } })
    local NS = inst.NS
    local spec = NS.Const.SPEC.BEASTMASTERY
    assertEqual(NS.Database:AddSpell("HUNTER", spec, "item:5512"), "added")
    local list = hunterList(NS)
    local last = list[#list]
    assertEqual(last.itemID, HEALTHSTONE, "stored as an item row")
    assertNil(last.spellID, "with no spellID")
    assertEqual(NS.Database:AddSpell("HUNTER", spec, "item:5512"), "enabled", "a second add re-enables")
    assertTrue(NS.Database:SetSpellEnabled("HUNTER", spec, "item:5512", false))
    assertEqual(last.enabled, false)
    assertTrue(NS.Database:SetSpellCategory("HUNTER", spec, "item:5512", "stun"))
    assertTrue(NS.Database:RemoveSpell("HUNTER", spec, "item:5512"))
    for _, e in ipairs(list) do assertTrue(e.itemID == nil, "the item row is gone") end
end)

test("Database:AddSpell refuses a string that is neither a spell id nor an item key", function()
    local NS = T.load(true, true).NS
    local before = #hunterList(NS)
    assertNil(NS.Database:AddSpell("HUNTER", NS.Const.SPEC.BEASTMASTERY, "potion"))
    assertEqual(#hunterList(NS), before)
end)

-- ── the poll and the grid ────────────────────────────────────────────────────────────────────

test("Cooldowns polls an item the player has, and drops one they do not", function()
    local inst, items = withItems({ [HEALTHSTONE] = { count = 1, cd = { 100, 60, 1 } } })
    local NS = inst.NS
    local CD = NS:GetModule("Cooldowns")
    local state = CD:PollSpell("item:5512")
    assertTrue(state ~= nil, "a carried item is polled")
    assertEqual(state.spellID, "item:5512")
    assertTrue(state.isActive)
    assertFalse(state.ready)
    assertNil(state.chargeCdObject)
    items[HEALTHSTONE].count = 0
    assertNil(CD:PollSpell("item:5512"), "an item the player has none of is not watched")
    assertNil(CD.RechargeHandle("item:5512"), "an item has no recharge")
end)

test("Cooldowns:Rebuild watches an item row under its key, and the dump takes a mixed list", function()
    local inst = withItems({ [HEALTHSTONE] = { count = 1, name = "Healthstone" } })
    local NS = inst.NS
    local list = hunterList(NS)
    list[#list + 1] = { itemID = HEALTHSTONE, category = "stun", enabled = true }
    local CD = NS:GetModule("Cooldowns")
    CD:Rebuild()
    assertTrue(CD:StateFor("item:5512") ~= nil, "the item is watched under its key")
    local lines = {}
    local ok, err = pcall(CD.DebugDump, CD, function(l) lines[#lines + 1] = l end)
    assertTrue(ok, "a list of numbers and keys sorts and prints: " .. tostring(err))
    assertTrue(table.concat(lines, "\n"):find("[item:5512] Healthstone", 1, true) ~= nil,
        "the item line names the item")
end)

test("IconGrid draws a carried item with its own icon, and hides one the player has none of", function()
    local inst, items = withItems({ [HEALTHSTONE] = { count = 1, icon = 538745 } })
    local NS = inst.NS
    NS.db.profile.spells.HUNTER[NS.Const.SPEC.BEASTMASTERY] = {
        { itemID = HEALTHSTONE, category = "stun", enabled = true },
    }
    local IconGrid = NS:GetModule("IconGrid")
    local gi = IconGrid:GetInstance("target")
    IconGrid:BuildActiveList(gi)
    local btn = gi.pool.active["item:5512"]
    assertTrue(btn ~= nil, "the item's icon is keyed by its key")
    assertEqual(btn.icon:GetTexture(), 538745, "painted with the item's icon")
    items[HEALTHSTONE].count = 0
    IconGrid:BuildActiveList(gi)
    assertNil(gi.pool.active["item:5512"], "no healthstone, no icon")
end)

test("A bag update rebuilds only when a listed item's possession moved", function()
    local inst, items = withItems({ [HEALTHSTONE] = { count = 0 } })
    local NS = inst.NS
    local list = hunterList(NS)
    list[#list + 1] = { itemID = HEALTHSTONE, category = "stun", enabled = true }
    local IconGrid = NS:GetModule("IconGrid")
    local CD = NS:GetModule("Cooldowns")
    local grids, polls = 0, 0
    IconGrid.OnSpellsChanged = function() grids = grids + 1 end
    CD.Rebuild = function() polls = polls + 1 end
    IconGrid:OnItemsChanged(); CD:OnItemsChanged()
    assertEqual(grids, 1, "the first look records the signature")
    IconGrid:OnItemsChanged(); CD:OnItemsChanged()
    assertEqual(grids, 1, "an unrelated bag update rebuilds nothing")
    assertEqual(polls, 1)
    items[HEALTHSTONE].count = 1
    IconGrid:OnItemsChanged(); CD:OnItemsChanged()
    assertEqual(grids, 2, "a healthstone made rebuilds the grid")
    assertEqual(polls, 2, "and the watched set")
end)

test("A spell-only spell list in between forgets the signature, so a possession change back is seen (KC-REV)", function()
    local inst, items = withItems({ [HEALTHSTONE] = { count = 1 } })
    local NS = inst.NS
    local list = hunterList(NS)
    local row = { itemID = HEALTHSTONE, category = "stun", enabled = true }
    list[#list + 1] = row
    local IconGrid = NS:GetModule("IconGrid")
    local CD = NS:GetModule("Cooldowns")
    local grids, polls = 0, 0
    IconGrid.OnSpellsChanged = function() grids = grids + 1 end
    CD.Rebuild = function() polls = polls + 1 end
    IconGrid:OnItemsChanged(); CD:OnItemsChanged()
    assertEqual(grids, 1); assertEqual(polls, 1)
    -- The list holds no item for a while (another spec's list), and the last healthstone goes.
    table.remove(list)
    items[HEALTHSTONE].count = 0
    IconGrid:OnItemsChanged(); CD:OnItemsChanged()
    assertEqual(grids, 1, "no item listed: nothing to rebuild")
    -- Back on the item's list (its own rebuild drew no healthstone), and a new one is made.
    list[#list + 1] = row
    items[HEALTHSTONE].count = 1
    IconGrid:OnItemsChanged(); CD:OnItemsChanged()
    assertEqual(grids, 2, "red under a signature kept across the item-free list: it matched and hid the icon")
    assertEqual(polls, 2)
end)

test("PLAYER_EQUIPMENT_CHANGED: a listed trinket taken off and put away hides its icon; worn again, it is back", function()
    -- red under: PLAYER_EQUIPMENT_CHANGED dropped from IconGrid's or Cooldowns' event list
    -- (test and sim re-look 2026-12-14, TS-5)
    local TRINKET = 37111
    local inst, items = withItems({ [TRINKET] = { equipped = true } })
    local NS = inst.NS
    NS.db.profile.spells.HUNTER[NS.Const.SPEC.BEASTMASTERY] = {
        { itemID = TRINKET, category = "stun", enabled = true },
    }
    local IconGrid, CD = NS:GetModule("IconGrid"), NS:GetModule("Cooldowns")
    local gi = IconGrid:GetInstance("target")
    NS.DeliverEvent("PLAYER_EQUIPMENT_CHANGED")
    assertTrue(gi.pool.active["item:37111"] ~= nil, "sanity: the worn trinket is drawn")
    assertTrue(CD:StateFor("item:37111") ~= nil, "sanity: and watched")
    items[TRINKET].equipped = false
    NS.DeliverEvent("PLAYER_EQUIPMENT_CHANGED")
    assertNil(gi.pool.active["item:37111"], "the trinket's icon stayed after it was taken off")
    assertNil(CD:StateFor("item:37111"), "the engine still watches it")
    items[TRINKET].equipped = true
    NS.DeliverEvent("PLAYER_EQUIPMENT_CHANGED")
    assertTrue(gi.pool.active["item:37111"] ~= nil, "the trinket's icon did not come back")
    assertTrue(CD:StateFor("item:37111") ~= nil)
end)

test("Hovering an item icon while locked shows the item's own tooltip; unlocked, the icon takes no mouse", function()
    -- red under: a SetSpellByID on an item key (TS-5)
    local inst = withItems({ [HEALTHSTONE] = { count = 1 } })
    local NS, m = inst.NS, inst.mocks
    NS.db.profile.spells.HUNTER[NS.Const.SPEC.BEASTMASTERY] = {
        { itemID = HEALTHSTONE, category = "stun", enabled = true },
    }
    NS.Units.Icons("target").showTooltip = true
    NS.db.profile.locked = true
    local IconGrid = NS:GetModule("IconGrid")
    local gi = IconGrid:GetInstance("target")
    IconGrid:BuildActiveList(gi)
    local btn = gi.pool.active["item:5512"]
    assertTrue(btn ~= nil, "sanity: the carried item is drawn")
    local mouse
    rawset(btn, "EnableMouse", function(_, on) mouse = on and true or false end)
    local asked, spells = {}, 0
    m.GameTooltip.SetItemByID = function(_, id) asked[#asked + 1] = id end
    m.GameTooltip.SetSpellByID = function() spells = spells + 1 end
    IconGrid:ApplyLock(gi)
    assertEqual(mouse, true, "locked with tooltips on, the icon takes the mouse")
    btn:_run("OnEnter")
    assertEqual(#asked, 1, "the item's tooltip was not asked for")
    assertEqual(asked[1], HEALTHSTONE)
    assertEqual(spells, 0, "an item key reached SetSpellByID")
    NS.db.profile.locked = false
    IconGrid:ApplyLock(gi)
    assertEqual(mouse, false, "unlocked, the icon passes the mouse to the grid, so no tooltip opens")
end)

test("A list with no item pays nothing for a bag update", function()
    local inst = withItems({})
    local NS = inst.NS
    local IconGrid = NS:GetModule("IconGrid")
    local grids = 0
    IconGrid.OnSpellsChanged = function() grids = grids + 1 end
    IconGrid:OnItemsChanged()
    assertEqual(grids, 0)
end)

-- ── the slash verbs and the settings rows ────────────────────────────────────────────────────

local function runVerb(inst, input)
    local lines = {}
    local frame = inst.mocks.DEFAULT_CHAT_FRAME
    local orig = frame.AddMessage
    frame.AddMessage = function(_, m) lines[#lines + 1] = m end
    inst.NS:OnSlashCommand(input)
    frame.AddMessage = orig
    return table.concat(lines, "\n")
end

test("/kcd spells add item:<id> adds the item; remove item:<id> takes it out", function()
    local inst = withItems({ [HEALTHSTONE] = { count = 1, name = "Healthstone" } })
    local NS = inst.NS
    local out = runVerb(inst, "spells add item:5512")
    assertTrue(out:find("added Healthstone (#item:5512)", 1, true) ~= nil, "got: " .. out)
    local list = hunterList(NS)
    assertEqual(list[#list].itemID, HEALTHSTONE)
    out = runVerb(inst, "spells disable item:5512")
    assertEqual(list[#list].enabled, false, "got: " .. out)
    out = runVerb(inst, "spells remove item:5512")
    assertTrue(out:find("removed #item:5512", 1, true) ~= nil, "got: " .. out)
    assertTrue(list[#list].itemID == nil)
end)

test("/kcd spells add refuses an item id the game does not have", function()
    local inst = withItems({})
    local before = #hunterList(inst.NS)
    runVerb(inst, "spells add item:999999")
    assertEqual(#hunterList(inst.NS), before)
end)

test("Spells page: an item row reads known while the player has it", function()
    local inst = withItems({ [HEALTHSTONE] = { count = 1 } })
    local Spells = inst.NS.Settings.SpellsPanel
    assertTrue(Spells.RowKnown({ itemID = HEALTHSTONE }))
    assertFalse(Spells.RowKnown({ itemID = 4 }))
end)

-- ── the Spells page's Type and its Item mode ─────────────────────────────────────────────────

--- An instance with every Settings panel shown (RefreshRows is gated on the panel being shown),
--- the editor on the player's own list, and the client carrying `items`.
local function pageWithItems(items)
    local inst = withItems(items)
    for _, ctx in ipairs(inst.NS.Settings.Helpers.__panels()) do ctx.panel:Show() end
    local p = inst.NS.Settings.SpellsPanel
    p:SeedSelectionToPlayer()
    return inst, p
end

local function lastWidget(inst, wtype, label)
    local found
    for _, w in ipairs(inst.mocks.__aceGUI.__created) do
        if w.type == wtype and w.labelText == label then found = w end
    end
    return found
end

local function selectedList(inst, p)
    local class, spec = p:GetSelection()
    return inst.NS.Database:GetSpellList(class, spec)
end

test("Spells page: the Type switches the add box to items, and an item id adds an item row", function()
    local inst, p = pageWithItems({ [HEALTHSTONE] = { count = 1, name = "Healthstone" } })
    local L = inst.NS.L
    p:RefreshRows()
    local typeDD = lastWidget(inst, "Dropdown", L["Add type"])
    assertTrue(typeDD ~= nil, "the Type is drawn beside the picker")
    assertEqual(typeDD.value, "spell", "a fresh page adds spells")
    typeDD.callbacks.OnValueChanged(typeDD, "OnValueChanged", "item")
    local box = lastWidget(inst, "EditBox", L["Add an item"])
    assertTrue(box ~= nil, "Item mode draws the item box")
    local list = selectedList(inst, p)
    local before = #list
    box:__fire("OnEnterPressed", tostring(HEALTHSTONE))
    inst.mocks.__flushTimers()
    assertEqual(#list, before + 1, "the item is appended")
    assertEqual(list[#list].itemID, HEALTHSTONE)
    assertNil(list[#list].spellID)
end)

test("Spells page: an item id the game does not have is refused and adds nothing", function()
    local inst, p = pageWithItems({})
    local L = inst.NS.L
    p:RefreshRows()
    local typeDD = lastWidget(inst, "Dropdown", L["Add type"])
    typeDD.callbacks.OnValueChanged(typeDD, "OnValueChanged", "item")
    local list = selectedList(inst, p)
    local before = #list
    lastWidget(inst, "EditBox", L["Add an item"]):__fire("OnEnterPressed", "999999")
    assertEqual(#list, before)
end)
