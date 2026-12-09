Delta: LibKa0s v1.130.0 -> v1.130.1

Written before the copy. The payload comes from the tag, never from the sibling tree: `git -C ../LibKa0s archive v1.130.1 LibKa0s testkit tools`, tag object `871239e8`, commit `0fb3ee3e`, pushed (`git -C ../LibKa0s ls-remote --tags origin v1.130.1` answers `871239e8`). This run is KickCD's re-vendor on `feat/2026-12-10-side-findings`, following `/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.13.1) with no owner present. The run lead acts as decision-maker on the owner's behalf for the adoption interview. It makes no GitHub writes, so anything a step would file as an issue is recorded in this bundle.

v1.130.1 is the upstream fix for KickCD's own side finding KC-AT-1 (Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/SIDE_FINDINGS.md`): the automated-test runner's perf suite counted only five-column scenario rows, and KickCD's `tests/perf.lua` prints a sixth, `book/iter`.

## Step 0 Pre-flight
- Newest single-tag bundle: `2026-12-09-v1.130.0`, line 1 `Delta: LibKa0s v1.129.0 -> v1.130.0`. The spec's `tag_at` walk over `libs/LibKa0s tests/_kit CLAUDE.md` finds the re-vendor commit `98452ef`, whose parent's provenance line names v1.129.0. Result: ok, so there is no base correction. Only this addon was checked; the other roster rows are not in this run's scope.

## 3a Base
- `grep -n '[Bb]undles' CLAUDE.md` -> `44:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.130.0 (MIT).`
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit` -> `98452ef`, whose `CLAUDE.md` names v1.130.0. The two agree. `git log --format='%h %s' 98452ef..HEAD -- CLAUDE.md` prints nothing.
- `diff -rq <v1.130.0 extract>/LibKa0s libs/LibKa0s` lists only the 1646 undeclared icon files and `media/sounds/callout`, which the declarations prune; `diff -rq <v1.130.0 extract>/testkit tests/_kit` is empty. The payload matches the claimed tag.
- Range: `git -C ../LibKa0s log --oneline v1.130.0..v1.130.1` gives four commits: `97540632` (the merge carrying v1.130.0 onto master), `67f4cb8f` (kit revision 74), `8fbfb952` (v1.130.1), `0fb3ee3e` (the release record). `git -C ../LibKa0s diff --shortstat v1.130.0 v1.130.1 -- LibKa0s testkit` gives 3 files changed, 36 insertions(+), 14 deletions(-), all under `testkit/`.

## 3b/3c Per-file minors
Command: the spec's 3c loop over `git -C ../LibKa0s show v1.130.1:LibKa0s/LibKa0s.xml`. Every row prints the same `old:` and `new:` constant: **no LibStub minor moved**, no file is new in the range (no empty `old:` column) and none was removed. 3b: the constants in `libs/LibKa0s/*.lua` agree with the v1.130.0 claim. Nothing is behind, so there is no cross-major skew. The tag's CHANGELOG block `## v1.130.1 — 2026-12-10`: "every file at its v1.130.0 minor, and the test kit at revision **74**. No payload file changes, no major is new, and no `NEEDS_*` floor rises."

## 3d Diffs
Before the copy:
- `diff -r --strip-trailing-cr <extract>/LibKa0s libs/LibKa0s` and `diff -r <extract>/LibKa0s libs/LibKa0s`: only the undeclared icons and `Only in <extract>/LibKa0s/media/sounds: callout`. No content difference, no byte difference, no `Only in libs/LibKa0s` line.
- `diff -r --strip-trailing-cr <extract>/testkit tests/_kit` and the byte diff: three files differ, `README.md` (the revision-74 perf-row paragraph), `framework.lua` (`Kit.VERSION` 73 -> 74) and `run-automated-tests.sh` (the `isrow` predicate serving both the perf count and the `RESULTS.md` table). The byte and content diffs agree, so nothing is a line-ending disagreement.

After the copy, both content diffs must be empty, before the prune. After the prune, the only difference allowed is the undeclared icons and `media/sounds/callout` (KickCD carries no `LibKa0s sounds:` line, so the prune removes every voice pack).

## 3e Consumption map
`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v '/libs/' | grep -v '/tests/'`. Unchanged from the 2026-12-09 bundle's reading in substance. Since no minor moved, no consumed major has anything to read in 3g.

## 3f Kit revision
`grep -n 'Kit.VERSION'` gives 74 in the tag's `testkit/framework.lua:20` and 73 in `tests/_kit/framework.lua:20`. The kit moves 73 -> 74. One file changes in substance (`run-automated-tests.sh`), plus the README paragraph and the version constant. No kit suite is added, removed or renamed (`docs/api/testkit/version-74-docs.md`: "No file is added or removed, no kit suite is added, removed or renamed, and no public member moves"), so `tests/run.lua`'s suite inventory needs no new row. Both payloads are copied whole, so the pairing rule (LibKa0s v1.9.0+ with kit revision 11+, moving together) holds by construction.

## 3g Contract delta
No major's minor moved (3c), so the intersection with the consumed majors (3e) is empty and no `docs/api/<Major>/` document needs reading. The kit is the one thing that moved:

- `diff` of `docs/api/testkit/version-73-docs.md` at v1.130.0 and v1.130.1: the header flips to *Superseded* / *Superseded by version 74*, and a `## Moving to revision 74` section is appended ("A suite pinning `KIT_VERSION` at 73 re-pins it at 74; nothing else moves").
- `docs/api/testkit/version-74-docs.md:19-21`: "Everything revision 73 describes is unchanged here except what follows. No file is added or removed, no kit suite is added, removed or renamed, and no public member moves." The changed behavior is the runner's perf-row predicate: a five-field row with an integer second field counts as before, and a wider row counts when every field from the third on is a number. KickCD's `tests/perf.lua:407-411` prints six columns (`scenario iters ms/iter api/iter book/iter bytes/iter`), every field after the name numeric, so its rows now count.
- `grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=Libs --exclude-dir=_kit` finds one comment, `settings/Panel.lua:181` (a `keep:` note on `lib.__AttachCompose`'s row-declaration read). Nothing under it moved.

**Blockers:** none. No surface changed shape or contract under KickCD, and no suite pins `KIT_VERSION` (`grep -rnE 'KIT_VERSION|Kit.VERSION' tests --include='*.lua' | grep -v '/_kit/'` is empty).

## 3h Unrecorded vendored tags
The spec's listing (vendored tags since the store's horizon `2026-08-25`, minus the tags the bundles record) prints nothing. No span bundle.

## 3i Icon declaration
`grep -n 'LibKa0s icons:' CLAUDE.md` -> `45:LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, ph:question, reset, segment, settings, volume-high.` It is the next non-blank line under the provenance line and stays unchanged: `git -C ../LibKa0s diff --stat v1.130.0 v1.130.1 -- LibKa0s/media` is empty, and the tag's `docs/releasing.md` diff adds no row to *Library-drawn icons are the host's to declare*. Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`); the owner's in-client smoke is the backstop, because a pruned icon still resolves to a path and draws blank. The shipped sets stay Open Iconic and Phosphor, so the README credits need no edit.

## 3j Tests that assume the whole icon folder
`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'`: `tests/test_mediasetup.lua:109` reads `Media.ICONS` as a name set (no file opened per name), and `tests/test_options_panel.lua:643-650` opens `media/icons/info.tga`, a declared name. Neither assumes the whole folder. No blocker.

## Dead stub mirrors
`grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` finds only `settings/OptionsSetup.lua:524-525`, a comment listing the member among removed ones: history, not a mirror. Nothing to remove.

## Test and doc pins
- No suite pins a minor or the kit revision (above). The harness derives the library load list from `libs/LibKa0s/LibKa0s.xml` (`tests/run.lua`, `Loader.xmlFiles`).
- Doc lines that state the bundled version as current: `CLAUDE.md:44` (the provenance line) and `docs/testing.md:17` (the kit's revision and source tag). Both roll. `README.md` carries no provenance line.
