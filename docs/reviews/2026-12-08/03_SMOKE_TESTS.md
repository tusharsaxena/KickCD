# 03 — Smoke tests (KickCD review, 2026-12-08)

This is the in-client checklist for the changes in `02_PROPOSED_CHANGES.md`. The headless suites
already ran in Step 0b (see `01_FINDINGS.md`). Do not repeat them here.

## Pre-flight

- After the changes land, run the green gate once per client:
  `lua tests/run.lua && KA0S_KIT_CLIENT=forever lua tests/run.lua && ~/.claude/dev-copilot/bin/ka0s-bounded luacheck . && python3 -m unittest discover -s tools/seeds -p 'test_*.py'`.
  Then run `KA0S_KIT_CLIENT=forever lua tests/perf.lua`, which must exit 0 after C-03.
- **Clients:** run every check on **Retail (12.0.5, Interface 120105)** unless it names
  **WoW Forever (Interface 16001)**. A check marked *both* runs on each client (clients-§6).
- `/console scriptErrors 1`, then `/reload`. Keep BugSack/BugGrabber open if you have them.
- Use a character with an interrupt on its default list: a Retail Rogue (Kick), and a Forever
  Rogue at a level where Kick rank 2 or higher is known.

## Per-change tests

### C-01: the skin notice respects the disabled state (F-001), *both*

- **Setup:** KickCD as the only Ka0s addon enabled in the AddOns list. Then
  `/run KickCDDB.global.skinNotice = nil` and `/kcd disable`.
- **Steps:**
  1. `/reload`.
  2. Watch the login for about 5 s.
  3. Enter combat with a target dummy, `/reload` while still in combat, and stay in combat for 15 s.
  4. Leave combat.
- **Expected:** no skin picker window at any point. After step 1,
  `/dump KickCDDB.global.skinNotice` prints `1`, because the claim is recorded silently.
- **Pass / Fail:** pass only if no picker appears in steps 1–4 and `skinNotice` is `1`.
- **Control:** `/kcd enable`, `/run KickCDDB.global.skinNotice = nil`, `/reload`. The picker
  appears once.

### C-02: the drag strip still clears the label and the bar (F-002), *both*

- **Setup:** `/kcd unlock`. Target a dummy.
- **Steps:**
  1. Units → Text Label → set *Attach* to above the icons. The target strip sits above the label.
  2. Set the label below the icons. The strip goes back to the grid's top edge.
  3. Units → Cast bar → anchor the bar above the primary icon, with no label above. The strip sits
     above the bar.
  4. Put the label on the cast bar, above it. The strip sits above the label.
  5. Repeat 3–4 with the bar below the primary, and check the strip's bottom edge.
- **Expected:** the strip never overlaps the label or the bar. It moves on each change with no `/reload`.
- **Pass / Fail:** all five placements as described, with no Lua error.

### C-03: the offline perf runner on Forever (F-003)

Headless, so there is no in-client step. Confirm in the pre-flight that
`KA0S_KIT_CLIENT=forever lua tests/perf.lua` prints the `spellPollRanks` row and exits 0. For a
Forever in-client number, follow the performance section below.

### C-04: disabling stops the probe (F-004), *WoW Forever*

- **Setup:** `/kcd debug probe start`, which prints *probe started…*.
- **Steps:**
  1. Cast a few spells on a dummy. `/kcd debug probe status` shows the count growing.
  2. `/kcd disable`.
  3. `/kcd debug probe status`.
  4. Cast five spells. Target an enemy that is casting. Shift form if you are a druid.
  5. `/kcd debug probe status` again.
  6. `/kcd debug probe start`.
- **Expected:** step 3 says `probe: stopped`. The entry count is the same in steps 3 and 5. Step 6
  prints `probe not started: stood down`.
- **Pass / Fail:** pass only if the count is unchanged across step 4 and step 6 refuses.

### C-05: the probe's timers stay bounded (F-005, F-006), *WoW Forever*

- **Steps:** `/kcd debug probe start`. The timer list is not reachable from the client, so measure
  with `/run collectgarbage("collect"); print(collectgarbage("count"))` before and after 200 instant
  casts, then `/kcd debug probe stop`.
- **Expected:** memory does not climb steadily with the cast count.
- **Pass / Fail:** the difference is within noise (under about 50 KB) after a collect.

### C-06: the Spells page while disabled (F-007), *Retail*

- **Setup:** `/kcd disable`.
- **Steps:** enter combat, `/reload` in combat, and leave combat. Then `/etrace` and swap talents
  (or `/run C_ClassTalents.LoadConfig(...)` to a saved loadout).
- **Expected:** `/etrace` shows no `TRAIT_CONFIG_UPDATED` delivery to a KickCD handler. KickCD's
  Spells page still opens and draws.
- **Pass / Fail:** pass only if no KickCD receiver is listed for the three events.

### C-07: Units page naming (F-008), *both*

- **Steps:** follow PANEL-3 in `docs/smoke-tests.md` as rewritten.
- **Expected:** every page it names exists under that name in Settings → AddOns → Ka0s KickCD.
- **Pass / Fail:** you never have to hunt for a page.

### C-08: localized debug rows (F-009), *Retail*

- **Steps:** `/kcd debug`. `/kcd debug probe`.
- **Expected:** the same enUS wording as before, with no `nil` or key text showing.
- **Pass / Fail:** identical output, no errors.

### C-09: sim refusal when disabled (F-010), *Retail*

- **Steps:** `/kcd disable`, then `/kcd sim start`.
- **Expected:** one tagged refusal line naming `/kcd enable`, and no Lua error.
- **Pass / Fail:** as expected.

## Regression suite (*both*)

- `/reload` is clean. Log in to a fresh character: defaults populate and the skin picker appears
  once (when enabled).
- ADDON_LOADED → PLAYER_LOGIN → PLAYER_ENTERING_WORLD with no error.
- Enter and leave combat with the target and focus grids and cast bars visible. A kick goes on
  cooldown and the icon dims and counts down.
- `/kcd disable` then `/kcd enable`: the grids and bars come back as they were configured.
- Switch profile (AceDB) and back.
- Open every Settings page and toggle at least one option on each.
- **Cross-addon (in-client half):** with the roster's addons loaded, type each addon's root
  (`/kcd`, `/kickcd`, and the siblings' roots) and confirm each reaches its own addon. In Settings →
  AddOns, each addon appears exactly once and each multi-page addon's pages appear once each.

## Performance spot-checks (F-003)

On **WoW Forever**, run `/kcd perf` following the standard's two-arm capture protocol: the clean
arm first, then suspend as the second arm. Open the windows on the player's combat *state*. No
`/reload` between arms, and keep the same addon set. Read the `spellPoll` and `cdText` **bucket
figures**, not the frame-time delta. Record the capture as a frozen
`docs/perf-analysis/<YYYYMMDD-HHMMSS>/` bundle through `/dev-copilot:wow-perf-analysis`. The newest
committed capture (`20260909-014035`) predates the Forever port.

## Sign-off

| ID | Tested? | Pass/Fail | Notes |
|---|---|---|---|
| C-01 | | | |
| C-02 | | | |
| C-03 | | | |
| C-04 | | | |
| C-05 | | | |
| C-06 | | | |
| C-07 | | | |
| C-08 | | | |
| C-09 | | | |
