# Summary: LibKa0s v1.143.0 -> v1.144.0

- **Moved:** the test kit, to revision 82 (WebP is binary, WowAddonStandards#32). Nothing the game loads changes.
- **Declarations:** the icons, sounds and `LibKa0s forever: no.` lines are kept, and the TOC is unchanged.
- **Owed by the host:** the line `*.webp binary` in `.gitattributes`, added here.
- **Blockers / adopted / declined:** none.
- **Owed in game:** nothing.
- **Gate:** `lua tests/run.lua` on Retail: 2185 passed, 0 failed, 1 skipped; on WoW Forever: 2175 passed, 0 failed, 11 skipped; luacheck 0/0.
