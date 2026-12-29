# Summary: LibKa0s v1.148.0 -> v1.149.0

- **Base:** v1.148.0, from the provenance line. Per-file minors are in `01_DELTA.md`. Test kit 83, unchanged.
- **Blockers:** none.
- **Declarations:** kept; the prune left no file more or fewer than before.
- **Adopted:** the scale tooltip names five windows and Master scale (LibKa0s#179).
- **Declined:** nothing.
- **Owed in game:** FADE-13, not run yet.
- **Gate:** `lua tests/run.lua --jobs 3` 2190 passed, 0 failed, 1 skipped on Retail; 2180, 0, 11 on WoW Forever. `luacheck` 0/0.
  `tools/seeds`: 56 passed. Offline perf: 57 checks on each kit profile, 0 over; no ceiling moved.
