-- settings/General.lua
--
-- General canvas panel. FOUR tabs, in strip order: Master controls, Advanced (Frame strata, SC-6
-- of the 2026-12-24 settings coverage run, under Displays; and the one sim.stepDelay slider,
-- R3-SIM-KC, under Simulator, folded in from its own one-row tab by the 2026-12-25 settings
-- review, PF-2), Window (the library's three fade rows and Tool window scale, O.FadeRows, LibKa0s#98 and #167),
-- then Skin (skinning-§3, the library's O.AppearanceTab, keyed "Appearance" and labeled "Skin";
-- last, as the page has no Keybindings tab). The strip follows each group's first declared row,
-- so the Advanced and Window rows are declared ahead of the skin rows.
-- The per-unit rows filed under the `Units` group below are skipRender and drawn
-- by the Units page's band instead (KIC-L01/L02, item 020), so that group is no
-- tab here (RenderTabbedSchema's untabbedSkipRender).
--
-- The first tab is the collection's canonical Master controls block
-- (options-ui-§15) and it is COMPOSED, not written out: H.MasterControls emits
-- EIGHT canonical rows from one declaration, and the afterGroup it returns draws
-- the closing Reset position / Reset all settings button pair.
--
-- EIGHT, not ten. options-ui-§15's canonical table's last line IS the button pair, so
-- counting "the canonical rows, plus the button-pair hook" counts those two
-- twice. What the composer emits is `enabled`, `visibility`, `scale`, `alpha`,
-- `locked`, -- since compose minor 19 -- the session-only Sim mode row
-- `state.sim`, `state.debugConsole` and -- since compose minor 7 -- the minimap
-- button's `global.minimap.shown`. The two resets are actions rather than
-- settings -- an anchor is not a key=value the schema covers -- which is why
-- they are a button pair and not rows.
--
-- NO TEST MODE ROW, by the standard's own exemption (options-ui-§15, v2.49.0):
-- unlocking already shows the grids and the cast bar's placeholder, so Lock
-- frame is the switch, and a Test mode checkbox would be a second switch for
-- the same state. Hence no `testModePath` here and no `/kcd test` verb -- which
-- is also why Sim mode, the row the owner asked for "next to test", sits beside
-- Lock frame instead (compose minor 19), and Debug console and Minimap button
-- then share the line below it.
--
-- WHY ONE TAB. "Appearance" used to be a section of its own, holding master
-- scale and master alpha. Two rows whose LABELS both say Master is not a second
-- subject, it is the same subject broken over a click: enable, visibility, lock,
-- scale and alpha are all the addon-as-a-whole, and options-ui-§15 puts all five
-- under one tab anyway. The Units tab that followed it -- the per-unit enables
-- and the Focus link -- moved to the Units page's band in item 020 (KIC-L01/L02):
-- everything about one unit now sits on the page that picks the unit.
--
-- Every schema entry here is automatically wired into /kcd get|set,
-- so adding a new General option = one row in this file.

local _, NS = ...
local L      = NS.L
local H      = NS.Settings.Helpers
local Store  = NS.Settings.Store

-- Through the seam's registry (settings/SchemaSetup.lua), so Store.FindRow
-- indexes the row the moment it lands.
local function add(t) Store.AddRows({ t }) end

-- Master controls — the canonical tab (options-ui-§15), COMPOSED rather than
-- typed out (options-ui-§16). H.MasterControls emits the canonical set in the
-- one order nine addons share:
--     [Enable KickCD]   | [General visibility]
--     [Master scale]    | [Master alpha]
--     [Lock frame]      | [Sim mode]
--     [Debug console]   | [Minimap button]
-- and hands back the afterGroup that closes the tab with its button pair:
--     [Reset position]  | [Reset all settings]
--
-- The Debug console is the composer's SESSION-ONLY row now, not the bespoke
-- SessionToggle this page used to draw beside Lock frame. It still shows/hides
-- the console WINDOW and still never persists — the get/set pair wired onto
-- the row below is where its value lives — but it is a schema row, so
-- `/kcd get|set|list state.debugConsole` reaches it like anything else.
--
-- The group's rows MUST stay contiguous: RenderTabbedSchema partitions by
-- `group` in declaration order, and a row filed under a group the array has
-- already left prints that tab a second time.
local masterRows, masterTail = H.MasterControls{
    prefix           = "",
    page             = "general",
    addonName        = "KickCD",
    debugConsolePath = "state.debugConsole",
    -- The minimap button's visibility (launcher-§3), composed since compose
    -- minor 7. VERBATIM and unprefixed like the console path, and for the same
    -- reason in a different store: LibDBIcon's table lives in db.GLOBAL, outside
    -- this block's profile prefix. STORED, not session -- a button the player
    -- hid stays hidden across a reload. The row's boolean says SHOWN while
    -- LibDBIcon's key says hidden, so the inversion is ours and lives on the
    -- row's own get/set (wired below), never in the composer.
    -- The path reads in the row's sense (launcher-§3, v2.65.0) while the store
    -- stays LibDBIcon's `hide`: no `shown` key is ever written.
    minimapPath      = "global.minimap.shown",
    -- The two stored values this addon does not share with the canonical block.
    -- PASSED, never edited into the composer: the composer must not change what
    -- is stored, and `visibility` has shipped as
    -- "target_casting_interruptible" since the addon's first release.
    defaults         = {
        visibility   = "target_casting_interruptible",
        debugConsole = false,
    },
    -- Unlocking IS this addon's test mode (no Test mode row, above), so Lock
    -- frame takes the library's one tooltip for that shape (KIC-L-new4, XC-05).
    -- No host text and no `notes.locked`: the combat clause the library leaves
    -- to the host is added only once KickCD's lock behavior in combat has been
    -- verified in game.
    lockIsPreview    = true,
    -- Master scale and Master opacity do not reach the cast bars, which have their own (SC-26), so
    -- each row says so after its canonical tooltip: `notes`, the only way a host extends the composed
    -- words (options-ui-§15; PF-1 of the 2026-12-25 settings review).
    notes            = {
        scale = L["The cast bars keep their own Cast bar scale (Units > Cast bar > Size and position)."],
        alpha = L["The cast bars keep their own Cast bar opacity (Units > Cast bar > Size and position)."],
    },
    -- Sim mode (compose minor 19, R6-SIM; R7-SIM): the ONE sim pair core/SimSetup.lua defines and
    -- the launcher's Sim mode entry takes too. The box reads ticked while the sim step panel is shown
    -- or a sim runs; ticking runs the bare `/kcd sim` verb (which opens the panel), and unticking
    -- runs `/kcd sim stop` if a sim runs and hides the panel. A session row at the library's default
    -- path `state.sim`, with the pair as its own get / set: nothing is stored. No Test mode row here,
    -- so the composer puts it beside Lock frame, Debug console then opening the next line with
    -- Minimap button beside it. modules/Sim.lua repaints an open page from the sim's listener and
    -- from the step panel's OnShow and OnHide.
    isSimMode        = NS.IsSimMode,
    toggleSim        = NS.ToggleSim,
    onResetPosition  = function() H.ResetIconPosition() end,
    -- The press is refused in combat by the library (its button pair, `[Cfg] button Reset all
    -- settings refused`); the popup's Yes asks again, below, since the popup outlives the press.
    onResetAll       = function() StaticPopup_Show("KICKCD_RESET_ALL") end,
}
H.AddComposed(masterRows, { panel = "general", section = "general" })

-- THE ONE OVERRIDE, and it is a ratified deviation from options-ui-§15's value
-- list — see docs/ARCHITECTURE.md's `## Documented deviations`. KickCD's
-- visibility is CAST-state driven: "when the target is casting an interruptible
-- spell" is the mode the whole addon exists for, and the canonical Always /
-- Only in combat / Only out of combat / Never cannot express it. The stored
-- KEYS are untouched, so nothing migrates; only the option list and the prose
-- describing it differ. The row's position, label and pairing stay the
-- composer's.
local visibilityRow = Store.FindRow("visibility")
if visibilityRow then
    visibilityRow.values  = {
        ["always"] = L["Always"],
        ["in_combat"] = L["In combat"],
        ["target_casting"] = L["When the tracked unit is casting"],
        ["target_casting_interruptible"] = L["When the tracked unit is casting an interruptible spell"],
    }
    visibilityRow.sorting = {
        "always", "in_combat", "target_casting", "target_casting_interruptible",
    }
    visibilityRow.tooltip = L["When KickCD's displays (icon grids, cast bars and labels) are shown. A unit's own Unit visibility (Units > Icons > Visibility) can override it. Enable KickCD still wins: off hides everything."]
    -- The library's default sentence goes after these words (LibKa0s#168).
    visibilityRow.defaultAfter = visibilityRow.tooltip
end

-- ── The three composed rows that carry this addon's own behavior ──────────
--
-- Wired here, beside the override above, because the composer declares the
-- rows and only the host knows what they do. On a library-less load the
-- composer is hollow, none of the three exists, and nothing is wired; the
-- host verbs that write `enabled` and `locked` then land through the seam's
-- writeThrough list (settings/SchemaSetup.lua).

-- THE MASTER SWITCH, TAKEN IN THE SAME TURN AS THE WRITE (slash-commands-§7).
-- The row's onChange, because every surface that can flip it -- the checkbox,
-- `/kcd set enabled`, the `enable` / `disable` verbs and a Defaults that happens
-- to clear it -- lands on the one write seam, and the seam runs onChange BEFORE
-- it announces: a module that re-rendered first and stood down second would draw
-- one frame of an addon that is already off.
local enabledRow = Store.FindRow("enabled")
if enabledRow then
    enabledRow.onChange = function() NS.RefreshEnabledHold() end
end

-- The Debug console is SESSION state: the console WINDOW, never the debug
-- CAPTURE flag (debug-logging-§5), which stays on the in-window "Debug: ON/OFF"
-- button and `/kcd debug on|off`. The composer emits its path verbatim
-- (`state.debugConsole`) and marks it sessionOnly; this pair is where its value
-- lives, so the panel checkbox, `/kcd set` and the reset sweep all take the
-- addon's one write path (options-ui-§1) and nothing reaches the profile.
local consoleRow = Store.FindRow("state.debugConsole")
if consoleRow then
    consoleRow.get = function() return NS.DebugLog ~= nil and NS.DebugLog:IsShown() end
    consoleRow.set = function(on)
        if not NS.DebugLog then return end
        if on then NS.DebugLog:Show() else NS.DebugLog:Hide() end
    end
end

-- The GLOBAL store's one schema row, and the inversion is OURS rather than the
-- library's (launcher-§3):
--
--   * SCOPE. Every other stored row lives in db.PROFILE. LibDBIcon's table is
--     `db.global.minimap` and the standard fixes it there: a profile switch must
--     not move a player's buttons, and options-ui-§12's `Reset all settings`, a
--     profile reset by definition, must not un-hide a button the player
--     deliberately hid.
--   * SENSE. The row's label says SHOWN and LibDBIcon's key says HIDDEN. There
--     is ONE boolean -- the library writes it too, from its own right-click menu
--     -- so a second stored `minimap.shown` beside it would be a copy free to
--     disagree the first time either surface was used (anti-pattern #81). The
--     PATH is the row's CLI name, and launcher-§3 (v2.65.0) spells it in the
--     row's own sense: `global.minimap.shown` answers true while the button
--     shows. No `shown` key is ever written, which is why it can only be a
--     get/set pair on the row.
--
-- STORED, not session: settings/OptionsSetup.lua's `vetoedFromResetAll` keeps
-- it out of `Reset all settings` because it is not sessionOnly, and the seam's
-- `resetExempt` keeps it out of the General page's Defaults. The set calls
-- NS.Launcher:SetShown so the button follows the checkbox immediately; SetShown
-- writes `hide` again with the same value, which is harmless.
local minimapRow = Store.FindRow("global.minimap.shown")
if minimapRow then
    minimapRow.get = function()
        local t = NS.db and NS.db.global and NS.db.global.minimap
        return not (t and t.hide)
    end
    minimapRow.set = function(shown)
        local t = NS.db and NS.db.global and NS.db.global.minimap
        if t then t.hide = not shown end
        if NS.Launcher then NS.Launcher:SetShown(shown) end
    end
end

-- Per-unit ENABLE toggles (§Task 6). One row per NS.Units.LIST entry, driving
-- `/kcd set units.<unit>.enabled` and (via the seam's announce firing
-- Ka0s_KickCD_ConfigChanged{section="units"}) IconGrid/Castbar's
-- ReconcileUnits.
--
-- DRAWN BY THE UNITS PAGE'S BAND, beside the Unit picker (KIC-L01, item 020):
-- `skipRender` here, and Helpers.RenderUnitPanel (settings/Panel_Render.lua)
-- draws the selected unit's row as a PageBanner act over this row. The
-- STAMP STAYS `panel = "general"`, `section = "units"`, on purpose: the
-- General page's Defaults, Reset all and `/kcd list` (grouped by panel) behave
-- exactly as before, and both pages' Defaults tooltips say so (the WS-33
-- disclosure: settings/General.lua's Build below, settings/Grid.lua's).
--
-- ONE label for both units, "Enable this unit" (XC-16): it reads with the
-- band's Unit picker, whose noun it borrows. The switch gates the unit's icon
-- grid, cast bar (modules/Castbar.lua) and label (modules/UnitLabel.lua), so
-- the tooltip names all three.
for _, u in ipairs(NS.Units.LIST) do
    add{
        panel   = "general", section = "units", group = L["Units"],
        path    = "units." .. u .. ".enabled", unit = u, type = "bool",
        label   = L["Enable this unit"],
        desc    = L["Track this unit: its icon grid, cast bar and label. Off hides all three. Default: on."],
        default = true,
        skipRender = true,
    }
end

-- The Focus styling link. A real row, so `/kcd get|set|list|reset` reach it and
-- the General page's Defaults restores it (architecture-§5: a toggle the player
-- sets is a setting, and a setting with no row is a missing row). Only Focus has
-- one; Target is never linked.
--
-- `skipRender`: the row stays in the schema but the library does not draw it in
-- the flow. The Units page's band draws it beside the picker while Focus is the
-- unit in the band, paired with the Copy from Target button, as a PageBanner act
-- over this row -- so the tick writes through the seam like any row.
--
-- The onChange is STRUCTURAL, which no other row's is. Flipping the link changes
-- what the Units page's Icons, Cast bar and Text label entries DRAW (a linked
-- Focus entry is just the note, plus its alwaysPerUnit rows), so every page that
-- declared a renderer re-renders and the hidden ones repaint on their next show.
-- The CONFIG_CHANGED `units` that IconGrid / Castbar reconcile on comes from the
-- seam's announce, through the row's section.
--
-- ONLY WHEN THE LINK MOVED. A write that leaves it where it was (a Defaults on
-- an already-linked Focus, a repeated `/kcd set`) changes nothing any page
-- draws, so it skips the rebuild of every rendered page. Copy from Target relies
-- on this row for its refresh, and repaints by itself when the link does not
-- move (core/Units.lua).
--
-- The seam hands onChange the new value and nothing else, so the row stores
-- through its own `set`, which notes whether the stored link moved before it
-- writes, and onChange reads that note. Store.Get still reads the row straight
-- out of the profile: it has no `get` of its own.
local linkMoved = false
add{
    panel   = "general", section = "units", group = L["Units"],
    path    = "units.focus.link", type = "bool",
    label   = L["Link to Target"],
    desc    = L["Focus mirrors Target's icon grid, cast bar and label appearance. Untick to give Focus its own. Default: on."],
    default = NS.DEFAULT_PROFILE.units.focus.link,
    skipRender = true,
    set = function(value)
        local focus = NS.Units.Config("focus")
        linkMoved = focus ~= nil and focus.link ~= value
        if focus then focus.link = value end
    end,
    onChange = function()
        if linkMoved then H.RefreshAllPanels() end
    end,
}

-- ── The Advanced tab (SC-6, settings-coverage/2026-12-24; PF-2, settings-review/2026-12-25) ──
--
-- Two subsections: Displays (Frame strata) and Simulator (the step delay). Advanced was a one-row
-- tab the owner accepted at the coverage ruling; the 2026-12-25 settings review folded the one-row
-- Simulator tab into it (options-ui-§13's two-line floor, §21's shared family name: the pacing row
-- is a Simulator subsection of a schema-drawn General-page tab where one exists), so neither tab
-- sits under the floor and no stored path moved. The addon's own Advanced tab is the first after
-- Master controls and directly before Window (options-ui-§30), so its rows are declared before the
-- fade rows. Frame strata leads (most-used first, options-ui-§31). One strata for every HUD display, because the cast bar's band is placed over the
-- grid's and the label over both (frame-layering-§3): a strata per display could put a grid over
-- its own cast bar. The tooltip opens with the host's row-specific sentence in the glossary's Strata
-- pattern, naming the three displays it sets (options-ui-§33; PF-3 of the 2026-12-25 settings
-- review), then the library's strata tooltip over the row's own values, whose tier sentences no host
-- rewrites (frame-layering-§1 lets a row-specific sentence precede it, options-ui-§16 *A strata
-- row*), then the default (options-ui-§32's order). Section `general`: the grid's
-- ApplyGeneral and the bar's general branch re-apply it (NS.Util.HudStrata).
local STRATA_TEXT = { BACKGROUND = L["Background"], LOW = L["Low"], MEDIUM = L["Medium"], HIGH = L["High"] }
local STRATA_VALUES = {}
for _, s in ipairs(NS.Const.LAYERS.STRATA.CHOICES) do STRATA_VALUES[s] = STRATA_TEXT[s] end
local strataTip = H.StrataTooltip and H.StrataTooltip(NS.Const.LAYERS.STRATA.CHOICES) or ""
add{
    panel    = "general", section = "general", group = L["Advanced"],
    subgroup = L["Displays"],
    path     = "general.strata", type = "string",
    label    = L["Frame strata"],
    desc     = L["Which layer the icon grids, cast bars and labels draw in, all three together. A higher layer draws over a lower one."]
        .. " " .. (strataTip ~= "" and (strataTip .. " ") or "") .. L["Default: Medium."],
    default  = NS.DEFAULT_PROFILE.general.strata,
    values   = STRATA_VALUES,
    sorting  = NS.Const.LAYERS.STRATA.CHOICES,
}

-- The simulator's pace (R3-SIM-KC): Advanced > Simulator, the one slider (PF-2 of the 2026-12-25
-- settings review moved it here from its own one-row Simulator tab; path, section and default are
-- unchanged). Declared after Frame strata, so it is the tab's second subsection, and before the fade
-- and skin rows, so Advanced keeps its place in the strip and Skin stays last (skinning-§3).
-- The same path, range, default and validator as AbsorbTracker's and DpsRace's. The validator and
-- the range are modules/Sim.lua's, which loads before this file; Host.DelayAfter reads the stored
-- value at each step, so a change lands from the next step and the row needs no onChange. Its own
-- section, `sim`, which no module listens for: a pace change re-applies nothing.
add{
    panel    = "general", section = "sim", group = L["Advanced"],
    subgroup = L["Simulator"],
    path     = "sim.stepDelay", type = "number",
    label    = L["Simulation step delay (seconds)"],
    desc     = L["Paces /kcd sim: how many seconds the simulator waits between steps as it plays. A change takes effect from the next step. Default: 1 second."],
    default  = NS.DEFAULT_PROFILE.sim.stepDelay,
    min = NS.SimHost.STEP_DELAY_MIN, max = NS.SimHost.STEP_DELAY_MAX, step = NS.SimHost.STEP_DELAY_STEP,
    validate = function(v) return NS.SimHost.ValidStepDelay(v) end,
}

-- ── The Window tab (LibKa0s#98) ───────────────────────────────────────────
--
-- The library's three rows, O.FadeRows (OptionsAppearance minor 9): "Fade windows and displays",
-- "Fade-in duration (s)" and "Fade-out duration (s)", 0 to 1 s in 0.05 s steps, 0 = no fade, the
-- sliders disabled while the fade is off. Their words, ranges and defaults are the library's; the
-- paths are `general.fade`, `general.fadeIn` and `general.fadeOut` (defaults/Profile.lua), which
-- core/FadeSetup.lua registers as the owner's fade config, so the library reads them at every show
-- and hide and a write needs no onChange. `toolScale` adds the fourth, Tool window scale (LibKa0s#167;
-- `general.toolScale`, 0.5 to 2, 1), whose own onChange resizes the library's open windows. The group is the library's "Window". Declared after the
-- Advanced rows and before the skin rows, so the strip reads Master controls | Advanced | Window
-- | Skin (options-ui-§30: Window after the addon's own General tabs, before Skin). Its own section,
-- `window`, which no module listens for. On the degraded path the stub answers no rows and the
-- tab is not drawn.
--
-- The scale row's tooltip names what TOOL_SCALE lists (LibKa0s#179): the library windows KickCD opens and
-- no others, so an export window or an icon browser added here one day joins the list. masterScale because
-- Master controls hold a Master scale row.
local TOOL_SCALE = {
    windows = { "debugConsole", "copy", "simulator", "performance", "skinPicker" },
    masterScale = true,
}
H.AddComposed(H.FadeRows{ base = "general", toolScale = TOOL_SCALE }, { panel = "general", section = "window" })

-- ── The Skin tab (skinning-§3) ─────────────────────────────────────────────
--
-- The library's own entry (O.AppearanceTab): the skin source, the nine skins, Font and texture,
-- the Scope, "Copy to every Ka0s addon..." and the note, drawn from LibKa0s-Skin-1.0 for the owner
-- core/SkinSetup.lua registered. `get` and `set` are that file's read and write seams, so a pick
-- lands through Store.Set like every other setting; the tab calls Skin:SetChoice first, so the
-- live repaint is the library's and the rows' onChange finds nothing left to apply. Built once, at
-- file load: the rows below take its key as their group, so the host tab takes that group's place
-- in the strip (OptionsTabs' collectTabs) instead of adding a second one. On the degraded path the
-- stub's entry draws nothing, and the tab is still there.
local skinTab = H.AppearanceTab({ owner = NS.Skin and NS.Skin.owner,
                                  get = NS.SkinChoice, set = NS.WriteSkinChoice })

-- The eight stored keys of the choice, as schema rows: the defaults resolve from them, a profile
-- reset reaches them, and `/kcd get|set skin.<key>` validates against them. ALL `skipRender`: the
-- tab draws every one as its own control. `section = "skin"`, which no module reacts to; the
-- repaint is the onChange's, through Skin:SetChoice / SetIgnore / SetOverride / SetOutline. Each onChange
-- applies only its own half (core/SkinSetup.lua says why). The General page's Defaults leaves them
-- alone (the seam's resetExempt, settings/SchemaSetup.lua): it restores Master controls, and the
-- skin is reset by Reset all settings, a profile reset, like every other profile value.
local SK = NS.DEFAULT_PROFILE.skin
local function skinRow(t)
    t.panel, t.section, t.group, t.skipRender = "general", "skin", skinTab.key, true
    add(t)
end
skinRow{ path = "skin.source", type = "string", default = SK.source,
         values = NS.SKIN_SOURCE_VALUES, sorting = NS.SKIN_SOURCE_ORDER,
         label = L["Skin source"],
         desc = L["Where this addon's look comes from: the Ka0s skin chosen below, or EllesmereUI."],
         onChange = function(v) NS.ApplySkinChoice(v, nil) end }
skinRow{ path = "skin.skin", type = "string", default = SK.skin,
         values = NS.SKIN_VALUES, sorting = NS.SKIN_ORDER,
         label = L["Skin"],
         desc = L["The Ka0s skin this addon wears. Changes the icon grids, cast bars, labels and settings pages right away."],
         onChange = function(v) NS.ApplySkinChoice(nil, v) end }
skinRow{ path = "skin.ignorePanel", type = "bool", default = SK.ignorePanel,
         label = L["Ignore settings panel"],
         desc = L["Keep this addon's settings panel in the game's own look. The rest still wears the skin."],
         onChange = function(v) NS.ApplySkinIgnore(v, nil) end }
skinRow{ path = "skin.ignoreFonts", type = "bool", default = SK.ignoreFonts,
         label = L["Ignore fonts"],
         desc = L["Keep every font in this addon as the game draws it. The skin still colors the text."],
         onChange = function(v) NS.ApplySkinIgnore(nil, v) end }
-- Free text, not a dropdown of `values`: a media pack may register its keys after this file loads,
-- and `/kcd set` takes any LibSharedMedia key. "" is the skin's own.
skinRow{ path = "skin.font", type = "string", dialogControl = "EditBox", default = SK.font,
         label = L["Font"],
         desc = L["The font this addon's text uses, over the skin's own. Empty keeps the skin's."],
         onChange = function(v) NS.ApplySkinOverride(v, nil) end }
skinRow{ path = "skin.texture", type = "string", dialogControl = "EditBox", default = SK.texture,
         label = L["Texture"],
         desc = L["The texture this addon's bars use, over the skin's own. Empty keeps the skin's."],
         onChange = function(v) NS.ApplySkinOverride(nil, v) end }
-- The Font outline (LibKa0s v1.82.0, Skin minor 9, ruling D-06), drawn by the Skin tab as its
-- "Font outline" dropdown; the library's three modes in its order, so `/kcd set skin.outline hud`
-- validates against them.
skinRow{ path = "skin.outline", type = "string", default = SK.outline,
         values = NS.SKIN_OUTLINE_VALUES, sorting = NS.SKIN_OUTLINE_ORDER,
         label = L["Font outline"],
         desc = L["Where the skin outlines this addon's text: all of it, its HUD text only, or nowhere."],
         onChange = function(v) NS.ApplySkinOutline(v) end }
-- The first-run skin picker's memory: set when the picker closes, so it shows once per profile.
-- Drawn by nothing; a profile reset puts it back to false.
skinRow{ path = "skin.pickerSeen", type = "bool", default = SK.pickerSeen,
         label = L["Skin picker seen"],
         desc = L["Whether the first-run skin picker was closed on this profile."] }

-- ---------------------------------------------------------------------
-- Builder
-- ---------------------------------------------------------------------

-- StaticPopup for "Reset all settings" — irreversible, so confirm
-- before wiping. The OnAccept body lives in Helpers.ResetAll so the
-- popup, the General > "Reset all settings" button, and the
-- `/kcd resetall` slash command all share a single implementation —
-- no chance of the popup and the slash diverging.
StaticPopupDialogs["KICKCD_RESET_ALL"] = {
    -- THE COLLECTION'S ONE WORDING (options-ui-§12), verbatim. Addon-agnostic on
    -- purpose: no addon enumerates its own nouns, and eight phrasings of one act
    -- is how a collection reads as eight addons.
    text         = L["Reset this profile to the addon's defaults? Everything you have configured or added in it is discarded \226\128\148 your other profiles are not affected."],
    button1      = L["Yes"],
    button2      = L["No"],
    timeout      = 0,
    whileDead    = true,
    hideOnEscape = true,
    -- Asked again at Yes: a popup opened out of combat sits at DIALOG above the page's combat
    -- cover and can be accepted mid-pull (options-ui-§2, O.RefuseInCombat).
    OnAccept     = function()
        if H.RefuseInCombat("reset", "all") then return end
        H.ResetAll()
    end,
}

local function Build(mainCategory)
    if not (Settings and Settings.RegisterCanvasLayoutSubcategory) then
        return nil
    end

    local ctx
    -- `pageKey`, not `panelKey`: the library's CreatePanel reads opts.pageKey and
    -- drops anything else, so every page in this addon had been handing it a key
    -- it ignored -- leaving ctx.pageKey nil, O.__panelFor unable to find any
    -- page, and the library's render-failure line naming "?" instead of the page
    -- that raised. Inert until something asked, which is exactly why it survived.
    ctx = H.CreatePanel("KickCDGeneralPanel", L["General"], {
        pageKey         = "general",
        defaultsButton  = true,
        -- A PAGE reset, not the global one (that is Reset all settings), so not
        -- H.ResetAllTooltip: the glossary's page-Defaults pattern (options-ui-§33, PF-4 of the
        -- 2026-12-25 settings review). It names this page's half of the WS-33 disclosure (the
        -- three rows the Units page's band draws keep their `panel = "general"` stamp, so this
        -- button resets them; settings/Grid.lua carries the other half) and the two things the
        -- seam's resetExempt leaves alone (settings/SchemaSetup.lua).
        defaultsTooltip = L["Restore every General setting on this profile to its default: the Master controls, Advanced and Window tabs, and both units' Enable this unit and Focus's Link to Target, which sit in the Units page's band. The Skin tab and the Minimap button keep theirs."],
    })
    -- Parked, not wired: the Defaults button doesn't exist until the
    -- panel's first OnShow (H.EnsureDefaultsButton).
    ctx.panel.defaultsOnClick = function()
        H.RestoreDefaults("general", ctx)
    end

    -- The library owns WHEN this draws (H.SetRenderer): first show, and again
    -- when a refresh marked it dirty while it was hidden. Building at
    -- registration time would lay the widgets out against a zero-width body,
    -- because registration happens at PLAYER_LOGIN.
    H.SetRenderer(ctx, function(c)
        H.ClearScroll(c)
        -- untabbedSkipRender: the `Units` group's rows are all skipRender (the
        -- Units page's band draws them), so the group must not become an empty
        -- tab here (LibKa0s OptionsTabs minor 8).
        H.RenderTabbedSchema(c, "general", {
            [H.MASTER_GROUP] = masterTail,
        }, nil, { untabbedSkipRender = true, tabs = { skinTab } })
    end)

    return Settings.RegisterCanvasLayoutSubcategory(
        mainCategory, ctx.panel, L["General"])
end

if NS.RegisterOptionsPage then
    NS.RegisterOptionsPage("general", L["General"], Build)
end
