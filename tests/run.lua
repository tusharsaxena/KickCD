-- tests/run.lua — the headless runner (testing-§1).
--
--   lua tests/run.lua            -- from the repo root; exits non-zero on any failure
--   lua tests/run.lua --list     -- emit docs/test-cases.md's body and exit 0
--
-- The registry, the assertion set, the skip status, the suite-inventory gate, the `--list` renderer
-- and the source loader are all the VENDORED KIT's (tests/_kit/, from LibKa0s — never edited here;
-- tests/test_vendor_sync.lua is the byte-identity gate). What stays in this file is what is
-- genuinely KickCD's: the library load list, the instance factory, and the suite list.
--
-- COLLECT-THEN-RUN. This file used to carry its own `test()` which pcall'd the case body AT
-- REGISTRATION TIME and short-circuited it under `--list` (KCD-R-08). Two things were wrong with
-- that. `--list` was a second code path through the same function, so the inventory could disagree
-- with the run it claims to enumerate; and a case body ran while its own suite file was still being
-- dofile'd, which makes "what has already happened when this case runs?" depend on where in the
-- file the case sits. The kit's `test()` only records, and nothing executes until `Kit.run`.

-- Resolve the repo root from this script's path so it runs from anywhere.
local root = (arg and arg[0] and arg[0]:match("^(.*)/tests/run%.lua$")) or "."
package.path = root .. "/tests/?.lua;" .. package.path

local Kit     = dofile(root .. "/tests/_kit/framework.lua")
local Loader  = dofile(root .. "/tests/_kit/loader.lua")
-- loadfile-and-call rather than dofile, so the mock builder is handed `root` and can resolve
-- tests/_kit/mock_base.lua — the base it layers over — without assuming the process's CWD.
local mockmod = assert(loadfile(root .. "/tests/wow_mock.lua"))(root)
-- The WoW Forever world (MKF-KC-02): applied to an instance's mocks when its opts ask for it.
local foreverWorld = assert(loadfile(root .. "/tests/wow_mock_forever.lua"))()

-- Every addon chunk is called as chunk("KickCD", NS), reproducing the client's
-- `local addonName, NS = ...` header. Library chunks ignore the varargs.
Loader.addonName = "KickCD"

-- ---------------------------------------------------------------------------
-- The vendored library load list
-- ---------------------------------------------------------------------------
--
-- The vendored library files, in libs/LibKa0s/LibKa0s.xml's own order — DERIVED FROM THE XML, not
-- typed here (testing-§9).
--
-- The TOC pulls the whole module in through that one `.xml`, which Loader.tocFiles deliberately
-- skips, so every runner in the collection re-typed the same eight-entry list. Eight hand-typed
-- copies of one list is eight chances to drop an entry, and one of them did: a sibling addon's
-- runner named six of the eight and nothing noticed, because a SHORT load list does not raise. It
-- leaves the dependent major unregistered, the host's setup file falls back to its stub, and the
-- suite happily measures the stub — green, and testing nothing.
--
-- Order comes out of the XML and matters: Core registers first because the other four `return`
-- before LibStub:NewLibrary without it, and the two Options attach files must follow their shell.
-- Loader.xmlFiles preserves XML order and raises on a missing XML rather than returning an empty
-- list, which would load nothing at all and read exactly like a clean run.
--
-- Already resolved against `root` — xmlFiles prefixes each entry with the XML's own directory —
-- so, unlike the TOC list below, these are handed to the loader as they come.
local LIB_FILES = Loader.xmlFiles(root .. "/libs/LibKa0s/LibKa0s.xml")

-- The addon's own files, in TOC order. Repo-relative (`core/Compat.lua`), because that is what the
-- TOC says; the loader is the only thing that needs them resolved.
local TOC_FILES = Loader.tocFiles(root .. "/KickCD.toc")

--- Repo-relative paths resolved against the root this script was invoked through.
local function rooted(list)
    local out = {}
    for i, rel in ipairs(list) do out[i] = root .. "/" .. rel end
    return out
end

--- Load every TOC file into NS in order, running each `afterFile` hook on NS right after its
--- file loads and before the next one does. A hook keyed by a path that names no TOC file raises
--- rather than silently never firing. Split out of loadInstance to keep it under CCN 15.
--- @param NS table  the instance's addon namespace
--- @param mocks table  the instance's mock table
--- @param afterFile table|nil  { [tocRelPath] = function(NS) end }
local function loadTocFiles(NS, mocks, afterFile)
    local fired = {}
    for i, path in ipairs(rooted(TOC_FILES)) do
        Loader.load(path, NS, mocks)
        local hook = afterFile and afterFile[TOC_FILES[i]]
        if hook then hook(NS); fired[TOC_FILES[i]] = true end
    end
    for rel in pairs(afterFile or {}) do
        if not fired[rel] then error("opts.afterFile: " .. tostring(rel) .. " is not a TOC file", 0) end
    end
end

-- ---------------------------------------------------------------------------
-- The Retail-shaped world's seed under WoW Forever's constants (MKF-KC-11)
-- ---------------------------------------------------------------------------
--
-- An instance loaded with no `world` is tests/wow_mock.lua's world: a Retail Hunter at Retail spec
-- ids. Under `KA0S_KIT_CLIENT=forever` its project constants say WoW Forever, so the addon takes
-- every Forever branch -- and seeds from defaults/Spells_Forever.lua, keyed by Forever's spec ids,
-- which that world's player never has. So for such an instance, and only on Forever constants, the
-- seed accessors (Database.DefaultSpells, Database.RaceCastStoppers) answer the Retail tables, the
-- seed keyed by the world's own spec ids, and Util.OneSpecPerClass answers false (MKF-KC-13):
-- every Forever code path (the absent-key seed, the Forever
-- resetall, the per-client count) still runs, over data the world can use. A case that loads the
-- WoW Forever world (`{ world = "forever" }`) gets the real Forever seed on both profiles, and
-- tests/test_seed_clients.lua pins it there. The hook is merged into the case's own afterFile.
local function foreverConstants(mocks)
    return mocks.WOW_PROJECT_CAMELOT ~= nil and mocks.WOW_PROJECT_ID == mocks.WOW_PROJECT_CAMELOT
end

local function retailShapedSeed(mocks, opts)
    local afterFile = opts and opts.afterFile
    if (opts and opts.world) or not foreverConstants(mocks) then return afterFile end
    local hooks = {}
    for k, v in pairs(afterFile or {}) do hooks[k] = v end
    local prior = hooks["core/Database.lua"]
    hooks["core/Database.lua"] = function(NS)
        if prior then prior(NS) end
        NS.Database.DefaultSpells = function() return NS.DefaultSpells end
        NS.Database.RaceCastStoppers = function() return NS.RaceCastStoppers end
    end
    -- Its spec ids are Retail's, so it keys lists by spec, not by class (MKF-KC-13).
    local priorUtil = hooks["core/Util.lua"]
    hooks["core/Util.lua"] = function(NS)
        if priorUtil then priorUtil(NS) end
        NS.Util.OneSpecPerClass = function() return false end
    end
    return hooks
end

-- ---------------------------------------------------------------------------
-- Instance factory: a fully-loaded, isolated addon environment
-- ---------------------------------------------------------------------------
--- Load a fresh isolated addon instance under its own mock.
--- @param initDB boolean  call the AceAddon OnInitialize (builds db) when true
--- @param enable boolean  run the OnEnable lifecycle cascade (needs initDB) when true
--- @param mutate function|nil  optional (mocks) -> () hook applied to the freshly
---        built mock table BEFORE any source loads. Needed by suites that have to
---        change the simulated client *before* init-time reads happen — e.g. the
---        frFR locale suite, where BuildSpells() resolves the player's spec during
---        OnInitialize and a post-load mock swap would be too late.
--- @param opts table|nil  { libFiles = { ... } } overrides the vendored library
---        load list. Pass `{}` to load the addon with LibKa0s ABSENT — the
---        degraded scenario debug-logging-§7 and testing-§8 require to be
---        exercised by a real load rather than by hand-stubbing the member
---        under test. `{ allowInitError = true }` lets a raising OnInitialize
---        return instead of failing the load; the raise is then on
---        `inst.initError` for the case to assert.
---        `{ afterFile = { ["locales/enUS.lua"] = function(NS) end } }` runs
---        each hook on the instance's NS right after that TOC file loads and
---        before the next one does -- the seam a case needs to hand later files
---        a non-identity locale string, since enUS's own `L` returns the key. A
---        key that names no TOC file raises rather than silently never firing.
---        `{ world = "forever" }` stamps the kit's forever profile on this instance's mocks
---        whatever KA0S_KIT_CLIENT says and applies tests/wow_mock_forever.lua's world, both
---        BEFORE `mutate`, so a case written against WoW Forever runs the same on both kit
---        profiles.
--- @return table inst  { NS, mocks, initError }
---
--- Isolation is per-instance and comes from the mock, not from the environment: the kit's loader
--- resolves every WoW global through THIS instance's `mocks` table, and every symbol the addon
--- publishes lands on THIS instance's `NS`. There is no `_G.KickCD` rebind to share (see
--- docs/ARCHITECTURE.md) and no source in this addon writes a global, so nothing crosses between
--- instances.
local function loadInstance(initDB, enable, mutate, opts)
    local mocks = mockmod.build()
    if opts and opts.world ~= nil then
        if opts.world ~= "forever" then error("opts.world: unknown world " .. tostring(opts.world), 2) end
        -- makeEnv stamps the running profile once per mock set; stamping forever after it sticks.
        Loader.makeEnv(mocks)
        Loader.MockClient.apply(mocks, "forever")
        foreverWorld.apply(mocks, Kit)
    end
    if mutate then mutate(mocks) end
    -- `_G` must resolve to a table that answers from THIS instance's mocks. Nearly every WoW-API
    -- read in this addon is written `_G.C_SpecializationInfo`, `_G.InCombatLockdown`, `_G.UnitGUID`
    -- — explicit, because architecture-§1 forbids the deprecated bare globals and the `_G.` prefix is what
    -- makes a Compat-bypassing read visible in review. The kit's loader gives each chunk an
    -- environment whose `__index` falls through to the real `_G`, and the real `_G` has none of the
    -- client API in it, so an unbound `_G.X` reads nil and 144 cases measure the absent-API
    -- fallback instead of the API. Publishing one such environment AS `mocks._G` closes it: the
    -- kit's own makeEnv builds it, and `_G.X` then resolves through the same mock table a bare `X`
    -- does. Per instance, so two instances never see each other's client.
    mocks._G = Loader.makeEnv(mocks)
    local NS = {}
    Loader.loadAll((opts and opts.libFiles) or LIB_FILES, NS, mocks)
    loadTocFiles(NS, mocks, retailShapedSeed(mocks, opts))
    -- OnInitialize is pcall'd only so the raise can be KEPT, never dropped (KICKCD-R-11). It used
    -- to be pcall'd and discarded, so a load whose init raised came back looking exactly like one
    -- that built a db: every case on it measured a half-initialized addon, and the shared instance
    -- below could fail to build without the run saying so. Now the raise fails the load, and so
    -- the whole run when it is the shared instance, unless the case opts in with
    -- `opts.allowInitError` and asserts `inst.initError` itself. Level 0: the message already
    -- carries the position OnInitialize raised at.
    local initError
    if initDB and NS.OnInitialize then
        local ok, err = pcall(NS.OnInitialize, NS)
        if not ok then
            initError = tostring(err)
            if not (opts and opts.allowInitError) then
                error("OnInitialize raised: " .. initError, 0)
            end
        end
    end
    -- Enable is NOT pcall-wrapped at all: a lifecycle throw (e.g. the IconGrid.Layout clobber)
    -- surfaces to the calling test() as it happens, with nothing to keep.
    if enable and NS.__enableAll then
        NS:__enableAll()
        if mocks.__flushTimers then mocks.__flushTimers() end
    end
    return { NS = NS, mocks = mocks, initError = initError }
end

-- Shared instance most suites use (DB built once). A raising OnInitialize fails the whole run here.
local shared = loadInstance(true)

-- ---------------------------------------------------------------------------
-- Suites (append new suites here as sprints add coverage)
-- ---------------------------------------------------------------------------
--
-- BASENAMES, no extension — the kit appends it. A declared suite with no file on disk is a hard
-- error, and a `tests/test_*.lua` that is not declared here is one too: Kit.run asserts the list
-- against the directory in both directions before it loads a single case.
local SUITES = {
    "test_util",
    "test_coresetup",
    "test_mediasetup",
    "test_envsetup",
    "test_util_anchor",
    "test_constants",
    "test_spells_forever",
    "test_spell_ranks",
    "test_seed_clients",
    "test_admission_clients",
    "test_spells_page_clients",
    "test_state",
    "test_events",
    "test_event_routes",
    "test_locale",
    "test_units",
    "test_schema",
    "test_schema_store",
    "test_database",
    "test_color_shape",
    "test_bus",
    "test_compat",
    "test_compat_client",
    "test_forever_world",
    "test_compat_api",
    "test_compat_debug",
    "test_compat_units",
    "test_spec_reads",
    "test_interrupt_flag",
    "test_sim_seam",
    "test_sim_world",
    "test_sim_session",
    "test_sim_interference",
    "test_sim_drivers",
    "test_sim_e2e",
    "test_sim_clients",
    "test_probe",
    "test_client_shape",
    "test_sim_marker",
    "test_sim_checkbox",
    "test_sim_start_panel",
    "test_sim_panel_header",
    "test_sim_real_name",
    "test_sample_names",
    "test_debuglog",
    "test_debuglogsetup",
    "test_diagnostics",
    "test_reports",
    "test_icongrid_layout",
    "test_icongrid_layout_pass",
    "test_icongrid_apply",
    "test_icongrid_visibility",
    "test_icongrid_render",
    "test_settings_coverage",
    "test_settings_review",
    "test_layers",
    "test_icongrid_curves",
    "test_icongrid_curve_link",
    "test_icongrid_gcd_classify",
    "test_icongrid_buildlist",
    "test_icongrid_glowgate",
    "test_icongrid_glow_knobs",
    "test_switched_sections",
    "test_icongrid_handle",
    "test_lifecycle",
    "test_unitlabel",
    "test_unitlabel_apply",
    "test_castbar",
    "test_castbar_helpers",
    "test_castbar_frame",
    "test_fade",
    "test_castbar_skin",
    "test_castbar_debug",
    "test_debug_secrets",
    "test_cooldowns",
    "test_cooldowns_gates",
    "test_cooldowns_refresh",
    "test_items",
    "test_settings_log",
    "test_settings_spells",
    "test_settings_spells_editor",
    "test_settings_spells_grid",
    "test_spells_page_perf",
    "test_spell_registry",
    "test_refuse_in_combat",
    "test_settings_widgets",
    "test_options_panel",
    "test_options_panel_degraded",
    "test_skinsetup",
    "test_skin_settings",
    "test_skin_hud",
    "test_skin_fonts",
    -- The colors and shadows on the skin, and the one step that moves stored profiles (FS-KC-FLIP).
    "test_skin_flip",
    -- "Use class color" as it draws: class, then skin, then swatch; the preview stand-in; the
    -- target and focus repaint (FB-KC-01).
    "test_class_color_follow",
    -- The first-run skin picker (KC-04): its spec, when it shows (login, the profile events, never
    -- stood down, held through combat), what marks it seen, the real window. Its own instance.
    "test_skin_picker",
    -- The one-time skin notice on a stood-down addon: no window, no retry armed (KCD-1).
    "test_skin_notice",
    "test_grid",
    "test_savebox",
    "test_settings_layout_guard",
    "test_settings_refreshers",
    "test_flow_traces",
    "test_library_lines",
    "test_version",
    "test_source_style",
    "test_glyphs",
    { name = "test_prose", dir = "tests/_kit/" },
    "test_slash_style",
    "test_slash",
    "test_slash_degraded",
    "test_slash_profile",
    "test_disabled",
    "test_opensettings",
    "test_perfsetup",
    "test_perfsetup_latch",
    "test_launcher",
    "test_launcher_skin_entry",
    "test_list_mode",
    "test_surface_parity",
    "test_doc_structure",
    "test_lintconfig",
    "test_vendor_sync",
    -- The kit has shipped one suite of its own since revision 15: the working-tree
    -- line-ending gate, over every path `git ls-files` reports. It lives where the rest of the
    -- kit lives rather than being re-typed into nine repositories, so it is declared with its
    -- own `dir`. Kit.assertSuiteInventory fails the run until it is declared, so it cannot
    -- arrive with a re-vendor and then quietly run nothing. Every kit suite is spelled with the
    -- literal `"tests/_kit/"` testing-§9 prescribes; the kit reads it against Kit.run's `dir`, so
    -- the pair still resolves when this runner is invoked by path from another directory.
    { name = "test_eol", dir = "tests/_kit/" },
    -- Kit revision 25's cap gate (layout-§1): the census under `## Documented deviations` in
    -- docs/ARCHITECTURE.md, held against every authored `.lua` the repo tracks.
    { name = "test_layout_cap", dir = "tests/_kit/" },
    -- Kit revision 27's diagnostics contract (debug-logging-§14), run against this addon's
    -- dispatcher through Kit.diagnostics (wired below).
    { name = "test_diagnostics_contract", dir = "tests/_kit/" },
    -- Kit revision 35's sighted-complexity gate (automated-tests-§3): pins the sanitizer and the
    -- parity reader the runner's complexity suite measures through.
    { name = "test_lizard_sighted", dir = "tests/_kit/" },
    -- Kit revision 50's two skin gates (skinning-§1): the typed-value check and the probe-skin
    -- switch test, fed by Kit.skinValues and Kit.skinSwitch below.
    { name = "test_skin_values", dir = "tests/_kit/" },
    { name = "test_skin_switch", dir = "tests/_kit/" },
    { name = "test_client_globals", dir = "tests/_kit/" },
    -- Kit revision 68's TOC comment gate: every path a KickCD.toc comment names must resolve.
    { name = "test_toc_paths", dir = "tests/_kit/" },
    -- Kit revision 78's ForeverDB load gate (performance-§14): no own LoadAddOn("ForeverDB") here.
    -- This addon reads no large data, so it passes by finding no load (DEPENDENCIES.md, Large data).
    { name = "test_foreverdb_loads", dir = "tests/_kit/" },
}

-- ---------------------------------------------------------------------------
-- Where the by-name surface-parity gate looks the LIVE half up
-- ---------------------------------------------------------------------------
--
-- Kit.assertSurfaceParity's by-name form -- assertSurfaceParity(stub, "LibKa0s-Options-1.0"), new
-- at kit 15 and vendored by M4-01 -- resolves that name through whatever the harness registers
-- here. Registered EXPLICITLY, and the explicitness is the point.
--
-- Kit.expose auto-wires the mock's LibStub when nothing is registered yet, which is right for a
-- repo whose degradation stubs mirror LIBRARY TABLES. None of this addon's three do: each mirrors
-- an INSTANCE -- what `lib:New(descriptor)` returned, built from a descriptor only the host has.
-- Left to the auto-wiring, "LibKa0s-Options-1.0" resolves the small library table LibStub answers
-- for that major rather than the decorated instance settings/Panel*.lua and every page file
-- actually call, and tests/test_surface_parity.lua goes red naming members no stub was ever meant
-- to carry.
--
-- Set BEFORE Kit.expose, which is what makes it stick: expose registers a source only when none is
-- registered yet, precisely so a runner like this one keeps its own.
--
-- The SHARED instance rather than a fresh one, because it is the live load this runner already
-- owns and it is built exactly as tests/test_surface_parity.lua's own live arm is
-- (`loadInstance(true)`: every library file, every TOC file, OnInitialize, no enable cascade). The
-- degraded halves still come from a real library-less load inside that file, so neither arm is
-- ever hand-built.
Kit.setSurfaceSource{
    ["LibKa0s-DebugLog-1.0"] = shared.NS.DebugLog,
    ["LibKa0s-Slash-1.0"]    = shared.NS.Slash and shared.NS.Slash.cli,
    ["LibKa0s-Options-1.0"]  = shared.NS.Settings and shared.NS.Settings.Helpers,
    -- A LIBRARY TABLE, unlike the three instance rows above: tests/test_surface_parity.lua holds
    -- settings/SchemaSetup.lua's stub LIBRARY (SplitPath / Read / Write / SameValue / New) to the
    -- major by name. Its INSTANCE is compared with the two-table form against a live instance,
    -- because the major's members-N.json lists lib-level members only.
    ["LibKa0s-Schema-1.0"]   = shared.mocks.LibStub("LibKa0s-Schema-1.0", true),
    -- The one row that IS a library table: LibKa0s-Compat-1.0 is stateless and has no instance,
    -- and core/Compat.lua wires its members onto NS.Compat by name. A table map answers only the
    -- names it carries, so without this row the by-name call raises "the live surface never
    -- loaded" (LibKa0s docs/api/Compat/version-1-docs.md, "How a host wires it").
    ["LibKa0s-Compat-1.0"]   = shared.mocks.LibStub("LibKa0s-Compat-1.0", true),
    -- LibKa0s-Glow-1.0 is stateless too, a library table for the same reason: core/GlowSetup.lua
    -- publishes it whole as NS.GlowLib, and its stub is held to it by name.
    ["LibKa0s-Glow-1.0"]     = shared.mocks.LibStub("LibKa0s-Glow-1.0", true),
}

-- ---------------------------------------------------------------------------
-- Guaranteed-run fixture wrappers over the SHARED instance's session state
-- ---------------------------------------------------------------------------
--
-- Both of these park a value, run a body, and put the value back WHATEVER HAPPENS.
--
-- They exist because the restore used to be the last STATEMENT of the case body,
-- and tests/_kit/framework.lua's runCase does `pcall(t.fn)`: a case that goes red
-- never reaches its own last line. The shared instance was then left carrying the
-- state that the FAILING case configured, and every case after it read a fixture a
-- failure had set up -- so the first genuine red could manufacture more, and a
-- reader triaging the run cannot tell which of them are real.
--
-- What a reader would otherwise get wrong: this is prophylaxis, not the repair of a
-- live symptom, and the measurement rather than the argument is what says so.
--
-- defaults/Profile.lua:414 ships `units.focus.link = true`, so two of the three
-- linked-Focus cases park the DEFAULT and force the DEFAULT: their skipped restore
-- put back exactly what was already there. Only the unlinked case leaves a value
-- that differs -- `false` -- and a probe that leaked `false` on purpose, once at the
-- top of tests/test_schema.lua and once straight after those cases, reddened nothing
-- either time. The viewed unit is looser still: renderedUnitPage writes it in nearly
-- every unit-page case and restores it in none, so a leak there is indistinguishable
-- from the suite running normally.
--
-- So the defect the finding names is real -- a pcall'd body does not reach its own
-- last line, and these cases only cleaned up on the path where cleaning up matters
-- least -- while the cascade it predicts is not real today. It stops being latent
-- the first time a case renders a Focus page without seeding the flag, and that case
-- inherits whatever the last failure left. Guaranteeing the restore costs one
-- wrapper. Making the restore MEAN something -- parking this state around every
-- suite that writes it and never puts it back -- is a larger job and is not this
-- item.
--
-- Published from the runner rather than typed into each suite because two suites
-- park the same two pieces of state, and one guarantee is easier to keep honest
-- than two copies of it.

--- Run `fn` with Focus's `link` flag forced to `linked`, restoring it always.
--- `fn` receives the Focus config table, which may be nil -- the call sites were
--- already nil-safe and stay that way.
local function withFocusLink(linked, fn)
    local cfg = shared.NS.Units and shared.NS.Units.Config("focus")
    local before = cfg and cfg.link
    if cfg then cfg.link = linked end
    local ok, err = pcall(fn, cfg)
    if cfg then cfg.link = before end
    -- Level 0: the message already carries the position the assertion raised at,
    -- and re-stamping it here would point every failure at this line instead.
    if not ok then error(err, 0) end
end

--- Run `fn` with the shared Unit-picker selection put back afterwards, always.
--- The selection is session state on the shared instance (NS.State.viewedUnit) and
--- every unit-page fixture writes it, so a case that parks it must also put it back
--- on the red path.
local function withViewedUnit(fn)
    local H = shared.NS.Settings.Helpers
    local before = H.ViewedUnit()
    local ok, err = pcall(fn)
    H.SetViewedUnit(before)
    if not ok then error(err, 0) end
end

-- ---------------------------------------------------------------------------
-- Ka0s Default by name (MKF-KC-02; the WoW Forever port design 3.2)
-- ---------------------------------------------------------------------------
--
-- A case that measures Ka0s Default's pixels selects that skin by NAME rather than leaning on the
-- client's default, which is the WoW Forever skin under `KA0S_KIT_CLIENT=forever` (skinning-§2).
-- It pins NS.DEFAULT_SKIN straight after core/SkinSetup.lua reads it from the library, so the
-- profile default (defaults/Profile.lua), the pre-store fallback and the migrations all name
-- "ka0s" on both kit profiles. Merged into the case's own `opts`, which it may already carry.

--- `opts` (or a fresh table) with an afterFile hook that pins Ka0s Default as the default skin.
local function ka0sDefault(opts)
    local out = {}
    for k, v in pairs(opts or {}) do out[k] = v end
    local hooks = {}
    for k, v in pairs(out.afterFile or {}) do hooks[k] = v end
    local prior = hooks["core/SkinSetup.lua"]
    hooks["core/SkinSetup.lua"] = function(NS)
        if prior then prior(NS) end
        NS.DEFAULT_SKIN = "ka0s"
    end
    out.afterFile = hooks
    return out
end

-- `RETAIL_ONLY` is the declared-skip reason (the kit's `test(name, fn, reason)`) for a case of a
-- Retail-only feature on the forever profile, where the feature is absent and its own per-client case
-- asserts the absence (clients-§6; LootHistory's and DropWatcher's tests/run.lua precedent). The
-- Blizzard Cooldown Manager gate is the one so far (the WoW Forever port, MKF-KC-12,
-- tests/test_admission_clients.lua). Nil on Retail, which runs the case.
local FOREVER = shared.mocks.WOW_PROJECT_CAMELOT ~= nil
    and shared.mocks.WOW_PROJECT_ID == shared.mocks.WOW_PROJECT_CAMELOT
local RETAIL_ONLY = FOREVER and "Retail-only feature (the WoW Forever port, R8): the Cooldown Manager gate "
    .. "is absent on WoW Forever, which tests/test_admission_clients.lua asserts" or nil

-- Retail's project constants on a mock set, whatever KA0S_KIT_CLIENT says: a case of a Retail-only
-- behavior (the empowered cast's routes, the Retail story of the simulator; MKF-KC-15) calls it from
-- its mutate hook, so it runs, and passes, on both kit profiles.
local function retailClient(mocks)
    Loader.makeEnv(mocks)
    Loader.MockClient.apply(mocks, "retail")
end

_G.KICKCD_TEST = Kit.expose{
    RETAIL_ONLY = RETAIL_ONLY,
    retailClient = retailClient,
    root = root,
    -- shared instance
    NS = shared.NS,
    mocks = shared.mocks,
    -- fresh isolated instance for migration / bus / degradation tests
    load = loadInstance,
    -- The three lists testing-§9 makes assertable: the suite list, the derived library load list
    -- exactly as it was fed to the loader, and the TOC-derived addon list.
    suites = SUITES,
    libFiles = LIB_FILES,
    tocFiles = TOC_FILES,
    Loader = Loader,
    -- Guaranteed-run fixture wrappers; see the block above.
    withFocusLink  = withFocusLink,
    withViewedUnit = withViewedUnit,
    -- Ka0s Default by name; see the block above.
    ka0sDefault = ka0sDefault,
    -- The WoW Forever world (tests/wow_mock_forever.lua) and typed secrets (MKF-KC-02). A case
    -- loads the world with `T.load(init, enable, mutate, { world = "forever" })`; typedSecrets
    -- installs the secrets alone, on a mock set of either client, from a mutate hook.
    foreverWorld = foreverWorld,
    typedSecrets = function(mocks) foreverWorld.typedSecrets(mocks, Kit) end,
    secret = Kit.secret,
    isSecret = Kit.isSecret,
    reveal = Kit.reveal,
    installSecretValue = Kit.installSecretValue,
}

-- ---------------------------------------------------------------------------
-- The diagnostics contract's facts (debug-logging-§14, kit revision 27)
-- ---------------------------------------------------------------------------
--
-- The kit's shared case runs `/kcd <line>` through this addon's own dispatcher on an instance of its
-- own, built on first use with the enable cascade run, so standing it down and up exercises the real
-- latch. Its own instance rather than the shared one because the contract disables and re-enables
-- the addon between cases. Chat is muted while it dispatches: the one chat line per report is
-- tests/test_diagnostics.lua's business, not noise for the run's output. KickCD retires no name for
-- the report, so `retired` is omitted and the kit checks its own `diag` and `dx`.
local diagInst
local function diagNS()
    diagInst = diagInst or loadInstance(true, true)
    return diagInst.NS
end

local function muted(fn)
    local NS = diagNS()
    local real = NS.Util.print
    NS.Util.print = function() end
    local ok, err = pcall(fn, NS)
    NS.Util.print = real
    if not ok then error(err, 0) end
end

Kit.diagnostics = {
    brand       = "Ka0s KickCD",
    dispatch    = function(line) muted(function(NS) NS:OnSlashCommand(line) end) end,
    console     = function() return diagNS().DebugLog end,
    setDebug    = function(on) diagNS().State.debug = on and true or false end,
    setDisabled = function(off) muted(function(NS) NS.SetMasterEnabled(not off) end) end,
}

-- ---------------------------------------------------------------------------
-- The two skin gates' facts (skinning-§1, kit revision 50)
-- ---------------------------------------------------------------------------
--
-- The typed-value check's rows and the switch test's painted surfaces. Their own file because the
-- surfaces are most of a suite in themselves; handed the factory for an enabled instance of their own.
local skinFacts = assert(loadfile(root .. "/tests/skin_facts.lua"))(loadInstance)
Kit.skinValues = skinFacts.values
Kit.skinSwitch = skinFacts.switch

Kit.run{ dir = root .. "/tests/", suites = SUITES }
