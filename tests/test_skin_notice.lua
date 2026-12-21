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
    -- The cascade queues the first-run picker (and the notice with it) for the idle moment
    -- (core/KickCD.lua, performance-§13: never in the login frame). The idle moment is the
    -- harness's to call: run it now, as the client does a few seconds after the world entry.
    local Stepper = mocks.LibStub("LibKa0s-Stepper-1.0", true)
    if Stepper and Stepper.IdleState(NS.FIRST_RUN_IDLE_KEY) == "queued" then
        Stepper.RunIdle(NS.FIRST_RUN_IDLE_KEY)
    end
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

-- ── the combat retry (LIB-PCS-25: LibKa0s O.SkinNoticeArm, OptionsSkinPickerQueue minor 2) ─────
-- Enabled, in combat: the notice waits, ONE retry is armed however often it is asked, and once
-- combat ends the retry asks again and the notice is claimed. Written against the host's own
-- NOTICE_RETRY block before the library's SkinNoticeArm replaced it, so the behavior is pinned
-- across the swap.

--- An enabled instance, logged in out of combat with the notice already seen, then cleared.
local function enabledInstance()
    local inst = T.load(true, false)
    local NS, mocks = inst.NS, inst.mocks
    NS:__enableAll()
    NS.db.global.skinNotice = nil
    mocks.LibStub("LibKa0s-Options-1.0").__noticeClaimed = nil
    return inst
end

test("in combat: the notice waits, and asking twice arms ONE retry", function()
    -- red under: arming a fresh timer on every combat answer (no pending check)
    local inst = enabledInstance()
    local NS, mocks = inst.NS, inst.mocks
    mocks.InCombatLockdown = function() return true end
    local before = #mocks.__timers()
    local frame, why = NS.MaybeShowSkinNotice()
    assertNil(frame, "nothing shows in combat")
    assertEqual(why, "combat")
    NS.MaybeShowSkinNotice()
    assertEqual(#mocks.__timers() - before, 1, "one retry, however often the notice is asked")
    assertNil(NS.db.global.skinNotice, "nothing is recorded in combat")
end)

test("the retry asks again once combat ends, and the notice is claimed", function()
    -- red under: a retry callback that does not ask the notice again
    local inst = enabledInstance()
    local NS, mocks = inst.NS, inst.mocks
    mocks.InCombatLockdown = function() return true end
    assertEqual(select(2, NS.MaybeShowSkinNotice()), "combat", "sanity: the notice waits")
    mocks.InCombatLockdown = function() return false end
    mocks.__flushTimers()
    assertTrue(NS.db.global.skinNotice ~= nil, "the retry claimed the notice and recorded it")
    -- The claimed notice showed the picker, whose first show starts the library's face warm
    -- (skinPickerWarm = "idle", settings/OptionsSetup.lua): a stepper that loads one face a frame
    -- and then stops. Run it out; what must not stay armed is the notice's own retry.
    for _ = 1, 100 do
        if #mocks.__timers() == 0 then break end
        mocks.__flushTimers()
    end
    assertEqual(#mocks.__timers(), 0, "nothing stays armed once the notice is claimed")
end)

test("a stood-down retry does nothing: the cancel puts it out, and NS.CancelSkinNotice is idempotent", function()
    -- red under: NS.CancelSkinNotice leaving the armed retry in place
    local inst = enabledInstance()
    local NS, mocks = inst.NS, inst.mocks
    mocks.InCombatLockdown = function() return true end
    NS.MaybeShowSkinNotice()
    NS.CancelSkinNotice()
    NS.CancelSkinNotice()
    assertEqual(#mocks.__timers(), 0, "the canceled retry is gone")
    mocks.InCombatLockdown = function() return false end
    mocks.__flushTimers()
    assertNil(NS.db.global.skinNotice, "a canceled retry asks nothing and records nothing")
end)

test("the host carries no hand-rolled notice retry: O.SkinNoticeArm owns it", function()
    -- red under: a NOTICE_RETRY constant or a notice timer back in core/SkinSetup.lua
    local fh = assert(io.open(T.root .. "/core/SkinSetup.lua", "r"))
    local src = fh:read("*a")
    fh:close()
    assertNil(src:find("NOTICE_RETRY", 1, true), "the retry interval is the library's")
    assertNil(src:find("noticeTimer", 1, true), "the retry handle is the library's")
    assertTrue(src:find("O.SkinNoticeArm(", 1, true) ~= nil, "the notice asks through O.SkinNoticeArm")
end)
