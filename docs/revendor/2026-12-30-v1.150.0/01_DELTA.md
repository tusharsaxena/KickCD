Delta: LibKa0s v1.149.0 -> v1.150.0

The `libka0s` step of `/dev-copilot:wow-pre-release`, orchestrated. The payload is the pushed tag's, by `git archive`.

## Base

`grep -n '[Bb]undles' CLAUDE.md` names v1.149.0, and so does the line at the last commit that touched either payload
(`git log -1 -- libs/LibKa0s tests/_kit`: `f96452c`). The v1.149.0 bundle states its own base, v1.148.0, correctly
(`git show f96452c^:CLAUDE.md`). The vendored-against-recorded listing printed nothing, so no span bundle is owed.

## Payload before the copy

`diff -rq --strip-trailing-cr` of the v1.149.0 tag against `libs/LibKa0s/` and `tests/_kit/`: only the undeclared icons
and sounds and the ten Forever files are missing here. Nothing had forked.

## What moved

`git diff --stat v1.149.0 v1.150.0 -- LibKa0s testkit`: three files.

| File | Old | New | Here |
|---|---|---|---|
| `LibKa0s/ForeverDBCreatures.lua` | 5 | 6 | Pruned under `forever: no` |
| `testkit/framework.lua` (`Kit.VERSION`) | 83 | 84 | Copied |
| `testkit/degradation.lua` | - | - | Copied: holds a ForeverDB stub's `RecipeTaught` to nil |

Every other shipped file is at the same minor and the same bytes. So the code this addon ships does not change.
The kit moves with the library in one commit (the pairing rule, met by copying both folders whole).

## Contract changes under the majors this addon looks up

None: ForeverDB is the one major that moved, and
`grep -rnE 'ForeverDB|Recipes|GatherNodes' --include='*.lua'` outside `libs/` and `tests/_kit/` finds only comments and a
mock's frame list in `tests/`.

## Blockers

None. No suite pins `KIT_VERSION` or a ForeverDB minor, and no suite opens an icon that is not declared.

## Declarations

- **Icons:** kept. Host names drawn: `ph:question` (`modules/IconGrid_Handle.lua:208`, `modules/Castbar_Handle.lua:162`),
  `confirm` (`modules/Sim.lua:466`, `settings/Spells_Rows.lua:262`), `close` (`settings/Spells_Rows.lua:262`, `:416`),
  `info` (`modules/SimStrip.lua:104`), `segment` (`settings/Spells.lua:749`). The rest of the line is drawn by the
  library, and this release changes none of those names.
- **Forever:** `no.` kept. No TOC line names `LibKa0sForever.xml`.
