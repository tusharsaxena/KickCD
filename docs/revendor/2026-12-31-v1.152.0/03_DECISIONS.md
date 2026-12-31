# Decisions: LibKa0s v1.151.0 -> v1.152.0

Nothing was asked and nothing is new to adopt. The removal follows the owner's ruling of 2026-12-31.

- **Perf ceilings:** `unitsRailLabel` in `tests/perf.lua` is back at 98,800 bytes on both clients. `reportDiagnostics` keeps
  the ceilings of 2026-12-31: without the save box it still reads 213,940 bytes on Retail and 163,480 on Forever, over the earlier ones.
