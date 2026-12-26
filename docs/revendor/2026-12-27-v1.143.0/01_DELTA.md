Delta: LibKa0s v1.142.0 -> v1.143.0

A payload re-vendor the owner asked for on 2026-12-27 for every addon. Base: v1.142.0, from the CLAUDE.md provenance
line.

| File | old | new |
|---|---|---|
| `Charts.lua` | minor 4 | minor 5 |
| `ChartsRender.lua` | minor 2 | minor 3 |

No other payload file moves. Test kit: revision 81 at both tags, byte-identical.

**How it was copied.** Only the files that differ from `git archive v1.143.0` were written, over the already pruned
copy. Every file of both payloads was then compared with the archive (`diff -rq --strip-trailing-cr`): no file differs,
and none is here that the tag lacks. What the tag has and this copy does not is what the declarations prune.

**Consumption.** This addon does not look up `LibKa0s-Charts-1.0`, so nothing it draws changes.
