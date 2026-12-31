-- modules/Cooldowns.lua
--
-- Per-spell cooldown observer. Owns a `watched` table keyed by spellID
-- derived from the active spec's spell list in the current profile, polls
-- state via KickCD.Compat.* on every relevant event, and emits
-- Ka0s_KickCD_SpellState only for those spells whose state actually changed
-- since the last emission. This avoids spamming the IconGrid on every
-- SPELL_UPDATE_COOLDOWN tick.
--
-- 12.0 secret-value strategy:
--   * In COMBAT, every watched spell's start/duration AND its
--     CooldownDuration:GetRemainingDuration() come back as secret-tainted
--     numbers. Any arithmetic / comparison / format / tostring on those
--     values from tainted scope errors out. (Out of combat, the same
--     calls return plain numbers — that's why a comparison-based filter
--     can look correct in testing but blow up the moment combat opens.)
--   * The CooldownDuration object itself is safe to pass through to
--     Blizzard C methods. The IconGrid module routes it to:
--       - Cooldown:SetCooldownFromDurationObject  (swipe)
--       - FontString:SetFormattedText             (countdown text)
--       - cdObj:EvaluateTotalDuration(curve)      (GCD-vs-real-CD filter
--                                                  for alpha/tint visuals)
--   * UNIT_SPELLCAST_SUCCEEDED is suppressed by Blizzard for protected
--     interrupts (Mind Freeze, Pummel, Kick, ...) — the event simply does
--     not fire when the player casts one of those spells. So a cast-event
--     tracker can never disambiguate "real CD" from "just GCD" for the
--     primary icon. Instead, we hand the duration object straight to the
--     IconGrid; the IconGrid evaluates it against a step-shaped curve
--     keyed on the cooldown's TOTAL length (ready alpha for a total ≤ ~GCD
--     upper bound, cooldown alpha beyond), and Blizzard's curve evaluation
--     runs C-side so no Lua comparison ever happens. Keying on the
--     REMAINING time instead reads the last ~1.5s of a real cooldown as a
--     GCD and shows the spell ready before it is.
--
-- Both Rebuild and Refresh short-circuit when db.profile.enabled is
-- false (master disable). Master-enable recovery is the Lifecycle latch's:
-- re-enabling releases the `disabled` hold, and the latch's standUp calls
-- Resume, which re-arms the events and rebuilds the watched list. A
-- "general" Ka0s_KickCD_ConfigChanged still triggers a full Rebuild, for the
-- other general-section writes (master scale / alpha and the like).
--
-- Message contract (closed):
--   FIRE:    Ka0s_KickCD_SpellState
--              { spellID, ready, isActive, cdObject, chargeCdObject, charges, count, rebuild }
--            rebuild is true only on Rebuild's publish (absent from Refresh's);
--            it tells IconGrid which Perf parent the handler ran under.
--            charges is the raw currentCharges from
--            C_Spell.GetSpellCharges (or nil for uncharged spells). A
--            value of 0 means "no charges available right now" — the
--            IconGrid renders it as a "0" badge but state.ready is false
--            so the icon body still dims.
--            cdObject is the secret-aware duration object for the
--            spell-level cooldown — non-nil whenever the legacy isActive
--            flag is true (real CD or just GCD; the IconGrid
--            distinguishes via curve evaluation).
--            chargeCdObject is the duration object for the recharge
--            timer of a partially-charged spell (charges < maxCharges
--            while isActive=false). The IconGrid renders its swipe +
--            countdown text but does NOT apply the cooldown alpha/tint —
--            the spell IS castable (state.ready stays true), it just
--            has fewer charges available than max.
--   LISTEN:  Ka0s_KickCD_ProfileChanged,
--            Ka0s_KickCD_ConfigChanged (section=="spells" or "general")

local _, NS = ...
local Cooldowns = NS:NewModule("Cooldowns", "AceEvent-3.0")
-- Perf bracket upvalue (performance-§2 / anti-patterns #43): resolved ONCE at
-- file load, never through an NS lookup on the hot path. core/PerfSetup.lua
-- loads before modules/, so this is always the real instance or its stub.
local Perf = NS.Perf
-- The one rank resolver (core/SpellRanks.lua, MKF-KC-09): a row keeps its stored id as its key here
-- and in every payload, and the client is asked about the id Resolve answers (identity on Retail,
-- the highest known rank on WoW Forever). core/ loads before modules/.
local Ranks = NS.SpellRanks

-- Blizzard's global-cooldown spell. Queried for one thing only: its plain-bool active flag, which
-- is the sole value in this module's reach that distinguishes a GCD from a real cooldown without
-- comparing a secret. Used by the debug line, never by the render path -- the IconGrid separates
-- them properly, C-side, against a curve.
local GCD_SPELL_ID = 61304

-- ---------------------------------------------------------------------------
-- Spec resolution
-- ---------------------------------------------------------------------------

--- Look up the (CLASS, specID) pair used to key db.profile.spells.
-- Both are locale-invariant: CLASS is the file token from UnitClass()'s
-- second return, and the spec is the NUMERIC specID from
-- GetSpecializationInfo's first return. Deriving the spec key from the
-- localized spec NAME instead is issue #8 — it left every non-English
-- client tracking nothing.
-- @return classToken (string|nil), specID (number|nil), classID (number|nil)
local function ResolveClassSpec()
    local _, classFile, classID = UnitClass("player")
    if not classFile then return nil, nil, nil end
    classFile = NS.Util.NormalizeClassToken(classFile)
    return classFile, NS.Util.PlayerSpecID(), classID
end

-- ---------------------------------------------------------------------------
-- Watched-list management
-- ---------------------------------------------------------------------------

--- Is this spellID worth polling at all? All three rejection guards live here
--- so PollSpell keeps exactly two exits, both inside the Perf bracket.
-- @return boolean  false when the grid should hide the entry
local function isPollable(spellID)
    -- Reject obviously-bad IDs early.
    if not spellID or type(spellID) ~= "number" then return false end
    local stored = spellID
    spellID = Ranks.Resolve(spellID)

    -- A spell that doesn't return GetSpellInfo at all is definitely not in
    -- the player's spellbook (or the ID is wrong).
    local name = NS.Compat.GetSpellInfo(spellID)
    if not name then return false end

    -- GetSpellInfo only proves the ID exists in the spell DB, not that the
    -- player has chosen / learned it. IsSpellAvailable is the
    -- "can the player actually cast this right now" check — needed to hide
    -- the unpicked branch of a talent choice node (e.g. Blood DK's
    -- Gorefiend's Grasp ↔ Abomination Limb) and pet spells whose pet isn't
    -- currently summoned. Asked of the stored row through the resolver: on WoW Forever the
    -- base rank the spellbook holds, never a form's override (MKF-KC-10).
    return Ranks.IsAvailable(stored)
end

--- Charges may come back secret on guarded spells. If so, conservatively
--- assume the spell has charges available — better to flag a spell as
--- ready when it isn't than to spam errors.
local function chargesAvailable(cur)
    if cur == nil then return true end
    if NS.Compat.IsSecret(cur) then return true end
    return cur > 0
end

--- Charge-recharge handle: when the spell has charges and the spell-level
--- cooldown is NOT active (i.e. at least one charge is available), a missing
--- charge is silently recharging in the background. The IconGrid uses this to
--- render the recharge swipe + countdown text WITHOUT applying the
--- on-cooldown alpha/tint — the spell IS castable, it just has fewer charges
--- available than max.
---
--- GetSpellCooldownDuration returns nil at full charges and the recharge timer
--- otherwise, so we can call it unconditionally here (no Lua compare on the
--- possibly-secret charge counts needed). For combat when those counts are
--- secret we trust the API — if it says there's no cooldown, there isn't one.
local function rechargeHandle(spellID, cur, isActive)
    if cur ~= nil and not isActive then
        return NS.Compat.GetSpellCooldownDuration(spellID)
    end
    return nil
end

--- The recharge handle for `spellID` as of NOW, read fresh from the APIs. The
--- icon ticker (modules/IconGrid_Ticker.lua) calls this every 0.1s for an icon on
--- the charge-recharge branch, because KickCD#9 stopped re-emitting a payload
--- per poll just to carry a fresh handle. Same rule as buildSpellState: the
--- charge count is only tested against nil, never compared, so a secret count
--- passes through.
-- @return DurationObject|nil  nil once the spell has no charges or is on its
--   spell-level cooldown (the full-cooldown branch owns it then)
function Cooldowns.RechargeHandle(spellID)
    -- An item (core/Items.lua, KickCD#5) has no charges, so no recharge.
    if NS.Items.IDOf(spellID) then return nil end
    spellID = Ranks.Resolve(spellID)
    local _, _, _, _, isActive = NS.Compat.GetSpellCooldown(spellID)
    return rechargeHandle(spellID, NS.Compat.GetSpellCharges(spellID), isActive)
end

--- The state record for a spell that passed isPollable. `spellID` is the stored row's id, which the
--- record carries; `live` is the id the client is asked about. `usable` is the resolver's: on WoW
--- Forever a family is usable when any known rank is (critic C3).
local function buildSpellState(spellID)
    local live = Ranks.Resolve(spellID)
    -- Plain-bool active flag from the legacy API. We deliberately discard
    -- start/duration here — they're secret in combat and the duration
    -- object covers every legitimate downstream use.
    local _, _, _, _, isActive = NS.Compat.GetSpellCooldown(live)
    local usable    = Ranks.IsUsable(spellID)
    -- Only the current-charge count is needed; the max is discarded (it is
    -- equally secret-prone and nothing downstream compares against it).
    local cur = NS.Compat.GetSpellCharges(live)

    -- Secret-aware cooldown handle. We never call :GetRemainingDuration()
    -- on it from Lua; the IconGrid passes it through to
    -- Cooldown:SetCooldownFromDurationObject (swipe),
    -- FontString:SetFormattedText (text), and
    -- cdObj:EvaluateTotalDuration(curve) (GCD-vs-real-CD visual filter)
    -- — all of which accept secret values via C-side argument paths.
    local cdObject = isActive and NS.Compat.GetSpellCooldownDuration(live) or nil

    -- `ready` is the canonical "this spell can be cast right now" boolean.
    -- It's used for the spec-locked-spells filter and for downstream UI
    -- "show charges?" decisions, but NOT for visual states — visual states
    -- are derived in the IconGrid by evaluating cdObject against curves so
    -- that a GCD-only "active" period reads as ready visually while still
    -- being uncastable.
    local ready = (not isActive) and usable and chargesAvailable(cur)

    return {
        spellID        = spellID,
        ready          = ready,
        isActive       = isActive == true,
        cdObject       = cdObject,
        chargeCdObject = rechargeHandle(live, cur, isActive),
        charges        = cur,
    }
end

--- Compute the freshly-polled state for a single spellID.
-- @param spellID number
-- @param parentKey string|nil  the Perf bucket this poll is running inside, for
--   the OBSERVED half of the nesting declaration (performance-§3). Passed by
--   Refresh (which runs inside `spellPoll`) and omitted by Rebuild (which does
--   not). Hard-coding "spellPoll" at the brackets below would have been the
--   same class of unverified claim the parameter exists to end: two callers,
--   one parent between them, and the record would have reported the Rebuild
--   path as nested inside a pass that never ran.
-- @return table|nil  { spellID, ready, isActive, cdObject, chargeCdObject, charges }
--   Returns nil if the spell isn't actually known by the player so the
--   icon grid can hide entries the player can't see in their own spellbook.
function Cooldowns:PollSpell(spellID, parentKey)
    -- TWO exits, and both are instrumented on purpose.
    --
    -- This bucket was left undeclared at first precisely because of them: a
    -- single fall-through bracket would have under-counted `calls` and reported
    -- a total that quietly excluded the rejected paths. The first live capture
    -- then made the omission expensive — spellPoll totaled 125.02 ms of which
    -- its declared child spellState accounted for only 51.14, leaving 73.9 ms
    -- (the largest single cost in the addon) attributed to nothing. So the
    -- bracket opens ABOVE the guards, because GetSpellInfo and IsSpellAvailable
    -- are themselves API calls and part of the poll's real cost, and every exit
    -- closes it. tests/test_perfsetup.lua pins that no exit is left unclosed.
    local __t0 = Perf.on and debugprofilestop()

    -- An ITEM key (core/Items.lua, KickCD#5): the player's own item, polled through the item
    -- readers. Nil while the player does not have it, as an unknown spell is.
    if NS.Items.IDOf(spellID) then
        local itemState = NS.Items.State(spellID)
        if __t0 then Perf.Note("pollSpell", debugprofilestop() - __t0, parentKey) end
        return itemState
    end

    if not isPollable(spellID) then
        if __t0 then Perf.Note("pollSpell", debugprofilestop() - __t0, parentKey) end
        return nil
    end

    -- Built into a local rather than returned inline, so the bracket can close
    -- on this path too. Lua forbids a statement after `return`, and a bracket
    -- that skipped the SUCCESS path would measure only the rejections.
    local state = buildSpellState(spellID)
    if __t0 then Perf.Note("pollSpell", debugprofilestop() - __t0, parentKey) end
    return state
end

--- Does a transition warrant a DEBUG LINE? StateChanged (below) is this plus
--- one rule: a secret charge count emits but does not log.
---
--- C_Spell.GetSpellCooldownDuration hands back a FRESH object on every call,
--- so a spell parked on an unchanged 60s cooldown would compare unequal on
--- every poll if the handles were compared by identity. Logging that produced
--- ~10 identical `[Cooldowns] N/M changed: active=[...]` lines per second for
--- the whole cooldown, drowning the console — the same per-gesture spam
--- debug-logging-§9 forbids and the same reason _logRebuild has its own
--- material-change gate.
---
--- So: key on what actually changed about the spell's STATE, treating the
--- handles as present/absent rather than comparing identity.
local function MaterialChange(prev, next_)
    if not prev then return true end
    if prev.ready    ~= next_.ready    then return true end
    if prev.isActive ~= next_.isActive then return true end
    -- Presence, not identity: "a cooldown started / ended" is material,
    -- "the API minted a new wrapper for the same cooldown" is not.
    if (prev.cdObject       == nil) ~= (next_.cdObject       == nil) then return true end
    if (prev.chargeCdObject == nil) ~= (next_.chargeCdObject == nil) then return true end

    local a, b = prev.charges, next_.charges
    if a == nil and b == nil then return false end
    local aSecret = a ~= nil and NS.Compat.IsSecret(a)
    local bSecret = b ~= nil and NS.Compat.IsSecret(b)
    -- Secret charges CANNOT be compared (§ secret values), so we genuinely
    -- cannot tell whether they moved. StateChanged resolves that ambiguity by
    -- emitting conservatively — correct there, since a redundant render is
    -- harmless. Here the conservative answer is the opposite: logging every
    -- poll for every charged spell in combat is exactly the flood this gate
    -- exists to stop, and it would make the console useless in the one
    -- situation you most need it. A charge change that matters almost always
    -- moves `ready` or `isActive` too, which is caught above.
    if aSecret or bSecret then return false end
    return a ~= b
end

--- Determine whether two state snapshots differ enough to merit emitting
--- Ka0s_KickCD_SpellState: emit = state changed, ticker = time passed (KickCD#9).
---
--- The time-varying half of an icon (curves, countdown text) is the icon
--- ticker's: it re-fetches the handle every 0.1s itself. So handle IDENTITY is
--- not compared here any more — the API mints a fresh object per call, which
--- made every poll an emit for every spell on cooldown. What is left is
--- MaterialChange (ready / isActive / handle presence / plain charges) plus
--- one conservative rule.
---
--- Charges in combat: C_Spell.GetSpellCharges returns secret-tainted numbers
--- for charged spells (Blood Boil, Death Grip, talented Mind Freeze...). Two
--- secrets cannot be `~=`'d, and skipping the diff suppressed real transitions
--- for spells whose only changing field is `charges` (a charge recharging while
--- the spell-level cooldown stays inactive: cdObject stays nil, ready/active
--- stay unchanged — the Blood Boil 1→2 trap). So when either side is secret,
--- emit. Icon:Apply renders only the charges badge for such an emit
--- (FontString:SetFormattedText("%d", c) accepts a secret C-side), so the
--- redundant emit is cheap. MaterialChange answers the same case the other
--- way, because a log line per poll would flood the console.
local function StateChanged(prev, next_)
    if MaterialChange(prev, next_) then return true end
    -- An item's carried count (SC-31): plain or nil, never secret (core/Items.lua's OwnedCount), so
    -- a compare is legal; the badge repaints when it moves, but only while some unit draws counts,
    -- so a profile with Show item count off pays no repaint for a moved count (PBR-KC-6).
    if prev.count ~= next_.count and NS.Units.AnyItemCount() then return true end
    local a, b = prev.charges, next_.charges
    if a ~= nil and NS.Compat.IsSecret(a) then return true end
    if b ~= nil and NS.Compat.IsSecret(b) then return true end
    return false
end

--- True when the master enable flag is set. Asks NS.MasterEnabled
--- (core/LifecycleSetup.lua, THE one reader of the stored flag) rather than
--- reading the profile here, resolved at call time so a stubbed or replaced
--- reader is the one answered. A load without it (core/ not reached) reads as
--- enabled, the same fresh-profile default the reader itself keeps.
local function isEnabled()
    return NS.MasterEnabled == nil or NS.MasterEnabled()
end

--- Append `id` to a debug id list, when there is one.
local function noteID(list, id)
    if list then list[#list + 1] = id end
end

--- Rebuild the watched-list from db.profile.spells[CLASS][SPEC] and emit
--- one initial Ka0s_KickCD_SpellState per surviving spell. Skips spells the
--- player doesn't know. Short-circuits to an empty watched-list when the
--- master enable is off.
function Cooldowns:Rebuild()
    self.watched = {}

    -- Defense in depth: while the master flag is off the lifecycle latch has
    -- already stood this module down, so no event reaches here. Direct calls
    -- (the harness, a slash path) do not pass the latch, and this return is
    -- what keeps them from building a watched-list for a disabled addon.
    if not isEnabled() then return end

    -- Every rebuild reads the known ranks afresh: it runs on the spellbook, talent, spec and login
    -- events, the edges a rank is learned on. Refresh and the ticker then read the cache.
    Ranks.Invalidate()

    local class, spec, classID = ResolveClassSpec()
    if not class or not spec then
        return self:_logRebuildSkip("class/spec not resolved", class, spec)
    end

    -- Read-only lookup via Database:GetSpellList — never lazy-creates
    -- a per-spec table, so a class+spec the user has never customized
    -- doesn't pollute the saved-vars with an empty entry.
    local list = NS.Database and NS.Database:GetSpellList(class, spec)
    if not list then
        return self:_logRebuildSkip("no stored spell list", class, spec)
    end

    -- Walk the spec list in order and build the watched dict. We deliberately
    -- ignore order here — the IconGrid module is responsible for layout
    -- ordering, and Cooldowns just needs O(1) state lookup by spellID.
    -- Collected (not just counted) so the debug summary can name them: a
    -- pasted log then shows WHICH spells were dropped, not merely how many.
    -- Made only while the console is listening (debug-logging-§9 zero-alloc).
    local watchedIDs, skippedIDs
    if NS.State and NS.State.debug then watchedIDs, skippedIDs = {}, {} end
    for _, entry in ipairs(list) do
        if entry.enabled ~= false then
            -- The entry's key: its spellID, or "item:N" for an item row (core/Items.lua, KickCD#5).
            local id = NS.Items.EntryKey(entry)
            local state = id ~= nil and self:PollSpell(id) or nil
            if state then
                self.watched[id] = state
                noteID(watchedIDs, id)
                -- BRACKETED AS `rebuildEmit`, a ROOT bucket, not `stateEmit`:
                -- Rebuild runs on spell and spec changes, never inside
                -- Refresh, so stateEmit's declared `within = "spellPoll"`
                -- would be false here. `rebuild = true` is a constant field
                -- on the literal already built (no extra allocation); it is
                -- how IconGrid:OnSpellState names this parent to Perf.Note.
                local __e0 = Perf.on and debugprofilestop()
                NS:SendMessage(NS.MSG.SPELL_STATE, {
                    spellID        = state.spellID,
                    ready          = state.ready,
                    isActive       = state.isActive,
                    cdObject       = state.cdObject,
                    chargeCdObject = state.chargeCdObject,
                    charges        = state.charges,
                    count          = state.count,
                    rebuild        = true,
                })
                if __e0 then Perf.Note("rebuildEmit", debugprofilestop() - __e0) end
            else
                noteID(skippedIDs, id)
            end
        end
    end

    self:_logRebuild(class, classID, spec, watchedIDs, skippedIDs)
end

-- The one change-gate key both rebuild lines share.
local REBUILD_GATE = "Cooldowns.rebuild"

--- Log a rebuild summary, but only when the result MATERIALLY changed since
--- the last logged rebuild. A cosmetic reactor rebuild spams otherwise:
--- the Master scale / alpha sliders are `general`-section, so dragging one
--- fires Store.Set ~20/sec → a synchronous Rebuild ~20/sec, none of which
--- changes the watched spell list. Without this gate that produced ~20
--- identical `[Cooldowns] rebuild …` lines/sec — exactly the per-gesture spam
--- debug-logging-§9 forbids. Signature = class/spec + both spellID lists; built only when
--- debug is on (debug-logging-§4 zero-alloc).
---
--- The line names every watched and skipped spellID, plus the numeric class
--- and spec IDs alongside their English tokens. That combination is what
--- makes a pasted debug log diagnosable on its own: issue #8 needed exactly
--- this — the ID proves which spec the addon actually resolved, and the
--- skipped list distinguishes "the spec list is empty" from "the spells are
--- there but the player can't cast them".
---
-- @param class        string  class file token, e.g. "SHAMAN"
-- @param classID      number|nil  UnitClass()'s third return
-- @param spec         number|nil  numeric specID
-- @param watchedIDs   table|nil  spellIDs now being watched, in list order; nil with debug off
-- @param skippedIDs   table|nil  spellIDs skipped as unknown/unavailable; nil with debug off
function Cooldowns:_logRebuild(class, classID, spec, watchedIDs, skippedIDs)
    if not (NS.State and NS.State.debug) then return end
    watchedIDs = watchedIDs or {}
    skippedIDs = skippedIDs or {}
    local watchedList = table.concat(watchedIDs, ",")
    local skippedList = table.concat(skippedIDs, ",")

    -- The console's change gate (DebugLogGates, LibKa0s v1.65.0) replaces the
    -- hand-rolled `_lastRebuildSig`: the line itself is the signature, and a
    -- Clear or a fresh enable re-arms it, which the copy never was.
    NS.DebugLog.DebugChanged(REBUILD_GATE, "Cooldowns", "rebuild %s(%s) %s(%s): %d watched (%s); %d skipped (%s)",
        tostring(class), tostring(classID),
        NS.Util.SpecDisplay(spec), tostring(spec),
        #watchedIDs, watchedList,
        #skippedIDs, skippedList)
end

--- The rebuild that watched nothing, and why (debug-logging-§8: the no-op that
--- explains an empty grid). Shares _logRebuild's gate key, so the same
--- reason repeated -- a slider drag rebuilds ~20 times a second -- is one line,
--- and a later real rebuild still prints (debug-logging-§9).
-- @param reason  string  the guard that stopped it
-- @param class   string|nil
-- @param spec    number|nil
function Cooldowns:_logRebuildSkip(reason, class, spec)
    if not (NS.State and NS.State.debug) then return end
    NS.DebugLog.DebugChanged(REBUILD_GATE, "Cooldowns", "rebuild skipped: %s (class=%s spec=%s); watching nothing",
        reason, tostring(class), tostring(spec))
end

-- ── Refresh's pieces (split from one CCN-46 function, GI-KC-12) ─────────────
--
-- The pass log exists only while the console is listening (debug-logging-§9 zero-alloc): every
-- helper below takes it as `log` and does its debug half only when it is non-nil. `logged` counts
-- MATERIAL changes (see MaterialChange), which is a subset of the emits: emits caused only by
-- secret charges are emitted by StateChanged but not logged by MaterialChange. The printed count
-- has to match the ids actually listed, so the line reports `logged`.

--- A fresh pass log, or nil while the console is off.
---
--- The GCD flag is read ONCE per pass: this is the hot path, and the answer is the same for every
--- spell in the loop. `allGcd` stays true only while every logged transition is the global
--- cooldown's doing -- one real transition disqualifies the whole line, because a "(gcd)" marker
--- on a line carrying a real cooldown reads as "skip me" over the one thing worth reading.
local function newPassLog()
    if not (NS.State and NS.State.debug) then return nil end
    local _, _, _, _, active = NS.Compat.GetSpellCooldown(GCD_SPELL_ID)
    return { watched = 0, logged = 0, gcdActive = active and true or false, allGcd = true,
             readyIds = {}, activeIds = {}, dropIds = {} }
end

--- Publish one SPELL_STATE.
---
--- BRACKETED AS `stateEmit`, and the bracket covers the table constructor as well as the publish:
--- the allocation is per emitting spell and is the half of this statement that a collection can
--- be charged to. See core/PerfSetup.lua.
local function emitState(spellID, ready, isActive, cdObject, chargeCdObject, charges, count)
    local __e0 = Perf.on and debugprofilestop()
    NS:SendMessage(NS.MSG.SPELL_STATE, {
        spellID = spellID, ready = ready, isActive = isActive,
        cdObject = cdObject, chargeCdObject = chargeCdObject, charges = charges, count = count,
    })
    if __e0 then Perf.Note("stateEmit", debugprofilestop() - __e0, "spellPoll") end
end

--- Spell disappeared (pet dismiss, talent untrain, ...). Force the icon back to ready visuals and
--- stop polling it; the next Rebuild trims it out of the watched list entirely. A vanished spell
--- is always material.
local function dropSpell(watched, id, log)
    watched[id] = nil
    if log then
        log.logged = log.logged + 1
        log.dropIds[#log.dropIds + 1] = id
    end
    emitState(id, false, false, nil, nil, nil)
end

--- NOTHING CHANGED, AND THE ATTRIBUTION STILL CAN. A spell parked on a real cooldown does not
--- change from poll to poll, so this is the only place its GCD attribution can be withdrawn — and
--- it must be, or a spell that went down under a GCD and stayed down keeps that attribution for
--- the whole cooldown and is labeled noise when it finally comes back. Written in place on the
--- record we already hold: no allocation.
local function withdrawGcd(prev, log)
    if prev and prev.isActive and prev.gcdOnly and not log.gcdActive then
        prev.gcdOnly = false
    end
end

--- WHOSE DOING WAS THIS? Carried per spell across polls, because the question cannot be answered
--- from a snapshot at emit time. A GCD flips a spell active NOW and back to ready ~1.5s LATER, by
--- which point the GCD has ended -- so reading the live flag when the line is written marks the
--- opening half of the churn and misses the closing half. The first cut of this did exactly that,
--- and a live trace showed it inside a minute.
local function stampGcd(prev, next_, gcdActive)
    if next_.isActive and not (prev and prev.isActive) then
        -- It just went down. If a GCD was running, the GCD is the likeliest cause.
        next_.gcdOnly = gcdActive
    elseif next_.isActive then
        -- Still down. If the GCD has since ended and this is STILL active, it is a real
        -- cooldown wearing a GCD's clothes, and the attribution is withdrawn.
        next_.gcdOnly = (prev and prev.gcdOnly and gcdActive) and true or false
    else
        next_.gcdOnly = false
    end
end

--- The debug half of an emit: stamp the attribution, then log only a material change.
---
--- A transition to ready is attributed to whatever put the spell DOWN, which is the state we
--- carried, not the flag that happens to be set now. That is what keeps an off-GCD interrupt
--- coming off its own cooldown -- the one line in the log worth reading -- from being labeled as
--- noise because someone else's global cooldown was running at that instant.
local function noteChange(log, id, prev, next_)
    stampGcd(prev, next_, log.gcdActive)
    if not MaterialChange(prev, next_) then return end
    log.logged = log.logged + 1
    local byGcd = next_.isActive and next_.gcdOnly or (prev and prev.gcdOnly)
    if not byGcd then log.allGcd = false end
    if next_.ready then log.readyIds[#log.readyIds + 1] = id
    elseif next_.isActive then log.activeIds[#log.activeIds + 1] = id end
end

--- The pass's one coalesced line, when anything material moved.
---
--- MARK WHAT THE GLOBAL COOLDOWN EXPLAINS (#15). Every GCD flips `ready` and `isActive` for every
--- watched spell, because both are derived from the legacy active flag and that flag covers "real
--- CD or just GCD" (header, :54). MaterialChange keys on exactly those two fields, so the churn is
--- material by its own test. In a live 45-second fight that was fifteen lines of GCD against two
--- real cooldown transitions, with the two in the middle.
---
--- MARKED RATHER THAN SUPPRESSED, and that is forced rather than preferred. The C-side curve
--- evaluation that separates a GCD from a real cooldown cannot hand its answer back into a Lua
--- `if`, and every duration involved is secret in combat -- the same wall the header documents for
--- the icon path. A time-based heuristic that hid the churn would also hide a real cooldown
--- starting, since one always coincides with the other: the 5/5 line where Mind Freeze goes on its
--- own cooldown IS a GCD line too.
---
--- Spell 61304 is the global cooldown and its plain-bool active flag is the one value in reach
--- that can be branched on at all. The line says which it was; the reader judges.
local function logPass(log)
    if log.logged == 0 then return end
    local parts = {}
    if #log.readyIds  > 0 then parts[#parts+1] = "ready=["  .. table.concat(log.readyIds, ",")  .. "]" end
    if #log.activeIds > 0 then parts[#parts+1] = "active=[" .. table.concat(log.activeIds, ",") .. "]" end
    if #log.dropIds   > 0 then parts[#parts+1] = "drop=["   .. table.concat(log.dropIds, ",")   .. "]" end
    if log.allGcd then parts[#parts+1] = "(gcd)" end
    NS.Debug("Cooldowns", "%d/%d changed: %s", log.logged, log.watched, table.concat(parts, " "))
end

--- Re-poll all watched spells, fire Ka0s_KickCD_SpellState only for those whose
--- state changed since last poll. When a previously-watched spell becomes
--- unavailable mid-fight (PollSpell returns nil — pet dismissed, talent
--- swapped to the other branch of a choice node, encounter mechanic
--- suppresses the spell), emit a sentinel "ready / no cooldown" payload
--- and drop the entry from self.watched. The IconGrid's OnSpellState path
--- already handles a no-cdObject branch (renders ready visuals); the next
--- Rebuild on SPELLS_CHANGED / TRAIT_CONFIG_UPDATED removes the now-
--- orphaned icon from ordered[]. Without this cleanup the icon would
--- linger with whatever state was current when the spell vanished, until
--- a manual /reload.
function Cooldowns:Refresh()
    -- Defense in depth behind the lifecycle latch, as in Rebuild: direct
    -- calls do not pass the latch.
    if not isEnabled() then return end
    if not self.watched then return end
    local __t0 = Perf.on and debugprofilestop()
    local log = newPassLog()

    for id, prev in pairs(self.watched) do
        if log then log.watched = log.watched + 1 end
        local next_ = self:PollSpell(id, "spellPoll")
        if next_ == nil then
            dropSpell(self.watched, id, log)
        elseif not StateChanged(prev, next_) then
            -- A count that moved with no unit drawing counts: kept on the record in place, so a later
            -- seed (StateFor) paints the current number. No allocation, no emit (PBR-KC-6).
            prev.count = next_.count
            if log then withdrawGcd(prev, log) end
        else
            -- Emit: the plain state moved (or charges are secret).
            if log then noteChange(log, id, prev, next_) end
            self.watched[id] = next_
            emitState(next_.spellID, next_.ready, next_.isActive,
                      next_.cdObject, next_.chargeCdObject, next_.charges, next_.count)
        end
    end

    if log then logPass(log) end
    if __t0 then Perf.Note("spellPoll", debugprofilestop() - __t0) end
end

-- ---------------------------------------------------------------------------
-- Lifecycle
-- ---------------------------------------------------------------------------

-- The module's GAME events, as `{ event, method }` rows for NS.RegisterEventList.
-- FILE SCOPE so a stand-up allocates nothing (anti-patterns #43), and one name a
-- future client retires costs only its own row (events-frames-taint-§1).
local LIFECYCLE_EVENTS = {
    { "SPELL_UPDATE_COOLDOWN",         "OnCooldownEvent" },
    { "SPELL_UPDATE_USABLE",           "OnCooldownEvent" },
    { "SPELL_UPDATE_CHARGES",          "OnCooldownEvent" },
    { "PLAYER_ENTERING_WORLD",         "OnPlayerEnteringWorld" },
    { "PLAYER_SPECIALIZATION_CHANGED", "OnSpecChanged" },
    -- Talent / spellbook changes within the active spec also flip the
    -- "available" set (a choice-node swap, learning a new ability, pet
    -- summon/dismiss for pet spells). Rebuild on either signal so spells
    -- the player just gained appear and ones they just lost disappear
    -- without waiting for a spec change.
    { "SPELLS_CHANGED",                "Rebuild" },
    { "TRAIT_CONFIG_UPDATED",          "Rebuild" },
    -- A tracked item's cooldown (KickCD#5): the item twin of SPELL_UPDATE_COOLDOWN.
    { "BAG_UPDATE_COOLDOWN",           "OnCooldownEvent" },
    -- A tracked item gained or lost (a healthstone made, the last potion drunk, a trinket swapped):
    -- rebuild, but only when a listed item's possession actually moved (OnItemsChanged).
    { "BAG_UPDATE_DELAYED",            "OnItemsChanged" },
    { "PLAYER_EQUIPMENT_CHANGED",      "OnItemsChanged" },
}

-- WoW Forever's own rows, registered only there (clients-§4, by declaration): a form change swaps
-- Feral Charge's spell (core/SpellRanks.lua, MKF-KC-10, critic C4), so the watched set re-resolves.
local FOREVER_EVENTS = {
    { "UPDATE_SHAPESHIFT_FORM",        "Rebuild" },
}

--- The module's GAME-event registrations, split out of OnEnable so a perf
--- Resume can re-arm the same set without re-running the rest of the enable path
--- (rebuilding the watched table, re-subscribing to messages it never dropped).
--- Idempotent: AceEvent keys on (event, target).
function Cooldowns:RegisterLifecycleEvents()
    NS.RegisterEventList(self, LIFECYCLE_EVENTS)
    if NS.Compat.ForClient({ "forever" }) then NS.RegisterEventList(self, FOREVER_EVENTS) end
end

--- ONE WAY UP, and OnEnable is not it — Resume is (slash-commands-§7).
---
--- The module's whole start-up lives here so that the login path and the
--- stand-up path cannot drift: a registration added to one and forgotten in the
--- other is how an addon comes back from `disable` half alive. OnEnable below is
--- a two-line front door onto this, and the latch's standUp calls it directly.
---
--- Rebuilt FROM CURRENT STATE: the watched table is derived fresh from the
--- profile's spell list as it is NOW, so a spell enabled while the addon was off
--- is watched the moment it comes back (performance-§6).
function Cooldowns:Resume()
    self.watched = {}

    -- Game events that signal cooldown / usability / charge changes.
    -- SPELL_UPDATE_COOLDOWN / _USABLE are global (they don't name the changed
    -- spell) and chatty — they fire many times per frame in combat, and each
    -- fire would re-poll EVERY watched spell. Coalesce a same-frame burst into
    -- one Refresh on the next frame via a zero-delay throttle. Refresh ignores
    -- its args (it re-polls the watched table fresh), so the throttle's
    -- trailing-args semantics are irrelevant here.
    --
    -- The canceller is kept, and it is not optional: this is the addon's one
    -- coalescing timer, and a coalescing timer that wakes up on a stood-down
    -- addon to find nothing to poll is the shape slash-commands-§7 names as the most expensive
    -- survivor of the lot.
    self._refreshCoalesced, self._cancelRefresh =
        NS.Util.Throttle(0, function() self:Refresh() end)
    self:RegisterLifecycleEvents()

    -- Internal messages (closed list).
    self:RegisterMessage(NS.MSG.PROFILE_CHANGED, "OnProfileChanged")
    self:RegisterMessage(NS.MSG.CONFIG_CHANGED,  "OnConfigChanged")

    -- Initial build deferred to PLAYER_ENTERING_WORLD when the spec / spellbook
    -- are guaranteed to be populated. If the addon enables late, also try a
    -- best-effort rebuild now.
    if _G.IsLoggedIn and _G.IsLoggedIn() then
        self:Rebuild()
    end
end

--- Stand this module down: every game event AND every message registration
--- released, the coalescer's pending timer canceled, the watched table dropped.
---
--- MESSAGES GO TOO, which they did not when this was a perf-only suspend. A
--- subscription is a registration, slash-commands-§7 does not carve the addon's own bus out of
--- "actually UNREGISTERED", and Resume above no longer needs the module to hear a
--- republish — the latch calls it directly.
function Cooldowns:Suspend()
    self:UnregisterAllEvents()
    self:UnregisterAllMessages()
    if self._cancelRefresh then self._cancelRefresh() end
    self._refreshCoalesced, self._cancelRefresh = nil, nil
    self.watched = {}
end

function Cooldowns:OnEnable()
    -- The latch may ALREADY be down when AceAddon gets here: NS:OnEnable takes
    -- the stored `disabled` hold, and AceAddon enables the addon before its
    -- modules. Registering here and being torn down a moment later would be a
    -- brief, invisible window in which a disabled addon watched the client.
    if NS.IsDown and NS.IsDown() then return end
    self:Resume()
end

--- AceEvent handler for the chatty SPELL_UPDATE_* family. Forwards into the
--- per-frame coalescer built in OnEnable so a burst of these events triggers
--- a single Refresh() on the next frame rather than one full re-poll each.
function Cooldowns:OnCooldownEvent()
    if self._refreshCoalesced then self._refreshCoalesced() end
end

function Cooldowns:OnPlayerEnteringWorld()
    self:Rebuild()
    -- The loading-screen edge (debug-logging-§8, diagnosis), one line for the four modules that
    -- refresh on it: here, because a rebuild is what the icons depend on.
    NS.Debug("State", "loading screen: spells, grids, cast bars and labels refreshed")
end

--- The bag and equipment events (KickCD#5). A list with no item pays one walk of the list; a list
--- with items rebuilds only when which listed items the player has changed since the last look
--- (core/Items.lua's OwnedSignature), so a loot burst over unrelated items rebuilds nothing.
function Cooldowns:OnItemsChanged()
    local class, spec = ResolveClassSpec()
    local list = class and spec and NS.Database and NS.Database:GetSpellList(class, spec)
    local sig = NS.Items.OwnedSignature(list)
    if sig == self._itemSig then
        -- Possession unchanged, but a count may have moved (a potion looted or used). Only while a
        -- unit draws counts (SC-31): one coalesced poll, whose StateChanged emits a moved count.
        if sig and NS.Units.AnyItemCount() and self._refreshCoalesced then self._refreshCoalesced() end
        return
    end
    -- Recorded even when nil (no item listed, or no spec yet): a stale signature kept across a spec
    -- whose list has no item would match the first possession change back on this one (KC-REV).
    self._itemSig = sig
    if sig == nil then return end
    self:Rebuild()
end

function Cooldowns:OnSpecChanged(_, unit)
    -- PLAYER_SPECIALIZATION_CHANGED's payload is the unit token; ignore for
    -- units other than the player.
    if unit and unit ~= "player" then return end
    self:Rebuild()
end

function Cooldowns:OnProfileChanged()
    self:Rebuild()
end

function Cooldowns:OnConfigChanged(_, payload)
    local section = payload and payload.section
    if section == "spells" or section == "general" then
        -- Master enable is NOT recovered here: flipping it moves the
        -- Lifecycle latch, whose standUp calls Resume (and standDown,
        -- Suspend). "general" still rebuilds for the section's other
        -- writes, which is cheap and keeps the watched list current.
        self:Rebuild()
    end
end

-- ---------------------------------------------------------------------------
-- Debug
-- ---------------------------------------------------------------------------

--- The current state snapshot Cooldowns holds for `spellID`, or nil when the
--- spell is not watched (master enable off, not in the list, not castable).
--- READ-ONLY: the table is Cooldowns' own `watched` entry, the one Refresh
--- diffs the next poll against, so a caller that mutates it corrupts the
--- change detection. It is a query, not a second sender (architecture-§4):
--- IconGrid pulls it to seed a rebuilt icon, because a SPELL_STATE Cooldowns
--- emitted a moment earlier may have gone to the pool IconGrid then released.
-- @param spellID  number
-- @return table|nil  { spellID, ready, isActive, cdObject, chargeCdObject, charges }
function Cooldowns:StateFor(spellID)
    return self.watched and self.watched[spellID]
end

-- Spells (numbers) first in id order, then items ("item:N" keys) by key: a mixed list cannot be
-- sorted by `<` alone (KickCD#5).
local function spellsThenItems(a, b)
    local an, bn = type(a) == "number", type(b) == "number"
    if an ~= bn then return an end
    if an then return a < b end
    return tostring(a) < tostring(b)
end

-- The dump's sorted ids, refilled on each run: the table is reused so the report stays inside its
-- byte budget (tests/perf.lua, reportDebugSpells).
local dumpIDs = {}

--- /kickcd debug spells — print the watched-list with current state.
--- `emit` is the line sink: omitted, every line goes to chat through
--- NS.Util.print exactly as before; the diagnostics report passes its own
--- sink to route the same lines into the debug console.
--- @param emit function|nil  (line) -> (), default NS.Util.print
function Cooldowns:DebugDump(emit)
    local p = emit or NS.Util.print
    local class, spec = ResolveClassSpec()
    -- English token, not the localized name: this line is what users paste
    -- into bug reports (issue #8).
    p(("Cooldowns: class=%s spec=%s (%s)"):format(
        tostring(class), NS.Util.SpecDisplay(spec), tostring(spec)))
    if not self.watched or next(self.watched) == nil then
        p("  (no watched spells)")
        return
    end
    -- Stable-ish output: collect IDs and sort.
    local ids = dumpIDs
    for i = #ids, 1, -1 do ids[i] = nil end
    for id in pairs(self.watched) do ids[#ids + 1] = id end
    table.sort(ids, spellsThenItems)
    -- charges may be secret in combat for charged spells; tostring on a
    -- secret returns a secret, which then trips string.format and
    -- table.concat downstream. Substitute a safe placeholder.
    --
    -- The shared stringifier (LibKa0s-Core-1.0, via core/CoreSetup.lua), not a
    -- local copy. Two things change and both are improvements: the sentinel is
    -- now NS.SECRET ("<secret>") — the same one core/Compat.lua renders, so a pasted
    -- log spells the condition one way — and the probe is `table.concat` rather
    -- than `issecretvalue`, which tests the operation that actually rejects a
    -- secret instead of asking the API whether it thinks it has one.
    --
    -- NB: only the STRINGIFIER moves. The Compat.IsSecret calls in StateChanged
    -- and MaterialChange above are control flow over an incomparable value, not
    -- rendering, and must stay exactly as they are.
    local safeStr = NS.SafeToString
    for _, id in ipairs(ids) do
        local s = self.watched[id]
        local itemID = NS.Items.IDOf(id)
        local name = itemID and (NS.Items.Name(itemID) or "?")
            or NS.Compat.GetSpellInfo(Ranks.Resolve(id)) or "?"
        -- We deliberately don't print remaining time — :GetRemainingDuration()
        -- is secret in combat and even tostring would error in tainted scope.
        p(("  [%s] %s ready=%s active=%s cdObj=%s chargeCdObj=%s charges=%s"):format(
            tostring(id), safeStr(name),   -- secret in combat, as every GetSpellInfo field can be
            tostring(s.ready),
            tostring(s.isActive),
            s.cdObject and "yes" or "nil",
            s.chargeCdObject and "yes" or "nil",
            safeStr(s.charges)))
    end
end

-- ---------------------------------------------------------------------------
-- Exposed for unit testing
-- ---------------------------------------------------------------------------
--
-- The two change-detection gates are pure and carry the module's trickiest
-- rule — that a secret `charges` is treated OPPOSITELY by each (StateChanged
-- emits conservatively, MaterialChange stays quiet). Published so the harness
-- can pin that asymmetry; internal call sites still use the locals.
-- NB: named MasterEnabled, NOT IsEnabled — AceAddon embeds its own
-- IsEnabled(self) (returns self.enabledState) directly onto every module
-- object, so publishing under that name would silently shadow the library
-- method with one that answers a different question. StateFor (above) is
-- the one method-shaped export: IconGrid's read-only pull of the current
-- state when it seeds a rebuilt icon.
Cooldowns.MaterialChange = MaterialChange
Cooldowns.StateChanged   = StateChanged
Cooldowns.MasterEnabled  = isEnabled
