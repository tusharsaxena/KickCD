-- tests/prose_waivers.lua — what the kit's US-English gate MUST NOT correct here.
--
-- Read by `tests/_kit/test_prose.lua` (localization-5). Per FILE and per WORD, never per file
-- alone: a whole-file waiver hides every OTHER British spelling in a file this repo edits often,
-- which is how a gate acquires a blind spot the size of a module.
--
-- Every entry carries its reason. A waiver with no stated reason is indistinguishable from a
-- spelling nobody got round to fixing, and the next sweep either re-fixes it or widens it.

return {
    waived = {
        -- A FIELD NAME, not prose. tests/wow_mock.lua's C_Timer.NewTicker handle carries AceTimer's
        -- own spelling of the flag, which is what tests/_kit/mock_record.lua's live-timer survey
        -- reads off it. A US respelling would not be a correction -- it would be a handle the
        -- survey can never see as canceled, and a stand-down suite whose timer assertion is
        -- unfalsifiable is exactly what slash-commands-7 says a conformance suite must not be.
        ["tests/wow_mock.lua"] = { ["cancel" .. "led"] = true },
        -- The same FIELD NAME, read. tests/sim_support.lua's clock skips a queue entry the way
        -- the kit's own __fireTimers does, by reading that flag off the entry and its handle.
        ["tests/sim_support.lua"] = { ["cancel" .. "led"] = true },
        -- The same FIELD NAME, read once more: tests/test_sim_e2e.lua counts the live timers left
        -- after a session stops, skipping an entry whose flag (or whose handle's) says it was canceled.
        ["tests/test_sim_e2e.lua"] = { ["cancel" .. "led"] = true },
        -- A LIBRARY CATALOG KEY, not prose. LibKa0s ships `libs/LibKa0s/media/icons/minimise.tga` and
        -- catalogs it under that name; the debug console's minimize mark draws it (DebugLogWindow
        -- minor 6, LibKa0s v1.133.0). CLAUDE.md's `LibKa0s icons:` line must name the key so the
        -- prune keeps the file, and tests/test_mediasetup.lua checks the line declares it.
        ["CLAUDE.md"] = { ["minimis"] = true },
        ["tests/test_mediasetup.lua"] = { ["minimis"] = true },
    },
}
