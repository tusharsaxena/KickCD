-- locales/enUS.lua
-- Localization table. See docs/module-map.md (load order).
--
-- Default (and currently only) localization. The `L` table is wired with
-- a fall-back metatable: any missing key returns the key itself, so a
-- module can ship `L["Some New String"]` without us having to remember to
-- update enUS.lua before the addon loads. Translators (future) just add
-- their own locale file modeled on this one.

-- locales/enUS.lua loads BEFORE core/Compat.lua per the TOC, so we have
-- to bootstrap the global namespace ourselves here.
local _, NS = ...

local L = setmetatable({}, {
    __index = function(_, k) return k end,
})
NS.L = L

-- ---------------------------------------------------------------------------
-- Strings
-- ---------------------------------------------------------------------------
-- Keep the right-hand side identical to the key when the key is already a
-- human-readable English phrase. Translators copy this file, change the RHS,
-- and rename it to e.g. deDE.lua. The fall-back metatable means anything
-- missing from a translation gracefully degrades to the English key.

-- Addon shell
L["Ka0s KickCD"]                 = "Ka0s KickCD"
L["Tracks interrupt and CC cooldowns on a movable icon grid."] =
    "Tracks interrupt and CC cooldowns on a movable icon grid."
L["Slash Commands"]              = "Slash Commands"

-- THERE IS NO KEY HERE FOR THE DISABLED REFUSAL LINE, and its absence is the
-- rule rather than an omission. That one line is the COLLECTION's wording, not
-- this addon's: LibKa0s-Slash-1.0 owns the format string and builds the line, and
-- `slash-commands-§7` says in as many words that it MUST NOT be re-spelled per
-- addon, per verb or per call site. A `L` override does not reach it either --
-- the library refuses a descriptor `L` for this string on purpose. Eleven addons
-- each wording it their own way is the drift the shared printer exists to end.

-- The library-absent line (slash-commands-§1, WS-02): one sentence, one placeholder,
-- the full verb (`/kcd list`). settings/Slash.lua's degradation stub prints it for
-- every schema verb a load without LibKa0s cannot serve.
L["%s is unavailable: the LibKa0s library did not load."] =
    "%s is unavailable: the LibKa0s library did not load."
-- The perf-hold refusal (slash-commands-§7, *Which refusal, by hold*): the collection's wording,
-- LibKa0s-Slash-1.0's PERF_HELD_LINE, which the Slash stub answers through this key.
L["Not available during a performance capture."] = "Not available during a performance capture."

-- The diagnostics report's two help rows (debug-logging-§14): the `/kcd
-- diagnostics` COMMANDS row and its `/kcd debug diagnostics` twin. The report
-- body is English diagnostic text and is not localized; the one chat line after
-- it is the library's (lib.STRINGS.DIAG_WRITTEN).
L["Write a diagnostic report to the debug console, for a bug report"] =
    "Write a diagnostic report to the debug console, for a bug report"
L["Write the full diagnostic report (same as /kcd diagnostics)"] =
    "Write the full diagnostic report (same as /kcd diagnostics)"

-- The `/kcd profile` COMMANDS row. The verb's own chat lines (the list, the
-- switched / unknown / combat lines) are LibKa0s-Slash-1.0's PROFILE_* strings.
L["List profiles, or switch to one: profile <name>"] =
    "List profiles, or switch to one: profile <name>"

-- The `/kcd probe` COMMANDS row (KCD-7, modules/Probe.lua), also its `/kcd debug probe` alias row.
L["Record client facts for the WoW Forever port: probe start, stop, status or clear"] =
    "Record client facts for the WoW Forever port: probe start, stop, status or clear"
-- The probe's own chat lines (modules/Probe.lua's verbs and StatusLine, KCD-15). A refusal's
-- reason word (`already running`, `simulation`, `unavailable`) is the code P.Start answers and
-- fills the %s. The status line is one sentence per state and count form; the client stamp after
-- it is data, not prose.
L["probe started; /kcd probe stop ends it. The record is saved at logout."] =
    "probe started; /kcd probe stop ends it. The record is saved at logout."
L["probe not started: %s"] =
    "probe not started: %s"
L["probe not stopped: %s"] =
    "probe not stopped: %s"
L["usage: /kcd probe start, stop, status or clear"] =
    "usage: /kcd probe start, stop, status or clear"
L["probe: running, %d entry (cap %d)"] =
    "probe: running, %d entry (cap %d)"
L["probe: running, %d entries (cap %d)"] =
    "probe: running, %d entries (cap %d)"
L["probe: stopped, %d entry (cap %d)"] =
    "probe: stopped, %d entry (cap %d)"
L["probe: stopped, %d entries (cap %d)"] =
    "probe: stopped, %d entries (cap %d)"
L[", %d dropped"] =
    ", %d dropped"

-- The remaining `/kcd help` rows (core/KickCD.lua's COMMANDS, KCD-15). `Enable KickCD` is the
-- General checkbox's key, defined with the settings strings below, and reused by the `enable` row.
L["List available commands"] =
    "List available commands"
L["Print the addon version"] =
    "Print the addon version"
L["Open the settings panel"] =
    "Open the settings panel"
L["Disable KickCD — `/kcd enable` turns it back on"] =
    "Disable KickCD — `/kcd enable` turns it back on"
L["Lock the icon grid in place"] =
    "Lock the icon grid in place"
L["Unlock the icon grid for dragging"] =
    "Unlock the icon grid for dragging"
L["Toggle the icon grid lock state"] =
    "Toggle the icon grid lock state"
L["List every setting and its current value"] =
    "List every setting and its current value"
L["Print a setting's current value — `/kcd get <path>`"] =
    "Print a setting's current value — `/kcd get <path>`"
L["Set a setting — `/kcd set <path> <value>` (try /kcd list)"] =
    "Set a setting — `/kcd set <path> <value>` (try /kcd list)"
L["Reset one setting to its default — `/kcd reset <path>`"] =
    "Reset one setting to its default — `/kcd reset <path>`"
L["Reset every schema-driven panel AND every spec's spell list to defaults"] =
    "Reset every schema-driven panel AND every spec's spell list to defaults"
L["Restore the icon grids to their default screen positions"] =
    "Restore the icon grids to their default screen positions"
L["Spell-list editor — try `/kcd spells` for the list"] =
    "Spell-list editor — try `/kcd spells` for the list"
L["Debug subcommands — try `/kcd debug` for the list"] =
    "Debug subcommands — try `/kcd debug` for the list"
L["Measure performance — try `/kcd perf` for the workflow"] =
    "Measure performance — try `/kcd perf` for the workflow"

-- The `/kcd debug` rows (core/KickCD.lua's DEBUG_COMMANDS, KCD-15).
L["Write the watched spell list with cooldown state to the debug console"] =
    "Write the watched spell list with cooldown state to the debug console"
L["Write a unit's cast bar state to the debug console (target by default, or focus)"] =
    "Write a unit's cast bar state to the debug console (target by default, or focus)"
L["Write the UnitCastingInfo / UnitChannelInfo positions of [target|focus] (target by default) with each type + secret-tainted flag, plus what the visibility logic decides — use to diagnose 12.0 secret-value handling (to the debug console)"] =
    "Write the UnitCastingInfo / UnitChannelInfo positions of [target|focus] (target by default) with each type + secret-tainted flag, plus what the visibility logic decides — use to diagnose 12.0 secret-value handling (to the debug console)"
L["Toggle the debug console window"] =
    "Toggle the debug console window"
L["Enable debug logging (session only)"] =
    "Enable debug logging (session only)"
L["Disable debug logging"] =
    "Disable debug logging"
L["Toggle debug logging (session only)"] =
    "Toggle debug logging (session only)"
L["List event names this client refused to register (to the debug console)"] =
    "List event names this client refused to register (to the debug console)"

-- The `/kcd spells` rows (core/KickCD.lua's SPELLS_COMMANDS, KCD-15).
L["List spells to the debug console — `... list [CLASS SPEC]`"] =
    "List spells to the debug console — `... list [CLASS SPEC]`"
L["Add a spell or an item — `... add <id|name|item:id> [CLASS SPEC]`"] =
    "Add a spell or an item — `... add <id|name|item:id> [CLASS SPEC]`"
L["Remove a spell or an item — `... remove <id|item:id> [CLASS SPEC]`"] =
    "Remove a spell or an item — `... remove <id|item:id> [CLASS SPEC]`"
L["Enable a spell — `... enable <id> [CLASS SPEC]`"] =
    "Enable a spell — `... enable <id> [CLASS SPEC]`"
L["Disable a spell — `... disable <id> [CLASS SPEC]`"] =
    "Disable a spell — `... disable <id> [CLASS SPEC]`"
L["Set category — `... category <id> <cat> [CLASS SPEC]`"] =
    "Set category — `... category <id> <cat> [CLASS SPEC]`"
L["Reset one spec to defaults — `... reset [CLASS SPEC]`"] =
    "Reset one spec to defaults — `... reset [CLASS SPEC]`"
L["Rebuild EVERY spec's list from the defaults — `... resetall`"] =
    "Rebuild EVERY spec's list from the defaults — `... resetall`"

-- Simulator
-- Every key from here to the settings block below is the simulator's (core/SimSetup.lua,
-- modules/Sim*.lua, KickCD#38).
-- The simulator (LibKa0s-Sim-1.0, KickCD#38): the `/kcd sim` COMMANDS row, and the
-- one line core/SimSetup.lua's degradation stub prints when the major is absent.
-- Every other simulator line is the library's (lib.STRINGS) or the host's own.
L["Run a simulation of interrupts and cooldowns — try `/kcd sim`"] =
    "Run a simulation of interrupts and cooldowns — try `/kcd sim`"
L["The simulator needs LibKa0s-Sim-1.0."] =
    "The simulator needs LibKa0s-Sim-1.0."

-- The simulator's session host (modules/Sim.lua, KC-05): the start refusals in CHECKS order,
-- the STARTED line, the stop lines by reason, the role words a step label carries, and the step
-- panel's tooltip lines.
L["A performance capture is running: finish it first (/kcd perf finish)."] =
    "A performance capture is running: finish it first (/kcd perf finish)."
L["Lock the grids first (/kcd lock): unlocking is KickCD's preview."] =
    "Lock the grids first (/kcd lock): unlocking is KickCD's preview."
L["A simulation cannot start in combat."] =
    "A simulation cannot start in combat."
L["A simulation cannot start in an instance."] =
    "A simulation cannot start in an instance."
L["A simulation cannot start in a group."] =
    "A simulation cannot start in a group."
L["Enable the Target or the Focus grid first: the simulation plays on them."] =
    "Enable the Target or the Focus grid first: the simulation plays on them."
L["Your current spec tracks no spell you can use: add one with /kcd spells add, then start again."] =
    "Your current spec tracks no spell you can use: add one with /kcd spells add, then start again."
L["Your class tracks no spell you can use: add one with /kcd spells add, then start again."] =
    "Your class tracks no spell you can use: add one with /kcd spells add, then start again."
L["Your list tracks no item: add one with /kcd spells add item:5512 (a Healthstone), then start again."] =
    "Your list tracks no item: add one with /kcd spells add item:5512 (a Healthstone), then start again."
L["This client cannot build simulated cooldowns, so the simulator cannot run."] =
    "This client cannot build simulated cooldowns, so the simulator cannot run."
L["Simulation started (%s): nothing is cast, nothing is saved, and your settings are not touched."] =
    "Simulation started (%s): nothing is cast, nothing is saved, and your settings are not touched."
L["Simulation stopped: you entered combat."] =
    "Simulation stopped: you entered combat."
L["Simulation stopped: a loading screen."] =
    "Simulation stopped: a loading screen."
L["Simulation stopped: you joined a group."] =
    "Simulation stopped: you joined a group."
L["Simulation stopped: the profile changed."] =
    "Simulation stopped: the profile changed."
L["Simulation stopped: the grids were unlocked."] =
    "Simulation stopped: the grids were unlocked."
L["Simulation stopped: the addon stood down."] =
    "Simulation stopped: the addon stood down."
-- The simulator's stood-down refusal when no slash instance exists to build the disabled line.
L["The addon is disabled: /kcd enable turns it back on."] =
    "The addon is disabled: /kcd enable turns it back on."
-- The simulation strip on each HUD display (modules/SimStrip.lua, AD-88-KC); %s is the scenario label.
L["Simulation: %s - /kcd sim stop ends it."] =
    "Simulation: %s - /kcd sim stop ends it."
L["Simulator"] = "Simulator"
-- SC-6 (settings-coverage/2026-12-24): General > Advanced > Frame strata
L["Advanced"]                    = "Advanced"
L["Frame strata"]                = "Frame strata"
-- PF-2 (settings-review/2026-12-25): Advanced's first subsection, over Frame strata.
L["Displays"]                    = "Displays"
L["Low"]                         = "Low"
L["Medium"]                      = "Medium"
L["High"]                        = "High"
L["Default: Medium."]            = "Default: Medium."
L["Simulation step delay (seconds)"] = "Simulation step delay (seconds)"
-- The CLI's refusal while a session runs (KC-06): unlock, toggle, the launcher's Locked entry and
-- resetall (core/KickCD.lua).
L["End the simulation first (/kcd sim stop)."] =
    "End the simulation first (/kcd sim stop)."
L["your kick"] =
    "your kick"
L["your CC"] =
    "your CC"
L["your item"] =
    "your item"
L["Fires"] =
    "Fires"
L["Through"] =
    "Through"
L["the real cooldown and cast engine"] =
    "the real cooldown and cast engine"
L["Did"] =
    "Did"
L["Builds"] =
    "Builds"
L["a simulated world: enemy casts and your cooldowns"] =
    "a simulated world: enemy casts and your cooldowns"
L["Uses"] =
    "Uses"
L["your real grids, cast bars and spell list"] =
    "your real grids, cast bars and spell list"
L["Saves"] =
    "Saves"
L["nothing: your settings are not touched"] =
    "nothing: your settings are not touched"
L["Ends"] =
    "Ends"
L["the simulation"] =
    "the simulation"
L["Restores"] =
    "Restores"
L["your real target, focus and cooldowns"] =
    "your real target, focus and cooldowns"
-- The step drivers (modules/SimDrivers.lua, KC-07): the `[sim]` narration, each a format key,
-- and the one-line details the step panel shows on a played step's "Did" line.
L["[sim] %s"] =
    "[sim] %s"
L["in combat"] =
    "in combat"
L["out of combat"] =
    "out of combat"
L["target: %s"] =
    "target: %s"
L["target cleared"] =
    "target cleared"
L["focus: %s"] =
    "focus: %s"
L["focus cleared"] =
    "focus cleared"
L["no enemy"] =
    "no enemy"
L["%s casts %s"] =
    "%s casts %s"
L["%s channels %s"] =
    "%s channels %s"
L["no cast"] =
    "no cast"
L["interruptible"] =
    "interruptible"
L["not interruptible"] =
    "not interruptible"
L["pushed back"] =
    "pushed back"
L["kicked %s"] =
    "kicked %s"
L["No kick is tracked, so nothing is kicked."] =
    "No kick is tracked, so nothing is kicked."
L["no kick tracked"] =
    "no kick tracked"
L["%s: %s is not casting, so there is nothing to kick."] =
    "%s: %s is not casting, so there is nothing to kick."
L["%s: %s's cast is uninterruptible."] =
    "%s: %s's cast is uninterruptible."
L["uninterruptible"] =
    "uninterruptible"
L["%s: your kick is on cooldown (%ds)."] =
    "%s: your kick is on cooldown (%ds)."
L["on cooldown"] =
    "on cooldown"
L["%s (%s) has nothing to interrupt on %s."] =
    "%s (%s) has nothing to interrupt on %s."
L["%s (%s) interrupts %s with %s."] =
    "%s (%s) interrupts %s with %s."
L["%s interrupts"] =
    "%s interrupts"
L["%s completes %s"] =
    "%s completes %s"
L["No crowd control is tracked, so nothing is cast on %s."] =
    "No crowd control is tracked, so nothing is cast on %s."
L["no crowd control tracked"] =
    "no crowd control tracked"
L["%s is on cooldown (%ds)."] =
    "%s is on cooldown (%ds)."
L["You use %s on %s."] =
    "You use %s on %s."
L["%s used"] =
    "%s used"
L["%s dies"] =
    "%s dies"
L["%s (%s) leaves the party."] =
    "%s (%s) leaves the party."
L["%s left"] =
    "%s left"
L["no spell"] =
    "no spell"
L["%s ready"] =
    "%s ready"
L["%s: %d charges"] =
    "%s: %d charges"
-- The item drivers (test and sim re-look 2026-12-14, TS-1, TS-2).
L["No item is tracked, so nothing is used."] =
    "No item is tracked, so nothing is used."
L["no item tracked"] =
    "no item tracked"
L["You do not have %s, so nothing is used."] =
    "You do not have %s, so nothing is used."
L["not carried"] =
    "not carried"
L["You use %s."] =
    "You use %s."
L["You no longer have %s."] =
    "You no longer have %s."
L["You have %s again."] =
    "You have %s again."
L["%s is gone"] =
    "%s is gone"
L["%s is back"] =
    "%s is back"
-- The `friend` scenario's drivers (test and sim re-look 2026-12-30).
L["%s empowers %s"] =
    "%s empowers %s"
L["%s: your kick cannot be used right now."] =
    "%s: your kick cannot be used right now."
L["not usable"] =
    "not usable"
L["usable again"] =
    "usable again"
-- The scenarios (modules/SimScenario.lua, KC-08): the enemies, each scenario's label and every
-- step label. The party is the library's sample characters, whose names are data and never a
-- locale key (preview-mode, Sample characters; AD-87-KC). The role words "your kick" and
-- "your CC" stay literal in a label: modules/Sim.lua's StepLabel names the real spell while a
-- session runs.
L["Shadowcaster"] =
    "Shadowcaster"
L["Bonecaller"] =
    "Bonecaller"
L["Hollow King"] =
    "Hollow King"
L["Mythic+ pull, several kickers"] =
    "Mythic+ pull, several kickers"
L["Dungeon pull, several kickers"] =
    "Dungeon pull, several kickers"
L["Boss kick rotation"] =
    "Boss kick rotation"
L["Kick on cooldown, uninterruptible cast"] =
    "Kick on cooldown, uninterruptible cast"
L["Party member leaves mid-pull"] =
    "Party member leaves mid-pull"
L["A friendly caster, then a kick you cannot use"] =
    "A friendly caster, then a kick you cannot use"
L["Target %s, a friend"] =
    "Target %s, a friend"
L["%s starts a heal: nothing to kick"] =
    "%s starts a heal: nothing to kick"
L["Your kick cannot be used"] =
    "Your kick cannot be used"
L["Your kick can be used again"] =
    "Your kick can be used again"
L["%s starts an empowered cast"] =
    "%s starts an empowered cast"
L["Interrupt %s with your kick"] =
    "Interrupt %s with your kick"
L["%s interrupts %s"] =
    "%s interrupts %s"
L["The pull starts"] =
    "The pull starts"
L["The pull ends"] =
    "The pull ends"
L["Target %s"] =
    "Target %s"
L["Focus %s"] =
    "Focus %s"
L["%s starts a cast"] =
    "%s starts a cast"
L["%s starts a cast beside it"] =
    "%s starts a cast beside it"
L["%s starts a channel"] =
    "%s starts a channel"
L["%s casts again while your kick cools"] =
    "%s casts again while your kick cools"
L["Stop %s with your CC"] =
    "Stop %s with your CC"
L["Your kick gets two charges"] =
    "Your kick gets two charges"
L["%s: cast 1"] =
    "%s: cast 1"
L["%s: cast 2"] =
    "%s: cast 2"
L["%s: cast 3, a channel"] =
    "%s: cast 3, a channel"
L["%s: cast 4"] =
    "%s: cast 4"
L["%s's cast is pushed back"] =
    "%s's cast is pushed back"
L["%s: cast 5"] =
    "%s: cast 5"
L["Your kick's charges come back"] =
    "Your kick's charges come back"
L["%s starts an uninterruptible cast"] =
    "%s starts an uninterruptible cast"
L["%s's shield breaks"] =
    "%s's shield breaks"
L["%s casts again"] =
    "%s casts again"
L["%s's shield goes up"] =
    "%s's shield goes up"
L["%s's cast completes"] =
    "%s's cast completes"
L["Your kick comes back"] =
    "Your kick comes back"
L["%s starts a cast %s is assigned to"] =
    "%s starts a cast %s is assigned to"
L["%s leaves the party"] =
    "%s leaves the party"
L["Clear your focus"] =
    "Clear your focus"
L["Target %s mid-cast"] =
    "Target %s mid-cast"
-- The `item` scenario (TS-1). The role word "your item" stays literal: StepLabel names the item.
L["Your item beside your kick"] =
    "Your item beside your kick"
L["You use your item"] =
    "You use your item"
L["You no longer have your item"] =
    "You no longer have your item"
L["You have your item again, still cooling"] =
    "You have your item again, still cooling"
L["The cooldown ends: your item is ready"] =
    "The cooldown ends: your item is ready"

-- Settings: top-level subcategory titles
L["General"]                     = "General"
L["Icons"]                       = "Icons"
L["Spells"]                      = "Spells"
L["Profiles"]                    = "Profiles"

-- General tab — tab names (the strip is partitioned from the schema's `group`
-- field, so a tab name IS a group key). "Appearance" retired when master scale
-- and master alpha moved onto Master controls: two rows whose labels both say
-- Master were never a second subject.
L["Master controls"]             = "Master controls"
L["Position"]                    = "Position"
L["Debug"]                       = "Debug"
L["Units"]                       = "Units"

-- General tab — controls
L["Enable KickCD"]               = "Enable KickCD"
L["Master enable for the addon."] = "Master enable for the addon."
L["Lock frame"]                  = "Lock frame"
L["When unlocked, you can drag the icon grid to reposition it."] =
    "When unlocked, you can drag the icon grid to reposition it."
L["Debug console"]               = "Debug console"
L["Show or hide the on-screen debug console window. Session-only; does not change debug logging on/off."] =
    "Show or hide the on-screen debug console window. Session-only; does not change debug logging on/off."
L["Master scale"]                = "Master scale"
L["Scale multiplier applied to the entire icon grid."] =
    "Scale multiplier applied to the entire icon grid."
L["Master alpha"]                = "Master alpha"
L["Global opacity for the icon grid."] =
    "Global opacity for the icon grid."
-- The per-unit enable, drawn in the Units page's band (item 020, KIC-L03).
L["Enable this unit"]            = "Enable this unit"
L["Show Target label"]           = "Show Target label"
L["Show Focus label"]            = "Show Focus label"
L["Target label text"]           = "Target label text"
L["Focus label text"]            = "Focus label text"

-- The Units page's band: the Unit picker, and Focus's link and copy (item 020,
-- KIC-L01 / KIC-L-new1: the XC-15 link vocabulary).
L["Unit"]                        = "Unit"
L["Target"]                      = "Target"
L["Focus"]                       = "Focus"
L["Link to Target"]              = "Link to Target"
L["Copy from Target"]            = "Copy from Target"
L["Copy Target's current appearance onto Focus once, and unlink so the two can drift apart from here."] =
    "Copy Target's current appearance onto Focus once, and unlink so the two can drift apart from here."
-- Plain text since item 020 (KIC-L04): the tick it names is in the same band.
L["Linked to Target. Untick Link to Target above to give this unit its own look."] =
    "Linked to Target. Untick Link to Target above to give this unit its own look."
L["Which unit every tab on this page is editing. Target and Focus are configured independently, except that Focus follows Target while Link to Target, beside this picker, is ticked."] =
    "Which unit every tab on this page is editing. Target and Focus are configured independently, except that Focus follows Target while Link to Target, beside this picker, is ticked."
L["Reset position"]              = "Reset position"
L["Restore the icon grids to their default screen positions."] =
    "Restore the icon grids to their default screen positions."
L["Print every internal message to chat. Useful for diagnosing module wiring."] =
    "Print every internal message to chat. Useful for diagnosing module wiring."
L["General visibility"]          = "General visibility"
L["When KickCD's displays (icon grids, cast bars and labels) are shown. A unit's own Unit visibility (Units > Icons > Visibility) can override it. Enable KickCD still wins: off hides everything."] =
    "When KickCD's displays (icon grids, cast bars and labels) are shown. A unit's own Unit visibility (Units > Icons > Visibility) can override it. Enable KickCD still wins: off hides everything."
L["Always"]                      = "Always"
L["In combat"]                   = "In combat"
L["When the tracked unit is casting"] = "When the tracked unit is casting"
L["When the tracked unit is casting an interruptible spell"] =
    "When the tracked unit is casting an interruptible spell"
-- SC-8 (settings-coverage/2026-12-24): Units > Icons > Visibility
L["Visibility"]                  = "Visibility"
L["Unit visibility"]             = "Unit visibility"
L["Same as General visibility"]  = "Same as General visibility"
L["When this unit's displays (its icon grid, cast bar and label) are shown. Same as General visibility follows General visibility on the General page > Master controls. Enable KickCD still wins. Default: Same as General visibility."] =
    "When this unit's displays (its icon grid, cast bar and label) are shown. Same as General visibility follows General visibility on the General page > Master controls. Enable KickCD still wins. Default: Same as General visibility."

-- Icons tab — section headers
L["Size and layout"]             = "Size and layout"
L["Appearance"]                  = "Appearance"
L["Annotations"]                 = "Annotations"

-- Icons tab — controls
L["Secondary block"]             = "Secondary block"
L["Horizontal"]                  = "Horizontal"
L["Vertical"]                    = "Vertical"
L["Left"]                        = "Left"
L["Right"]                       = "Right"
L["Ready opacity"]               = "Ready opacity"
L["Cooldown opacity"]            = "Cooldown opacity"
L["RGB tint applied to icons during cooldown."] =
    "RGB tint applied to icons during cooldown."
L["Suppress GCD swipe and text"] = "Suppress GCD swipe and text"
-- "1.6s remaining or less", never the ≤ sign: U+2264 is not ASCII and a glyph
-- the settings-panel font does not carry draws as an empty box in game, which
-- no test can see.
-- SC-4 and SC-27 (settings-coverage/2026-12-24)
L["Show cooldown swipe"]         = "Show cooldown swipe"
L["Dim text with the icon"]      = "Dim text with the icon"
L["Dim the countdown and the charges number along with the icon while its spell is on cooldown. Off: the text stays at full opacity over a dimmed icon. Default: on."] =
    "Dim the countdown and the charges number along with the icon while its spell is on cooldown. Off: the text stays at full opacity over a dimmed icon. Default: on."
L["Charges X offset (px)"]       = "Charges X offset (px)"
L["Charges Y offset (px)"]       = "Charges Y offset (px)"
-- SC-31, SC-7 and SC-2 (settings-coverage/2026-12-24)
L["Show item count"]             = "Show item count"
L["Show how many of the item you carry in the charges badge, on an item's icon. /kcd sim start item shows it. Default: off. Needs Show charges."] =
    "Show how many of the item you carry in the charges badge, on an item's icon. /kcd sim start item shows it. Default: off. Needs Show charges."
L["Charges anchor point"]        = "Charges anchor point"
L["The point of the icon the charges badge is pinned to. The two offsets measure from it and are not mirrored, so the default -2, 2 is an inset only at Bottom right: at another point, set them to suit. Default: Bottom right. Needs Show charges."] =
    "The point of the icon the charges badge is pinned to. The two offsets measure from it and are not mirrored, so the default -2, 2 is an inset only at Bottom right: at another point, set them to suit. Default: Bottom right. Needs Show charges."
L["Charges font"]                = "Charges font"
L["Show cooldown text"]          = "Show cooldown text"
L["Cooldown text"]               = "Cooldown text"
-- SC-1 (settings-coverage/2026-12-24)
L["Cooldown text X offset (px)"] = "Cooldown text X offset (px)"
L["Horizontal offset of the countdown from the icon's center, in pixels (positive = right). Default: 0 px. Needs Show cooldown text."] =
    "Horizontal offset of the countdown from the icon's center, in pixels (positive = right). Default: 0 px. Needs Show cooldown text."
L["Cooldown text Y offset (px)"] = "Cooldown text Y offset (px)"
L["Vertical offset of the countdown from the icon's center, in pixels (positive = up). Default: 0 px. Needs Show cooldown text."] =
    "Vertical offset of the countdown from the icon's center, in pixels (positive = up). Default: 0 px. Needs Show cooldown text."
L["Font"]                        = "Font"
L["Font for the cooldown text overlay."] =
    "Font for the cooldown text overlay."
L["Font size"]                   = "Font size"
L["Cooldown text size in pixels."] =
    "Cooldown text size in pixels."
L["Show charges"]                = "Show charges"
L["Ready glow"]                  = "Ready glow"
L["Never"]                       = "Never"
L["Primary glow trigger"]        = "Primary glow trigger"
L["Primary glow style"]          = "Primary glow style"
L["Primary glow color"]          = "Primary glow color"
L["Glow color on the primary icon."] = "Glow color on the primary icon."
L["Secondary glow trigger"]      = "Secondary glow trigger"
L["Secondary glow style"]        = "Secondary glow style"
L["Secondary glow color"]        = "Secondary glow color"
L["Glow color on secondary icons."] = "Glow color on secondary icons."
L["Effect"]                      = "Effect"
L["Primary frequency"]           = "Primary frequency"
L["Secondary frequency"]         = "Secondary frequency"
L["Primary duration (seconds)"]  = "Primary duration (seconds)"
L["Secondary duration (seconds)"] = "Secondary duration (seconds)"
L["Seconds one loop of the flipbook takes. Proc style only."] =
    "Seconds one loop of the flipbook takes. Proc style only."
L["Primary start animation"]     = "Primary start animation"
L["Secondary start animation"]   = "Secondary start animation"
L["Play the burst that opens the proc glow when it starts. Proc style only."] =
    "Play the burst that opens the proc glow when it starts. Proc style only."
L["Primary lines"]               = "Primary lines"
L["Secondary lines"]             = "Secondary lines"
L["Number of lines running around the icon. Pixel style only."] =
    "Number of lines running around the icon. Pixel style only."
L["Primary thickness (px)"]      = "Primary thickness (px)"
L["Secondary thickness (px)"]    = "Secondary thickness (px)"
L["Thickness of each line in pixels. Pixel style only."] =
    "Thickness of each line in pixels. Pixel style only."
L["Primary dark border"]         = "Primary dark border"
L["Secondary dark border"]       = "Secondary dark border"
L["Draw a dark border inside the lines. Pixel style only."] =
    "Draw a dark border inside the lines. Pixel style only."
L["Primary particles"]           = "Primary particles"
L["Secondary particles"]         = "Secondary particles"
L["Number of sparkles in each ring. Auto cast style only."] =
    "Number of sparkles in each ring. Auto cast style only."
L["Primary scale"]               = "Primary scale"
L["Secondary scale"]             = "Secondary scale"
L["Offset"]                      = "Offset"
L["Primary X offset (px)"]       = "Primary X offset (px)"
L["Secondary X offset (px)"]     = "Secondary X offset (px)"
L["How far the glow reaches past the icon's sides, in pixels. Pixel, Proc and Auto cast styles."] =
    "How far the glow reaches past the icon's sides, in pixels. Pixel, Proc and Auto cast styles."
L["Primary Y offset (px)"]       = "Primary Y offset (px)"
L["Secondary Y offset (px)"]     = "Secondary Y offset (px)"
L["How far the glow reaches past the icon's top and bottom, in pixels. Pixel, Proc and Auto cast styles."] =
    "How far the glow reaches past the icon's top and bottom, in pixels. Pixel, Proc and Auto cast styles."
L["Button (rotating rays)"]      = "Button (rotating rays)"
L["Proc (flipbook)"]             = "Proc (flipbook)"
L["Pixel border"]                = "Pixel border"
L["Auto cast sparkles"]          = "Auto cast sparkles"

-- Unified panel chrome
L["Defaults"]                    = "Defaults"

-- Slash commands (/kcd list|get|set)
L["Available settings"]          = "Available settings"
L["Setting not found: %s"]       = "Setting not found: %s"
L["Usage: /kcd set <path> <value>"] = "Usage: /kcd set <path> <value>"
L["Usage: /kcd get <path>"]      = "Usage: /kcd get <path>"
L["Invalid value for %s"]        = "Invalid value for %s"
-- The settings seam's third refusal, in the degradation stub's words
-- (settings/SchemaSetup.lua): a stored row written before the db exists.
L["Setting has nowhere to be stored yet: %s"] = "Setting has nowhere to be stored yet: %s"
L["Allowed values: %s"]          = "Allowed values: %s"
L["Cannot open settings during combat."] = "cannot open settings during combat — Blizzard's category-switch is protected"

-- Spells editor
L["Class and specialization"]    = "Class and specialization"
L["Class"]                       = "Class"
L["Add a spell"] = "Add a spell"
L["Names work for spells in your spellbook and ones this list knows; otherwise use the id or shift-click a link."] = "Names work for spells in your spellbook and ones this list knows; otherwise use the id or shift-click a link."
L["not tracked"] = "not tracked"
L["No spells tracked. Type one into Add a spell above, or press Defaults."] = "No spells tracked. Type one into Add a spell above, or press Defaults."
L["Type a spell id or a name and pick from the list, or shift-click a spell link into the box, then press Enter or Add."] = "Type a spell id or a name and pick from the list, or shift-click a spell link into the box, then press Enter or Add."
L["Add"] = "Add"
L["Type a spell id, a spell link or a spell name."] = "Type a spell id, a spell link or a spell name."
L["No spell named '{text}' in your spellbook."] = "No spell named '{text}' in your spellbook."
L["Several spells are named '{text}' — pick one from the list, or use the id."] = "Several spells are named '{text}' — pick one from the list, or use the id."
-- Tracked items (KickCD#5)
L["Add type"] = "Add type"
L["Spell"] = "Spell"
L["Item"] = "Item"
L["Add an item"] = "Add an item"
L["Whether the box below adds a spell or an item (a trinket, a potion, a healthstone). Items track your own cooldown only, never a party member's. /kcd sim start item shows one in a made-up fight."] = "Whether the box below adds a spell or an item (a trinket, a potion, a healthstone). Items track your own cooldown only, never a party member's. /kcd sim start item shows one in a made-up fight."
L["Type an item id or a name and pick from the list, or shift-click an item link into the box, then press Enter or Add. Items track your own cooldown only, never a party member's."] = "Type an item id or a name and pick from the list, or shift-click an item link into the box, then press Enter or Add. Items track your own cooldown only, never a party member's."
L["Names work for items you carry (or carried this session) and ones this list knows; otherwise use the id or shift-click a link."] = "Names work for items you carry (or carried this session) and ones this list knows; otherwise use the id or shift-click a link."
L["Type an item id, an item link or an item name."] = "Type an item id, an item link or an item name."
L["No item named '{text}' in your bags."] = "No item named '{text}' in your bags."
L["Several items are named '{text}' — pick one from the list, or use the id."] = "Several items are named '{text}' — pick one from the list, or use the id."
L["Unknown item {id}"] = "Unknown item {id}"
L["Looking up items..."] = "Looking up items..."
L["Item carried. Items track your own cooldown only."] = "Item carried. Items track your own cooldown only."
L["Item not carried. It shows on the grid once you have it. Items track your own cooldown only."] = "Item not carried. It shows on the grid once you have it. Items track your own cooldown only."
L["Unknown spell {id}"] = "Unknown spell {id}"
L["Looking up spells..."] = "Looking up spells..."
L["Remove"]                      = "Remove"
L["Move up"]                     = "Move up"
L["Move down"]                   = "Move down"
L["Spell ID or name"]            = "Spell ID or name"
L["Invalid spell"]               = "Invalid spell"
L["Reset all spells for this spec to addon defaults?"] =
    "Reset all spells for this spec to addon defaults?"
L["Reset all spells for this class to addon defaults?"] =
    "Reset all spells for this class to addon defaults?"

-- Categories (closed set; matches CATEGORIES in settings/Spells.lua)
L["interrupt"]                   = "Interrupt"
L["stun"]                        = "Stun"
L["knockback"]                   = "Knockback"
L["incapacitate"]                = "Incapacitate"
L["silence"]                     = "Silence"
L["root"]                        = "Root"
L["fear"]                        = "Fear"
L["displace"]                    = "Displace"
L["racial"]                      = "Racial"
L["other"]                       = "Other"

-- Misc / debug
L["Yes"]                         = "Yes"
L["No"]                          = "No"
L["OK"]                          = "OK"
L["Cancel"]                      = "Cancel"


-- General — master controls, resets. ("Visibility" retired as a tab name when
-- the cast bar's one-row Visibility section folded into its General tab; the
-- addon-wide `visibility` ROW is still here, under its own label.)
L["Reset all settings"]          = "Reset all settings"
L["Reset every General, Icons, and Cast bar setting to its default, and rebuild every spec's spell list from the addon defaults. Profiles are left alone."] =
    "Reset every General, Icons, and Cast bar setting to its default, and rebuild every spec's spell list from the addon defaults. Profiles are left alone."
L["Reset this profile to the addon's defaults? Everything you have configured or added in it is discarded \226\128\148 your other profiles are not affected."] =
    "Reset this profile to the addon's defaults? Everything you have configured or added in it is discarded \226\128\148 your other profiles are not affected."

-- Icons tab — sizing and layout. ("Sizing and Layout" retired as a tab name
-- when the cast bar folded it into General beside the Auto-size toggle that
-- decides whether its width and height are read at all.)
L["Primary size (px)"]           = "Primary size (px)"
L["Columns"]                     = "Columns"
L["Rows"]                        = "Rows"
L["Primary icon anchor point"]   = "Primary icon anchor point"
L["Growth direction"]            = "Growth direction"
L["First left then down"]        = "First left then down"
L["First left then up"]          = "First left then up"
L["First right then down"]       = "First right then down"
L["First right then up"]         = "First right then up"
L["First down then left"]        = "First down then left"
L["First down then right"]       = "First down then right"
L["First up then left"]          = "First up then left"
L["First up then right"]         = "First up then right"
L["Show border"]                 = "Show border"
L["Draw a thin border around each icon."] =
    "Draw a thin border around each icon."
L["Border thickness in pixels."] = "Border thickness in pixels."
L["Border color"]                = "Border color"
L["Font color"]                  = "Font color"
L["Font shadow"]                 = "Font shadow"
L["Use the skin's color"]        = "Use the skin's color"
L["Use the skin's shadow"]       = "Use the skin's shadow"
L["Border color (RGBA)."]        = "Border color (RGBA)."
L["LibSharedMedia border texture (edge style) used to draw each icon's border."] =
    "LibSharedMedia border texture (edge style) used to draw each icon's border."
L["Show tooltip on hover"]       = "Show tooltip on hover"
L["Tooltip"]                     = "Tooltip"

-- 13-anchor labels (used by anchor / icon-position pickers)
L["Top left"]                    = "Top left"
L["Top middle"]                  = "Top middle"
L["Top right"]                   = "Top right"
L["Left top"]                    = "Left top"
L["Left middle"]                 = "Left middle"
L["Left bottom"]                 = "Left bottom"
L["Right top"]                   = "Right top"
L["Right middle"]                = "Right middle"
L["Right bottom"]                = "Right bottom"
L["Bottom left"]                 = "Bottom left"
L["Bottom middle"]               = "Bottom middle"
L["Bottom right"]                = "Bottom right"
L["Center"]                      = "Center"
L["Inside left"]                 = "Inside left"
L["Inside right"]                = "Inside right"
L["Outside left"]                = "Outside left"
L["Outside right"]               = "Outside right"

-- Cast bar tab
L["Cast bar"]                    = "Cast bar"
L["Enable cast bar"]             = "Enable cast bar"
-- The dependent tail (options-ui-§21, LibKa0s#135 KC RV130-1): a row under a parent switch ends its
-- tooltip with one of these; the second names where the parent sits when it is on another tab.
L["Needs %s."]                   = "Needs %s."
L["Needs %s (%s)."]              = "Needs %s (%s)."
L["Cast bar > General"]          = "Cast bar > General"
L["Text label > General"]        = "Text label > General"
-- PF-16 (settings-review/2026-12-25): Show tooltip on hover's location for Lock frame.
L["the General page > Master controls"] = "the General page > Master controls"
L["Anchor mode"]                 = "Anchor mode"
L["Free (drag to move)"]         = "Free (drag to move)"
L["Anchored to primary icon"]    = "Anchored to primary icon"
L["X offset (px)"]               = "X offset (px)"
L["Y offset (px)"]               = "Y offset (px)"
-- SC-5 (settings-coverage/2026-12-24)
L["X position (px)"]             = "X position (px)"
L["Y position (px)"]             = "Y position (px)"
L["Where the icon grid sits, in pixels from its anchor point on the screen (positive = right). Dragging the grid sets it too, and Reset position puts it back. Default: %d px."] =
    "Where the icon grid sits, in pixels from its anchor point on the screen (positive = right). Dragging the grid sets it too, and Reset position puts it back. Default: %d px."
L["Where the icon grid sits, in pixels from its anchor point on the screen (positive = up). Dragging the grid sets it too, and Reset position puts it back. Default: %d px."] =
    "Where the icon grid sits, in pixels from its anchor point on the screen (positive = up). Dragging the grid sets it too, and Reset position puts it back. Default: %d px."
L["Where the cast bar sits while Anchor mode is Free, in pixels from its anchor point on the screen (positive = right). Dragging the bar sets it too. Default: %d px."] =
    "Where the cast bar sits while Anchor mode is Free, in pixels from its anchor point on the screen (positive = right). Dragging the bar sets it too. Default: %d px."
L["Where the cast bar sits while Anchor mode is Free, in pixels from its anchor point on the screen (positive = up). Dragging the bar sets it too. Default: %d px."] =
    "Where the cast bar sits while Anchor mode is Free, in pixels from its anchor point on the screen (positive = up). Dragging the bar sets it too. Default: %d px."
L["Orientation"]                 = "Orientation"
L["Up"]                          = "Up"
L["Down"]                        = "Down"
-- "gives", never an arrow: U+2192 is not ASCII. Where a menu PATH needs one,
-- the collection writes ">".
L["Auto-size to icon grid"]      = "Auto-size to icon grid"
L["Cast bar width (px)"]         = "Cast bar width (px)"
L["Cast bar height (px)"]        = "Cast bar height (px)"
-- SC-26 (settings-coverage/2026-12-24)
L["Cast bar scale"]              = "Cast bar scale"
L["Scales this unit's cast bar. Master scale does not reach the cast bar. Default: 1.0."] =
    "Scales this unit's cast bar. Master scale does not reach the cast bar. Default: 1.0."
L["Cast bar opacity"]            = "Cast bar opacity"
L["Opacity of this unit's whole cast bar. The interruptible and non-interruptible states keep their own Bar opacity inside it. Default: 100%."] =
    "Opacity of this unit's whole cast bar. The interruptible and non-interruptible states keep their own Bar opacity inside it. Default: 100%."
L["Icon position"]               = "Icon position"
L["Icon size (px)"]              = "Icon size (px)"
L["Show spark"]                  = "Show spark"
-- SC-9 (settings-coverage/2026-12-24)
L["Hold after a cast (seconds, 0 = off)"] = "Hold after a cast (seconds, 0 = off)"
L["How long the bar stays, frozen where it stopped, after a cast finishes, fails or is interrupted. A new cast replaces it at once, and a target or focus change still hides it at once. Watch it with /kcd sim start pull. Default: 0 seconds."] =
    "How long the bar stays, frozen where it stopped, after a cast finishes, fails or is interrupted. A new cast replaces it at once, and a target or focus change still hides it at once. Watch it with /kcd sim start pull. Default: 0 seconds."
L["Spell name"]                  = "Spell name"
L["Show spell name"]             = "Show spell name"
L["Cast time"]                   = "Cast time"
L["Show cast time"]              = "Show cast time"
-- SC-3 (settings-coverage/2026-12-24)
L["Cast time format"]            = "Cast time format"
L["What the cast time shows. Default: Remaining / total. Needs Show cast time."] =
    "What the cast time shows. Default: Remaining / total. Needs Show cast time."
L["Remaining / total (2.1 / 3.0)"] = "Remaining / total (2.1 / 3.0)"
L["Remaining (2.1)"]             = "Remaining (2.1)"
L["Spell name color"]            = "Spell name color"
L["RGBA color of the spell-name text."] =
    "RGBA color of the spell-name text."
L["Font for the spell name and cast time text."] =
    "Font for the spell name and cast time text."
L["Cast-bar text size in pixels."]= "Cast-bar text size in pixels."
L["Font flags"]                  = "Font flags"
L["Outline / monochrome flags applied to cast-bar text."] =
    "Outline / monochrome flags applied to cast-bar text."
L["Outline / monochrome flags applied to cooldown text."] =
    "Outline / monochrome flags applied to cooldown text."
L["None"]                        = "None"
L["Off"]                         = "Off"
L["Outline"]                     = "Outline"
L["Thick outline"]               = "Thick outline"
L["Monochrome"]                  = "Monochrome"
-- The tab names lost the word "casts": the page is called Cast bar, so every
-- tab on it is about a cast and the word carried nothing.
L["Interruptible"]               = "Interruptible"
L["Non-interruptible"]           = "Non-interruptible"
L["Bar texture"]                 = "Bar texture"
L["LibSharedMedia statusbar texture used for interruptible casts."] =
    "LibSharedMedia statusbar texture used for interruptible casts."
L["LibSharedMedia statusbar texture used for non-interruptible casts."] =
    "LibSharedMedia statusbar texture used for non-interruptible casts."
L["Bar color"]                   = "Bar color"
L["RGBA bar fill color when the target's cast is interruptible."] =
    "RGBA bar fill color when the target's cast is interruptible."
L["RGBA bar fill color when the target's cast cannot be interrupted."] =
    "RGBA bar fill color when the target's cast cannot be interrupted."
-- The Non-interruptible Fill block's Bar color tooltip (test and sim re-look 2026-12-09, TS-2).
L["The color the bar's fill is drawn in. Unlocking previews the interruptible look only: to see this one on your bar, lock the frames and run /kcd sim start miss."] =
    "The color the bar's fill is drawn in. Unlocking previews the interruptible look only: to see this one on your bar, lock the frames and run /kcd sim start miss."
L["Background color"]            = "Background color"
L["RGBA color drawn behind the bar."] =
    "RGBA color drawn behind the bar."
L["Border"]                      = "Border"
L["Border style"]                = "Border style"
L["LibSharedMedia border texture (edge style) for interruptible casts."] =
    "LibSharedMedia border texture (edge style) for interruptible casts."
L["LibSharedMedia border texture (edge style) for non-interruptible casts."] =
    "LibSharedMedia border texture (edge style) for non-interruptible casts."
L["Border edge size in pixels."] = "Border edge size in pixels."
L["Draw a border around the cast bar for interruptible casts."] =
    "Draw a border around the cast bar for interruptible casts."
L["Draw a border around the cast bar for non-interruptible casts."] =
    "Draw a border around the cast bar for non-interruptible casts."
L["RGBA border color for interruptible casts."] =
    "RGBA border color for interruptible casts."
L["RGBA border color for non-interruptible casts."] =
    "RGBA border color for non-interruptible casts."

-- Cast bar runtime labels
L["KickCD castbar"]              = "KickCD castbar"
-- The drag strip's label, one key per unit. Two bars can be unlocked at once and
-- a strip that read the same on both would not say which bar it moves. Two whole
-- keys rather than a composed "%s castbar": localization-§1/localization-§2 make the key the
-- English source string, and a sentence assembled at runtime is not one.
--
-- "KickCD castbar — drag to move" left with the FontString it was written for
-- (modules/Castbar.lua's old frame.dragHint). Its identity half survives as the
-- key above, which the strip's tooltip title and RenderCast's preview both use;
-- its instruction half is now the body line below, where the strip's "?" shows
-- it. A key nothing renders is a line every future translation file inherits.
L["Target castbar"]              = "Target castbar"
L["Focus castbar"]               = "Focus castbar"
L["Drag to move. Right-click for settings."] =
    "Drag to move. Right-click for settings."
-- The drag strips' settings mark (AD-86-KC review): its own tooltip, the words the library
-- windows' gears show, so a mark whose left click opens settings does not read "Drag to move".
L["Open settings"]               = "Open settings"
-- The drag strips' close mark (AF-STRIP-KC): the X turns the display off through its own switch and
-- keeps its settings, and its tooltip says which switch and how to bring the display back. The
-- second %s is a `/kcd set` line, which is code, not prose.
L["Hide this display"]           = "Hide this display"
L["Turns off this unit's icon grid, cast bar and label (Enable this unit). Their settings are kept."] =
    "Turns off this unit's icon grid, cast bar and label (Enable this unit). Their settings are kept."
L["Turns off this unit's cast bar (Enable cast bar). Its settings are kept."] =
    "Turns off this unit's cast bar (Enable cast bar). Its settings are kept."
L["Focus follows Target's cast bar, so this hides both cast bars."] =
    "Focus follows Target's cast bar, so this hides both cast bars."
L["Focus follows this cast bar, so this hides Focus's cast bar too."] =
    "Focus follows this cast bar, so this hides Focus's cast bar too."
L["Bring it back on the Units page (%s) or with %s."] =
    "Bring it back on the Units page (%s) or with %s."

-- Text label entry. Its first tab is "General" (already keyed above), not
-- "Label": on an entry called Text label the word was the entry's, not the tab's.
L["Text label"]                  = "Text label"
L["Show label"]                  = "Show label"
L["Label text"]                  = "Label text"
L["Placement"]                   = "Placement"
L["Alignment"]                   = "Alignment"
L["Attach to"]                   = "Attach to"
L["Icon grid"]                   = "Icon grid"
L["Label anchor point"]          = "Label anchor point"
L["Attached display anchor point"] = "Attached display anchor point"
L["Horizontal alignment"]        = "Horizontal alignment"
L["Vertical alignment"]          = "Vertical alignment"
L["Rotation (degrees)"]          = "Rotation (degrees)"
L["Top"]                         = "Top"
L["Middle"]                      = "Middle"
L["Bottom"]                      = "Bottom"
L["LSM font for the label."]     = "LSM font for the label."
L["Label font size in pixels."]  = "Label font size in pixels."
L["Outline / monochrome flags."] = "Outline / monochrome flags."
L["Color of the label text."]    = "Color of the label text."

-- Spells editor extras
L["Spell known"]                 = "Spell known"
L["Spell not known"]             = "Spell not known"
L["Category"]                    = "Category"
L["Category for future filtering. Currently informational only."] =
    "Category for future filtering. Currently informational only."

-- Settings revamp v2 (options-ui-§13 / options-ui-§16 / options-ui-§17 / options-ui-§18)
--
-- Tab names the strip draws, and the SUBSECTION headings a tab carries when it
-- mixes kinds of control (options-ui-§7). A subgroup names the KIND of control,
-- never a repeat of its tab's own name.
L["Size and position"]           = "Size and position"
L["Spell icon"]                  = "Spell icon"
L["States"]                      = "States"
L["Size"]                        = "Size"
L["Fill"]                        = "Fill"
L["Background"]                  = "Background"
L["Text"]                        = "Text"
L["Charges"]                     = "Charges"
L["Spell list"]                  = "Spell list"
L["The tracked spells for the selected specialization, in priority order."] =
    "The tracked spells for the selected specialization, in priority order."
L["The tracked spells for the selected class, in priority order."] =
    "The tracked spells for the selected class, in priority order."
L["Drag to reorder"]             = "Drag to reorder"
L["Cast time color"]             = "Cast time color"
L["Font (both texts)"]           = "Font (both texts)"

-- The Units page's rail (KickCD#33): one tooltip per entry, and its Defaults.
L["The interrupt icons: size and layout, appearance, annotations and ready glow."] =
    "The interrupt icons: size and layout, appearance, annotations and ready glow."
L["The cast bar: size and position, text, and the colors for casts you can and cannot interrupt."] =
    "The cast bar: size and position, text, and the colors for casts you can and cannot interrupt."
L["The unit's identity label: what it says, where it sits and its font."] =
    "The unit's identity label: what it says, where it sits and its font."
L["Restore every tab of the entry selected on the left, for the unit in the band, to its defaults. The other unit keeps its own. The band's Enable this unit and Link to Target are reset by the General page's Defaults."] =
    "Restore every tab of the entry selected on the left, for the unit in the band, to its defaults. The other unit keeps its own. The band's Enable this unit and Link to Target are reset by the General page's Defaults."
L["Restore every General setting on this profile to its default: the Master controls, Advanced and Window tabs, and both units' Enable this unit and Focus's Link to Target, which sit in the Units page's band. The Skin tab and the Minimap button keep theirs."] =
    "Restore every General setting on this profile to its default: the Master controls, Advanced and Window tabs, and both units' Enable this unit and Focus's Link to Target, which sit in the Units page's band. The Skin tab and the Minimap button keep theirs."

-- The skin (core/SkinSetup.lua, settings/General.lua's Skin tab rows; skinning-§2, §3)
L["Ka0s skins"]                  = "Ka0s skins"
L["EllesmereUI"]                 = "EllesmereUI"
L["Ka0s Default"]                = "Ka0s Default"
L["Reload your interface (/reload) to finish changing the skin."] =
    "Reload your interface (/reload) to finish changing the skin."
L["Skin source"]                 = "Skin source"
L["Where this addon's look comes from: the Ka0s skin chosen below, or EllesmereUI."] =
    "Where this addon's look comes from: the Ka0s skin chosen below, or EllesmereUI."
L["Skin"]                        = "Skin"
L["The Ka0s skin this addon wears. Changes the icon grids, cast bars, labels and settings pages right away."] =
    "The Ka0s skin this addon wears. Changes the icon grids, cast bars, labels and settings pages right away."
L["Ignore settings panel"]       = "Ignore settings panel"
L["Keep this addon's settings panel in the game's own look. The rest still wears the skin."] =
    "Keep this addon's settings panel in the game's own look. The rest still wears the skin."
L["Ignore fonts"]                = "Ignore fonts"
L["Keep every font in this addon as the game draws it. The skin still colors the text."] =
    "Keep every font in this addon as the game draws it. The skin still colors the text."
L["The font this addon's text uses, over the skin's own. Empty keeps the skin's."] =
    "The font this addon's text uses, over the skin's own. Empty keeps the skin's."
L["Texture"]                     = "Texture"
L["The texture this addon's bars use, over the skin's own. Empty keeps the skin's."] =
    "The texture this addon's bars use, over the skin's own. Empty keeps the skin's."
-- The Font outline (LibKa0s v1.82.0, Skin minor 9, ruling D-06): the schema row and its three modes.
L["Font outline"]                = "Font outline"
L["Where the skin outlines this addon's text: all of it, its HUD text only, or nowhere."] =
    "Where the skin outlines this addon's text: all of it, its HUD text only, or nowhere."
L["All text"]                    = "All text"
L["HUD text only"]               = "HUD text only"
-- The reserved `skin` verb's help: LibKa0s's SKIN_PICKER_STRINGS.VERB_HELP, one wording for every host.
L["Choose a skin: open the skin picker"] = "Choose a skin: open the skin picker"
L["Skin picker seen"]            = "Skin picker seen"
L["Whether the first-run skin picker was closed on this profile."] =
    "Whether the first-run skin picker was closed on this profile."

-- The 2026-12-25 settings review (docs/settings-review/2026-12-25/, PIL-REV): reworded labels and
-- tooltips, each with its default sentence and tails (options-ui-§21, §32, §33).
L["Anchor point"] =
    "Anchor point"
L["Height of the cast bar, in pixels. Not read while Auto-size to icon grid is on and the bar is vertical. Default: 24 px."] =
    "Height of the cast bar, in pixels. Not read while Auto-size to icon grid is on and the bar is vertical. Default: 24 px."
L["Horizontal offset from the anchor, in pixels (positive = right). Default: 0 px."] =
    "Horizontal offset from the anchor, in pixels (positive = right). Default: 0 px."
L["Horizontal offset of the charges badge from its anchor point, in pixels (positive = right). Default: -2 px. Needs Show charges."] =
    "Horizontal offset of the charges badge from its anchor point, in pixels (positive = right). Default: -2 px. Needs Show charges."
L["Match the cast bar's length to the icon grid: a horizontal bar takes the grid's width, a vertical bar its height. Cast bar width (px) is not read while this is on and the bar is horizontal; Cast bar height (px) while it is vertical. Default: on."] =
    "Match the cast bar's length to the icon grid: a horizontal bar takes the grid's width, a vertical bar its height. Cast bar width (px) is not read while this is on and the bar is horizontal; Cast bar height (px) while it is vertical. Default: on."
L["Maximum characters (0 = no limit)"] =
    "Maximum characters (0 = no limit)"
L["Show the cast spell's name on the bar. Its color is set for each cast state, under Spell name on the Interruptible and Non-interruptible tabs. Default: on."] =
    "Show the cast spell's name on the bar. Its color is set for each cast state, under Spell name on the Interruptible and Non-interruptible tabs. Default: on."
L["Show the cast time on the bar, in the form Cast time format picks. Default: on."] =
    "Show the cast time on the bar, in the form Cast time format picks. Default: on."
L["Show the spell's tooltip while the pointer is over an icon. Default: off."] =
    "Show the spell's tooltip while the pointer is over an icon. Default: off."
L["The most characters of the spell name the bar shows before an ellipsis. Default: 0 (no limit)."] =
    "The most characters of the spell name the bar shows before an ellipsis. Default: 0 (no limit)."
L["The point of the bar the cast time is pinned to. Default: Center."] =
    "The point of the bar the cast time is pinned to. Default: Center."
L["The point of the bar the spell name is pinned to. Default: Center."] =
    "The point of the bar the spell name is pinned to. Default: Center."
L["Vertical offset from the anchor, in pixels (positive = up). Default: -20 px."] =
    "Vertical offset from the anchor, in pixels (positive = up). Default: -20 px."
L["Vertical offset from the anchor, in pixels (positive = up). Default: 0 px."] =
    "Vertical offset from the anchor, in pixels (positive = up). Default: 0 px."
L["Vertical offset of the charges badge from its anchor point, in pixels (positive = up). Default: 2 px. Needs Show charges."] =
    "Vertical offset of the charges badge from its anchor point, in pixels (positive = up). Default: 2 px. Needs Show charges."
L["Width and height of the spell icon, in pixels; 0 hides it. Capped at the bar's short axis, so the icon never overflows it. Not read while Icon position is Off. Default: 24 px."] =
    "Width and height of the spell icon, in pixels; 0 hides it. Capped at the bar's short axis, so the icon never overflows it. Not read while Icon position is Off. Default: 24 px."
L["Width of the cast bar, in pixels. Not read while Auto-size to icon grid is on and the bar is horizontal. Default: 250 px."] =
    "Width of the cast bar, in pixels. Not read while Auto-size to icon grid is on and the bar is horizontal. Default: 250 px."
L["%s px"] =
    "%s px"
L["%s seconds"] =
    "%s seconds"
L["0 (automatic)"] =
    "0 (automatic)"
L["1 second"] =
    "1 second"
L["Cast bar anchor point"] =
    "Cast bar anchor point"
L["Cooldown color"] =
    "Cooldown color"
L["Default: %s."] =
    "Default: %s."
L["Draw this in the skin's look. %s is not read while this is on. Default: on."] =
    "Draw this in the skin's look. %s is not read while this is on. Default: on."
L["Focus mirrors Target's icon grid, cast bar and label appearance. Untick to give Focus its own. Default: on."] =
    "Focus mirrors Target's icon grid, cast bar and label appearance. Untick to give Focus its own. Default: on."
L["Free: drag the bar anywhere. Anchored to primary icon: the bar follows the icon grid's primary icon at the configured anchor points and offsets. Default: Anchored to primary icon."] =
    "Free: drag the bar anywhere. Anchored to primary icon: the bar follows the icon grid's primary icon at the configured anchor points and offsets. Default: Anchored to primary icon."
L["Gap between the icons, in pixels. Default: 0 px."] =
    "Gap between the icons, in pixels. Default: 0 px."
L["Hide the cooldown swipe and countdown text on a cooldown 1.6 seconds long or shorter, which is the global cooldown. The icon still returns to its ready opacity and color. Default: on."] =
    "Hide the cooldown swipe and countdown text on a cooldown 1.6 seconds long or shorter, which is the global cooldown. The icon still returns to its ready opacity and color. Default: on."
L["Horizontal offset of the secondary block from the anchor, in pixels (positive = right). Default: 0 px."] =
    "Horizontal offset of the secondary block from the anchor, in pixels (positive = right). Default: 0 px."
L["Horizontal offset from the icon's anchor point, in pixels (positive = right). Default: 0 px."] =
    "Horizontal offset from the icon's anchor point, in pixels (positive = right). Default: 0 px."
L["Horizontal: the bar lies across, wider than it is tall. Vertical: the bar stands upright, taller than it is wide. Growth direction picks the side it fills toward. Default: Horizontal."] =
    "Horizontal: the bar lies across, wider than it is tall. Vertical: the bar stands upright, taller than it is wide. Growth direction picks the side it fills toward. Default: Horizontal."
L["How fast the rays turn, as a relative speed: 0.25 is the game's own pace, 0.5 twice as fast. Button style only."] =
    "How fast the rays turn, as a relative speed: 0.25 is the game's own pace, 0.5 twice as fast. Button style only."
L["How many columns of icons the secondary block has. Default: 3."] =
    "How many columns of icons the secondary block has. Default: 3."
L["How many laps the first ring of sparkles makes around the icon each second; each further ring is slower. Higher is faster. Auto cast style only."] =
    "How many laps the first ring of sparkles makes around the icon each second; each further ring is slower. Higher is faster. Auto cast style only."
L["How many laps the lines make around the icon each second. Higher is faster. Pixel style only."] =
    "How many laps the lines make around the icon each second. Higher is faster. Pixel style only."
L["How many rows of icons the secondary block has. Default: 2."] =
    "How many rows of icons the secondary block has. Default: 2."
L["How much of each icon's edge is cropped away. 8% trims the game's own icon border. Default: 10%."] =
    "How much of each icon's edge is cropped away. 8% trims the game's own icon border. Default: 10%."
L["Icon anchor point"] =
    "Icon anchor point"
L["Icon crop (%)"] =
    "Icon crop (%)"
L["Icon spacing (px)"] =
    "Icon spacing (px)"
L["Length of each line, in pixels; 0 sizes the lines from the icon. Pixel style only."] =
    "Length of each line, in pixels; 0 sizes the lines from the icon. Pixel style only."
L["Opacity of the icon while its spell is on cooldown. Default: 25%."] =
    "Opacity of the icon while its spell is on cooldown. Default: 25%."
L["Opacity of the icon while its spell is ready. Default: 100%."] =
    "Opacity of the icon while its spell is ready. Default: 100%."
L["Paces /kcd sim: how many seconds the simulator waits between steps as it plays. A change takes effect from the next step. Default: 1 second."] =
    "Paces /kcd sim: how many seconds the simulator waits between steps as it plays. A change takes effect from the next step. Default: 1 second."
L["Primary frequency (laps per second)"] =
    "Primary frequency (laps per second)"
L["Rotate the label. 0 = upright. Default: 0 degrees."] =
    "Rotate the label. 0 = upright. Default: 0 degrees."
L["Scales the sparkles. Auto cast style only."] =
    "Scales the sparkles. Auto cast style only."
L["Secondary frequency (laps per second)"] =
    "Secondary frequency (laps per second)"
L["Secondary size (% of primary)"] =
    "Secondary size (% of primary)"
L["Show a charges badge on the icon of a spell with charges. Default: on."] =
    "Show a charges badge on the icon of a spell with charges. Default: on."
L["Show the radial swipe over an icon while its spell is on cooldown or recharging. While it is off, the cooldown opacity, color and text still show the cooldown. Default: on."] =
    "Show the radial swipe over an icon while its spell is on cooldown or recharging. While it is off, the cooldown opacity, color and text still show the cooldown. Default: on."
L["Show the seconds left on each icon's cooldown, over the icon. Default: on."] =
    "Show the seconds left on each icon's cooldown, over the icon. Default: on."
L["Show the spark on the bar's leading edge. Default: on."] =
    "Show the spark on the bar's leading edge. Default: on."
L["Show this unit's identity label. Default: on."] =
    "Show this unit's identity label. Default: on."
L["Text shown on this unit's label. Default: %s."] =
    "Text shown on this unit's label. Default: %s."
L["The cast bars keep their own Cast bar opacity (Units > Cast bar > Size and position)."] =
    "The cast bars keep their own Cast bar opacity (Units > Cast bar > Size and position)."
L["The cast bars keep their own Cast bar scale (Units > Cast bar > Size and position)."] =
    "The cast bars keep their own Cast bar scale (Units > Cast bar > Size and position)."
L["The point of the cast bar pinned to the primary icon. Default: Top left."] =
    "The point of the cast bar pinned to the primary icon. Default: Top left."
L["The point of the display chosen in Attach to that the label is pinned to. Default: Top."] =
    "The point of the display chosen in Attach to that the label is pinned to. Default: Top."
L["The point of the label pinned to that display. Default: Bottom."] =
    "The point of the label pinned to that display. Default: Bottom."
L["The point of the primary icon the cast bar is pinned to. Default: Bottom left."] =
    "The point of the primary icon the cast bar is pinned to. Default: Bottom left."
L["The point of the primary icon the secondary block is pinned to. Default: Right middle."] =
    "The point of the primary icon the secondary block is pinned to. Default: Right middle."
L["Track this unit: its icon grid, cast bar and label. Off hides all three. Default: on."] =
    "Track this unit: its icon grid, cast bar and label. Off hides all three. Default: on."
L["Turn this unit's cast bar on. While it is off, no bar is drawn and the other Cast bar settings do nothing. Default: on."] =
    "Turn this unit's cast bar on. While it is off, no bar is drawn and the other Cast bar settings do nothing. Default: on."
L["Vertical offset of the secondary block from the anchor, in pixels. Positive moves it down, the opposite of the addon's other Y offsets. Default: 0 px."] =
    "Vertical offset of the secondary block from the anchor, in pixels. Positive moves it down, the opposite of the addon's other Y offsets. Default: 0 px."
L["Vertical offset from the icon's anchor point, in pixels (positive = up). Default: -1 px."] =
    "Vertical offset from the icon's anchor point, in pixels (positive = up). Default: -1 px."
L["Vertical offset from the anchor, in pixels (positive = up). Default: 12 px."] =
    "Vertical offset from the anchor, in pixels (positive = up). Default: 12 px."
L["Visual style of the primary-icon glow. Not read while Primary glow trigger is Never. Default: Pixel border."] =
    "Visual style of the primary-icon glow. Not read while Primary glow trigger is Never. Default: Pixel border."
L["Visual style of the secondary-icon glow. Not read while Secondary glow trigger is Never. Default: Pixel border."] =
    "Visual style of the secondary-icon glow. Not read while Secondary glow trigger is Never. Default: Pixel border."
L["When to show the glow on secondary icons. Default: Never."] =
    "When to show the glow on secondary icons. Default: Never."
L["When to show the glow on the primary icon. Default: Never."] =
    "When to show the glow on the primary icon. Default: Never."
L["Where to place the spell icon, or hide it entirely. Off hides the icon; so does Icon size 0. Default: Off."] =
    "Where to place the spell icon, or hide it entirely. Off hides the icon; so does Icon size 0. Default: Off."
L["Which display the label is attached to, the icon grid or the cast bar. Default: Icon grid."] =
    "Which display the label is attached to, the icon grid or the cast bar. Default: Icon grid."
L["Which edge of the label the text lines up with, top to bottom, when the label wraps or is rotated. Default: Middle."] =
    "Which edge of the label the text lines up with, top to bottom, when the label wraps or is rotated. Default: Middle."
L["Which layer the icon grids, cast bars and labels draw in, all three together. A higher layer draws over a lower one."] =
    "Which layer the icon grids, cast bars and labels draw in, all three together. A higher layer draws over a lower one."
L["Which side of the label the text lines up with when the label wraps or is rotated. Default: Center."] =
    "Which side of the label the text lines up with when the label wraps or is rotated. Default: Center."
L["Which side the cast bar fills toward. Options change with Orientation: horizontal gives Right / Left, vertical gives Up / Down. Default: Right."] =
    "Which side the cast bar fills toward. Options change with Orientation: horizontal gives Right / Left, vertical gives Up / Down. Default: Right."
L["Which way new icons are added to the secondary block: the first direction fills a line, and the second picks where the next line starts. Default: First down then right."] =
    "Which way new icons are added to the secondary block: the first direction fills a line, and the second picks where the next line starts. Default: First down then right."
L["Width and height of each secondary icon, as a share of the primary icon's size. Default: 50%."] =
    "Width and height of each secondary icon, as a share of the primary icon's size. Default: 50%."
L["Width and height of the primary icon, in pixels. Default: 64 px."] =
    "Width and height of the primary icon, in pixels. Default: 64 px."
L["off"] =
    "off"
L["on"] =
    "on"
L["Primary length (px, 0 = automatic)"] =
    "Primary length (px, 0 = automatic)"
L["Secondary length (px, 0 = automatic)"] =
    "Secondary length (px, 0 = automatic)"
