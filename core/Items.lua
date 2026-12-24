-- core/Items.lua
--
-- An ITEM tracked beside the spells (KickCD#5): a trinket, a potion, a healthstone. The player's
-- own items only. KickCD watches the player's cooldowns and nobody else's, and a party member's
-- item cooldown is not observable anyway, so an item row tracks the player and the Spells page and
-- the README say so.
--
-- THE KEY. A spell-list entry is `{ spellID = N, ... }`, or `{ itemID = N, ... }` for an item (the
-- stored shape gains one field; every spell entry stays exactly as it was, so there is nothing to
-- migrate). Everything downstream of the list -- Cooldowns' watched table, the SPELL_STATE payload's
-- `spellID` field, the icon pool -- is keyed by ONE value per entry, and an item's is the string
-- "item:N" (Items.Key). A spell's key stays its number, so no spell path changes shape; a string key
-- never reaches a spell API, because every reader asks Items.IDOf first.
--
-- Everything here reads the client through NS.Compat at call time (core/Compat.lua's item readers),
-- so the simulator's seam and a test's swapped member are the ones answered. Defines nothing another
-- file reads at load: conventional TOC position, anywhere after core/Compat.lua.

local _, NS = ...

local Items = {}
NS.Items = Items

local PREFIX = "item:"

--- The key an item entry travels under.
-- @param itemID number
-- @return string  "item:<itemID>"
function Items.Key(itemID)
    return PREFIX .. tostring(itemID)
end

--- The item id a key names, or nil when the key is not an item key (a spell's number, nil, junk).
-- @param key any
-- @return number|nil
function Items.IDOf(key)
    if type(key) ~= "string" then return nil end
    local digits = key:match("^item:(%d+)$")
    local id = digits and tonumber(digits)
    if id and id > 0 then return id end
    return nil
end

--- The one key a stored entry contributes: its spellID, or its item key. Nil for a malformed entry.
-- @param entry table|nil
-- @return number|string|nil
function Items.EntryKey(entry)
    if type(entry) ~= "table" then return nil end
    if type(entry.itemID) == "number" then return Items.Key(entry.itemID) end
    return entry.spellID
end

--- Does the list hold at least one item entry? The bag and equipment handlers ask this first, so a
--- list of spells alone pays nothing for those events.
-- @param list table|nil
-- @return boolean
function Items.ListHasItems(list)
    if type(list) ~= "table" then return false end
    for _, e in ipairs(list) do
        if type(e) == "table" and type(e.itemID) == "number" then return true end
    end
    return false
end

--- Does the player have the item right now: carried in the bags, or equipped (a trinket)?
-- An item the player does not have hides, as a spell the player cannot cast does.
-- @param itemID number
-- @return boolean
function Items.Owned(itemID)
    local Compat = NS.Compat
    if Compat.IsEquippedItem(itemID) then return true end
    local count = Compat.GetItemCount(itemID)
    if Compat.IsSecret(count) or type(count) ~= "number" then return false end
    return count > 0
end

--- Items.Owned and Items.Count from ONE GetItemCount (PBR-KC-6): the state poll wants both, and a
--- second client call per listed item per poll is cost on a combat-event path.
-- @param itemID number
-- @return boolean, number|nil  owned, and the plain count (nil when secret or unreadable)
function Items.OwnedCount(itemID)
    local Compat = NS.Compat
    local count = Compat.GetItemCount(itemID)
    if Compat.IsSecret(count) or type(count) ~= "number" then count = nil end
    if Compat.IsEquippedItem(itemID) then return true, count end
    return count ~= nil and count > 0, count
end

--- How many of the item the player carries, as a plain number, or nil (SC-31's badge draws nothing
--- then). A secret count reads as none, as Items.Owned refuses one. Read on the state path (a poll),
--- never per tick.
-- @param itemID number
-- @return number|nil
function Items.Count(itemID)
    local count = NS.Compat.GetItemCount(itemID)
    if NS.Compat.IsSecret(count) or type(count) ~= "number" then return nil end
    return count
end

--- Which listed items the player has, as one string, or nil when the list holds no item. The bag
--- and equipment handlers compare it with the last one they saw, so a loot burst that changes no
--- listed item's possession rebuilds nothing.
-- @param list table|nil
-- @return string|nil
function Items.OwnedSignature(list)
    if not Items.ListHasItems(list) then return nil end
    local parts = {}
    for _, e in ipairs(list) do
        if type(e) == "table" and type(e.itemID) == "number" and e.enabled ~= false then
            parts[#parts + 1] = e.itemID .. (Items.Owned(e.itemID) and "+" or "-")
        end
    end
    return table.concat(parts, ",")
end

--- Whether a timer is running: the client's own reading, every clause a guard (ConsumableMaster's
--- cooldownIsRunning). `enable` is 0 rather than false on a cooldown it knows and is not counting,
--- and a zero start or duration is how a finished cooldown reads. A SECRET number cannot be
--- compared, so it reads as not running: item cooldowns are not restricted, and the guard is there
--- so a future client that restricts them shows a ready icon rather than raising.
local function running(start, duration, enable)
    local Compat = NS.Compat
    -- The secret test comes FIRST, before any boolean test or compare: a secret `enable` raises on
    -- `not enable` in the client, and a secret number on `== nil` (KC-REV).
    if Compat.IsSecret(enable) or Compat.IsSecret(start) or Compat.IsSecret(duration) then return false end
    if not enable or enable == 0 then return false end
    if type(start) ~= "number" or type(duration) ~= "number" then return false end
    return start > 0 and duration > 0
end

--- The item's cooldown as the icon grid takes a spell's: the plain active flag, and a duration
--- object the swipe, the text and the curves read (Compat.NewDuration over the plain triple, a
--- fresh object per call like the spell API's).
-- @param itemID number
-- @return boolean, DurationObject|nil  active, and the handle while active
function Items.Cooldown(itemID)
    local start, duration, enable = NS.Compat.GetItemCooldown(itemID)
    if not running(start, duration, enable) then return false, nil end
    return true, NS.Compat.NewDuration(start, duration)
end

--- The state record Cooldowns watches for an item key, or nil when the player does not have it.
-- Same shape as a spell's: an item has no charges and no recharge. `count` is the carried count
-- (Items.OwnedCount, the one read), which the badge draws only while Show item count is on
-- (SC-31); Cooldowns compares it only then (PBR-KC-6).
-- @param key string  an item key
-- @return table|nil
function Items.State(key)
    local itemID = Items.IDOf(key)
    if not itemID then return nil end
    local owned, count = Items.OwnedCount(itemID)
    if not owned then return nil end
    local active, handle = Items.Cooldown(itemID)
    return {
        spellID        = key,
        ready          = not active,
        isActive       = active,
        cdObject       = handle,
        chargeCdObject = nil,
        charges        = nil,
        count          = count,
    }
end

--- The item's icon, or nil (a secret icon is refused like a spell's).
-- @param itemID number
-- @return number|nil
function Items.Texture(itemID)
    local tex = NS.Compat.GetItemIcon(itemID)
    if tex == nil or NS.Compat.IsSecret(tex) then return nil end
    return tex
end

--- Is this an item the game has? The instant lookup answers without the item cache.
-- @param itemID number
-- @return boolean
function Items.Exists(itemID)
    return type(itemID) == "number" and itemID > 0 and NS.Compat.GetItemIcon(itemID) ~= nil
end

--- Typed text to an item key: the key itself (`item:5512`) or a whole item link. Anchored at both
--- ends, so `/kcd spells add <link> SHAMAN` never swallows the class into the item (SpellInput's
--- longest-prefix walk tries the whole tail first).
-- @param text string|nil
-- @return string|nil key, number|nil itemID
function Items.ParseKey(text)
    if type(text) ~= "string" then return nil end
    local id = Items.IDOf(text)
    if not id then
        -- The color is `|cffRRGGBB` on WoW Forever and `|cnIQ<n>:` on Retail (11.1.5+), so anything
        -- up to the hyperlink's own `|H` (KC-REV: a hex-only color refused every Retail link).
        local digits = text:match("^|c[^|]+|Hitem:(%d+)[^|]*|h.-|h|r$") or text:match("^|Hitem:(%d+)[^|]*|h.-|h$")
        id = digits and tonumber(digits)
    end
    if not (id and id > 0) then return nil end
    return Items.Key(id), id
end

--- The item's name, or nil while the client has not cached it (the request goes out, so a later
--- render names it).
-- @param itemID number
-- @return string|nil
function Items.Name(itemID)
    local name = NS.Compat.GetItemName(itemID)
    if name == nil or NS.Compat.IsSecret(name) or name == "" then
        NS.Compat.RequestLoadItem(itemID)
        return nil
    end
    return name
end

--- Fill `tooltip` with the item's own tooltip. False when the tooltip cannot take an item.
-- @param tooltip table  GameTooltip
-- @param itemID number
-- @return boolean
function Items.SetTooltip(tooltip, itemID)
    if not (tooltip and tooltip.SetItemByID) then return false end
    tooltip:SetItemByID(itemID)
    return true
end
