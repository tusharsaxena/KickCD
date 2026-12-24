Delta: LibKa0s v1.140.1 -> v1.141.0

Item PIL-BLD-KC (part 1) of Ka0sAddonsCommonTasks `docs/2026-12-24-SETTINGS_RELEASE/`: a re-vendor
only. The release adds `ForeverDB.IsToy` and peels `WorldToMap` and `Spots` into the new
`ForeverDBSpots.lua`. Every one of those files is Forever-only and KickCD declares `forever: no`, so
the pruned payload KickCD ships is byte-identical to v1.140.1's. A non-interactive run with the owner
unreachable: no interview and no GitHub issue filed.

## Step 0: the newest bundle's base

The pre-flight ran over all 21 roster addons and returned `ok` for every one. For KickCD,
`docs/revendor/2026-12-23-v1.140.1/01_DELTA.md` line 1 states `v1.140.0 -> v1.140.1`, and the
provenance line before the v1.140.1 re-vendor (`fd20b74`^) names v1.140.0. No base correction.

## 3a. Claimed version, and the base

    grep -n '[Bb]undles' CLAUDE.md
    -> 44:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.140.1 (MIT).

    c=$(git log -1 --format=%H -- libs/LibKa0s tests/_kit)   -> fd20b74
    git show "$c:CLAUDE.md" | grep -oE 'Bundles \[LibKa0s\]...'  -> v1.140.1

The two agree. Before the copy, `diff -rq` of both payloads against
`git -C ../LibKa0s archive v1.140.1 LibKa0s testkit` showed only extract-side `Only in` lines for files
the declarations prune (the Forever files, undeclared icons, the sound packs). Base: **v1.140.1**.

    git -C ../LibKa0s log --oneline v1.140.1..v1.141.0
    -> 93ce128f LK-TOY-REC, e26471e9 LK-TOY-REL: v1.141.0, efb3c099 LK-TOY-1, df4c0da9 (merge)
    git -C ../LibKa0s diff --stat v1.140.1 v1.141.0 -- LibKa0s testkit
    -> LibKa0s/ForeverDB.lua | 313 +-, LibKa0s/ForeverDBSpots.lua | 324 + (new),
       LibKa0s/LibKa0sForever.xml | 1 +   (nothing under testkit/)

`v1.141.0` is pushed (it is the newest tag; `../LibKa0s` is on a branch with newer unreleased work,
so every comparison here used `git archive v1.141.0`, never the working tree).

## 3b. Actual version

123 `MINOR` constants across `libs/LibKa0s/*.lua` before the copy, all v1.140.1's. The line and the
bytes agree.

## 3c. Per-file minor delta

Every one of the 123 files the tag's `LibKa0s.xml` loads has the same minor at both tags. The two
files that moved load only through `LibKa0sForever.xml`:

| File | old | new |
|---|---|---|
| `ForeverDB.lua` | `MINOR = 10` | `MINOR = 11` |
| `ForeverDBSpots.lua` | (new) | `SPOTS_MINOR = 1` |

KickCD ships neither file (`forever: no`). No cross-major skew.

## 3d. Diffs

After the copy and before the prune, `diff -r --strip-trailing-cr` and `diff -r` (bytes) of both
payloads against the extract: both empty. After the prune, only `Only in <extract>/LibKa0s...` lines
for the 8 Forever paths, the 5821 undeclared icons and `media/sounds/callout`. `git status` after
the prune shows `CLAUDE.md` alone modified: the shipped tree is unchanged.

## 3e. Consumption

    grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -vE '^(\./)?(libs|tests)/'

Bus, Compat, Core, DebugLog, Env, Glow, Launcher, Lifecycle, Media, Options, Perf, Pool, Schema,
Sim (3 sites), Skin (4), Slash, Stepper, Widgets (6). KickCD looks up neither ForeverDB nor
ForeverDBSpots. The only ForeverDB references outside `libs/` are test-side: `tests/wow_mock.lua:186`
names ForeverDBLoad's `__loadFrame` (unchanged at this tag) and `tests/run.lua:366` is a comment.

## 3f. Kit revision

81 at both tags (`grep -n 'Kit.VERSION' testkit/framework.lua tests/_kit/framework.lua`). The kit is
byte-identical; the payloads still move together, by the pairing rule.

## 3g. Contract delta

The only majors that moved (ForeverDB, and the new ForeverDBSpots on its shell) are not consumed by
this addon. Its one `__Attach*` reference (`settings/Panel.lua:186`, the OptionsCompose LSMValues
contract) is under a file whose minor did not move. The CHANGELOG's *What a consumer owes* (a host
loading library files by name, a suite pinning ForeverDB 10, a host stub of ForeverDB) does not
apply: no KickCD suite pins ForeverDB or stubs it. **Blockers: none.** No re-pins.

## 3h. Unrecorded tags

None: the walk from the store's horizon (2026-08-25) found 94 vendored tags, all recorded.

## 3i / 3j / 3k. Declarations and whole-folder tests

- `LibKa0s icons:` kept unchanged (16 names). The prune kept 16 icons (15 Open Iconic, 1 Phosphor)
  and removed 5821 (210 Open Iconic, 1433 Phosphor, 4178 Game-icons), plus 362 sound files (no
  `LibKa0s sounds:` line).
- `LibKa0s forever: no.` kept. `grep -rnE 'ForeverDB|Recipes|GatherNodes'` outside `libs/` and
  `_kit` finds no consumer read, so `no` stands. The tag's `tools/prune-icons.lua` reads the line and
  removed the 8 paths `LibKa0sForever.xml` lists plus the XML itself: ForeverDB.lua,
  ForeverDBCreatures.lua, ForeverDBLoad.lua, ForeverDBSpots.lua, GatherNodes.lua, Recipes.lua,
  RecipesForever.lua, LibKa0sForever.xml.
- TOC: `KickCD.toc:28` lists `libs\LibKa0s\LibKa0s.xml` and no `LibKa0sForever.xml` line, which is
  correct under `no`. Unchanged.
- 3j: `tests/test_mediasetup.lua:109` reads `Media.ICONS` names into a set (no file opened), and
  `tests/test_options_panel.lua:643` checks the declared `info` icon. Neither assumes the whole
  folder. No blocker.
