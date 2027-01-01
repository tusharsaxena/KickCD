# Analysis: WoW Forever seed run, 2026-12-30 (build 1.60.1.71619)

The second run of the `forever` flavor, against wago.tools product `wowf` build 1.60.1.71619. The run
before it was `docs/seed-research/2026-11-23-forever/` (1.60.1.71037). It ran as the seeds step of
the pre-release chain. No new ruling was made: every flag and candidate already had one in
`tools/seeds/rulings_forever.json`, and `RULINGS.md` beside this file lists them.

## Result

**No list changed.** `apply` made 0 changes, so there was nothing to reorder by hand. In
`defaults/Spells_Forever.lua` only the header's `Seeded against` note moved.

- 32 shipped entries (28 ids). None is unnamed, renamed, unreachable or without evidence, and every
  list that has an interrupt still leads with one.
- **10 candidates, all rejected before:** Charge, Holy Wrath, Turn Undead, Scare Beast, Confounding
  Flash, Grounding Totem, Ice Block, Seduction, Hibernate and Pounce. Each record in
  `candidates.json` is identical to the last run's. The other 31 candidates of that run are the
  entries the file now ships.
- **4 `category` flags**, one per War Stomp entry (Warrior, Hunter, Shaman, Druid). The first run
  ruled them `keep` ahead of time: the lists say `racial`, DB2 shows a stun.
- No ruling here is marked `needs owner review`, so this flavor asks the owner nothing.

## What changed between the builds

- **No row of a shipped id or of any rank in `defaults/SpellRanks_Forever.lua` changed**, in the spell
  name, effect, category, cooldown and `Spell` tables. The rank table still stands on the first
  run's bundle, which its test reads.
- `SkillLineAbility` has one new row, a leatherworking recipe, and seven recipes that moved to
  another trade-skill category. Two of its columns are now named `CharacterPoints_0` and
  `CharacterPoints_1`; the tool does not read them.
- Three talent nodes are gone (104982, 105003, 105865). One talent definition (134397) names
  Dreamstate `408258` instead of Moonfury `16896`. None of them carries a cast-stopper.

## What a later run should re-check

- The first run's list still holds: the in-game checks SPELLS-19 onward, Feral Charge's cat override,
  whether a superseded rank stays known, and the hand data (`PET_LINES`, `HAND_CANDIDATES`).
  `handMissing` is empty on this build.
- This run changed no list, so it adds no smoke check.
