# Perf analysis — the in-game capture store

**In-game captures only.** A human runs `/kcd perf` in a live client and copies the result out; a
script cannot produce one, which is why this store exists at all (`performance-§8`). **Offline**
scenario runs come from `tests/perf.lua`, are driven by `tests/_kit/run-automated-tests.sh`, and live
in the bundle for the run that produced them, under [`../automated-tests/`](../automated-tests/).
The two harnesses answer different questions and their outputs are deliberately not merged: an
offline run says nothing about frame time, and an in-game capture says nothing about allocation.

See [docs/performance.md](../performance.md) for which paths are bracketed and why, and how to read
a report.

This directory is **standing and cumulative** rather than tied to one investigation, so captures
compare across addon versions. Bundles are committed as **evidence**: the raw capture outlives the
write-up that interprets it, and an interpretation without its record is an assertion
(`performance-§8`).

**The store holds three captures.** [`20260807-131311/`](20260807-131311/) — KickCD 1.2.1, a solo world
fight in Silvermoon City — is the first committed bundle, and it is what makes the nesting decisions
in `core/PerfSetup.lua` citable against a real record rather than the early uncommitted capture they
were originally taken off. [`20260909-014035/`](20260909-014035/) is the second, on the same addon
version but a different class, zone and group size, so the pair compares only on the `ms/s` and
call-ratio figures that survive a change of combat duration — and even those carry a confound the
second bundle's `ANALYSIS.md` names, because the debug console was on for the first run and off for
the second. [`20261210-120710/`](20261210-120710/) is the third and the first on **WoW Forever**
(interface 16001) and on 1.5.0: the first capture of the KickCD#9 emit contract, the first with all
four nesting links observed, and the first in which a declared bucket (`castEvent`, `castTick`,
`rebuildEmit`) never fired. Its comparison with the 1.2.1 Retail captures is weak by construction
(client, version, class and group all changed), and there is still no Retail capture on current
code. Forever arms run about 30–40 s, half the 60–80 s the frame-time floor was calibrated on, so a
Forever delta is read against a wider, unmeasured floor.

## Bundle naming

```
docs/perf-analysis/<YYYYMMDD-HHMMSS>/
```

One directory per capture. The stamp is **local time**, rendered from the record's own `timestamp`
field (epoch seconds) — **when the capture happened**, not when it was written up, so a run analyzed
a week later still sorts against its neighbors. A bundle is never renamed to match a later
convention; a frozen directory stays as it was written.

A stamp that had to be reconstructed (a record with no usable `timestamp`) is said to be one, in that
bundle's `ANALYSIS.md`.

## The three artifacts

Each bundle carries exactly three files, and nothing else:

| File | What it is |
|---|---|
| `report.md` | The human-readable report the client printed, plus the run's lifecycle log lines (`run started`, `armed`, `RECORDING`, `ENDED`, `SUSPENDED`, `RESUMED`) |
| `dump.json` | The schema-2 JSON record, committed **verbatim** |
| `ANALYSIS.md` | The write-up, following the uniform prompt in the root `PERF_ANALYSIS.md` playbook |

The lifecycle lines are kept on purpose: they are the capture's provenance. They are how a later
reader confirms that both arms were combat-gated, that arm B really was suspended, and that no
`/reload` landed between the arms — the three conditions `performance-§7` puts on a comparable pair,
none of which the report itself records.

**`dump.json` is the emitted line byte for byte** — one line, keys as sorted, figures as encoded. Not
pretty-printed, not re-keyed, not rounded, not stripped of a field that looks wrong. The library
emits sorted keys precisely so two records diff cleanly, and the encoder's quirks are part of the
record's identity. Read it with `jq`; never write it with one.

Bundles are **frozen once written** and are **never pruned**. If a reading turns out to be wrong, the
*next* capture's `ANALYSIS.md` says so — the frozen one is not corrected.

## Schema

One shape for both sources, so a single reader handles either. `schema` is the version stamp;
KickCD emits **schema 2** — `LibKa0s-Perf-1.0`'s own, defined and versioned in the library, not here.
Full field-by-field contract:
[LibKa0s docs/record-schema.md](https://github.com/tusharsaxena/LibKa0s/blob/master/docs/record-schema.md).
The sketch below is for orientation; that document is the source of truth.

```jsonc
{
  "schema": 2,
  "addon": "KickCD",
  "source": "ingame",           // or "offline" for a tests/perf.lua record
  "version": "1.2.1",           // addon version, read from the TOC manifest
  "interface": 0,               // the CLIENT's build TOC — see the field note below
  "timestamp": 1785110400,      // epoch seconds — the bundle's directory stamp comes from here
  "label": "dummy-mm-hunter",

  // Who / where / what, stamped once at the start of an in-game run. Absent offline.
  "context": { "character": "...", "realm": "...", "level": 80,
               "class": "Hunter", "spec": "Marksmanship",
               "zone": "...", "subZone": "...", "group": "solo" },

  // Per-bucket totals. In-game buckets are the probe's brackets; offline buckets are the
  // runner's scenarios. In-game buckets MAY NEST — see `within`. Never sum a parent with
  // its children. Offline buckets never nest: each scenario is driven directly and times
  // only its own loop, so a missing `within` there means exactly that.
  "buckets": {
    "spellPoll": { "calls": 000, "totalMs": 0.0, "maxMs": 0.0 },
    "pollSpell": { "calls": 000, "totalMs": 0.0, "maxMs": 0.0, "within": "spellPoll" },
    "iconApply": { "calls": 000, "totalMs": 0.0, "maxMs": 0.0, "within": "spellState",
                   "apiPerIter": 0.0, "bytesPerIter": 0.0 }     // last two: offline only
  },

  // Frame sampling. Offline runs carry the fixed zeroed shape (no frames to sample).
  "fps": {
    "active":    { "seconds": 0, "frames": 0, "avgFps": 0, "msPerFrame": 0 },
    "suspended": { "seconds": 0, "frames": 0, "avgFps": 0, "msPerFrame": 0 },
    "deltaMsPerFrame": 0
  },

  "watched": 6,        // offline only — how many spells the poll scenario walked
  "failures": []       // offline only — assertion failures, empty on a clean run
}
```

Every number in that block is zeroed on purpose: it is a **shape**, not a capture. Nothing in this
file is citable evidence until a real bundle sits beside it.

Object keys are emitted in sorted order so two records diff cleanly.

One encoding wart worth knowing: Lua has a single table type, so an **empty** list and an empty map
are indistinguishable to the encoder and both come out as `{}`. A run with no failures therefore
emits `"failures": {}`, not `[]`. Non-empty lists encode as proper arrays.

## Field notes

- **`fps.deltaMsPerFrame`** is the number the in-game harness exists to produce: the per-frame cost
  of the addon being active, with load order and shared-frame ownership held fixed by *suspend*
  rather than by disabling the addon. It has a resolution floor of roughly ±0.3 ms/frame on a 60–80 s
  A/B, so treat anything below about 0.5 ms/frame as **unresolved**, not as zero, and read the bucket
  figures instead. It reads `0` unless **both** arms were sampled — with one arm empty a subtraction
  would report the whole frame time as the addon's cost.
- **`buckets[*].totalMs`** is Lua execution time only.
- **`buckets[*].bytesPerIter`** (offline) is garbage produced per iteration, isolated by a full
  collect either side. Allocation in a path running at combat frequency matters more than wall time.
- **`interface`** is the **client's** build TOC number, from `GetBuildInfo`'s fourth return — not the
  addon's `## Interface` line. It used to read `0`: `GetAddOnMetadata` does not expose the `Interface`
  TOC field, so the old lookup returned nil and every record stamped 0. `LibKa0s-Perf-1.0` minor 5
  fixed that, and `tests/test_perfsetup.lua` pins it (*the record stamps a real client interface version, never 0*), so an in-game record from the vendored copy
  stamps a real build. **A capture reading `interface: 0` is either offline** (no client involved —
  `tests/perf.lua`'s record hardcodes `interface = 0`) **or was taken against a lib older than Perf 5**, and that is
  worth saying in its `ANALYSIS.md`.
- **Frame limiters are not recorded**, and a pinned client produces an unusable delta the record
  cannot flag. Judge that from the arms: two arms at the same frame time, or at a round one like
  8.33 ms, means the client was capped.

### KickCD observes all four of its nesting links

Worth knowing **before** you read a KickCD report, because it changes what its nested lines mean.

Containment is supplied at the recording call — `Perf.Note(key, ms, parentKey)` — and the library
only reports a parent as *observed* when that third argument was passed. KickCD declares eleven buckets
(the `buckets` list of `core/PerfSetup.lua`'s `NS.Perf = lib:New` descriptor). Four declare a parent, and all four pass one:

| Bucket | Declared within | Call site | Parent passed |
|---|---|---|---|
| `spellPoll` | — | `modules/Cooldowns.lua`, `Cooldowns:Refresh` | — |
| `pollSpell` | `spellPoll` | `modules/Cooldowns.lua`, `Cooldowns:PollSpell` (both exits) | When the caller hands one: `Cooldowns:Refresh` polls with `"spellPoll"`, the rebuild poll in `Cooldowns:Rebuild` with none |
| `stateEmit` | `spellPoll` | `modules/Cooldowns.lua`, `emitState` | Yes, `"spellPoll"` |
| `spellState` | `stateEmit` | `modules/IconGrid.lua`, `IconGrid:OnSpellState` | Yes: `"stateEmit"`, or `"rebuildEmit"` when the payload carries `rebuild = true` |
| `iconApply` | `spellState` | `modules/IconGrid_Render.lua`, `Icon:Apply` | When the caller hands one: `IconGrid:OnSpellState` passes `"spellState"`; the other two callers (`seedIcon` in `modules/IconGrid.lua`, `Icon:ApplyTextConfig` in `modules/IconGrid_Render.lua`) run under no bracket and pass none |
| `cdText` | — | `modules/IconGrid_Ticker.lua`, `_tickAllCdIcons` (both exits) | — |
| `castEvent` | — | `modules/IconGrid_Visibility.lua`, `IconGrid:OnUnitCastEvent` | — |
| `glowGate` | — | `modules/IconGrid_Visibility.lua`, `IconGrid:RefreshAllGlows` (both exits) | — |
| `visibility` | — | `modules/IconGrid_Visibility.lua`, `IconGrid:RefreshVisibility` | — |
| `castTick` | — | `modules/Castbar.lua`, `onUpdate` (both exits) | — |
| `rebuildEmit` | — | `modules/Cooldowns.lua`, `Cooldowns:Rebuild` | — |

So `observedWithin` is populated for `pollSpell`, `stateEmit`, `spellState` and `iconApply`.
`spellState` names whichever publish it ran inside, so a capture that saw a `Cooldowns:Rebuild`
reports it as observed inside more than one parent rather than claiming `stateEmit` for every call
([performance.md](../performance.md#the-buckets)).

The parent keys were threaded through in commit `70b17b1`, after the `20260909-014035` capture. A
capture taken before it has no observed containment at all, and every nested line in its report
reads *not observed*. A capture taken before commit `3ae30cf`
(KC-14) observes the other three links but still reports `spellState` within `stateEmit` as *not observed*.
`20261210-120710` is the first bundle in the store taken after both commits, and it reports all four
links as observed.

## How a capture is taken

In the client, on a **repeatable** fight — a training dummy with a fixed rotation, not a raid pull —
holding zone, group state and the loaded addon set fixed:

```
/kcd perf start [label]     # label says what was measured: dummy-mm-hunter, raid-nerubar-p2
/kcd perf measure a         # arm A: addon active. Pull; the arm records only while combat is up
/kcd perf measure b         # arm B: addon suspended. Fight the same fight
/kcd perf finish
/kcd perf report            # the summary a human reads
/kcd perf dump              # one line of JSON — the record the summary is built from
```

Then press **Copy** on the debug-log window (`Ctrl+C`, `Esc`). One paste carries the report, the dump
and the run's lifecycle lines — all three artifacts' raw material. `/kcd` is the addon's slash
command; `/kickcd` is the long form and works identically.

The same record is also on disk after a `/reload`, in the `KickCDPerfDB` global — a ring of the last
10 runs — inside the addon's SavedVariables file:

```
_retail_/WTF/Account/<ACCOUNT>/SavedVariables/KickCD.lua
```

Note the filename: WoW names the file after the **addon**, not after the saved-variable globals it
declares, so both `KickCDDB` and `KickCDPerfDB` live in `KickCD.lua`. `/reload` (or a clean logout)
is what flushes a finished run to disk.

The perf ring is deliberately a separate top-level global rather than part of the AceDB tree, so it
is never cloned by "copy profile", wiped by "reset profile", or swapped out by a profile switch —
see [schema.md](../schema.md).

## Capture index

One row per bundle, newest last.

| Bundle | Addon version | Label | What it measured |
|---|---|---|---|
| [`20260807-131311`](20260807-131311/) | 1.2.1 | `2026-08-07 13:09` | Solo world combat, level 90 Destruction Warlock, Silvermoon City — Falconwing Square. 4 watched spells, target + focus grids both live. All eight buckets fired; accounted cost 6.30–12.99 ms/s of combat (a range, because nesting is declared but not observed). Frame-time delta −0.17 ms/frame — **unresolved and sign-backwards**; arms unequal (25.7 s vs 39.7 s) and not the same fight. |
| [`20260909-014035`](20260909-014035/) | 1.2.1 | `2026-09-09 01:36` | Party-of-five combat at Nexus-Point Xenas, level 90 Protection Paladin. 3 watched spells, target + focus grids both live, debug console OFF. All eight buckets fired; accounted cost 3.67 ms/s of combat (top-level buckets; the three nested totals are contained in `spellPoll` if the declared tree is real, and nothing in the record verifies it). Frame-time delta +0.04 ms/frame — **unresolved**, about a seventh of the instrument's floor. One `spellPoll` pass hit 9.64 ms, 5.5× the previous capture's worst and unattributed by any child bucket. |
| [`20261210-120710`](20261210-120710/) | 1.5.0 | `2026-12-10 12:05` | First capture on **WoW Forever** (interface 16001) and the first of the KickCD#9 emit contract. Solo level-48 hunter, Desolace, 38.7 s active arm, 2 watched spells, target + focus grids shown all arm (`visibility=always`, per post-run diagnostics). Accounted cost **2.145 ms/s** (four roots; all four nesting links observed, sum exact), 84% of it `PollSpell`; 0.0082 emits per poll pass against 1.963 in 1.2.1. **`castEvent`, `castTick` and `rebuildEmit` never fired**: the cast path is unmeasured on Forever. Delta +0.61 ms/frame, about 49 times the bucket total on ~35 s arms: **not attributable** to the addon. |
