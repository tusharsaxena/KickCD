-- core/Constants.lua
--
-- Named constants pulled out of individual modules so the value lives
-- in exactly one place and a reader doesn't have to puzzle out a magic
-- number's meaning at the use site. Loads early in the TOC (right after
-- core/Compat.lua) so every consumer can read KickCD.Const.* without
-- an existence check.
--
-- This file is intentionally tiny — it MUST stay free of any logic
-- (event registration, frame creation, etc.) so that loading it
-- early has no side effects. Add a constant here only if it is used
-- across modules or a comment at the use site has to explain it.

local addonName, NS = ...
local Const = {}
NS.Const = Const

-- Chat tag prepended to every user-facing chat line (slash-commands-§4). Single source of
-- truth: core/Util.lua's print() and any other chat-writing site reference
-- KickCD.PREFIX rather than hand-duplicating the escape sequence. Becomes
-- NS.PREFIX after the private-namespace migration.
NS.PREFIX = "|cff00ffff[KCD]|r"

-- Gray color opener for de-emphasized "notice" chat lines — an action the
-- user should see but not be alarmed by (e.g. a refused settings-open in
-- combat). Wrap the message BODY only (`GRAY .. text .. "|r"`); the cyan
-- [KCD] tag stays full-color. Canonical Ka0s notice styling (options-ui-§2).
NS.GRAY = "|cff9d9d9d"

-- ---------------------------------------------------------------------------
-- The message bus catalog (architecture-§4)
-- ---------------------------------------------------------------------------
--
-- Every bus message name, declared ONCE. Every SendMessage / RegisterMessage call site reads
-- NS.MSG.<KEY> and never types the literal: a misspelled literal is not an error anywhere, while a
-- misspelled key is caught at the call site. The one sender of each is named beside it (the MAY in
-- architecture-§4); docs/ARCHITECTURE.md's `## Message bus` table carries the payloads and every
-- consumer. The KEY is SCREAMING_SNAKE and the wire name's <Event> is PascalCase
-- (naming-cheatsheet): the casing of the key belongs to the key alone.
local MSG = {
    -- Sender: modules/Cooldowns.lua (Rebuild / Refresh), one per spell whose state moved.
    SPELL_STATE     = "Ka0s_KickCD_SpellState",
    -- Sender: settings/Panel.lua Helpers.FireConfigChanged, the one funnel every writer calls.
    CONFIG_CHANGED  = "Ka0s_KickCD_ConfigChanged",
    -- Sender: core/Database.lua fireProfileChanged (profile swap / copy / reset, ResetAllSpells).
    PROFILE_CHANGED = "Ka0s_KickCD_ProfileChanged",
    -- Sender: modules/IconGrid.lua IconGrid:Layout, once per unit instance.
    GRID_LAYOUT     = "Ka0s_KickCD_GridLayout",
    -- Sender: core/State.lua's combat listener, after each combat-flag write.
    COMBAT_STATE    = "Ka0s_KickCD_CombatState",
}

-- LibKa0s-Bus-1.0's Catalog validates the table once, here at load (the prefix, the key and
-- <Event> casing, no two keys on one wire name), and answers a STRICT copy: reading an undeclared
-- key raises "KickCD: no bus message named <KEY>" at the call site, for a publisher as well as a
-- subscriber. That closes the half the constant alone does not: CallbackHandler sends a nil
-- message name to nobody, silently. Only the catalog is taken from the major. Receivers keep
-- NS.NewBusTarget (core/KickCD.lua) and their AceAddon module targets, untracked.
--
-- Library absent: the plain table, the same keys and wire names, without the strict read. That is
-- the untracked-target stub's Catalog arm (options-ui-§1), reduced to the one member this file
-- takes; nothing else about the bus depends on the library.
local Bus = LibStub and LibStub("LibKa0s-Bus-1.0", true)
NS.MSG = Bus and Bus.Catalog(addonName, MSG) or MSG

-- ---------------------------------------------------------------------------
-- IconGrid: cooldown curve threshold
-- ---------------------------------------------------------------------------

-- Upper bound on the global cooldown duration. WoW's GCD is haste-modified
-- (typically 1.0–1.5s); 1.6s comfortably covers the unhasted case plus a
-- small fp epsilon. The alpha / tint / GCD-suppress curves in IconGrid are
-- evaluated against the cooldown's TOTAL length: a total ≤ this value is
-- "GCD only — show as ready", a total above it is "real CD — apply visual
-- states." Reading the REMAINING time instead conflates the tail of a real
-- cooldown with a GCD and brightens the icon ~1.5s early; see
-- evaluateByTotal in modules/IconGrid_Render.lua. Sub-second precision
-- isn't critical because the transition is a step, not a gradient.
Const.GCD_UPPER = 1.6

-- ---------------------------------------------------------------------------
-- IconGrid: the charges badge's anchor points (SC-7, settings-coverage/2026-12-24)
-- ---------------------------------------------------------------------------

-- The nine points of an icon the badge may be pinned to, in the dropdown's reading order
-- (settings/Icons.lua's Charges anchor point). modules/IconGrid_Render.lua takes a stored value
-- only from this set, so a hand-edited token falls back to BOTTOMRIGHT, where the badge always sat.
Const.CHARGES_ANCHORS = {
    "TOPLEFT", "TOP", "TOPRIGHT",
    "LEFT", "CENTER", "RIGHT",
    "BOTTOMLEFT", "BOTTOM", "BOTTOMRIGHT",
}
Const.CHARGES_ANCHOR_SET = {}
for _, p in ipairs(Const.CHARGES_ANCHORS) do Const.CHARGES_ANCHOR_SET[p] = true end

-- ---------------------------------------------------------------------------
-- IconGrid: ready-glow knobs
-- ---------------------------------------------------------------------------

-- The per-style knobs of a ready glow, one entry per knob, in the order the
-- Ready glow tab draws them. Read by settings/Icons.lua (one row per knob per
-- slot, `units.<unit>.icons.{primary,secondary}Glow<leaf>`) and by
-- modules/IconGrid_Render.lua (the clamp, the fallback, and the driver's knob
-- name, the leaf with its first letter lowered). `styles` names the glow types a
-- knob applies to; under any other type its row is dimmed and the value unused.
--
-- The set, the ranges and the defaults are shared with Ka0s Drop Watcher's
-- upgrade glow, so both addons read the same; this one is driven through
-- LibKa0s-Glow-1.0. AutocastFrequency steps by 0.025, half the other
-- frequencies' step, so that its default of 0.125 is one of the slider's own
-- stops (SR-1, docs/settings/2026-12-30). The defaults restate
-- defaults/Profile.lua's, which stays the profile's source (savedvariables-§2);
-- tests/test_icongrid_glow_knobs.lua holds the two equal. PixelLength 0 means
-- "automatic": the library sizes the lines from the frame. Every default is
-- the value the library takes for nil (ButtonFrequency 0.25 is its nil
-- throttle of 0.01), so a profile that never touched a knob keeps the look it
-- had before the knobs existed.
Const.GLOW_KNOBS = {
    { leaf = "ButtonFrequency",   styles = { button = true },   kind = "number", min = 0.05, max = 2,  step = 0.05, default = 0.25 },
    { leaf = "ProcDuration",      styles = { proc = true },     kind = "number", min = 0.25, max = 3,  step = 0.25, default = 1 },
    { leaf = "ProcStartAnim",     styles = { proc = true },     kind = "bool",   default = true },
    { leaf = "PixelLines",        styles = { pixel = true },    kind = "number", min = 1,    max = 20, step = 1,    default = 8 },
    { leaf = "PixelFrequency",    styles = { pixel = true },    kind = "number", min = 0.05, max = 2,  step = 0.05, default = 0.25 },
    { leaf = "PixelLength",       styles = { pixel = true },    kind = "number", min = 0,    max = 20, step = 1,    default = 0 },
    { leaf = "PixelThickness",    styles = { pixel = true },    kind = "number", min = 1,    max = 6,  step = 1,    default = 1 },
    { leaf = "PixelBorder",       styles = { pixel = true },    kind = "bool",   default = true },
    { leaf = "AutocastParticles", styles = { autocast = true }, kind = "number", min = 1,    max = 12, step = 1,    default = 4 },
    { leaf = "AutocastFrequency", styles = { autocast = true }, kind = "number", min = 0.05, max = 2,  step = 0.025, default = 0.125 },
    { leaf = "AutocastScale",     styles = { autocast = true }, kind = "number", min = 0.5,  max = 3,  step = 0.1,  default = 1 },
    { leaf = "XOffset", styles = { pixel = true, autocast = true, proc = true }, kind = "number", min = -10, max = 10, step = 1, default = 0 },
    { leaf = "YOffset", styles = { pixel = true, autocast = true, proc = true }, kind = "number", min = -10, max = 10, step = 1, default = 0 },
}

-- ---------------------------------------------------------------------------
-- Castbar: spell-name FontString insets
-- ---------------------------------------------------------------------------

-- Pixel inset used when the cast bar's name FontString is anchored
-- INSIDE the bar itself (the default position for HORIZONTAL bars).
-- Distance from the bar's edge to the text — visually the gap that
-- prevents the name from touching the bar border.
Const.CASTBAR_INSIDE_INSET  = 4

-- Pixel inset used when the cast bar's name FontString is anchored
-- OUTSIDE the bar (e.g. the "name floats above the bar" layout for
-- vertical orientations). Symmetric to CASTBAR_INSIDE_INSET so the
-- visual gap is identical regardless of which side the text lives on.
Const.CASTBAR_OUTSIDE_INSET = 4

-- ---------------------------------------------------------------------------
-- Settings panel: header layout
-- ---------------------------------------------------------------------------

-- PANEL_PADDING_X is deliberately absent. The horizontal inset from the
-- panel's left and right edges to its header / divider / body is
-- LibKa0s-Options-1.0's, published on the instance as `Helpers.PADDING_X`
-- and applied by the library's own header and EnsureScroll. options-ui-§8
-- forbids a host copy: the host copy is the one that goes stale, and the
-- whole point of extracting the panel chrome is that the panels cannot
-- drift apart. Read it off the instance; never restate the number here.
--
-- PANEL_HEADER_TOP and PANEL_HEADER_HEIGHT are deliberately absent too, and
-- unlike PADDING_X they are not even readable: the title inset and the
-- divider offset are `lib.LAYOUT.HEADER_TOP` / `HEADER_HEIGHT`, which
-- LibKa0s-Options-1.0 marks INTERNAL. The library's own header builder draws
-- the title, the Defaults button and the divider from them, the instance
-- publishes neither, and `lib.LAYOUT` is never handed to a host. So there is
-- nothing to read and nothing to restate: do not reach into `lib.LAYOUT`
-- from here. A future widget that truly needs a header metric is a request
-- for the library to publish it, not a host constant.
-- tests/test_constants.lua's restatement lint keeps all three out.

-- ---------------------------------------------------------------------------
-- Debug console: shipped monospace font
-- ---------------------------------------------------------------------------

-- The face, by NAME. This is what LibSharedMedia is keyed on, because a name is
-- portable across installs where a path names one addon's folder.
-- core/MediaSetup.lua registers it at load.
Const.FONT_MONO_NAME = "JetBrains Mono"

-- Monospace TTF so the debug console's timestamps and [tags] line up regardless of
-- the user's installed fonts (debug-logging-§2), applied at 10pt. The bytes ship inside
-- the VENDORED LibKa0s payload (libs/LibKa0s/media/fonts/, OFL license beside
-- them) rather than under this addon's own media/ — one copy for the whole
-- collection, one license to track. core/MediaSetup.lua resolves the path, which
-- is why its TOC line sits above this file's.
--
-- THE FALLBACK IS A REAL CLIENT FONT, never a constructed path. SetFont accepts a
-- path to a file that is not there, fails to load it, and the text simply does not
-- draw — no error, no missing-file warning. A degraded install (no LibKa0s, so no
-- payload) gets Blizzard's own face and a console that is still readable.
Const.FONT_MONO = (NS.MediaFont and NS.MediaFont(Const.FONT_MONO_NAME))
    or _G.STANDARD_TEXT_FONT

-- ---------------------------------------------------------------------------
-- Specialization IDs
-- ---------------------------------------------------------------------------
--
-- Blizzard's numeric specialization IDs -- the FIRST return of
-- GetSpecializationInfo / GetSpecializationInfoForClassID, and the only
-- locale-invariant identity a spec has.
--
-- These are the keys used by defaults/Spells.lua and by
-- db.profile.spells[CLASS][specID]. Do NOT reintroduce the localized spec
-- NAME (GetSpecializationInfo's second return) as a lookup key: that was
-- issue #8, where a frFR Elemental Shaman derived "ELEMENTAIRE" and missed
-- defaults keyed "ELEMENTAL", silently tracking nothing. Names are for
-- DISPLAY only.
--
-- Values verified against the live ChrSpecialization DB2 export
-- (https://wago.tools/db2/ChrSpecialization). Pet specs, the per-class
-- "Initial" specs and Adventurer are deliberately absent -- the player can
-- never be in one while KickCD is tracking cooldowns.
Const.SPEC = {
    -- Death Knight
    BLOOD = 250, FROST_DK = 251, UNHOLY = 252,
    -- Demon Hunter (Devourer is new in 12.0 / Midnight)
    HAVOC = 577, VENGEANCE = 581, DEVOURER = 1480,
    -- Druid
    BALANCE = 102, FERAL = 103, GUARDIAN = 104, RESTORATION_DRUID = 105,
    -- Evoker
    DEVASTATION = 1467, PRESERVATION = 1468, AUGMENTATION = 1473,
    -- Hunter
    BEASTMASTERY = 253, MARKSMANSHIP = 254, SURVIVAL = 255,
    -- Mage
    ARCANE = 62, FIRE = 63, FROST_MAGE = 64,
    -- Monk
    BREWMASTER = 268, WINDWALKER = 269, MISTWEAVER = 270,
    -- Paladin
    HOLY_PALADIN = 65, PROTECTION_PALADIN = 66, RETRIBUTION = 70,
    -- Priest
    DISCIPLINE = 256, HOLY_PRIEST = 257, SHADOW = 258,
    -- Rogue
    ASSASSINATION = 259, OUTLAW = 260, SUBTLETY = 261,
    -- Shaman
    ELEMENTAL = 262, ENHANCEMENT = 263, RESTORATION_SHAMAN = 264,
    -- Warlock
    AFFLICTION = 265, DEMONOLOGY = 266, DESTRUCTION = 267,
    -- Warrior
    ARMS = 71, FURY = 72, PROTECTION_WARRIOR = 73,
}

-- WoW Forever's specialization ids (the Forever port, MKF-KC-07): ONE per class, keyed by the
-- class file token. Forever has nine classes and its ChrSpecialization (1.60.1.71037) carries one
-- class-named row each (1493 is the pet spec, deliberately absent); the three talent trees are
-- talent groups with no spec id. These key defaults/Spells_Forever.lua ([SPEC.WARRIOR]) and the
-- `forever` flavor of tools/seeds/seeds.py, which reads this table by name. No token carries an
-- underscore: SPEC_TOKEN's suffix strip below must never touch one. None collides with a Retail id.
Const.SPEC_FOREVER = {
    WARRIOR = 1491, PALADIN = 1486, HUNTER = 1485, ROGUE = 1488, PRIEST = 1487,
    SHAMAN = 1489, MAGE = 1482, WARLOCK = 1490, DRUID = 1484,
}

-- specID -> English display token, for log lines, `/kcd spells list` output
-- and the v2 -> v3 spell-key migration. Deliberately the ENGLISH token even
-- on a localized client: it is what bug reports quote and what the slash
-- commands accept, so it must not drift with the user's locale.
--
-- Four spec names are shared across classes (Frost, Holy, Protection,
-- Restoration), so Const.SPEC has to disambiguate them with a class suffix.
-- The reverse map strips that suffix back off -- the specID already carries
-- the class, so "FROST" is unambiguous once you have the number.
Const.SPEC_TOKEN = {}
for token, specID in pairs(Const.SPEC) do
    Const.SPEC_TOKEN[specID] = (token:gsub("_[A-Z]+$", ""))
end

-- ---------------------------------------------------------------------------
-- Frame layering: the one layers table (frame-layering-§5, item 030)
-- ---------------------------------------------------------------------------
--
-- Every SetFrameStrata and SetFrameLevel in core/, modules/ and settings/ reads this table, and
-- every level is relative: `base:GetFrameLevel() + LEVEL.<NAME>`, never an absolute number
-- (frame-layering-§3; tests/test_layers.lua holds both rules and the order below). The addon's
-- whole stack, bottom to top:
--
--   MEDIUM (STRATA.HUD), one band per unit, over UIParent (LEVEL.HUD):
--     +1   the icon grid root (GRID). Inside each icon (LEVEL.ICON, over the button, itself grid + 1):
--            texture (button regions) < swipe +1 (FILL) < border +2 (BORDER) < glow host +3 (EFFECT)
--            < LibCustomGlow's frames, glow host + 1 (GLOW) < countdown and charges on a mouse-off
--            text overlay +5 (OVERLAY). Text over the glow is the owner's CALL-06 (2026-10-24).
--     +21  the cast bar root (CASTBAR): it draws over its grid wherever the two overlap, the live
--          thing on top. Inside it (LEVEL.CASTBAR): backgrounds and icon (root regions) < the bar
--          container root + 1 (CONTAINER) < the two StatusBars container + 1 (FILL) < the borders
--          root + 3 (BORDER) < spark, name and time on the overlay container + 3 (OVERLAY).
--     +26  the unit label, grid + 25 (LABEL): parented to the grid for visibility, it clears the
--          cast bar's content too, so a label attached to the bar draws on it. Re-set after every
--          SetParent, which re-derives the level.
--     +40  both drag handles (HANDLE), each as a DragHandle `level` offset over its own parent, so
--          a handle is never under the other display of its unit; the help mark rides at + 1.
--   The Target and Focus bands are equal; the two units are placed apart by default.
--
--   The sim strip on a grid or a free cast bar (modules/SimStrip.lua, AD-88-KC) is the library's
--   HUD dock: its strata is its display's and its level the display's + 5 (LibKa0s Widgets minor
--   27), set by the library, so there is no MARKER slot here.
--
--   Library- and Blizzard-owned, relied on and never set here (frame-layering-§6): the debug
--   console, perf panel and sim panel DIALOG and toplevel (raised on click, re-raising a shown
--   StaticPopup); the console's copy window FULLSCREEN; the library menu, autocomplete, AceGUI
--   pullouts and color picker FULLSCREEN_DIALOG; the reorder ghost and GameTooltip TOOLTIP; the
--   library resize grip window + 10, reorder drop line row + 20 and row box row - 1; the Settings
--   panel HIGH; StaticPopups DIALOG; the LibDBIcon minimap button MEDIUM / 8, fixed.
Const.LAYERS = {
    STRATA = {
        HUD = "MEDIUM",
        -- SC-6 (settings-coverage/2026-12-24): the strata General > Advanced > Frame strata offers
        -- (frame-layering-§1's player set), bottom to top. HUD above is the default and the fallback.
        CHOICES = { "BACKGROUND", "LOW", "MEDIUM", "HIGH" },
    },
    LEVEL = {
        -- Over UIParent: one unit's HUD band.
        HUD = { GRID = 1, CASTBAR = 21, LABEL = 25, HANDLE = 40 },
        -- Over the icon button (the glow's GLOW is over its host, LibCustomGlow's frameLevel).
        ICON = { FILL = 1, BORDER = 2, EFFECT = 3, GLOW = 1, OVERLAY = 5 },
        -- Over the cast bar root (CONTAINER, BORDER) or its bar container (FILL, OVERLAY).
        CASTBAR = { CONTAINER = 1, FILL = 1, BORDER = 3, OVERLAY = 3 },
    },
}
