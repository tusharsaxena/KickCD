Delta: LibKa0s v1.140.0 -> v1.140.1

Item LN-RV2-KickCD of Ka0sAddonsCommonTasks `docs/2026-12-23-LOAD_NOTICES/`: a re-vendor only. The
load-time announcer now prints only its end line (`Indexing done: ...`), never a start line. KickCD
registers no announcer host, so nothing it prints changes. A non-interactive run: no interview, no
issue filed.

## Step 0: the newest bundle's base

`docs/revendor/2026-12-23-v1.140.0/01_DELTA.md` line 1 states `v1.139.1 -> v1.140.0`, matching the
provenance line before the v1.140.0 re-vendor (`110cb02`^ names v1.139.1). Result: `ok`. No base
correction.

## 3a. Claimed version, and the base

    grep -n '[Bb]undles' CLAUDE.md
    -> Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.140.0 (MIT).

Before the copy, `diff -rq --strip-trailing-cr` of both payloads against
`git -C ../LibKa0s archive v1.140.0 LibKa0s testkit` showed only extract-side files the addon's
declarations prune. Base: **v1.140.0**.

    git -C ../LibKa0s diff --stat v1.140.0 v1.140.1 -- LibKa0s testkit
    -> LibKa0s/Stepper.lua | 69 +-  (nothing else under either payload)

The tag is local only (`v1.140.1`, commit `23162f9d`; not pushed).

## 3b. Actual version

The vendored minors before the copy were v1.140.0's (Stepper 2). Line and bytes agreed.

## 3c. Per-file minor delta

| File | old | new |
|---|---|---|
| `Stepper.lua` | `MINOR = 2` | `MINOR = 3` |

Every other shipped file is byte-identical. No cross-major skew.

## 3d. Diffs

After the copy and before the prune, `diff -rq --strip-trailing-cr` of both payloads against the
extract: empty. After the prune, only `Only in <extract>/...` lines for the files the declarations do
not ship.

## 3e. Consumption

KickCD looks up `LibKa0s-Stepper-1.0` once (`core/KickCD.lua:104`, the library idle queue for the font preload, the skin picker warm and the first-run notice). It builds no stepper with an `announce` field and registers no announcer host. The ForeverDB and Recipes majors are not shipped (`forever no`).

## 3f. Kit revision

81 at both tags (`grep -n 'Kit.VERSION' testkit/framework.lua`); the kit is byte-identical and the
payloads move together.

## 3g. Contract delta

`docs/api/Stepper/version-3-docs.md` and the new *Moving to version 3* section of
`version-2-docs.md`: `ANNOUNCE_STRINGS.ANNOUNCE_START`, the next-frame flush timer and the private
`__announceFlush`, `armFlush` and `startLine` are deleted; the announcer prints only the end line.
`members-3.json` lists the same members as `members-2.json`. Only an announcer host sees the change,
and this addon registers none. **Blockers: none.**

No suite outside `tests/_kit` pins `Stepper` 2 or its MODULES set
(`grep -rn Stepper tests --include=*.lua --exclude-dir=_kit`), so nothing re-pins.

## 3h. Unrecorded tags

None: every tag the addon vendored has a bundle.

## 3i / 3j. Declarations and whole-folder tests

`LibKa0s icons:` and `LibKa0s forever: no.` kept unchanged. No suite outside `tests/_kit` assumes
the whole icon folder.
