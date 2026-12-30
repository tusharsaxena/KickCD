# Analysis: Retail seed validation, 2026-12-30 (build 12.1.7.71586)

The second Retail run of `tools/seeds/seeds.py`, against wago.tools product `wow` build
12.1.7.71586. The run before it was `docs/seed-research/2026-11-15-retail/` (12.1.5.70783). It ran as
the seeds step of the pre-release chain. No new ruling was made: every flag and candidate already
had one in `tools/seeds/rulings_retail.json`, and `RULINGS.md` beside this file lists them.

## Result

**No list changed.** `apply` made 0 changes. In `defaults/Spells.lua` only the header's
`Re-validated against` note moved to the new build and date.

| | 12.1.5.70783 | 12.1.7.71586 |
| --- | --- | --- |
| Shipped entries (distinct ids) | 186 (79) | 186 (78) |
| `unnamed`, `renamed`, `primary` | 0 | 0 |
| `unreachable` | 13 | 8 |
| `category` | 3 | 3 |
| `no-evidence` | 3 | 3 |
| Interrupt candidates | 1 | 1 |
| CC candidates | 58 | 53 |
| Unruled | 0 | 0 |

The five flags and five candidates that are gone are the last run's two corrections (Asphyxiate
`221562` for Frost and Unholy, Blinding Light `115750` for the three paladin lists), which the file
now ships. Every other key is in both runs, and its record in `candidates.json` is identical: same
reach, same evidence, same cooldown.

## What changed between the builds

- The new build adds rows to most of the frozen tables (about 4,100 spell names and 200 talent
  nodes), and none of them gives an existing specialization a new cast-stopper.
- `SkillLineAbility` has two new columns, `CharacterPoints_0` and `CharacterPoints_1`, so every line
  of the CSV differs. The tool reads columns by name and is not affected.
- `ChrSpecialization` gains four rows for class id 15 (Traveler `1492`, Witch `1496`, Slayer `1497`,
  Inquisitor `1498`). Class 15 is not one of the classes KickCD lists, so the run does not look at it.

## What still awaits the owner

36 rulings (24 rejected candidates, 12 kept flags) read `needs owner review` since the first run. This run
asks each one as a question in `docs/pre-release-checklist/attempt.json`, under
`SEED:retail:<key>`. The evidence for each is unchanged. What the second build adds:

- **Repentance `20066`** (paladin), **Psychic Horror `64044`** (Discipline, Shadow) and **Silence
  `15487`** (Discipline) are out of reach on a second build in a row. Psychic Horror's
  TraitDefinition 108798 still sits on no talent node.
- **Wailing Arrow `392060`** (Beast Mastery, Marksmanship): its two TraitDefinitions still sit on no
  node, and `355589` still has only a class-line row. DB2 cannot settle which one a Dark Ranger
  casts; only the client can.

## What a later run should re-check

- The owner's answers to the questions above, recorded through `seeds.py rule`. An accepted
  candidate or a removed flag is then applied from this bundle, without a new derive.
- Whether class id 15 becomes playable. It would need its own list and a `Const.SPEC` entry.
- SPELLS-17 and SPELLS-18 in `docs/smoke-tests.md` are the first run's checks. This run changed no
  list, so it adds none.
