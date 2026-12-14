-- tests/test_mediasetup.lua — core/MediaSetup.lua, the LibKa0s-Media-1.0 seam.
--
-- THE CASE THAT EARNS THIS FILE is the catalog cross-check. The art this addon's
-- windows draw is named as plain strings — here, and inside a library that lives
-- in ANOTHER REPO — and resolved against a catalog that repo owns. If the library
-- renames a mark, or a re-vendor drops a file, the answer is nil or a path to
-- nothing, the control quietly stops being the icon it was, and every suite stays
-- green: a texture that does not load draws nothing and raises nothing.
--
-- The font half matters for the same reason from the other direction. SetFont
-- accepts a path to a file that is not there and simply does not draw, so a
-- FONT_MONO that resolved to a dead path would be an empty debug console with no
-- error anywhere.

local T = _G.KICKCD_TEST
local test, assertEqual, assertTrue, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertNil
local NS, mocks = T.NS, T.mocks

local VENDORED = "Interface\\AddOns\\KickCD\\libs\\LibKa0s\\media\\"

-- The marks this addon puts on screen are the names CLAUDE.md's `LibKa0s icons:`
-- line declares (LibKa0s v1.75.0, library-stack-§7's icon subset): the copy ships
-- exactly those, and the kit's vendor_sync gate holds declared == shipped. The
-- line is read with the kit's own parser (VendorSync.iconDeclaration), never a
-- second one here. A hand list stood in this place once, said this addon "never
-- calls NS.Icon itself", and had drifted: settings/Spells_Rows.lua, settings/Spells.lua
-- and the two drag-strip handles do. Two halves now keep the line honest: every
-- literal NS.Icon("<name>") in authored code must be declared, and the names the
-- LIBRARY draws for this addon (close via core/CoreSetup.lua's MakeCloseButton
-- wrapper; copy and clear on the debug console wired by core/DebugLogSetup.lua)
-- must be declared too, because no NS.Icon call of ours names them.
local VendorSync = dofile(T.root .. "/tests/_kit/vendor_sync.lua")
local function declaredIcons()
    local fh = assert(io.open(T.root .. "/CLAUDE.md", "r"))
    local decl, why = VendorSync.iconDeclaration(fh:read("*a"))
    fh:close()
    assertTrue(decl ~= nil and decl.mode == "list",
        "CLAUDE.md carries no usable `LibKa0s icons:` list: " .. tostring(why))
    return decl and decl.names or {}
end

-- ── the seam ────────────────────────────────────────────────────────────────

test("MediaSetup: NS.Icon answers the vendored path, extensionless", function()
    -- Extensionless is not a preference. The client appends the extension itself,
    -- and a path carrying `.tga` is one of the two spellings that draw nothing.
    assertEqual(NS.Icon("close"), VENDORED .. "icons\\close")
end)

test("MediaSetup: an icon the library does not ship answers nil", function()
    -- nil is a value a caller can branch on. A plausible path to a texture that is
    -- not there is a control that is simply absent, forever, silently.
    assertNil(NS.Icon("nosuchicon"))
end)

test("MediaSetup: NS.MediaFont answers the vendored face, and only a face it ships", function()
    assertEqual(NS.MediaFont("JetBrains Mono"),
        VENDORED .. "fonts\\JetBrainsMono-Regular.ttf")
    assertNil(NS.MediaFont("Comic Sans"))
end)

test("MediaSetup: the font this addon names is a face the library actually registers", function()
    -- Two names for one thing, in two repos. Const.FONT_MONO_NAME is the key
    -- LibSharedMedia is asked for; the library's FONTS is what RegisterLSM
    -- registers. A profile naming a key nobody registered renders in Blizzard's
    -- fallback face — the exact outcome shipping a monospace font was meant to
    -- prevent, and it says nothing on the way past.
    local Media = mocks.LibStub("LibKa0s-Media-1.0", true)
    assertTrue(Media ~= nil, "the vendored library did not load")
    assertTrue(Media.FONTS[NS.Const.FONT_MONO_NAME] ~= nil,
        "FONT_MONO_NAME is '" .. tostring(NS.Const.FONT_MONO_NAME)
        .. "', which the library's FONTS does not carry")
    assertEqual(NS.Const.FONT_MONO, NS.MediaFont(NS.Const.FONT_MONO_NAME))
end)

test("MediaSetup: the face is registered with LibSharedMedia at file load", function()
    -- AT LOAD, not at PLAYER_LOGIN: defaults/Profile.lua names fonts at load time
    -- too, and deferring would open a window in which a shipped default named a
    -- face LSM had never heard of.
    local LSM = mocks.LibStub("LibSharedMedia-3.0", true)
    assertTrue(LSM ~= nil, "the mock has no LibSharedMedia")
    assertEqual(LSM:Fetch("font", NS.Const.FONT_MONO_NAME), NS.Const.FONT_MONO)
end)

test("MediaSetup: the LSM fake carries LibSharedMedia's real locale bits", function()
    -- LibKa0s-Media flags the face it registers western + ruRU, out of the
    -- constants LibSharedMedia publishes. A fake that answered those through a
    -- catch-all __index would hand the library a FUNCTION where the real
    -- library has a number, and arithmetic on it raises at file load. The values
    -- are LibSharedMedia-3.0.lua's own; a fake that drifted from them would
    -- register a mask the real client never sees.
    local LSM = mocks.LibStub("LibSharedMedia-3.0", true)
    assertTrue(LSM ~= nil, "the mock has no LibSharedMedia")
    assertEqual(LSM.LOCALE_BIT_koKR, 1)
    assertEqual(LSM.LOCALE_BIT_ruRU, 2)
    assertEqual(LSM.LOCALE_BIT_zhCN, 4)
    assertEqual(LSM.LOCALE_BIT_zhTW, 8)
    assertEqual(LSM.LOCALE_BIT_western, 128)
end)

-- ── the catalog, against what this addon actually puts on screen ─────────────

test("MediaSetup: every declared mark is one the library's catalog carries", function()
    -- red under: any declared name the catalog does not carry — an upstream rename, or
    -- a mark this addon asked for that was never shipped.
    local Media = mocks.LibStub("LibKa0s-Media-1.0", true)
    local known = {}
    for _, name in ipairs(Media.ICONS) do known[name] = true end
    local names = declaredIcons()
    assertTrue(#names > 0, "the `LibKa0s icons:` line declares nothing")
    for _, name in ipairs(names) do
        assertTrue(known[name] == true,
            "this addon draws '" .. name .. "', which LibKa0s-Media does not ship")
        assertTrue(NS.Icon(name) ~= nil, "NS.Icon answered nil for " .. name)
    end
end)

test("MediaSetup: every literal NS.Icon name in authored code is declared", function()
    -- The whole-catalog file loop that stood here went red by design at LibKa0s
    -- v1.75.0: the copy is pruned to the declaration, and tests/test_vendor_sync.lua
    -- (the kit's gate) now holds declared == shipped. What is left for this file is
    -- the other direction: a name this addon asks for that the line forgot draws
    -- blank, and no gate but this one sees it.
    -- red under: adding NS.Icon("star") without declaring it.
    local declared = {}
    for _, name in ipairs(declaredIcons()) do declared[name] = true end
    local used, undeclared = 0, {}
    for _, dir in ipairs({ "core", "modules", "settings" }) do
        local pipe = assert(io.popen("ls " .. T.root .. "/" .. dir .. "/*.lua 2>/dev/null"))
        for path in pipe:lines() do
            local fh = assert(io.open(path, "r"))
            local code = fh:read("*a"):gsub("%-%-[^\r\n]*", "")
            fh:close()
            for name in code:gmatch('NS%.Icon%("([%w:%-_]+)"%)') do
                used = used + 1
                if not declared[name] then
                    undeclared[#undeclared + 1] = path:gsub("^.*/(%w+/[%w_]+%.lua)$", "%1") .. ": " .. name
                end
            end
        end
        pipe:close()
    end
    assertTrue(used > 0, "no literal NS.Icon call was found, so the scan proved nothing")
    assertEqual(table.concat(undeclared, ", "), "")
end)

test("MediaSetup: the library-drawn marks are declared, because the debug console is wired", function()
    -- close (Core.MakeCloseButton given this addon's name: the debug console, the
    -- perf panel, the copy window), copy / clear (the debug console's title bar) and
    -- minimise / expand (the console's fold mark, DebugLogWindow minor 6, LibKa0s
    -- v1.133.0, LK-139) are drawn by LibKa0s, so no NS.Icon call here names them. A pruned icon still
    -- resolves to a path and draws blank; only the declaration keeps them shipped.
    -- red under: dropping close, copy, clear, minimise or expand from the `LibKa0s icons:` line.
    local fh = io.open(T.root .. "/core/DebugLogSetup.lua", "r")
    assertTrue(fh ~= nil, "core/DebugLogSetup.lua is gone; revisit which marks the library draws")
    if fh then fh:close() end
    local declared = {}
    for _, name in ipairs(declaredIcons()) do declared[name] = true end
    for _, name in ipairs({ "close", "copy", "clear", "minimise", "expand" }) do
        assertTrue(declared[name] == true,
            "the library draws '" .. name .. "' for this addon, but CLAUDE.md does not declare it")
    end
end)

test("MediaSetup: the skin picker's eye is declared, because the spec passes a preview", function()
    -- The library draws the eye (Media icon `eye`) once spec.preview is passed (core/SkinSetup.lua,
    -- R6-PV); no NS.Icon call here names it, so only the declaration keeps it shipped.
    -- red under: dropping eye from the `LibKa0s icons:` line while the spec passes a preview.
    assertTrue(type(NS.SkinPickerSpec().preview) == "table", "the spec passes no preview; revisit the eye")
    local declared = {}
    for _, name in ipairs(declaredIcons()) do declared[name] = true end
    assertTrue(declared.eye == true, "the library draws 'eye' for this addon, but CLAUDE.md does not declare it")
end)

-- ── degraded ────────────────────────────────────────────────────────────────

test("MediaSetup: with no library there is no art and no face, and that is not an error", function()
    -- The art and the bytes of the font are INSIDE the payload that is missing, so
    -- a degraded install has neither. Both seams answer nil, which is what sends
    -- core/Constants.lua to the client's own STANDARD_TEXT_FONT and leaves the
    -- library's own controls on their multiplication sign.
    local inst = T.load(false, false, nil, { libFiles = {} })
    assertNil(inst.NS.Icon("close"))
    assertNil(inst.NS.MediaFont("JetBrains Mono"))
    assertTrue(inst.NS.Const.FONT_MONO ~= nil,
        "FONT_MONO must still be a usable face with no library")
    assertNil(inst.NS.Const.FONT_MONO:match("LibKa0s"),
        "the degraded fallback must be a real client font, never a dead vendored path")
end)
