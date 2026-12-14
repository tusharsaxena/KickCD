# Test and sim mode re-look, 2026-12-14: Phase 2b plan

Phase 2b of `/dev-copilot:wow-test-sim-mode-data` (dev-copilot 2.30.0), executing
[03_FIX_LIST.md](03_FIX_LIST.md) on `feat/2026-12-14-test-sim`. Files 01 to 03 are frozen from the
approval on; only the ledger below moves. Standard v2.132.0; Sim document 9.3.13.7 (LibKa0s v1.133.0).

## Approval

Recorded in 03_FIX_LIST.md → *Owner approval*: the owner's instruction of 2026-12-14 ("add test
mode/sim mode data for all the new features you added"), applied by the run lead. **Approved:** TS-1
to TS-8, every row on the focus (KC-5 items, KC-35 label growth). **Deferred:** D-1 to D-4 (older
features). The open decisions are 03_FIX_LIST.md's *Claude's calls*, kept as written apart from the
refinements below.

## Claude's calls made while executing

- **Step labels carry a role word, not a formatted name.** 03 drafted the item steps as `You use %s`,
  with `%s` the item's name. A timeline is built idle (the step panel previews it) and must stay pure,
  so the labels carry the role word **`your item`** instead, the way `your kick` and `your CC` already
  work: `modules/Sim.lua`'s `StepLabel` swaps in the item's client name (`Items.Name`) once a session
  has resolved it, and leaves the role word while idle or while the name is uncached. The labels are
  `You use your item`, `You no longer have your item`, `You have your item again, still cooling` and
  `The cooldown ends: your item is ready`. *No longer have* covers both the bag and the worn case, so
  no label depends on a live read.
- **Step 10 is a party kick, not your kick.** 03's timeline kicks at step 7 and again at step 10, three
  story seconds apart, against a 15 s kick cooldown, so the second kick would always meet the cooldown.
  Step 10 is the first kicker's interrupt instead, so the second cast ends truthfully.
- **The item cooldown is `D.ITEM_CD` (6 story seconds) in `modules/SimDrivers.lua`,** beside
  `D.KICK_CD` and `D.CC_CD`, rather than an `SC.` constant: the drivers own every cooldown time.
- **The worn case fires `PLAYER_EQUIPMENT_CHANGED` with no payload.** Both handlers ignore it, and a
  slot number would be invented data.
- **The stop's item reset (TS-2)** clears both modules' `_itemSig` and delivers `BAG_UPDATE_COOLDOWN`
  and `BAG_UPDATE_DELAYED` through `DeliverForCleanup` with the seam off, so the grids re-read real
  possession and the real cooldown. The prepare clears the same two signatures and re-runs both
  `OnItemsChanged`, so a session's first `ItemGone` always rebuilds.

## Rows left for later

D-1 to D-4, as 03_FIX_LIST.md → *Deferred carry-overs* gives them, with its reasons.

## Ledger

| ID | Fix | Status | Commit |
|---|---|---|---|
| TS-1 | `item` scenario, item providers, `ItemUse`, `Expire` item | done: 13 cases red before the fix (no item provider, no `ItemUse` driver, no `item` scenario); 9 steps until TS-2 adds two; SIM-27 added | d3d2e55 |
| TS-2 | `ItemGone` / `ItemBack`, the stop's item reset | done: 5 cases red before the fix (no drivers, no steps, and a stop that kept the session's "carried" icon); `item` is 11 steps; SIM-27 amended, SIM-28 added | da79e39 |
| TS-3 | The `item` refusal; the items-alone refusal pinned | done: the `item` refusal case red before the check (the scenario started with no item); the items-alone case is a characterization (no fix owed); SIM-28 gained the refusal steps | fd8dd71 |
| TS-4 | Item secret cases on `Kit.secret` | done: suite-only, Retail-pinned (`T.retailClient` + `T.typedSecrets`); the identity-stub case is replaced, the boolean-order case kept; all three new cases seen red under an `Items.running` and an `Items.Owned` that compare before `IsSecret` (a scratch edit, reverted) | 146625d |
| TS-5 | `PLAYER_EQUIPMENT_CHANGED` and item tooltip cases | done: suite-only, both clients; seen red with the event dropped from IconGrid's list and with a `SetSpellByID` on the item key (scratch edits, reverted) | 4fbdd24 |
| TS-6 | Sim strip clear of a 200 px label | done: a characterization case (no fix owed), seen red under a `FrameAbove` handing out the 1x1 holder (a scratch edit, reverted; the default-size case stayed green under it); SIM-29 added | 19a69fa |
| TS-7 | Docs and the *Add type* tooltip for `item` | done: the `test_settings_spells_editor` case red under the old tooltip; README, scope, slash-dispatch (refusal row 9), ARCHITECTURE, module-map, testing (suite rows and the e2e matrix) and `modules/Sim.lua`'s header; `docs/debug.md` lists no scenario, so it is unchanged; `docs/test-cases.md` regenerated and the badge set to 2048/2048 here, once for TS-1 to TS-7 as 03 planned; SPELLS-25 amended; SIM-4's idle listing gains `item`, so its 2026-10-23 pass is withdrawn | 41dfb80 |
| TS-8 | LABEL-18 sideways growth | done: smoke-only (no case owed; `test_unitlabel_apply` pins the point-for-point anchor); LABEL-18 gains `LEFT` on `RIGHT`, `RIGHT` on `LEFT` and `CENTER` on `TOP` steps, its Result still blank; the Index's LABEL range corrected to 1 – 18 | this commit |

## Result

**Gate at TS-8** (each fix gated the same way before its row was marked done): `luacheck .` 0 warnings /
0 errors in 188 files; `lua tests/run.lua` 2048 passed, 0 failed, 1 skipped (2049);
`KA0S_KIT_CLIENT=forever lua tests/run.lua` 2038 passed, 0 failed, 11 skipped (2049); the seed
contract's `unittest` green. From the baseline 2028 / 2018 passed of 2029.

**Matrix totals (02_COVERAGE.md's 17 focus rows), before → after:**

| | Seen through `U` / `S` | of which `U(real)` only | Headless or smoke only | n/a |
|---|---|---|---|---|
| Retail | 13 → 14 | 7 → 1 (IT8) | 2 → 1 (IT9, now on `Kit.secret`) | 2 |
| WoW Forever | 13 → 14 | 7 → 1 (IT8) | 1 → 0 | 3 |

IT1 to IT6 are now `S:item` (TS-1, TS-2), and IT7 too (the item tooltip, hovered in a locked
session, with a case of its own, TS-5). IT8 stays `U(real)`: the player's own list decides an item's
place and the overflow (03's trade-offs). IT10 is pinned (TS-3), LB3 has its smoke steps (TS-8) and
LB5 its large-size case (TS-6).

**Side finding, left alone:** `Compat.GetItemCount` (`fn(itemID) or 0`) and `Compat.IsEquippedItem`
(`fn(itemID) and true or false`) make a boolean test on the client's answer. Item counts and the
equipped flag are not secret on Retail today, and Lua 5.1 cannot trap a boolean test, so no case can
pin it; if a client ever restricts them, those two lines raise before `Items.Owned`'s `IsSecret`
guard is reached.

**Smoke owed (Results blank):** SIM-27, SIM-28, SIM-29 (new); SPELLS-25 and LABEL-18 (amended);
SIM-4 (its idle listing changed, so its owner pass was withdrawn).
