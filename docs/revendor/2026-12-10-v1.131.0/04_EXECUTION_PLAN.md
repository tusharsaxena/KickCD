# Execution plan: LibKa0s v1.130.1 -> v1.131.0

Nothing is adopted (03_DECISIONS), so there is no adoption commit. Two commits under PF-RV-KCD:

1. **`PF-RV-KCD: re-vendor LibKa0s v1.131.0`**: both payloads from the tag (whole folders), the prune, `CLAUDE.md:44` rolled, `docs/testing.md:17` rolled, and this bundle.
2. **`PF-RV-KCD: pin the first-run skin picker close on the client default`**: one case in `tests/test_skin_picker.lua` on the library's real window. A new profile (no stored `skin.skin`/`skin.source`), a preview picked, the close control pressed; asserts the worn skin and `NS.SkinChoice`'s skin are `Skin:DefaultSkin()` and `skin.pickerSeen` is true. Run on Retail and on Forever (`KA0S_KIT_CLIENT=forever`), so it proves Ka0s Default and WoW Forever respectively. The assertion is on the rendered choice (the Skin major's worn key), not on the call running. The test count rolls in `docs/test-cases.md` and the README badge if the repo pins them.

Gate after each: `ka0s-bounded luacheck .` (0/0), `ka0s-bounded lua tests/run.lua` and `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` (0 failed), the seed tests, the 1500-line cap.
