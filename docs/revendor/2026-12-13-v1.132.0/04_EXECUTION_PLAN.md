# Execution plan: LibKa0s v1.131.1 -> v1.132.0

Two commits under RV-KC:

1. **`RV-KC: restore the two KickCD quirks sections the CS-00 restamp dropped (LibKa0s#135 KC-SD-1)`**: `docs/midnight-quirks.md` only.
2. **`RV-KC: re-vendor LibKa0s v1.132.0, pin no real name in test or sim, Needs tails (LibKa0s#135, #138)`**: both payloads from the tag (whole folders), the prune, `CLAUDE.md:44` and `docs/testing.md:17` rolled, this bundle and the v1.131.1 span bundle; `tests/test_sim_real_name.lua` (four cases, registered in `tests/run.lua`); the Needs tails in `settings/Castbar.lua`, `settings/Label.lua` and `locales/enUS.lua`, pinned by two cases in `tests/test_schema.lua` (every dependent row's tooltip ends with the tail, the parent carries none; red at the parent commit, where no row has one); `docs/test-cases.md` regenerated and the README badge; `docs/settings-panel.md` and `docs/testing.md` rows; smoke PANEL-41, SIM-26, DIAG-50.

The assertion standard: the tails test compares the exact tail bytes per row; the real-name cases fail on any recorded string carrying the sentinel name, surname or realm.

Gate: `ka0s-bounded luacheck .` (0/0), `ka0s-bounded lua tests/run.lua` and `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` (0 failed), the seed tests, the 1500-line cap.
