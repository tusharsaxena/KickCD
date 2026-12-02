# Summary: LibKa0s v1.124.0 -> v1.124.1 (KickCD)

Item RV1241-KC of Ka0sAddonsCommonTasks `docs/2026-12-02-LIBKA0S_V1_124_1_HOTFIX/`. This is a hotfix re-vendor.

- **What arrived:** eight private `finite` readers now ask `issecretvalue` before they compare. In the client a secret number answers `"number"` to `type()`, and comparing one raises. The files are WidgetsDragPlace 2, Feed 4, FeedModel 6, FeedRow 5, FeedRowFit 2, FeedInput 3, FeedPreview 2 and Callout 7. No member was added or removed, kit revision 68 is unchanged, and no `NEEDS_*` floor rises.
- **Candidates:** none. The release adds no surface, so Steps 5 to 7 did not run and no `02`-`04` files were written.
- **Blockers:** none. No public contract moved (3g).
- **Copy:** both payloads were copied whole from `git -C ../LibKa0s archive v1.124.1`. Both content diffs were empty before the prune, and both byte diffs were empty too. The tag's `tools/prune-icons.lua` kept the 14 declared icons and removed the rest, plus `media/sounds/callout` (no `LibKa0s sounds:` line). No file was deleted against an `Only in` line.
- **Provenance:** `CLAUDE.md:44` rolled to v1.124.1. The `LibKa0s icons:` line under it is unchanged, and so are the README credits.
- **Pins moved:** `docs/testing.md:17` (the kit's source tag). No test pins a moved minor or version key.
- **Gate:** `ka0s-bounded luacheck .` 0 warnings / 0 errors in 182 files. `lua tests/run.lua` 1954 passed, 0 failed, 1 skipped, 1955 total. `KA0S_KIT_CLIENT=forever lua tests/run.lua` 1944 passed, 0 failed, 11 skipped, 1955 total. The seed tests ran 56, OK. The totals did not change, so `docs/test-cases.md` and the README badge stay as they are.
