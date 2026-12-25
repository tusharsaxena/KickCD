# Summary: LibKa0s v1.140.1 -> v1.141.0

- **Tag:** v1.140.1 -> v1.141.0 (pushed tag), with the base taken from the CLAUDE.md provenance line.
  Kit revision 81 is unchanged. ForeverDB 10 -> 11 and ForeverDBSpots 1 (new), both Forever-only and
  pruned here. No `LibKa0s.xml` file moved. No cross-major skew, no span bundle, no base correction.
- **Declarations:** `LibKa0s icons:` (16 names) and `LibKa0s forever: no.` kept. The prune kept 16
  icons and removed 5821 (Open Iconic 210, Phosphor 1433, Game-icons 4178), 362 sound files and the 8
  Forever paths (ForeverDB, ForeverDBCreatures, ForeverDBLoad, ForeverDBSpots, GatherNodes, Recipes,
  RecipesForever, LibKa0sForever.xml). The TOC has no `LibKa0sForever.xml` line, which is correct
  under `no`. No provenance split, no README credit change (the same sets ship), no dead stub mirror.
- **Delivered free (class A):** nothing. The shipped payload is byte-identical to v1.140.1's.
- **Blockers:** none (3g). **Re-pins:** none.
- **Adopted:** none. **Declined:** none. **Deferred:** `ForeverDB.IsToy` / ForeverDB adoption, with
  the reason "owner not asked in the pilot run". No issue was filed (the brief forbids GitHub writes),
  so it is listed for the lead.
- **Gate:** `lua tests/run.lua` 2116 passed, 0 failed, 1 skipped (2117).
  `KA0S_KIT_CLIENT=forever lua tests/run.lua` 2106 passed, 0 failed, 11 skipped (2117). Both again
  with `--jobs auto` (16 shards): same totals. `ka0s-bounded luacheck .` 0 warnings / 0 errors in
  191 files. Seed tests 56 OK. `lua tests/perf.lua` 56 checks, 0 over. Vendor drift: both payloads
  match `git -C ../LibKa0s archive v1.141.0` (content and bytes) before the prune. No authored Lua
  changed, so the 1500-line cap, `docs/test-cases.md` and the README test badge are unaffected.
