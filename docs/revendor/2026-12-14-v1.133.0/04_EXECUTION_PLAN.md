# Execution plan: LibKa0s v1.132.0 -> v1.133.0

One commit, `RV133-KC: re-vendor LibKa0s v1.133.0`: both payloads from the tag (whole folders), the prune, `CLAUDE.md:44` rolled and `CLAUDE.md:45` gaining `expand` and `minimise`, `docs/testing.md:17`'s source tag, `tests/test_mediasetup.lua`'s library-drawn-marks list (red under the old declaration: the prune removed both icons), the README icon credit line, the carve-out line in `docs/ARCHITECTURE.md`, smoke DIAG-51 and its run-log paragraph, a `minimis` waiver for `CLAUDE.md` and `tests/test_mediasetup.lua` in `tests/prose_waivers.lua` (the catalog key `minimise` is a library name, not prose), and this bundle.

Gate: `ka0s-bounded luacheck .` (0/0), `ka0s-bounded lua tests/run.lua` and `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` (0 failed), the seed tests, the 1500-line cap.
