Delta: LibKa0s v1.139.0 -> v1.139.1

Item FU-RV2-KickCD of Ka0sAddonsCommonTasks `docs/2026-12-22-IR_FOLLOWUPS/`: the re-vendor that carries
FU-LK-SBLOOP (the search box's re-fire loop, from the owner's Forever debug log of 2026-12-22) into
KickCD. A non-interactive run: no interview, no issue filed.

## Step 0: the newest bundle's base

`docs/revendor/2026-12-22-v1.139.0/01_DELTA.md` line 1 states `v1.138.0 -> v1.139.0`, matching the
provenance line before the v1.139.0 re-vendor. Result: `ok`. No base correction.

## 3a. Claimed version, and the base

    grep -n '[Bb]undles' CLAUDE.md
    -> Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.139.0 (MIT).

The last payload commit (`git log -1 -- libs/LibKa0s tests/_kit`) is the FU-RV-KickCD re-vendor of
v1.139.0. Before the copy, `diff -rq --strip-trailing-cr` of both payloads against
`git archive v1.139.0 LibKa0s testkit` showed only the extract-side files the addon's declarations
prune. Base: **v1.139.0**.

    git -C ../LibKa0s log --oneline v1.139.0..v1.139.1
    -> b3686ebf FU-LK-REL2: v1.139.1's release record (...)
       a8a57746 FU-LK-REL2: v1.139.1
       e6dda225 FU-LK-SBLOOP: the search box never re-fires itself (WidgetsSearchBox 2)
    diff -rq <v1.139.0 extract> <v1.139.1 extract>   # LibKa0s and testkit
    -> LibKa0s/WidgetsSearchBox.lua differ          (nothing else)

The tag is local only (`v1.139.1`, commit `b3686ebf`; not pushed).

## 3b. Actual version

The vendored minors before the copy were v1.139.0's (WidgetsSearchBox 1). Line and bytes agreed.

## 3c. Per-file minor delta

| File | old | new |
|---|---|---|
| `WidgetsSearchBox.lua` | `SEARCH_MINOR = 1` | `SEARCH_MINOR = 2` |

Every other shipped file is byte-identical. No cross-major skew.

## 3d. Diffs

After the copy, `diff -rq --strip-trailing-cr` of both payloads against the extract: empty. The prune
then removed what the copy brought back and the declarations do not ship (see 05_SUMMARY.md).

## 3e. Consumption

KickCD builds no `W.SearchBox` (`grep -rn 'SearchBox' --include='*.lua' . --exclude-dir=libs --exclude-dir=_kit`: nothing). It reaches the fix only through the library's own search boxes, if any it draws.

## 3f. Kit revision

81 at both tags; the payloads move together.

## 3g. Contract delta

`docs/api/Widgets/`, *What changed at this version* (v1.139.1): a change that is not typed and carries
the text the box already held is inert (a host's `SetText` of the same text it last handed
`onChange` no longer re-runs it). No host `SetText` on a library search box exists in this addon, so nothing depends on the box re-firing. **Blockers: none.**

## 3h. Unrecorded tags

None: every tag the addon vendored has a bundle.

## 3i / 3j. Declarations and whole-folder tests

`LibKa0s icons:` (16 names) and `LibKa0s forever: no.` kept unchanged. No suite outside `tests/_kit` pins `WidgetsSearchBox`, its minor or the Widgets API key
(`grep -rnE 'WidgetsSearchBox|SEARCH_MINOR' tests --exclude-dir=_kit`: nothing).
