# Execution plan: LibKa0s v1.130.0 -> v1.130.1

No candidate was adopted (03_DECISIONS), so there is no adoption item and no adoption commit. The run's one commit is the re-vendor itself (Step 4): both payloads copied whole from the tag and pruned to the `LibKa0s icons:` declaration, the provenance line rolled at `CLAUDE.md:44`, the kit-revision pin rolled at `docs/testing.md:17`, and this bundle.

Gate before that commit, in the foreground: `ka0s-bounded luacheck .` 0/0, `ka0s-bounded lua tests/run.lua` and `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` with 0 failed (the kit's `test_vendor_sync`, layout-cap and eol suites run inside them), the seed tests, and `docs/test-cases.md` plus the README badge regenerated if the count moves. `libs/` and `tests/_kit/` are written only by the copy and the tag's `tools/prune-icons.lua`.
