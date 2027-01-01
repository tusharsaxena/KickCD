-- core/Database_Migrations.lua -- the profile migrations (peeled from core/Database.lua, #29)
--
-- Every shape-driven migrator (FoldLegacyUnits, BackfillLabelStyle,
-- MigrateSpecKeys, MigrateColorShape, MigrateFontFlags, MigrateHudSkin, MigrateFlagsFromSkin,
-- MigrateSkinFontPicks, MigrateFullSkin), the `migrations` ladder
-- and its runner, Database:MigrateProfile, kept together so the step order reads
-- in one place. A pure move: core/Database.lua had grown to 1121 lines, inside
-- layout-§1's 1000-1500 band.
--
-- The migrators are methods on NS.Database, which core/Database.lua creates; this
-- file defines them on that table at load, so it sits directly after it in the
-- TOC. Database:Init and Database:OnProfileChanged call them at run time. The
-- shared pieces come off NS and the table: NS.SCHEMA_VERSION (the runner's
-- target, published by core/Database.lua) and its deep copy (Database._copy).

local _, NS = ...

local Database           = NS.Database
local SCHEMA_VERSION     = NS.SCHEMA_VERSION
local copy               = Database._copy

-- ---------------------------------------------------------------------------
-- Profile migration
-- ---------------------------------------------------------------------------
--
-- Schema changes that aren't pure additions need a migration: the
-- previous shape stays in saved-vars for any user who had the addon
-- installed at the older version, and a new install writes the latest.
-- This is the extension point. Each step in `migrations` is a PURE,
-- idempotent function of the db and writes no stamp: MigrateProfile owns
-- db.global.schemaVersion and advances it only past a step that returned
-- without raising (savedvariables-§1). Adding a v7 step means: append
-- `migrations[6] = function(db) ... end` below and bump NS.SCHEMA_VERSION
-- at the top of core/Database.lua. No bootstrap changes required.
--
-- A step whose data is per-PROFILE must not rely on the per-ACCOUNT stamp
-- alone: it would convert only the profile active on the day the account
-- crossed that version. Such a step is also shape-driven and runs from
-- Database:Init and every OnProfileChanged (FoldLegacyUnits,
-- BackfillLabelStyle, MigrateSpecKeys, MigrateColorShape, MigrateFontFlags,
-- MigrateHudSkin, MigrateFlagsFromSkin, MigrateSkinFontPicks, MigrateFullSkin; the last four are
-- gated on a per-profile record, not on shape).

-- Every line a migration step logs sits behind the same debug guard; one place
-- for it keeps the steps readable. Values go in as they are: the sink makes them
-- text behind its gate (debug-logging-§4).
local function migrateDebug(fmt, ...)
    if NS.State and NS.State.debug then
        NS.Debug("Migrate", fmt, ...)
    end
end

-- ── what the login changed (debug-logging-§8; docs/debug-coverage/2026-12-30, DC-5) ─────────
--
-- Migrations run at login and logging is always off then, so none of the lines above can be read
-- after one. While Database:Init runs, each step also counts here, and FinishLoginTrace holds ONE
-- line in the console's at-enable queue, written when logging is next turned on. A login that
-- changes nothing builds and holds nothing.

-- The order the counts print in: { key, one, many }.
local LOGIN_PARTS = {
    { "color",   "color",                     "colors" },
    { "flag",    "font flag",                 "font flags" },
    { "spec",    "spec key",                  "spec keys" },
    { "unit",    "old unit table",            "old unit tables" },
    { "label",   "label style field",         "label style fields" },
    { "hud",     "HUD style on the skin",     "HUD styles on the skin" },
    { "outline", "font flag on From skin",    "font flags on From skin" },
    { "face",    "picked font kept",          "picked fonts kept" },
    { "skin",    "profile put on the skin",   "profiles put on the skin" },
    { "font",    "retired font",              "retired fonts" },
}

-- The login's counts, `from` (the stamp it found) and `failed`; nil outside Database:Init.
local login

--- Count `n` changes of one kind, while a login is being traced.
local function note(kind, n)
    if login and n > 0 then login[kind] = (login[kind] or 0) + n end
end

--- Database:Init calls this before the first step.
function Database.BeginLoginTrace() login = {} end

--- Database:Init calls this after the last one: `seeded` is how many spell lists BuildSpells made.
function Database.FinishLoginTrace(seeded)
    local t = login
    login = nil
    if not (t and NS.DebugLog and NS.DebugLog.DebugAtEnable) then return end
    local parts, counts = {}, {}
    if t.from then parts[1] = ("schema v%d -> v%d"):format(t.from, t.to) end
    if t.failed then parts[#parts + 1] = t.failed end
    for _, p in ipairs(LOGIN_PARTS) do
        local n = t[p[1]]
        if n then counts[#counts + 1] = ("%d %s"):format(n, n == 1 and p[2] or p[3]) end
    end
    if #counts > 0 then parts[#parts + 1] = table.concat(counts, ", ") end
    if seeded > 0 then
        parts[#parts + 1] = ("%d spell %s seeded"):format(seeded, seeded == 1 and "list" or "lists")
    end
    if #parts == 0 then return end
    NS.DebugLog.DebugAtEnable("Migrate", "at login: %s", table.concat(parts, "; "))
end

--- Log a seeding on a profile switch, copy or reset; the login's is counted above.
function Database.TraceSeeded(n)
    if n > 0 then migrateDebug("seeded %d spell list(s)", n) end
end

-- The legacy top-level tables that fold into units.target. The same two names
-- appear one level down under `p.anchors`, which folds separately because it
-- merges into an existing sub-table rather than moving wholesale.
local LEGACY_TOPLEVEL = { "icons", "castbar" }

-- Merge the legacy top-level `anchors` table INTO units.target.anchors rather
-- than replacing it — a profile can already carry a per-unit anchors table and
-- overwriting it would drop a saved position — then clear the legacy one.
local function foldAnchors(p, t)
    t.anchors = t.anchors or {}
    for _, k in ipairs(LEGACY_TOPLEVEL) do
        if p.anchors[k] ~= nil then t.anchors[k] = p.anchors[k] end
    end
    p.anchors = nil
end

--- Fold a legacy pre-units profile (top-level icons/castbar/anchors) into
--- units.target. Idempotent and SHAPE-DRIVEN, not version-gated: a v1 account
--- that stored schemaVersion as the default never persisted it, so AceDB's
--- defaults merge backfills it to the new CURRENT value and masks the account
--- as already-current (the same KCD-20 backfill trap documented in
--- MigrateProfile). Keying on the presence of the old top-level tables detects
--- exactly the accounts that carry customized legacy data; a fresh v2 install
--- has no top-level icons/castbar/anchors and is a no-op.
function Database:FoldLegacyUnits(db)
    db = db or self.db
    if not (db and db.profile) then return end
    local p = db.profile
    if p.icons == nil and p.castbar == nil and p.anchors == nil then return end
    p.units = p.units or {}
    p.units.target = p.units.target or {}
    local t = p.units.target
    for _, k in ipairs(LEGACY_TOPLEVEL) do
        if p[k] ~= nil then t[k] = p[k]; p[k] = nil end
    end
    if p.anchors ~= nil then foldAnchors(p, t) end
    if t.enabled == nil then t.enabled = true end
    note("unit", 1)
    migrateDebug("folded the old top-level tables into units.target")
end

--- Backfill units.<unit>.label.style on a profile saved before the single
--- text-label feature, AND key-fill any individual style fields added since
--- (e.g. `color`). Idempotent and SHAPE-DRIVEN (keyed on style == nil, or on
--- individual keys missing from an existing style), not version-gated —
--- same rationale as FoldLegacyUnits (AceDB defaults merge would mask the
--- account as already-current). show/text are left exactly as saved; the
--- whole style is filled from LABELSTYLE_DEFAULT when missing, and — for a
--- profile that already has a style table — only keys ABSENT from it are
--- copied in, so a user's customized values are never overwritten. A fresh
--- install already has every key and is a no-op.
function Database:BackfillLabelStyle(db)
    db = db or self.db
    if not (db and db.profile and db.profile.units) then return end
    -- Read at CALL time: defaults/Profile.lua loads after core/ (see aceDBDefaults).
    local LABELSTYLE_DEFAULT = NS.LABELSTYLE_DEFAULT or {}
    local filled = 0
    for _, unit in ipairs({ "target", "focus" }) do
        local u = db.profile.units[unit]
        if u then
            u.label = u.label or {}
            u.label.style = u.label.style or {}
            for k, v in pairs(LABELSTYLE_DEFAULT) do
                if u.label.style[k] == nil then
                    u.label.style[k] = copy(v)
                    filled = filled + 1
                end
            end
        end
    end
    if filled > 0 then
        note("label", filled)
        migrateDebug("filled %d label style field(s)", filled)
    end
end

-- Snapshot the string-typed keys before anything mutates: rekeying a table
-- while pairs() walks it is undefined behavior in Lua.
local function collectStringKeys(bySpec)
    local rekey = {}
    for specKey, list in pairs(bySpec) do
        if type(specKey) == "string" then
            rekey[#rekey + 1] = { key = specKey, list = list }
        end
    end
    return rekey
end

-- Move one collected entry onto its numeric specID. Data safety: a key that
-- can't be resolved is LEFT IN PLACE rather than dropped, and an incoming key
-- never overwrites an existing numeric one.
local function rekeyOne(bySpec, entry, classFile)
    local specID = NS.Util.ResolveSpecID(entry.key, classFile)
    if not specID then
        migrateDebug("spells: %s/%s unresolved, left as-is",
            classFile, entry.key)
    elseif bySpec[specID] ~= nil then
        migrateDebug("spells: %s/%s collides with %d, left as-is",
            classFile, entry.key, specID)
    else
        bySpec[specID] = entry.list
        bySpec[entry.key] = nil
        note("spec", 1)
        migrateDebug("spells: %s/%s -> %d",
            classFile, entry.key, specID)
    end
end

--- Rekey `profile.spells[CLASS]` from spec NAME tokens to numeric spec IDs.
---
--- Up to v2 the spec key was the player's localized spec name, uppercased
--- and whitespace-stripped. That silently broke every non-English client:
--- a frFR Elemental Shaman derived "ELEMENTAIRE" and never matched the
--- "ELEMENTAL" key the defaults shipped, so the addon tracked nothing
--- (issue #8). v3 keys on the numeric specID instead, which is invariant.
---
--- Idempotent and SHAPE-DRIVEN (keyed on the key TYPE, not the schema
--- version) for the same reason as FoldLegacyUnits / BackfillLabelStyle:
--- the version is per-ACCOUNT but spells are per-PROFILE, so a
--- version-gated step would migrate only whichever profile happened to be
--- active at upgrade time and leave every other profile broken. Running it
--- unconditionally on each profile swap catches them all as they load.
---
--- Data safety: a key that can't be resolved is LEFT IN PLACE rather than
--- dropped, and an incoming key never overwrites an existing numeric one.
--- Losing a user's customized list is worse than leaving a stale key.
function Database:MigrateSpecKeys(db)
    db = db or self.db
    if not (db and db.profile) then return end
    local spells = db.profile.spells
    if type(spells) ~= "table" then return end

    local Util = NS.Util
    if not (Util and Util.ResolveSpecID) then return end

    for classFile, bySpec in pairs(spells) do
        if type(bySpec) == "table" then
            for _, entry in ipairs(collectStringKeys(bySpec)) do
                rekeyOne(bySpec, entry, classFile)
            end
        end
    end
end

-- The color-shape step's three helpers; the docstring below states the rule.
local function looksLikeColor(v)
    if type(v) ~= "table" then return false end
    local n = #v
    if n < 3 or n > 4 then return false end
    for i = 1, n do
        local c = v[i]
        if type(c) ~= "number" or c < 0 or c > 1 then return false end
    end
    return true
end

local function keyedEquals(v, d)
    return v.r == d.r and v.g == d.g and v.b == d.b and v.a == d.a
end

-- The resolved value for one array-bearing color `v` whose declared default
-- is `d` (nil when the path has none). The rule is MigrateColorShape's, below.
local function reshapeColor(v, d)
    if v.r == nil or type(d) ~= "table" or keyedEquals(v, d) then
        return { r = v[1], g = v[2], b = v[3], a = v[4] or 1 }
    end
    for i = 4, 1, -1 do v[i] = nil end
    return v
end

--- v3 -> v4: colors move from a positional { r, g, b, a } array to the keyed
--- { r =, g =, b =, a = } table.
---
--- The shape is the collection's: LibKa0s-Slash-1.0 parses into it and renders
--- from it, and LibKa0s-Options-1.0's color picker decodes and encodes it. The
--- alternative was translating at every seam, in both libraries, forever.
---
--- Walks the whole profile rather than a hardcoded path list. A path list would
--- have to be kept in step with every color row added to the schema, and a row
--- missed there is a color that silently reads nil on every channel and renders
--- as the fallback — the exact failure this migration exists to prevent, moved
--- one release later. The shape test is deliberately narrow: a table whose array
--- part is 3 or 4 long and holds only numbers in 0..1 (keys beside it are
--- allowed; see the hybrid below). That cannot match an anchor table ({ point =, x =, y = }), a spell list
--- (array of tables), or a curve (values outside 0..1 and longer).
--- CRITICAL: by the time this runs, AceDB has ALREADY merged the new keyed
--- defaults into the saved table. `copyDefaults` fills any key the saved table
--- lacks, and a saved positional array lacks r/g/b/a — so a pre-migration color
--- arrives here as a HYBRID: `{ 0.25, 0.5, 0.75, 0.5, r = 1, g = 0.4, ... }`,
--- carrying the user's values in the array part and the DEFAULTS in the keys.
---
--- Detecting "already keyed" by the mere presence of `.r` would therefore skip
--- every row it was written to convert, and every one would silently read back
--- as its default. The array part is the tell: if `[1]` is a number, an
--- array is there to resolve, and WHICH half is the user's depends on the keys:
---
---   * the keyed part equals the declared default at the same path (compared
---     channel by channel, SameValue on numbers), or there is no declared
---     default there, or no keyed part at all: the keys are AceDB's backfill
---     and the array is the user's color. Convert array -> keys.
---   * the keyed part differs from the default: the keys are a post-upgrade
---     edit (the profile was converted once, then edited, and an array part
---     lingered). Keep the keys and drop [1]..[4]; converting would roll the
---     player's newer choice back to an older one.
---
--- Runs from Database:Init and every OnProfileChanged as well as from the
--- ladder (KICKCD-R-01): the stamp is per-account, colors are per-profile, and
--- a stamp-gated step converted only the profile active at the upgrade. Every
--- rule above is idempotent, so running it on every load costs one walk.
--- docs/schema.md -> "Migration: positional colors to the keyed shape" states
--- the same rule.
function NS.Database:MigrateColorShape(db)
    if not (db and db.profile) then return end

    local converted = 0
    -- `d` is NS.DEFAULT_PROFILE's subtree at the same key as `t`, or nil.
    local function walk(t, d, depth)
        -- Bounded: the profile is a shallow settings tree, and an unbounded
        -- recursion over user data is a hang rather than an error.
        if type(t) ~= "table" or depth > 12 then return end
        for k, v in pairs(t) do
            local dv = type(d) == "table" and d[k] or nil
            if looksLikeColor(v) then
                t[k] = reshapeColor(v, dv)
                converted = converted + 1
            elseif type(v) == "table" then
                walk(v, dv, depth + 1)
            end
        end
    end

    walk(db.profile, NS.DEFAULT_PROFILE, 0)
    note("color", converted)
    if converted > 0 and NS.Debug then
        NS.Debug("Init", "migrated %s color(s) to the keyed shape", converted)
    end
end

--- v4 -> v5: the "NONE" font-flag token becomes the empty string.
---
--- A STORED-VALUE TYPE CHANGE, so it takes the full savedvariables treatment
--- rather than an edit to defaults/Profile.lua: the three font-flag dropdowns
--- now offer LibKa0s' canonical set (options-ui-§16), where "None" is the EMPTY
--- STRING because that is what FontString:SetFont spells "no outline, no
--- monochrome" as. This addon shipped the literal "NONE", which SetFont did not
--- recognize and therefore ignored -- so the rendering is unchanged either way,
--- and what the migration fixes is the DROPDOWN: a stored "NONE" matches no key
--- in the new list, and the control would have opened showing nothing.
---
--- Every unit, both cast-bar text and the icon countdown and the label. Walked
--- by explicit path rather than by shape, unlike MigrateColorShape: a bare
--- "NONE" string is not distinguishable from a legitimate user value anywhere
--- else in the profile, and three known paths per unit is not a list that needs
--- deriving.
function NS.Database:MigrateFontFlags(db)
    local p = db and db.profile
    if not (p and p.units) then return end

    local converted = 0
    local function fix(t, key)
        if type(t) == "table" and t[key] == "NONE" then
            t[key] = ""
            converted = converted + 1
        end
    end

    for _, unit in pairs(p.units) do
        if type(unit) == "table" then
            fix(unit.icons, "cooldownTextFlags")
            fix(unit.castbar, "fontFlags")
            fix(unit.label and unit.label.style, "flags")
        end
    end

    note("flag", converted)
    if converted > 0 and NS.Debug then
        NS.Debug("Init", "migrated %s font-flag token(s) off \"NONE\"", converted)
    end
end

--- v5 -> v6: the one-time HUD style reset (owner ruling O2 of Ka0sAddonsCommonTasks
--- docs/2026-10-29-SKINNING_ROLLOUT, the leg-1 ruling R3 kept for the published addons).
---
--- KickCD's HUD media picks gained a "Use the skin's ..." companion each (settings/Icons.lua,
--- settings/Castbar.lua, settings/Label.lua): the icon border and countdown font, the cast bar's
--- font and both states' bar texture and border, the label font. Adopting skins puts every one on
--- the skin ONCE, for every player, through LibKa0s-Skin-1.0's Skin.ResetToSkin: the companion
--- goes to true and the stored pick is KEPT, so a player who turns the companion off gets back
--- exactly the pick they had. Only the face, the texture and the border (DECISIONS X4): colors,
--- sizes, flags and shadows are not touched.
---
--- PER PROFILE, RECORDED PER PROFILE. The stamp is per account (KICKCD-R-01), so this runs from
--- Database:Init and every OnProfileChanged like the shape-driven steps; but "follows the skin" is
--- not a shape a later run could tell from the player's own choice, so a profile carries its own
--- record, skin.hudReset. False: the step resets the sixteen companions and sets it. True: the
--- step does nothing, so a companion the player turned off afterwards stays off for good. A
--- profile reset puts the record back to false, and the step then re-runs against defaults that
--- already follow the skin (X3), which writes nothing a player could see.
---
--- Only a companion that reads a boolean is named. The filter was written because ResetToSkin
--- (LibKa0s Skin minor 7) wrote the FROM_SKIN sentinel into a key it found neither a table nor a
--- bool; since Skin minor 8 (v1.81.0, R-6) a listed key ending in FromSkin is set true stored or
--- not, so that reason is gone. The filter stays (decision D-19: a step that already shipped keeps
--- producing the same result for a profile that migrates late), and it writes nothing a player
--- could see either way: an absent companion already reads AceDB's default, true.
--- Without the library the companions are set here directly, the same write.
local HUD_SKIN_COMPANIONS = {
    "icons.borderTextureFromSkin",
    "icons.cooldownTextFontFromSkin",
    "castbar.fontFromSkin",
    "castbar.interruptible.statusBarTextureFromSkin",
    "castbar.interruptible.borderTextureFromSkin",
    "castbar.uninterruptible.statusBarTextureFromSkin",
    "castbar.uninterruptible.borderTextureFromSkin",
    "label.style.fontFromSkin",
}
Database.HUD_SKIN_COMPANIONS = HUD_SKIN_COMPANIONS

--- The table holding a dotted path's last segment under `t`, and that segment; nil when a table
--- on the way is missing (nothing is created).
local function walkPath(t, path)
    local parent, leaf = t, nil
    for seg in path:gmatch("[^%.]+") do
        if leaf ~= nil then
            parent = parent[leaf]
            if type(parent) ~= "table" then return nil end
        end
        leaf = seg
    end
    return parent, leaf
end

--- Every unit's HUD companion flag that holds a stored boolean, as profile-relative paths.
local function hudSkinKeys(units)
    local keys = {}
    for unit, u in pairs(units) do
        if type(u) == "table" then
            for _, rel in ipairs(HUD_SKIN_COMPANIONS) do
                local parent, leaf = walkPath(u, rel)
                if parent and type(parent[leaf]) == "boolean" then
                    keys[#keys + 1] = "units." .. unit .. "." .. rel
                end
            end
        end
    end
    return keys
end

--- Put `keys` back on the skin: the library's ResetToSkin when it is loaded, else each flag to
--- true by hand. Answers how many it reset.
local function resetHudKeys(p, keys)
    local Skin = LibStub and LibStub("LibKa0s-Skin-1.0", true)
    if Skin and type(Skin.ResetToSkin) == "function" then
        return Skin.ResetToSkin(p, keys)
    end
    local n = 0
    for _, path in ipairs(keys) do
        local parent, leaf = walkPath(p, path)
        if parent then parent[leaf] = true; n = n + 1 end
    end
    return n
end

function NS.Database:MigrateHudSkin(db)
    local p = db and db.profile
    if not (p and type(p.units) == "table" and type(p.skin) == "table") then return end
    if p.skin.hudReset == true then return end

    local n = resetHudKeys(p, hudSkinKeys(p.units))
    p.skin.hudReset = true
    note("hud", n)
    migrateDebug("put %s HUD style pick(s) on the skin (one-time reset)", n)
end

--- v6 -> v7: Font flags onto From skin (LibKa0s v1.82.0, ruling D-07 of Ka0sAddonsCommonTasks
--- docs/2026-10-30-SKIN_FONTS_AND_FEEDBACK, Addendum 01).
---
--- Every Font flags row (the countdown, the cast bar's two texts, the label) gained "From skin"
--- ("@skin"), which follows the Skin tab's Font outline, and made it the default where OUTLINE was.
--- A flag still at the OLD default, OUTLINE, moves onto From skin once, so the Font outline reaches
--- it; any other flag the player picked ("", THICKOUTLINE, MONOCHROME, ...) stays as stored. An
--- OUTLINE the player picked on purpose cannot be told from the old default (AceDB strips a value
--- equal to its default, so it was never stored apart from it); the Font outline's HUD text only,
--- the default, and All text both draw it the same on the HUD.
---
--- PER PROFILE, RECORDED PER PROFILE, as MigrateHudSkin: the stamp is per account, so this runs from
--- Database:Init and every OnProfileChanged too, and a profile carries its own record,
--- skin.flagsReset. False: the step moves the flags and sets it. True: nothing, so an OUTLINE the
--- player picks afterwards is never moved. A profile reset puts the record back to false, and the
--- step re-runs against defaults already on From skin, a no-op.
local FLAG_RELS = { "icons.cooldownTextFlags", "castbar.fontFlags", "label.style.flags" }
local FLAGS_OLD_DEFAULT, FROM_SKIN = "OUTLINE", "@skin"

function NS.Database:MigrateFlagsFromSkin(db)
    local p = db and db.profile
    if not (p and type(p.units) == "table" and type(p.skin) == "table") then return end
    if p.skin.flagsReset == true then return end
    local n = 0
    for _, u in pairs(p.units) do
        if type(u) == "table" then
            for _, rel in ipairs(FLAG_RELS) do
                local parent, leaf = walkPath(u, rel)
                if parent and parent[leaf] == FLAGS_OLD_DEFAULT then
                    parent[leaf] = FROM_SKIN
                    n = n + 1
                end
            end
        end
    end
    p.skin.flagsReset = true
    note("outline", n)
    migrateDebug("put %s Font flags pick(s) on From skin (one-time)", n)
end

--- v7 -> v8: "Use the skin's font" off where the player picked another face (ruling D-15 of
--- Ka0sAddonsCommonTasks docs/2026-10-30-SKIN_FONTS_AND_FEEDBACK, the owner's call; AuraMaster's
--- AM-03 is the same step).
---
--- The v5 -> v6 HUD style reset put every "Use the skin's font" box on the skin and kept the stored
--- face, so a player's own pick (the owner's Ka0s Kait on the target label) has drawn the skin's
--- face since. This step turns the box off, once, on every text whose stored face is a pick: not
--- the stored default (Friz Quadrata, which AceDB never told apart from an unchanged row), not the
--- HUD face of the skin the profile wears (Skin:ResolveSkin(skin)["hud.font"]; Ka0s Default's when
--- the skin is unknown or the library is absent), and not a face a Ka0s skin drew before v1.82.0
--- (PRE_V182_FACES; v1.82.0 dropped them and v1.83.0 ships them again, but a skin stored them, so
--- they are no pick). So the stored face comes back. Only a box that is on is turned off; the stored
--- face is never written.
---
--- PER PROFILE, RECORDED PER PROFILE (skin.fontPicksKept), as the two steps above: a box the player
--- ticks again afterwards stays ticked. A profile reset puts the record back, and the step then finds
--- the defaults, which hold no pick.
local FONT_PICKS = {
    { "icons.cooldownTextFont", "icons.cooldownTextFontFromSkin" },
    { "castbar.font",           "castbar.fontFromSkin" },
    { "label.style.font",       "label.style.fontFromSkin" },
}
local FONT_DEFAULT = "Friz Quadrata TT"
local KA0S_DEFAULT_FACE = "Ka0s Prototype"
local PRE_V182_FACES = {
    ["Ka0s Oxanium SemiBold"] = true, ["Ka0s Oxanium Bold"] = true,
    ["Ka0s Inter SemiBold"] = true, ["Ka0s Inter"] = true, ["Ka0s Fira Sans"] = true,
}

--- The HUD face of the skin a profile wears: the library's resolved token, Ka0s Default's face
--- without the library or for a skin it does not know.
local function wornHudFace(p)
    local Skin = LibStub and LibStub("LibKa0s-Skin-1.0", true)
    local key = type(p.skin) == "table" and p.skin.skin or nil
    if Skin and type(Skin.ResolveSkin) == "function" then
        local tokens = Skin:ResolveSkin(type(key) == "string" and key or NS.DEFAULT_SKIN or "ka0s")
        if type(tokens) == "table" and type(tokens["hud.font"]) == "string" then return tokens["hud.font"] end
    end
    return KA0S_DEFAULT_FACE
end

--- True when a stored face is the player's own pick rather than the default or a skin's face.
local function isPick(face, worn)
    if type(face) ~= "string" or face == "" or face == "@skin" then return false end
    return face ~= FONT_DEFAULT and face ~= worn and not PRE_V182_FACES[face]
end

function NS.Database:MigrateSkinFontPicks(db)
    local p = db and db.profile
    if not (p and type(p.units) == "table" and type(p.skin) == "table") then return end
    if p.skin.fontPicksKept == true then return end
    local worn, n = wornHudFace(p), 0
    for _, u in pairs(p.units) do
        if type(u) == "table" then
            for _, pair in ipairs(FONT_PICKS) do
                local fParent, fLeaf = walkPath(u, pair[1])
                local cParent, cLeaf = walkPath(u, pair[2])
                if fParent and cParent and cParent[cLeaf] == true and isPick(fParent[fLeaf], worn) then
                    cParent[cLeaf] = false
                    n = n + 1
                end
            end
        end
    end
    p.skin.fontPicksKept = true
    note("face", n)
    migrateDebug("kept %s picked HUD face(s) off the skin's font (one-time)", n)
end

--- v8 -> v9: the one step onto the skin (FS-KC-FLIP; the owner's rulings of 2026-11-01). Existing
--- profiles follow the skin, not new profiles only, and a player's choices may be overwritten.
---
--- PER PROFILE, RECORDED PER PROFILE through the library's Skin.FollowOnce (skin.fullSkinReset), so it
--- runs from Database:Init and every OnProfileChanged like the three steps above, after them, so a
--- box MigrateSkinFontPicks turned off comes back on. A companion turned off afterwards stays off.
---
--- It names every companion, the eight HUD_SKIN_COMPANIONS and the new colors' and shadows', and the
--- three Font flags keys, whose readers are on S.FontFlags. Never a stored color or pick, so turning
--- a companion off brings the player's own back; never a class color or toggle, a size, the cooldown
--- tint, the cast bar's fill colors or skin.ignore*. The paths are dotted from the profile's root,
--- one list per call, because FollowOnce always takes the root. Without the library the same write
--- by hand: a path through a missing table is skipped, and `skin` is the one table it may create.
local FULL_SKIN_RELS = {
    "icons.borderColorFromSkin",
    "icons.cooldownTextColorFromSkin",
    "icons.cooldownTextShadowFromSkin",
    "icons.primaryGlowColorFromSkin",
    "icons.secondaryGlowColorFromSkin",
    "castbar.textColorFromSkin",
    "castbar.fontShadowFromSkin",
    "castbar.interruptible.bgColorFromSkin",
    "castbar.interruptible.nameTextColorFromSkin",
    "castbar.interruptible.borderColorFromSkin",
    "castbar.uninterruptible.bgColorFromSkin",
    "castbar.uninterruptible.nameTextColorFromSkin",
    "castbar.uninterruptible.borderColorFromSkin",
    "label.style.colorFromSkin",
    "label.style.shadowFromSkin",
}
for _, rel in ipairs(HUD_SKIN_COMPANIONS) do FULL_SKIN_RELS[#FULL_SKIN_RELS + 1] = rel end
for _, rel in ipairs(FLAG_RELS) do FULL_SKIN_RELS[#FULL_SKIN_RELS + 1] = rel end
Database.FULL_SKIN_RELS = FULL_SKIN_RELS

local FULL_SKIN_PATHS = {}
for _, unit in ipairs({ "target", "focus" }) do
    for _, rel in ipairs(FULL_SKIN_RELS) do
        FULL_SKIN_PATHS[#FULL_SKIN_PATHS + 1] = "units." .. unit .. "." .. rel
    end
end
Database.FULL_SKIN_PATHS = FULL_SKIN_PATHS

--- The step's own line, when it ran.
local function ranFullSkin(ran)
    if ran then
        note("skin", 1)
        migrateDebug("put the profile on the skin (one-time)")
    end
    return ran
end

function NS.Database:MigrateFullSkin(db)
    local p = db and db.profile
    if type(p) ~= "table" then return false end
    local Skin = LibStub and LibStub("LibKa0s-Skin-1.0", true)
    if Skin and type(Skin.FollowOnce) == "function" then
        return ranFullSkin(Skin.FollowOnce(p, FULL_SKIN_PATHS))
    end
    if type(p.skin) == "table" and p.skin.fullSkinReset == true then return false end
    for _, path in ipairs(FULL_SKIN_PATHS) do
        local parent, leaf = walkPath(p, path)
        if parent then parent[leaf] = leaf:match("FromSkin$") and true or FROM_SKIN end
    end
    if type(p.skin) ~= "table" then p.skin = {} end
    p.skin.fullSkinReset = true
    return ranFullSkin(true)
end

-- v10 (R3-FRIZ): LibKa0s v1.85.0 deleted Ka0s Friz Quadrata TT (R3-L7) and WoW Default draws Ka0s
-- Ubuntu in its place (R3-L6). Every stored string naming the deleted face, at any depth (a HUD text's
-- font, the skin's Font override), moves to its successor. Blizzard's own "Friz Quadrata TT" is
-- another key and stays.
Database.RETIRED_FONTS = { ["Ka0s Friz Quadrata TT"] = "Ka0s Ubuntu" }

--- Moves every string naming a retired face, at any depth of `t`, to its successor. Answers how many moved.
function Database.RetireFontsIn(t)
    local n = 0
    for k, v in pairs(t) do
        if type(v) == "table" then
            n = n + Database.RetireFontsIn(v)
        elseif Database.RETIRED_FONTS[v] then
            t[k], n = Database.RETIRED_FONTS[v], n + 1
        end
    end
    return n
end

--- Every stored profile (AceDB's raw sv.profiles, the inactive ones too), else the active one.
function NS.Database:RetireFonts(db)
    local store = type(db.sv) == "table" and type(db.sv.profiles) == "table" and db.sv.profiles
    local n = 0
    for _, p in pairs(store or { db.profile }) do
        if type(p) == "table" then n = n + Database.RetireFontsIn(p) end
    end
    note("font", n)
    if n > 0 then migrateDebug("moved %d Ka0s Friz Quadrata TT pick(s) to Ka0s Ubuntu", n) end
    return n
end

local migrations = {
    -- [from-version] = function(db) ... end: a pure step from `from` to
    -- `from + 1`. It writes NO stamp: MigrateProfile advances
    -- db.global.schemaVersion past it only when it returns without raising.
    [1] = function(db) NS.Database:FoldLegacyUnits(db) end,
    [2] = function(db) NS.Database:MigrateSpecKeys(db) end,
    [3] = function(db) NS.Database:MigrateColorShape(db) end,
    [4] = function(db) NS.Database:MigrateFontFlags(db) end,
    [5] = function(db) NS.Database:MigrateHudSkin(db) end,
    [6] = function(db) NS.Database:MigrateFlagsFromSkin(db) end,
    [7] = function(db) NS.Database:MigrateSkinFontPicks(db) end,
    [8] = function(db) NS.Database:MigrateFullSkin(db) end,
    [9] = function(db) NS.Database:RetireFonts(db) end,
}

-- A step that raised: one chat line the player sees, plus the gated trace.
local function reportMigrationFailure(from, err)
    local msg = string.format("settings migration v%d -> v%d failed: %s",
        from, from + 1, tostring(err))
    if NS.Util and NS.Util.print then NS.Util.print(msg) end
    if login then login.failed = ("v%d -> v%d failed: %s"):format(from, from + 1, tostring(err)) end
    migrateDebug("%s", msg)
end

--- Migrate the account forward to NS.SCHEMA_VERSION. The schema version is
--- addon-wide (db.global.schemaVersion), so this runs once per account and
--- is idempotent once at the current version. Called on Init and on every
--- profile swap.
---
--- The runner owns the stamp (savedvariables-§1): a stored 0 (a fresh
--- install, or a stamp AceDB stripped) starts at v1, because every step is
--- idempotent against a default profile; each step runs under pcall, and the
--- stamp advances only past one that returned. A step that raises prints one
--- line, leaves the stamp at the last completed step, and stops the walk, so
--- the next load retries it.
---
--- One-shot legacy adoption: installs that pre-date this change stamped the
--- version per-profile (profile.dbVersion). The first time global.schemaVersion
--- is unset we adopt the active profile's dbVersion (defaulting to v1) so live
--- profiles aren't re-migrated from scratch, then drop the orphaned per-profile
--- field so it doesn't linger in SavedVariables.
function Database:MigrateProfile()
    if not (self.db and self.db.global) then return end
    local g = self.db.global
    local profile = self.db.profile

    -- Legacy accounts (pre-KCD-20) stamped the version PER-PROFILE. We CANNOT
    -- detect them by `g.schemaVersion == nil`: AceDB's defaults merge backfills
    -- db.global.schemaVersion to its declared default the moment db.global is
    -- first accessed (copyDefaults rawsets the scalar default). That default
    -- is 0 now, so a backfill can no longer mask an account as current, but the
    -- old per-profile field is still the only record of how far a legacy
    -- profile got. A fresh install has no dbVersion, reads 0, and walks every
    -- step (each idempotent against a default profile) to NS.SCHEMA_VERSION.
    if profile and profile.dbVersion ~= nil then
        g.schemaVersion = profile.dbVersion   -- adopt the legacy version...
        profile.dbVersion = nil               -- ...and drop the orphaned field.
    end
    local found = g.schemaVersion or 0
    local v = found
    if v < 1 then v = 1 end

    while v < SCHEMA_VERSION do
        local step = migrations[v]
        if not step then
            -- No registered migrator for this jump — bump to avoid an
            -- infinite loop and stop. A real schema change would have
            -- registered the step before bumping NS.SCHEMA_VERSION.
            g.schemaVersion = SCHEMA_VERSION
            break
        end
        local ok, err = pcall(step, self.db)
        if not ok then
            reportMigrationFailure(v, err)
            break
        end
        g.schemaVersion = v + 1
        migrateDebug("v%d -> v%d", v, v + 1)
        v = v + 1
    end
    if login and g.schemaVersion ~= found then login.from, login.to = found, g.schemaVersion end
end
