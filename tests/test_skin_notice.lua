-- tests/test_skin_notice.lua — the one-time skin notice on a stood-down addon (KCD-1;
-- core/SkinSetup.lua, LibKa0s OptionsSkinPicker minor 9, SG-L3).
--
-- A stood-down addon shows no window (slash-commands-§7), so NS.MaybeShowSkinNotice asks the
-- library in record-only mode: it records a notice another addon already claimed and shows nothing.
-- The guard asks NS.IsDown, the addon's one stood-down question. It used to ask NS.IsStoodDown,
-- which KickCD never defined, so the record-only branch was dead: a disabled KickCD went on to the
-- full show path at login (the picker up) and, in combat, armed the retry timer.
--
-- Each case loads its own instance with the enable cascade held back, writes `enabled = false` and
-- clears the account's notice record, then runs the cascade, which is what PLAYER_LOGIN does.

local T = _G.KICKCD_TEST
local test, assertEqual, assertNil, assertTrue = T.test, T.assertEqual, T.assertNil, T.assertTrue

--- A disabled instance, logged in. `combat` holds InCombatLockdown true through the login.
local function disabledLogin(combat, claimed)
    local inst = T.load(true, false)
    local NS, mocks = inst.NS, inst.mocks
    NS.db.profile.enabled = false
    NS.db.global.skinNotice = nil
    if claimed then mocks.LibStub("LibKa0s-Options-1.0").__noticeClaimed = 1 end
    local shown = 0
    local O = NS.Settings.Helpers
    local realPicker = O.SkinPicker
    O.SkinPicker = function(...) shown = shown + 1; return realPicker(...) end
    if combat then mocks.InCombatLockdown = function() return true end end
    NS:__enableAll()
    return inst, function() return shown end
end

test("stood down at login: the notice shows no picker and answers standdown", function()
    -- red under: the guard at core/SkinSetup.lua asking NS.IsStoodDown (never defined) again
    local inst, shown = disabledLogin(false)
    local NS = inst.NS
    assertTrue(NS.IsDown(), "sanity: the disabled hold is taken")
    assertEqual(shown(), 0, "a stood-down addon must not open the skin picker")
    local frame, why = NS.MaybeShowSkinNotice()
    assertNil(frame, "no window")
    assertEqual(why, "standdown")
    assertNil(NS.db.global.skinNotice, "an unclaimed notice is not recorded by a stood-down addon")
end)

test("stood down at login: a notice another addon claimed is recorded, silently", function()
    local inst, shown = disabledLogin(false, true)
    local NS = inst.NS
    assertEqual(shown(), 0, "no window")
    assertEqual(NS.db.global.skinNotice, 1, "the claimed notice is recorded so it never shows here")
end)

test("stood down in combat: the notice arms no retry timer", function()
    -- red under: the IsStoodDown guard -- the combat answer then arms the 5s C_Timer.After retry
    local inst, shown = disabledLogin(true)
    local NS, mocks = inst.NS, inst.mocks
    assertEqual(shown(), 0, "no window")
    local _, why = NS.MaybeShowSkinNotice()
    assertEqual(why, "standdown")
    assertEqual(#mocks.__timers(), 0, "a stood-down addon must leave nothing armed")
end)
