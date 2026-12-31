# Debug coverage 2026-12-31, second pass: fix list

Four findings: three block a release (DC-1 to DC-3) and one does not. All apply to both clients. The newest audit
(`docs/audits/2026-12-31/`) lists none of them. No line in the log changes for DC-1 to DC-3, and no row changes the
counts of a normal session. Test names are proposals.

## Blocking

### DC-1: the icon list line builds its class and spec text with logging off

- **Id:** `DEBUG:unsafe:modules/IconGrid.lua:BuildActiveList`
- **Flow:** F4. **Where:** `modules/IconGrid.lua:400`, used at `:407` and `:418` only.
- **Rule:** debug-logging-§4 and §9, releasing-§2.B18. **Blocks:** yes (unsafe).
- **Why:** every icon list rebuild joins the class and the spec into a text that only the debug line reads. The rebuild
  runs for each unit on every spellbook, talent and list change. The cost is small, but the rule has no exception.
- **Before and after:** the line does not change: `[IconGrid] [target] list HUNTER/253: 6 icon(s) (...)`. The text is
  built only when logging is on.
- **Fires:** once per rebuild and unit; 200 joined strings per 100 spellbook events become none.
- **Test:** `tests/test_flow_traces.lua`, a rebuild with logging off builds no list text, and the line reads the same with
  logging on.

### DC-2: the watched spells rebuild collects its two id lists with logging off

- **Id:** `DEBUG:unsafe:modules/Cooldowns.lua:Rebuild`
- **Flow:** F2. **Where:** `modules/Cooldowns.lua:372`, filled at `:380` and `:400`, read by `_logRebuild` only.
- **Rule:** debug-logging-§9 (id lists are built only when logging is on), releasing-§2.B18. **Blocks:** yes (unsafe).
- **Why:** two tables are made and filled on every rebuild, then dropped at the gate.
- **Before and after:** the line does not change: `[Cooldowns] rebuild HUNTER(3) BEASTMASTERY(253): 6 watched (...); 0
  skipped ()`. The lists exist only when logging is on.
- **Fires:** once per rebuild; 200 tables per 100 spellbook events become none.
- **Test:** `tests/test_cooldowns.lua`, a rebuild with logging off hands the log no lists, and still watches the same
  spells.

### DC-3: sim mode turns its spell ids into text with logging off

- **Id:** `DEBUG:unsafe:modules/Sim.lua:Refusal`
- **Flow:** F19. **Where:** `modules/Sim.lua:260`, `:298`, `:350`.
- **Rule:** debug-logging-§4, releasing-§2.B18. **Blocks:** yes (unsafe).
- **Why:** the values are made text before the call reaches the gate. The sink does that itself. Only `:350` builds
  anything, two short texts per simulation; the other two are handed text already.
- **Before and after:** the lines do not change: `[Sim] world built: kick 57994, cc 192058`. The values go in as they
  are.
- **Fires:** once per simulation started, refused or ended by the real world.
- **Test:** `tests/test_sim_session.lua`, a start with logging off makes no text for the log, and the
  same line with logging on.

## Not blocking

### DC-4: a refused probe start or stop is not in the log

- **Id:** `DEBUG:missing:modules/Probe.lua:OnVerb`
- **Flow:** F22, minor: a tool for collecting client facts. **Where:** `modules/Probe.lua:510`, `:515`, `:526`.
- **Rule:** debug-logging-§8 (refusals name their guard). **Blocks:** no.
- **Why:** the reason is said in chat only. Every other `/kcd` refusal is in the log too.
- **Before:** nothing.
- **After:** `[Debug] /kcd probe start refused: already running`, in the shape the other verbs use. The `Cmd` tag is the
  library's alone.
- **Fires:** once per refused command. **Per session:** 0.
- **Test:** `tests/test_probe.lua`, a second start with logging on writes the line, and none with logging off.

## Already decided, not asked again

- **Two `(gcd)` lines per global cooldown** (`modules/Cooldowns.lua`). GitHub #15 decided to mark them and not to hide
  them.
- **The flows in `docs/debug.md`, *Not traced on purpose***, ruled on 2026-12-31.

## For LibKa0s

Nothing to ask.

## Side findings

- `docs/debug.md` gives the `timing` section's tag as `Timing`; the library writes `TIMING`. A one-word correction for
  the docs step.
