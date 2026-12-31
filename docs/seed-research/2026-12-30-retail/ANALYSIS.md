# Analysis: Retail seed validation, 2026-12-30 (build 12.1.7.71586)

The second Retail run of `tools/seeds/seeds.py`, against wago.tools product `wow` build
12.1.7.71586. The run before it was `docs/seed-research/2026-11-15-retail/` (12.1.5.70783). It ran as
the seeds step of the pre-release chain. The run itself made no new ruling: every flag and candidate
already had one in `tools/seeds/rulings_retail.json`. On 2026-12-31 the owner answered the 36 marked
`needs owner review`, and 31 of those answers were applied from this bundle, without a new derive.
`RULINGS.md` beside this file lists every ruling as it stands after that.

## Result

**On 2026-12-30 no list changed.** `apply` made 0 changes; in `defaults/Spells.lua` only the header's
`Re-validated against` note moved to the new build and date. The table below is that derive.

**On 2026-12-31 the owner's answers changed 11 lists and the racial table** (next section): 6 entries
in, 7 out. The file now ships 185 entries (76 distinct ids).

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

## What the owner ruled on 2026-12-31

The run asked its 36 `needs owner review` rulings (24 rejected candidates, 12 kept flags) as
questions in `docs/pre-release-checklist/attempt.json`, under `SEED:retail:<key>`. Each answer is
recorded through `seeds.py rule`, with a reason that starts `owner, 2026-12-31:`.

| Change | Lists | Why |
| --- | --- | --- |
| Added Supernova `157980` | Fire and Frost Mage | The talent node is open to both; Arcane ships the same id |
| Added Gouge `1776` | All three rogue lists | A talent each can take that stops a cast; WoW Forever's list has it (R7) |
| Added Thunderstorm `51490` | Enhancement Shaman | The talent node is open; the other two shaman lists ship it |
| Removed Repentance `20066` | All three paladin lists | No learn row on two builds in a row |
| Removed Silence `15487` | Discipline Priest | Granted to Shadow only on two builds in a row; Shadow keeps it |
| Removed Psychic Horror `64044` | Discipline and Shadow Priest | On no talent node on two builds in a row |
| Removed Arcane Pulse `260364` | The Nightborne racial | Damage and a slow; slows are outside what the lists track |

- **Turned down for good:** Monstrous Blow, Gnaw and Shambling Rush (Unholy), Turn Evil and Jailer's
  Judgment (paladin), Dominate Mind (priest), Seduction (warlock).
- **Kept as `fear`:** Song of Chi-Ji `198898`. The category is informational only.
- **Discipline now opens with Mind Control `605`.** The list's first entry was Silence, which no
  Discipline priest could learn and KickCD hid, so what the player sees first does not change.
- Each added spell goes to the end of its list, and only a new profile or a reset list gets these
  changes: a profile that already has lists keeps them.

## What still awaits the owner

Five rulings on one spell, which the owner left for now (their text still reads `needs owner review`):

- **Wailing Arrow `392060`** (Beast Mastery, Marksmanship): its two TraitDefinitions still sit on no
  node, and `355589` still has only a class-line row. DB2 cannot settle which one a Dark Ranger
  casts; only the client can.

## What a later run should re-check

- Wailing Arrow, once the owner has checked in game which id a Dark Ranger casts. The answer is
  recorded through `seeds.py rule` and applied from this bundle, without a new derive.
- Whether class id 15 becomes playable. It would need its own list and a `Const.SPEC` entry.
- SPELLS-17 and SPELLS-18 in `docs/smoke-tests.md` are the first run's checks. The owner's answers
  add SPELLS-30 to SPELLS-34.
