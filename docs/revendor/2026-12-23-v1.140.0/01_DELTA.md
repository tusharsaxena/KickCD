Delta: LibKa0s v1.139.1 -> v1.140.0

Item LN-RV-KickCD of Ka0sAddonsCommonTasks `docs/2026-12-23-LOAD_NOTICES/`: a re-vendor only. The
load-time announcer is adopted by four named addons (Item Search, TradeCraft, Loot History, Drop
Watcher), and KickCD is not one of them. A non-interactive run: no interview, no issue filed.

## Step 0: the newest bundle's base

`docs/revendor/2026-12-22-v1.139.1/01_DELTA.md` line 1 states `v1.139.0 -> v1.139.1`, matching the
provenance line before the v1.139.1 re-vendor (`ba79761`^ names v1.139.0). Result: `ok`. No base
correction.

## 3a. Claimed version, and the base

    grep -n '[Bb]undles' CLAUDE.md
    -> Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.139.1 (MIT).

Before the copy, `diff -rq --strip-trailing-cr` of both payloads against
`git -C ../LibKa0s archive v1.139.1 LibKa0s testkit` showed only extract-side files the addon's
declarations prune. Base: **v1.139.1**.

    git -C ../LibKa0s log --oneline v1.139.1..v1.140.0
    -> 2aebed8f LN-LK-REC: v1.140.0's release record (...)
       afe69995 LN-LK-REL: v1.140.0
       2025ef26 LN-LK-01: the load-time announcer (Stepper 2, ForeverDBLoad 3, ForeverDBCreatures 4, Recipes 4)
    diff -rq <v1.139.1 extract> <v1.140.0 extract>   # LibKa0s and testkit
    -> LibKa0s/ForeverDBCreatures.lua, ForeverDBLoad.lua, Recipes.lua, Stepper.lua differ (nothing else)

The tag is local only (`v1.140.0`, commit `2aebed8f`; not pushed).

## 3b. Actual version

The vendored minors before the copy were v1.139.1's (Stepper 1). Line and bytes agreed.

## 3c. Per-file minor delta

| File | old | new |
|---|---|---|
| `Stepper.lua` | `MINOR = 1` | `MINOR = 2` |
| `ForeverDBLoad.lua` | 2 | 3 |
| `ForeverDBCreatures.lua` | 3 | 4 |
| `Recipes.lua` | 3 | 4 |

Every other shipped file is byte-identical. No cross-major skew. With `LibKa0s forever: no.` the prune drops the ForeverDB and Recipes files, so of the four only `Stepper.lua` lands in this addon.

## 3d. Diffs

After the copy and before the prune, `diff -rq --strip-trailing-cr` of both payloads against the
extract: empty. After the prune, only `Only in <extract>/...` lines for the files the declarations do
not ship.

## 3e. Consumption

KickCD looks up `LibKa0s-Stepper-1.0` once (the library idle queue for the font preload, the skin picker warm and the first-run notice). It builds no stepper with an `announce` field and registers no announcer host. The ForeverDB and Recipes majors are not shipped (`forever no`).

## 3f. Kit revision

81 at both tags (`grep -n 'Kit.VERSION' testkit/framework.lua`); the payloads move together.

## 3g. Contract delta

`docs/api/Stepper/version-2-docs.md` (*What changed at this version*, line 19): `Stepper.Announce`,
`ANNOUNCE_LINGER`, `ANNOUNCE_JOBS`, `ANNOUNCE_STRINGS`, the optional descriptor fields `announce` and
`host`, and `st:Stats().paused` are additions. Nothing prints until a host calls `Announce:Host`, and
with no host every seam call returns at once. No existing member changed what it does or what it
needs back from a host. **Blockers: none.**

No suite outside `tests/_kit` pins `Stepper` 1 or stubs the Stepper table for `Kit.assertSurfaceParity` (`grep -rnE "Stepper|ForeverDB|Recipes" tests --exclude-dir=_kit`: idle-queue calls only), so nothing re-pins.

## 3h. Unrecorded tags

None: every tag the addon vendored has a bundle (the only tag since the last bundle's is this one).

## 3i / 3j. Declarations and whole-folder tests

`LibKa0s icons:` (16 names) and `LibKa0s forever: no.` kept unchanged. No suite outside `tests/_kit` assumes the whole icon folder.
