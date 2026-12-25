# Candidates: LibKa0s v1.140.1 -> v1.141.0

**Class A (delivered on the copy):** nothing. Every change in this range is in Forever-only files that
KickCD prunes (`forever: no`).

**Class B (host change required):**

- `ForeverDB.IsToy(itemID)` (CHANGELOG v1.141.0, *Toys in ForeverDB*; `docs/api/ForeverDB/version-11.4.3.1-docs.md`).
  It answers whether ForeverDB lists an item as a toy. KickCD tracks interrupt and crowd-control
  cooldowns and reads no item data, so the surface has no use here. Recommendation: do not adopt.
  Blast radius if adopted: additive, but it would also force `forever: yes` and the Forever payload
  parse for no gain.
  **Status: deferred: owner not asked in the pilot run.**

**Class C (whole-module adoption):** `LibKa0s-ForeverDB-1.0` and its `ForeverDBSpots` part are not
consumed (3e). They are recorded with the candidate above, under the same deferral. No earlier
recorded decline was searched on GitHub in this run (no GitHub access by the run's brief).
