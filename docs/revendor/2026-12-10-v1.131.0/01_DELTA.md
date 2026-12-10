Delta: LibKa0s v1.130.1 -> v1.131.0

Written before the copy. The payload comes from the tag, never from the sibling tree: `git -C ../LibKa0s archive v1.131.0 LibKa0s testkit tools`, tag object `503b26c7`, commit `1eb4f011`. The tag is **local only** (`git -C ../LibKa0s ls-remote --tags origin v1.131.0` prints nothing): it was cut on LibKa0s's `feat/2026-12-10-perf-findings` branch and is pushed only at that run's finalize. This is not a refresh (Step 4's moved-tag case): the provenance line names v1.130.1, so this is a new re-vendor with a new bundle. The run is item PF-RV-KCD of Ka0sAddonsCommonTasks `docs/2026-12-10-PERF_FINDINGS_REMEDIATION/`, on KickCD's `feat/2026-12-10-perf-findings`, following `/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.14.0) with no owner present. The run's brief pre-decides the adoptions: nothing beyond what the run needs (PF-LK-01, -02, -04), every other candidate declined in this bundle. It makes no GitHub writes, so anything a step would file as an issue is recorded here.

## Step 0 Pre-flight
- Newest single-tag bundle: `2026-12-10-v1.130.1`, line 1 `Delta: LibKa0s v1.130.0 -> v1.130.1`. The spec's `tag_at` walk over `libs/LibKa0s tests/_kit CLAUDE.md` finds the re-vendor commit `8d16829`, whose parent's provenance line names v1.130.0. Result: ok, no base correction. Only this addon was checked; the other roster rows are other items' scope.

## 3a Base
- `grep -n '[Bb]undles' CLAUDE.md` -> `44:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.130.1 (MIT).`
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit` -> `8d16829`, whose `CLAUDE.md` names v1.130.1. The two agree.
- `diff -rq <v1.130.1 extract>/LibKa0s libs/LibKa0s` lists only the undeclared icon files and `Only in <extract>/LibKa0s/media/sounds: callout`, which the declarations prune; `diff -rq <v1.130.1 extract>/testkit tests/_kit` is empty. The payload matches the claimed tag.
- Range: `git -C ../LibKa0s log --oneline v1.130.1..v1.131.0` gives eight commits: `86dfe54f` (the merge carrying v1.130.1 onto master), `247cee3e` (PF-LK-01), `075790de` (PF-LK-02), `75db4188` and `889da520` (PF-LK-04 and its review fix), `7b1687f1` (PF-LK-02 review fix), `034cfdcb` (v1.131.0), `1eb4f011` (the release record). `git -C ../LibKa0s diff --stat v1.130.1 v1.131.0 -- LibKa0s testkit` gives 4 files changed, 113 insertions(+), 38 deletions(-): `OptionsSkinPicker.lua`, `OptionsSkinPickerQueue.lua`, `Perf.lua`, `TooltipBlock.lua`. Nothing under `testkit/` or `media/`.

## 3b/3c Per-file minors
Command: the spec's 3c loop over `git -C ../LibKa0s show v1.131.0:LibKa0s/LibKa0s.xml`. Four rows differ; every other row prints the same `old:` and `new:` constant:

| File | old | new |
|---|---|---|
| `TooltipBlock.lua` | `MINOR = 2` | `MINOR = 3` |
| `OptionsSkinPicker.lua` | `PICKER_MINOR = 12` | `PICKER_MINOR = 13` |
| `OptionsSkinPickerQueue.lua` | `QUEUE_MINOR = 2` | `QUEUE_MINOR = 3` |
| `Perf.lua` | `MINOR = 17` | `MINOR = 18` |

No file is new (no empty `old:` column) and none was removed. 3b: the constants in `libs/LibKa0s/*.lua` agree with the v1.130.1 claim. Nothing is behind, so there is no cross-major skew. The tag's CHANGELOG block `## v1.131.0 — 2026-12-10`: "No payload file is added, no major is new, and no `NEEDS_*` floor rises."

## 3d Diffs
Before the copy:
- `diff -r --strip-trailing-cr <extract>/LibKa0s libs/LibKa0s` and the byte diff: the four files above differ in content, plus the undeclared icons and `Only in <extract>/LibKa0s/media/sounds: callout`. No `Only in libs/LibKa0s` line. Byte and content diffs agree.
- `diff -r <extract>/testkit tests/_kit` (both forms): empty. The kit does not move.

After the copy, both content diffs must be empty, before the prune. After the prune, the only difference allowed is the undeclared icons and `media/sounds/callout` (KickCD carries no `LibKa0s sounds:` line, so the prune removes every voice pack).

## 3e Consumption map
`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v '/libs/' | grep -v '/tests/'`: Compat, Bus, Core, Skin, DebugLog, Env, Glow, Launcher, Lifecycle, Media, Perf, Pool, Sim, Options, Schema, Slash, Widgets. Unchanged from the v1.130.1 bundle. Of the moved majors, KickCD looks up **Perf** (`core/PerfSetup.lua`) and **Options** (`settings/OptionsSetup.lua`; the skin picker through `NS.Settings.Helpers`, `core/SkinSetup.lua:399-470`). It does not look up **TooltipBlock** anywhere (no `LibKa0s-TooltipBlock-1.0` lookup, no `NewBlock` call in `core/ modules/ settings/`).

## 3f Kit revision
`grep -n 'Kit.VERSION'` gives 74 in the tag's `testkit/framework.lua:20` and 74 in `tests/_kit/framework.lua:20`. No change. Both payloads are still copied whole, so the pairing rule (LibKa0s v1.9.0+ with kit revision 11+, moving together) holds by construction.

## 3g Contract delta
Moved and consumed: Perf and Options.

- **Perf 17.1.1.14 -> 18.1.1.14.** `docs/api/Perf/version-17.1.1.14-docs.md` at v1.131.0 gains `## Moving to version 18.1.1.14`: "**Take it; nothing to change.** `FormatReport` prints one more line, `(no bucket fired)` under the bucket table's header, for a record whose `buckets` table is empty; every other report renders as before, and no member, argument or record field moves." No KickCD suite pins the Perf minor or an empty report's line count (`grep -rnE 'MODULES\.|KIT_VERSION|Kit.VERSION|no bucket fired' tests --include='*.lua' | grep -v '/_kit/'` is empty).
- **Options ...12.2.1.2.5.2 -> ...13.3.1.2.5.2** (OptionsSkinPicker 13, OptionsSkinPickerQueue 3). The CHANGELOG block: "No member moves ... What a consumer owes: nothing in code; a suite pinning `MODULES.OptionsSkinPicker` 12 or `MODULES.OptionsSkinPickerQueue` 2 re-pins 13 and 3." The behavior added: every player close settles a store whose `spec.get` answers **no** skin on `Skin:DefaultSkin()`, written through `spec.set`; `O.HideSkinPicker()` (the host's own close) is marked quiet and settles nothing. Bound to what KickCD hands over (`NS.SkinPickerSpec`, `core/SkinSetup.lua:431-441`): `get = NS.SkinChoice` answers `stored("skin.source") or "ka0s", stored("skin.skin") or NS.DEFAULT_SKIN` (`core/SkinSetup.lua:284-286`), and `NS.DEFAULT_SKIN` is `Skin:DefaultSkin()` read at load (`core/SkinSetup.lua:129`). So KickCD's `get` always answers a skin, `settleNow` returns at its stored-skin test, and a close's put-back already wears the client default. `set = NS.WriteSkinChoice` keeps its shape; `onClose = pickerClosed` still runs once per close, after the settle. `NS.HideSkinPicker` routes through `O.HideSkinPicker`, so a stand-down or profile event stays a quiet close that writes nothing, as `core/SkinSetup.lua:362` promises. No host member's call site moved.
- **TooltipBlock 2 -> 3**: not consumed (3e). Not read further.
- `grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=Libs --exclude-dir=_kit` finds one comment, `settings/Panel.lua:181` (a `keep:` note on `lib.__AttachCompose`). Nothing under it moved.

**Blockers:** none.

## 3h Unrecorded vendored tags
The spec's listing (82 vendored tags since the store's horizon `2026-08-25`, minus the tags the bundles record) prints nothing. No span bundle.

## 3i Icon declaration
`grep -n 'LibKa0s icons:' CLAUDE.md` -> `45:LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, ph:question, reset, segment, settings, volume-high.` It is the next non-blank line under the provenance line and stays unchanged: `git -C ../LibKa0s diff --stat v1.130.1 v1.131.0 -- LibKa0s/media` is empty and the range adds no library-drawn icon. Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`); the owner's in-client smoke is the backstop, because a pruned icon still resolves to a path and draws blank. The shipped sets stay Open Iconic and Phosphor, so the README credits need no edit.

## 3j Tests that assume the whole icon folder
`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'`: `tests/test_mediasetup.lua:109` reads `Media.ICONS` as a name set, and `tests/test_options_panel.lua:643-650` opens `media/icons/info.tga`, a declared name. Neither assumes the whole folder. No blocker.

## Dead stub mirrors
`grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` finds only `settings/OptionsSetup.lua:524-525`, a comment listing the member among removed ones: history, not a mirror.

## Test and doc pins
- No suite pins a moved minor or the kit revision (above).
- Doc lines that state the bundled version as current: `CLAUDE.md:44` (the provenance line) and `docs/testing.md:17` (the kit's source tag). Both roll. `README.md` carries no provenance line.
