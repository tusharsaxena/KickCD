Delta: LibKa0s v1.124.0 -> v1.124.1

Written before the copy. The payload comes from the tag, never from the sibling tree: `git -C ../LibKa0s archive v1.124.1 LibKa0s testkit tools`, tag commit `2189d2e0`, pushed. This is item RV1241-KC of Ka0sAddonsCommonTasks `docs/2026-12-02-LIBKA0S_V1_124_1_HOTFIX/`. It runs Steps 0 to 4 and 8 of `/dev-copilot:wow-revendor-libka0s`, non-interactive. v1.124.1 is a hotfix: every payload number reader asks `issecretvalue` before it compares. No member was added or removed, so there is nothing to adopt and Steps 5 to 7 do not run.

## Step 0 Pre-flight
- Newest single-tag bundle: `2026-12-01-v1.124.0`, line 1 `Delta: LibKa0s v1.113.0 -> v1.124.0`. The re-vendor commit `0d69f5e` (RV124-KC) rolled the line to v1.124.0 from v1.113.0. Result: ok, so there is no base correction.

## 3a Base
- `grep -n '[Bb]undles' CLAUDE.md` -> `44:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.0 (MIT).`
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit` -> `0d69f5e` (RV124-KC), whose CLAUDE.md names v1.124.0. The two agree.
- `diff -rq --strip-trailing-cr <v1.124.0 extract>/{LibKa0s,testkit}` against `libs/LibKa0s` and `tests/_kit`: the only differences are the undeclared icons and `media/sounds/callout`, which the declarations prune. The payload matches the claimed tag.
- Range: `git -C ../LibKa0s log --oneline v1.124.0..v1.124.1` gives 6 commits (`a6e79c76`, `80dcfc93`, `19b18d98`, `e9592d61`, `b295f4e9`, `2189d2e0`). `git -C ../LibKa0s diff --stat v1.124.0 v1.124.1` gives 29 files changed, 4699 insertions(+), 101 deletions(-). Limited to the payloads (`-- LibKa0s testkit`): 8 files changed, 63 insertions(+), 18 deletions(-), all under `LibKa0s/`; `testkit/` is unchanged.

## 3b/3c Per-file minors that moved (old = this addon, new = v1.124.1)
Command: the spec's 3c loop over `git -C ../LibKa0s show v1.124.1:LibKa0s/LibKa0s.xml`. 3b: the constants in `libs/LibKa0s/*.lua` agree with the v1.124.0 claim. Nothing is behind, so there is no cross-major skew. No file was added or removed.

| File | Old | New |
|---|---|---|
| WidgetsDragPlace.lua | PLACE_MINOR 1 | 2 |
| Feed.lua | Feed 3 | 4 |
| FeedModel.lua | MODEL_MINOR 5 | 6 |
| FeedRow.lua | ROW_MINOR 4 | 5 |
| FeedRowFit.lua | FIT_MINOR 1 | 2 |
| FeedInput.lua | INPUT_MINOR 2 | 3 |
| FeedPreview.lua | PREVIEW_MINOR 1 | 2 |
| Callout.lua | Callout 6 | 7 |

Version keys: Widgets `31.4.7.18.3.8.8.7.3.2.1` -> `31.4.7.18.3.8.8.7.3.2.2`, Feed `3.5.4.1.2.1` -> `4.6.5.2.3.2`, Callout `6.1.1.6` -> `7.1.1.6`. No `NEEDS_*` floor rises.

## 3d Diffs
Before the copy, the content diff is the eight files above. After the copy, both content diffs must be empty, before the prune. After the prune, the only difference allowed is the undeclared icons (`Only in <extract>/LibKa0s/media/icons`) and `media/sounds/callout`.

## 3e Consumption map
`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v '/libs/' | grep -v '/tests/'`: of the moved majors, KickCD looks up `LibKa0s-Widgets-1.0` (38 sites), `LibKa0s-Feed-1.0` (5) and `LibKa0s-Callout-1.0` (3). All three are consumed, so the contract read (3g) covers all three.

## 3f Kit revision
`grep -n 'Kit.VERSION'` gives 68 in both the tag's `testkit/framework.lua` and `tests/_kit/framework.lua`. The kit does not move. Both payloads are still copied whole, so the pairing rule holds by construction.

## 3g Contract delta
Read: `git -C ../LibKa0s diff v1.124.0 v1.124.1 -- LibKa0s/` and the new API documents `docs/api/Widgets/version-31.4.7.18.3.8.8.7.3.2.2-docs.md`, `docs/api/Feed/version-4.6.5.2.3.2-docs.md` and `docs/api/Callout/version-7.1.1.6-docs.md`, whose predecessors gain only a `Superseded by` row. The only code change in each of the eight files is the private `finite` reader: it now asks `issecretvalue` first and answers false for a secret number, where before it compared first and raised in the client. No public member, argument, return shape or call time moved, and no host-supplied member is called at a new point. `grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` finds nothing new for these majors to bind.

**Blockers:** none.

## 3h Unrecorded vendored tags
The spec's listing (vendored tags since the store's horizon `2026-08-25`, minus the tags the bundles record) prints nothing. No span bundle.

## 3i Icon declaration
`grep -n 'LibKa0s icons:' CLAUDE.md` -> `45:LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, ph:question, reset, segment, settings, volume-high.` It is the next non-blank line under the provenance line and stays unchanged. The tag's `tools/prune-icons.lua` prunes to it. The shipped sets are unchanged (Open Iconic and Phosphor), so the README credits need no edit.

## Test and doc pins
- `grep -rnE '31\.4\.7|4\.6\.5|7\.1\.1\.6|PLACE_MINOR|Callout-1.0|Feed-1.0|1\.124' tests --include='*.lua'`: no test pins a minor or version key of Widgets, WidgetsDragPlace, Feed or Callout. The two v1.124.0 hits in `tests/test_options_panel.lua` pin the Options file count, which did not move.
- Doc lines that state the bundled version as current: `CLAUDE.md:44` (the provenance line) and `docs/testing.md:17` (the kit's source tag, "the tag `CLAUDE.md` names"). Both roll to v1.124.1. The v1.124.0 mentions in `docs/module-map.md` and `docs/smoke-tests.md` record when a change landed and stay.
