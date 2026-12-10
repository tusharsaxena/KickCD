# Capture — 20261210-120710

What the client printed, copied out of the debug console after `/kcd perf finish`. The report, the
run log and the dump line are unedited. The JSON record the summary was built from is beside it in
[`dump.json`](dump.json).

## The report

```
12:07:10 | [Perf] capture: 2026-12-10 12:05  (KickCD, schema 2, v1.5.0)
12:07:10 | [Perf] who:       Traxex-, level 48 Hunter Hunter
12:07:10 | [Perf] where:     Desolace
12:07:10 | [Perf] group:     solo
12:07:10 | [Perf] active:       38.7s    6634 frames   171.4 fps    5.83 ms/frame
12:07:10 | [Perf] suspended:    33.7s    6455 frames   191.6 fps    5.22 ms/frame
12:07:10 | [Perf] delta:                                                   +0.61 ms/frame
12:07:10 | [Perf]
12:07:10 | [Perf] bucket            calls   total ms       ms/s    max ms
12:07:10 | [Perf] spellPoll           735      77.30      1.998     0.284
12:07:10 | [Perf]   pollSpell        1470      69.34      1.792     0.194
12:07:10 | [Perf]   stateEmit           6       0.33      0.009     0.094
12:07:10 | [Perf]     spellState        6       0.29      0.008     0.087
12:07:10 | [Perf]       iconApply       12       0.26      0.007     0.059
12:07:10 | [Perf] cdText               44       5.57      0.144     0.226
12:07:10 | [Perf] glowGate              5       0.07      0.002     0.019
12:07:10 | [Perf] visibility            7       0.07      0.002     0.016
12:07:10 | [Perf] (buckets nest: pollSpell observed inside spellPoll, stateEmit observed inside spellPoll, spellState observed inside stateEmit, iconApply observed inside spellState — do not sum)
```

## The run log

The capture's provenance (`performance-§7`): both arms combat-gated, arm B genuinely suspended, no
`/reload` between them. Kept with the client's own `HH:MM:SS | [Tag]` prefixes. The run carried only
`[Perf]` lines; debug logging was off until after the run.

```
12:05:17 | [Perf] run started — 2026-12-10 12:05
12:05:17 | [Perf] who:       Traxex-, level 48 Hunter Hunter
12:05:17 | [Perf] where:     Desolace
12:05:17 | [Perf] group:     solo
12:05:17 | [Perf] perf run STARTED — 2026-12-10 12:05
12:05:18 | [Perf] experiment A armed (addon active) — waiting for combat
12:05:29 | [Perf] Experiment A RECORDING — combat started
12:06:08 | [Perf] Experiment A ENDED — 38.7s, 6634 frames, 171.4 fps
12:06:21 | [Perf] addon SUSPENDED — inert
12:06:21 | [Perf] experiment B armed (addon SUSPENDED) — waiting for combat
12:06:23 | [Perf] Experiment B RECORDING — combat started
12:06:57 | [Perf] Experiment B ENDED — 33.7s, 6455 frames, 191.6 fps
12:07:09 | [Perf] run finished — A 38.7s / 6634 frames, B 33.7s / 6455 frames
12:07:09 | [Perf] addon RESUMED — events and frames restored
12:07:09 | [Perf] perf run FINISHED — saved; `Report` or `Dump` in the panel to read it, `/reload` to flush it to SavedVariables
```

## The dump line

```
12:07:10 | [Perf] {"addon":"KickCD","buckets":{"cdText":{"calls":44,"maxMs":0.2257,"totalMs":5.5651},"glowGate":{"calls":5,"maxMs":0.0187,"totalMs":0.0700},"iconApply":{"calls":12,"maxMs":0.0595,"observedWithin":"spellState","totalMs":0.2608,"within":"spellState"},"pollSpell":{"calls":1470,"maxMs":0.1937,"observedWithin":"spellPoll","totalMs":69.3368,"within":"spellPoll"},"spellPoll":{"calls":735,"maxMs":0.2837,"totalMs":77.2968},"spellState":{"calls":6,"maxMs":0.0869,"observedWithin":"stateEmit","totalMs":0.2936,"within":"stateEmit"},"stateEmit":{"calls":6,"maxMs":0.0943,"observedWithin":"spellPoll","totalMs":0.3300,"within":"spellPoll"},"visibility":{"calls":7,"maxMs":0.0161,"totalMs":0.0710}},"context":{"character":"Traxex","class":"Hunter","group":"solo","level":48,"realm":"","spec":"Hunter","subZone":"","zone":"Desolace"},"fps":{"active":{"avgFps":171.4389,"frames":6634,"msPerFrame":5.8330,"seconds":38.6960},"deltaMsPerFrame":0.6136,"suspended":{"avgFps":191.5942,"frames":6455,"msPerFrame":5.2194,"seconds":33.6910}},"interface":16001,"label":"2026-12-10 12:05","schema":2,"source":"ingame","timestamp":1796884630,"version":"1.5.0"}
```
