# Test and sim mode re-look: plan and ledger (2026-12-30)

Run with `release`: every row the data can close is taken without a stop. Files 01 to 03 are frozen;
only the ledger moves.

## Claude's calls

- **The scenario is named `friend`** and reads *A friendly caster, then a kick you cannot use*.
- **The healer is the library's own sample**, cast as the friendly unit because she is the one with no kick.
- **The enemy's cast in `friend` runs 5 seconds**, so your second kick, four steps later, still meets it.
- **`Usable` marks every known rank.** On WoW Forever a row is usable while any rank is, so marking the
  resolved rank alone would change nothing on screen.
- **A refused kick fires nothing**, as the other refusals do, and says why in chat.
- **An empowered pushback is not told apart** from a channel's, because no scenario makes one.
- **The offline performance run gained `simStartFriend`**: 220,145 bytes and 804 calls on Retail, 188,032
  and 718 on WoW Forever, ceilings about 2% above. No other ceiling moved.

## Left for later

| Item | Why |
|---|---|
| U-1, U-2 | LibKa0s items; the main session reports them if the owner says yes (`SIM:2026-12-16:U-1`, `SIM:2026-12-16:U-2`) |

## Seen red

The new cases were run before the code (11 failures) and again under ten one-line mutations in a scratch
copy: the friendly flag dropped, the usability answer fixed at yes, one rank marked instead of all, the
empowered end sent as a channel's, the refusal removed, the panel scale left out, and four secret guards
removed. Three mutations survived at first (the ranks, the name guard and the texture guard); their
cases were tightened and all ten now fail a case.

## Smoke rows owed (Results blank)

- New: **SIM-34** (both clients), **SIM-35** (Retail).
- Withdrawn: **SIM-4**, whose listing gains `friend`.

## Ledger

| ID | Status | Commit |
|---|---|---|
| TS-1 | Done | the commit that adds this bundle |
| TS-2 | Done | same |
| TS-3 | Done | same |
| TS-4 | Done | same |
| TS-5 | Done | same |

Gate at the commit: Retail 2196 passed, 0 failed, 1 skipped (2197); WoW Forever 2186 passed, 0 failed,
11 skipped (2197); the same with `--jobs auto`; `luacheck` 0 warnings / 0 errors; the offline performance
run within every ceiling on both clients; the seed tests OK.
