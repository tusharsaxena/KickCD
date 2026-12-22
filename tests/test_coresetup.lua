-- tests/test_coresetup.lua
-- LibKa0s-Core-1.0 wiring: the vendored library actually loads in the harness,
-- core/CoreSetup.lua builds the prefixed printer from it, and the secret-safe
-- stringifier is published under the names the rest of the addon calls.
--
-- The first case is the one that keeps the rest honest. testing-§9: a library
-- file omitted from the runner's load list makes the dependent module refuse to
-- register, the host's setup file falls back to its stub, and the suite happily
-- measures THE STUB — green, and testing nothing. So pin the registry first.

local T = _G.KICKCD_TEST
local test, assertEqual, assertTrue, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertNil
local NS, mocks = T.NS, T.mocks

-- Every major LibKa0s.xml ships, in that file's own order. Kept as data so the
-- next case can compare it against the XML rather than trusting this list.
local MAJORS = {
    "LibKa0s-Core-1.0",
    "LibKa0s-Media-1.0",
    "LibKa0s-DebugLog-1.0",
    "LibKa0s-Slash-1.0",
    "LibKa0s-Options-1.0",
    "LibKa0s-Perf-1.0",
}

-- ── the library is really loaded ────────────────────────────────────────────

test("the harness loads the vendored LibKa0s majors, so the suite is not measuring a stub", function()
    for _, major in ipairs(MAJORS) do
        assertTrue(mocks.LibStub(major, true) ~= nil,
            major .. " is not registered — the runner's library load list is wrong, and every "
            .. "assertion below would be measuring the degradation stub")
    end
end)

-- ── the three lists testing-§9 makes assertable ─────────────────────────────
--
-- The library load list is no longer typed in the runner and then compared
-- against libs/LibKa0s/LibKa0s.xml — it is DERIVED from that XML by
-- Loader.xmlFiles, so a file-for-file comparison against the same XML would now
-- only be asserting that the parser is deterministic. What is still worth
-- pinning is what the derivation cannot guarantee on its own: that the derived
-- list is the one the runner actually FED the loader, that every path in it
-- resolves, and that the addon's own TOC-derived list does not leak a `libs/`
-- entry back in (which would load a library file twice, and out of XML order).

test("the runner FEEDS the derived library list, and it is not empty", function()
    -- An empty list loads nothing and reads exactly like a clean run: every
    -- major would be unregistered, every setup file would fall back to its stub,
    -- and the suite would happily measure the stub. The first case above is what
    -- catches that; this is what names it.
    -- red under: handing loadInstance a hand-typed list instead of LIB_FILES
    assertTrue(#T.libFiles > 0, "the runner fed the loader an EMPTY library list")
    assertEqual(#T.libFiles, #T.Loader.xmlFiles(T.root .. "/libs/LibKa0s/LibKa0s.xml"),
        "the fed list is not the list Loader.xmlFiles derives from LibKa0s.xml")
    for i, path in ipairs(T.libFiles) do
        assertTrue(path:find("libs/LibKa0s/", 1, true) ~= nil,
            "entry " .. i .. " is not a libs/LibKa0s path: " .. tostring(path))
    end
end)

test("every file the runner loads for LibKa0s exists on disk", function()
    -- Loader.xmlFiles is line-based over the XML, so a `<Script file="...">`
    -- naming a file nobody shipped derives cleanly. The loader raises on it
    -- first, before this case is reached — so this is the belt to that braces:
    -- it is what answers WHICH path is missing when the list is consulted
    -- without being loaded (a degraded arm, or a future perf runner).
    for _, path in ipairs(T.libFiles) do
        local fh = io.open(path, "r")
        assertTrue(fh ~= nil, "missing library file: " .. path)
        if fh then fh:close() end
    end
end)

test("the TOC-derived addon list leaks no libs/ entry", function()
    -- Loader.tocFiles skips `libs\` lines on purpose: the vendored library is
    -- pulled in through an XML the TOC scan cannot see inside, and the runner
    -- loads it FIRST, from LIB_FILES. A `libs/` path surviving into this list
    -- would load a library file a second time, after the addon's own sources,
    -- in TOC order rather than XML order.
    -- red under: deleting the `libs\\...\\*.lua` lines from KickCD.toc, which
    -- is what would make this guard assert nothing at all.
    assertTrue(#T.tocFiles > 0, "the TOC-derived addon list is empty")

    -- The guard is only meaningful while the TOC actually declares a `.lua`
    -- under `libs\\` for it to skip. It declares three today (LibStub,
    -- CallbackHandler and the five Ace majors); assert at least one, so a TOC
    -- that stopped shipping them turns this case red rather than vacuous.
    local toc = assert(io.open(T.root .. "/KickCD.toc", "r"))
    local tocSrc = toc:read("*a")
    toc:close()
    assertTrue(tocSrc:lower():match("[\r\n]%s*libs[\\/][^\r\n]*%.lua") ~= nil,
        "the TOC declares no libs/*.lua line, so the skip guard asserts nothing")
    for _, rel in ipairs(T.tocFiles) do
        assertNil(rel:lower():match("^libs/"), "libs/ path leaked into the addon list: " .. rel)
    end
end)

test("the TOC loads AceGUI-3.0 before AceConfig-3.0", function()
    -- AceConfigDialog-3.0 runs `local gui = LibStub("AceGUI-3.0")` at file load, without the silent
    -- flag, so it raises unless AceGUI is already registered. Listed first, AceConfig only loaded
    -- when some earlier addon in the client had happened to load AceGUI already.
    -- red under: KickCD.toc listing libs\AceConfig-3.0\AceConfig-3.0.xml above
    -- libs\AceGUI-3.0\AceGUI-3.0.xml.
    local toc = assert(io.open(T.root .. "/KickCD.toc", "r"))
    local src = toc:read("*a")
    toc:close()
    local gui = src:find("libs\\AceGUI-3.0\\AceGUI-3.0.xml", 1, true)
    local cfg = src:find("libs\\AceConfig-3.0\\AceConfig-3.0.xml", 1, true)
    assertTrue(gui ~= nil and cfg ~= nil, "the TOC names both AceGUI-3.0 and AceConfig-3.0")
    assertTrue(gui < cfg, "AceGUI-3.0 must load before AceConfig-3.0: AceConfigDialog needs it at load")
end)

test("the suite list and tests/test_*.lua on disk agree in both directions", function()
    -- Kit.run asserts this before it loads a single case, so a drifting list
    -- takes the whole run down rather than quietly running fewer cases. Called
    -- again here so the gate has a NAME in docs/test-cases.md — "the runner
    -- refused to start" is a bad place for a reader to first learn it exists.
    -- red under: adding tests/test_undeclared.lua, or declaring a suite with no
    -- file on disk
    T.assertSuiteInventory(T.root .. "/tests/", T.suites)
end)

-- ── the secret-safe seam ────────────────────────────────────────────────────

test("NS.SafeToString renders ordinary values through tostring", function()
    assertEqual(NS.SafeToString("hello"), "hello")
    assertEqual(NS.SafeToString(42), "42")
end)

test("NS.SafeToString answers nil and booleans up front, never masking them", function()
    -- table.concat rejects a boolean element too, but a boolean is never
    -- secret, so masking one would be a lie.
    assertEqual(NS.SafeToString(nil), "nil")
    assertEqual(NS.SafeToString(true), "true")
    assertEqual(NS.SafeToString(false), "false")
end)

test("NS.SafeToString renders an unconcatable value as the shared <secret> sentinel", function()
    -- The sentinel is the LIBRARY's, exported so the addon's tests, its docs and
    -- the implementation cannot drift. modules/DebugLog.lua and
    -- modules/Cooldowns.lua each emitted a bare "secret" before this landed.
    assertEqual(NS.SafeToString({}), "<secret>")
end)

test("NS.SECRET is the library's sentinel, the one NS.SafeToString renders", function()
    -- red under: deleting `NS.SECRET = lib.SECRET` from core/CoreSetup.lua's live
    -- path (KickCD#36). core/Compat.lua's safeRender reads it, so the
    -- `/kcd debug interrupt` dump and every SafeToString line spell one sentinel.
    local Core = mocks.LibStub("LibKa0s-Core-1.0")
    assertEqual(NS.SECRET, Core.SECRET)
    assertEqual(NS.SafeToString({}), NS.SECRET)
end)

test("NS.IsConcatSafe probes table.concat, not the .. operator", function()
    assertTrue(NS.IsConcatSafe("x"))
    assertTrue(NS.IsConcatSafe(1))
    -- A table survives `..`-free tostring but raises inside table.concat, which
    -- is the operation every emitted line actually ends in.
    assertEqual(NS.IsConcatSafe({}), false)
end)

-- ── the printer ─────────────────────────────────────────────────────────────

local function capture(fn)
    local lines = {}
    local prev = mocks.DEFAULT_CHAT_FRAME
    mocks.DEFAULT_CHAT_FRAME = { AddMessage = function(_, m) lines[#lines + 1] = m end }
    fn()
    mocks.DEFAULT_CHAT_FRAME = prev
    return lines
end

test("NS.Util.print renders prefix, one space, then the body — byte for byte", function()
    local lines = capture(function() NS.Util.print("hello") end)
    assertEqual(#lines, 1)
    assertEqual(lines[1], NS.PREFIX .. " hello")
end)

test("NS.Util.print space-joins its arguments, mirroring print()", function()
    local lines = capture(function() NS.Util.print("a", "b", "c") end)
    assertEqual(lines[1], NS.PREFIX .. " a b c")
end)

test("NS.Util.print is secret-safe: an unconcatable argument cannot raise", function()
    -- The whole reason the printer moved. core/Util.lua's version ran tostring
    -- then table.concat with no guard at all, so a combat-protected value taken
    -- from a Unit* API raised on its way to the chat frame — and on a repeating
    -- ticker that killed the ticker until /reload.
    local lines = capture(function() NS.Util.print("charges", {}) end)
    assertEqual(lines[1], NS.PREFIX .. " charges <secret>")
end)

test("NS.Util.print resolves the prefix at call time, not at load time", function()
    -- Passed to the library as the FUNCTION form. core/Util.lua froze it into a
    -- file-scope local, so a prefix defined in a later-loading file would have
    -- been captured as nil forever.
    local prev = NS.PREFIX
    NS.PREFIX = "|cff00ffff[XX]|r"
    local lines = capture(function() NS.Util.print("body") end)
    NS.PREFIX = prev
    assertEqual(lines[1], "|cff00ffff[XX]|r body")
end)

test("NS.Util.print is the library printer, not a host reimplementation", function()
    -- Guards against the setup file quietly growing its own copy of the join.
    -- The library's Print is a plain function, never a method: call sites do a
    -- bare NS.Util.print(...) with no self.
    assertEqual(type(NS.Util.print), "function")
    local ok = pcall(NS.Util.print, "no self needed")
    assertTrue(ok, "the printer must be dot-callable")
end)

test("core/Util.lua no longer defines a printer of its own", function()
    -- red under: restoring `function Util.print` to core/Util.lua
    local f = assert(io.open(T.root .. "/core/Util.lua", "r"))
    local src = f:read("*a")
    f:close()
    assertNil(src:match("function Util%.print"),
        "core/Util.lua must not redefine the printer — CoreSetup owns that seam now")
end)

-- ── one sentinel, addon-wide ────────────────────────────────────────────────

test("no addon file emits a bare \"secret\" sentinel of its own", function()
    -- red under: restoring `return "secret"` in modules/Cooldowns.lua's safeStr
    --
    -- Three hand-written secret guards existed here before LibKa0s. They agreed
    -- on the MECHANISM (issecretvalue) and disagreed on the OUTPUT: core/Compat
    -- rendered "<secret>", while modules/DebugLog.lua and modules/Cooldowns.lua
    -- each rendered a bare "secret". A pasted log therefore spelled the same
    -- condition two ways depending on which module wrote the line. The sentinel
    -- is the library's now, exported as lib.SECRET precisely so it cannot drift.
    local dirs = { "core", "modules", "settings" }
    local offenders = {}
    for _, dir in ipairs(dirs) do
        local pipe = io.popen("ls " .. T.root .. "/" .. dir .. "/*.lua 2>/dev/null")
        for path in pipe:lines() do
            local fh = io.open(path, "r")
            local n = 0
            for line in fh:lines() do
                n = n + 1
                -- `return "secret"` — the exact shape all three guards used.
                if line:match('return%s+"secret"') then
                    offenders[#offenders + 1] = path .. ":" .. n
                end
            end
            fh:close()
        end
        pipe:close()
    end
    assertEqual(#offenders, 0,
        "bare \"secret\" sentinel at: " .. table.concat(offenders, ", ")
        .. " — use NS.SafeToString so every line spells it <secret>")
end)

test("the <secret> literal is spelled only in core/CoreSetup.lua's library-absent arm", function()
    -- red under: restoring `return "<secret>"` in core/Compat.lua's safeRender.
    --
    -- events-frames-taint-§8 allows exactly one host copy of the sentinel: the
    -- degradation stub's, for an install with no library to read it from. Every
    -- other reader goes through NS.SECRET (LibKa0s-Core-1.0 lib.SECRET live), so
    -- a library retune cannot leave a second spelling behind (KickCD#36, D3.11).
    local offenders, inArm, stubHits = {}, false, 0
    for _, dir in ipairs({ "core", "modules", "settings" }) do
        local pipe = io.popen("ls " .. T.root .. "/" .. dir .. "/*.lua 2>/dev/null")
        for path in pipe:lines() do
            local isSetup = path:sub(-#"core/CoreSetup.lua") == "core/CoreSetup.lua"
            local fh = io.open(path, "r")
            local n = 0
            for line in fh:lines() do
                n = n + 1
                if isSetup and line:match("^if not lib then") then inArm = true end
                if isSetup and line:match("^NS%.IsConcatSafe%s*=%s*lib%.") then inArm = false end
                local code = line:gsub("%-%-.*$", "")
                if code:find('"<secret>"', 1, true) then
                    if isSetup and inArm then
                        stubHits = stubHits + 1
                    else
                        offenders[#offenders + 1] = path:gsub("^.*/(%w+/[%w_]+%.lua)$", "%1") .. ":" .. n
                    end
                end
            end
            fh:close()
        end
        pipe:close()
    end
    assertEqual(#offenders, 0, "\"<secret>\" spelled outside the library-absent arm at: "
        .. table.concat(offenders, ", ") .. " — read NS.SECRET")
    assertEqual(stubHits, 1, "the library-absent arm spells the sentinel exactly once")
end)

-- ── the degraded path ───────────────────────────────────────────────────────

test("with LibKa0s absent the addon still loads and still prints tagged lines", function()
    -- debug-logging-§7 / testing-§8: verified by actually loading the addon
    -- without the library, not by hand-stubbing the member under test.
    local inst = T.load(true, false, nil, { libFiles = {} })
    assertNil(inst.mocks.LibStub("LibKa0s-Core-1.0", true),
        "the degraded load must not have the major registered")

    local lines = {}
    local prev = inst.mocks.DEFAULT_CHAT_FRAME
    inst.mocks.DEFAULT_CHAT_FRAME = { AddMessage = function(_, m) lines[#lines + 1] = m end }
    inst.NS.Util.print("still here")
    inst.mocks.DEFAULT_CHAT_FRAME = prev

    -- The honest "it is not installed" line is said ONCE, on the first line the
    -- addon prints, rather than stapled to every one of them.
    assertEqual(#lines, 2)
    assertTrue(lines[1]:find("LibKa0s", 1, true) ~= nil,
        "the first printed line must name the missing library, got: " .. tostring(lines[1]))
    assertEqual(lines[2], inst.NS.PREFIX .. " still here")
end)

test("the degraded printer is still secret-safe and still says <secret>", function()
    -- The stub MUST NOT re-implement the library's rendering, but the guard is
    -- not rendering — it is the difference between a chat line and a Lua error
    -- on a repeating ticker.
    local inst = T.load(true, false, nil, { libFiles = {} })
    assertEqual(inst.NS.SafeToString({}), "<secret>")
end)

test("with LibKa0s absent NS.SECRET is still published, as the stub literal", function()
    -- test_surface_parity.lua already demands the NAME on both paths; this pins
    -- the VALUE, which core/Compat.lua's safeRender returns for a secret.
    local inst = T.load(true, false, nil, { libFiles = {} })
    assertEqual(inst.NS.SECRET, "<secret>")
    assertEqual(inst.NS.SafeToString({}), inst.NS.SECRET)
end)

-- ── the L trap ──────────────────────────────────────────────────────────────
--
-- Stated plainly, because the honest answer here is "there is nothing to
-- assert yet": LibKa0s-Core-1.0 declares NO lib.STRINGS table and reads NO
-- descriptor `L`. Its entire rendered output is the host's own — the prefix
-- core/CoreSetup.lua passes and whatever the caller hands Util.print. There is
-- no library string for a locale table to shadow, so a case asserting one
-- "resolves to prose" would be asserting something about KickCD's own literals
-- dressed up as an adoption guard, and it could never fail.
--
-- What CAN fail is the assumption itself. The case below is a tripwire on the
-- library, not on this addon: the day Core grows a user-visible string, it goes
-- red and whoever bumps the minor writes the fall-through assertion that
-- test_slash.lua, test_debuglogsetup.lua and test_perfsetup.lua already carry
-- for their majors.

test("LibKa0s-Core-1.0 still has no user-visible strings to trap", function()
    -- red under: adding a `lib.STRINGS = { ... }` table or a `d.L` read to
    -- libs/LibKa0s/Core.lua
    local lib = mocks.LibStub("LibKa0s-Core-1.0", true)
    assertTrue(lib ~= nil, "the vendored Core major must be registered")
    assertNil(lib.STRINGS,
        "Core now ships STRINGS — this major needs an L-trap assertion of its own")

    local fh = assert(io.open(T.root .. "/libs/LibKa0s/Core.lua", "r"))
    local src = fh:read("*a")
    fh:close()
    assertNil(src:match("STRINGS"), "Core.lua now names STRINGS")
    assertNil(src:match("d%.L[^%w_]"), "Core.lua now reads a descriptor L")
end)

test("the Core descriptor passes no locale table, and the printer renders no key", function()
    -- The rendered half, such as it is: what actually comes out of the seam.
    -- The prefix is the ONLY library-rendered fragment in this major, and it is
    -- ours — so pin that it is prose and that nothing key-shaped leaks in.
    -- red under: `NS.PREFIX = "ADDON_PREFIX"` in core/Constants.lua
    local fh = assert(io.open(T.root .. "/core/CoreSetup.lua", "r"))
    local src = fh:read("*a")
    fh:close()
    assertNil(src:match("\n%s*L%s*="),
        "the Core descriptor grew an L; Core has no STRINGS for it to override")

    local lines = {}
    local frame = mocks.DEFAULT_CHAT_FRAME
    local orig = frame.AddMessage
    frame.AddMessage = function(_, m) lines[#lines + 1] = m end
    NS.Util.print("hello")
    frame.AddMessage = orig

    assertEqual(#lines, 1, "the printer must have emitted exactly one line")
    local text = lines[1]:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
    for word in text:gmatch("%a[%a%d_]*") do
        assertNil(word:match("^[A-Z][A-Z0-9]*_[A-Z0-9_]*$"),
            "the printed line carries a raw key '" .. word .. "': " .. lines[1])
    end
end)

-- ── the shared cause clause (adoption 2026-08-01, item 8) ─────────────────────
--
-- The user's decision, taken over KickCD's own five separately-worded
-- sentences: a player with a broken install must read the SAME sentence about
-- WHY, whichever Ka0s addon they have. AbsorbTracker established the shape in
-- its PLAN-04 — one NS.LIBKA0S_MISSING in core/CoreSetup.lua, and each seam
-- appends its own "so <what> is unavailable" — and ConsumableMaster follows it.
--
-- The STUBS did not converge and must not: settings/OptionsSetup.lua's is
-- load-completing rather than member-answering for measured reasons of its own.
-- Only the cause sentence moved.
--
-- These cases pin the RENDERED BYTES rather than the presence of the word
-- "LibKa0s", because the exact wording IS the convergence — a paraphrase that
-- still names the library is precisely the failure this exists to catch. And
-- they reach the seams through a real load with the library ABSENT
-- (testing-§8), never by hand-stubbing the member under test.

local CAUSE = "The LibKa0s library is missing from this installation of KickCD "
    .. "(expected in libs/LibKa0s)"

test("the shared cause clause is published on the healthy path too", function()
    -- Set OUTSIDE core/CoreSetup.lua's `if not lib` branch on purpose. A
    -- half-vendored libs/LibKa0s can carry Core.lua and be missing DebugLog.lua,
    -- and then the seam that degrades reads a clause only the seam that LOADED
    -- was in a position to publish.
    -- red under: moving the NS.LIBKA0S_MISSING assignment inside the branch
    assertEqual(NS.LIBKA0S_MISSING, CAUSE,
        "the shared clause must be published whether or not the library loaded")
end)

test("with LibKa0s absent every seam names the missing library", function()
    -- Loaded with the library genuinely gone, then driven through each seam's
    -- own user-facing route. Every expected string below is spelled out in
    -- full, so a wording change has to be a decision.
    -- red under: any seam re-wording its half of the sentence
    local inst = T.load(true, false, nil, { libFiles = {} })
    assertNil(inst.mocks.LibStub("LibKa0s-Core-1.0", true),
        "sanity: the degraded load must not have the majors")
    assertEqual(inst.NS.LIBKA0S_MISSING, CAUSE,
        "sanity: the degraded load must publish the same clause")

    local P = inst.NS.PREFIX
    local lines = {}
    local frame = inst.mocks.DEFAULT_CHAT_FRAME
    frame.AddMessage = function(_, m) lines[#lines + 1] = m end
    local function drive(fn)
        for i = #lines, 1, -1 do lines[i] = nil end
        fn()
        return lines
    end

    -- 1. Core — said ONCE, ahead of the first line the addon ever prints, so it
    --    has to be driven first or another seam's print consumes it.
    local core = drive(function() inst.NS.Util.print("ping") end)
    assertEqual(core[1], P .. " " .. CAUSE .. "; running on reduced built-in fallbacks.",
        "core/CoreSetup.lua's announce line")
    assertEqual(core[2], P .. " ping", "and the line the caller actually asked for")

    -- 2. DebugLog — `/kcd debug window`, end to end through the verb table.
    local dbg = drive(function() inst.NS:OnSlashCommand("debug window") end)
    assertEqual(dbg[1], P .. " " .. CAUSE .. ", so the debug console window is unavailable.",
        "core/DebugLogSetup.lua's stub line")

    -- 3. Perf — OnCommand returns lines for the HOST to print (slash-commands-§2:
    --    `perf` is registered by the addon, never by the library), so pin both
    --    the returned string and what `/kcd perf` renders from it.
    local perfLines = inst.NS.Perf.OnCommand("")
    assertEqual(perfLines[1], CAUSE .. ", so performance measurement is unavailable.",
        "core/PerfSetup.lua's returned line, unprefixed")
    local perf = drive(function() inst.NS:OnSlashCommand("perf") end)
    assertEqual(perf[1], P .. " " .. CAUSE .. ", so performance measurement is unavailable.",
        "and the same line once the host has tagged it")

    -- 4. Options — NOT reachable via `/kcd config`, which goes to Blizzard's
    --    Settings layer. This IS the seam's entry point.
    local opts = drive(function() inst.NS.OpenOptionsPanel() end)
    assertEqual(opts[1], P .. " " .. CAUSE .. ", so the settings panel is unavailable.",
        "settings/OptionsSetup.lua's stub line")

    -- 5. Slash — NOT one of the four any more. slash-commands-§1 (WS-02) gives
    --    the degraded schema verbs the collection's own library-absent line,
    --    one sentence and one placeholder, through the locale; so the verb
    --    still leads, but the cause is the standard's words, not this clause.
    local slash = drive(function() inst.NS:OnSlashCommand("list") end)
    assertEqual(slash[1], P .. " /kcd list is unavailable: the LibKa0s library did not load.",
        "settings/Slash.lua's stub line")
end)

test("no seam re-spells the cause in its own words", function()
    -- The clause is only shared while there is exactly ONE copy of it. A future
    -- seam that pastes the sentence rather than concatenating the constant
    -- reads identically today and drifts on the next edit — which is the whole
    -- failure mode adoption 2026-08-01, item 8, was raised about.
    -- red under: pasting "The LibKa0s library is missing from ..." into any seam
    -- Every file that READS the clause. settings/Slash.lua is not one: its stub
    -- prints slash-commands-§1's own library-absent line (case 5 above).
    local SEAMS = {
        "core/CoreSetup.lua", "core/DebugLogSetup.lua", "core/PerfSetup.lua",
        "core/LauncherSetup.lua", "settings/SchemaSetup.lua",
        "settings/OptionsSetup.lua",
    }
    local offenders, users = {}, 0
    for _, path in ipairs(SEAMS) do
        local fh = assert(io.open(T.root .. "/" .. path, "r"))
        local src = fh:read("*a")
        fh:close()
        for line in src:gmatch("[^\r\n]+") do
            -- Comments are prose about the clause and are not what renders.
            if not line:match("^%s*%-%-") then
                if line:find("library is missing from", 1, true) and
                    not line:find("NS.LIBKA0S_MISSING = ", 1, true) then
                    offenders[#offenders + 1] = path .. ": " .. line:match("^%s*(.-)%s*$")
                end
                if line:find("NS.LIBKA0S_MISSING", 1, true) and
                    not line:find("NS.LIBKA0S_MISSING = ", 1, true) then
                    users = users + 1
                end
            end
        end
    end
    assertEqual(#offenders, 0,
        "a seam spells the cause itself instead of appending to NS.LIBKA0S_MISSING: "
        .. table.concat(offenders, " | "))
    assertEqual(users, 6, "all six seams must READ the shared clause")
end)

test("CoreSetup: the close button is the library's, told which addon folder is asking", function()
    -- The one Core seam that is WRAPPED rather than handed over. LibKa0s draws this
    -- collection's own close mark when it can build a texture path, and it cannot work
    -- that out for itself: it is vendored, so there is no one path to it and a copy
    -- cannot know which folder it was copied into. The wrapper supplies the answer
    -- once, for every close control this addon builds.
    --
    -- THE ARGUMENT IS WHAT IS TESTED, not the appearance. A two-argument passthrough
    -- onto a three-argument library function compiles, runs and passes every other
    -- case here while the panel quietly keeps its multiplication sign
    -- (anti-pattern #64).
    -- red under: NS.MakeCloseButton = lib.MakeCloseButton, or dropping addonName.
    local seen, sawFrame, sawClick
    local lib = mocks.LibStub("LibKa0s-Core-1.0", true)
    local real = lib.MakeCloseButton
    lib.MakeCloseButton = function(parent, onClick, name)
        sawFrame, sawClick, seen = parent, onClick, name
        return nil
    end
    local frame, click = mocks.CreateFrame("Frame"), function() end
    NS.MakeCloseButton(frame, click)
    lib.MakeCloseButton = real

    assertEqual(seen, "KickCD",
        "the library was not told which addon folder to build the texture path from")
    assertTrue(sawFrame == frame, "the wrapper dropped the parent frame")
    assertTrue(sawClick == click, "the wrapper dropped the click handler")
end)

test("CoreSetup: nothing reaches the close-button seam around the wrapper", function()
    -- One wrapper only works if it is the only route. core/PerfSetup.lua used to call
    -- NS.DebugLog.MakeCloseButton directly, which is the same library function reached
    -- without the folder name -- correct against a two-argument vendored copy and
    -- silently wrong the instant a three-argument one arrives.
    -- red under: any addon file calling MakeCloseButton other than through NS.
    local offenders = {}
    for _, rel in ipairs(T.tocFiles) do
        -- core/CoreSetup.lua is the wrapper's own home: it is the one file that is
        -- SUPPOSED to name the library seam, and it is the file this case protects.
        local fh = rel ~= "core/CoreSetup.lua" and io.open(T.root .. "/" .. rel, "r")
        if fh then
            local src = fh:read("*a"); fh:close()
            for line in src:gmatch("[^\r\n]+") do
                -- The CALL shape, so the degradation stub's own member (an assignment, not a
                -- call) is not mistaken for a second route to the library.
                if not line:match("^%s*%-%-") and line:find("MakeCloseButton(", 1, true)
                    and not line:find("NS.MakeCloseButton", 1, true) then
                    offenders[#offenders + 1] = rel .. ": " .. line:match("^%s*(.-)%s*$")
                end
            end
        end
    end
    assertEqual(table.concat(offenders, " | "), "")
end)

-- ── the icon crop seam (IR-R-KickCD; LibKa0s Core 22.3.1 CoreIcon 1, the owner's R10/R11) ─────────

test("NS.ICON_CROP is the library's crop, 0.08", function()
    -- red under: a host constant of its own (0.07 on the settings rows before IR-R-KickCD)
    local Core = mocks.LibStub("LibKa0s-Core-1.0")
    assertEqual(NS.ICON_CROP, Core.ICON_CROP)
    assertEqual(NS.ICON_CROP, 0.08)
end)

test("NS.IconFloor floors a player's zoom at the crop and lets a tighter one stand", function()
    -- red under: the IconGrid drawing a stored 0.05 (or 0) as it is, with the art's rough edge
    assertEqual(NS.IconFloor(0.05), 0.08, "a looser zoom draws at the crop")
    assertEqual(NS.IconFloor(0), 0.08, "0 = no crop draws at the crop")
    assertEqual(NS.IconFloor(0.10), 0.10, "a tighter zoom stands")
    assertEqual(NS.IconFloor(nil), 0.08, "no setting draws at the crop")
end)

test("NS.CropIcon crops a Texture ICON_CROP a side, or z when given", function()
    local tex = mocks.CreateFrame("Frame"):CreateTexture(nil, "ARTWORK")
    NS.CropIcon(tex)
    local l, _, _, _, r, _, _, b = tex:GetTexCoord()
    assertEqual(l, 0.08); assertEqual(r, 0.92); assertEqual(b, 0.92)
    NS.CropIcon(tex, 0.10)
    l = tex:GetTexCoord()
    assertEqual(l, 0.10)
end)

test("the degraded arm publishes the same icon seam, floored at 0.08", function()
    -- red under: a seam published on the live arm only (a nil call on a half-vendored install)
    local degraded = T.load(true, false, nil, { libFiles = {} })
    local D = degraded.NS
    assertEqual(D.ICON_CROP, 0.08)
    assertEqual(D.IconFloor(0.05), 0.08)
    assertEqual(D.IconFloor(0.10), 0.10)
    local tex = degraded.mocks.CreateFrame("Frame"):CreateTexture(nil, "ARTWORK")
    D.CropIcon(tex)
    local l, _, _, _, r = tex:GetTexCoord()
    assertEqual(l, 0.08); assertEqual(r, 0.92)
    assertEqual(D.IconText(12345, 16), "|T12345:16:16:0:0:100:100:8:92:8:92|t")
end)

test("NS.IconText is the library's inline markup, cropped 8..92 of 100", function()
    assertEqual(NS.IconText(12345, 16), "|T12345:16:16:0:0:100:100:8:92:8:92|t")
    assertEqual(NS.IconText(nil, 16), "")
end)

test("no addon file crops game icon art with a hand-written constant (anti-pattern #140)", function()
    -- red under: SetTexCoord(0.08, ...) typed by hand, a 0.07 table fed to SetImage, |T 5:59 markup
    local offenders = {}
    for _, rel in ipairs(T.tocFiles) do
        local fh = rel ~= "core/CoreSetup.lua" and io.open(T.root .. "/" .. rel, "r")
        if fh then
            local src = fh:read("*a"); fh:close()
            for line in src:gmatch("[^\r\n]+") do
                if not line:match("^%s*%-%-") and (line:find("SetTexCoord%(%s*0%.%d")
                    or line:find(":64:64:5:59", 1, true) or line:find("{%s*0%.0%d+%s*,%s*0%.9%d+")) then
                    offenders[#offenders + 1] = rel .. ": " .. line:match("^%s*(.-)%s*$")
                end
            end
        end
    end
    assertEqual(table.concat(offenders, " | "), "")
end)
