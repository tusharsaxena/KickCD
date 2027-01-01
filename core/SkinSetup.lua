local addonName, NS = ...

-- core/SkinSetup.lua — the LibKa0s-Skin-1.0 seam: which skin this addon wears (skinning-§1, §2).
--
-- ── WHAT IT PUBLISHES ────────────────────────────────────────────────────────────────────────
--
--   NS.Skin                 the owner's facade, `Skin:For("KickCD")`: the painting vocabulary
--                           (Shell, Button, Text, IconBorder, ...) and Token / Color / Resolve /
--                           OnLooksChanged. Every surface that draws reads its look here.
--   NS.SkinChoice()         the stored (source, skin) pair, read through NS.Settings.Store.Get;
--                           "ka0s", NS.DEFAULT_SKIN before Database:Init has built the store.
--   NS.DEFAULT_SKIN         the client's default skin, `Skin:DefaultSkin()` read once at load
--                           ("ka0s" with the library absent): defaults/Profile.lua's skin.skin and
--                           the pre-store fallback (skinning-§2, SD-SK-KC.2). Ka0s Default on Retail.
--   NS.WriteSkinChoice(s,k,i,m) the write seam: every half through NS.Settings.Store.Set, the one
--                           seam `/kcd set` and the panel already write through (architecture-§5);
--                           `i`, the Scope's `{ panel, fonts }`, writes the two exceptions, and
--                           `m`, the Font and texture section's `{ font, texture }`, writes the two
--                           overrides, "" for false (the skin's own); its `outline`, when not
--                           nil, writes skin.outline (LibKa0s v1.82.0, the Font outline).
--   NS.ApplySkinIgnore(p,f) moves the applied exceptions: `Skin:SetIgnore`, live; no argument
--                           applies the stored pair, a nil half keeps that half.
--   NS.SkinOverride()       the stored overrides: font, texture, each an LSM key or false for the
--                           skin's own; false, false before the store exists.
--   NS.ApplySkinOverride(f,t) moves the applied overrides: `Skin:SetOverride`, live; no argument
--                           applies the stored pair, a nil half keeps that half, false or "" clears.
--   NS.SkinOutline()        the stored Font outline: "all", "hud" or "off"; "hud" before the store
--                           exists.
--   NS.ApplySkinOutline(m)  moves the applied Font outline: `Skin:SetOutline`, live (Skin minor 9,
--                           ruling D-06 of Ka0sAddonsCommonTasks docs/2026-10-30-SKIN_FONTS_AND_
--                           FEEDBACK); no argument applies the stored mode.
--   NS.SKIN_OUTLINE_VALUES  the outline row's values ({ key = label } with NS.SKIN_OUTLINE_ORDER),
--   NS.SKIN_OUTLINE_ORDER   the library's three modes in its order.
--   NS.ApplySkinChoice(s,k) moves the applied skin: `Skin:SetChoice`, which resolves, repaints
--                           every frame recorded for this owner and THEN fires OnLooksChanged. No
--                           argument applies the stored pair (NS:OnInitialize, every profile
--                           event), and with it the stored exceptions, overrides and outline; a nil half
--                           keeps that half (each skin row's onChange).
--   NS.SKIN_SOURCE_VALUES   the source row's values, and NS.SKIN_VALUES the skin row's (every
--   NS.SKIN_VALUES          registered skin), each a { key = label } map with its *_ORDER list,
--                           the shape every KickCD dropdown row carries. settings/General.lua
--                           reads all four.
--   NS.SKIN_FALLBACK        the host copy of the Ka0s Default tokens the degraded facade answers.
--   NS.SkinColor(name)      a SETTINGS PAGE color token as a call site writes it (three components
--                           when opaque), so a literal that became a token keeps its arity on Ka0s
--                           Default. While the Scope's "Ignore settings panel" is on it answers the
--                           Ka0s Default host copy (NS.SKIN_FALLBACK): the pages stay the client's.
--   NS.SkinEscape(name)     the same token as a "|cffrrggbb" escape, rounded to the byte, so markup
--                           written as a literal keeps its bytes on Ka0s Default.
--   NS.SkinResolve(k,v,f)   a HUD media pick as drawn: the skin's token `k` while the companion `f`
--                           is true, else (or when the skin answers nothing) the stored pick `v`.
--                           While the Scope's Ignore fonts is on, S.Resolve answers the stored
--                           pick for hud.font (LibKa0s v1.81.0, R-1), so the HUD draws its own face.
--   NS.SkinFontFlags(v)     a HUD text's stored Font flags as drawn (LibKa0s v1.82.0, D-07): a
--                           picked flag as stored ("NONE", the pre-v5 token, as ""), and From skin
--                           ("@skin", every row's default) through S.FontFlags, the Font outline.
--   NS.SkinHudSize(n, f)    a HUD text's stored size as drawn (D-09): S.HudFontSize scales it to the
--                           skin's HUD face while the text follows the skin's font (`f` not false),
--                           so it is as wide in every skin; the stored value is never rewritten.
--   NS.SkinHudColor(...)    a HUD color as drawn (FS-KC-FLIP, FB-KC-01): a class color that resolved,
--                           then the skin's while the row's companion is on, else the stored swatch.
--   NS.ClassStandIn()       the unit a preview resolves a class on: the player while unlocked or in
--                           Sim mode, else nil (FB-KC-01).
--   NS.OnSkinLooksChanged(fn) a HUD module's repaint, run after a skin, source or override change.
--   NS.SkinPaintAce(w)      an AceGUI widget this addon acquired itself, painted for this owner:
--   NS.SkinPaintAceTree(c)  `Skin:PaintAce` / `Skin:PaintAceTree` with the owner bound (the facade
--                           carries neither). Release restores stock.
--   NS.SkinOnRelease(w, fn) host release work chained onto the widget's own OnRelease
--                           (`Skin:OnRelease`), so it and the skin's restore both run.
--   NS.SkinForget(frame)    a pooled region off the skin's replay (`Skin:Untrack`): AceGUI's pool is
--                           every addon's, so a released widget must not stay ours to repaint.
--   NS.SkinPanelPainted()   true while the settings pages wear the skin (the Scope's "Ignore settings
--                           panel" off), the question the library's own chrome asks before it edges
--                           an icon there (`Skin:__PanelSkinned`); false without the library.
--   NS.MaybeShowSkinPicker() the first-run skin picker (LibKa0s OptionsSkinPicker 1, owner ruling
--                           O3): the Options instance's SkinPicker while the profile's
--                           `skin.pickerSeen` is false and the addon stands up; held to
--                           PLAYER_REGEN_ENABLED in combat. Answers the frame, or nil, "queued"
--                           behind another Ka0s addon's picker.
--   NS.HideSkinPicker()     takes a shown picker down (its pending preview put back) or out of the
--                           queue WITHOUT marking it seen: the stand-down, a profile that has seen
--                           it, and first on every profile event; drops a held combat deferral.
--   NS.SkinPickerSpec()     the spec MaybeShowSkinPicker hands the library.
--   NS.RunSkinVerb()        `/kcd skin`'s act (LibKa0s v1.82.0's O.SkinVerb, ruling D-16): the picker
--                           a new profile shows, whatever skin.pickerSeen says.
--
-- ── WHERE IT LOADS ───────────────────────────────────────────────────────────────────────────
--
-- Straight after core/CoreSetup.lua (NS.Util.print, which the reload line below prints through)
-- and before every module that builds a frame, so NS.Skin exists for all of them. The schema rows
-- (settings/General.lua) read the four value tables at file load and are far below. The fixed name
-- is the one LibKa0s's docs/api/CONSUMERS.md cites. Nothing here reads the profile at load:
-- RegisterOwner calls `get` once, before AceDB exists, and it answers Ka0s Default; the profile's
-- pair is applied by NS.ApplySkinChoice right after Database:Init (core/KickCD.lua).
--
-- ── ONE OWNER TOKEN ──────────────────────────────────────────────────────────────────────────
--
-- `kc.glow`. Every other HUD color KickCD follows is a library token's exact value under Ka0s Default
-- (hud.text white, hud.label gold, bar.bg, icon.border). The ready glow is not: it draws yellow, and
-- glow.color is gold under Ka0s Default, so the owner token keeps yellow there and answers each
-- skin's own glow.color everywhere else (FS-KC-FLIP, cause D5). NS.SKIN_FALLBACK does not carry it: without the
-- library the stored swatch draws.
--
-- ── WHY A ROW'S onChange PASSES ONE HALF ─────────────────────────────────────────────────────
--
-- The Skin tab and another addon's "Copy to every Ka0s addon" both call Skin:SetChoice FIRST and
-- write the store after, one half at a time. A row reaction that re-applied the whole stored pair
-- would apply the half-written one in between: a second repaint, to a skin the player never
-- picked. Applying only the row's own half against the applied choice makes each write a no-op
-- (SetChoice is idempotent), so a pick is ONE effective SetChoice and one repaint, while a bare
-- `/kcd set skin.skin obsidian` still repaints.
--
-- Nothing skin-related keys off CONFIG_CHANGED. A surface that has to rebuild on a skin change
-- subscribes to NS.Skin.OnLooksChanged, which fires after the new skin is resolved and the
-- recorded frames are repainted.

local Skin = LibStub and LibStub("LibKa0s-Skin-1.0", true)
local L = NS.L

local SOURCE_PATH, SKIN_PATH = "skin.source", "skin.skin"
local PANEL_PATH, FONTS_PATH = "skin.ignorePanel", "skin.ignoreFonts"
local FONT_PATH, TEXTURE_PATH = "skin.font", "skin.texture"
local OUTLINE_PATH = "skin.outline"
local DEFAULT, OUTLINE_DEFAULT = "ka0s", "hud"

-- The default skin CHOICE is the library's per client (skinning-§2: a profile default and every
-- fallback name Skin:DefaultSkin(), never the literal; SD-SK-KC.2). DEFAULT stays Ka0s Default's key,
-- the one skin a degraded install draws and the source's name.
NS.DEFAULT_SKIN = (Skin and Skin.DefaultSkin and Skin:DefaultSkin()) or DEFAULT

-- Every stored skin path, for settings/General.lua's rows and the seam's resetExempt
-- (settings/SchemaSetup.lua): the General page's Defaults restores Master controls, never the skin.
NS.SKIN_PATHS = {
    SOURCE_PATH, SKIN_PATH, PANEL_PATH, FONTS_PATH, FONT_PATH, TEXTURE_PATH, OUTLINE_PATH,
    "skin.pickerSeen",
}

-- The Font outline's three modes (LibKa0s-Skin-1.0 minor 9's OUTLINE_MODES, in its order), with the
-- Skin tab's words: where the skin outlines this addon's text. settings/General.lua's row reads them.
NS.SKIN_OUTLINE_VALUES = { all = L["All text"], hud = L["HUD text only"], off = L["Off"] }
NS.SKIN_OUTLINE_ORDER  = { "all", "hud", "off" }

-- The Ka0s Default tokens the DEGRADED facade answers, copied from the library and limited to the
-- ones this addon reads. Both arms publish the table, so tests/test_surface_parity.lua holds each
-- entry to the live library's Ka0s Default value: a copy that drifts goes red there. A surface
-- converted to a token adds the token here in the same change.
NS.SKIN_FALLBACK = {
    ["title.text"]  = { 1, 0.82, 0, 1 },
    ["text.accent"] = { 1, 0.82, 0, 1 },
    ["close.hot"]   = { 1, 0.3, 0.3, 1 },   -- the Spells rows' Remove mark
    ["sem.warn"]    = { 1, 0.5, 0, 1 },     -- the add box's "not tracked" tag
    ["gtip.title"]  = { 1, 0.82, 0, 1 },    -- the Spells rows' own tooltip hints
}

--- A settings page's color token, as drawn: the skin's while this owner's settings panel is skinned,
--- and the Ka0s Default host copy while the Scope ignores it (Skin:GetIgnore, the APPLIED pair, so a
--- toggle answers at once; SetIgnore fires OnLooksChanged and the page re-renders). Every caller of
--- NS.SkinColor / NS.SkinEscape is a settings page, which is why the gate lives here.
local function pageColor(name)
    if Skin and type(Skin.GetIgnore) == "function" and Skin:GetIgnore(addonName) == true then
        local c = NS.SKIN_FALLBACK[name]
        if c then return c[1], c[2], c[3], c[4] or 1 end
    end
    return NS.Skin.Color(name)
end

--- A color token's components AS A CALL SITE WRITES THEM: r, g, b for an opaque color and r, g, b,
--- a otherwise, so a site that passed three components before it read a token still passes three
--- on Ka0s Default. nil for a token the skin leaves alone. Read through pageColor at call time.
function NS.SkinColor(name)
    local r, g, b, a = pageColor(name)
    if r == nil then return nil end
    if a == nil or a == 1 then return r, g, b end
    return r, g, b, a
end

--- A color token as a "|cffrrggbb" escape, each channel rounded to the nearest byte, so markup a
--- call site wrote as a literal keeps its bytes on Ka0s Default. nil for a token the skin leaves
--- alone.
function NS.SkinEscape(name)
    local r, g, b = pageColor(name)
    if r == nil then return nil end
    local function byte(v) return math.floor(v * 255 + 0.5) end
    return ("|cff%02x%02x%02x"):format(byte(r), byte(g), byte(b))
end

--- A HUD media pick as the HUD draws it (KC-03, skinning-§6): the skin's token `kind` while the
--- pick's "Use the skin's ..." companion is true, the stored pick otherwise, and the stored pick
--- again when the skin answers nothing (the degraded facade's host copy holds no HUD token), so
--- the HUD never draws a nil face, texture or border. While the Scope's Ignore fonts is on, the
--- library's Resolve answers the stored pick for hud.font whatever the companion says (LibKa0s
--- v1.81.0, R-1), so Ignore fonts reaches the HUD here with no gate of this addon's own; a nil
--- stored pick (the charges badge) answers nil, and the caller keeps its template's face. Read
--- in the config paths only (Layout, Reskin, Apply), never in a ticker: it is a token read per call.
function NS.SkinResolve(kind, value, fromSkin)
    local S = NS.Skin
    if fromSkin ~= true or not (S and S.Resolve) then return value end
    local v = S.Resolve(kind, value, true)
    if v == nil then return value end
    return v
end

--- A stored Font flags value as SetFont takes it. "NONE" is the pre-v5 token (core/Database.lua's
--- v4 -> v5 step rewrites it; this covers the frame before it lands). Every other value goes through
--- the facade's FontFlags: a picked flag as stored, From skin through the Font outline. Never nil.
function NS.SkinFontFlags(v)
    if v == "NONE" then return "" end
    local S = NS.Skin
    if S and S.FontFlags then return S.FontFlags(v) end
    if type(v) == "string" and v ~= "@skin" then return v end
    return "OUTLINE"
end

--- A stored HUD font size as drawn: scaled by the skin's HUD size while the text uses the skin's face
--- (`fromSkin` anything but false), as stored otherwise and while Ignore fonts is on (the library's
--- S.HudFontSize). Never nil.
function NS.SkinHudSize(size, fromSkin)
    local S = NS.Skin
    if S and S.HudFontSize then return S.HudFontSize(size, fromSkin ~= false) end
    local n = tonumber(size)
    return (n and n > 0) and n or 12
end

--- The stand-in a preview resolves a class on (options-ui-§17, standard v2.119.0: "A preview shows a
--- class"). Unlocking is KickCD's preview and Sim mode its other one; in either, a Target or Focus
--- label or cast bar with no such unit would otherwise resolve no class at all. The library uses it
--- only while the described unit does not exist (Core minor 20), so a real target still wins.
function NS.ClassStandIn()
    local p = NS.db and NS.db.profile
    if p and p.locked == false then return "player" end
    if NS.IsSimMode and NS.IsSimMode() then return "player" end
    return nil
end

--- A HUD color as drawn (causes D2, D4 and D5; FB-KC-01). The collection's ladder, LibKa0s
--- FollowColor: 1. a class color that RESOLVED while `useClass` is on, stored alpha kept; 2. else
--- the skin's while the row's companion `fromSkin` is true, `read` the facade member (HudTextColor,
--- HudLabelColor, Color) and `token` its argument where it takes one; 3. else the stored swatch
--- `color`. An unresolved class (an NPC, no target) falls to the skin, never past it to the swatch:
--- skipping the skin whenever the class toggle was on is what drew the owner's gold label on a
--- hunter. A preview resolves the player (NS.ClassStandIn). Four plain numbers, so a curve can switch
--- between two of them on a secret bool. Read in the config paths and the per-cast paint, never in
--- a ticker.
function NS.SkinHudColor(color, useClass, unit, fromSkin, read, token)
    local S = NS.Skin
    local r, g, b, a = NS.FollowColor(color, useClass == true, unit, fromSkin == true,
        S and S[read], token, NS.ClassStandIn())
    return r, g, b, a
end

--- Subscribe a HUD module's repaint to the owner's looks (a skin switch, a source switch, a font
--- or texture override): the listener runs after the library has resolved the new skin. Nothing
--- without the library, whose skin never changes.
function NS.OnSkinLooksChanged(fn)
    local S = NS.Skin
    if S and S.OnLooksChanged then return S.OnLooksChanged(fn) end
end

NS.SKIN_SOURCE_VALUES = { ka0s = L["Ka0s skins"], eui = L["EllesmereUI"] }
NS.SKIN_SOURCE_ORDER  = { "ka0s", "eui" }

-- The skin row's values: every registered skin, in the library's order (Ka0s Default first).
-- Without the library the one skin the degraded facade can draw.
NS.SKIN_VALUES, NS.SKIN_ORDER = {}, {}
if Skin and type(Skin.Skins) == "function" then
    for _, def in ipairs(Skin:Skins()) do
        NS.SKIN_VALUES[def.key] = def.label or def.key
        NS.SKIN_ORDER[#NS.SKIN_ORDER + 1] = def.key
    end
end
if #NS.SKIN_ORDER == 0 then
    NS.SKIN_VALUES[DEFAULT] = L["Ka0s Default"]
    NS.SKIN_ORDER[1] = DEFAULT
end

--- The seam's read, nil-safely: nil before the profile store exists.
local function stored(path)
    local Store = NS.db and NS.Settings and NS.Settings.Store
    if not (Store and Store.Get) then return nil end
    return Store.Get(path)
end

--- The stored pair, lazily and nil-safely: Ka0s Default until the profile store exists.
function NS.SkinChoice()
    return stored(SOURCE_PATH) or DEFAULT, stored(SKIN_PATH) or NS.DEFAULT_SKIN
end

--- A stored override as the profile keeps it: the LSM key, or "" for the skin's own (false, nil, "").
local function storedKey(v)
    if type(v) == "string" and v ~= "" then return v end
    return ""
end

--- The write seam: every half through NS.Settings.Store.Set (validate, store, the [Set] line,
--- onChange). `media` is `{ font = key|false, texture = key|false }`: the Skin tab's Font and
--- texture pick and another addon's copy both hand it here, after Skin:SetOverride moved the
--- applied pair, so each row's onChange re-applies its own half as a no-op.
function NS.WriteSkinChoice(source, skin, ignore, media)
    local Store = NS.db and NS.Settings and NS.Settings.Store
    if not (Store and Store.Set) then return end
    if source ~= nil then Store.Set(SOURCE_PATH, source) end
    if skin ~= nil then Store.Set(SKIN_PATH, skin) end
    if type(ignore) == "table" then
        Store.Set(PANEL_PATH, ignore.panel == true)
        Store.Set(FONTS_PATH, ignore.fonts == true)
    end
    if type(media) == "table" then
        Store.Set(FONT_PATH, storedKey(media.font))
        Store.Set(TEXTURE_PATH, storedKey(media.texture))
        if media.outline ~= nil then Store.Set(OUTLINE_PATH, media.outline) end
    end
end

--- The stored Font outline, nil-safely: "hud" (the library's default) until the store exists.
function NS.SkinOutline()
    local v = stored(OUTLINE_PATH)
    if type(v) == "string" and v ~= "" then return v end
    return OUTLINE_DEFAULT
end

--- The stored overrides, nil-safely: each an LSM key, or false for the skin's own.
function NS.SkinOverride()
    local font, texture = storedKey(stored(FONT_PATH)), storedKey(stored(TEXTURE_PATH))
    return font ~= "" and font or false, texture ~= "" and texture or false
end

--- The stored exceptions, nil-safely: the settings panel left the client's, the fonts skinned,
--- until the profile store exists (the defaults, defaults/Profile.lua).
local function storedIgnore()
    local panel, fonts = stored(PANEL_PATH), stored(FONTS_PATH)
    if panel == nil then panel = true end
    return panel == true, fonts == true
end

-- AceGUI keeps ONE callback per event name (options-ui-§19). Without the library's chain there is
-- no skin restore to share the release with, so the host's work takes the callback, as it did
-- before the skin engine.
local function releaseByCallback(widget, fn)
    if type(widget) ~= "table" or type(fn) ~= "function" or type(widget.SetCallback) ~= "function" then
        return nil
    end
    widget:SetCallback("OnRelease", function(w) fn(w) end)
    return fn
end

-- ── the first-run skin picker (LibKa0s OptionsSkinPicker 1, owner ruling O3) ─────────────────
--
-- WHEN. Once per session after login (NS:OnEnable queues it on LibKa0s-Stepper-1.0's idle queue,
-- never in the login frame, performance-§13; after the options panel is registered, so the gear
-- has a page to open), and again after every profile event (Database:OnProfileChanged), because a
-- new, copied or reset profile carries its own `skin.pickerSeen`. Never while the addon stands down,
-- and never in combat: a start in combat is held past the PLAYER_REGEN_ENABLED edge to the frame
-- after it, one target at most (the
-- library's queue waits out combat only for the NEXT owner's picker; a first call with nothing up
-- shows at once, whatever the lockdown). The test is InCombatLockdown alone, not NS.State.inCombat:
-- the held start runs ON the PLAYER_REGEN_ENABLED edge, possibly before core/State.lua's own
-- handler clears its flag, and a flag still set there would hold the start for the next combat.
--
-- SEEN. The library calls `onClose` once per showing, by any route the player takes (Apply, its
-- close control, the gear, Escape), and once for a picker still queued behind another Ka0s addon's
-- when that addon's "Apply to all Ka0s addons" dismisses it unshown; that is the one write of
-- `skin.pickerSeen`, through NS.Settings.Store.Set. A close this addon makes itself
-- (NS.HideSkinPicker: the stand-down, a profile event) is not the player's and writes nothing.
--
-- THE EYE: UNLOCK MODE (R6-PV of Ka0sAddonsCommonTasks docs/2026-11-03-SMOKE_ROUND6, the lead's
-- call 2; LibKa0s OptionsSkinPicker minor 11's spec.preview). KickCD has no test mode
-- (options-ui-§15's exemption) and no window of its own, so its preview is unlocking: the grids and
-- cast bars forced shown with their drag strips. `mode = "unlock"`; `isActive` and `isShown` both
-- answer "unlocked", the state the launcher's isLocked reads (the HUD counts as shown only while
-- unlocked, since the visibility modes hide it out of combat); `enter` and `exit` are NS.SetLocked,
-- the one writer `/kcd unlock` / `/kcd lock`, the launcher's Locked entry and the `Lock frame`
-- checkbox share (core/KickCD.lua), so its refusal (no unlock beside a running simulation) still
-- applies and a refused enter leaves the library nothing to undo. So: a picker shown while the
-- frames are locked unlocks them; the eye locks and unlocks; every close (Apply, the gear, the
-- close control, Escape, NS.HideSkinPicker) puts the lock back as it was at open; frames already
-- unlocked are left alone. The simulator (`/kcd sim`) is not the preview: it plays a scripted story
-- the player did not ask for, opens its own step panel and refuses while unlocked.
--
-- Unlock is a STORED write (`locked`), so a /reload while the picker is up leaves the frames
-- unlocked until `/kcd lock` (the lead's call 3; no new persistence). A profile switch takes the
-- picker down on AceDB's OnProfileShutdown (core/Database.lua), while the old profile is still the
-- one the Store writes, so the restore relocks the profile the picker unlocked and never the new
-- one. A copy or a reset rewrites the profile in place, so the hide OnProfileChanged makes passes
-- `dropPreview` and the restore writes nothing over the profile's new values.
--
-- PREVIEW. A pick only previews: the Skin major moves and the HUD repaints, but `set`
-- (NS.WriteSkinChoice) runs only on Apply, the gear or Apply to all. The close control and Escape
-- put back the stored choice as it reads at the close (the library's revert reads `get`). A
-- profile event takes the picker down FIRST, before the new profile's skin is applied, so the new
-- profile's whole pair is what NS.ApplySkinChoice leaves worn.
--
-- Above the degraded arm because it reads only the Options instance: without the library the
-- stub's SkinPicker answers nil and draws nothing (settings/OptionsSetup.lua).

local PICKER_PATH = "skin.pickerSeen"
local pickerTarget       -- the one-shot PLAYER_REGEN_ENABLED target, while a start is held
local pickerTimer        -- the frame after that edge, where the held start runs (performance-§13)
local quietClose = false -- true while NS.HideSkinPicker takes the picker down
local previewEpoch = 0   -- bumped by a hide that drops the restore; a hook built before it writes nothing

--- The Options instance (settings/OptionsSetup.lua's NS.Settings.Helpers), read at call time: it
--- loads after this file.
local function options() return NS.Settings and NS.Settings.Helpers end

--- The player's close: the picker seen, and nothing else. The library's put-back already wears the
--- stored choice, so the skin is not this callback's to move.
local function pickerClosed()
    if quietClose then return end
    local Store = NS.db and NS.Settings and NS.Settings.Store
    if not (Store and Store.Set) then return end
    Store.Set(PICKER_PATH, true)
end

--- Unlocked: the state the eye shows and the launcher's isLocked reads the other way round.
local function unlocked()
    local prof = NS.db and NS.db.profile
    return prof ~= nil and not prof.locked
end

--- One showing's preview hook (THE EYE, above). A hide that must not restore (a profile copy or
--- reset) bumps previewEpoch, so every hook built before it writes nothing, a restore the library
--- parks past combat included. Every hook, not only the last built: a spec the library never took
--- (a /kcd skin refused in combat, a notice already seen) must not leave the shown one armed.
local function newPreview()
    local epoch = previewEpoch
    local pv = { mode = "unlock", isActive = unlocked, isShown = unlocked }
    local function lock(v) if epoch == previewEpoch and NS.SetLocked then NS.SetLocked(v) end end
    pv.enter = function() lock(false) end
    pv.exit = function() lock(true) end
    return pv
end

function NS.SkinPickerSpec()
    return {
        owner = addonName, get = NS.SkinChoice, set = NS.WriteSkinChoice,
        -- The gear's default: O.OpenOptionsPanel("general"), the key settings/General.lua gave
        -- RegisterOptionsPage, then O.SelectTab("general", "Appearance"), the Skin tab's key.
        page = "general", tab = "Appearance",
        preview = newPreview(),
        onClose = pickerClosed,
    }
end

local function dropPickerDeferral()
    if pickerTimer then pickerTimer:Cancel(); pickerTimer = nil end
    if pickerTarget then pickerTarget:UnregisterAllEvents(); pickerTarget = nil end
end

local function inCombat()
    return (_G.InCombatLockdown and _G.InCombatLockdown()) == true
end

--- True while this profile has not closed the picker and the addon stands up.
local function pickerDue()
    if stored(PICKER_PATH) ~= false then return false end
    return not (NS.IsDown and NS.IsDown())
end

--- This addon's own close (the stand-down, a profile event): unmarked. `dropPreview` (a profile copy
--- or reset) also leaves the lock as the profile now has it.
function NS.HideSkinPicker(dropPreview)
    dropPickerDeferral()
    if dropPreview then previewEpoch = previewEpoch + 1 end
    local O = options()
    if not (O and type(O.HideSkinPicker) == "function") then return end
    quietClose = true
    local ok, err = pcall(O.HideSkinPicker)
    quietClose = false
    if not ok then error(err, 0) end
end

--- Show the picker when this profile has not seen it: answers the library's frame, or nil,
--- "queued" while another Ka0s addon's picker is up (it shows when that one closes), or nil.
--- `fromIdle` (OnEnable's idle job, core/KickCD.lua) only ever shows: on a profile that has seen the
--- picker it leaves alone a picker the player opened with `/kcd skin` since the loading screen. The
--- hide arm is for a profile event, which asks with no argument.
function NS.MaybeShowSkinPicker(fromIdle)
    local O = options()
    if not (O and type(O.SkinPicker) == "function") then return nil end
    if not pickerDue() then
        if not fromIdle then NS.HideSkinPicker() end
        return nil
    end
    if inCombat() then
        if pickerTarget then return nil end
        pickerTarget = NS.NewBusTarget and NS.NewBusTarget()
        if not pickerTarget then return nil end
        -- A frame after the combat edge, never in it (performance-§13): the regen frame carries
        -- every addon's deferred combat work. A handle dropPickerDeferral (and so the stand-down)
        -- cancels.
        NS.SafeRegisterEvent(pickerTarget, "PLAYER_REGEN_ENABLED", function()
            pickerTarget:UnregisterAllEvents()
            if pickerTimer then return end
            pickerTimer = _G.C_Timer.NewTimer(0, function()
                pickerTimer = nil
                dropPickerDeferral()
                -- The flush of the hold logged below (debug-logging-§8, deferred work): shown, or
                -- waiting for another Ka0s addon's picker to close. Held again, in a new fight,
                -- writes its own line.
                local frame, why = NS.MaybeShowSkinPicker(fromIdle)
                if frame then
                    NS.Debug("State", "skin picker shown: combat ended")
                elseif why then
                    NS.Debug("State", "skin picker not shown: %s", why)
                end
            end)
        end, NS.State and NS.State.rejectedEvents)
        NS.Debug("State", "skin picker held: in combat")
        return nil
    end
    return O.SkinPicker(NS.SkinPickerSpec())
end

-- ── the one-time skin notice (LibKa0s OptionsSkinPicker minor 9, SG-L3) ────────────────────────
-- A release that wants every account to learn skins exist raises lib.SKIN_NOTICE_VERSION. The first
-- addon to ask in a session claims the notice and shows the picker; every other addon records the
-- version and stays quiet. The record is `db.global.skinNotice`, a number: account-wide, so a profile
-- switch never shows it twice. In combat nothing is claimed, and the library's O.SkinNoticeArm
-- (OptionsSkinPickerQueue minor 2, LibKa0s v1.129.0, LIB-PCS-25) owns the retry: ONE cancelable
-- timer that asks again until combat ends. While NS.IsDown answers true an ask only records a notice
-- another addon claimed (SG-L3) and answers "standdown"; a retry that fires stood down does nothing.
-- The stand-down puts the retry out (NS.CancelSkinNotice; slash-commands-§7, KCD-3).
local notice = nil

--- Cancel a pending combat retry of the notice. The stand-down calls it; a later login asks again.
function NS.CancelSkinNotice()
    if notice then notice.Cancel() end
end

local function noticeGlobal()
    local d = NS.db
    return d and d.global or nil
end

local noticeStore = {
    get = function() local g = noticeGlobal(); return g and g.skinNotice or nil end,
    set = function(v) local g = noticeGlobal(); if g then g.skinNotice = v end end,
}

function NS.MaybeShowSkinNotice()
    local O = options()
    if not (O and type(O.SkinNoticeArm) == "function" and noticeGlobal()) then return nil, "unavailable" end
    notice = notice or O.SkinNoticeArm(NS.SkinPickerSpec, noticeStore, {
        isStoodDown = function() return NS.IsDown ~= nil and NS.IsDown() end,
    })
    return notice.Ask()
end

local pickerFirstRun = NS.MaybeShowSkinPicker
function NS.MaybeShowSkinPicker(fromIdle)
    local frame, why = NS.MaybeShowSkinNotice()
    if frame or why == "queued" then return frame, why end
    return pickerFirstRun(fromIdle)
end

--- `/kcd skin` (the reserved verb, LibKa0s v1.82.0's O.SkinVerb, OptionsSkinPicker minor 3, ruling
--- D-16): the picker a new profile shows, on demand, whatever skin.pickerSeen says. The dispatcher
--- refuses it while the addon is disabled (NS.FEATURE_VERBS, core/KickCD.lua); in combat the library
--- prints its gray line on every call; it prints its own queued and unavailable lines too. Without
--- LibKa0s the Options stub answers nil, "absent" and this prints the library-absent line. A close
--- marks the profile seen, as the first-run picker's does. Answers the frame, or nil and the reason.
function NS.RunSkinVerb()
    local O = options()
    local win, why
    if O and type(O.SkinVerb) == "function" then
        win, why = O.SkinVerb(NS.SkinPickerSpec())
    else
        why = "absent"
    end
    if win == nil and why == "absent" and NS.Util and NS.Util.print then
        NS.Util.print(L["%s is unavailable: the LibKa0s library did not load."]:format("/kcd skin"))
    end
    return win, why
end

-- ── the degraded arm ─────────────────────────────────────────────────────────────────────────

if not Skin then
    local function color(name)
        local c = NS.SKIN_FALLBACK[name]
        if c then return c[1], c[2], c[3], c[4] or 1 end
    end
    local function noop() end
    local S = { owner = addonName, apiVersion = 3, FROM_SKIN = "@skin" }
    -- Every vocabulary name answers, and a primitive with no host meaning is a no-op that never
    -- raises: without the library every KickCD frame keeps the look it builds itself. The list is
    -- LibKa0s-Skin-1.0's VOCAB; tests/test_surface_parity.lua holds this table to the live facade
    -- key for key.
    for _, name in ipairs({
        "Shell", "Panel", "Inset", "FadeRegions", "FadeNineSlice", "Button", "WhiteButtonLabel",
        "StateButtonLabel", "EditBox", "Checkbox", "Dropdown", "ScrollBar", "Tab", "SetTabSelection",
        "CloseButton", "PageButton", "SquareIcon", "SortHeaderBar", "Font", "White", "ApplyBarFill",
        "GetAccentColor", "GetPanelColor", "GetFont",
        "TitleBar", "Divider", "Footer", "Card", "Slider", "NavItem", "Drawer", "ListRow", "MenuFrame",
        "Tooltip", "Strip", "Cover", "Text", "ChartStyle", "BarStyle", "IconBorder", "GlowColor",
        "BarTexture", "FontFlags", "HudFontSize", "Mark", "HoverArt",
        -- LibKa0s v1.85.0: nil is each getter's degraded answer. The three colors answer nothing,
        -- so the stored color draws; HudShadow's nil is "the stored shadow stands". BarGloss draws
        -- nothing: no skin, no gloss.
        "HudTextColor", "HudLabelColor", "BarFillColor", "HudShadow", "BarGloss",
        -- LibKa0s v1.85.0 (Skin minor 16): with no library there is no header band, so Band answers
        -- nil and Header places nothing. KickCD draws no window header of its own.
        "Band", "Header",
    }) do S[name] = noop end

    S.Token = function(name) return NS.SKIN_FALLBACK[name] end
    S.Color = color
    -- LibKa0s v1.129.0 (Skin minor 19): `text` in the token's color as an inline escape, from the
    -- host copy; the text alone for a token the copy does not hold, as the live facade answers.
    S.Escape = function(token, text)
        local r, g, b = color(token)
        if type(r) ~= "number" then return tostring(text) end
        local function byte(v) return math.floor(math.max(0, math.min(1, v)) * 255 + 0.5) end
        return ("|cff%02x%02x%02x%s|r"):format(byte(r), byte(g), byte(b), tostring(text))
    end
    -- A HUD value that follows the skin keeps the player's stored value when the host copy holds no
    -- token for it, so a degraded HUD draws what it drew before skins rather than nothing.
    S.Resolve = function(kind, value, fromSkin)
        if fromSkin or value == S.FROM_SKIN then
            local t = S.Token(kind)
            if t ~= nil then return t end
            if value == S.FROM_SKIN then return nil end
        end
        return value
    end
    S.OnLooksChanged = function(fn) return fn end   -- the skin never changes without the library
    S.IsEnabled = function() return false end
    S.GetStyle = function() return "ka0s:" .. DEFAULT end
    S.Text = function(fs, role)
        local r, g, b, a = color(role == "title" and "title.text" or ("text." .. tostring(role)))
        if r and fs and fs.SetTextColor then fs:SetTextColor(r, g, b, a) end
    end
    S.GetFont = function() return _G.STANDARD_TEXT_FONT end
    -- LibKa0s v1.85.0 (SkinPaintExtras minor 16): no skin, so the stored three stand. Never a no-op:
    -- a host drawing on its answer would lose the player's border.
    S.BarBorder = function(style, show, size) return style, show, size end
    S.ChartStyle = function() return {} end
    S.BarStyle = function() return {} end
    -- Never nil, as the live ones (a nil reads as "no flags" to SetFont, and SetFont refuses a nil
    -- size): a picked flag as stored, "OUTLINE" for From skin (the HUD's old default); a size as
    -- stored, unscaled (no skin to measure against), 12 for none.
    S.FontFlags = function(v)
        if type(v) == "string" and v ~= S.FROM_SKIN then return v end
        return "OUTLINE"
    end
    S.HudFontSize = function(size)
        local n = tonumber(size)
        return (n and n > 0) and n or 12
    end
    -- LibKa0s v1.85.0 (SkinPaintExtras minor 9): a string a caller concatenates, so never nil. The
    -- same markup in the art's own color, there being no tint to read.
    S.MarkText = function(path, size)
        size = size or 14
        return ("|T%s:%d:%d|t"):format(path, size, size)
    end
    -- LibKa0s v1.85.0 (SkinPaintExtras minor 14): the one member that must draw, or a HUD string has
    -- no face. Flags through the real S.FontFlags above, so a stored "@skin" never reaches SetFont.
    -- Both shadow arms are written, so turning a row off clears it. The Options doc's stub: with the
    -- library absent a stored shadow does not draw on a 12.0.7 client, and that is accepted.
    S.HudFont = function(fs, opts)
        opts = type(opts) == "table" and opts or {}
        local face = opts.face
        if type(face) ~= "string" or face == "" then face = _G.STANDARD_TEXT_FONT end
        if type(face) ~= "string" then return nil end
        fs:SetFont(face, S.HudFontSize(opts.size), S.FontFlags(opts.flags))
        local on = opts.shadow and true or false
        fs:SetShadowColor(0, 0, 0, on and 1 or 0)
        fs:SetShadowOffset(on and 1 or 0, on and -1 or 0)
    end

    NS.Skin = S
    function NS.ApplySkinChoice() return false, false end
    function NS.ApplySkinIgnore() return false, false end
    function NS.ApplySkinOverride() return false end
    function NS.ApplySkinOutline() return false end
    -- Nothing to paint an AceGUI row with: stock AceGUI, as the client draws it.
    function NS.SkinPaintAce() return false end
    function NS.SkinPaintAceTree() return 0 end
    NS.SkinOnRelease = releaseByCallback
    function NS.SkinForget() end
    function NS.SkinPanelPainted() return false end
    return
end

-- ── the live seam ────────────────────────────────────────────────────────────────────────────

NS.Skin = Skin:For(addonName)
Skin:RegisterOwner(addonName, {
    label = L["Ka0s KickCD"],
    get = NS.SkinChoice,
    set = NS.WriteSkinChoice,
    -- The ready glow's yellow under Ka0s Default; every other skin answers glow.color (this file's
    -- header, "ONE OWNER TOKEN").
    tokens = {
        ["kc.glow"] = { default = { 1, 1, 0, 1 }, follow = "glow.color" },
    },
})

-- The one line a reload request earns on the path that has no popup of its own (a profile event
-- leaving an EllesmereUI that painted this session). The Skin tab raises the library's popup for
-- its own picks.
local RELOAD_LINE = L["Reload your interface (/reload) to finish changing the skin."]

local function say(line)
    if NS.Util and NS.Util.print then NS.Util.print(line) end
end

-- The AceGUI rows (SkinAce.lua). Each guards on the member, so a copy whose SkinAce secondary did
-- not attach paints nothing.
function NS.SkinPaintAce(widget)
    if type(Skin.PaintAce) ~= "function" then return false end
    return Skin:PaintAce(addonName, widget)
end

function NS.SkinPaintAceTree(container)
    if type(Skin.PaintAceTree) ~= "function" then return 0 end
    return Skin:PaintAceTree(addonName, container)
end

function NS.SkinOnRelease(widget, fn)
    if type(Skin.OnRelease) ~= "function" then return releaseByCallback(widget, fn) end
    return Skin:OnRelease(widget, fn)
end

function NS.SkinForget(frame)
    if type(Skin.Untrack) == "function" then Skin:Untrack(frame) end
end

-- The settings-panel scope, as the library's Options chrome reads it (OptionsIdList's icon edge).
-- A copy without the question answers false: a stock page is the safe reading.
function NS.SkinPanelPainted()
    if type(Skin.__PanelSkinned) ~= "function" then return false end
    return Skin:__PanelSkinned(addonName) == true
end

function NS.ApplySkinIgnore(panel, fonts)
    if type(Skin.SetIgnore) ~= "function" then return false, false end
    if panel == nil and fonts == nil then panel, fonts = storedIgnore() end
    local changed, reload = Skin:SetIgnore(addonName, panel, fonts)
    if reload then say(RELOAD_LINE) end
    return changed, reload
end

--- No argument applies the stored overrides; a nil half keeps that half, false or "" clears it
--- (the skin's own). A copy without SetOverride (a Skin major before minor 6) moves nothing.
function NS.ApplySkinOverride(font, texture)
    if type(Skin.SetOverride) ~= "function" then return false end
    if font == nil and texture == nil then font, texture = NS.SkinOverride() end
    return Skin:SetOverride(addonName, font, texture)
end

--- No argument applies the stored Font outline (load, the profile events); the outline row's
--- onChange passes its own value. The library reads an unknown mode as "hud". A copy without
--- SetOutline (a Skin major before minor 9) moves nothing.
function NS.ApplySkinOutline(mode)
    if type(Skin.SetOutline) ~= "function" then return false end
    if mode == nil then mode = NS.SkinOutline() end
    return Skin:SetOutline(addonName, mode)
end

--- No argument applies the stored pair AND the stored exceptions, overrides and outline
--- (NS:OnInitialize, the profile events); a nil half keeps that half and leaves the rest alone
--- (each skin row).
function NS.ApplySkinChoice(source, skin)
    local whole = source == nil and skin == nil
    if whole then source, skin = NS.SkinChoice() end
    local changed, reload = Skin:SetChoice(addonName, source, skin)
    if reload then say(RELOAD_LINE) end
    if whole then
        NS.ApplySkinIgnore()
        NS.ApplySkinOverride()
        NS.ApplySkinOutline()
    end
    return changed, reload
end
