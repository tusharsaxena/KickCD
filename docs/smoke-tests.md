# Smoke tests — Ka0s KickCD

These are the in-client checks the headless suite cannot make: real frames drawing, real casts and
cooldowns, 12.0 secret values in combat, real taint, real SavedVariables files. Run them before a
release, after a LibKa0s re-vendor or an `## Interface` bump, and before claiming a non-trivial change
works. Start from a clean `/reload` (`/console reloadui`) and turn logging on (`/kcd debug on`) only
where a check says so. Each check says what to do and what must happen; anything that does not match
is a bug, not a tolerance. Record the outcome on the check's `Result:` line (pass, or what you saw
instead). IDs are `<THEME>-<n>` and stay stable: a new check takes the next free number in its theme,
and a retired one leaves its number unused.

## Index

**Which client.** KickCD ships on Retail and WoW Forever from one codebase (the WoW Forever port,
Ka0sAddonsCommonTasks `docs/2026-11-23-MULTIMETERS_KICKCD_FOREVER_PORT/`). The Index's **Client**
column names the client each theme runs on: `both` means run its checks on each client and record
each client's result on its own `Result:` line, and `WoW Forever` means that client alone. A check of
a Retail-only feature inside a `both` theme is listed in FOREVER-12 and runs on Retail only; every
check in the WoW Forever theme names its client (`Client: Retail.`, `Client: WoW Forever.` or
`Client: both.`). The checks written before the port were run on Retail.

| ID range | Theme | Client | What it covers |
|---|---|---|---|
| INSTALL-1 – 14 | Install, load and the launcher | both | First login, the store on disk, `/reload`, the schema validator, the two shape migrations, the minimap button and broker plugin |
| SLASH-1 – 14, 25 | Slash commands | both | Bare `/kcd`, help, `list` / `get` / `set` / `reset` / `resetall`, value gates and clamps, verbs while disabled, the `debug` and `spells` sub-help rows (15 – 24 retired into SIM), feature verbs during a performance capture |
| PANEL-1 – 41 | Settings panel | both | The tree, the Units page's band, rail and tabs, panel and slash sync, Defaults and Reset all, media dropdowns, the minimap checkbox, raw locale keys, the descriptor's folder name, item 020's layout on every page (31 – 36), the Spells band in the library's List group (40), the dependent rows' Needs tails (41) |
| PROFILE-1 – 14 | Profiles | both | The Profiles page, switches, copies and resets, their debug lines, the `/kcd profile` verb |
| STATE-1 – 15 | Enable, lock and visibility | both | The master switch and stand-down, lock and drag, `resetposition`, the four visibility modes |
| COMBAT-1 – 12 | Combat | both | Settings refusals and the combat cover, debug dumps and diagnostics in combat, the protected-interrupt taint pass, a confirmation popup's Yes refused in combat |
| GRID-1 – 28 | Icon grid | both | Layout, cooldown swipe and text, GCD suppression, ready glow, render gating, the charges badge, the ticker owning time, the strip's tooltip above it, the icon tooltip beside the display, the any-cast glow on a friendly caster, the per-style glow knobs and their clamp, the glow through LibKa0s-Glow-1.0, the icon tooltip following its growth through the library, the grid strip placed by the library's place spec |
| CAST-1 – 24 | Cast bar | both | A cast on the bar, auto-size, per-state colors, anchor modes, the drag strip, two bars at once, empowered casts, the strip's tooltip above it, flipping below at the screen's top, the primary anchor on an empty grid (17 – 18 retired into SIM), the class colors in the preview and after a swap, the bar strip placed by the library's place spec |
| FOCUS-1 – 19 | Focus tracking | both | The second instance, independent gating, link, unlink, copy styling, per-unit alpha and tint |
| LABEL-1 – 18 | Text label | both | Every label control, visibility follow, the drag strip clearing the label, rapid changes, the class color in the preview and after a target or focus swap, a large font growing away from the grid |
| SPELLS-1 – 34 | Spell lists | both | Spec, talent and pet rebuilds, the Spells page and `/kcd spells`, resets, racials, the two ids the 2026-11-15 seed check corrected, the lists the owner's 2026-12-31 seed rulings changed, WoW Forever's default lists, its ranks as one row, Feral Charge's forms an existing Forever profile's seed, the Forever add gate, the Forever Spells page and words, and items on the list (the Spells page's Item type, the cooldown on the grid while carried or worn, `/kcd spells` with `item:<id>`, secret values in combat) |
| SIM-1 – 35 | Simulator | both | `/kcd sim`: the duration probe, the party of sample characters, refusals, the four scenarios, the docked sim strip on the grids and a free cast bar, auto-stops, destructive refusals, stand-down, diagnostics, the step panel pinned up for the session, target and focus casting together, the step delay slider, a slow pace keeping the story, the Master controls Sim mode box, the box ticked while the step panel is open or a sim runs, every start path showing the step panel, the party read from the library alone, the sim strip docked on the hidden drag strip, the spell-list resets refusing during a session, a pushed-back cast, no real name in test or sim mode, your item in the `item` scenario, your real items after the stop, the sim strip over a large label, a session under live fades, a stop mid-cast taking the cast bar with it, the item count moving, the cast bar hold, a friendly caster and a kick you cannot use, an empowered cast (Retail) |
| DIAG-1 – 56 | Debug and diagnostics | both | `/kcd debug` subcommands, the report verbs in the console with one chat pointer, the traces, the console and its chrome, the perf panel, `/kcd diagnostics`, resizing the console, copy window and perf panel, the console's Diagnostics link, diagnostics turning logging on, the library's own Slash and Lifecycle lines, state lines at enable, Clear re-arming the gates, the interrupt dump's secret sentinel, no line under any window title, the library windows' header band, their settings marks opening KickCD's panel, the perf report's client line, the console folding to its title bar |
| DEGRADED-1 – 17 | Library-absent install | both | `libs/LibKa0s` renamed aside: fallbacks, refusals, the shared cause clause, restore, plain sub-help rows, the interrupt dump's sentinel, the HUD on its stored picks, the reports in chat |
| SKIN-1 – 50 | Skins | both | The skinning rollout: Ka0s Default's one HUD change (O2), the one-time reset per profile, the Skin tab, each skin live on the HUD, the "Use the skin's ..." boxes, the settings pages and tool surfaces on the skin, the font and texture overrides, Ignore fonts (the HUD included), EllesmereUI on and off, the copy, profiles, combat, the first-run skin picker and its preview, Apply, gear, stand-down, combat and cross-addon queue, then LibKa0s v1.82.0: the Font outline, From skin flags and their one-time step, `/kcd skin`, HUD and window width parity, picked HUD fonts kept off the skin, a stored pick of the deleted Friz, the skin list closing on an outside press, the Spells page's icons cropped and edged, the round 6 picker copy and its unlock eye, the Font shadow row following its skin box, the charges badge's shadow |
| FADE-1 – 13 | [Fade](#fade) | both | The General page's Window tab, the icon grids and cast bars fading in and out, a reversal by a second toggle, 0 s and the switch off, the interruptible-only mode's mask, the library's windows on KickCD's settings, a stand-down, Tool window scale, the default a composed row's tooltip says, the windows the scale tooltip names |
| PL-1 – 13 | [Frame budgets](#frame-budgets-2026-12-20) | both | The Spells page drawing only what moved (in-place edits, list changes, the Type pick, the known marks, a kept tree, the re-seed on close, an item name healed on show), the `[TIMING]` lines and the diagnostics `timing` section, the first-run skin picker waiting for idle after login and for the frame after combat; review fixes: an item's carried mark and the add box's suggestions after a hide, and `/kcd skin` left up by the idle start |
| IR-1 – 7 | [Icon crop and the pooled Spells list](#icon-crop-and-the-pooled-spells-list-2026-12-22) | both | Game icon art cropped 0.08 through LibKa0s (cast bar, icon grid, Spells rows, spec picker), the Icon zoom floor and its 0.08 slider minimum, the Spells rows on the pooled reorder list (drag, list changes, a full redraw, a drag over a hide), the library windows' titles unclipped |
| SCOV-1 – 15 | [Settings coverage](#settings-coverage-2026-12-24) | both | The settings the 2026-12-24 coverage run built, each at a new path whose default draws what KickCD drew before |
| SREV-1 – 10 | [Settings review](#settings-review-2026-12-25) | both | The 2026-12-25 settings review: the Simulator tab folded into General > Advanced, dependent rows grayed while their parent is off, the reworded labels and tooltips |
| SREV-11 – 13 | [Settings review of 2026-12-30](#settings-review-2026-12-30) | both | The Auto cast frequency sliders reaching their default, the reworded Cast bar > General and Text label > Placement rows |
| SREV-14 | [Settings review of 2026-12-31](#settings-review-2026-12-31) | both | The Ready glow rows saying which glow trigger they need |
| GLYPH-1 | [Help glyph](#help-glyph-2026-11-27) | both | The drag strips' **?** help mark drawn as the Phosphor glyph |
| WT-1 | [Window titles](#window-titles-2026-12-18) | both | Window title bars reading the addon's name without the brand word |
| REL-LOAD-1 | [Release load check](#release-load-check) | both | The release build loading clean on each client (`releasing-§2.B7`) |
| LAYER-1 – 9 | Frame layering | both | Icon text over the swipe, border and glow, the cast bar's spark and text over its border, the cast bar over its grid, the label over the bar it is attached to, the drag strips on top (7 retired with the sim strip), the tool windows raising on click, the icon tooltip |
| LOC-1 – 7 | Non-English client | both | Spec seeding and resolution on a non-English client, the spec-key upgrade, the cast-bar name cap counted in characters |
| FOREVER-1 – 16 | [WoW Forever](#wow-forever) | WoW Forever | The port on the WoW Forever client: the install and its listing, the class lists, casts and the interrupt flag, focus, ranks and Feral Charge, the global cooldown, the absences (the Cooldown Manager gate, empowered casts, charges, Mythic+), the simulator, the probe session, the `both` checks on Forever, then the Retail regression checks (ruling R8) and the Retail-only features still present |

## Before you start

- Error display on: BugSack / BugGrabber, or `/console scriptErrors 1`. A clean run means no Lua error
  at any point, and every check assumes it.
- **Chat banner.** Every line the addon prints starts with a cyan `[KCD]`. A doubled `[KCD][KCD]`, or
  a line with no banner, fails whichever check printed it.
- **A hostile caster** is a dummy or world mob that casts or channels an interruptible spell on demand
  (Stockades casters, Plaguefall trash). **In combat** means `PLAYER_REGEN_DISABLED` has fired;
  auto-attacking a dummy is enough.
- Characters: one with two specs and a talent choice node that swaps an interrupt-adjacent spell, a
  Hunter (SPELLS-4), a Tauren, Highmountain Tauren, Pandaren or Kul Tiran (SPELLS-16), a Nightborne (SPELLS-34), and
  a class with an off-GCD interrupt plus an on-GCD crowd control (Warrior Pummel
  and Intimidating Shout) for GRID.
- An Evoker to duel for CAST-14 (a duel partner counts as hostile).
- Other addons: a second Ka0s addon with a debug console (DIAG-20, DIAG-36), AbsorbTracker and
  ConsumableMaster (DEGRADED-7), a media addon such as SharedMedia (PANEL-19 – 22), and Titan Panel,
  Bazooka or ElvUI's data texts (INSTALL-14, PANEL-26).
- Back up `WTF/Account/<ACCOUNT>/SavedVariables/KickCD.lua` before INSTALL-1, INSTALL-7, INSTALL-9
  and LOC-6: each deletes or edits it.
- A frFR (or other non-English) client for LOC.
- For SKIN: a **full client start** (not `/reload`) after installing this build, because the client
  loads new font and texture files only at start and a `/reload` leaves the skins' faces as fallback
  squares and their bars blank. SKIN-1 and SKIN-2 need a `KickCDDB` saved by an earlier build (back it
  up); SKIN-15 – 17 need EllesmereUI; SKIN-18 and SKIN-27 a second Ka0s addon that uses skins (Ka0s
  Loot History, or the Ka0s Skin Tester).
- For DEGRADED, first `/kcd set units.target.castbar.anchorMode FREE` (DEGRADED-12 needs it, and nothing
  can change it once the library is gone), then rename `Interface/AddOns/KickCD/libs/LibKa0s` to
  `libs/LibKa0s_off` and `/reload`; DEGRADED-13 renames it back. A folder left renamed ships a silently degraded addon.

Which checks to run for a partial change:

- **The fade, or `core/FadeSetup.lua`, or a show or hide of a grid or cast bar:** FADE-1 – 12.
- **Border dropdown, or `settings/OptionsSetup.lua`'s live wiring:** PANEL-19, PANEL-23, PANEL-30 and
  PANEL-39.
- **LibKa0s re-vendor, or a seam file** (`core/CoreSetup.lua`, `core/DebugLogSetup.lua`,
  `core/PerfSetup.lua`, `core/MediaSetup.lua`, `settings/OptionsSetup.lua`, `settings/Slash.lua`):
  DEGRADED; PANEL-3, PANEL-8 – 16 and PANEL-19 – 28; SLASH-3 – 6; DIAG-1 – 6 and DIAG-16 – 40;
  COMBAT-6 – 9 and COMBAT-11; CAST-6 – 12 and CAST-15; LABEL-2, LABEL-6 and LABEL-13 – 14; GRID-13 – 14
  and GRID-17;
  SPELLS-13; STATE-7; INSTALL-10 – 14. The panel, the console, the strips and the window edge are what
  the library draws, and a re-vendor can change them with no addon file touched.
- **Hot paths** (`Cooldowns.lua`, `IconGrid*.lua`, `Castbar*.lua`, the secret-value gates):
  INSTALL-1 – 5, SLASH-1 – 2, PANEL-1, GRID, CAST-5, COMBAT-8 – 10, STATE-11 – 15. The cast bar's
  `OnUpdate` install (`EnsureFrame`, `Start`, `Stop`) also needs CAST-13, the only check that drives two
  units at once.
- **Settings or schema:** PANEL, SLASH-3 – 11, INSTALL-6, LABEL-2, LABEL-6, GRID-13, SPELLS-13 and
  STATE-10. A new schema row also needs the reset paths (PANEL-17 – 18, PANEL-29, SLASH-7 – 11, SPELLS-11 – 12
  and DIAG-8).
- **Spell lists or `core/Database.lua`:** SPELLS, PROFILE-1 – 6; a shape change (`DEFAULT_PROFILE`, a
  migration) also INSTALL-7 – 8, and INSTALL-9 if it touches `units.<unit>.label`.
- **Target and focus:** FOCUS, STATE-4, PANEL-11, PANEL-13 and COMBAT-5, plus GRID-1 – 3, CAST-1 – 5,
  CAST-8 and SLASH-4 on each unit if the change touches layout or cast-bar internals both instances
  share. Anything touching per-unit derived state (the icon curves, the cast bar's structure
  signature) needs FOCUS-16 – 19, the only checks that catch one unit inheriting the other's resolved
  appearance.
- **Text label:** LABEL and FOCUS-6, and INSTALL-9 if `label.style`'s shape or defaults moved.
- **The printer (`NS.Util.print` or `core/CoreSetup.lua`):** DEGRADED-6 and DEGRADED-11, then
  DIAG-1 – 6, DIAG-28 and COMBAT-7 – 9. DEGRADED-11 is the only check that runs a call site on the
  library-less load.
- **Debug console** (the window, its subcommands, the scrollbar and line counter, the title-bar art):
  DIAG-1 – 6, DIAG-16 – 25, DIAG-28, DIAG-34 – 37, DIAG-39, DIAG-51, COMBAT-7 – 9 and PANEL-25.
- **Diagnostics** (`modules/Diagnostics.lua`, the descriptor's `diagnostics` or `brandName`, a seam a
  section reads through, or a chat dump a section reuses): DIAG-27 – 33, DIAG-39 – 40, DIAG-17, COMBAT-11, GRID-14,
  DEGRADED-9, then DIAG-1 – 6 and COMBAT-7 – 9.
- **Perf descriptor or panel** (`core/PerfSetup.lua`): DIAG-23 – 24 and DIAG-38, then DIAG-21 – 26
  and PANEL-25. DIAG-23 is the only place the panel's close is checked against what is drawn.
- **Media seam** (`core/MediaSetup.lua`, `core/Constants.lua`'s `FONT_MONO`, the `NS.MakeCloseButton`
  wrapper, the DebugLog descriptor): DIAG-21 – 25 and PANEL-25, then DIAG-16 – 20. The tests pin what
  is passed; these are the only look at what is drawn.
- **Launcher, logo or `## IconTexture`** (and a re-vendor that moves `Launcher.lua`): INSTALL-10 – 14,
  STATE-5, STATE-9, PANEL-26 – 27, PROFILE-8, SLASH-12 – 13, DIAG-48 (the library windows' gears open
  the opener the launcher registers). A wrong TGA format draws nothing and
  raises nothing, so no gate reports it.
- **The Units page** (key `grid`) (`settings/Grid.lua`, `settings/Panel_Render.lua`, the three entry files):
  PANEL-1 – 13, PANEL-17, PANEL-29, FOCUS-6 – 7, COMBAT-4 and SLASH-9.
- **Skins** (`core/SkinSetup.lua`, an `NS.Skin` / `NS.SkinResolve` / `NS.SkinColor` call site, a
  "Use the skin's ..." companion, `Database:MigrateHudSkin`, an `owner` handed to a LibKa0s factory, or
  a re-vendor that moves `libs/LibKa0s/Skin*.lua`, `OptionsAppearance.lua` or `OptionsSkinPicker.lua`):
  SKIN, then DIAG-20, DEGRADED-16, PANEL-31, PANEL-33 – 35 and LAYER-1.
- **A release or a TOC bump:** everything.

## INSTALL

- **INSTALL-1. Clean first login.** Quit WoW, delete `KickCD.lua` (and `KickCD.lua.bak`) from
  SavedVariables, confirm the character-select AddOns list shows **Ka0s KickCD** enabled, and log in →
  zero Lua errors. Result: pass (owner-marked 2026-10-10)
- **INSTALL-2. The grid seeds itself.** On that login (a fresh profile starts unlocked, so the grid
  shows) → the icon grid holds the current spec's default spells, only ones the character can cast.
  Result: pass (owner-marked 2026-10-10)
- **INSTALL-3. The store on disk.** `/reload`, then open `KickCD.lua` → `profileKeys`,
  `profiles.Default` and a seeded `spells[CLASS][specID]` block for the current spec, the spec key a
  **number** (`[262]`), never a spec name. Result: pass (owner-marked 2026-10-10)
- **INSTALL-4. An alt seeds its own spec.** Log in on a character of another class and spec → its spec's
  spells are seeded with no error. Result: pass (owner-marked 2026-10-10)
- **INSTALL-5. Settings survive `/reload`.** `/kcd unlock`, `/kcd set units.target.icons.primarySize 50`,
  `/kcd set units.target.castbar.interruptible.barColor 0.2 0.8 0.2 1`, drag the grid somewhere new,
  `/kcd lock`, `/reload` → no error; the grid is where you left it; `/kcd get locked` → `true`;
  `/kcd get units.target.icons.primarySize` → `50 px`; `/kcd get` on the bar color →
  `{0.20, 0.80, 0.20, 1.00}`. Result: pass (owner-marked 2026-10-10)
- **INSTALL-6. The schema validator is silent.** Quit fully (not `/reload`) and log in, watching chat →
  no `schema error` line. The validator (`Store.Validate`, run at panel register) prints one for a
  malformed row or a stored path the defaults cannot resolve; any line means a schema change shipped
  broken. Result: pass (owner-marked 2026-10-10)
- **INSTALL-7. The legacy unit fold.** Quit. Edit `KickCD.lua` so the active profile has top-level
  `icons`, `castbar` and `anchors` tables with a non-default `icons.primarySize`, a moved
  `anchors.icons` and a custom color, no `units` table, and `global.schemaVersion` set to `1` or
  removed. Log in → no error; the grid sits at the same place with the same look;
  `/kcd get units.target.icons.primarySize` and `/kcd get units.target.icons.cooldownTint` return your
  values, not the defaults. `/reload` and reopen the file → the top-level tables are gone,
  `units.target.{icons,castbar,anchors}` hold your values, and `global.schemaVersion` is `5` (one
  login runs every step from v1). Result: pass (owner-marked 2026-10-10)
- **INSTALL-8. The fold runs once, and Focus arrives fresh.** After INSTALL-7, `/reload` again →
  nothing moves and nothing errors. `units.focus` exists with its own defaults (`enabled = true`,
  `link = true`); the fold touched only Target. Result: pass (owner-marked 2026-10-10)
- **INSTALL-9. The label style backfill.** Quit. Edit `KickCD.lua` so `units.target.label` and
  `units.focus.label` hold only `show` and `text` (no `style`); leave `schemaVersion` alone, since this
  step is shape-driven. Log in → no error; `/kcd get units.target.label.style.font` answers and Grid →
  Text Label shows sane values; a label that was shown looks the same as before; `show` and `text` are
  as you wrote them. `/reload` and reopen the file → both units have a `style` equal to
  `LABELSTYLE_DEFAULT` in `defaults/Profile.lua`. A second `/reload` rewrites nothing. Result: pass (owner-marked 2026-10-10)
- **INSTALL-10. The minimap button draws the logo.** Look at the minimap ring → a round button wearing
  the KickCD logo, not a Blizzard ability icon and not an empty or black square (the TGA-format
  failure: `media/logos/kickcd.logo.128.tga` must be image type 2 at 32 bpp). The AddOns list shows the
  same logo beside Ka0s KickCD. Result: pass (owner-marked 2026-10-10)
- **INSTALL-11. The button's tooltip.** Hover it → `Ka0s KickCD  v<version>`, `Enabled: Yes`,
  `Locked: Yes` or `No`, `Left-click: Open settings`, `Right-click: Options menu`, and no `Test mode`
  line. Result: pass (owner-marked 2026-10-10)
- **INSTALL-12. Left-click.** Left-click the button → the settings panel opens on its landing page,
  and the lock does not change. Result: pass (owner-marked 2026-10-10)
- **INSTALL-13. The button remembers where it sits.** Drag it a quarter of the way round the ring,
  `/reload` → it comes back where you left it. Result: pass (owner-marked 2026-10-10)
- **INSTALL-14. Broker displays.** In Titan Panel, Bazooka or ElvUI's data texts add Ka0s KickCD → the
  row wears the same logo, left-click opens the panel, right-click opens the same two-entry menu, and
  the row has no value cell (it is a launcher, not a data source). Result: pass (owner-marked 2026-10-10)

## SLASH

- **SLASH-1. Bare `/kcd`.** Out of combat type `/kcd` → the settings panel opens on the Ka0s KickCD
  landing page with the tree expanded, and no help list prints. `/kcd config` does the same. Result: pass (owner-marked 2026-10-10)
- **SLASH-2. Help.** `/kcd help` → the help index; every row has the `[KCD]` banner, command names in
  yellow, descriptions in white, and no `schema error:` line. Result: pass (owner-marked 2026-10-10)
- **SLASH-3. `/kcd list`.** Type `/kcd list` → every schema row from General and the three Grid entries
  prints, each with its current value. Result: pass (owner-marked 2026-10-10)
- **SLASH-4. A gated value names its gate.** With `units.target.castbar.orientation` at `HORIZONTAL`,
  `/kcd set units.target.castbar.growDirection UP` → refused with two lines,
  `Invalid value for units.target.castbar.growDirection` and `allowed values: RIGHT, LEFT (depends on
  units.target.castbar.orientation = HORIZONTAL); flip units.target.castbar.orientation to VERTICAL
  for DOWN/UP`. Set orientation to `VERTICAL` and try `LEFT` → the same shape: `allowed values: UP,
  DOWN (depends on … = VERTICAL); flip … to HORIZONTAL for LEFT/RIGHT`. Result: pass (owner-marked 2026-10-10)
- **SLASH-5. Numbers clamp.** `/kcd set scale 99` → clamped to the row's maximum; the echo reads
  `scale = 2`. Result: pass (owner-marked 2026-10-10)
- **SLASH-6. Colors take three or four numbers.** `/kcd set units.target.castbar.interruptible.barColor
  0.5 0.5 0.5` → accepted with alpha 1, echoed `{0.50, 0.50, 0.50, 1.00}`. The same row with
  `255 128 0` → any component above 1 switches the whole color to the 0 – 255 scale, echoed
  `{1.00, 0.50, 0.00, 1.00}`; a component above 255 clamps to `1.00`. Result: pass (owner-marked 2026-10-10)
- **SLASH-7. Reset one setting.** Change `units.target.icons.primarySize`, then
  `/kcd reset units.target.icons.primarySize` → that row returns to its default; every other row and
  the spell list are untouched. Result: pass (owner-marked 2026-10-10)
- **SLASH-8. A reset color is a copy.** `/kcd reset units.target.icons.cooldownTint` on two profiles,
  then edit it on one → the other does not move. Result: pass (owner-marked 2026-10-10)
- **SLASH-9. Retired reset words answer.** `/kcd reset general`, `icons`, `castbar` and `label` → each
  says `` `/kcd reset <word>` is gone `` and points at the Defaults button that replaced it (General's,
  or the Grid entry's for the unit in the band) or `/kcd reset <path>`. `/kcd reset spells` → it has
  moved to `/kcd spells resetall`. None answers `Setting not found`. Result: pass (owner-marked 2026-10-10)
- **SLASH-10. `/kcd resetall`.** `/kcd unlock`, move both grids,
  `/kcd set units.target.castbar.anchorMode FREE` and drag the Target cast bar well away from the grid;
  change settings on several pages and edit a spell list on two specs. Then `/kcd resetall` → one line,
  `all settings + spells reset to defaults`, and no confirm prompt; every setting is back to default
  (`/kcd get enabled` → `true`, `/kcd get visibility` → `target_casting_interruptible`,
  `/kcd get units.target.castbar.anchorMode` → `PRIMARY`); every spec's spell list is re-seeded; the
  Target grid is back at y = 120 and Focus at y = 260; the profile list is untouched. Now
  `/kcd set units.target.castbar.anchorMode FREE` again → the bar sits at its default free anchor,
  `CENTER / CENTER, x = 0, y = +120`, not where you dragged it. Result: pass (owner-marked 2026-10-10)
- **SLASH-11. The defaults `resetall` lands on.** After SLASH-10, `/kcd get` each →
  `units.target.label.show` `true`, `units.target.label.style.offsetY` `12 px`,
  `units.target.label.style.color` `{1.00, 0.82, 0.00, 1.00}`, `units.target.label.style.attach`
  `icons`, `units.target.castbar.anchorPoint` `BOTTOM_LEFT`, `castbarPoint` `TOP_LEFT`,
  `anchorOffsetY` `-1 px`, `timePosition` `CENTER`, `timeOffsetY` `-20 px`, both states'
  `statusBarTexture` `Blizzard Raid Bar`; `units.focus.label.style.*` identical to Target's. Result: pass (owner-marked 2026-10-10)
- **SLASH-12. Live verbs answer while disabled.** `/kcd disable`, then: bare `/kcd` → the settings
  panel, not a refusal; `/kcd help`, `/kcd version`, `/kcd list`, `/kcd get locked`,
  `/kcd set locked true`, `/kcd spells list`, `/kcd config` and `/kcd debug` → each answers normally;
  `/kcd enable` → back on. A refusal on any of these is the failure (`slash-commands-§2`). Result: pass (owner-marked 2026-10-10)
- **SLASH-13. Feature verbs refuse while disabled.** Still disabled, `/kcd toggle`, `/kcd lock`,
  `/kcd unlock` and `/kcd resetposition` → each prints one tagged line,
  `Ka0s KickCD is disabled — enable it with /kcd enable`, and nothing else; `/kcd get locked` is
  unchanged. `/kcd enable`. Result: pass (owner-marked 2026-10-10)
- **SLASH-14. Sub-command help through the shared formatter.** `/kcd debug` → the console toggles and
  chat prints `debug subcommands`, then one row per verb (`diagnostics`, `spells`, `castbar`,
  `interrupt`, `window`, `on`, `off`, `toggle`, `events`), each with the `[KCD]` banner and a two-space
  indent: `/kcd debug <verb>` in yellow, an em dash, the description in white, the same look as a
  `/kcd help` row. `/kcd debug` again to close the console. `/kcd spells` → `spells subcommands` and its
  rows the same way, then the `(default class/spec when omitted: …)` line. `/kcd debug EVENTS` → the
  events answer (the verb is case-insensitive); `/kcd debug nosuch` → `unknown debug subcommand
  'nosuch'`, then the list again, and the console neither opens nor closes. Result: pass (owner-marked 2026-10-10)
- **SLASH-15 – 24. Retired 2026-10-23: now in [SIM](#sim).** The `sim` verb's row and refusal is SIM-3,
  the combat stop SIM-6, unlock and resetall SIM-7, `disable` SIM-8, absorbed input and diagnostics SIM-9,
  the scenarios SIM-10 – 12 and the strip SIM-12.
- **SLASH-25. A feature verb during a performance capture (LibKa0s v1.129.0, Slash minor 24's
  `isPerfHeld`; slash-commands-§7, *Which refusal, by hold*).** With the addon enabled, `/kcd perf start`,
  then `/kcd unlock` → exactly one `[KCD]` line, `Not available during a performance capture.`, the
  grids stay locked, and nothing names `/kcd enable`. `/kcd lock`, `/kcd toggle`, `/kcd resetposition`,
  `/kcd sim` and `/kcd skin` answer the same one line. `/kcd perf finish`, `/kcd help`, `/kcd list` and
  `/kcd debug` still answer normally during the capture. Then `/kcd disable` during a fresh
  `/kcd perf start` and `/kcd unlock` → the disabled line (`Ka0s KickCD is disabled — enable it with
  /kcd enable`), which wins while both holds are taken; `/kcd perf cancel` and `/kcd enable` after.
  Result:

## PANEL

**Item 020 (settings layout, 2026-10-24) changed every page's labels and tabs.** PANEL-31 – 36
describe the layout it shipped. An older check below that names a pre-020 label (the *Grid* page,
*General > Units*, *Use same styling as Target*, *Copy styling from Target*, Icons' *Sizing* /
*Layout* / *Visual states* / *Border* tabs, Cast bar's *Icon* / *Font* / *Spell name* / *Cast time*
tabs, *Text Label*, *Horizontal justify*) means the same control under its new name and place, and
PANEL-31 – 36 govern where the two disagree. No setting's key, default or range moved: every value
you had before the update is still yours.

- **PANEL-1. The Settings tree.** Settings → AddOns → Ka0s KickCD → exactly **General · Grid ·
  Spells · Profiles**, each once, and no Icons, Cast bar or Text Label entries. Same after `/reload`.
  Result: pass (owner-marked 2026-10-10)
- **PANEL-2. The landing page.** Click Ka0s KickCD itself → the logo and the slash command list.
  Result: pass (owner-marked 2026-10-10)
- **PANEL-3. The Units page's shape.** Open Units → the Unit picker is a band across the top, full
  width; the rail is on the left with Icons · Cast bar · Text Label; the page opens on Icons; the
  rail's top edge is level with the top of the tab art. Click every tab on Icons → the Unit picker
  stays in the band, naming the same unit, on each one. Result: pass (owner-marked 2026-10-10)
- **PANEL-4. Only the controls scroll.** Rail → Cast bar, scroll to the bottom of Interruptible → the
  band, the rail and the tab strip stay put. Result: pass (owner-marked 2026-10-10)
- **PANEL-5. Tabs from the first frame.** `/reload`, open Grid as the session's first page → the tabs
  sit in one row right of the rail from the first frame, none under the rail. Result: pass (owner-marked 2026-10-10)
- **PANEL-6. Rail tooltips.** Hover each rail entry → a tooltip saying what the entry holds. Result: pass (owner-marked 2026-10-10)
- **PANEL-7. Each entry remembers its tab.** Cast bar → Font, then Icons, then Cast bar → opens on Font.
  Text Label → Placement, Icons, Text Label → opens on Placement. Result: pass (owner-marked 2026-10-10)
- **PANEL-8. The tab strips.** *Superseded, not a live step.* It described the pre-item-020 strips
  (`General → Master controls | Units`, the Grid page's Icons and Cast bar tabs). The strips are now
  checked by PANEL-31 (General), PANEL-33 (Icons), PANEL-34 (Cast bar), PANEL-35 (Text label) and
  PANEL-36 (Spells), with [settings-panel.md](settings-panel.md) as the reference. Marked superseded
  by the settings rework 2026-12-09 (S2); its 2026-10-10 pass covered the retired layout.
- **PANEL-9. Headings.** *Superseded, not a live step.* It described the pre-item-020 headings
  (`Icon`, `Font`, `Charges` under Annotations; `Bar`, `Background`, `Text`, `Border` on the state
  tabs). The headings are now checked by PANEL-33 and PANEL-34. Marked superseded by the settings
  rework 2026-12-09 (S2); its 2026-10-10 pass covered the retired layout.
- **PANEL-10. Class color beside every swatch.** Every color swatch has a `Use class color` checkbox
  right of it on the same line. Tick one → the surface takes a class color and the swatch stays
  enabled (its opacity still applies). Against an NPC boss the cast bar and label keep the stored color,
  as the swatch's tooltip says. Icons' swatches take the player's class on both units. Result: pass (owner-marked 2026-10-10)
- **PANEL-11. One unit selection across the Grid entries.** Pick Focus on Icons, click Cast bar and
  Text Label on the rail → both open on Focus. Flip one to Target, return to Icons → Target. `/reload`
  → Grid opens on Target (the selection is session-only). Result: pass (owner-marked 2026-10-10)
- **PANEL-12. The band retargets every tab.** Untick General → Units → "Use same styling as Target".
  On Grid → Cast bar → Font pick Focus → the page stays on Font and shows Focus's values. Click to
  Interruptible → Focus's colors (`/kcd get units.focus.castbar.interruptible.barColor` agrees), not
  Target's. Result: pass (owner-marked 2026-10-10)
- **PANEL-13. The Unit picker survives rebuilds.** On Icons switch the band Target → Focus → Target a
  few times and click every tab; tick and untick General → Units → "Use same styling as Target" and
  press "Copy styling from Target"; then, panel open, run any `/kcd set …`. Repeat on Cast bar and
  Text Label → the picker lists exactly `Target` / `Focus` throughout, and every other widget shows its
  own value. Anchor points or text positions in the picker are the stale-refresher bug. FOCUS-17 makes
  the same check after a write mid-cooldown. Result: pass (owner-marked 2026-10-10)
- **PANEL-14. The Enable box and the slash agree.** With General open, `/kcd set enabled false` → the
  "Enable KickCD" box unticks at once. Tick it → `/kcd get enabled` → `true`. Result: pass (owner-marked 2026-10-10)
- **PANEL-15. A slash write repaints the panel.** General open on Master controls, `/kcd set scale 1.25`
  → the Master scale slider moves to 1.25 and the grid rescales, no reopen. Result: pass (owner-marked 2026-10-10)
- **PANEL-16. Color picker drag.** Drag a color slider in a swatch's picker quickly → no stutter and no
  error (commits are throttled to 50 ms). Result: pass (owner-marked 2026-10-10)
- **PANEL-17. A Grid entry's Defaults.** Unlink Focus. With Target in the band, change a Cast bar and an
  Icons setting for Target and a Cast bar setting for Focus; open Cast bar and click Defaults → only
  Target's Cast bar settings reset; Target's Icons setting and Focus's Cast bar setting keep your
  values; the open page repaints; the spell list is untouched. The Defaults tooltip says it restores the
  selected unit's settings in the section on screen. Result: pass (owner-marked 2026-10-10)
- **PANEL-18. Reset all settings.** Hover General → Reset all settings → the tooltip reads *"Reset the
  current profile to its defaults — the same thing Profiles -> Reset Profile does. Your other profiles
  are not affected."* The arrow is an ASCII `->`, as the vendored string writes it. Click → a confirm
  popup; Yes → the same result as SLASH-10. Result: pass (owner-marked 2026-10-10)
- **PANEL-19. Media dropdowns list real media.** With a media addon loaded, open Icons → Border texture
  and Cooldown text font; Text Label → Font; Cast bar → Font, and Bar texture and Border texture for
  both states (eight composed dropdowns) → each lists several entries, never a lone `Default` or an
  empty list. Pick a Cast bar texture, border and font → the bar takes each live. Change Cooldown text
  font → the grid's countdown changes at once. Result: pass (owner-marked 2026-10-10)
- **PANEL-20. The composed module is the vendored one.** `/dump
  LibStub("LibKa0s-Options-1.0").MODULES.OptionsCompose` → the `COMPOSE_MINOR` in the vendored
  `libs/LibKa0s/OptionsCompose.lua`. Anything else means a foreign LibKa0s won the LibStub resolve or
  CLAUDE.md's provenance line is wrong. Result: pass (owner-marked 2026-10-10)
- **PANEL-21. A chosen face sticks.** Grid → Text Label → Font → a non-default face → the label redraws
  in it, and still does after `/reload`. Result: pass (owner-marked 2026-10-10)
- **PANEL-22. Media registered later shows up.** Enable a media addon that was off, `/reload`, reopen
  Cast bar → Bar texture → its textures are listed. An unchanged list means `Helpers.LSMValues`
  (`settings/Panel.lua`) went back to returning a table frozen at file load. Result: pass (owner-marked 2026-10-10)
- **PANEL-23. The Border dropdown lines up.** Open Cast bar → Border style → the closed control's left
  edge is flush with the controls stacked with it, with the chosen style's swatch inside the bar and
  no gap or tile to its left. The open list previews each row. Rewritten for the one media picker
  (PANEL-39): the 2026-10-10 pass covered the retired widget. Result:
- **PANEL-24. The pooled tab strip.** On General, Units → Icons and Units → Cast bar, cycle every tab three
  times, ending on the first → each pass shows each tab's own label, the tab you pressed selected, the
  body under the right tab, and a band that never changes height. Result: pass (owner-marked 2026-10-10)
- **PANEL-25. JetBrains Mono is offered.** Grid → Text Label → Font → JetBrains Mono is listed with the
  other fonts. Result: pass (owner-marked 2026-10-10)
- **PANEL-26. The Minimap button checkbox.** Untick General → Master controls → Minimap button → the
  button goes at once; `/kcd get global.minimap.shown` → `false`; `/kcd get global.minimap.hide` →
  `Setting not found` (the stored key is not an alias). `/reload` → still gone, still `false`. Tick it
  → back, `true`. Hide the plugin from a broker display's own list where it offers one → the tick
  follows. Result: pass (owner-marked 2026-10-10)
- **PANEL-27. No reset shows a hidden button.** Hide the button. Reset all settings ▸ Yes → the button
  stays hidden. General's Defaults → Lock frame, General visibility and the rest reset, and the button
  **still** stays hidden (`launcher-§3`). Result: pass (owner-marked 2026-10-10)
- **PANEL-28. No raw locale keys.** Walk every page of `/kcd config`, then `/kcd debug window` and
  `/kcd perf` → every label, tooltip title, heading, button and perf step reads as English prose. A
  `SCREAMING_SNAKE_CASE` string (`STEP_START`, `PANEL_TITLE_SUFFIX`, `LIST_HEADER`) means a descriptor
  was handed `NS.L` itself; this addon once shipped a perf panel reading `Ka0s KickCDPANEL_TITLE_SUFFIX`.
  `tests/test_perfsetup.lua` guards the source; this is the only look at what rendered. Result: pass (owner-marked 2026-10-10)
- **PANEL-29. General's and Icons' Defaults stay on their own page.** Out of combat, Focus linked (the
  default): `/kcd set scale 1.25`, `/kcd set units.target.icons.primarySize 50`,
  `/kcd set units.target.castbar.timeOffsetY -30`, and on Spells drag row 3 above row 1. Open General and
  click Defaults → the Master scale slider is back at 1 and the grid returns to its normal size;
  `/kcd get units.target.icons.primarySize` → `50 px`; `/kcd get units.target.castbar.timeOffsetY` →
  `-30 px`; the Spells order is still yours. `/kcd set scale 1.25` again, then Grid → Icons with Target in
  the band → Defaults → `/kcd get units.target.icons.primarySize` → `64 px`; the Master scale slider still
  reads 1.25, `timeOffsetY` still `-30 px`, the Spells order still yours. Clean up: Grid → Cast bar →
  Defaults, General → Defaults, Spells → Defaults. Result: pass (owner-marked 2026-10-10)
- **PANEL-30. The Options descriptor names the folder.** `/kcd debug on`, then `/kcd config` and open
  every page in turn → each renders exactly as before, with no Lua error, and the console logs no
  `[Cfg] help art:` line. The descriptor now passes `addonName` (LibKa0s v1.67.0, LibKa0s#42), the folder
  name an IdList help mark builds the library's `info` art from. No page here draws an `O.IdList`, so
  `info` is not declared on the `LibKa0s icons:` line and its art does not ship (LibKa0s v1.75.0's
  icon prune); this only proves nothing broke. `tests/test_options_panel.lua` pins the field and
  that `info` is declared exactly when an `O.IdList` is drawn. `/kcd debug off`. Result: pass (owner-marked 2026-10-10)

- **PANEL-31. General after item 020.** Open General → four tabs, in this order: `Master controls`,
  `Simulator` (SIM-15), `Window` (FADE-1) and `Skin` (SKIN-4), Skin last, and no `Units` tab. Hover Defaults → it says it restores the Master controls, Simulator and Window tabs and also resets both units'
  *Enable this unit* and Focus's *Link to Target*, which sit in the Units page's band. Hover General
  visibility → *"When KickCD's displays (icon grids, cast bars and labels) are shown. Enable KickCD
  still wins: off hides everything."*; its list reads `Always`, `In combat`, `When the tracked unit is
  casting`, `When the tracked unit is casting an interruptible spell`. Hover Lock frame → the
  library's unlocked-is-the-preview sentence (*"... this is the addon's test mode."*). Set General
  visibility to a non-default value, `/reload` → still set (`/kcd get visibility`). (Amended by
  KC-05, 2026-10-29: the Skin tab.) Rewritten by the settings rework 2026-12-09 (D1, Simulator ahead
  of Skin): the 2026-10-30 pass covered the two-tab strip. Amended by FF-2 (2026-12-15, LibKa0s#98:
  the Window tab and the Defaults tooltip); the 2026-12-10 pass covered the three-tab strip. Result: pass (owner-marked 2026-12-16)
- **PANEL-32. The Units page's band.** The tree reads **General · Units · Spells · Profiles** (no
  *Grid*). Open Units with Target in the band → one row: `[Unit] [Enable this unit]`, the enable at the
  same height as the picker's control. Pick Focus → `[Unit] [Enable this unit] [Link to Target] [Copy
  from Target]` on the same one row, the band no taller, the picker not moved. Hover the picker → the
  tooltip ends *"Focus follows Target while Link to Target, beside this picker, is ticked."* Hover
  Defaults → it names the entry selected on the left and the unit in the band, and says the band's
  Enable this unit and Link to Target are reset by the General page's Defaults. With Focus linked,
  every entry draws its strip and the plain note *"Linked to Target. Untick Link to Target above to
  give this unit its own look."* (not a link, nothing happens on click); Icons' and Cast bar's strips
  are grayed, Text label's is live. Untick *Link to Target* → the entries fill in at once; tick it →
  they collapse. Untick *Enable this unit* on Focus → the Focus grid, bar and label go; tick → back;
  `/kcd get units.focus.enabled` agrees each time. General → Defaults → Focus enabled and linked again
  and the band shows it. Leave Focus unlinked, `/reload` → still unlinked.
  Result: pass (owner, 2026-10-24)
- **PANEL-33. Units > Icons after item 020.** Tabs `Size and layout | Appearance | Annotations | Ready
  glow`. Size and layout → `Size` (`Primary size (px)` | `Secondary size (fraction of primary)`, `Gap
  (px)` | `Icon zoom`) then `Secondary block` (`Primary icon anchor point` | `Growth direction`, `Rows`
  | `Columns`, `X offset (px)` | `Y offset (px, positive = down)`). Appearance → `States` (`Ready
  opacity` | `Cooldown opacity`, `Cooldown tint` | `Use class color`, `Suppress GCD swipe and text`)
  then `Border` (ending in `Use the skin's border`). Annotations → `Cooldown text` (`Show cooldown
  text` alone, then the font block with `Use the skin's font`),
  `Charges`, `Tooltip` (`Show tooltip on hover`). Ready glow's triggers read `When the tracked unit is
  casting ...`, its knobs say `(px)` / `(seconds)`, its last heading is still `Offset`. Hover the Icons
  rail entry → *"The interrupt icons: size and layout, appearance, annotations and ready glow."* Change
  one row on each tab, `/reload` → each value kept. (Amended by KC-05, 2026-10-29: the two `Use the
  skin's ...` boxes, SKIN-7. Amended by FS-KC-FLIP: Border ends with `Use the skin's color`, the font
  block with `Use the skin's color` and `Use the skin's shadow`, and each glow color pair with its own
  `Use the skin's color`, SKIN-38.) Result: Passed (owner, 2026-11-02)
- **PANEL-34. Units > Cast bar after item 020.** Tabs `General | Size and position | Text |
  Interruptible | Non-interruptible`. General → `Enable cast bar` (tooltip *"Show this unit's cast
  bar."*), `Orientation` | `Growth direction`, `Show spark`. Size and position → `Size` (`Auto-size to
  icon grid` alone, then `Cast bar width (px)` | `Cast bar height (px)`; auto-size still dims the
  overridden slider), `Position` (the X / Y offset tooltips end `(positive = right)` / `(positive =
  up)`), `Spell icon` (`Icon position` | `Icon size (px)`; Icon position's tooltip ends *"Off hides the
  icon; so does Icon size 0."*). Text → `Spell name`, `Cast time`, `Font (both texts)` with `Cast time
  color` and `Use the skin's font`; hover `Show spell name` → its tooltip says the color is set under
  Spell name on the Interruptible and Non-interruptible tabs. Interruptible and Non-interruptible →
  `Fill` (with `Use the skin's texture`), `Spell name`, `Background`, `Border` (with `Use the skin's
  border`), in that order. Hover the
  rail entry → *"The cast bar: size and position, text, and the colors for casts you can and cannot
  interrupt."* Change one row on each tab, `/reload` → each value kept. (Amended by KC-05, 2026-10-29:
  the five `Use the skin's ...` boxes, SKIN-7. Amended by FS-KC-FLIP: the Font block gains `Use the
  skin's color` and `Use the skin's shadow`, and each state's Background, Spell name and Border a `Use
  the skin's color`, SKIN-38.) Rewritten by the settings rework 2026-12-09 (D3, D4: the state tabs'
  first block is `Fill` and `Spell name` precedes `Background`; the Show spell name pointer): the
  2026-11-02 pass covered the old order. Result: pass (owner-marked 2026-12-10)
- **PANEL-35. Units > Text label after item 020.** The rail entry reads `Text label`; its Font tab
  ends in `Use the skin's font` (SKIN-7), and its color row reads `Font color` | `Use class color`,
  with the companion `Use the skin's color` naming *Font color* in its tooltip. Placement →
  `Position` (`Attach to` alone, `Attached display anchor point` | `Label anchor point`, `X offset (px)`
  | `Y offset (px)`) then `Alignment` (`Horizontal alignment` | `Vertical alignment`, `Rotation
  (degrees)`). Hover `Attached display anchor point` → it says *"the display chosen in Attach to"*. With
  Focus linked and picked → Text label > General shows `Label text` above the note; rename Focus's
  label → the Focus tag on screen changes, Target's does not, Focus stays linked. Swap the two anchor
  points' values, `/reload` → kept, and the label sits where they say. (Amended by KC-05, 2026-10-29:
  the `Use the skin's font` box.) Amended by the settings rework 2026-12-09 (Q2: the color row reads
  `Font color`, not `Label color`): the 2026-10-30 pass covered the old label. Result: pass (owner-marked 2026-12-10)
- **PANEL-36. Spells after item 020.** The picker above the list is captioned `Class and
  specialization`; picking an entry still switches the list. `/kcd reset icons`, `/kcd reset castbar`
  and `/kcd reset label` → each redirect names `Units > Icons'`, `Units > Cast bar's` and `Units > Text
  label's` Defaults button, with an ASCII `>`. Result: pass (owner, 2026-10-24)
- **PANEL-37. The panel without `settings/Panel_Widgets.lua`.** The file is gone (FX-KC-DEAD,
  2026-10-31). `/reload`, open every page in the tree (General, Units with each rail entry, Spells,
  Profiles) → each draws with no Lua error, and `/kcd config` opens the panel. In combat `/kcd config`
  refuses with the gray line. Result:
- **PANEL-38. The Units band on the library's banner.** Open Units with Target in the band → one row:
  Unit, then *Enable this unit*, the picker filling the left half. Flip to Focus → Unit, *Enable this
  unit*, *Link to Target* and *Copy from Target* in four equal cells on the same row, the picker starting
  where it did and the band the same height, no label clipped in any skin. Hover each → its tooltip. Tick
  each box and click Copy → they act as before, and a tab click then `/kcd set units.focus.enabled false`
  moves the tick. In combat each refuses and the box goes back. Resize the Settings window → the cells
  follow. Result:
- **PANEL-39. One media picker.** Cast bar → Font → pick a face, and Icons → Border → Border style →
  pick a style. Both pull-outs are the skinned `Ka0sMedia_*` lists: each row shows its own face or
  swatch, the closed row keeps it, and the HUD redraws. `/reload` → both picks stick, with no Lua
  error. Result:
- **PANEL-40. The Spells band in the library's List group (LibKa0s v1.130.0 re-vendor, `2de9f1e`,
  OptionsHeader minor 2).** Open Spells → the **Class and specialization** picker sits over the **Add a
  spell** box with the same gap as before, the band is no taller, and the *Spell list* tab strip and
  the rows start under it. Type `abc` in the box and press Enter → the status line answers under the
  box, readable and not under the tab strip. Pick another spec from the picker, then pick yours back →
  each pick re-renders the page once: one picker, one add box, the rows of the picked spec, no doubled
  or orphaned control. Open General, then Spells again → the band draws the same. Fail: a picker or
  add box missing, doubled or left behind after a spec change, a status line clipped or hidden, or a
  Lua error. Result: pass (owner-marked 2026-12-10)
- **PANEL-41. Dependent rows name their parent switch (RV-KC, LibKa0s#135 KickCD RV130-1).** Units →
  Cast bar, Target. Hover Orientation on General → its tooltip ends *Needs Enable cast bar.* Hover a
  row on each other tab (Size and position > Cast bar width, Text > Font, Interruptible > Bar color and
  its *Use the skin's color* box, Non-interruptible > Border style) → each ends *Needs Enable cast bar
  (Cast bar > General).* Hover Enable cast bar itself → no tail. Rail → Text label: Label text on
  General ends *Needs Show label.*; Placement > Attach to and Font > Font color end *Needs Show label
  (Text label > General).*; Show label itself has none. Pick Focus and repeat one of each. Nothing grays
  out that did not before. Fail: a dependent row with no tail, a doubled tail, a tail on the parent
  itself, or a raw `Needs %s` key. Result: pass (owner-marked 2026-12-16)

## PROFILE

- **PROFILE-1. The Profiles page draws.** Open another addon's options page first, then Ka0s KickCD →
  Profiles → the AceDBOptions controls (current profile, New, Copy From, Delete, Reset Profile), never
  a blank page under the header. Result: pass (owner-marked 2026-10-10)
- **PROFILE-2. Create, switch, copy, delete.** Create `SmokeTest` and switch to it,
  `/kcd set units.target.icons.primarySize 40` → the grid re-draws at 40. Switch to `Default` → the
  grids re-anchor and re-skin to `Default`'s settings. Create `SmokeCopy`, switch to it, Copy From
  `SmokeTest` → the grid re-draws at 40. Switch to `Default` and Delete `SmokeCopy`; keep `SmokeTest`
  for PROFILE-9 – 14. `/reload` after each step → no error, and each result holds. Result: pass (owner-marked 2026-10-10)
- **PROFILE-3. Profile scope.** On Profiles, open Existing Profiles: besides `Default` it offers this
  character (`<Name> - <Realm>`), the realm (`<Realm>`) and the class (listed by its name). Pick each
  in turn and `/reload` after each → `KickCDDB.profileKeys["<Name> - <Realm>"]` names the pick:
  `<Name> - <Realm>`, then `<Realm>`, then the class token (`WARRIOR` on a Warrior). Switch back to
  `Default` and delete the three. Result: pass (owner-marked 2026-10-10)
- **PROFILE-4. The migration re-runs harmlessly.** Switch profiles → no error and nothing re-folds;
  `global.schemaVersion` reads `5`, account-wide, not per profile. Result: pass (owner-marked 2026-10-10)
- **PROFILE-5. Colors and font flags survive a switch.** Create a second profile, switch to it and back
  → cast bar swatches and outline dropdowns show the stored values, never blank or defaults. With
  `/kcd debug on`, no `settings migration ... failed` line. Result: pass (owner-marked 2026-10-10)
- **PROFILE-6. Spell lists are per profile.** Edit a spell list on one profile, switch → the other
  profile's list is unchanged. Result: pass (owner-marked 2026-10-10)
- **PROFILE-7. One debug line per profile event.** `/kcd debug on`, `/kcd debug window`. Switch profile
  → one `[Profile] switched to '<name>'`. Copy From another profile → one
  `[Set] copied profile '<source>' → '<active>'` and no `[Profile] switched`. Profiles → Reset Profile
  → `[Set] reset profile '<name>' to defaults` with no count. Result: pass (owner-marked 2026-10-10)
- **PROFILE-8. A switch leaves the minimap button alone.** Hide the button, switch profile → still
  hidden; switch back → still hidden. Result: pass (owner-marked 2026-10-10)
- **PROFILE-9. `/kcd profile` lists.** With `Default` and `SmokeTest` present, `/kcd profile` → a
  `Profiles` header, one row per profile sorted without regard to case, the current one suffixed
  `(current)`, then `/kcd profile <name> switches profile`. No line ends in a colon. Result: pass (owner-marked 2026-10-10)
- **PROFILE-10. `/kcd profile <name>` switches.** Switch to `Default` on the Profiles page;
  `/kcd get units.target.icons.primarySize` → `64 px` (`/kcd reset units.target.icons.primarySize` if
  not). `SmokeTest` holds 40 from PROFILE-2. `/kcd profile SmokeTest` →
  `Switched to profile 'SmokeTest'.`; the grid shrinks to 40 with no `/reload`, exactly as a switch on
  the page does, and the Profiles page shows `SmokeTest` as current on its next show.
  `/kcd profile SmokeTest` again → `Already on profile 'SmokeTest'.` and nothing changes.
  `/kcd profile Default`. Result: pass (owner-marked 2026-10-10)
- **PROFILE-11. An unknown name is refused, never created.** `/kcd profile Nope` →
  `No profile named 'Nope'.` then the list; the Profiles page has no `Nope`. `/kcd profile smoketest`
  → refused the same way, with `Did you mean 'SmokeTest'?` before the list. Result: pass (owner-marked 2026-10-10)
- **PROFILE-12. Quotes and spaces.** Create `My Raid` on the page, switch to `Default`.
  `/kcd profile "My Raid"` → switched to `My Raid`. `/kcd profile 'Default'` → switched back. Delete
  `My Raid`. Result: pass (owner-marked 2026-10-10)
- **PROFILE-13. The verb answers while disabled.** `/kcd profile SmokeTest`, `/kcd disable` (the
  master switch is per profile). `/kcd profile` → the list, not the disabled refusal.
  `/kcd profile Default` → switched, and the grids are back (`Default` is enabled).
  `/kcd profile SmokeTest` → the addon stands down again. `/kcd enable`, `/kcd profile Default`.
  Result: pass (owner-marked 2026-10-10)
- **PROFILE-14. No switch in combat.** Pull a dummy. `/kcd profile SmokeTest` →
  `Can't switch profiles in combat.` and the profile does not change. `/kcd profile` → the list still
  prints. Leave combat, delete `SmokeTest`. Result: pass (owner-marked 2026-10-10)

## STATE

- **STATE-1. The master switch hides and restores.** `/kcd lock`, `/kcd set visibility always`,
  `/kcd set enabled false` → the grids and cast bars go, whatever the visibility mode or target.
  `/kcd set enabled true` → they come back at once. Result: pass (owner-marked 2026-10-10)
- **STATE-2. Off is total.** Disabled: `/dump C_AddOns.IsAddOnLoaded("KickCD")` → true (standing down,
  not unloaded). Enter and leave combat, swap target, swap spec → nothing appears, nothing prints,
  `/kcd get locked` reports what it did before. Result: pass (owner-marked 2026-10-10)
- **STATE-3. Off unregisters listeners.** Disabled, `/kcd debug on`, enter combat → no
  `[Combat] entered` line in the console. Result: pass (owner-marked 2026-10-10)
- **STATE-4. Enable rebuilds from current state.** `/kcd enable`,
  `/kcd set units.focus.enabled false`, `/kcd disable`. While off, `/kcd set units.focus.enabled true`,
  target and focus hostile casters, then `/kcd enable` → every unit whose `units.<unit>.enabled` is
  true comes back in the same turn, including Focus (enabled while the addon was off), with the current
  casts and cooldowns shown, no `/reload`. Result: pass (owner-marked 2026-10-10)
- **STATE-5. The minimap button while off.** Disabled, hover the button → `Enabled: No` and the same
  two hints. Left-click → the settings panel, nothing printed. Right-click → Enabled unticked and
  clickable; Locked reads *Locked (enable the addon first)*, grayed, and clicking it does nothing
  (`/kcd get locked` unchanged). Tick Enabled → back on, with the line `/kcd enable` prints. Result: pass (owner-marked 2026-10-10)
- **STATE-6. A fresh profile starts unlocked.** On a new profile `/kcd get locked` → `false`, and the
  grid drags with no `/kcd unlock`. Result: pass (owner-marked 2026-10-10)
- **STATE-7. Lock and unlock.** `/kcd set units.target.castbar.anchorMode FREE`, `/kcd unlock` → the
  grid and the cast bar both drag. `/kcd lock` → neither does, and both drag strips go. Result: pass (owner-marked 2026-10-10)
- **STATE-8. `/kcd toggle` and the Lock frame box.** Panel open on General → Master controls,
  `/kcd toggle` twice → the lock flips each time and Lock frame follows live. Result: pass (owner-marked 2026-10-10)
- **STATE-9. The launcher menu.** Right-click the button → a menu titled Ka0s KickCD with exactly two
  ticks, Enabled (ticked) and Locked. Untick Locked → the grids and the cast bar placeholder appear, the
  grid drags, the menu closes, and chat prints the *icon grid unlocked* line `/kcd toggle` prints.
  Right-click → Locked unticked. Tick it → locked. `/kcd get locked` and General → Lock frame agree at
  each step. Result: pass (owner-marked 2026-10-10)
- **STATE-10. `resetposition`.** Drag both grids away, `/kcd resetposition` → Target's grid at
  `CENTER / CENTER, x = 0, y = +120` (above center) and Focus's at `y = +260`, exactly; a free cast bar
  and every setting untouched. Drag them away again, General → Reset position → the same. Result: pass (owner-marked 2026-10-10)
- **STATE-11. Unlocked bypasses visibility.** `/kcd unlock` with any visibility mode and no target →
  both pieces show at full alpha, so they can be placed. Run STATE-12 – 15 locked. Result: pass (owner-marked 2026-10-10)
- **STATE-12. Visibility `always`.** No target, no combat → both pieces visible. Result: pass (owner-marked 2026-10-10)
- **STATE-13. Visibility `in_combat`.** No target → hidden. Auto-attack a dummy → both appear on combat
  start; leave combat → both hide. Result: pass (owner-marked 2026-10-10)
- **STATE-14. Visibility `target_casting`.** Target a mob that is not casting → hidden. It starts a cast
  or channel → both appear; the cast ends or is canceled → both hide. Result: pass (owner-marked 2026-10-10)
- **STATE-15. Visibility `target_casting_interruptible` (the default).** Target a hostile in an
  uninterruptible cast → hidden. Switch to one casting interruptibly → both appear. A cast that flips
  to uninterruptible mid-cast (some bosses) → the cast bar fades to alpha 0 but stays shown (an alpha
  curve, not `:Hide()`). An occasional leak at cast start is a known issue (WoW's `notInterruptible` is
  unreliable then), tracked on the issue tracker. Result: pass (owner-marked 2026-10-10)

## COMBAT

- **COMBAT-1. `/kcd config` in combat.** → one `[KCD]` line saying settings cannot open during combat,
  and no panel. Result: pass (owner-marked 2026-10-10)
- **COMBAT-2. `/kcd set` in combat.** `/kcd set units.target.icons.primarySize 50` in combat → applies
  live. Result: pass (owner-marked 2026-10-10)
- **COMBAT-3. The AddOns sidebar in combat.** In combat, Game Menu → Options → AddOns → Ka0s KickCD,
  then General, Units, Spells and Profiles in turn → each page shows under the cover reading "Settings
  are locked during combat.", nothing on it can be clicked, and the Settings window stays open. Chat
  prints one gray `settings are locked during combat — changes are refused until it ends` line on the
  first page and none on the others (once per combat). Leave combat → the page on screen draws
  normally. This path skips `OpenOptionsPanel` and is guarded only by the library's page cover, so run
  all five pages, not a sample. Result: pass (owner-marked 2026-10-10)
- **COMBAT-4. The combat cover.** Open Units, enter combat, click a rail entry → the whole page, rail
  included, is under the cover reading "Settings are locked during combat."; nothing changes; one gray
  locked line prints. After combat the page draws normally on the entry you were on. Result: pass (owner-marked 2026-10-10)
- **COMBAT-5. The linked note under the cover.** Open Units with a linked Focus picked in the band, so
  the Linked-to-Target note shows, then pull a dummy → the cover goes over the note as well. Click the
  note's link → nothing happens: the page does not switch to General and no `cannot open settings
  during combat` line prints (the link's own combat refusal sits under the cover). Result: pass (owner-marked 2026-10-10)
- **COMBAT-6. The drag strip's right-click in combat.** Unlocked, Free anchor mode, in combat,
  right-click the cast bar's strip → the gray refusal line and no panel. Result: pass (owner-marked 2026-10-10)
- **COMBAT-7. Debug dumps in combat.** In combat on a hostile caster, run every `/kcd debug`
  subcommand → no Lua error. Result: pass (owner-marked 2026-10-10)
- **COMBAT-8. `/kcd debug interrupt` on a secret cast.** Target a hostile mid-cast of a protected
  interrupt → `notInterruptible` reads `<secret>`, never a coerced value, and the gate decision
  matches what the current visibility mode shows. Result: pass (owner-marked 2026-10-10)
- **COMBAT-9. `/kcd debug castbar` on a secret cast.** Same target → the
  `current.notInterruptible: type=…, isSecret=true` line is always followed by a `secret-tainted; …`
  line: that the state comes from `C_CurveUtil.EvaluateColorValueFromBoolean` where it exists, that it
  is unavailable where it does not. On live Retail only the first half is observable; a pre-12.0 or
  Classic-flavor build shows the second. A secret field with nothing after it is the failure. Result: pass (owner-marked 2026-10-10)
- **COMBAT-10. The protected-interrupt taint pass.** Run
  `/kcd set visibility target_casting_interruptible` (the mode that runs the interruptible-alpha gate
  on a secret `notInterruptible`), then in combat on a hostile interruptible caster: interrupt it, press the
  interrupt again on cooldown, five or more times over a long cast or channel; with that mode still set,
  swap between a hostile interruptible caster, a hostile uninterruptible caster, a friendly NPC and no
  target → zero Lua errors (the usual signature is `cannot perform arithmetic on a secret value` or
  `attempt to format a secret value` as the interrupt fires), and the interrupt icon's swipe and text
  keep working. Result: pass (owner-marked 2026-10-10)
- **COMBAT-11. Diagnostics in combat and in a restricted instance.** `/kcd diagnostics` in combat with
  a hostile caster targeted mid-cast and a second on focus, then again in a Mythic+ key or raid
  encounter → no Lua error; the cast record reads as types; `notInterruptible` in the `interrupt` lines
  reads `<secret>` where the client hides it; charges may read `<secret>`. Result: pass (owner-marked 2026-10-10)
- **COMBAT-12. A confirmation opened before the pull refuses its Yes in combat (LibKa0s v1.130.0
  re-vendor, `08c934d`, Options minor 41's `O.RefuseInCombat`).** Out of combat, `/kcd debug on` and
  `/kcd set units.target.castbar.enabled false`. General → Master controls → **Reset all settings** →
  leave the popup open, pull a dummy, then click **Yes** → nothing resets (`/kcd get
  units.target.castbar.enabled` still answers false), chat prints one gray `settings are locked during
  combat — changes are refused until it ends` line, and the console shows `[Cfg] reset all refused (in
  combat)`. Leave combat. On the Spells page untick one spell, then **Defaults** → leave the popup
  open, pull again, **Yes** → the spell stays unticked, one gray line again, and the console shows
  `[Cfg] defaults spells refused (in combat)`. Leave combat and accept each popup again → each resets
  as before (PANEL-18; `/kcd reset units.target.castbar.enabled` if Reset all was not run). Fail: a
  reset that runs in combat, no gray line, a gray line per click within one combat, or a Yes refused
  out of combat. Result: pass (owner-marked 2026-12-10)

## GRID

- **GRID-1. Layout.** With four or more spells enabled, walk `units.target.icons.anchor` through all 13
  tokens, and for each set `units.target.icons.secondaryGrow` to two values valid on its axis → the
  secondary block lays out from the primary icon's named anchor in that direction, no overlap. Result: pass (owner-marked 2026-10-10)
- **GRID-2. The overflow warning.** `/kcd set units.focus.enabled false` (each unit warns for its own
  grid). Set `units.target.icons.secondaryRows` × `secondaryCols` below the enabled spell count minus
  one → one line, `dropped <n> icon(s) past the <rows × cols>-slot grid for <CLASS>/<specID> — bump
  rows*cols or remove spells`. Change `primarySize` → no second line. Set another capacity that still
  does not fit → the line prints again for it. Raise it until everything fits, then drop it below
  again → the line prints again (fitting re-arms it). `/kcd set units.focus.enabled true`. Result: pass (owner-marked 2026-10-10)
- **GRID-3. Icon size is live.** `units.target.icons.primarySize` from 24 to 96 (the row's range) → the
  grid resizes with no `/reload`. Result: pass (owner-marked 2026-10-10)
- **GRID-4. A cooldown starts.** `visibility = always`, cast Pummel at a dummy → its icon desaturates at
  once with a swipe, and with Annotations → Show cooldown text on, a countdown. Result: pass (owner-marked 2026-10-10)
- **GRID-5. The GCD is not a cooldown.** While Pummel cools down, cast an on-GCD spell → Pummel's
  swipe is not restarted or touched by the GCD. Result: pass (owner-marked 2026-10-10)
- **GRID-6. Two glow triggers, independent.** Primary glow trigger `target_casting_interruptible`,
  secondary `target_casting` → the primary glows only on hostile interruptible casts, the secondaries on
  any hostile cast. Result: pass (owner-marked 2026-10-10)
- **GRID-7. Ready again.** When Pummel comes off cooldown → the icon re-saturates and the swipe goes, with
  no `0.0` stuck on the text. Result: pass (owner-marked 2026-10-10)
- **GRID-8. The swipe runs smoothly.** Put a spell on a 30 s+ cooldown → the swipe animates without a
  stutter or restart and the countdown ticks continuously. Result: pass (owner-marked 2026-10-10)
- **GRID-9. Cooldown visuals hold to the end.** Same cooldown → the icon keeps the cooldown alpha and
  tint for all of it, final second included, and turns ready only when castable. Brightening early is
  the regression (the curves read the total length, not the remaining time). Result: pass (owner-marked 2026-10-10)
- **GRID-10. Changes land mid-cooldown.** While it runs, change glow type, untick the slot's `Use the
  skin's color` and change the glow color, and toggle cooldown text and the charges badge → each
  applies at once. Amended by FS-KC-FLIP: the glow color is the skin's until its box is unticked. Result: Passed (owner, 2026-11-02)
- **GRID-11. Glow follows the target mid-cooldown.** With the spell still cooling and a
  `target_casting` or `target_casting_interruptible` trigger, the target starts and stops casting → the
  glow follows it. Result: pass (owner-marked 2026-10-10)
- **GRID-12. Charges in combat.** Spend and recharge a charged spell (a talented Mind Freeze) in combat
  → the badge keeps counting, though the count is secret. Result: pass (owner-marked 2026-10-10)
- **GRID-13. The charges badge inset.** Annotations → Show charges on a charged spell. At the defaults
  (X `-2`, Y `2`) → flush inside the bottom-right corner. X `-20` → 18 px left; Y `20` → 18 px up.
  `/kcd set units.target.icons.chargesOffsetX 900` → clamps to `32 px`, badge at the slider maximum.
  Result: pass (owner-marked 2026-10-10)
- **GRID-14. Grid strips carry no close mark.** `/kcd unlock` → the grid strips and cast bar strips
  have the `?` mark and no X (KickCD does not adopt the strip's close option, owner ruling X-03).
  Result: pass (owner-marked 2026-10-10). Amended 2026-11-17 (AD-86-KC): each strip now also carries a
  settings gear left of the `?` (GRID-23, CAST-20); still no X. Result: pending
- **GRID-15. Cooldown text off: the icon still dims, tints and brightens on time (KickCD#9).**
  Annotations → Show cooldown text off. Put Pummel on cooldown → the icon dims and tints for the whole
  cooldown and brightens when it is castable again, with no countdown drawn. Then, mid-rotation, press
  the interrupt inside an on-GCD spell's global cooldown → within a moment the icon dims to the
  cooldown alpha, and the swipe shows the interrupt's cooldown no later than when the GCD's swipe would
  have ended. Result: pass (owner, 2026-10-02)
- **GRID-16. A steady cooldown emits nothing (KickCD#9).** `/kcd debug on`, put a spell on a 30 s+
  cooldown and stand still → one `[Cooldowns]` line when it starts and one when it ends, none repeating
  in between. Then `/kcd perf` through a short fight → `iconApply` is close to 0 calls/sec while
  spells sit on cooldown, and the cost shows under `cdText`. Result: pass (owner, 2026-10-02)
- **GRID-17. The grid strip's tooltip sits beside the strip (TP-KC-01; amended by AD-92-KC below).** `/kcd unlock`, hover the
  Target grid's strip, then its `?` → each time the tooltip opens to the strip's RIGHT, its top level with
  the strip's top, not above the strip and not at the cursor; it covers neither the unit label nor the
  Focus grid above. Drag the grid until its strip nearly touches the right edge of the screen and hover
  again → the tooltip opens to the strip's LEFT instead. `/kcd set scale 1.5` and repeat both → the same
  two sides, fully on screen (the grid strip takes the master scale, so the flip is judged in screen
  pixels). Result: pass (owner-marked 2026-10-10). Amended 2026-11-18 (AD-92-KC, LibKa0s#92): the
  standard's chrome rule replaces TP-KC-01's beside-the-strip placement. `/kcd unlock`, hover the Target
  grid's strip, then its `?`, then its gear → each time the tooltip is attached centered ABOVE the strip,
  2 px clear of it, in the same place for the strip and its `?` (the gear's *Open settings* centered on
  the gear), never at the cursor and never beside the strip. Drag the grid until its strip nearly
  touches the top of the screen and hover again → the tooltip opens BELOW the strip instead, fully on
  screen. `/kcd set scale 1.5` and repeat → still centered on the strip. Result: pending
- **GRID-18. `target_casting` glows on a friendly cast too (KC-03).** `/kcd set visibility always`,
  `/kcd set units.target.icons.primaryGlowTrigger target_casting`, an interrupt off cooldown. Target a
  friendly player and have them hard-cast (a heal, a hearthstone) → the primary icon starts glowing
  when the cast starts and stops when it ends or is canceled, every time, not stuck on or off. Set
  the trigger to `target_casting_interruptible` and repeat → no glow on the friendly cast. With
  `/kcd diagnostics`, the `IconGrid` section's `gate` line ends `any=true` while the friendly cast
  runs. Result: pass (owner-marked 2026-10-10)
- **GRID-19. The glow's style knobs apply at once, and only their own style's are live.** (Amended by KC-67, 2026-11-01: a group no Style dropdown picks is hidden, not dimmed; GRID-22 checks that.) Grid → Icons →
  Ready glow, primary trigger `always`, an interrupt off cooldown, style `Pixel border` → under
  *Pixel border* and *Offset* the primary rows are live and every other style's primary rows are dimmed;
  the secondary column follows the secondary trigger and style on its own. Move Primary lines to `3`,
  thickness to `5`, length to `6` and untick Primary dark border → the running glow redraws with three
  thick short lines and no dark edge as each control moves, with no `/reload`. Switch the style to
  `Auto cast sparkles` → the *Pixel border* rows dim and the *Auto cast sparkles* rows wake; Primary
  particles `10`, scale `2` → more and bigger sparkles at once. `Button (rotating rays)` → the offsets
  dim; Primary frequency `1` → the rays turn faster. `Proc (flipbook)` → Primary duration `3` slows the
  loop; untick Primary start animation, then flip the trigger to `never` and back → the glow returns
  with no opening burst. Primary trigger `never` → the primary style and every primary knob dim, and
  the primary glow color stays live. Defaults on the page → every knob back to the defaults in
  `docs/schema.md`, and the glow looks as it did before the knobs (one-pixel lines with the dark edge). Result: pass (owner-marked 2026-10-23)
- **GRID-20. A hand-set glow knob is clamped.** `/kcd set units.target.icons.primaryGlowPixelLines 900`
  → clamps to `20`, the slider's maximum, as GRID-13's offset does. Edit
  `primaryGlowPixelLines = 900` and `primaryGlowPixelThickness = -5` into the SavedVariables file
  while logged out, log in with a pixel-style primary glow showing → the glow draws twenty one-pixel
  lines and no Lua error. Result: pass (owner-marked 2026-10-23)
- **GRID-21. The ready glow draws through LibKa0s-Glow-1.0 as it did before.** Grid → Icons → Ready
  glow, primary trigger `always`, an interrupt off cooldown. Cycle the primary style through
  `Button (rotating rays)`, `Proc (flipbook)`, `Pixel border` and `Auto cast sparkles`, then do the
  same for the secondary slot → each style draws as it did before the change, the proc opening burst
  plays once per start, and switching style leaves no stale glow of the previous style. With a
  pixel-style primary glow showing, move Primary lines, frequency and thickness and untick Primary
  dark border → the running glow restarts at once with the new values (GRID-19 again), and
  `/kcd set units.target.icons.primaryGlowPixelLines 900` still clamps to `20` (GRID-20). Primary
  trigger `target_casting_interruptible`, target a hostile caster → the glow lights only on
  interruptible casts; an uninterruptible cast neither glows nor shows. Rename
  `libs/LibCustomGlow-1.0` aside, `/reload`, `/kcd debug on` → one
  `[Init] LibCustomGlow-1.0 absent; no icon glows` line and no Lua error with a ready interrupt;
  restore the folder. Result: pass (owner-marked 2026-10-23)
- **GRID-22. Glow groups no style picks are hidden.** Units → Icons → Ready glow, both Style dropdowns on
  `Pixel border` → the tab shows *Effect*, *Pixel border* and *Offset*, and no *Button (rotating rays)*,
  *Proc (flipbook)* or *Auto cast sparkles* heading. Set the secondary style to `Auto cast sparkles` →
  its group appears on the next frame with no flicker of the open dropdown, *Pixel border* stays, and in
  each group the column of the slot that did not pick it is dimmed. Set the primary style to `Button
  (rotating rays)` → *Pixel border* goes, *Offset* stays. Set the secondary to Button too → *Offset* goes
  and the Button group shows once. Both triggers `never` → the picked group stays, dimmed. `/kcd get` on
  a hidden knob still answers. Repeat on Focus, unlinked. Result:
- **GRID-23. The grid strip's settings mark (AD-86-KC, LibKa0s#86; amended by AF-STRIP-KC).** `/kcd unlock` → each grid strip
  (Target and Focus) shows a gear right of its `?` and left of the X, all in the skin's gray mark tint, and the label is
  not clipped by any mark. Hover the gear → it lights in the link color and its own *Open settings* tooltip opens
  above the strip (the strip and the `?` keep theirs, *Drag to move. Right-click for settings.*; GRID-17);
  leave → it dims back. Left-click it out of combat → the settings panel opens on the Units page, the
  band on that strip's unit (Target or Focus) and the rail on Icons. Right-click it →
  the same page (the strip's own right-click opens what the gear opens, GRID-26). Drag the gear → the grid moves. In combat, left-click
  it → the gray refusal line and no panel. Switch skins on the Skin tab → the gear keeps its place and
  takes the new skin's tint. Result:
- **GRID-24. An icon's tooltip opens beside the whole display (AD-92-KC, LibKa0s#92).** `/kcd lock`,
  Units → Icons → Annotations → *Show tooltip on hover* on, `/kcd set visibility always`, the cast bar
  anchored (`anchorMode PRIMARY`) and the unit label on. Hover an icon in the middle of the Target grid
  → the spell tooltip opens to the RIGHT of the whole display, 2 px clear of its right outer edge (the
  grid, the anchored cast bar, the label, whichever reaches furthest), its top level with the hovered
  icon's top. It covers no icon, not the bar, not the label, and it does not follow the pointer as you
  move across the icon. Hover a second icon → the tooltip stays outside the display, its top moving
  only to that icon's top. Drag the grid (unlock, then lock again) until the display's right edge is
  within a tooltip's width of the screen's right edge, hover → the tooltip opens LEFT of the display
  instead. Set `anchorMode FREE` with a cast on the bar → the free bar no longer counts: a tooltip from
  an icon opens right of the grid and label only. Move the grid near the screen's bottom edge and hover
  an icon whose spell you have not looked at this session (its data loads late, so the tooltip grows a
  moment after it opens) → once it grows it still sits wholly on screen, its bottom clear of the
  screen's bottom edge (review fix: the size hook re-places it; since RV124A-KC, LibKa0s Tooltip.FollowGrowth). Fail: a tooltip at the icon's top-right corner (the
  old `ANCHOR_RIGHT`), at the cursor, or over any part of the display. Repeat on Focus. Result: pending
- **GRID-25. The grid strip reads [?][settings][close], and its X turns the unit off (AF-STRIP-KC, LibKa0s v1.107.0).**
  `/kcd unlock` → each grid strip ends in `?`, gear, X, left to right, the X in the strip's right
  corner and the three marks closer together than before. At rest all three wear the skin's gray mark
  tint, the same as a library window's header marks (open `/kcd debug` beside it to compare); hover the
  `?` or the gear → the link color; hover the X → it reddens, as a window's close does. Hover the X →
  a tooltip above the strip titled *Hide this display*, saying it turns off this unit's icon grid, cast
  bar and label (Enable this unit) and keeps their settings, with the footer *Bring it back on the Units
  page (Enable this unit) or with /kcd set units.target.enabled true* (`units.focus` on the Focus
  strip). Change one icon setting on Target first (say the icon size), then click the Target strip's X
  → Target's grid, cast bar and label disappear; Focus's stay. Units page, Target in the band →
  *Enable this unit* is unticked; tick it → the grid comes back with the icon size you set. Repeat with
  `/kcd set units.focus.enabled true` after closing the Focus strip. Result: pending
- **GRID-26. A right-click anywhere on the grid strip opens what its gear opens (SRC-KC-02, LibKa0s v1.111.0; Ka0sAddonsCommonTasks SRC-S5).**
  `/kcd unlock`, out of combat, the panel closed. Right-click the Target grid strip's band (the label)
  → the settings panel opens on the Units page, the band on Target and the rail on Icons, exactly where
  a left click on its gear lands. Close the panel and right-click the `?`, then the gear, then the X →
  each opens the same page, and the X's right-click turns nothing off. Repeat on the Focus strip → the
  band on Focus. Fail: any right-click that opens the panel's parent page, or opens nothing. Result:
- **GRID-27. The icon tooltip follows its growth and hides for its owner through LibKa0s (RV124A-KC, LibKa0s v1.124.0 Tooltip minor 2).**
  `/kcd lock`, Icons → Show tooltips on, out of combat. Hover a Target icon → its spell tooltip opens
  beside the whole display exactly as GRID-24 describes (right of the grid, level with the icon's top;
  left when the right side is short). Move the grid near the screen's bottom edge, `/reload`, and hover
  an icon whose spell you have not looked at since → once the tooltip fills in it sits wholly on
  screen, its bottom clear of the screen's bottom edge, with no visible jump to the cursor or a corner.
  Move off the icon → the tooltip hides. Now hover an icon, then move straight onto a frame of another
  addon or the game that shows its own tooltip (a bag item, an action button) → that tooltip stays up,
  and does not jump next to the KickCD display when it resizes. Repeat on Focus, and on WoW Forever.
  Fail: a tooltip left hanging after the pointer leaves the icon, another frame's tooltip dismissed or
  moved, or a grown tooltip running off the screen's bottom. Result: pending
- **GRID-28. The grid strip is placed and sized by the library's place spec (PS-KC, LibKa0s#120).**
  Out of combat, Target and Focus enabled, the defaults otherwise, several spells on the Target list.
  `/kcd unlock` → each grid strip sits centered 2 px above its unit label (the label above the grid,
  untouched), and is as wide as the grid of icons, or its own label and three marks where the grid is
  narrower; the gear, `?` and X keep their places at its right end. Remove spells from the list until
  one icon is left, then add them back → the strip narrows and widens with the grid without a
  `/reload`. Units → Label: untick the label → the strip drops to 2 px above the icons; anchor the
  label under the grid → the strip stays on top. Icons: set *Secondary grow* to an up direction (for
  example `right_up`) → the strip moves under the display, clear of the cast bar under the primary
  icon (unlocked, its placeholder shows where); set the label under the grid as well → the strip sits
  under the label instead. Restore the grow. Drag the grid by its strip to the top edge of the
  screen → on the drop the strip flips under the display, below the cast bar; drag it back down → it
  returns on top. `/kcd resetposition` and a profile switch put the strip back on top beside its
  grid. Repeat on Focus, and on WoW Forever. Fail: a strip over the label, the icons or the anchored
  cast bar, a strip left behind after a move or a layout change, a strip off the screen's top, a
  missing mark, or a Lua error. Result:

## CAST

- **CAST-1. A cast on the bar.** Target a hostile caster mid-cast → the bar appears at cast start, fills
  over the cast's duration and goes at cast end; the spell name and remaining time draw and the spark
  moves along the fill. Result: pass (owner-marked 2026-10-10)
- **CAST-2. Auto-size tracks the visible grid.** `anchorMode PRIMARY`, `autoSize true`, `orientation
  HORIZONTAL`. Disable spells (`/kcd spells disable <id>`) and re-add them, and set `secondaryCols` 4
  then 2 → the bar's long side matches the grid's visible width, not its `rows × cols` capacity,
  shrinking and growing in place; the other side stays at `castbar.width` / `height`. Same with
  `VERTICAL` and height. Result: pass (owner-marked 2026-10-10)
- **CAST-3. Orientation resets grow direction.** Switch `orientation` → `growDirection` resets to that
  axis's default (`HORIZONTAL` → `RIGHT`, `VERTICAL` → `UP`). Result: pass (owner-marked 2026-10-10)
- **CAST-4. Per-state appearance.** Interruptible bar color `0.2 0.8 0.2 1`, uninterruptible
  `0.8 0.2 0.2 1` → an interruptible cast draws green with its border style and font; an
  uninterruptible one draws red, or fades to 0 under `target_casting_interruptible`. Result: pass (owner-marked 2026-10-10)
- **CAST-5. A mid-cast flip.** A boss or trash spell that flips interruptibility mid-cast
  (`UNIT_SPELLCAST_INTERRUPTIBLE` / `_NOT_INTERRUPTIBLE`) → the bar switches state and the glow follows,
  with no Lua error. Result: pass (owner-marked 2026-10-10)
- **CAST-6. Primary anchor mode.** `anchorMode PRIMARY`, unlocked → no strip on the cast bar, and the
  bar cannot be dragged by the strip, the mark or its body; it follows the grid when the grid is dragged.
  Result: pass (owner-marked 2026-10-10)
- **CAST-7. The strip names its unit.** `anchorMode FREE`, `/kcd unlock`, a cast bar on screen → a dark
  strip with a gold label directly above the bar reading **Target castbar** (and **Focus castbar** on
  the focus bar). Result: pass (owner-marked 2026-10-10)
- **CAST-8. Drag the strip.** Drag it → the bar moves; release, `/kcd lock`, `/reload` → the position
  sticks. Result: pass (owner-marked 2026-10-10)
- **CAST-9. The `?` mark drags too.** Drag the `?` on the strip → the bar moves. Result: pass (owner-marked 2026-10-10)
- **CAST-10. Strip tooltips.** Hover the strip, then the `?` → each shows the same tooltip, titled
  `KickCD castbar` and reading `Drag to move. Right-click for settings.` (prose, no locale key), in the
  same place beside the strip (CAST-15); the `?` brightens under the cursor. Result: pass (owner-marked 2026-10-10).
  Amended 2026-11-18 (AD-92-KC): the same place is now attached centered above the strip (CAST-15). Result: pending
- **CAST-11. Right-click opens settings.** Out of combat, right-click the strip → the settings panel
  opens. Result: pass (owner-marked 2026-10-10).
  Amended 2026-11-23 (SRC-KC-02): the panel opens on the Units page, the band on the bar's unit and the
  rail on Cast bar, the page the gear opens (CAST-22). Result:
- **CAST-12. Back to Free without leaving the panel.** From PRIMARY set Free again in the panel → the strip
  comes back (`ApplyLock` does not run on every route that changes `anchorMode`). Result: pass (owner-marked 2026-10-10)
- **CAST-13. Two bars at once.** `units.target.castbar.enabled` and `units.focus.castbar.enabled` true,
  `/kcd lock`, `/kcd set visibility always`. Target one hostile caster and focus another, both
  mid-cast → both bars animate at the same time and independently; each unit's second cast (no
  retarget) animates like its first; swap target and focus and repeat; names and times track on both
  and neither shows the other's spell. One frozen bar, or both showing the same fill, is a mis-bound
  `onUpdateScript`; a Lua error naming `Castbar.lua` and a nil `onUpdateScript` is too. Result: pass (owner-marked 2026-10-10)
- **CAST-14. An empowered cast.** Duel an Evoker. Target (then focus) them first, and only then have
  them start Fire Breath or Eternity Surge → the bar shows the empower, the `*_casting` visibility and glow follow
  it at once, and the bar clears on its release. A blank bar or a late glow means the
  `UNIT_SPELLCAST_EMPOWER_*` routes are missing ([midnight-quirks.md](midnight-quirks.md)). Result: pass (owner-marked 2026-10-10)
- **CAST-15. The cast bar strip's tooltip sits beside the strip, and flips at the edge (TP-KC-01; amended by AD-92-KC below).**
  `anchorMode FREE`, `/kcd unlock`, a cast bar on screen. Hover its strip → the tooltip opens to the
  strip's RIGHT, top edges level, not at the cursor. Drag the bar until the strip's right end is within a
  tooltip's width of the screen's right edge and hover again → the tooltip opens to the strip's LEFT, fully
  on screen. Result: pass (owner-marked 2026-10-10). Amended 2026-11-18 (AD-92-KC, LibKa0s#92): the
  strip is chrome, so its tooltip is attached above it. `anchorMode FREE`, `/kcd unlock`, a cast bar on
  screen. Hover its strip, then its `?` → the tooltip is centered ABOVE the strip, 2 px clear, in the
  same place for both, never at the cursor and never beside the strip; hover the gear → *Open
  settings* centered above the gear. Drag the bar until its strip nearly touches the top of the screen
  and hover again → the tooltip opens BELOW the strip, fully on screen. Result: pending
- **CAST-16. An empty grid hands the primary anchor to the grid frame (KC-01).** `anchorMode PRIMARY`,
  `/kcd set visibility always`, `/kcd lock`. Disable every spell on the current spec's list
  (`/kcd spells disable <id>` for each) → the grid draws no icons. Target a hostile caster → the bar
  draws at the grid's position (anchored to the grid frame), not hidden and not stranded where the old
  first icon sat; drag the grid while unlocked and the bar follows it. Re-enable one spell → the bar
  re-anchors under that icon. Result: pass (owner-marked 2026-10-10)
- **CAST-17. Retired 2026-10-23: now SIM-1** (the duration constructor probe).
- **CAST-18. Retired 2026-10-23: now SIM-2** (no change from the Compat unit readers).
- **CAST-19. The anchor rows follow Anchor mode.** Units → Cast bar → Size and position, *Anchor mode*
  `Anchored to primary icon` → *Anchor on primary icon*, *Anchor on cast bar* and the X and Y offsets show.
  `Free (drag to move)` → those four go on the next frame, *Anchor mode* and the Spell icon section stay,
  and the bar still drags. Back to Anchored → they return with their values and the bar anchors where it
  did. Result:
- **CAST-20. The cast bar strip's settings mark (AD-86-KC, LibKa0s#86; amended by AF-STRIP-KC).** `anchorMode FREE`,
  `/kcd unlock`, a cast bar on screen → its strip shows a gear right of the `?` and left of the X, and the label
  (**Target castbar** / **Focus castbar**) is not clipped. Hover it → it lights in the link color and its own
  *Open settings* tooltip opens above the strip (the strip and the `?` keep theirs; CAST-15). Left-click it out of combat → the settings panel opens on the Units page,
  the band on that bar's unit and the rail on Cast bar; right-click → the same page (CAST-22); drag it → the bar moves. In combat, left-click → the gray refusal line and no
  panel. `anchorMode PRIMARY` → no strip and so no gear. Result:
- **CAST-21. The cast bar strip's X turns that cast bar off (AF-STRIP-KC, LibKa0s v1.107.0).** `anchorMode FREE`
  on Target and on an unlinked Focus, `/kcd unlock` → each strip ends in `?`, gear, X, the X in the
  corner, reddening under the pointer. Hover the Target X → *Hide this display*, saying it turns off this
  unit's cast bar (Enable cast bar) and keeps its settings, with no line about Focus, and the footer *Bring it back on the Units page
  (Enable cast bar) or with /kcd set units.target.castbar.enabled true*. Set the Target bar's width
  first, then click its X → the Target bar goes; its grid, its label and the Focus bar stay. Units →
  Cast bar, Target in the band → *Enable cast bar* is unticked; tick it → the bar returns at the width
  you set. Now tick *Link to Target* for Focus and hover the Focus bar's X → the tooltip adds *Focus
  follows Target's cast bar, so this hides both cast bars.* and its footer names
  `units.target.castbar.enabled`; click it → both bars go; `/kcd set units.target.castbar.enabled true`
  → both return. With Focus still linked, hover the Target bar's X → it adds *Focus follows this cast bar,
  so this hides Focus's cast bar too.*; click it → the Target and Focus bars both go; tick *Enable cast
  bar* for Target → both return. Result: pending
- **CAST-22. A right-click anywhere on the cast bar strip opens what its gear opens (SRC-KC-02, LibKa0s v1.111.0; Ka0sAddonsCommonTasks SRC-S5).**
  `anchorMode FREE` on Target and on an unlinked Focus, `/kcd unlock`, out of combat, the panel closed.
  Right-click the Target bar's strip band (*Target castbar*) → the settings panel opens on the Units
  page, the band on Target and the rail on Cast bar, exactly where a left click on its gear lands. Close
  the panel and right-click the `?`, then the gear, then the X → each opens the same page, and the X's
  right-click turns nothing off. Repeat on the Focus bar's strip → the band on Focus. Fail: any
  right-click that opens the panel's parent page, or opens nothing. Result:
- **CAST-23. The cast bar's class colors in the preview and after a swap (FB-KC-01; Ka0sAddonsCommonTasks
  S-K1, S-K2).** On a hunter, `/kcd unlock` with no target, Units → Target → Cast bar: tick `Use class
  color` on the interruptible fill, its background and the Font tab's time text → the placeholder bar
  draws hunter green on each, with the background's `Use the skin's color` ticked or not. `/kcd lock`,
  target a player of one class while they cast, then retarget a player of another class → the fill,
  background and time text follow the new target's class without a /reload. Fail: the stored swatch on
  the preview, or the previous target's class after the swap. Result:
- **CAST-24. The cast bar strip is placed and sized by the library's place spec (PS-KC, LibKa0s#120).**
  `anchorMode FREE` on Target, `/kcd unlock`, out of combat → the bar's strip sits centered 2 px above
  the bar and is as wide as a horizontal bar (wider than the bar only when the bar is shorter than
  the strip's own label and marks). Set the bar VERTICAL → the strip is its natural width, its label
  not clipped. Units → Label: park the label on the cast bar's top → the strip sits 2 px above the
  label's text; park it under the bar and drag the bar by its strip to the screen's top edge → on the
  drop the strip flips under the bar and below the label. Drag it back down → on top again.
  Change the bar's width → the strip follows. Fail: a strip over the bar or the label, a clipped
  label, a strip left behind after a drag or a size change, or a Lua error. Result:

## FOCUS

- **FOCUS-1. Focus defaults.** On a fresh profile → Focus is enabled and linked to Target, its grid at
  y = 260 above Target's (y = 120), with a small gap between Focus's cast timer and the Target label.
  Result: pass (owner-marked 2026-10-10)
- **FOCUS-2. Enabling Focus builds it live.** `/kcd set units.focus.enabled false`, `/reload` (so no
  Focus frames exist yet), `/kcd unlock` (a locked cast bar stays hidden until a real cast), then
  `/kcd set units.focus.enabled true` → a second grid (`KickCDIconGridFocus`) and the cast bar's
  placeholder (`KickCDCastbarFocus`) appear with no further `/reload`, the grid tracking the same spells
  as Target. Result: pass (owner-marked 2026-10-10)
- **FOCUS-3. Independent gating.** `/kcd lock`, `/kcd set visibility target_casting_interruptible`, a
  hostile target and a different hostile focus. Only the target casts → only the Target pair shows; only the focus casts → only the
  Focus pair; both cast → both. Result: pass (owner-marked 2026-10-10)
- **FOCUS-4. Disabling Focus.** `/kcd set units.focus.enabled false` → the Focus grid and bar go at once;
  Target is untouched. Result: pass (owner-marked 2026-10-10)
- **FOCUS-5. Enabling mid-cast.** Focus disabled, the focus mob mid-cast, `/kcd set units.focus.enabled
  true` → the Focus bar shows at once at the cast's current progress. Disable, let a new cast start,
  enable again → the same, no stale state. Result: pass (owner-marked 2026-10-10)
- **FOCUS-6. A linked Focus page.** Pick Focus in the band on each Grid entry → the full tab strip,
  every tab grayed and not clickable, and only the note *"Linked to Target. Untick 'Use same styling as
  Target' on the General page's Units tab to give Focus its own."* The page keeps its shape; picking
  Target restores color and clicks. Result: pass (owner-marked 2026-10-10)
- **FOCUS-7. Retired by item 020.** The linked-Focus note is plain text now and links nowhere; the tick
  it names is in the Units page's band. PANEL-32 checks the note.
- **FOCUS-8. Linked Focus mirrors Target live.** Change Target's `primarySize` → the linked Focus grid
  matches at once. Result: pass (owner-marked 2026-10-10)
- **FOCUS-9. Unlinking.** Untick General → Units → "Use same styling as Target", then open Grid → Icons
  on Focus → the strip and rows appear, seeded with Target's last-copied values (or defaults). The page
  was hidden when you unticked; it repaints on its next show. Result: pass (owner-marked 2026-10-10)
- **FOCUS-10. Unlinked edits stay on Focus.** Change `units.focus.icons.primarySize` → Target's grid does
  not change. Result: pass (owner-marked 2026-10-10)
- **FOCUS-11. Relinking reverts live.** Re-tick the box → Focus mirrors Target again at once and Icons
  collapses to the note under its grayed strip; your Focus values stop applying. Result: pass (owner-marked 2026-10-10)
- **FOCUS-12. The link controls.** General → Units shows `[Use same styling as Target] [Copy styling
  from Target]` on one line, the button in the right half, and neither control appears anywhere else.
  Result: pass (owner-marked 2026-10-10)
- **FOCUS-13. Copy styling from Target.** `/kcd resetall` (Focus linked, every styling row equal to
  Target's), then `/kcd set units.target.castbar.orientation VERTICAL`,
  `/kcd set units.target.castbar.growDirection DOWN`, `/kcd set units.target.icons.primarySize 50` and
  `/kcd debug on`; click General → Units → Copy styling from Target → every Focus `icons`, `castbar`,
  `label.style` row and `label.show` takes Target's value, `link` becomes false, Focus's bar is vertical
  and still grows Down (orientation's own reset to Up must not win). The console shows one
  `[Set] copy target→focus: 4 rows` line and no per-row `[Set] units.focus.…` lines: N counts the rows
  the copy changed, here the three Target rows you moved off their defaults plus the link. Then change
  Target → Focus does not follow (a one-time copy). Result: pass (owner-marked 2026-10-10)
- **FOCUS-14. The link from the slash, and Defaults.** `/kcd set units.focus.link false` → the tick
  clears on an open General page and the Grid entries grow their rows; `true` collapses them. With
  Focus unlinked, General's Defaults re-links it. Result: pass (owner-marked 2026-10-10)
- **FOCUS-15. Position and identity stay per unit.** Linked or not, drag the Focus grid → Target's does
  not move; Focus's label text stays its own. Result: pass (owner-marked 2026-10-10)
- **FOCUS-16. Unlinked Focus has its own alpha and tint.** Unlink first, then `visibility always`, both
  units enabled, and `/kcd set units.target.icons.cooldownAlpha 0.20`,
  `units.target.icons.cooldownTint 1 0.3 0.3 1`, `units.focus.icons.cooldownAlpha 0.90`,
  `units.focus.icons.cooldownTint 0.3 0.3 1 1`; unlock, part the grids, lock. Cast a real interrupt
  (cooldown over ~1.6 s) → Target's icon heavily dimmed and red, Focus's nearly bright and blue. Identical
  grids mean Focus inherits Target's curves. (While only the GCD runs both look ready; that is correct.)
  Result: pass (owner-marked 2026-10-10)
- **FOCUS-17. A Focus alpha change mid-cooldown.** With the settings panel open on Grid → Icons,
  mid-cooldown `/kcd set units.focus.icons.cooldownAlpha 0.40` → Focus changes while the cooldown runs;
  Target does not. Then, panel still open, pick Target and Focus in the band and click every tab on
  Icons, Cast bar and Text Label → the Unit picker lists exactly `Target` / `Focus` throughout (anchor
  points or text positions there are a stale refresher that survived the rebuild). Result: pass (owner-marked 2026-10-10)
- **FOCUS-18. An unrelated edit leaves the curves alone.** Mid-cooldown, change Target's Border style
  (Icons → Border) to a visibly different border → Target's edge changes and neither grid's alpha or
  tint shifts. Result: pass (owner-marked 2026-10-10)
- **FOCUS-19. Relinking mid-cooldown reverts the curves.** With FOCUS-16's values still set (Target
  0.20 and red, Focus 0.40 and blue), cast the interrupt again if its cooldown has ended, and while it
  runs tick General → Units → "Use same styling as Target" → Focus's icon takes Target's dim red at
  once, mid-cooldown, with no `/reload`. Clean up: Icons → Defaults with Target in the band; untick the
  box, Icons → Defaults with Focus in the band, and tick the box again. Result: pass (owner-marked 2026-10-10)

## LABEL

- **LABEL-1. The default label.** Grid → Text Label, Target → Show label is on and "Target" sits just
  above the grid. Untick → only the label goes, grid and bar stay; tick → back. General carries no
  label controls. Result: pass (owner-marked 2026-10-10)
- **LABEL-2. Label text.** Type "MainTank" in the Label text box and press Enter → the label changes at
  once. Result: pass (owner-marked 2026-10-10)
- **LABEL-3. Attach to.** Switch Attach to between `castbar` and `icons` → the label re-anchors; drag
  the grid → it follows. Result: pass (owner-marked 2026-10-10)
- **LABEL-4. Anchor pairs.** Walk Label anchor point and Attach point through several pairs (`TOP` /
  `BOTTOM`, `LEFT` / `RIGHT`) and vary the X and Y offsets → the label moves to match, and no pick
  raises an error. Result: pass (owner-marked 2026-10-10)
- **LABEL-5. Justify.** Step Horizontal and Vertical justify with multi-word text → the alignment moves.
  Result: pass (owner-marked 2026-10-10)
- **LABEL-6. Rotation.** Set Rotation to 45, then -90 → the label turns, and is upright at 0. At 45 the
  control is labeled `Rotation (degrees)` and `/kcd get units.target.label.style.rotation` echoes
  `45 deg`; neither shows an empty box where a degree sign used to be. Result: pass (owner-marked 2026-10-10)
- **LABEL-7. Font.** Change Font, Font size and Font flags → the label redraws each time. Result: pass (owner-marked 2026-10-10)
- **LABEL-8. Label color.** Untick `Use the skin's color`, pick a bright `Font color` → the text changes; switch
  Attach to → the color stays. Amended by FS-KC-FLIP: the swatch is not read while the box is ticked. Result: Passed (owner, 2026-11-02)
- **LABEL-9. An unlinked Focus label.** Unlink Focus, set its text to "Kick this" and change its rotation
  (or its color, with `Use the skin's color` unticked) → Target's label is unaffected; both show their own text and style; positions are
  independent. Relink → Focus's style mirrors Target's again and its text stays "Kick this". Result: pass (owner-marked 2026-10-10)
- **LABEL-10. Focus off hides its label.** Both labels shown, `/kcd set units.focus.enabled false` →
  the Focus label goes at once, Target's stays; enable → back. Result: pass (owner-marked 2026-10-10)
- **LABEL-11. The label follows General visibility.** `visibility target_casting`, Show label on,
  Attach to `castbar` → target not casting: grid, bar and label all hidden; cast starts: all three
  appear; cast stops: all hide. Same with Attach to `icons`. Result: pass (owner-marked 2026-10-10)
- **LABEL-12. Always means the label shows.** `visibility always`, Show label on, target not casting.
  Attach to `icons` → the label shows above the grid. Attach to `castbar` → the label still shows,
  placed against the hidden cast bar: it follows the grid's visibility, never the bar's own hiding
  when nothing is cast (a label parented to the bar used to vanish here). Result: pass (owner-marked 2026-10-10)
- **LABEL-13. The strip clears the label.** `/kcd unlock` with the label attached to the icons → the grid
  strip sits above the label text. Label off → the strip drops to the grid's top. Attach the label to the
  cast bar, or anchor it to the grid's bottom → the grid strip returns to the grid's top and the cast
  bar's strip clears the label instead. Result: pass (owner-marked 2026-10-10)
- **LABEL-14. The strip clears it straight after `/reload`.** Unlocked, `/reload`, no lock toggle →
  both strips ("KickCD — Target" / "— Focus") sit fully above their labels with a small gap.
  Untick Show label on each unit (unlink Focus first) → that strip drops to just above its icons; tick
  → it climbs back. Font size 30 → the strip still clears it. `/kcd lock` hides both. Result: pass (owner-marked 2026-10-10)
- **LABEL-15. Rapid changes raise nothing.** Panel open on Text Label, flip Attach to between
  `castbar` and `icons` ten times fast; drag the X offset, Y offset and Rotation sliders end to end
  quickly several times; then cycle `/kcd set visibility` through `always`, `in_combat`,
  `target_casting` and `target_casting_interruptible` back to back → no Lua error at any point, and the
  label ends where the final values put it. Result: pass (owner-marked 2026-10-10)
- **LABEL-16. The label's class color in the preview (FB-KC-01; Ka0sAddonsCommonTasks S-K1).** On a
  hunter, `/kcd unlock` with no target and no focus, Units → Target → Text label: tick `Use class color`
  → the Target label draws hunter green, with `Use the skin's color` ticked and unticked; unlink Focus
  and do the same → the Focus label too. Fail: the gold label color, or the skin's. Result:
- **LABEL-17. The label follows the target's and focus's class (FB-KC-01; Ka0sAddonsCommonTasks S-K2).**
  `/kcd lock`, `Use class color` on, target a player of another class → the Target label draws that
  class; retarget a third class → it follows at once, no /reload. Target an NPC with `Use the skin's
  color` ticked → the skin's label color, not the gold swatch; unticked → the swatch. Focus a player →
  the Focus label follows the focus's class the same way. Result:
- **LABEL-18. A large label font grows up, never into the icons (KC-35, KickCD#35).** Default
  label (Attach to `icons`, anchor `BOTTOM` on `TOP`, Y offset 12), `/kcd unlock`: set Font size to
  the slider's top value → the text grows upward and its bottom stays 12 px above the icons, never
  over them; the grid strip still clears the top of the text. Set Label anchor point `TOP` and
  Attach point `BOTTOM` → the large label hangs below the grid and grows downward, away from it.
  Set Label anchor point `LEFT` and Attach point `RIGHT` → the large label sits beside the grid's
  right edge and grows to the right, away from it; `RIGHT` on `LEFT` → it grows to the left, away from
  the grid's left edge; `CENTER` on `TOP` → the text stays centered on the grid's top edge, as every
  label was before KC-35 (test and sim re-look 2026-12-14, TS-8). Back to size 14 and the default
  anchor → the label sits where it did before. Fail: any part of the text over an icon, the `CENTER`
  step excepted, where the text straddles the edge by design. Result: pass (owner-marked 2026-12-16)

## SPELLS

- **SPELLS-1. A spec swap rebuilds.** Switch spec → the watched list and the grid rebuild for the new
  spec's spells, no error. Result: pass (owner-marked 2026-10-10)
- **SPELLS-2. A talent swap rebuilds.** Swap a choice node that replaces an interrupt-adjacent spell →
  the list rebuilds at once, no spec swap needed. Result: pass (owner-marked 2026-10-10)
- **SPELLS-3. An open Spells page follows the spec.** With Settings → Spells open, switch spec → the
  spec dropdown moves to the new spec and its rows redraw. Result: pass (owner-marked 2026-10-10)
- **SPELLS-4. Pets.** On a Hunter, `/cast Call Pet 1` → the pet's interrupt joins the grid. Dismiss it
  → it leaves with no stale icon, and `/kcd debug spells` no longer lists it. Result: pass (owner-marked 2026-10-10)
- **SPELLS-5. The Cooldown Manager gate.** On the active spec, add a spell not tracked by the Cooldown
  Manager (on the page and with `/kcd spells add <id>`) → `Spell <name> (#<id>) is not tracked by the
  Blizzard Cooldown Manager for this specialization.`, and nothing is added. A tracked id is added.
  Result: pass (owner-marked 2026-10-10)
- **SPELLS-6. Names with spaces.** As a Shaman, `/kcd spells add Wind Shear` → Wind Shear is added, the
  name never split. Result: pass (owner-marked 2026-10-10)
- **SPELLS-7. Unknown class or spec.** `/kcd spells add <id> WARLORD 99999` → `Unknown class WARLORD`;
  `/kcd spells add <id> <CLASS> 99999` → `Unknown spec 99999 for <CLASS>`. Neither writes to
  `KickCDDB`. Result: pass (owner-marked 2026-10-10)
- **SPELLS-8. A spec swap with the page closed.** Close Settings, switch spec, open Spells → the Add box
  accepts only the new spec's Cooldown Manager spells. Result: pass (owner-marked 2026-10-10)
- **SPELLS-9. Editing another spec.** Pick another class and spec in the page's dropdown and add any
  valid spell id → accepted (the lenient path). Result: pass (owner-marked 2026-10-10)
- **SPELLS-10. The subcommands, live.** Page open, run `/kcd spells list`, `disable <id>`,
  `enable <id>`, `category <id> stun`, `remove <id>`, and `add <id> <CLASS> <SPEC>` → each works and
  the page's rows redraw after each write, no reopen. Result: pass (owner-marked 2026-10-10)
- **SPELLS-11. Reset one spec.** Edit two specs' lists, then `/kcd spells reset <CLASS> <SPEC>` on one →
  only that spec is rebuilt from the defaults. The page's Defaults button → only the selected spec.
  Result: pass (owner-marked 2026-10-10)
- **SPELLS-12. Reset every spec.** `/kcd spells resetall` → every spec's list is rebuilt. Result: pass (owner-marked 2026-10-10)
- **SPELLS-13. Drag to reorder.** Grab row 3's handle and drop it above row 1 in one gesture → the list
  and the grid's priority follow; one box and one handle per row; the drop line is in the list color;
  `/reload` keeps the order. The row strip looks as it did before the list moved onto `RenderGrid`
  (KickCD#10): no gap between rows, and a drop onto the fourth or a later row lands on that slot,
  not one off. Start a drag and press Esc → no stray line. Leave and re-enter the page
  twice → no handle or box left stranded. Result: pass (owner-marked 2026-10-10)
- **SPELLS-14. Row tooltips and the remove mark.** Hover a spell name → the spell tooltip; a category
  dropdown → the Category tooltip. The remove button draws the red catalog close mark. Result: pass (owner-marked 2026-10-10)
- **SPELLS-15. Other addons' panels are untouched.** Close Settings, open another Ka0s addon's panel
  (`/at config`), hover and click its labels → no KickCD spell tooltip, and every click lands. Result: pass (owner-marked 2026-10-10)
- **SPELLS-16. Racials survive a reset.** On a race with a racial cast-stopper, reset one of your own
  class's specs (Defaults or `/kcd spells reset`) → the racial is the last row. Reset another class's
  spec → no racial. Result: pass (owner-marked 2026-10-10)
- **SPELLS-17. Asphyxiate on Frost and Unholy.** On a Frost or Unholy Death Knight with Asphyxiate
  talented, `/kcd spells reset` → the list's third row is Asphyxiate (#221562), its
  icon is on the grid, and casting Asphyxiate starts the icon's 45 s cooldown. Untalent it → the icon
  leaves. Result: owed
- **SPELLS-18. Blinding Light on every paladin spec.** On a Paladin with Blinding Light talented,
  `/kcd spells reset` → the list carries Blinding Light (#115750) where #105421 was,
  its icon is on the grid, and casting Blinding Light starts its 90 s cooldown. Repeat on a second
  spec. Result: owed
- **SPELLS-19. WoW Forever's default lists.** On WoW Forever, once the per-client seeding is in
  (the Forever port's MKF-KC-11), `/kcd spells reset` on a character of each class you have → its
  list is `defaults/Spells_Forever.lua`'s for that class, in that order: a Warrior's starts with
  Pummel (#6552) then Shield Bash (#72) and ends with Intercept (#20252) and War Stomp (#20549); a
  Rogue's ends with Gouge (#1776); a Shaman's is Earth Shock (#8042) and War Stomp. Only spells the
  character knows draw on the grid, so War Stomp shows for a Tauren alone, and a talent (Concussion
  Blow, Silence, Feral Charge, Repentance, Scatter Shot, Intimidation) only once learned. Cast the
  first icon's spell at the highest rank you know → its cooldown starts on the icon. Then on Retail,
  `/kcd spells reset` on any spec → the list is the same as before the port (the Retail file is
  unchanged). Result: pass (owner, 2026-11-24)
- **SPELLS-20. WoW Forever ranks are one row.** On WoW Forever, on a Rogue or Warrior who has trained
  Kick (#1766) or Pummel (#6552) past rank 1 (or a Shaman with several Earth Shock ranks): the
  grid shows ONE icon for the ability, with the highest rank's tooltip on hover, and casting the
  highest rank starts the icon's cooldown. `/kcd spells add` with a higher rank's id (for example
  `/kcd spells add 6554`) re-enables the existing row rather than adding a second one. On a Shaman
  drained to under 450 mana but over 30, Earth Shock's glow (if you turned the ready glow on) still
  lights off cooldown, because rank 1 is castable. `/kcd diagnostics` names the live rank
  (`8042 Earth Shock rank 10414`). Then on Retail, the grid and the Spells page are unchanged.
  Result: pass (owner, 2026-11-24)
- **SPELLS-21. Feral Charge follows the form.** On WoW Forever, on a Druid with Feral Charge
  (#1238122) talented: in Bear or Dire Bear Form the icon is the bear charge's (Feral Charge (Bear),
  #16979), and charging an enemy starts its 15 s cooldown on the icon. Shift to Cat Form → the icon
  stays, now the cat leap's, and with the ready glow turned on it never lights in cat form (the leap
  does not interrupt); leaping starts the leap's cooldown on the icon. Shift back to bear → the bear
  charge's icon and cooldown return without a /reload. In caster form the icon stays. Before
  checking, record `/dump C_Spell.GetOverrideSpell(1238122)` in each form (expected 16979 in bear,
  414924 in cat, 1238122 in caster form). Result: pass (owner, 2026-11-24)
- **SPELLS-22. An existing WoW Forever profile gains its lists.** Before updating, back up the
  Forever `KickCDDB` SavedVariables. On WoW Forever, log in a character whose KickCD profile existed
  before the port (if none does, skip and say so) → its class's list is `defaults/Spells_Forever.lua`'s,
  and `/kcd diagnostics` reports `0 customized`. Empty one class's list on the Spells page, `/reload`
  → it stays empty (an emptied list is never re-seeded). `/kcd spells resetall` → every class has
  its Forever list back. Result: pass (owner, 2026-11-24)
- **SPELLS-23. Adding a spell on WoW Forever.** On WoW Forever, on your own class's list (the Spells
  page's add box, then `/kcd spells add`): a spell you know that is on no list (a Warrior's Charge,
  #100) is added; a higher rank's id of a known ability re-enables its row; an unlearned talent on
  KickCD's list for your class (Concussion Blow, #12809, before you take it) is added; a spell you do
  not know that is on no list is refused with `Spell <name> (#<id>) is not known to you or your pet,
  and is not on KickCD's list for your class.` and nothing is added. The add box tags no suggestion
  `not tracked`, and `/kcd diagnostics` has no `[CMCache]` section. Another class's list takes any
  spell. On Retail, SPELLS-5 still holds. Result: pass (owner, 2026-11-24)
- **SPELLS-24. The Spells page and `/kcd spells` on WoW Forever.** On WoW Forever: the Spells page's
  picker is captioned `Class`, lists the nine classes once each with the class icon and name (Druid
  among them), and opens on your own class; its Defaults popup asks about this class. `/kcd spells`
  lists every verb with `[CLASS]` and ends `(default class when omitted: <YOURCLASS>)`.
  `/kcd spells list ROGUE` lists the Rogue's list; `/kcd spells reset WARRIOR ARMS` and
  `/kcd spells reset DEATHKNIGHT` are refused and write nothing (check `/kcd diagnostics`: the stored
  list count does not grow). On Retail the picker still reads `Class and specialization` with every
  spec, and the verbs still say `[CLASS SPEC]`. Result: pass (owner, 2026-11-24)
- **SPELLS-25. Adding an item on the Spells page (KC-5, KickCD#5).** On Retail and on WoW Forever,
  on your own list: the band's first row shows the picker and an **Add type** dropdown beside it,
  caption to caption and box to box. Set **Add type** to **Item** → the box below is captioned
  **Add an item**, its tooltip says items track your own cooldown only; hover **Add type** → its
  tooltip ends *`/kcd sim start item` shows one in a made-up fight.* (TS-7); type a healthstone's or a
  potion's name you carry and pick it, or shift-click a trinket you wear → a row with the item's icon
  and name is added, and its status mark is the green check with an *Item carried* hint. An item id
  the game does not have (`999999`) is refused in chat and adds nothing. Close and reopen the
  settings → **Add type** is back on **Spell**. Fail: the two dropdowns misaligned, or the band
  taller than before.
  Result: pass (owner-marked 2026-12-16)
- **SPELLS-26. An item's cooldown on the grid.** With a healthstone (or a potion) on the list and in
  your bags, `/kcd unlock` or set visibility to Always: its icon is on the grid with the item's icon,
  and hovering it (tooltips on) shows the item's tooltip. Use it → the swipe and the countdown run
  for its cooldown and the icon dims like a spell's; when it ends the icon reads ready again. Do
  the same with an on-use trinket you wear. Repeat in combat. Fail: no swipe, the countdown stuck
  at `0.0`, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **SPELLS-27. An item shows only while you have it.** With a healthstone on the list: use your last
  one → its icon leaves the grid within a moment, and its Spells row's mark turns to the red X with
  *Item not carried*; make a new one → the icon is back without a `/reload`. Unequip a listed
  trinket → it leaves; equip it → it returns. Loot a stack of unrelated items with `/kcd debug on`
  → no `[Cooldowns] rebuild` line for it. Result: pass (owner-marked 2026-12-16)
- **SPELLS-28. `/kcd spells` with items.** `/kcd spells add item:5512` adds Healthstone
  (`added Healthstone (#item:5512) to ...`); `/kcd spells add` followed by a shift-clicked item link
  adds that item; `/kcd spells disable item:5512`, `enable item:5512`, `category item:5512
  stun` and `remove item:5512` each act on the item row; `/kcd spells list` lists it as
  `#item:5512 Healthstone`; `/kcd spells add item:999999` is refused. `/kcd diagnostics` lists the
  row as `item:5512 Healthstone` (with `not carried` when you have none). Result: pass (owner-marked 2026-12-16)
- **SPELLS-29. Items in combat on Retail (secret values).** In a Mythic+ or raid pull with an item
  on the list: use it mid-fight → its swipe and countdown run and no Lua error appears (BugSack
  or `/console scriptErrors 1`). If the icon instead stays ready while the item is on cooldown in
  combat, the client restricts item cooldowns; say so, since KickCD then reads them as not running.
  Result: pass (owner-marked 2026-12-16)
- **SPELLS-30. Supernova on Fire and Frost (Retail).** On a Fire or Frost Mage with Supernova
  talented, `/kcd spells reset` → the last class row is Supernova (#157980, knockback), its icon is
  on the grid, and casting it starts its 45 s cooldown. Untalent it → the icon leaves. Result: pass (the owner's word, 2027-01-01)
- **SPELLS-31. Gouge on every rogue spec (Retail).** On a Rogue with Gouge talented,
  `/kcd spells reset` → the last class row is Gouge (#1776, incapacitate), its icon is on the grid,
  and casting it starts its 25 s cooldown. Repeat on a second spec. Result: pass (the owner's word, 2027-01-01)
- **SPELLS-32. Thunderstorm on Enhancement (Retail).** On an Enhancement Shaman with Thunderstorm
  talented, `/kcd spells reset` → the last class row is Thunderstorm (#51490, knockback), its icon is
  on the grid, and casting it starts its 30 s cooldown. Result: pass (the owner's word, 2027-01-01)
- **SPELLS-33. The entries that left (Retail).** `/kcd spells reset PALADIN <SPEC>` for each paladin
  spec → `/kcd spells list PALADIN <SPEC>` has no Repentance (#20066). The same for `PRIEST
  DISCIPLINE` → no Silence (#15487) and no Psychic Horror (#64044), and Mind Control is first; for
  `PRIEST SHADOW` → Silence is still first and Psychic Horror is gone. Result: pass (the owner's word, 2027-01-01)
- **SPELLS-34. No Nightborne racial (Retail).** On a Nightborne, `/kcd spells reset` on your own spec
  → no Arcane Pulse (#260364) row is added. Result: pass (the owner's word, 2027-01-01)

## SIM

The simulator (`/kcd sim`, `LibKa0s-Sim-1.0`, KickCD#38). Unless a check says otherwise: solo, out of
combat, in the open world, the grids locked (`/kcd lock`), Target and Focus both enabled. Between
checks, `/kcd sim stop`. A simulation casts, sends and saves nothing; if any check leaves a change in
`KickCDDB`, a cast, or a chat message to anyone, that is the failure.

- **SIM-1. The duration constructor exists under the names Compat uses (KC-01, SM-KC-1).** Out of
  combat, run `/run local d=C_DurationUtil and C_DurationUtil.CreateDuration and C_DurationUtil.CreateDuration(); print(d ~= nil, d and pcall(d.SetTimeFromStart, d, GetTime(), 10), d and d.GetRemainingDuration and d:GetRemainingDuration())`
  → it prints `true true` and a number close to `10`. Anything else means `Compat.NewDuration`'s
  constructor or setter name is wrong and it answers nil in the client, and the simulator refuses with
  `This client cannot build simulated cooldowns, so the simulator cannot run.` Result: pass (owner, 2026-10-23)
- **SIM-2. No behavior change from the Compat unit readers (KC-01, SM-KC-2).** No simulation running.
  `/kcd set visibility target_casting_interruptible`. Target a hostile caster casting an interruptible
  spell → the grid shows and the cast bar fills in its interruptible colors; an uninterruptible cast
  masks the grid exactly as before the move; a friendly caster does not open the grid. No Lua error.
  Result: pass (owner, 2026-10-23)
- **SIM-3. The `sim` verb is listed, and refused while disabled (KC-03, SM-KC-3).** `/kcd help` → the
  index lists `/kcd sim` with `Run a simulation of interrupts and cooldowns — try `/kcd sim``.
  `/kcd disable`, then `/kcd sim` → one tagged line, the library's disabled line naming `/kcd enable`,
  and nothing else. `/kcd enable`, then `/kcd sim` → it answers again (SIM-4). There is no launcher
  entry and no key binding for it (as smoked; the launcher's *Sim mode* entry and the Master controls
  *Sim mode* box came later, see SIM-17). Result: pass (owner, 2026-10-23)
- **SIM-4. The panel, the usage and the auto-run (KC-05, SM-KC-4, SM-KC-15).** `/kcd set visibility
  always`, then `/kcd sim` → chat prints `Simulation: idle. Scenarios: pull, boss, miss, leave, item, friend.` and the
  usage lines (`start <scenario>`, `run`, `step`, `pause`, `resume`, `restart`, `stop`, `status`,
  `panel`), and the step panel opens docked beside the Target grid with the `pull` steps previewed and
  inert. Read those lines against README's *Simulator* paragraph: they agree on the six scenarios, on
  nothing being cast, sent or saved, and on `/kcd sim stop` ending it. Press the panel's Start →
  `Simulation started (Mythic+ pull, several kickers): nothing is cast, nothing is saved, and your
  settings are not touched.`, and the run plays a step about every second on its own, each with
  `Simulation step <n> of <total>: <label>.` While it plays, click a step row two or more ahead → the
  run pauses, every step up to the clicked one plays, and it waits. The panel's Resume → it plays on to
  `Simulation finished: /kcd sim stop ends it.` `/kcd sim stop`, then `/kcd sim start boss` → it too
  plays on its own. Drag the panel, `/kcd sim stop`, `/reload` and `/kcd sim` → the panel is docked
  again (its position was session-only). `/kcd sim stop`, `/kcd reset visibility`. Result:
- **SIM-5. Each refusal prints its one line and starts nothing (KC-05, SM-KC-5).** Run
  `/kcd sim start pull` in each state below → exactly the line shown, no `Simulation started`, no
  strip, no step played, and the grid shows your real cooldowns:
  - `/kcd unlock` → `Lock the grids first (/kcd lock): unlocking is KickCD's preview.` (`/kcd lock`
    after);
  - attacking a training dummy → `A simulation cannot start in combat.`;
  - in a party → `A simulation cannot start in a group.`;
  - inside a dungeon, solo → `A simulation cannot start in an instance.`;
  - Target and Focus both unticked on General → Units →
    `Enable the Target or the Focus grid first: the simulation plays on them.` (re-tick both);
  - during `/kcd perf start` →
    `A performance capture is running: finish it first (/kcd perf finish).` (`/kcd perf finish`);
    amended 2026-12-08 (RV-KickCD, LibKa0s v1.129.0): typed as `/kcd sim start pull`, the dispatcher
    now answers first with `Not available during a performance capture.` (SLASH-25); the line above is
    what the Sim mode box and the launcher's Sim mode entry print during a capture;
  - with a simulation already running → `A simulation is already running.`

  Result: pass (owner, 2026-10-23)
- **SIM-6. Real combat stops a simulation (KC-06, SM-KC-6).** `/kcd sim start pull`, then attack a
  training dummy → the simulation stops with `Simulation stopped: you entered combat.`, the strip and
  the step panel clear, and the real grid shows your real cooldowns. Result: pass (owner, 2026-10-23)
- **SIM-7. Unlock and resetall refuse during a simulation (KC-06, SM-KC-7).** During a simulation,
  `/kcd unlock` and the launcher's *Locked* entry each print `End the simulation first (/kcd sim stop).`
  and the grids stay locked; `/kcd resetall` prints the same line and resets nothing. Unticking
  General → *Lock frame* in the settings stops the simulation with
  `Simulation stopped: the grids were unlocked.` Result: pass (owner, 2026-10-23)
- **SIM-8. `disable` stops a simulation first (KC-06, SM-KC-8).** During a simulation,
  `/kcd disable` → `Simulation stopped: the addon stood down.` comes first, then the addon stands down.
  `/kcd enable` brings the grid back with your real cooldowns. Result: Passed (owner, 2026-11-02)
- **SIM-9. Targeting and casting are absorbed; diagnostics name the session (KC-06, SM-KC-9).**
  During a simulation, target a real mob and cast at it → the simulation keeps running, and the grid
  and the cast bar keep showing the simulated world. `/kcd diagnostics` has a `[Sim]` section naming
  the scenario and the step (`sim: step=<pos>/<total>`); after `/kcd sim stop` it reads `sim: idle`.
  Result: pass (owner, 2026-10-23)
- **SIM-10. The `pull` scenario plays on the real grid (KC-08, SM-KC-10).** `/kcd set visibility
  target_casting`, then `/kcd sim start pull` → the grid appears as Shadowcaster starts its cast, your
  kick's swipe starts when you kick, Samplehunter's and Mockflame's `[sim]` lines print (renamed from Thrall and Jaina by AD-87-KC), the CC step dims the
  other spells for a GCD, and when combat ends the grid returns to its idle state. Since SF-KC-1 the focus also casts beside the target, and Sampleblade's (Uther's before AD-87-KC) kick ends it before the channel. Result: not run (SF-KC-1 changed the steps)
- **SIM-11. The `boss` and `miss` scenarios (KC-08, SM-KC-11).** `/kcd sim start boss` → a 2-charge
  badge on your kick, counting 2 -> 1 -> 0 with the recharge swipe, and back to 2 on the expire step.
  `/kcd sim stop`, then `/kcd sim start miss` → the cast bar shows the uninterruptible cast colors, then
  the interruptible ones after the shield breaks. Result: pass (owner-marked 2026-12-10)
  Amended 2026-12-09 (test and sim re-look, TS-4): `miss` has two more steps. After "Shadowcaster casts
  again" your kick is refused on cooldown as before; then "Shadowcaster's shield goes up" → the cast bar
  takes the uninterruptible colors mid-cast, and the next kick prints *Shadowcaster's cast is
  uninterruptible.* and leaves the cast running until "Shadowcaster's cast completes". Fail: the bar
  keeping the interruptible colors after the shield goes up, a kick that lands through it, or the cast
  ending before the completion step. Then `/kcd config` → Units → Cast bar → **Non-interruptible** →
  hover **Bar color** → its tooltip names `/kcd sim start miss` as the way to see this look (TS-2), and
  the **Interruptible** tab's Bar color tooltip does not. Result: pass (owner-marked 2026-12-10)
- **SIM-12. The `leave` scenario, and the docked strip on the grids (KC-08; AD-88-KC, LibKa0s#88,
  reversing D-13).** `/kcd sim start leave` → after Mockshield (Valeera before AD-87-KC) leaves, the focus bar clears and the
  target bar picks up Bonecaller's cast mid-way, and your kick interrupts it. While it runs, a cyan
  strip reading *Simulation: <scenario> - /kcd sim stop ends it.* sits along the **top edge of each
  grid**, just above its label, as wide as the grid, and the step panel stays up beside the grid.
  `/kcd sim stop` → both strips go. Then `/kcd set visibility target_casting` and
  `/kcd sim start pull` → each strip shows only while its grid shows, and goes with the grid between
  casts (no cyan bar over nothing, image-46); the panel stays up throughout. Untick Target in the
  settings → its strip goes with its grid, the Focus strip stays; no Lua error. Re-tick it,
  `/kcd sim stop` (`/kcd reset visibility` after). Re-opened by AD-88-KC: the strip is back, docked.
  Result: not run (AD-88-KC)
- **SIM-13. The step panel stays up for the whole session (KC-02; kept by AD-88-KC).** `/kcd sim start pull` → the
  step panel opens beside the grid with **no close mark** at its top right. Press **Escape** → the
  panel stays. Let the steps run → it stays up throughout. Its Stop row (or `/kcd sim stop`) ends the
  session. `/kcd sim panel` still hides and shows it on purpose. After the stop the panel shows its
  idle picker again with its **close mark back**; press **Escape** → it closes. `/kcd sim` → it opens
  idle with the close mark, and the mark closes it. Fail: a close mark, Escape taking it down, or the
  panel closing on its own mid-session; or, after the stop, no close mark or Escape leaving the idle
  panel up. Result: pass (owner-marked 2026-12-10)
  Amended 2026-12-09 (LibKa0s v1.130.0 re-vendor, `44743a8`, Sim minor 8's `d.panel.close =
  "session"`): the pin is the library's now, and the host's own (`Host.PinPanel`) is gone. While the
  session runs the step panel's **settings mark** sits in the top-right corner the close mark leaves;
  after the stop the close mark takes that corner back and the settings mark returns to its usual place.
  The 2026-10-31 pass was made against the host's pin, which this change deleted, so it does not carry
  over. Fail, besides the above: no settings mark while pinned, a settings mark off that corner, or the
  two marks overlapping after the stop. Result: pass (owner-marked 2026-12-10)
- **SIM-14. The `pull` scenario casts on the target and the focus together (SF-KC-1).**
  `/kcd sim start pull` and step through → after Shadowcaster's cast, the step "Bonecaller starts a cast
  beside it" puts a cast on the focus bar while the target bar still runs; your kick ends the target's
  cast, Uther's kick ends the focus's, and then the channel follows on the focus. Fail: the focus bar
  empty while the target casts, or the steps out of this order. Result: Passed (owner, 2026-11-02).
  Amended 2026-11-18 (AD-87-KC, LibKa0s#87): the focus's kick is now Sampleblade's (SIM-20).
  Result: pending
- **SIM-15. The Simulation step delay slider paces the run (R3-SIM-KC).** `/kcd config` → General →
  the **Simulator** tab (before Skin) holds one slider, **Simulation step delay (seconds)**, at 1, from
  0.5 to 10 in steps of 0.5, with a tooltip naming `/kcd sim` and the next step. Set it to 4, then
  `/kcd sim start pull` → each step plays about 4 s after the one before. While it plays, drag the
  slider to 1 → the step already waiting keeps its 4 s, and every step after it comes about 1 s apart.
  `/kcd get sim.stepDelay` answers the slider's value; `/kcd set sim.stepDelay 0.3` is refused.
  General's **Defaults** puts it back to 1. `/kcd sim stop`. Fail: no Simulator tab, a pace that does
  not follow the slider, or a change that waits for a new session. Result: not run
- **SIM-16. A slow pace keeps the story (R3-FIX).** Set **Simulation step delay** to 4, then
  `/kcd sim start pull` → the target's cast bar is still filling when "Interrupt Shadowcaster with your
  kick" plays and the kick ends it; no bar sits full with nothing ending it; at "Shadowcaster casts again
  while your kick cools" your kick's icon is still cooling. Then `/kcd sim start miss` → the third kick
  is refused on cooldown, and a cast left to run ends by itself when its bar fills. Set the slider back
  to 1. Fail: a kick that lands on a full bar, a bar left full, or the kick ready again where the story
  says it cools. Result: not run
- **SIM-17. The Master controls Sim mode box (R6-SIM, LibKa0s OptionsCompose minor 19; R7-SIM).** `/kcd config`
  → General → Master controls → **Sim mode** sits beside **Lock frame**, unticked; **Debug console**
  opens the next line with **Minimap button** beside it. Tick it → exactly what a bare `/kcd sim`
  does: the status and usage lines print and the sim step panel opens; the box stays ticked while the
  panel is open, before any scenario plays (R7-SIM; round 6 left it unticked here). Play `pull` from
  the panel → the box stays ticked. Untick it → the sim stops, as `/kcd sim stop` does, and the panel
  closes. With the page open, `/kcd sim start pull` → the box ticks at once; let it finish → it stays
  ticked while the idle panel is up, and closing the panel unticks it. Close the page, start the sim
  again, reopen the page → the box is ticked; the launcher's right-click **Sim mode** entry reads the
  same. In combat, tick it → the panel opens as `/kcd sim` does in combat and the box is ticked, but
  playing a scenario from it is refused; untick it → the panel closes. With a sim running, **Reset all
  settings** → the sim stops and the panel closes. `/reload` → the box is unticked. Fail: the box
  missing, beside the wrong row, a box that disagrees with the panel and the sim, a tick that starts a
  scenario of its own, a scenario that starts in combat, or a reset that starts a sim. Result: pass (owner-marked 2026-11-04)
- **SIM-18. Sim mode is ticked while the step panel is open or a sim runs (R7-SIM).** With
  `/kcd config` → General → Master controls open beside the game, `/kcd sim` → the step panel opens
  idle and **Sim mode** ticks at once. Close the panel with its close mark → the box unticks; `/kcd sim`
  again, then **Escape** → it unticks. Untick the box with the panel open and idle → the panel closes.
  Tick it → the panel opens and the box stays ticked. Play `pull`, then `/kcd sim panel` to hide the
  panel while it runs → the box stays ticked until the run ends (or `/kcd sim stop`), then unticks.
  With the panel open and idle, right-click the minimap button → **Sim mode** is ticked; click it → the
  panel closes, and the next right-click shows it unticked. Fail: a box or menu entry that disagrees
  with "panel open or sim running", a panel left open by an untick, or a tick that closes at once.
  Result: pass (owner-marked 2026-11-04)

- **SIM-19. The strip on a free cast bar, and at the screen's top edge (AD-88-KC, LibKa0s#88).**
  Cast bar → Size and position → **Anchor mode** → *Free*, drag the bar clear of the grid while
  unlocked, `/kcd lock`, then `/kcd sim start miss` → during each cast the bar carries its **own** cyan
  strip on its top edge (above its label if the label sits there), and the grid keeps its own. Set the
  mode back to *Anchored to primary icon* mid-session → the bar's strip goes and the grid's stays,
  clear of the bar and the label. Stop, `/kcd unlock`, drag the grid to the very top of the screen,
  `/kcd lock`, `/kcd sim start pull` → the grid's strip sits **under** the grid instead. No strip
  takes a click (click through it at the world) and none covers an icon, the label or the bar.
  Fail: a strip floating where no grid shows, a strip over the icons, or a bar anchored to the grid
  with a second strip. Result: not run (AD-88-KC)
- **SIM-20. The party is the collection's sample characters (AD-87-KC, LibKa0s#87).**
  `/kcd sim` → the step panel's step list names the party as **Samplehunter**, **Sampleblade**,
  **Mockflame** and **Mockshield** (never Thrall, Jaina, Uther or Valeera). `/kcd sim start pull` and
  step through → the `[sim]` lines read `Sampleblade (Retribution) interrupts ... with Rebuke.`,
  `Samplehunter (Beast Mastery) interrupts ... with Counter Shot.` and `Mockflame (Fire) interrupts
  ... with Counterspell.`, each spec named in the client's language. `/kcd sim stop`,
  `/kcd sim start boss` → Mockshield's kick is Pummel; `/kcd sim start leave` → `Mockshield
  (Protection) leaves the party.` Fail: a lore name, a spec in English on a non-English client, or a
  member with no spell name. Result: pending
- **SIM-21. Every start shows the step panel, pinned (FB2-KC-01, LibKa0s v1.113.0).** `/kcd lock`, then
  close the step panel if it is open. `/kcd sim start pull` → the step panel opens beside the grid
  with no close mark, and **Escape** leaves it up. `/kcd sim stop`, close the idle panel with its close
  mark, `/kcd sim start boss` → it opens again. `/kcd sim panel` mid-run hides it, and
  `/kcd sim restart` → it shows again. `/kcd sim stop`, then start a scenario from the panel's own **Start**,
  from General → Master controls → **Sim mode** then **Start**, and from the minimap button's
  right-click **Sim mode** then **Start** → each time the panel is up for the run, with no close mark.
  `/kcd unlock`, `/kcd sim start pull` → refused, and no panel opens. Fail: any start that plays with
  the panel closed, a running panel with a close mark, or a panel that flickers open twice.
  Result:
- **SIM-22. The party's names come from the library alone (FB2-KC-01, LibKa0s#104).** On Retail,
  `/kcd sim start pull` and step through → the party is still **Sampleblade**, **Samplehunter**,
  **Mockflame** and **Mockshield**, in the same order of kicks as SIM-20. On WoW Forever,
  `/kcd sim start pull` → the kicks are **Mockflame Samplewick**'s Counterspell and **Mockshield
  Sampleforge**'s Shield Bash, taking turns. `/kcd sim start leave` → the Warrior leaves on both
  clients. Fail: a different name, a lua error naming `modules/SimScenario.lua`, or a step label with a
  blank name. Result:
- **SIM-23. The sim strip docks on the hidden drag strip's slot (PS-KC, LibKa0s#120, Widgets minor 31).**
  `/kcd lock`, the defaults, `/kcd sim start pull` → on each grid the cyan strip sits 2 px above the
  unit label, centered, as wide as the drag strip would be (the grid, or the drag strip's natural
  width over a narrow grid), never over the label or the icons. Set the Target cast bar FREE and
  restart → the bar carries its own cyan strip above it. Stop, move the grid (unlock, drag, lock) to
  the top edge of the screen and start again → the grid's cyan strip sits under the display, below
  the cast bar. Change the Target spell list mid-session (add a spell) → the strip follows the grid's
  new width. `/kcd sim stop` → every strip goes. Fail: a cyan strip over the label, the icons or the
  cast bar, one off the screen's top, one left behind after the stop, or a Lua error. Result:
- **SIM-24. The spell-list resets refuse while a session runs (test and sim re-look 2026-12-09, TS-1; H5).**
  `/kcd lock`, `/kcd sim start pull`, and while it plays: `/kcd spells reset` → *End the simulation first
  (/kcd sim stop).* prints and the list is unchanged; `/kcd spells resetall` → the same line, nothing
  reset; `/kcd config` → Spells → **Defaults** → **Yes** → the same line in chat, and the page's rows are
  unchanged. The session keeps playing through all three. `/kcd sim stop`, then each of the three again
  → each resets as before. Fail: a reset that runs during the session, a refusal that stops the session,
  or a reset refused once the session has stopped. Result: pass (owner-marked 2026-12-10)
- **SIM-25. A cast pushed back in the `boss` scenario (test and sim re-look 2026-12-09, TS-3).**
  `/kcd lock`, open the step panel with `/kcd sim`, pick `boss` and play it step by step from the
  panel. At "Hollow King: cast 4" the target bar starts filling; at the next
  step, "Hollow King's cast is pushed back", the bar's fill steps back (the cast now ends a second
  later) and its time text grows by a second. Your kick at the next step still ends the cast. Let a
  second run play on its own at a **Simulation step delay** of 4 → the pushed-back cast is still on the
  bar when the kick lands. Fail: a bar that does not move at the pushback, a cast that ends at its old
  end, or a Lua error. Result: pass (owner-marked 2026-12-10)
- **SIM-26. Test mode and the simulator never show your character's name (RV-KC, LibKa0s#138).**
  `/kcd unlock` → the grids, cast bars, drag strips and labels show placeholder content and nowhere your
  character's name or realm (the label shows its own text, *Target* / *Focus*). `/kcd lock`, then play
  each of `pull`, `boss`, `miss` and `leave` from the step panel → the narration lines, the step panel,
  the sim strip, the cast bars and the icon tooltips name only the sample party and enemies, never
  you by name or realm (on WoW Forever, nor your surname). Fail: your name, surname or realm anywhere
  on screen or in chat while unlocked or during a session. Result: pass (owner-marked 2026-12-16)
- **SIM-27. Your item beside your kick: the `item` scenario (test and sim re-look 2026-12-14, TS-1).**
  Put a Healthstone on your list (`/kcd spells add item:5512`), then **use or bank every Healthstone
  you carry**, so the real client has none. `/kcd lock`, `/kcd sim` → the step panel lists *Your item
  beside your kick*; pick it and play it step by step. From the first step the Healthstone's icon is
  on the Target grid, ready, though you carry none, and the panel's item rows read *You use
  Healthstone* and *The cooldown ends: Healthstone is ready* (before the session starts they read
  *your item*). At *You use Healthstone* the icon takes the cooldown swipe, countdown, tint and alpha
  a spell's cooldown takes, and `[sim] You use Healthstone.` prints. At *You no longer have
  Healthstone* the icon leaves the grid; at *You have Healthstone again, still cooling* it comes back
  with its swipe still running (TS-2). Your kick then lands beside it with both icons cooling. At *The
  cooldown ends* the item icon reads ready again while the kick still cools. Repeat with a listed,
  worn trinket instead of the Healthstone: it leaves and comes back the same way. Fail: no item icon
  in the session, an icon that never cools, stays through *no longer have* or never comes back, a step
  label that still says *your item* during the session, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **SIM-28. The `item` refusal, and your real items after the stop (test and sim re-look 2026-12-14,
  TS-2, TS-3).** With no item on your list (`/kcd spells remove item:5512` if SIM-27 added it):
  `/kcd sim start item` → one line, *Your list tracks no item: add one with /kcd spells add item:5512
  (a Healthstone), then start again.*, and no session starts; `/kcd sim start pull` still starts (stop
  it). Add the Healthstone back and disable its row on the Spells page → the same refusal; enable it.
  With the Healthstone listed and none carried: `/kcd sim start item`, then `/kcd sim stop` at any
  step → the Healthstone's icon leaves the grid at once (you carry none). Make or take one Healthstone
  so you carry it, `/kcd sim start item`, play to *You no longer have Healthstone* (the icon goes),
  then `/kcd sim stop` → the icon is back at once, in its real cooldown state, with no `/reload`.
  Fail: an icon the session drew that stays after the stop, a carried item hidden after the stop, or
  a Lua error. Result: pass (owner-marked 2026-12-16)
- **SIM-29. The sim strip clears a large label (test and sim re-look 2026-12-14, TS-6; KC-35).** On
  the Text label page set the Target label's font size to the slider's top value, with the default
  anchor (the label above the grid). `/kcd lock`, `/kcd sim start boss` → the cyan **Simulation**
  strip sits above the label's text, its bottom clear of the letters' tops, never across the text or
  the icons; the label's bottom stays 12 px over the grid. Afterwards, set the label back to the size
  it had. Fail: a strip over any part of the label's text, a strip between the label and the grid, or
  a Lua error. Result: pass (owner-marked 2026-12-16)
- **SIM-30. A session under live fades (test and sim re-look 2026-12-16, TS-2).** General → Window:
  Fade-in and Fade-out at **1**. General visibility **When the tracked unit is casting an
  interruptible spell** (the default), `/kcd lock`. `/kcd sim start miss`, pause on the step panel,
  and click the steps one by one, waiting out each second unless this says otherwise. At *Shadowcaster
  starts an uninterruptible cast* → for the whole second no icon and no cast bar shows. At
  *Shadowcaster's shield breaks* → the grid and the bar come up. At *Interrupt Shadowcaster with
  your kick* (the second one, which lands; while a session runs the row names your kick's spell) →
  both gone at once. Click *Shadowcaster casts again* → both start fading in; click the next kick
  step and then *Shadowcaster's shield goes up* within that second → both drop to nothing at once,
  mid-fade. At *Shadowcaster's cast completes* → still nothing, and nothing fades. `/kcd sim stop`.
  Then visibility **Always**, `/kcd sim start pull` and let it play → the Target and Focus bars fade
  in at each cast and fade out after each kick. `/kcd sim stop`. Last, with the session stopped and
  `/kcd config` open on General → Master controls: `/kcd sim panel` opens the idle step panel (the
  **Sim mode** box ticks); `/kcd sim panel` again → the panel fades out over a second, and the box
  unticks **at once**, not when the fade ends (TS-4). Fail: an icon or bar that flashes up during
  the uninterruptible cast or after the shield goes up, a bar that pops in or out at once under
  Always, a box that stays ticked while the panel fades, or a Lua error. Client: both. Result: pass (owner-marked 2026-12-17)
- **SIM-31. A stop mid-cast takes the cast bar with it (test and sim re-look 2026-12-16, TS-1).**
  General → Window: Fade-in and Fade-out at **1**. General visibility **Always**, `/kcd lock`, no
  target (or a friendly one). `/kcd sim start pull`, pause on the step panel, and click steps until
  *Shadowcaster starts a cast* has played (the Target bar shows the cast and the cyan strip is up).
  `/kcd sim stop` → the cast bar, its spell name and icon go **at once**, together with the strip;
  nothing fades out after the strip is gone. Repeat with visibility **When the tracked unit is
  casting an interruptible spell** → the same, at once. Then, with no session, target a hostile
  caster under **Always** → its bar still fades in and out over a second (FADE-6 unchanged). Fail: a
  bar (or a grid) still drawing the session's cast for any part of a second after the stop, or a Lua
  error. Client: both. Result: pass (owner-marked 2026-12-17)
- **SIM-32. The item count moves in `item` (test and sim re-look 2026-12-26, TS-1).** Units →
  Target → Icons → Annotations: tick **Show item count** (Show charges on). Track a Healthstone or a
  potion on your list, `/kcd lock`, no target. `/kcd sim start item` → once the item shows, its badge
  reads **3**; on *You use your item* it drops to **2** as the cooldown starts; on *You no longer have
  your item* the icon goes; on *You have your item again, still cooling* it is back at **2**. With a
  trinket you wear tracked instead, the badge reads **1** throughout. Fail: a badge that reads 1 and 0
  only, a count that never moves on the use, or a Lua error. Client: both. Result: ruled passed (owner, 2026-12-26)
- **SIM-33. The cast bar hold inside a session (test and sim re-look 2026-12-26, TS-2 and TS-3).**
  Units → Target → Cast bar → General: set **Hold after a cast** to **1.0**. General visibility
  **Always**, `/kcd lock`, no target. `/kcd sim start pull` → each cast your kick or a party kick
  interrupts on the Target bar stays frozen where it stopped for about a second, then goes; a recast
  replaces a frozen bar at once. Start again, pause, and click steps until *Interrupt Shadowcaster
  with your kick* has played (the bar is frozen); `/kcd sim stop` straight away → the frozen bar goes
  at once with the strip and does not come back a second later. Fail: a kicked bar that hides at
  once with the hold set, a frozen bar that outlives the stop or reappears after it, or a Lua error.
  Client: both. Result: ruled passed (owner, 2026-12-26)
- **SIM-34. A friendly caster, and a kick you cannot use (test and sim re-look 2026-12-30, TS-2 and
  TS-3).** General visibility **When the tracked unit is casting an interruptible spell** (the
  default), `/kcd lock`, no target. Units → Target → Icons → Ready glow: set **Primary glow trigger**
  and **Secondary glow trigger** to *Always*. `/kcd sim start friend`, pause on the step panel and
  click the steps one by one. At *Samplemender starts a heal: nothing to kick* (a second name follows
  on WoW Forever) → no grid and no cast bar. At *Shadowcaster starts a cast* → the grid and the bar
  come up and your kick glows. At *Your kick cannot be used* → your kick's glow goes out, with no
  swipe and no countdown. At the kick step after it → chat says *your kick cannot be used right now*
  and the cast bar carries on. At *Your kick can be used again* → the glow is back. At the next kick
  step → the cast bar ends and your kick starts its cooldown. `/kcd sim stop`, then set both glow
  triggers back. Fail: an icon or a bar during the heal, a glow on the kick while it cannot be used,
  a swipe at that step, a refused kick that ends the cast, or a Lua error. Client: both. Result: pass (the owner's word, 2027-01-01)
- **SIM-35. An empowered cast in `friend` (test and sim re-look 2026-12-30, TS-1; Retail only).** The
  set-up of SIM-34. `/kcd sim start friend` and play to *Shadowcaster starts an empowered cast* → the
  Target bar shows Eternity Surge and runs down as a channel does. At the party kick after it → the
  bar goes, and chat names the party member who kicked. Start again, pause at the empowered cast and
  wait five seconds → the bar runs out and goes by itself. On WoW Forever `friend` ends with your kick
  and has no such step. Fail: no bar for the empowered cast, a bar left on screen after it ends, or a
  Lua error. Client: Retail. Result: pass (the owner's word, 2027-01-01)

## DIAG

- **DIAG-1. `/kcd debug spells`.** → `Cooldowns: class=<CLASS> spec=<SPEC> (<specID>)`, then one line
  per watched spell: `[<id>] <name> ready=… active=… cdObj=yes|nil chargeCdObj=yes|nil charges=…`,
  charges maybe `<secret>` in combat, and no remaining-time field. Result: pass (owner-marked 2026-10-10).
  Amended 2026-11-18 (AD-79-KC, LibKa0s#79): the same lines now land in the debug console under a
  `/kcd debug spells` header, not in chat (DIAG-49). Result: pending
- **DIAG-2. `/kcd debug castbar`.** Target a hostile caster mid-cast → `castbar state (target)`, the
  cast record with `current.notInterruptible: type=…, isSecret=…`, then `configured colors` and
  `live SetStatusBarColor values` for both states. With no cast the dump stops at
  `no active cast tracked (current = nil)`. Set a hostile caster as focus: `/kcd debug castbar focus` →
  `castbar state (focus)`, and `/kcd debug interrupt focus` dumps the focus unit's cast info; a bare
  `/kcd debug castbar` still reports the target. `/kcd debug castbar bogus` → `unknown unit 'bogus',
  expected target or focus` and no dump. Result: pass (owner-marked 2026-10-10). Amended 2026-11-18
  (AD-79-KC, LibKa0s#79): each dump now lands in the debug console under its `/kcd debug castbar` or
  `/kcd debug interrupt` header, with one chat pointer (DIAG-49); the `unknown unit` refusal is still a
  chat line and writes nothing to the console. Amended 2026-11-18 (AD-79-KC review): with no target,
  `/kcd debug castbar` and `/kcd debug interrupt` each print the one chat line `no target` (and
  `... focus` with no focus, `no focus`), with no pointer and nothing in the console. Result: pending
- **DIAG-3. Logging is session-only.** `/kcd debug on` → chat says `debug logging ON` and the `[Tag] …`
  trace lines go to the console, not chat; `off` → `debug logging OFF` and they stop; `toggle` flips
  it. `/reload` → off again; no saved setting holds it. Result: pass (owner-marked 2026-10-10)
- **DIAG-4. `/kcd debug window`.** → the console opens and closes; logging keeps its state either way.
  Result: pass (owner-marked 2026-10-10)
- **DIAG-5. `/kcd debug events`.** → `no rejected events` on a live client, in chat (a one-line
  answer; a non-empty list is a report in the console, AD-79-KC, tested headless). `/kcd debug on`, `/reload`,
  turn it on again → the `[Init]` line ends at `profile '<name>'` with no `rejected event(s)` clause.
  Result: pass (owner-marked 2026-10-10)
- **DIAG-6. Bare `/kcd debug`.** → the console toggles and the debug subcommand list prints. Result: pass (owner-marked 2026-10-10)
- **DIAG-7. The combat trace.** Debug on, console open. Enter and leave combat → one
  `[Combat] entered`, one `[Combat] left`; nothing at login, nothing per tick. Result: pass (owner-marked 2026-10-10)
- **DIAG-8. A section's Defaults logs a count.** Move two Cast bar settings, press Cast bar's Defaults
  (Target in the band) → one `[Set] reset castbar: 2 rows`, no per-row `[Set]`. Again →
  `[Set] reset castbar: 0 rows`. Result: pass (owner-marked 2026-10-10)
- **DIAG-9. Reset all logs one line.** Move three settings, Reset all settings (or `/kcd resetall`) →
  exactly one `[Set] reset profile '<name>' to defaults (3 rows)`, no `[Set] reset all` and no
  `[Profile] switched`. Again at once → `(0 rows)`, never the schema's size. Result: pass (owner-marked 2026-10-10)
- **DIAG-10. The reset mute does not stick.** After DIAG-9, `/kcd set locked true` → its own
  `[Set] locked = true`. `/kcd set locked false` and press General's Defaults within a third of a
  second → `[Set] locked = false` prints before `[Set] reset general: …`. Result: pass (owner-marked 2026-10-10)
- **DIAG-11. The cast and grid traces.** `target_casting_interruptible`; the target starts and stops an
  interruptible cast → at the start one `[Cast] [target] cast gate: interruptible on` (`interruptible
  secret (combat-tainted)` where the client hides the flag), at the stop one
  `[Cast] [target] cast gate: interruptible none (no hostile cast)`; one
  `[IconGrid] [target] visibility target_casting_interruptible: shown` or `…: hidden` each time the
  grid's shown state actually changes; nothing on refreshes that move neither. (Since 2026-12-31 this mode joins the two
  lines; DIAG-53 checks that.) Result: pass (owner-marked 2026-10-10)
- **DIAG-12. The open trace.** `/kcd config` out of combat → one `[Open] settings panel` per open. Result: pass (owner-marked 2026-10-10)
- **DIAG-13. The spell-list traces.** On the Spells page add, toggle, recategorize, drag, remove and
  reset a spec → exactly one write line each: `[Spells] add <id> to <CLASS>/<SPEC>: N spells`,
  `enable/disable <id> in …`, `category <id> = <cat> in …`, `move <from> -> <to> in …`,
  `remove <id> from …: N spells`, `reset <CLASS>/<SPEC>: N spells`. `/kcd spells remove` and
  `/kcd spells reset` log the same lines; `/kcd spells resetall` logs one
  `[Spells] resetall: N lists, M spells`. The page's drag list also traces its own gesture and
  repaint (`[Spells] grab …`, `drop …`, `released …`, `painted …`); those are not writes. Result: pass (owner-marked 2026-10-10)
- **DIAG-14. The setting trace.** Change a setting → one debounced `[Set] …` line after it settles; no
  echo, no per-keystroke lines. Result: pass (owner-marked 2026-10-10)
- **DIAG-15. No spam.** 30 s+ in combat with no target casts → no `[Combat]`, `[Cast]` or `[IconGrid]`
  lines beyond the transitions already logged. Result: pass (owner-marked 2026-10-10)
- **DIAG-16. The console header.** `/kcd debug window` → the title bar's `Debug: ON` (green) or
  `Debug: OFF` (red) label is there; Esc closes the window. Opening it raises no error. Result: pass (owner-marked 2026-10-10)
- **DIAG-17. The line counter and its cap.** Grow the log (debug on in combat) → the bottom-right reads
  `N / 3000 lines`, rising one per line; Clear → `0 / 3000 lines`, log empty. Fill it past the cap (a
  long combat, or twenty-odd `/kcd diagnostics`) → `3000 / 3000 lines` and it stays there; Copy opens
  without a hitch. Result: pass (owner-marked 2026-10-10)
- **DIAG-18. The scrollbar tracks.** With more lines than fit, wheel up and down → the thumb moves with
  it; drag the thumb → the log follows; no flicker. Thumb at the bottom is newest, at the top oldest.
  Result: pass (owner-marked 2026-10-10)
- **DIAG-19. Inert when it fits.** After Clear → the scrollbar still shows, thumb parked, ignoring wheel
  and drag, and the right gutter keeps its width. Result: pass (owner-marked 2026-10-10)
- **DIAG-20. The shared window edge.** On **Ka0s Default**, the console reads as a flat 1px black border
  with a 1px light-gray highlight inside it and a gold "KickCD — Debug" title on a dark gold band,
  with no line under the title (DIAG-46). Beside a second Ka0s addon's console on Ka0s Default →
  border, highlight, band and title are
  indistinguishable. A difference means a host passing `applySkin` again or `libs/LibKa0s` drifting
  from `../LibKa0s` (fix upstream and re-vendor, never in `libs/`). Under any other skin the console
  wears KickCD's skin (SKIN-11). (Amended by KC-05, 2026-10-29: the console paints for the skin owner,
  its descriptor's `addonName`.) Rewritten by R4-SEP (LibKa0s v1.85.0 round 4 re-cut): the band is the
  dark gold gradient and the gray divider is gone. (Amended by WT-KC, 2026-12-18: the title reads the
  plain name, without "Ka0s"; WT-1.) Result: pass (owner-marked 2026-12-19)
- **DIAG-21. The title bar marks.** → left to right Copy, Clear, settings and close: four small glyphs
  from `libs/LibKa0s/media/icons/`, one size and one pitch, in the skin's mark tint. Hover each → it
  brightens and a tooltip opens above it: *Copy the log*, *Clear the log*, *Open settings* and *Close*.
  A `×`, a `*`, or the words Copy and Clear, means `addonName = addonName` fell out of
  `core/DebugLogSetup.lua`'s descriptor. Result: pass (owner-marked 2026-10-10). Amended 2026-11-17
  (AD-86-KC review): LibKa0s v1.105.0 (DebugLogWindow minor 5, LibKa0s#86, SR-L2) builds the marks
  through HeaderButtons, adds the settings mark and gives every mark a tooltip; the settings mark's
  click is DIAG-48. Result: pending
- **DIAG-22. The copy window's close.** Click copy → `KickCDDebugCopyWindow` opens with a read-only box,
  and its close is the same mark. Result: pass (owner-marked 2026-10-10). Amended 2026-11-17 (AD-86-KC
  review): a settings gear now sits left of that close (WidgetsCopyWindow minor 6, LibKa0s#86), the
  console's gear pixel for pixel; its click is DIAG-48. Result: pending
- **DIAG-23. The perf panel's close.** `/kcd perf start` → the step panel has exactly one close control,
  top right, level with the title about 6 px in: the same `close` mark as the console's, pixel for pixel
  side by side. A `×` means `addonName` stopped reaching the library's `PerfPanel`. Result: pass (owner-marked 2026-10-10).
  Amended 2026-11-17 (AD-86-KC review): still one close, now with a settings gear left of it (PerfPanel
  minor 14, LibKa0s#86), the console's gear pixel for pixel; its click is DIAG-48. Result: pending
- **DIAG-24. The perf close only hides.** Click it → the panel hides, the run is not canceled, and
  `/kcd perf report` still has the capture. Result: pass (owner-marked 2026-10-10)
- **DIAG-25. The console face is monospace.** → timestamps and `[tags]` line up in a column. A
  proportional face is the honest fallback (`media/fonts/` missing from the payload); no text at all is
  the failure. Result: pass (owner-marked 2026-10-10)
- **DIAG-26. The perf strings.** `/kcd perf start mylabel` → `perf run STARTED — <YYYY-MM-DD HH:MM>
  mylabel`; `/kcd perf finish`, then `/kcd perf report` → the report's `capture:` line names the same
  label. `/kcd perf start` with no label → the start line carries the timestamp alone (the library
  always stamps one, so `unlabeled` never shows); `/kcd perf cancel` → `perf run CANCELED — nothing
  saved`, one L. A doubled L means the string did not come from the vendored payload. Result: pass (owner-marked 2026-10-10)
- **DIAG-27. The README's bug-report steps.** From a fresh `/reload` with the console closed, follow
  README → *Reporting a bug* word for word → every step works and the paste holds the trace and the
  whole report. Result: pass (owner-marked 2026-10-10)
- **DIAG-28. `/kcd diagnostics` keeps the trace and copies clean.** Debug on, a few target casts, then
  `/kcd diagnostics` → the console opens if closed; the trace sits above
  `==== Ka0s KickCD diagnostics begin ====`; chat prints *Diagnostic report written to the debug
  console: N lines. Use Copy to share it.* Copy and paste → the trace, both markers
  (`==== Ka0s KickCD diagnostics end: N line(s) ====`), no `|c` escapes, and the counts agree. Result: pass (owner-marked 2026-10-10)
- **DIAG-29. The report's shape.** → `[State]` first after the `[Diag]` identity lines, sections in
  [debug.md](debug.md#kcd-diagnostics-the-report-debug-logging-14)'s order, no `section <name> failed`,
  about 100 to 200 lines on a default profile. Result: pass (owner-marked 2026-10-10)
- **DIAG-30. Ungated.** `/kcd debug off`, `/kcd diagnostics` → the full report, begin to end marker,
  with nothing missing: it lands whatever the flag read before the run. The run turns logging on
  first (DIAG-40), so afterwards the header reads `Debug: ON`. Result: pass (owner-marked 2026-10-10)
- **DIAG-31. While disabled, both forms.** `/kcd disable`, `/kcd diagnostics`,
  `/kcd debug diagnostics` → both write a full report; the state line reads
  `enabled stored=false, stood down=true, holds=…`; `cooldowns`, `icongrid`, `castbar` and `unitlabel` each
  print one `stood down: …` line; nothing stands up. `/kcd enable`. Result: pass (owner-marked 2026-10-10)
- **DIAG-32. No alias.** `/kcd diag` → `unknown command 'diag'` and the help index;
  `/kcd debug diag` → the unknown-word line and the debug list. Neither writes a report. Result: pass (owner-marked 2026-10-10)
- **DIAG-33. The long alias and any case.** `/kickcd diagnostics`, `/kickcd debug diagnostics` and
  `/kcd DIAGNOSTICS` → each writes the same report. Result: pass (owner-marked 2026-10-10)
- **DIAG-34. The console resizes.** `/kcd debug window` → a small grip sits in the bottom-right corner,
  clear of the `N / 3000 lines` counter. Drag it out and in on both axes → the window follows; the log,
  the scrollbar and the title-bar controls follow their edges, the counter and the thumb stay in step,
  and the lines and scroll position are kept. Drag it as small as it goes → it stops while the title and
  every title-bar control still fit side by side and a few lines show; nothing overlaps. Result: pass (owner-marked 2026-10-10)
- **DIAG-35. The console's size is for the session.** Resize the console, close it (Esc or the close
  mark) and reopen it → the same size, not the default. `/reload`, reopen → back at 700 × 344. Drag the
  window somewhere, resize it, `/reload` → the default size again, and the position behaves as it did
  before this change. `WTF/Account/<ACCOUNT>/SavedVariables/KickCD.lua` holds no console size. Result: pass (owner-marked 2026-10-10)
- **DIAG-36. Each console is its own.** Beside a second Ka0s addon's console (DIAG-20), resize KickCD's →
  the other keeps its size; resize the other → KickCD's does not move. Result: pass (owner-marked 2026-10-10)
- **DIAG-37. The copy window resizes.** Click copy → `KickCDDebugCopyWindow` has the same grip. Drag it
  on both axes → the text box widens and narrows with it, the scroll bar's down arrow stays clickable
  above the grip, and there is a minimum it will not go under. Close and reopen it → the same size;
  `/reload`, open it again → the default size. Resizing it leaves the console's size alone. Result: pass (owner-marked 2026-10-10)
- **DIAG-38. The perf panel resizes in width only.** `/kcd perf start` → the step panel has a grip in
  its bottom-right corner. Drag it → the width changes and every step row stretches to the new width;
  the height does not move, and the panel will not go narrower than it opened. `/kcd perf hide`,
  `/kcd perf show` → the same width; `/kcd perf cancel`, `/reload`, `/kcd perf start` → the default
  width again. Result: pass (owner-marked 2026-10-10)
- **DIAG-39. The Diagnostics link.** Bare `/kcd debug` → in the title bar, top left, the word
  **Diagnostics** sits just right of the `Debug: ON` / `Debug: OFF` label with a small gap, drawn
  orange in the same plain text as that label: no button art, border or background. Hover it → it
  brightens; move off → orange again. With logging off, click it → logging turns on first: the label
  reads `Debug: ON`, chat prints `debug logging ON`, and the console gains `[Debug] logging enabled`
  and the `[Init]` summary; then the report is written after them (begin to end marker, as DIAG-28,
  its header reading `debug logging: on`) with the one chat line giving its line count. Click it
  again → the report appends once more, with no second `logging enabled` line. Toggle the label
  between ON and OFF → the gap after it holds for either word. Drag the console in as far as it goes
  (DIAG-34) → the link still fits beside the label and the title. Result: pass (owner-marked 2026-10-10)
- **DIAG-40. Diagnostics turns logging on for the session.** `/reload` → logging is off (DIAG-3).
  `/kcd diagnostics` → chat prints `debug logging ON`, then the report's line-count line; the console
  holds `[Debug] logging enabled` and the `[Init]` summary ahead of the begin marker, the header reads
  `debug logging: on`, and the title-bar label reads `Debug: ON`. Change a setting → a `[Set]` line
  streams. `/reload` → logging is off again. `/kcd debug diagnostics`, or the console's Diagnostics
  link (DIAG-39) → the same: logging on for the session. `/reload` once more, then `/kcd debug on` and
  `/kcd diagnostics` → the report appends with no second `logging enabled` line. `/kcd debug off` →
  logging stops, and nothing turns it back on until the next report or `/kcd debug on`. Result: pass (owner-marked 2026-10-10)
- **DIAG-41. A Slash refusal shows in the console.** `/kcd debug on`, `/kcd debug window`. Type
  `/kcd frobnicate` → chat prints `unknown command 'frobnicate'` and the help index, and the console
  gains one `[Cmd] refused frobnicate: unknown verb` line. `/kcd set locked banana` → one
  `[Cmd] refused set locked: parse` line. `/kcd disable`, then `/kcd lock` → chat prints the disabled
  line, and the console gains one `[Cmd] refused lock: disabled`; `/kcd enable`. In combat,
  `/kcd profile Default` (with a second profile active) → `Can't switch profiles in combat.` in chat
  and one `[Cmd] refused profile Default: in combat`. No refusal is written twice, and none has a
  second line beside it naming the same verb. Result: pass (owner-marked 2026-10-10)
- **DIAG-42. A Lifecycle edge shows in the console.** `/kcd debug on`, `/kcd debug window`.
  `/kcd disable` → one `[Lifecycle] stood down: added disabled (holds: disabled)` line and no
  `[State] stood down` line. `/kcd disable` again → no new `[Lifecycle]` line (nothing changed).
  `/kcd enable` → one `[Lifecycle] stood up: released disabled (holds: none)`. Result: pass (owner-marked 2026-10-10)
- **DIAG-43. State lines land at the first enable.** `/reload`, then `/kcd debug on` → after
  `[Debug] logging enabled` and the `[Init]` summary, the console holds one `[Launcher] registered`
  line. `/kcd debug off`, `/kcd debug on` → no second `[Launcher] registered`. With
  `libs/LibCustomGlow-1.0` renamed aside and a `/reload`, `/kcd debug on` → one
  `[Init] LibCustomGlow-1.0 absent; no icon glows` line, and the `[Init]` summary carries no
  `missing` clause. Restore the folder. Result: pass (owner-marked 2026-10-10)
- **DIAG-44. Clear re-arms the change-gated lines.** `/kcd debug on`, `/kcd debug window`, open the
  settings on the General page. Drag the master scale slider back and forth → at most one
  `[Cooldowns] rebuild …` line, however long the drag. Click the console's clear control, then nudge
  the slider → exactly one `[Cooldowns] rebuild …` line, although the watched list did not change;
  keep dragging → no more. Result: pass (owner-marked 2026-10-10)
- **DIAG-45. The interrupt dump's secret sentinel.** In combat, target a hostile caster whose cast
  flags are secret and type `/kcd debug interrupt` → every secret-tainted position reads
  `isSecret=true  value=<secret>`, with no Lua error, the same spelling as `charges=<secret>` in
  `/kcd debug spells` (both are LibKa0s-Core's `NS.SECRET` now). Result: pass (owner-marked 2026-10-10)
- **DIAG-46. No line under any window title (R4-SEP).** On **Ka0s Default**, `/kcd debug window` → the
  console's title band meets the log with no line between them, like the Skin Tester showroom's. Copy
  → the copy window has none either; `/kcd perf` → nor has the step panel; `/kcd skin` → nor has the
  skin picker. Repeat under any other skin → no line under any of the four titles. KickCD draws no
  window of its own (the icon grids, cast bars and unit labels are HUD), so these are the library's
  windows: a line is
  `libs/LibKa0s` drifting from `../LibKa0s`. The settings pages keep their header rule. Result:
- **DIAG-47. The library windows' header band (R5-RV; LibKa0s R5-L1 to R5-L3).** On **Ka0s Default**,
  `/kcd debug window` → the console's title band is darker than round 4's, sits flush inside the 1 px
  edge with no strip of body color between the edge and the band, and the title and close button sit
  on the band's vertical middle. Copy → the copy window matches; `/kcd perf start` → the perf panel matches;
  `/kcd sim` → the step panel matches; `/kcd skin` → the skin picker matches. Repeat under **Obsidian**
  and **EllesmereUI** → each of the five windows shows one band, and its header children stay centered
  on it. Fail: a body-color strip above or beside the band, two bands, a title or close sitting high
  or low on the band, or a window with no band. KickCD draws no window of its own, so a miss is
  `libs/LibKa0s` drifting from `../LibKa0s`. Result:
- **DIAG-48. Each library window's settings mark opens KickCD's settings (AD-86-KC review; LibKa0s#86).**
  Out of combat, with the settings panel closed: `/kcd debug window` → click the console's gear (left
  of its close) → KickCD's settings panel opens, the console stays up. Copy → click the copy window's
  gear → the copy window closes and KickCD's panel opens. `/kcd perf start` → click the step panel's
  gear → KickCD's panel opens and the run goes on (`/kcd perf report` still has it). `/kcd sim start` →
  click the step panel's gear → KickCD's panel opens. Each gear's tooltip says *Open settings*. Beside
  a second Ka0s addon's console (DIAG-20), its gear opens that addon's panel and KickCD's opens KickCD's.
  In combat, click the console's gear → the gray refusal line and no panel. The library's gears open
  the opener the launcher registered under the addon's name (Core's registry), so this passes only
  while `core/LauncherSetup.lua`'s `name` is `addonName`, the folder name every one of these windows
  is owned by: another addon's panel, or nothing at all, means the two have parted. The skin picker's
  gear is SKIN-24's. Result:
- **DIAG-49. Reports go to the console with one chat pointer (AD-79-KC, LibKa0s#79).** Debug logging
  off (`/kcd debug off`), the console closed. Run `/kcd spells list`, then `/kcd debug spells`,
  `/kcd debug castbar` and `/kcd debug interrupt focus` in turn → each time the console opens if it was
  closed, the read-out lands there under a `/kcd <verb>` header (`/kcd spells list`, `/kcd debug spells`,
  ...) even though logging is off, the console's Debug label still reads OFF, and chat prints exactly
  ONE line: `<verb>: N lines written to the debug console. Use Copy to share it.` Copy → the report
  pastes as plain text. `/kcd spells list WARRIOR nosuch` → `Could not determine class+spec ...` in
  chat and nothing new in the console. `/kcd debug events` on a live client → `no rejected events` in
  chat and nothing in the console. Clear your target, `/kcd debug castbar` → `no target` in chat, no
  pointer, and nothing in the console (the same for `/kcd debug interrupt`). `/kcd list` still prints the settings in chat. Fail: a report's lines
  in chat, a second chat line, logging turned on, or a refusal written to the console. Result: pending
- **DIAG-50. A perf report names its client (LibKa0s v1.132.0, Perf minor 19, LibKa0s#136).**
  `/kcd perf start`, wait a few seconds, `/kcd perf finish`, `/kcd perf report` → the report's context
  block leads with a `client:` line, `Retail (<interface>)` on Retail and `WoW Forever (<interface>)` on
  WoW Forever; on WoW Forever the `who:` line names your whole character (first name and surname) with
  the realm's ruleset, not `Name-`. Fail: no `client:` line, the wrong client, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **DIAG-51. The debug console folds to its title bar (LibKa0s v1.133.0, DebugLogWindow minor 6, LibKa0s#139).**
  `/kcd debug window`, then drag the resize grip to make the console taller. Its title bar reads Copy,
  Clear, the minimize mark, the gear and the close, left to right, each mark drawn (no blank square).
  Hover the minimize mark → *Minimize window*; click it → the log, the scrollbar, the footer and the grip hide,
  the title bar stays where it was and the width does not change, and the mark turns to expand (tooltip
  *Expand window*). Click it again → the console comes back at the height you dragged it to. Fold it, close it
  with the X, `/kcd debug window` → it opens still folded; `/reload` → it opens expanded. In combat the
  mark still folds and expands. The copy window and the sim or perf step panel carry no minimize mark.
  Fail: a mark missing or drawn blank, the title bar jumping, a lost height or width, or a Lua error.
  Result: pending

- **DIAG-52. A cast that shows no bar says why.** `/kcd debug on`, General visibility *In combat*,
  out of combat, target something that casts → one
  `[Castbar] [target] cast not shown: visibility in_combat`, and no more for its later casts. Set *Always* and
  turn the Target cast bar off → at the next cast one `cast not shown: cast bar off`. Turn it back on →
  `cast shown`. Result: pass (the owner's word, 2027-01-01)
- **DIAG-53. One line at each end of a cast, over a real pull.** General visibility *When the
  tracked unit is casting an interruptible spell*, locked, `/kcd debug on`, console cleared; fight a
  few casters → each interruptible cast writes `visibility target_casting_interruptible: shown (interruptible on)` (`interruptible
  secret (combat-tainted)` where the client hides the flag) and then `: hidden`, with no
  `[Cast] … cast gate` line between them unless the cast changed while it ran. Result: pass (the owner's word, 2027-01-01)
- **DIAG-54. A grid that is already hidden says so.** *In combat*, out of combat, logging off, the icons
  hidden. `/kcd debug on`, then change target → one `[IconGrid] [target] visibility in_combat: hidden`.
  `/kcd unlock` → `[IconGrid] [target] visibility: shown (unlocked)`; `/kcd lock` → the hidden line
  again. Result: pass (the owner's word, 2027-01-01)
- **DIAG-55. What an update changed.** Log in for the first time with KickCD's saved file set aside →
  `/kcd debug on` → after `[Init]`, one `[Migrate] at login: schema v0 -> v10; …; N spell lists seeded`.
  `/reload`, `/kcd debug on` → no `[Migrate]` line. A loading screen with logging on → one
  `[State] loading screen: …`. Put the saved file back afterwards. Result: pass (the owner's word, 2027-01-01)
- **DIAG-56. The cooldowns report in combat (secret names).** In combat against a target you can
  interrupt, `/kcd debug spells` and `/kcd diagnostics` → every watched spell has its row, with its
  name or `<secret>`, no `section cooldowns failed` line and no Lua error. Result: pass (the owner's word, 2027-01-01)

## DEGRADED

Before the rename, `/kcd set units.target.castbar.anchorMode FREE`. With the library gone the degraded
`/kcd set` writes only `enabled` and `locked`, and the settings panel does not open, so the anchor mode
cannot be changed afterwards; an earlier reset puts it back to Primary. Then rename `libs/LibKa0s` to
`libs/LibKa0s_off` and `/reload` before DEGRADED-1.

- **DEGRADED-1. It degrades, it does not error.** → zero Lua errors at login; `/kcd` answers and the host
  verbs work. Result: pass (owner-marked 2026-10-10)
- **DEGRADED-2. `/kcd list`.** → exactly `/kcd list is unavailable: the LibKa0s library did not load.`,
  tagged `[KCD]`. Result: pass (owner-marked 2026-10-10)
- **DEGRADED-3. Disable and enable.** `/kcd disable` → `enabled = false`, the grids go, no error.
  `/kcd lock` → `Ka0s KickCD is disabled — enable it with /kcd enable`. `/kcd enable` →
  `enabled = true`, the grids return. Result: pass (owner-marked 2026-10-10)
- **DEGRADED-4. Lock and unlock.** `/kcd unlock`, `/kcd lock` → each confirms and moves the lock.
  Result: pass (owner-marked 2026-10-10)
- **DEGRADED-5. Plain help rows.** `/kcd help` → rows read `/kcd <verb>  <desc>`: white, two spaces, no
  em-dash separator between verb and description (a description may carry its own em dash, as
  `disable`, `get`, `set`, `reset`, `spells`, `debug` and `perf` do). Result: pass (owner-marked 2026-10-10)
- **DEGRADED-6. One notice.** → the missing-library notice appears exactly once per session, naming
  `libs/LibKa0s`, however many lines print after it. Run DEGRADED-11's dump too: the notice comes
  before the dump, never once per dump line. Result: pass (owner-marked 2026-10-10)
- **DEGRADED-7. The same sentence as the other addons.** Do the same rename on AbsorbTracker and
  ConsumableMaster → all three state the cause (`NS.LIBKA0S_MISSING`) identically, differing only in the
  addon name and the trailing consequence. Result: pass (owner-marked 2026-10-10)
- **DEGRADED-8. Each seam names its own consequence.** `/kcd config` → opens nothing, one line about the
  settings panel; `/kcd debug` → its line about the debug console window; `/kcd perf` → its line
  saying performance measurement is unavailable. Result: pass (owner-marked 2026-10-10)
- **DEGRADED-9. No report.** `/kcd diagnostics` and `/kcd debug diagnostics` → each prints
  `/kcd diagnostics is unavailable: the LibKa0s library did not load.` and nothing else. Result: pass (owner-marked 2026-10-10)
- **DEGRADED-10. No profile verb.** `/kcd profile` and `/kcd profile Default` → each prints
  `/kcd profile is unavailable: the LibKa0s library did not load.` and switches nothing. Result: pass (owner-marked 2026-10-10)
- **DEGRADED-11. The castbar dump prints tagged.** Target anything, `/kcd debug castbar` → the dump
  prints, every line tagged `[KCD]`. A Lua error naming `Castbar_Debug.lua` and a nil `emit` means
  `Util.print` is missing on the degraded path. Result: pass (owner-marked 2026-10-10)
- **DEGRADED-12. The cast bar drags by its body.** Target's anchor mode set to Free before the rename (see
  above), `/kcd unlock` → the Target cast bar's preview shows with no strip, and drags by its body. No
  error. Result: pass (owner-marked 2026-10-10)
- **DEGRADED-13. Restore.** Rename the folder back to `libs/LibKa0s` and `/reload` → the notice is gone
  and the console is back. Result: pass (owner-marked 2026-10-10)
- **DEGRADED-14. Plain sub-help rows.** Run this before DEGRADED-13's restore. `/kcd debug` and
  `/kcd spells` → each prints its sub-list as plain `/kcd debug <verb>  <description>` (and
  `/kcd spells <verb>  <description>`) rows: no color, no em-dash separator, the same shape as
  DEGRADED-5's help rows, and no Lua error. `/kcd debug events` still answers. Result: pass (owner-marked 2026-10-10)
- **DEGRADED-15. The interrupt dump still says `<secret>`.** Run this before DEGRADED-13's restore. In
  combat, target a hostile caster whose cast flags are secret, `/kcd debug interrupt` → the dump prints,
  every line tagged `[KCD]` (in chat: with the library absent a report streams there, DEGRADED-17), and every secret-tainted position reads `value=<secret>` (the stub's
  `NS.SECRET`), with no Lua error. Result: pass (owner-marked 2026-10-10)
- **DEGRADED-16. The HUD on its stored picks (KC-03).** Run this before DEGRADED-13's restore.
  `/kcd unlock` → the grids, cast bar and labels draw what each profile stores, with no skin engine to
  follow. The default picks are Ka0s media since FS-KC-FLIP and the media is inside the missing
  library, so they fall to the client's: GameFontNormal's face and `UI-StatusBar`, with the 2 px Blizzard
  Tooltip edges. No face, texture or border is missing, no Lua error, and no skin picker opens at
  login. A stored shadow does not draw here, which is accepted. `/kcd lock`. Reworded for FS-KC-FLIP:
  the owner's 2026-10-30 pass was for Friz Quadrata and Blizzard Raid Bar. Result: Passed (owner, 2026-11-02)
- **DEGRADED-17. The reports print in chat (AD-79-KC).** Run this before DEGRADED-13's restore.
  `/kcd spells list` and `/kcd debug spells` → each read-out prints in chat, every line tagged `[KCD]`,
  with no `lines written to the debug console` pointer and no Lua error. Result: pending

## LAYER

Frame layering (item 030, KC-ZS): the order the HUD's pieces draw in, from `NS.Const.LAYERS`. Use
`/fstack` over a frame to read its strata and level where a check is hard to judge by eye.

- **LAYER-1. Icon text over the swipe and the border (KIC-Z01, Z02).** Annotations → Show cooldown
  text and Show charges on, a border of thickness 2 or more, a charged spell on cooldown → the
  countdown reads at full brightness while the swipe darkens the icon under it, and the charges badge
  draws over the border edge in its corner, not under it. The border edge is crisp over the swipe's
  sweep, never covered by it. Result: pass (owner, 2026-10-24)
- **LAYER-2. Charges and countdown draw above the proc glow (KIC-Z03, owner CALL-06).** Glow trigger
  `always`, then each of the four glow styles in turn, on a charged spell with the countdown showing →
  the glow draws over the icon, the swipe and the border, and the countdown and the charges badge draw
  over the glow and stay legible. Result: pass (owner, 2026-10-24)
- **LAYER-3. The cast bar's spark and text over its border (KIC-Z04).** A border of thickness 2 or
  more, name and time text at their inside edges, target a hostile caster → the spark and the text
  draw over the border edge rather than being cut by it, and the border is still not tinted by the
  fill color. Result: pass (owner, 2026-10-24)
- **LAYER-4. The cast bar draws over its grid (KIC-Z05).** `/kcd set units.target.castbar.anchorMode
  FREE`, `/kcd unlock`, drag the bar over the icon grid, `/kcd lock`, target a hostile caster with a
  glow showing → the bar draws over the icons and their glow wherever they overlap. `/kcd reset
  units.target.castbar.anchorMode`. Result: pass (owner, 2026-10-24)
- **LAYER-5. A label attached to the cast bar draws on it (KIC-Z06).** Label Attach to → Cast bar,
  anchor and relative point `CENTER` on `CENTER`, target a hostile caster → the label reads over the
  bar's fill and border during the cast; `/reload` and repeat → still on top. Attach to → Icons →
  the label draws over the icons too. Result: pass (owner, 2026-10-24)
- **LAYER-6. The drag strips are on top while unlocked (KIC-Z07).** `/kcd unlock` with the cast bar
  anchored above the grid (a `TOP_*` primary anchor), then with a FREE cast bar dragged over the grid
  → both strips and their `?` marks draw over the icons, the glow and the cast bar; each strip still
  takes the drag and its tooltip, and the `?` mark is not hidden under its strip.
  Result: pass (owner, 2026-10-24)
- **LAYER-7. Retired 2026-10-30: the sim strip it layered was removed** (KC-02 of the skin fonts run,
  ruling D-13; AD-88-KC brought the strip back docked on its display: SIM-12 checks the strip on the
  grids, SIM-19 its stacking and the free cast bar, SIM-13 that the step panel stays up).
- **LAYER-8. Tool windows raise on click and never bury a confirmation (KIC-Z10, LibKa0s LK-01).**
  Open the debug console (`/kcd debug window`), the perf panel (`/kcd perf`) and the sim panel
  (`/kcd sim`) together → clicking each raises it over the other two. General → Reset all settings
  (the confirmation shows), then
  `/kcd debug window` → the confirmation stays above the console. Result: pass (owner, 2026-10-24)
- **LAYER-9. The icon hover tooltip still works (KIC-Z01).** `/kcd lock`, icons Show tooltip on, hover
  an icon → the spell tooltip opens; the text overlay does not take the hover.
  Result: pass (owner, 2026-10-24). Amended 2026-11-18 (AD-92-KC): the tooltip now opens beside the
  display, not off the icon's corner (GRID-24); it still draws over every HUD frame. Result: pending

## SKIN

The skinning rollout's checks (Ka0sAddonsCommonTasks `docs/2026-10-29-SKINNING_ROLLOUT/`, items KC-01 to
KC-05; owner rulings O2 and O3, decisions X3 to X6). Start from a **full client start** after installing
this build (see *Before you start*), and pick skins on `/kcd config` → General → **Skin**. The HUD is
the icon grids, cast bars and unit labels: `/kcd unlock` shows every enabled unit's grid and cast-bar
placeholder whatever the visibility mode, and a hostile caster shows the two cast states. `/kcd lock`
after each check. Every check also fails on a Lua error or a taint warning.

- **SKIN-1. Ka0s Default after the upgrade: the HUD's one visible change (O2, X5; KC-03).** On a
  profile saved by a build before this one, with every HUD font, texture and border left at its
  default, log in on **Ka0s Default** → the HUD changes in exactly these ways and no others: the
  countdown text, the cast bar's spell name and cast time, both unit labels and the charges badge read
  in **Prototype** (a squared, technical face; Oxanium before LibKa0s v1.82.0) instead of Friz Quadrata (the badge's was the client's
  number font); both cast-bar states fill with the **Ka0s Default** bar texture (dim at the top, a
  highlight low on the bar and a short lip) instead of Blizzard Raid Bar, in the same yellow and red;
  both cast-bar states and each icon draw a **flat 1 px edge** in the border color (black) where each
  drew the 2 px Blizzard Tooltip edge (the cast bar keeps an edge under every skin, KC-A1). Sizes, colors,
  opacity, the glow, the layout and every position are as before. The settings pages are as before
  (the Skin tab's **Ignore settings panel** is on). The debug console, perf panel and sim panel keep
  their edge and colors; their text reads in Prototype, the log lines in JetBrains Mono. Fail: any other
  changed color, size or position, a HUD string still in Friz Quadrata, a cast bar on Blizzard Raid
  Bar, or a cast bar with no border or still on the Blizzard Tooltip edge. Re-opened for LibKa0s
  v1.82.0 (KC-01): Ka0s Default's face is Prototype. Re-opened by R3-FIX (LibKa0s v1.85.0 re-cut): the
  edge is 1 px, where it was 2. Result: not run
- **SKIN-2. The reset runs once per profile and keeps your own picks (O2; KC-03).** Before installing
  this build, on a profile `SkinA` set Target's interruptible cast-bar texture to a bar that looks
  clearly different (Blizzard Raid Bar) and its cast-bar font to Arial Narrow, and give a second
  profile `SkinB` a different label font. Install, log in on `SkinA` → the interruptible bar wears the
  skin's texture; Units > Cast bar → its **Use the skin's texture** is ticked and the picker beside it
  is grayed and shows the skin's bar. The cast-bar text draws the skin's face with its **Use the skin's
  font** ticked, the Arial Narrow pick kept behind it (FS-KC-FLIP's step, SKIN-39). Untick the texture box → Blizzard Raid Bar comes back at
  once. `/reload` → still Raid Bar, the box still unticked (`/kcd get
  units.target.castbar.interruptible.statusBarTextureFromSkin` prints false). Switch to `SkinB` → its
  label, textures and borders follow the skin with the label's face kept behind its box (its
  first activation ran every step). Switch back to `SkinA` → still Raid Bar. `/kcd get
  skin.hudReset` is not a setting and answers *Setting not found*. Fail: the reset running again after
  a reload or a profile switch, a stored pick lost, or a profile
  that was not active at the upgrade left off the skin. Re-opened for LibKa0s v1.82.0 (KC-01, KC-03):
  Ka0s Default's face is Prototype. Rewritten by FS-KC-FLIP: the v8 → v9 step ticks every box once, so
  a picked face draws the skin's until its box is unticked. Result: Passed (owner, 2026-11-02)
- **SKIN-3. A new or reset profile follows the skin from the start (X3).** Create a profile `SkinNew`
  → every **Use the skin's ...** box on Units > Icons, Cast bar and Text label is ticked for both
  units, and the HUD looks as SKIN-1 describes. Untick one, then Profiles → Reset Profile → ticked
  again. Delete `SkinNew`. Result: pass (owner-marked 2026-10-30)
- **SKIN-4. The Skin tab (KC-01).** General → the strip reads `Master controls | Simulator | Window | Skin`, Skin last
  (there is no Keybindings tab). Skin shows a **Skin source** heading over *Ka0s skins* (on) and
  *EllesmereUI* (disabled with a line saying why, unless EllesmereUI is loaded and can skin this
  addon), a **Look** heading over the nine skins three to a line, each with its color swatches, a
  **Font and texture** heading (**Font** and **Texture**, both *Skin's default (X)*, where X is the skin's own face or bar), the Scope (**Ignore
  settings panel** on, **Ignore fonts** off), **Copy to every Ka0s addon…** and the note that skins
  change every visual element. Pick **Obsidian** → no reload, no Lua error; `/kcd get skin.skin`
  prints `obsidian`. `/kcd set skin.skin nosuchskin` is refused and nothing moves; `/kcd set skin.skin
  ka0s` → back to Ka0s Default, and the tab shows it. General → **Defaults** → Master controls reset,
  the skin untouched. Re-opened for LibKa0s v1.83.0 (KC-F01): the rows read *Skin's default (X)*.
  Amended by FF-2 (2026-12-15, LibKa0s#98: the Window tab joins the strip before Skin); the earlier pass covered the strip without it. Result: pass (owner-marked 2026-12-16)
- **SKIN-5. Each skin, live, on the HUD (KC-03).** `/kcd unlock` with both units enabled, Focus
  unlinked, then pick each skin in turn: Obsidian, Azeroth, Glass, High Contrast, Ember, WoW Default,
  WoW Midnight, WoW Forever, then Ka0s Default again → with **no reload** every grid, cast bar and
  label repaints (SKIN-6 lists what each skin draws, SKIN-37 the colors); the cast bar's yellow and red,
  the cooldown tint, the sizes and the positions never move. Back on Ka0s Default the HUD
  is exactly as SKIN-1 left it. Target a hostile caster under two skins → the live bar wears the skin
  in both states. Fail: a piece that keeps the old skin until `/reload`, or a meaning color that changed
  with the skin. Amended by FS-KC-FLIP: the label, text, glow and shadow now follow. Result: Passed (owner, 2026-11-02)
- **SKIN-6. What each skin draws on the HUD (KC-03; LibKa0s SkinDefs).** With every **Use the skin's
  ...** box ticked and no Font or Texture override: the HUD text reads in each skin's own HUD face (LibKa0s v1.83.0 moved six): Ka0s Default
  **Prototype**, Obsidian **Expressway**,
  Azeroth **Open Sans Semibold**, Glass **Avant Garde**, High Contrast **Doris PP**, Ember **Emblem**, WoW
  Midnight **Segoe UI Semibold**, WoW Forever **Fira Sans**, WoW Default **Ubuntu** (the shipped
  Ka0s Ubuntu, LibKa0s R3-L6; Ka0s Friz Quadrata TT before R3-FRIZ). The cast bar's
  texture: Ka0s Default **Ka0s Default**; Obsidian **Ka0s Matte**; Azeroth **Ka0s Parchment**; Glass
  **Ka0s Glass Bar**; High Contrast **Ka0s Solid**; Ember **Ka0s Forge**; WoW Midnight **Ka0s Satin**;
  WoW Forever **Ka0s Classic**; WoW Default **Blizzard**. The icon border and both cast-bar states'
  borders take the skin's icon edge (KC-A1): a flat 1 px edge under every skin, WoW Default included
  (R3-FIX; Ka0s Default, Azeroth, Ember and WoW Midnight drew 2 px and WoW Default the Blizzard
  Tooltip edge before it). Fail: a bar on another skin's texture, a white or missing
  fill, a cast bar or icon with no border, an edge of the wrong thickness, HUD text in Friz Quadrata
  under any skin, or an empty square where a letter should be. Re-opened for LibKa0s
  v1.82.0 (KC-01): the Ka0s Default and Obsidian faces moved. Re-opened for LibKa0s v1.83.0 (KC-F01): six
  more moved. Re-opened by R3-FRIZ: WoW Default's face is Ka0s Ubuntu. Re-opened by R3-FIX: every icon
  edge is 1 px. Result: not run
- **SKIN-7. The "Use the skin's ..." boxes (KC-03).** On a non-default skin (Azeroth), Units > Icons
  → Appearance → Border and Annotations → Cooldown text, Cast bar → Text → Font (both texts) and each
  state's Bar and Border, and Text label → Font each carry one **Use the skin's ...** box (eight per
  unit). Ticked, the picker beside it is grayed and shows the skin's value, and the icon border's box
  and each cast-bar state's Border box also gray the thickness slider (the skin sets both). Untick
  each in turn → that one piece goes back to your own pick at once, the rest stay on the skin; tick
  it → back on the skin. Your sizes are never grayed and never move. Fail: a box that changes another
  piece, a picker that stays live while ticked, or a size that follows the skin. The color and shadow
  boxes are SKIN-38. Amended by FS-KC-FLIP. Result: Passed (owner, 2026-11-02)
- **SKIN-8. A linked Focus and Copy from Target (KC-03).** Focus linked → it draws exactly what Target
  draws under every skin, and its entries are inert as before. Unlink, untick Target's **Use the skin's
  font** on the cast bar, then Units → Focus → **Copy from Target** → Focus's box is unticked too and its
  bar draws Target's face. Result: pass (owner-marked 2026-10-30)
- **SKIN-9. The settings pages follow the skin (KC-01, KC-02).** On the Skin tab untick **Ignore
  settings panel**, pick **Obsidian**, then walk General, every Units entry (with the band's Unit
  picker, Enable this unit, Link to Target and Copy from Target), Spells (the class and spec picker,
  Add spell, every row's handle, icon, name, enable box, known mark, category dropdown and Remove mark)
  and Profiles (its dropdowns, edit box and buttons) → the nav rail, tabs, headings, check boxes,
  sliders, dropdowns, edit boxes, buttons and drawers wear Obsidian, in Expressway. Pick **Ka0s Default** →
  with no reload the pages wear the Ka0s look, not the game's: the tab strip, the drawer heads and the
  nav entries in Prototype (LibKa0s v1.81.0 retired the stock look under Ka0s Default). Tick **Ignore
  settings panel** → every page is stock again, live, the drawer heads back in the game's face. Open another Ka0s addon's and another AceGUI addon's settings between KickCD's pages a few
  times → theirs stay as they were every time (the AceGUI pool leak check). Fail: a control that keeps
  the old skin until `/reload`, a skinned control with Ignore settings panel on, or another addon's
  widget wearing KickCD's skin. Re-opened for LibKa0s v1.82.0 (KC-01): the
  Obsidian and Ka0s Default faces moved. Result: Owner reported pass, 2026-10-31
- **SKIN-10. The Spells page's own colors and hints (KC-02; D5).** On Ka0s Default, Spells → the
  Remove mark rests in the same soft red, the add box's *not tracked* tag is the same orange, and
  hovering a row's Remove mark or its known mark opens a tooltip whose first line is the same gold as
  before this build. Under **Azeroth** with Ignore settings panel off → the Remove mark, the tag and the
  hint titles take Azeroth's colors; the tooltip frame itself stays Blizzard's. Tick **Ignore settings
  panel** (still Azeroth) → all three are back to the Ka0s Default red, orange and gold, like the rest
  of the page. Fail: any of the three in Azeroth's colors with the panel ignored. Result: pass (owner-marked 2026-10-30)
- **SKIN-11. The tool surfaces follow the skin (KC-01, KC-04).** Under **Azeroth**, `/kcd unlock` → both
  drag strips and their `?` marks wear Azeroth; open the debug console (`/kcd debug window`) and its copy
  window, the perf panel (`/kcd perf`) and the sim panel (`/kcd sim` a scenario)
  → each wears Azeroth: edge, title, buttons, labels, log lines, line counter, scroll bars, resize grip
  and the sim panel's dropdowns; a drag strip's tooltip takes Azeroth's tooltip colors; the console's
  log keeps JetBrains Mono. These
  are windows: ticking **Ignore settings panel** leaves them on Azeroth. With it unticked, drag a Spells
  row → the reorder ghost and drop line wear Azeroth; tick it → stock, like the rest of the page. Switch
  to **Ka0s Default** with the console open → it repaints with no reload and looks as SKIN-1 says.
  Re-opened for KC-02: the sim strip is
  gone. Result: Owner reported pass, 2026-10-31
- **SKIN-12. A font override (KC-01; LibKa0s#63).** With **Ignore fonts** off, Skin tab → **Font** →
  a clearly different face → with no reload every HUD text whose **Use the skin's font** is ticked
  takes it, sized to keep Ka0s Default's width when it is a shipped Ka0s face and at the sizes it had
  when it is any other, and so do the skinned settings pages and the tool windows (the
  console's log keeps its monospace face); an unticked HUD text keeps your pick. Switch skins → the override stays. **Font** → *Skin's
  default (X)* → the skin's face is back. `/kcd get skin.font` shows the key while set and an empty value
  after. Re-opened for LibKa0s v1.83.0 (KC-F01): the row's name, and an override of a shipped face now
  scales. Result: Owner reported pass, 2026-10-31
- **SKIN-13. A texture override (KC-01; LibKa0s#63).** **Texture** → a clearly different status bar →
  with no reload both cast-bar states take it (where their **Use the skin's texture** is ticked), each
  in its own color; the icons and the label do not change. *Skin's default (X)* → the skin's texture is
  back. Re-opened for LibKa0s v1.83.0 (KC-F01): the row's name. Result: Owner reported pass, 2026-10-31
- **SKIN-14. Ignore fonts, the HUD included (KC-01; LibKa0s v1.81.0).** With Ignore settings panel
  off, a font override set and Target's cast-bar font set to Arial Narrow with its **Use the skin's
  font** ticked, `/kcd unlock` and tick **Ignore fonts** → with no reload the settings pages and tool
  windows go back to the game's own faces, and every HUD text draws its own font setting though its
  box stays ticked: the cast bar in Arial Narrow, the countdown and the labels in their pickers' faces,
  the charges badge in the game's number font. The grayed picker beside a ticked box shows the stored
  face, not the skin's. The override stays selected in **Font**. Untick Ignore fonts → the override's
  face is back on the panel and on every ticked HUD text. Result: pass (owner-marked 2026-10-30)
- **SKIN-15. EllesmereUI on (KC-01; LibKa0s SkinEUI).** With EllesmereUI loaded, its third-party
  skinning on and KickCD on in its Third-Party list → Skin → **Skin source** offers **EllesmereUI**;
  choose it → the settings pages (with Ignore settings panel off) and the tool windows take EllesmereUI's
  accent, panel color and font, live; the HUD draws Ka0s Default's HUD media (SKIN-1's look) while its
  boxes are ticked. Result: pass (owner-marked 2026-10-30)
- **SKIN-16. EllesmereUI off (KC-01).** Turn KickCD off in EllesmereUI's Third-Party list (or disable
  EllesmereUI) and `/reload` → the EllesmereUI choice is disabled with the failing condition and its
  fix listed, and KickCD wears its Ka0s skin, HUD included. Result: pass (owner-marked 2026-10-30)
- **SKIN-17. Back from EllesmereUI needs a reload (KC-01).** With EllesmereUI as the source, pick **Ka0s
  skins** → a reload is offered; after it the Ka0s skin shows. Switching to a profile whose source is
  Ka0s while EllesmereUI painted this session prints one line asking for `/reload`. Result: pass (owner-marked 2026-10-30)
- **SKIN-18. Copy to every Ka0s addon (KC-01).** With a second Ka0s addon that uses skins loaded, set a
  skin, a font and a texture here and press **Copy to every Ka0s addon…** → the confirmation names the
  font and texture; accept → the other addon wears them with no reload and its Skin tab shows them, and
  KickCD repaints once. With no other adopter loaded the button is disabled with *No other loaded Ka0s
  addon uses skins yet.* Result: pass (owner-marked 2026-10-30)
- **SKIN-19. Profiles (KC-01).** Give two profiles different skins, Font overrides and Scope, then
  switch between them on Profiles → each brings its own, HUD included, with no reload. Copy one onto
  the other → the copy's skin. Reset one → Ka0s Default, the overrides cleared, Ignore settings panel
  back on. General → Reset all settings → the same for the active profile. Result: pass (owner-marked 2026-10-30)
- **SKIN-20. Combat (KC-01, KC-03).** On a target dummy in combat, change the skin on the Skin tab and
  with `/kcd set skin.skin azeroth` → no Lua error and no taint warning; the HUD repaints at once and the
  interrupt still lands from your bars; the settings pages behave as for any other setting in combat.
  Result: pass (owner-marked 2026-10-30)
- **SKIN-21. The minimap button, tooltips and popups stay stock (E2, E3).** Under every skin, hover the
  minimap button and an icon on the grid (Show tooltip on), and open General → Reset all settings → the
  button, its tooltip, the spell tooltip frame and the confirmation popup look as before this build.
  Result: pass (owner-marked 2026-10-30)
- **SKIN-22. The first-run skin picker (KC-04; O3; the eye since R6-PV).** On a character that never ran this build, log
  in → shortly after the world loads a small window titled **Choose a skin** opens about three quarters
  of the way up the screen, already in the profile's skin: **Ka0s KickCD** whole on its own line, then
  a dropdown showing the skin
  worn now with the eye beside it (the eye is SKIN-47's), **Apply** under it, and in the title bar a
  settings gear left of the close mark (OptionsSkinPicker minor 12, LibKa0s#86, moved the gear there
  from beside the dropdown). Close it, `/reload` → it does not come back on that profile.
  Create a new profile → it opens again; reset that profile after closing it → again. Every existing
  profile shows it once too. Fail: no eye button, a gear still beside the dropdown, a title that still names the addon, the name cut off
  or missing above the dropdown, no window on a new or reset profile, or one on a profile that already
  closed it. Result:
- **SKIN-23. A pick previews; Apply saves; a close puts it back (KC-04).** With `/kcd unlock` (so the HUD
  shows) and the picker up on a fresh profile, pick **Obsidian** in its dropdown → the HUD, the drag
  strips and the picker repaint in Obsidian with no reload, and nothing is saved (`/kcd get skin.skin`
  still prints the skin it opened with). Press **Apply** → it closes and Obsidian stays; `/reload` →
  still Obsidian. On another fresh profile preview **Azeroth** and close with the close mark → back to
  the old skin, nothing saved, and the picker stays closed on that profile; the same with **Escape**.
  On a third, preview a skin, then `/kcd set skin.skin glass`, then close → the addon wears Glass, the
  stored skin. Result: pass (owner-marked 2026-10-30)
- **SKIN-24. The picker's gear (KC-04).** On a fresh profile preview **Obsidian** and press the gear →
  the settings panel opens on **General** with its **Skin** tab selected, showing Obsidian, and the
  picker closes; `/reload` → still Obsidian, no picker. In combat the gear says the panel cannot open
  and the picker stays up. Result: pass (owner-marked 2026-10-30)
- **SKIN-25. The picker and the addon switched off (KC-04).** With the picker up, `/kcd disable` → it
  closes without being marked seen, and a pending preview goes back to the stored skin; `/kcd enable`,
  `/reload` → it opens again. On a profile with the addon disabled, log in → no picker. Result: pass (owner-marked 2026-10-30)
- **SKIN-26. The picker and combat (KC-04).** Reset the profile, then `/reload` while in combat on a
  target dummy → no picker during combat; leave combat → it opens then, once. With the picker up and a
  preview pending, enter combat → picking, **Apply** and the gear each say they cannot be done in combat,
  the preview stays pending, and the close mark still closes it and puts the old skin back. Result: pass (owner-marked 2026-10-30)
- **SKIN-27. One picker across Ka0s addons (KC-04; LibKa0s PK-02).** With a second Ka0s addon that uses
  skins also on a fresh profile, `/reload` → one picker opens; close it → the other's opens. Reset both
  and `/reload` → on the first picker **Apply to all Ka0s addons** shows beside Apply; preview
  **Azeroth** and press it → both addons wear Azeroth with no reload, each keeps its own font, texture
  and Scope, and no second picker opens. Result: pass (owner-marked 2026-10-30)
- **SKIN-28. A profile switch with a preview pending (KC-04).** Give a profile `SkinB` **Azeroth** and
  close its picker. On a fresh profile on Ka0s Default preview **Obsidian**, then switch to `SkinB` → the
  picker closes and the addon wears Azeroth (never Obsidian or Ka0s Default). Switch back → Ka0s
  Default, and the picker opens there again. Result: pass (owner-marked 2026-10-30)
- **SKIN-29. Other Ka0s addons unchanged.** With KickCD on a non-default skin, open two other Ka0s
  addons' settings pages, consoles and HUDs → each looks exactly as before this build. Disable KickCD,
  `/reload` → still unchanged. Result: pass (owner-marked 2026-10-30)

- **SKIN-30. The Font outline (KC-01; LibKa0s v1.82.0, D-06).** General → Skin → under the Font and
  Texture menus and their Reset buttons, a **Font outline** dropdown reads **HUD text only** on a
  profile that never set one (LibKa0s v1.83.0, D-10), and a profile that had stored **All text** still
  reads it. With `/kcd unlock`, on **HUD text only** → the grids', cast bars' and labels' text is
  outlined, and the debug console's and sim panel's text is not. Pick **All text** → both are. Pick
  **Off** → every HUD text loses its
  outline too, live. `/kcd get skin.outline` prints `off`; `/kcd set skin.outline thick` is refused;
  `/kcd set skin.outline all` → outlined again. `/reload` → the mode stays. Tick **Ignore fonts** → the
  dropdown grays and the HUD keeps its outline whatever the mode. Switch profiles → each keeps its own
  mode. Fail: a mode that needs a reload, text outlined under Off, or a mode lost at `/reload`. Result: Owner reported pass, 2026-10-31
- **SKIN-31. From skin on every Font flags menu (KC-01; D-07).** Units > Icons > Annotations > Cooldown
  text, Cast bar > Text > Font (both texts) and Text label > Font → each **Font flags** menu lists
  **From skin** first and shows it on a profile you never changed a flag on. With Font outline **Off**
  → those texts lose their outline; pick **Thick outline** on the cast bar's menu → that bar keeps a
  thick outline under Off, the rest follow the mode. Fail: a menu without From skin, a picked flag that
  follows the mode, or a From skin text that keeps its outline under Off. Result: Owner reported pass, 2026-10-31
- **SKIN-32. The one-time flags step keeps your picks (KC-01; Addendum 01).** Before installing this
  build, on a profile `FlagsA` set Focus's cast-bar Font flags to **Monochrome** (Target's left at
  Outline) and leave a second profile `FlagsB` untouched. Install, log in on `FlagsA` → Target's menu
  shows **From skin**, Focus's still **Monochrome**. Switch to `FlagsB` → every menu on From skin. On
  `FlagsA` pick **Outline** on Target's menu, `/reload` → still **Outline**. Fail: a changed flag moved
  to From skin, or a menu put back on From skin after a reload. Result: Owner reported pass, 2026-10-31
- **SKIN-33. `/kcd skin` (KC-01; D-16).** On a profile that has closed the skin picker, `/kcd help` → a
  `skin` row right after `config`, "Choose a skin: open the skin picker". `/kcd skin` → the picker a
  new profile shows opens (**Choose a skin**, **Ka0s KickCD** above the dropdown); a pick previews on
  the HUD, **Apply** saves, the close mark puts the skin back. In combat, `/kcd skin` twice → no picker
  and a gray line each time. Out of combat `/kcd disable`, then `/kcd skin` → one tagged line naming
  `/kcd enable` and no picker; `/kcd enable` after. Fail: "unknown command", a picker in combat or while
  disabled, or a single gray line for two tries. Result: Owner reported pass, 2026-10-31
- **SKIN-34. HUD text is as wide in every skin (KC-01; D-08, D-09).** With `/kcd unlock` and every **Use
  the skin's font** box ticked, note how wide the cast bar's spell name, the countdown and the
  "Target" label read under **Ka0s Default**, then pick **Obsidian**, **Glass** and **WoW Forever** → the
  same strings take about the same width in each (Obsidian's text a point larger, Glass's and WoW
  Forever's a little smaller), and `/kcd get units.target.castbar.fontSize` prints the size you set.
  Untick the cast bar's box → under Obsidian it draws your font at your stored size. Fail: a text
  clearly wider or narrower than under Ka0s Default, or a stored size that changed. Result: Owner reported pass, 2026-10-31
- **SKIN-35. The width parity of this addon's windows and strips (KC-01; D-08, D-12).** Under each of
  the nine skins with Font outline **All text**: the debug console (`/kcd debug`), its copy window, the
  sim step panel (`/kcd sim start pull`, then `/kcd sim stop`), the perf panel (`/kcd perf`) and the
  unlocked drag strips ("KickCD — Target", "— Focus" and both cast bars) → no title, button label,
  row or strip title cut off or overrunning its frame, and each strip as wide as its title plus its
  help mark. Fail: an ellipsis or a clipped letter anywhere, or a strip whose title is cut short.
  Result: Owner reported pass, 2026-10-31

- **SKIN-36. Your own HUD fonts wait behind their boxes (KC-03; D-15; FS-KC-FLIP).** Before installing this build, on a profile
  `KeepA` on Ka0s Default, give Target's label the font **Ka0s Kait** (or any face from a media pack),
  Focus's cast bar **Arial Narrow**, and leave Target's cast bar and countdown at their defaults; check
  that each **Use the skin's font** box is ticked (they draw the skin's face). Install, log in on
  `KeepA` → every text draws the skin's face with its box ticked, the owner's ruling of 2026-11-01. Untick
  the label's box → Kait is back; untick Focus's cast bar's → Arial Narrow is back. Pick **Obsidian** →
  those two keep their faces and sizes; the others turn Expressway. `/reload` and switch profiles back
  and forth → both boxes stay unticked. A second profile `KeepB` with a picked face is changed the same
  way the first time it loads. Fail: a stored pick lost, a box unticked by the step, or a box you
  unticked ticked again. Rewritten by FS-KC-FLIP: the 2026-10-31 pass was for the boxes staying off. Result: Passed (owner, 2026-11-02)

- **SKIN-37. The colors on each skin (FS-KC-FLIP; causes D2, D5).** `/kcd unlock`, both units, every box
  ticked. **Ka0s Default** → every pixel as before this build: white countdown, spell name and cast time,
  gold label, yellow glow, black borders, no drop shadow. Pick **Obsidian** → the countdown, spell name,
  cast time and charges badge turn slightly cooler (`hud.text`), and the label turns blue (`hud.label`).
  **Ember** → the label turns orange. **High Contrast** → the text stays white and the label turns a
  brighter yellow. **WoW Default** → the text and label read as on Ka0s Default. On any skin but Ka0s
  Default a ready glow, the cast bar's background and every border take that skin's own `glow.color`,
  `bar.bg` and `icon.border`: **Obsidian** a blue glow and a gray border, **Azeroth** a gold glow and a
  brown-gold border, **Glass** a violet glow and a pale translucent border, **High Contrast** a yellow
  glow and a light gray border, **Ember** an orange glow and a rust border, **WoW Default** a gold glow
  and a gray border, **WoW Midnight** a violet glow and a dark gold border, **WoW Forever** a tan glow
  and a dark gray border, each background a translucent dark of that skin (Glass's a faint white).
  A real `bar.borderStyle` in a skin does not reach the cast bar, whose edge is the icon family's
  (KC-A1). The cast bar's yellow and red and the cooldown tint never move. Fail: any of those moving,
  a text left in another skin's color, or a glow, background or border left on another skin's value.
  Rewritten for the re-cut of LibKa0s v1.85.0: each skin now states its own values. Result: Failed (owner, 2026-11-02): re-opened as R3-L3
- **SKIN-38. The new boxes (FS-KC-FLIP).** On **Azeroth**, Units > Icons → Border, Cooldown text and each
  glow color; Cast bar → Font (both texts) and each state's Background, Spell name and Border; Text
  label → Font: `Use the skin's color` beside each color, `Use the skin's shadow` beside each Font shadow,
  fifteen per unit, ticked. Each swatch stays live while ticked, and a tooltip says its row is not read.
  Set a swatch to a loud color, tick stays on → nothing changes; untick → that one piece draws your color
  at once. Tick `Use class color` beside a swatch → the class color wins whichever way the skin box
  is set. Copy from Target carries the boxes. `/reload` keeps them. Fail: a box that moves another piece,
  a swatch grayed, or a skin color over a class color. Result: Passed (owner, 2026-11-02)
- **SKIN-39. The one step onto the skin (FS-KC-FLIP).** Before installing this build, on a profile
  `FlipA` turn a color to something loud (label color, countdown color), set a font flag to
  `THICKOUTLINE`, a Font shadow on, and on a second profile `FlipB` a different label color. Install, log
  in on `FlipA` → the HUD follows the skin: every box ticked, the flags on From skin. Each swatch still
  holds your color and each picker your pick: untick a box → your own comes back. `/reload` → the box
  stays unticked. Press Defaults on the General page and on the Text label page, then switch profiles
  and back → a box unticked on Cast bar stays unticked. Switch to `FlipB` → it is moved the first time it
  loads. `/kcd get skin.fullSkinReset` is not a setting and answers *Setting not found*. Fail: a stored
  color or pick lost, a box coming back on after a reload, a profile event or a Defaults on another
  page, or the Skin tab's Ignore settings panel or Ignore fonts moved by the upgrade. Result: Passed (owner, 2026-11-02)
- **SKIN-40. Shadows (FS-KC-FLIP; cause D6).** `/kcd unlock`, every shadow box ticked. Ka0s Default → no
  drop shadow on any HUD text. **Obsidian** → a black drop shadow on the countdown, spell name, cast time
  and label. Back to **Ka0s Default** → gone with no reload. On Ka0s Default untick `Use the skin's
  shadow` on the label and turn its Font shadow on → the label alone draws one, and keeps it under every
  skin. Turn the row off → gone. On the Skin tab tick **Ignore fonts** with a shadow skin worn → each text
  draws its stored shadow row and not the skin's. Fail: a shadow that stays after the skin or the row
  says none, or no shadow drawn at all where one is due: the client draws only a font object's shadow. Result: Passed (owner, 2026-11-02)
- **SKIN-41. Gloss (FS-KC-FIX; cause A3).** **Glass**, a hostile caster or `/kcd sim` for both cast states →
  the fill shows a soft shine over its top half that ends with the fill, in both states. Untick **Use the
  skin's texture** on Interruptible and pick another bar → that state goes plain, the other keeps the
  shine; another skin and back to Glass keeps it plain. Ka0s Default, Obsidian and the rest → no shine.
  Fail: a shine past the fill's end, over the text, or on a player's own texture. Result: Passed (owner, 2026-11-02)
- **SKIN-42. The Spells rows' status mark (FS-KC-FIX; cause L6).** Spells, with **Ignore settings panel**
  on → the Blizzard ready-check tick and cross, as ever. Untick it on **Azeroth** → the marks turn to the
  Ka0s tick in the skin's green and the Ka0s cross in its red, at once. Tick it again → the Blizzard
  art is back. Switch list and back, then open another addon's AceGUI icon list → its icons carry no
  tint. Fail: a blank mark, a tint left on another addon's icon, or a mark that reads known for a
  spell the row calls not known. Result: Passed (owner, 2026-11-02)
- **SKIN-43. A stored pick of the deleted Friz lands on Ka0s Ubuntu (R3-FRIZ, schema v10).** Before
  updating, set a unit's Cast bar → Text → Font (or the Skin tab's Font) to *Ka0s Friz Quadrata TT* in
  two profiles and log out. Update and fully restart the client (a new font file) → the cast bar text
  draws in Ubuntu and the Font row reads *Ka0s Ubuntu*; switch to the other profile → the same. A font
  set to Blizzard's own *Friz Quadrata TT* keeps it. Fail: the text on the game's default face, or a row
  still naming Ka0s Friz Quadrata TT. Result: not run
- **SKIN-44. The skin list closes on an outside press (R5-RV; LibKa0s R5-L4).** `/kcd skin`, open the
  skin list, then press the picker window's body → the list closes. Open it again and press the game
  world → it closes. Open it again and press the **Font** dropdown → the list closes and the Font
  pullout opens. Open the list from the Skin tab's picker in `/kcd config` → the same three presses
  close it. A second click on the skin list button still toggles it, and Escape still closes the whole
  window. Fail: a list that stays open after any of the three presses. Result:
- **SKIN-45. The Spells page's icons (R5-ICON).** `/kcd config` → Spells, with the Skin tab's
  **Ignore settings panel** unticked, on **Ka0s Default** → every row's spell icon shows no rough
  Blizzard edge and carries a thin 1 px gray outline, like Loot History's item icons; the known glyph
  and the Remove mark carry none. Switch to **Obsidian** → the outline follows the skin. Tick **Ignore
  settings panel** and re-open the page → the icons stay cropped and lose the outline. Open the
  **Class and specialization** dropdown → each spec icon in the list is cropped, with no rough edge.
  The icon grids and cast bars are unchanged. Fail: a rough edge, an outline on a stock page, or an
  outline left on a widget after closing the page. Result:
- **SKIN-46. The round 6 picker copy (R6-RV; LibKa0s R6-L1, OptionsSkinPicker minor 11).** `/kcd skin` →
  the picker opens as before: title, **Ka0s KickCD** on its own line, the skin dropdown with its eye,
  **Apply**, and the gear and the close mark in the title bar (the gear there since OptionsSkinPicker
  minor 12, LibKa0s#86), with no Lua error. Close it with the close mark, open it again and
  close it with **Escape** → it goes cleanly both times, and `/kcd skin` opens it again. Fail: a Lua
  error at show or close, or a window that will not close. Result:
- **SKIN-47. The picker's eye is unlock mode (R6-PV; LibKa0s R6-L1).** `/kcd lock`, then `/kcd skin`
  with the frames locked → the frames unlock (the grids and cast bars show with their drag strips, and
  chat says *icon grid unlocked*) and the picker stays in front of them; the eye beside the dropdown is lit,
  and its tooltip says the frames are unlocked. Click the eye → the frames lock, the eye dims, and the
  tooltip says they are locked; click it again → unlocked and lit. Close the picker with the close
  mark → the frames are locked again. Repeat, closing once each with **Escape**, **Apply** and the gear
  (in the title bar, left of the close) → locked again every time. Now `/kcd unlock` first and `/kcd skin` → nothing moves (already
  unlocked); lock them with the eye and close → they are unlocked again, as before. With the picker
  up after `/kcd lock`, `/kcd lock` by hand, then close → they stay locked. Start a simulation
  (`/kcd sim start`) with the frames locked, then `/kcd skin` → the unlock is refused with the
  *End the simulation first* line, and the close leaves the frames locked. Unlock is a stored
  setting: a `/reload` while the picker is up leaves the frames unlocked until `/kcd lock`. Fail: frames
  still locked when the picker opens over locked frames, an eye that only unlocks, a close that leaves
  frames unlocked that were locked at open (or locks frames that were unlocked), or the picker behind
  the grids. Result:
- **SKIN-48. The unlock eye across a profile switch and a reset (R6-PV review).** On a profile with
  the frames locked, `/kcd skin` (they unlock), then switch to another profile in Profiles → the picker
  closes, and switching back shows the first profile locked again; the other profile keeps its own lock.
  Again on a locked profile, `/kcd skin`, enter combat on a target dummy and type `/kcd skin` (it says
  it cannot open in combat), leave combat, then reset the profile → the reset profile wears its default
  lock (unlocked) and is not relocked by the picker closing. Fail: the first profile left unlocked after
  the switch, the new profile locked by it, or the reset profile locked. Result:
- **SKIN-49. Font shadow follows its skin box (SD-RV-KC; LibKa0s v1.108.0, OptionsCompose minor 20).**
  `/kcd config` → Units → Icons → Annotations → Cooldown text, then Cast bar → Text → Font (both texts),
  then Text label → Font, each with `Use the skin's shadow` ticked → the Font shadow box is grayed out.
  On **Obsidian** it reads ticked, on **Ka0s Default** unticked, as each skin draws or leaves off the
  shadow. Untick `Use the skin's shadow` → Font shadow comes live and shows your own stored value, and
  the HUD text draws that under every skin. On Cast bar → Interruptible and Non-interruptible → Bar,
  and Icons → Appearance → States, there is no `Use the skin's color` box beside Bar color or Cooldown
  tint: those colors are meanings and never move with the skin. Fail: a Font shadow box live while
  its skin box is ticked, a skin box beside Bar color or Cooldown tint, or a HUD shadow that disagrees
  with the rows. Result: pass (owner, 2026-11-24)
- **SKIN-50. The charges badge's shadow follows the skin (SD-SK-KC.1; cause D6).** Track a spell with
  charges, `/kcd unlock`. On **Ka0s Default** the number in the icon's bottom-right
  corner has no drop shadow, like the countdown beside it. **Obsidian** → both draw a black drop
  shadow; **High Contrast** → both draw the same 1 px shadow as Obsidian (amended by FB-KC-01: LibKa0s
  v1.112.0 dropped High Contrast's 2 px offset). Back to **Ka0s Default**
  → gone on both with no reload. Fail: the badge keeping a shadow on Ka0s Default, or a badge and
  countdown that disagree under any skin. Result: pass (owner, 2026-11-24)

## FADE

The fade (LibKa0s#98; FF-2 of Ka0sAddonsCommonTasks `docs/2026-12-15-FADE_AND_FOLDED_MARKER/`,
LibKa0s v1.134.0). KickCD's icon grids and cast bars fade in when they show and out when they hide,
with the General page's **Window** tab; the library's own windows (the debug console, the copy and
export windows, the perf panel, the sim step panel) follow the same three settings. Frames inside a
display (icons, glows, the label, the drag and sim strips) fade with it, never on their own. Start
each check from General → **Defaults** (on, 0.2 s, 0.2 s) unless it says otherwise. Client: both.
The simulator under live fades is [SIM](#sim)'s SIM-30 (the interruptible-only mode's fade on demand,
through `miss`) and SIM-31 (a stop mid-cast).

- **FADE-1. The Window tab.** `/kcd config` → General → the strip reads `Master controls | Simulator
  | Window | Skin`. Window shows **Fade windows and displays** (ticked) and two sliders, **Fade-in
  duration (s)** and **Fade-out duration (s)**, each at 0.2, from 0 to 1 in 0.05 steps, each with a
  tooltip. Untick the box → both sliders disable; tick it → they enable. `/kcd get general.fadeIn`
  prints 0.2; `/kcd set general.fadeOut 0.5`, `/reload` → the slider reads 0.5. General →
  **Defaults** → the three are back at on, 0.2, 0.2. Result: pass (owner-marked 2026-12-16)
- **FADE-2. The icon grid fades in and out.** General visibility **In combat**, `/kcd lock`, Master
  alpha 0.5, Fade-in and Fade-out 1. Attack a dummy → the grid comes up over about a second, ending
  as transparent as Master alpha says (half), not at full opacity. Leave combat → it fades away over
  about a second and is gone. Enter and leave combat again → the same, and the grid stays at half
  alpha while shown. Fail: a grid that pops in or out at once, ends at full opacity, or flickers.
  Result: pass (owner-marked 2026-12-16)
- **FADE-3. A second toggle reverses the fade.** General visibility **In combat**, Fade-in and
  Fade-out 1, out of combat. `/kcd unlock` → the grid fades in (unlocked always shows); `/kcd lock`
  → it starts fading out; `/kcd unlock` again before it is gone → it comes back from the alpha it had
  reached, without blinking out first. The same with the Lock frame checkbox clicked twice quickly.
  Result: pass (owner-marked 2026-12-16)
- **FADE-4. 0 s is no fade.** Fade-in and Fade-out at 0. Repeat FADE-2's combat steps and FADE-6's
  cast → the grid and the cast bar appear and disappear at once, as before this build. Result: pass (owner-marked 2026-12-16)
- **FADE-5. The switch off.** Untick **Fade windows and displays** (sliders at 1). The grid, the cast
  bar and `/kcd debug window` show and hide at once. Tick it again → they fade. Result: pass (owner-marked 2026-12-16)
- **FADE-6. The cast bar fades in and out.** General visibility **Always**, `/kcd lock`, Fade-in and
  Fade-out 1. Target a hostile caster: the cast bar fades in as the cast starts and fades out after
  it ends. A second cast that starts while the bar is still fading out brings it back from where it
  was, with no blink. `/kcd unlock` with no cast → the placeholder bar fades in; `/kcd lock` → it
  fades out. Result: pass (owner-marked 2026-12-16)
- **FADE-7. The interruptible-only mode keeps its mask.** General visibility **When the tracked unit
  is casting an interruptible spell** (the default), `/kcd lock`, Fade-in 1. An interruptible cast →
  the grid and the cast bar fade in over about a second. An uninterruptible cast (a boss's shielded
  cast, or a dummy's) → neither shows at any point during the second: no icon or bar flashes up.
  When a cast ends, both disappear at once: in this mode there is no fade-out, by design (the
  cast's flag that hides an uninterruptible cast is gone when it ends). A cast that turns
  uninterruptible mid-fade disappears at once. Result: pass (owner-marked 2026-12-16)
- **FADE-8. The library's windows follow KickCD's Window tab.** Fade-in 1 and Fade-out 1.
  `/kcd debug window` → the console fades in over a second; its close X → it fades out, and General's
  **Debug console** box reads unticked at once. `/kcd sim panel` → the step panel fades in; its close
  → fades out. Escape on an open console still closes it at once. Set Fade-in 0 → both open at once.
  Result: pass (owner-marked 2026-12-16)
- **FADE-9. A stand-down hides at once.** With the grid up (`/kcd unlock`), `/kcd disable` → the grid
  and the bar go at once, with no fade (the addon stands down with nothing running). `/kcd enable` →
  they fade back in. Result: pass (owner-marked 2026-12-16)
- **FADE-10. A unit switched off fades out.** Visibility **Always**, `/kcd lock`, Fade-out 1, Focus
  enabled with a focus target. Units → Focus → untick **Enable this unit** → the focus grid fades
  out; tick it → it fades in. Result: pass (owner-marked 2026-12-16)
- **FADE-11. Tool window scale (RV-KC, LibKa0s#167).** Settings → General → Window → a fourth row, **Tool window
  scale**, 0.5 to 2, at 1. Set it to 1.5 with the debug console open (`/kcd debug`) → the console grows around
  its own center. Open the copy window (the console's **Copy**), the performance panel (`/kcd perf`), the
  Simulation step panel (`/kcd sim`) and the skin picker (`/kcd skin`) → all are larger, and each opens where it
  did before. The icon grids and cast bars do not change size. Fold the console → its title bar stays put. Set
  the row back to 1 → every open one returns to its size. At scale 2, on the smallest screen you use, the
  console's title bar and close mark can still be reached; drag it, `/reload`, open it → it is on screen.
  **Fail:** a window that jumps, one that opens somewhere else or off screen, a close mark out of reach, or a
  Lua error. Result: pass (owner-marked 2026-12-29)
- **FADE-12. A composed row's tooltip says its default (RV-KC, LibKa0s#168).** Hover three rows the library
  composes: General → Master controls → Master scale ("Default: 1."), General → Master controls → General
  visibility ("Default: When the tracked unit is casting an interruptible spell.") and General → Window →
  Fade-in duration ("Default: 0.2 seconds."). Each tooltip gives the default once, and before any "Needs ..."
  line. **Fail:** no default, the default twice, or a Lua error. Result: pass (owner-marked 2026-12-29)
- **FADE-13. The scale tooltip names KickCD's own windows (R2-KC, LibKa0s#179).** Settings → General → Window →
  hover **Tool window scale**. The tooltip reads "Scales this addon's debug console, copy, simulator, performance
  and skin picker windows. Separate from Master scale. Default: 1." **Fail:** an export or an icon window named,
  one of those five missing, or a Lua error. Result: pass (the owner's word, 2027-01-01)

## Non-English client

A client set to a non-English locale; frFR is the reported case (issue #8), and an Elemental Shaman
reproduces it exactly.

- **LOC-1. The grid populates.** Log in on a fresh profile → the grid fills with the spec's default
  spells. The original bug was an empty grid with no error. Result: pass (owner-marked 2026-10-10)
- **LOC-2. `/kcd debug spells` speaks tokens.** → the English spec token beside the numeric id,
  `class=SHAMAN spec=ELEMENTAL (262)`, on every locale. Result: pass (owner-marked 2026-10-10)
- **LOC-3. The rebuild line.** Debug on → the `[Cooldowns] rebuild` line reads
  `SHAMAN(7) ELEMENTAL(262): N watched (...); M skipped (...)`, tokens and ids, not localized names.
  Result: pass (owner-marked 2026-10-10)
- **LOC-4. Both spec forms resolve.** `/kcd spells add 51490 ELEMENTAL` and
  `/kcd spells add 51490 Élémentaire` → the same list; the output echoes the English token. Result: pass (owner-marked 2026-10-10)
- **LOC-5. The page shows the client's names.** Settings → Spells → spec names in the client's language
  (`Élémentaire`) while the store holds `[262]`. Result: pass (owner-marked 2026-10-10)
- **LOC-6. The spec-key upgrade, per profile.** Log in with a `KickCDDB` saved by v1.2.0 or earlier with
  customized spell lists, `/reload`, inspect it → numeric spec keys, your entries intact under them.
  Switch to a second profile and check again → rekeyed too (the rekey runs on each profile as it is
  activated). Result: pass (owner-marked 2026-10-10)
- **LOC-7. The name cap counts characters (KC-02).** On a client whose spell names carry accents or a
  non-Latin script (French, Russian, Korean, Chinese), `/kcd set units.target.castbar.nameTruncate 4`
  and target a caster → the bar's spell name shows exactly four characters and a trailing `…`, with
  no broken glyph or box at the cut; a name of four characters or fewer shows whole, with no `…`.
  `/kcd reset units.target.castbar.nameTruncate` → the full name again. Result: pass (owner-marked 2026-10-10)

## WoW Forever

The WoW Forever port (MKF-KC-01 to MKF-KC-18, Ka0sAddonsCommonTasks
`docs/2026-11-23-MULTIMETERS_KICKCD_FOREVER_PORT/`, owner rulings R1 to R8) on the WoW Forever
client, then its Retail regression checks. The probes each check leans on are in
[`forever-probes.md`](forever-probes.md); run `/kcd debug probe start` before a check that names one,
and leave the probe's `Result:` lines to the lead, who reads them from the SavedVariables file. Back
up the Forever `KickCDDB` SavedVariables first. You need a Warrior, a Rogue, a Mage, a Druid with
Feral Charge and a Warlock with a Felhunter (any you have; a check that needs one you lack is
skipped and says so), and a hostile caster as in *Before you start*. A check fails on any Lua error.

**FOREVER-1. The install and its listing (MKF-KC-17; probe P12).** Client: WoW Forever. Link the repo folder as `<WoW>\_forever_\Interface\AddOns\KickCD` and start the Forever client fresh. At character select the AddOns list shows **Ka0s KickCD** enabled and not out of date (the TOC's `## Interface: 120105, 16001`, with no load-gating line). Log in, then `/reload` → no Lua error and no extra chat line. `/kcd version` answers and the minimap button shows. `/kcd diagnostics` opens with no error line, and `/kcd debug events` reads `no rejected events`. On a fresh profile the HUD and the settings wear the **WoW Forever** skin. Fail: the addon listed out of date or missing, a rejected event, a fresh profile on Ka0s Default. Result:
pass (owner, 2026-11-24)

**FOREVER-2. Each class's list (rulings R6 and R7, MKF-KC-08, MKF-KC-11).** Client: WoW Forever. SPELLS-19 on each character you have: the Target grid fills with your class's list before you open a settings page, a Warrior's with Pummel first, a Rogue's with Kick, a Mage's with Counterspell; a Hunter's and a Paladin's open on a control spell (no Forever interrupt). Spells you have not learned are not drawn, and War Stomp shows only on a Tauren. Fail: an empty grid, a Retail spell (Wind Shear, Counter Shot, Rebuke, Skull Bash), or War Stomp on a non-Tauren. Result:
pass (owner, 2026-11-24)

**FOREVER-3. Enemy casts and the interrupt flag (MKF-KC-05; probe P1).** Client: WoW Forever. `/kcd debug probe start`. With the default visibility (`target_casting_interruptible`), target a hostile caster → the grid shows while it casts an interruptible spell and the cast bar fills in its interruptible colors; a cast it cannot be interrupted out of (an immune mob, a shielded cast) shows the bar in its uninterruptible colors and hides the grid. `/kcd debug interrupt` during each cast → the flag reads false for the first and true for the second (or secret), never an error. Fail: the grid never shows for an interruptible cast (P1 then decides whether the flag is unreadable), or a Lua error. Result:
pass (owner, 2026-11-24)

**FOREVER-4. Focus (probe P9).** Client: WoW Forever. `/focus` a second hostile caster → the Focus grid and cast bar follow its casts exactly as the Target pair does for the target (FOCUS-3 on Forever). Clear the focus → the Focus pair hides. Fail: no focus pair, or one that never follows the focus. Result:
pass (owner, 2026-11-24)

**FOREVER-5. Ranks and Feral Charge (MKF-KC-09, MKF-KC-10; probes P4 and P6).** Client: WoW Forever. SPELLS-20 and SPELLS-21: one icon per ability at the highest rank you know (its tooltip names that rank), and on a Druid the Feral Charge icon follows bear and cat form without a `/reload`. Fail: two icons for one ability, a lower rank's tooltip, or an icon that goes stale on a form change. Result:
pass (owner, 2026-11-24)

**FOREVER-6. The global cooldown (ruling R5; probes P2 and P3).** Client: WoW Forever. On a Warrior with Pummel ready, press an on-GCD ability → Pummel shows no cooldown swipe for the GCD (GCD suppression, GRID-5 on Forever), and its brightness follows the cooldown alone. With the ready glow on, it may drop during the GCD and comes back when the GCD ends. Kick something with Pummel → its 10 s cooldown runs on the icon. A Mage's Counterspell is off the GCD: an instant leaves it untouched. Fail: a GCD swipe drawn as a cooldown, or a cooldown that never ends. Result:
pass (owner, 2026-11-24)

**FOREVER-7. No Cooldown Manager gate (ruling R8, MKF-KC-12).** Client: WoW Forever. SPELLS-23: a spell you know is added to your own list, an unlearned spell that is not on KickCD's list for your class is refused in words that name no Cooldown Manager, the add box tags no suggestion `not tracked`, and `/kcd diagnostics` has no `[CMCache]` section. Fail: the words Cooldown Manager anywhere on Forever, or a known spell refused. Result:
pass (owner, 2026-11-24)

**FOREVER-8. No empowered casts, no charges, no Mythic+ (MKF-KC-15, critic L2).** Client: WoW Forever. CAST-14 is Retail's (there is no Evoker): `/kcd debug events` reads `no rejected events`, and no `empower` route is registered (nothing to see; the probe's `rejected` list is empty). No icon draws a charges badge (no Forever kick has charges, probe P8). `/kcd sim` → its picker labels the first scenario **Dungeon pull, several kickers**, never Mythic+. Fail: a charges badge, a Mythic+ label, or a rejected event. Result:
pass (owner, 2026-11-24)

**FOREVER-9. The simulator (MKF-KC-15).** Client: WoW Forever. Solo, out of combat, the grids locked. `/kcd sim start pull` on a Mage → the party lines name **Mockflame Samplewick** (Counterspell) and **Mockshield Sampleforge** (Shield Bash) whole, never Samplehunter or Sampleblade, and the enemies cast Shadow Bolt, Mind Flay, Fear and Drain Life. `/kcd sim start boss` → no "Your kick gets two charges" step; the second kick finds your kick on cooldown and the expire step reads "Your kick comes back". On a Warrior, `/kcd sim start pull` → after the CC step, Pummel shows the global cooldown; on a Mage, Counterspell does not. With no usable spell on your list, `/kcd sim start pull` is refused with `Your class tracks no spell you can use: ...`. Then `/kcd sim stop` and `/reload`: your lists and settings are as they were (a simulation saves nothing). Fail: a Retail sample, a charges step, a Lua error, or a changed profile. Result:
pass (owner, 2026-11-24)

**FOREVER-10. The Spells page and the words (MKF-KC-13).** Client: WoW Forever. SPELLS-22 and SPELLS-24: the picker is captioned `Class` with the nine classes, `/kcd spells` speaks of `[CLASS]`, an existing Forever profile gains its lists and an emptied list stays empty. Fail: a spec name or a Retail class on Forever. Result:
pass (owner, 2026-11-24)

**FOREVER-11. The probe session (the 2026-11-22 rulings R3 and R4, MKF-KC-16).** Client: both. On WoW Forever, run the session [`forever-probes.md`](forever-probes.md) describes: `/kcd debug probe start`, a target and a focus caster (interruptible and not), an instant then your kick at once, a pull, the Druid's forms, the Felhunter summoned and dismissed, a dungeon zone-in, then `/kcd debug probe stop` and log out. `/kcd debug probe status` before the stop reads `probe: running, N entries (cap 500), forever 1.60.1 <build>`. Then once on Retail: start, a target caster, stop, log out. Fail: a Lua error, a status line that never counts up, or an entry recorded during a simulation. Result:
pass (owner, 2026-11-24)

**FOREVER-12. Running the `both` checks on Forever.** Client: WoW Forever. Every check in a theme whose Index row reads `both` runs on Forever too: record its Forever result on its own `Result:` line in that check, not here. Skip the checks of a Retail-only feature, which FOREVER-7 and FOREVER-8 cover by their absence: SPELLS-5 (the Cooldown Manager gate), CAST-14 (an empowered cast), GRID-12 and GRID-13 (charges), SIM-11's two charges, and the checks naming a Retail spell (read your class's Forever list instead). SPELLS-19 to SPELLS-24 are WoW Forever's own. Fail: any check of a `both` theme that fails on Forever for a reason other than a Retail-only feature. Result:
pass (owner, 2026-11-24)

### Retail regression checks (ruling R8)

R8 of 2026-11-22 changed four things on both clients, each in its own commit and test: spell availability reads `C_SpellBook` (MKF-KC-03), the spec count reads `C_SpecializationInfo.GetNumSpecializationsForClassID` and a spec id of 0 is no spec (MKF-KC-04), a plain nil `notInterruptible` reads false (MKF-KC-05), and both cast dumps test a secret before its type and name the unit whole (MKF-KC-06). These checks prove Retail still behaves as before.

**FOREVER-13. Availability through C_SpellBook (R8, MKF-KC-03).** Client: Retail. SPELLS-2 and SPELLS-4 again: swap a talent choice node → the grid swaps the spell without a `/reload`; a Hunter's pet interrupt appears with the pet and goes when it is dismissed; an unlearned talent is not drawn. Fail: a known spell missing, or an unlearned one drawn. Result:
pass (owner, 2026-11-24)

**FOREVER-14. The spec count and the spec id (R8, MKF-KC-04).** Client: Retail. The Spells page's picker lists every class with all its specs in Blizzard's order (`GetNumSpecializationsForClassID` through `C_SpecializationInfo`), and a character below level 10 still gets its class's list. Fail: a class with no specs listed, or an empty grid on a new character. Result:
pass (owner, 2026-11-24)

**FOREVER-15. The interrupt flag and the two cast dumps (R8, MKF-KC-05, MKF-KC-06).** Client: Retail. In combat, target a hostile caster: an interruptible cast shows the grid and the interruptible colors, a shielded one the uninterruptible colors (CAST-4, CAST-5). `/kcd debug castbar` and `/kcd debug interrupt` in combat → `notInterruptible` reads secret (never a plain-value line with a secret in it), and the unit is named without a realm on your realm. Fail: a Lua error in either dump, a `<secret>` inside a plain-value line, or a wrong color. Result:
pass (owner, 2026-11-24)

**FOREVER-16. Everything Forever lacks is still on Retail (clients-§6).** Client: Retail. The presence side of FOREVER-7 to FOREVER-9: SPELLS-5's Cooldown Manager gate refuses an untracked spell and the add box tags `not tracked`, `/kcd diagnostics` has its `[CMCache]` section; CAST-14's empowered cast fills the bar; a talented Mind Freeze draws its charges badge (GRID-12); `/kcd sim` labels the first scenario **Mythic+ pull, several kickers**, the boss story opens with "Your kick gets two charges", the party has four kickers by first name, and your kick never shows the global cooldown. Fail: any of them missing on Retail. Result:
pass (owner, 2026-11-24)

## Pending sign-off

On 2026-10-10 the owner marked every check in this file as passed, recorded on its `Result:` line as
`pass (owner-marked 2026-10-10)`; a check that already carried a dated owner pass keeps it. A check
added or rewritten after that date is listed here until its `Result:` line records a pass. Sign one
off on its own `Result:` line, then remove its row here.

On 2026-10-24 the owner reported that every check of the keybindings, settings layout and frame
layering run passed (LAYER-1 – 9 and PANEL-31 – 36), recorded on each one's `Result:` line as
`pass (owner, 2026-10-24)`. None was owed after that run.

On 2026-10-30 the owner reported that every check of the skinning rollout (KC-01 to KC-05 of
Ka0sAddonsCommonTasks `docs/2026-10-29-SKINNING_ROLLOUT/`), the skin overrides and the skin library
follow-ups (KC-RV to KC-02 of `docs/2026-10-30-SKIN_LIBRARY_FOLLOWUPS/`, LibKa0s v1.81.0) passed:
SKIN-1 – 29, DEGRADED-16, DIAG-20, PANEL-31 and PANEL-33 – 35, each recorded on its `Result:` line as
`pass (owner-marked 2026-10-30)`. None is owed after those runs.

LibKa0s v1.82.0 (KC-01 to KC-03 of `docs/2026-10-30-SKIN_FONTS_AND_FEEDBACK/`) re-opens SKIN-1, SKIN-2,
SKIN-6 and SKIN-9 (their expected faces moved: Prototype for Oxanium, Expressway for Inter), SKIN-11
and SIM-12 (the sim strip was removed, KC-02), and adds SKIN-30 – 36 and SIM-13; LAYER-7 is retired.

LibKa0s v1.83.0 (KC-F01 of `docs/2026-10-31-FONT_PICKERS_AND_SKIN_FACES/`) re-opens SKIN-4, SKIN-12 and
SKIN-13 (the rows read *Skin's default (X)*, and an override of a shipped face scales), and its new
faces, sizes and outline default fall on SKIN-6, SKIN-30, SKIN-34 and SKIN-35.

On 2026-10-31 the owner reported that every check of those two runs passed: SKIN-1, SKIN-2, SKIN-4,
SKIN-6, SKIN-9, SKIN-11 – 13, SKIN-30 – 36, SIM-12 and SIM-13, each recorded on its `Result:` line as
`Owner reported pass, 2026-10-31`. None is owed after those runs.

The 2026-10-31 findings remediation adds PANEL-37, PANEL-38, PANEL-39, GRID-22 and CAST-19, and rewrites PANEL-23, each owed until its `Result:` line records a pass.

The 2026-11-01 full skinning run (FS-KC-RV to FS-KC-FIX of Ka0sAddonsCommonTasks `docs/2026-11-01-FULL_SKINNING/`, LibKa0s v1.85.0) adds SKIN-37 – 42 and moves the expected result of SKIN-2, SKIN-5, SKIN-7, SKIN-36, GRID-10, LABEL-8, PANEL-33, PANEL-34 and DEGRADED-16, whose owner passes are withdrawn. Owed: all fifteen. The simulator's step panel also changes on the copy, for the owner to see on any run of it: its Steps title band is 30 high and an owned tooltip title takes `gtip.title`. KickCD hosts no library strip, so the strip's `icon.tint` does not reach it. The re-cut of LibKa0s v1.85.0 (FS-KC-GATE) rewrites SKIN-37, still owed, because each skin now states its own glow, bar background and icon border.

The owner's third smoke round (R3-FRIZ of Ka0sAddonsCommonTasks `docs/2026-11-02-SMOKE_ROUND3/`, LibKa0s v1.85.0 re-cut) adds SKIN-43 and moves the expected result of SKIN-6 (WoW Default draws Ka0s Ubuntu), whose owner pass is withdrawn. Owed: both.

The round's review (R3-FIX, the same bundle) adds SIM-16 (a slow pace keeps the story) and moves the expected result of SKIN-1 and SKIN-6 (every icon edge is 1 px), so SKIN-1's pass is withdrawn. Owed: SIM-16, SKIN-1, SKIN-6.

On 2026-11-02 the owner reported that every check on the smoke lists of the full skinning run and its smoke feedback batch (Ka0sAddonsCommonTasks `docs/2026-11-01-FULL_SKINNING/` and `docs/2026-11-01-SMOKE_FEEDBACK/`) passed, apart from DpsRace's clock font, the skinned look of the AceGUI Dropdown and the Ka0sMedia_Font and Ka0sMedia_Statusbar pickers, FadeNineSlice and IconBorder (`docs/2026-11-02-SMOKE_ROUND3/`, R3-SMOKE). Passed, recorded on each `Result:` line as `Passed (owner, 2026-11-02)`: DEGRADED-16, GRID-10, LABEL-8, PANEL-33, PANEL-34, SIM-8, SIM-14, SKIN-2, SKIN-5, SKIN-7, SKIN-36, SKIN-38, SKIN-39, SKIN-40, SKIN-41 and SKIN-42. Failed, re-opened as R3-L3 (IconBorder's 1 px outline and zoom) and recorded as `Failed (owner, 2026-11-02): re-opened as R3-L3`: SKIN-37.

The owner's fourth smoke round (R4-SEP of Ka0sAddonsCommonTasks `docs/2026-11-03-SMOKE_ROUND4/`, LibKa0s v1.85.0 second re-cut) adds DIAG-46 and moves the expected result of DIAG-20 (a dark gold band and no line under the title), whose owner pass is withdrawn. Owed: both.

The owner's fifth smoke round (R5-RV of Ka0sAddonsCommonTasks `docs/2026-11-03-SMOKE_ROUND5/`, LibKa0s v1.85.0 fourth re-cut) adds DIAG-47 (the library windows' darker header band, flush inside the edge, its children centered) and SKIN-44 (the skin list closes on an outside press). Owed: both.

The same round's R5-ICON adds SKIN-45 (the Spells page's icons cropped 0.07 a side and edged 1 px in `icon.outline` while the settings pages wear the skin; the spec picker's inline icons cropped). Owed: SKIN-45.

The owner's sixth smoke round (R6-RV of Ka0sAddonsCommonTasks `docs/2026-11-03-SMOKE_ROUND6/`, LibKa0s v1.85.0 fifth re-cut, OptionsSkinPicker minor 11) adds SKIN-46 (the picker copy opens and closes clean). Owed: SKIN-46.

The same round's R6-PV adds SKIN-47 (the picker's eye in unlock mode: a picker opened over locked frames unlocks them, the eye toggles the lock, every close puts it back) and moves the expected result of SKIN-22 (the picker now carries the eye), whose owner pass is withdrawn. Its review adds SKIN-48 (the eye across a profile switch and a reset, a /kcd skin refused in combat between). Owed: SKIN-22, SKIN-47, SKIN-48.

The 2026-11-15 seed check (KickCD#39, `docs/seed-research/2026-11-15-retail/`) adds SPELLS-17 and SPELLS-18 for the two ids it corrected in `defaults/Spells.lua`. Owed: both.

The 2026-11-23 WoW Forever seed run (MKF-KC-07 and MKF-KC-08 of Ka0sAddonsCommonTasks `docs/2026-11-23-MULTIMETERS_KICKCD_FOREVER_PORT/`, `docs/seed-research/2026-11-23-forever/`) adds SPELLS-19 for the nine new Forever lists in `defaults/Spells_Forever.lua`. Owed: SPELLS-19. Its rank resolver (MKF-KC-09, `core/SpellRanks.lua`) adds SPELLS-20. Owed: SPELLS-20. Feral Charge's form override (MKF-KC-10) adds SPELLS-21. Owed: SPELLS-21. The per-client seeding (MKF-KC-11) adds SPELLS-22. Owed: SPELLS-22. The Forever add gate (MKF-KC-12) adds SPELLS-23. Owed: SPELLS-23. The per-client Spells page and `/kcd spells` words (MKF-KC-13) add SPELLS-24. Owed: SPELLS-24.

The rest of the WoW Forever port (MKF-KC-14 to MKF-KC-18 of the same bundle) adds the [WoW Forever](#wow-forever) theme, FOREVER-1 to FOREVER-16, and the Index's Client column. Owed: FOREVER-1 to FOREVER-16.

The LibKa0s v1.105.0 adoption run (AD-88-KC of Ka0sAddonsCommonTasks `docs/2026-11-17-LIBKA0S_V1_105_ADOPTION/`, LibKa0s#88, ruling 2) brings the sim strip back, docked on each grid and free cast bar, reversing D-13: it rewrites SIM-12, whose owner pass is withdrawn, and adds SIM-19. LAYER-7 stays retired; SIM-19 covers the strip's stacking. Owed: SIM-12, SIM-19.

The same run's AD-86-KC (LibKa0s#86) gives both drag strips a settings mark: it adds GRID-23 and CAST-20 and amends GRID-14. Its review moves the expected result of DIAG-21, DIAG-22 and DIAG-23 (the library windows' settings marks and tooltips, from the v1.105.0 re-vendor), whose owner passes are withdrawn, and of SKIN-22, SKIN-46 and SKIN-47 (the picker's gear in its title bar), and adds DIAG-48 (each library window's gear opens KickCD's panel). Owed: GRID-14, GRID-23, CAST-20, DIAG-21, DIAG-22, DIAG-23, DIAG-48, SKIN-22, SKIN-46, SKIN-47.

The same run's AD-92-KC (LibKa0s#92) moves every HUD tooltip onto the Tooltip placers: an icon's spell tooltip opens beside its whole display (body), both drag strips' tooltips attach above the strip (chrome). It adds GRID-24 and amends GRID-17, CAST-10, CAST-15, GRID-23, CAST-20 and LAYER-9 (each amended check owes a fresh pass); its review adds the late-growth step to GRID-24. Owed: GRID-17, GRID-23, GRID-24, CAST-10, CAST-15, CAST-20, LAYER-9.

The same run's AD-79-KC (LibKa0s#79) moves the report verbs onto the debug console (`/kcd spells list` and `/kcd debug spells|castbar|interrupt|events`, one chat pointer each): it adds DIAG-49 and DEGRADED-17 and amends DIAG-1, DIAG-2, DIAG-5 and DEGRADED-15. Owed: DIAG-1, DIAG-2, DIAG-49, DEGRADED-17.

The same run's AD-87-KC (LibKa0s#87) renames the simulator's party to the collection's sample characters, read from `Sim.Sample()`: it adds SIM-20 and amends SIM-10, SIM-12 and SIM-14. Owed: SIM-14, SIM-20 (SIM-10 and SIM-12 were already owed).

The adoption feedback run (AF-RV-KC and AF-STRIP-KC of Ka0sAddonsCommonTasks `docs/2026-11-19-ADOPTION_FEEDBACK/`, LibKa0s v1.107.0, the owner's ruling: all three marks on every strip) gives both drag strips the X and points each gear at its own display's entry: it adds GRID-25 and CAST-21 and amends GRID-23 and CAST-20 (the marks' order, tints and the gear's page). Owed: GRID-23, GRID-25, CAST-20, CAST-21.

The skin-defaults run (SD-RV-KC of Ka0sAddonsCommonTasks `docs/2026-11-20-LIBKA0S_94_97_99_100/`, LibKa0s v1.108.0) adds SKIN-49 and SD-SK-KC.1 adds SKIN-50: every Font shadow row is disabled while its `Use the skin's shadow` box is ticked, and the cast bar's fill colors and the cooldown tint keep no skin box; the charges badge draws the skin's HUD shadow. A drag strip whose rect reads secret now shows its tooltip above its nearest readable ancestor (LibKa0s#99); KickCD's strips sit on readable frames, so GRID-17 and CAST-10 do not move. Owed: SKIN-49, SKIN-50.

The strip right-click run (SRC-KC-01 and SRC-KC-02 of Ka0sAddonsCommonTasks `docs/2026-11-23-STRIP_RIGHT_CLICK/`, LibKa0s v1.111.0, standard v2.118.0's *A right-click opens what the gear opens*) drops both strips' `onRightClick`, so a right-click on either strip or any of its marks opens the gear's page, this display's entry on the Units page, instead of the parent page: it adds GRID-26 and CAST-22 and amends GRID-23, CAST-11 and CAST-20. Owed: GRID-23, GRID-26, CAST-11, CAST-20, CAST-22.

The feedback batch (FB-KC-01 of Ka0sAddonsCommonTasks `docs/2026-11-24-FEEDBACK_BATCH/`, LibKa0s v1.112.0, standard v2.119.0's options-ui-§17 ladder and preview stand-in) makes every "Use class color" HUD color follow a class that resolved, then the skin's color, then the swatch, resolves the player while unlocked or in Sim mode, and repaints the label and the cast bar's colors on a target or focus swap: it adds LABEL-16, LABEL-17 and CAST-23. The re-vendor drops High Contrast's HUD shadow to 1, -1, so SKIN-50's High Contrast step now reads a 1 px shadow, and turns the library copy window into a companion with the close alone (DIAG copy-window checks see no gear on it). Owed: LABEL-16, LABEL-17, CAST-23, SKIN-50.

The feedback batch round 2 (FB2-KC-01 of Ka0sAddonsCommonTasks `docs/2026-11-24-FEEDBACK_BATCH/R2_SMOKE_FEEDBACK.md`, LibKa0s v1.113.0, standard v2.120.0) leaves the step panel to the library, which now opens it on every start, and drops the simulator's own copy of the sample characters: it adds SIM-21 and SIM-22. Owed: SIM-21, SIM-22.

On 2026-11-24 the owner reported that these checks passed on their smoke sheet (a copy of `Ka0sPendingSmoke-2026-11-23.csv`, with the KickCD and Multi Meters port's rows reported in chat), recorded on the owner's word on each `Result:` line as `pass (owner, 2026-11-24)`: from the skin-defaults run (Ka0sAddonsCommonTasks `docs/2026-11-20-LIBKA0S_94_97_99_100/`) SKIN-49 and SKIN-50 on Retail; from the WoW Forever port (Ka0sAddonsCommonTasks `docs/2026-11-23-MULTIMETERS_KICKCD_FOREVER_PORT/`) SPELLS-19 to SPELLS-24 and FOREVER-1 to FOREVER-16, each on the client it names. A FOREVER check carries its result on the line after its `Result:`, which the theme's doc-shape test keeps empty.

The LibKa0s v1.124.0 re-vendor run (RV124A-KC of Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/`) moves the icon tooltip's placement, growth re-placement and owner-checked hide onto LibKa0s-Tooltip-1.0 minor 2 (`PlaceOr`, `FollowGrowth`, `HideFor`), retiring the module's own size hook. It adds GRID-27. Owed: GRID-24, GRID-27.

The same run's PS-KC (LibKa0s#120, WidgetsDragHandle 18, Widgets 31) hands both drag strips' placement and width to the library's place spec, on a block spanning the display and the label and anchored cast bar beside it, and docks the sim strip `dock = "anchor"` on the drag strip: it adds GRID-28, CAST-24 and SIM-23, and SIM-12's expected strip (along the grid's top edge, above its label, as wide as the grid) still holds by default. Owed: GRID-28, CAST-24, SIM-23.

The test and sim mode re-look of 2026-12-09 (`docs/test-sim/2026-12-09/`) refuses the three spell-list resets during a session (TS-1) and pushes back the `boss` scenario's fourth cast (TS-3), and raises a shield mid-cast in `miss` (TS-4), with the Non-interruptible *Bar color* tooltip pointing there (TS-2): it adds SIM-24 and SIM-25 and amends SIM-11. Owed: SIM-11, SIM-24, SIM-25.

The LibKa0s v1.130.0 re-vendor run (LG of Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/`,
`docs/revendor/2026-12-09-v1.130.0/`) refuses the Yes of the *Reset all settings* and Spells
*Defaults* popups in combat when the popup was opened before the pull (`08c934d`,
`O.RefuseInCombat`), hands the step panel's session pin to the library (`44743a8`, `d.panel.close =
"session"`: while pinned the settings mark takes the close mark's corner) and draws the Spells band
into the library's List group (`2de9f1e`): it adds COMBAT-12 and PANEL-40 and amends SIM-13, whose
owner pass is withdrawn. Owed: SIM-13, COMBAT-12, PANEL-40.

The LibKa0s v1.132.0 re-vendor (RV-KC of Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`,
`docs/revendor/2026-12-13-v1.132.0/`) brings the perf report's `client:` line (Perf minor 19), pins
that test and sim mode never draw the player's name (LibKa0s#138), and adds the dependent rows' Needs
tails on the Cast bar and Text label entries (LibKa0s#135): it adds PANEL-41, SIM-26 and DIAG-50.
Owed: PANEL-41, SIM-26, DIAG-50.

The LibKa0s v1.133.0 re-vendor (RV133-KC of Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`,
M6, `docs/revendor/2026-12-14-v1.133.0/`) brings the debug console's minimize mark and fold
(DebugLogWindow minor 6, LibKa0s#139) and ships the two icons the mark draws: it adds
DIAG-51. Owed: DIAG-51.

The fade (FF-1 and FF-2 of Ka0sAddonsCommonTasks `docs/2026-12-15-FADE_AND_FOLDED_MARKER/`, LibKa0s
v1.134.0, `docs/revendor/2026-12-15-v1.134.0/`, LibKa0s#98) adds the General page's Window tab and
fades the icon grids, the cast bars and the library's windows: it adds FADE-1 to FADE-10 and amends
PANEL-31 and SKIN-4 (the strip gains Window before Skin), whose owner passes are withdrawn. The grid
now holds its Master alpha after a visibility refresh, which FADE-2 checks. KickCD builds no folded
window, so the fold's mode marker changes nothing here. Owed: FADE-1, FADE-2, FADE-3, FADE-4,
FADE-5, FADE-6, FADE-7, FADE-8, FADE-9, FADE-10, PANEL-31, SKIN-4.

The 2026-12-13 issue batch's KC-35 (KickCD#35) hangs the label's text off its 1x1 holder by the
label's own anchor point instead of centering it there, so a large font grows away from the attach
frame: it adds LABEL-18 (its sideways and centered steps added by the test and sim re-look of
2026-12-14, TS-8, before any sign-off). Owed: LABEL-18.

The 2026-12-13 issue batch's KC-5 (KickCD#5) tracks the player's own items beside the spells: an
**Add type** (Spell / Item) beside the Spells page's picker, `item:<id>` on the `/kcd spells` verbs,
and an item's cooldown on the grid while it is carried or worn. It adds SPELLS-25 to SPELLS-29.
Owed: SPELLS-25, SPELLS-26, SPELLS-27, SPELLS-28, SPELLS-29.

The test and sim mode re-look of 2026-12-14 (`docs/test-sim/2026-12-14/`) gives KC-5's items and
KC-35's label growth sim and suite coverage: a new `item` scenario steps the player's own listed item
(TS-1), takes it away and back, and the stop hands the grids back to the player's real items (TS-2);
the Spells page's **Add type** tooltip names the scenario, amending SPELLS-25 (TS-7), and SIM-4's idle
listing gains `item`, so its owner pass of 2026-10-23 is withdrawn;
`item` refuses a list with no item (TS-3); and the sim strip clears a label at a large font (TS-6).
It adds SIM-27 to SIM-29. Owed: SIM-4, SIM-27, SIM-28, SIM-29.

The test and sim mode re-look of 2026-12-16 (`docs/test-sim/2026-12-16/`) pairs the simulator with
the fade: a stop now finishes every grid and cast-bar fade-out its re-sync started, so the session's
cast leaves with the strip (TS-1); a session played under live fades shows the masked fade on
demand in `miss` (TS-2); and the Sim mode box unticks at once while the step panel fades out (TS-4). It adds SIM-30 and SIM-31. Owed: SIM-30, SIM-31.

The window-titles run of 2026-12-18 (Ka0sAddonsCommonTasks `docs/2026-12-18-WINDOW_TITLES/`, WT-KC)
makes every window title bar read the addon's name without the brand word. It adds WT-1 and amends
DIAG-20's quoted title. Owed: WT-1.

The perf and loads run of 2026-12-19 (Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/`,
PL-R-KickCD) makes the Spells page draw only what moved, times its renders, and moves the first-run
skin picker off the login and regen frames. It adds PL-1 – 13 ([Frame budgets](#frame-budgets-2026-12-20)).
Owed: PL-1 – 13.

The test and sim mode re-look of 2026-12-26 (`docs/test-sim/2026-12-26/`) gives the 2026-12-24
settings a session view: in `item` a carried item is a stack of 3 that a use takes one from, so
**Show item count** moves (TS-1); a kick ends a cast with the client's pair of end events, and a held
bar survives the pair and the stop (TS-2, TS-3). It adds SIM-32 and SIM-33. Owed: SIM-32, SIM-33.

The LibKa0s v1.148.0 re-vendor (2026-12-28; `docs/revendor/2026-12-28-v1.148.0/`, RV-KC of Ka0sAddonsCommonTasks
`docs/2026-12-28-ISSUE_BATCH/`) adds FADE-11 (Tool window scale) and FADE-12 (the default a composed row's
tooltip says). Owed: FADE-11, FADE-12.

The LibKa0s v1.149.0 re-vendor (2026-12-29; `docs/revendor/2026-12-29-v1.149.0/`, R2-KC of Ka0sAddonsCommonTasks
`docs/2026-12-29-ISSUE_BATCH_2/`) adds FADE-13 (the windows Tool window scale's tooltip names). Owed: FADE-13.

The test and sim mode re-look of 2026-12-30 (`docs/test-sim/2026-12-30/`) adds a sixth scenario,
`friend`: a friendly caster the grid stays closed for (TS-2), a kick that is off cooldown but cannot
be used (TS-3) and, on Retail, an empowered cast (TS-1). It adds SIM-34 and SIM-35. SIM-4's listing
gains `friend`, so its owner pass of 2026-12-16 is withdrawn. Owed: SIM-4, SIM-34, SIM-35.

The settings review of 2026-12-30 (`docs/settings/2026-12-30/`) adds SREV-11 to SREV-13.
Owed: SREV-11, SREV-12, SREV-13.

The settings review of 2026-12-31 (`docs/settings/2026-12-31-2/`) adds SREV-14. Owed: SREV-14.

The owner's rulings of 2026-12-31 on the Retail seed run (`docs/seed-research/2026-12-30-retail/`)
change eleven default lists in `defaults/Spells.lua` and drop the Nightborne racial. They add SPELLS-30
to SPELLS-34. Owed: SPELLS-30, SPELLS-31, SPELLS-32, SPELLS-33, SPELLS-34.

## Help glyph (2026-11-27)

The owner picked the help and missing-icon glyphs (Ka0sAddonsCommonTasks round 6). Unrun.

| ID | Check | Result |
|---|---|---|
| GLYPH-1 | Unlock the icon grid and the cast bar: each drag strip shows the **?** help mark as a white filled circle with the question mark cut out (Phosphor `ph:question`), not the bare **?**; hovering it still shows the help tooltip. | |

## Window titles (2026-12-18)

A window title bar reads the addon's name without the brand word (WT-KC). The brand stays on the settings
category and page headers, the key-binding header, the launcher label and the diagnostics markers. Unrun.

| ID | Check | Result |
|---|---|---|
| WT-1 | `/kcd debug window` → the console's title bar reads **KickCD — Debug**, not "Ka0s KickCD — Debug". `/kcd perf start` → the perf panel's title reads **KickCD — Perf Run…** (the library's suffix), with no "Ka0s". `/kcd diagnostics` → the report's markers still read "Ka0s KickCD diagnostics …"; the settings category still reads "Ka0s KickCD". `/kcd unlock` (Focus on) → the two drag strips read **KickCD — Target** and **KickCD — Focus**, with no "Ka0s" (owner ruling 2026-12-19). | pass (owner-marked 2026-12-19) |

## Frame budgets (2026-12-20)

The perf and loads run (Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/`, PL-R-KickCD;
performance-§13 and §14). Run on both clients. Open Settings → KickCD → Spells on a class with a few
tracked spells; `/kcd debug on` where a check reads `[TIMING]` lines. Unrun.

| ID | Check | Result |
|---|---|---|
| PL-1 | Spells page: untick a row's enable box, then pick another category on a row. Each change shows at once, the row stays where it is, the page does not flash or scroll back to the top, and the HUD follows (a disabled spell leaves the grid). `/reload` → both changes kept. | owner reported pass (2026-12-25) |
| PL-2 | Spells page: add a spell by id, remove one, drag a row to a new place, and pick another spec. Each time the rows redraw, but the spec picker, the add box (and anything typed in it) and the *Spell list* tab stay put; the drag lands where it was dropped. | owner reported pass (2026-12-25) |
| PL-3 | Spells page: change the add box's **Type** (Spell → Item → Spell). Only the add box changes (its hint and tooltip); the rows do not redraw or scroll. | owner reported pass (2026-12-25) |
| PL-4 | Spells page open, swap a talent that teaches or removes a listed spell (or learn one at a trainer on WoW Forever). Within a moment the row's known mark updates (the dimmed *not known* look comes or goes), with no full redraw. Repeat with the page on another tab, then come back: the marks are current. | owner reported pass (2026-12-25) |
| PL-5 | Spells page: scroll down, click another settings page (or another addon's), then come back. The page reappears instantly, at the same scroll, with the same rows. Close Settings and reopen it on Spells: the same. | owner reported pass (2026-12-25) |
| PL-6 | Spells page: pick another class or spec in the picker, close Settings (Escape), reopen it on Spells. The picker is back on your own class and spec, with its rows. While Settings is closed, `/kcd spells add <id>` then reopen: the new row is there. | owner reported pass (2026-12-25) |
| PL-7 | Track an item you have never looked at this session (e.g. a trinket in the bank, `/kcd spells add item:<id>`), `/reload`, open Spells: a row may show its id while the name loads; tab away and back, and it shows the item's name. | owner reported pass (2026-12-25) |
| PL-8 | `/kcd debug on`, open the Spells page for the first time this session: one `[TIMING] Spells page` line (kind `open`). Add a spell: a `Spells rows` line. Change the add box's Type: a `Spells band` line. Reopen after a list change: a `Spells page` line (kind `transition`). Note the ms each line reports for the owner (none should approach 50 ms on first open, 16 ms after). | owner reported pass (2026-12-25) |
| PL-9 | `/kcd diagnostics` (logging on or off): the report ends with a `timing` section listing the Spells timers with their count, last and worst ms, and any long frames caught, before the end marker. | owner reported pass (2026-12-25) |
| PL-10 | New profile (`/kcd profile` → new, or a fresh character) with the skin picker unseen: `/reload`. The **Choose a skin** window does not appear the moment the world loads; it appears a few seconds later. Reload again and pull a dummy straight away so you are in combat when that moment comes: no window in combat; it appears just after combat ends. Switching to another unseen profile still shows it at once. | owner reported pass (2026-12-25) |
| PL-11 | Track a Healthstone or a potion you do not carry: its row reads *not carried*. Close Settings, make the Healthstone (or loot the potion), reopen Settings on Spells: the row now reads *carried*, and its tooltip says so. With the page open, use the last one: the mark turns to *not carried* within a moment. | owner reported pass (2026-12-25) |
| PL-12 | Spells page, Type **Item**: type a few letters of a bag item so the list shows. Close Settings, loot a new potion, reopen and type its name: it is suggested. Type **Spell**: type a few letters, close Settings, take a talent that grants a spell (or learn a rank on WoW Forever), reopen and type it: it is suggested. A plain tab away and back keeps whatever you had typed. Open the page from the AddOns list while in combat: nothing flickers or redraws under the combat cover. | owner reported pass (2026-12-25) |
| PL-13 | On a profile that has already seen the skin picker, `/reload` and type `/kcd skin` straight away (within about five seconds of the world loading). The **Choose a skin** window stays up until you close it; it does not close by itself a few seconds later. | owner reported pass (2026-12-25) |

## Icon crop and the pooled Spells list (2026-12-22)

The Item Search redesign and LibKa0s #140+ run (Ka0sAddonsCommonTasks `docs/2026-12-21-IS_REDESIGN_LK140/`,
IR-R-KickCD): game icon art cropped 0.08 a side through LibKa0s v1.138.0 (the owner's R10/R11), and the
Spells page's rows on the library's pooled reorder list (LibKa0s#161). Run on both clients. Unrun.

| ID | Check | Result |
|---|---|---|
| IR-1 | `/kcd unlock` (or start `/kcd sim start pull`): the cast bar's spell icon and every icon-grid icon show no ragged Blizzard border at their edges, the same trim on both. Compare one icon against Blizzard's own action bar: a little more of the edge is trimmed than before on the Spells rows (0.07 then) and the same on the HUD. | owner reported pass (2026-12-25) |
| IR-2 | Units → Target → Icons → Size and layout → **Icon zoom**: the slider starts at 0.08 (it cannot go lower) and its tooltip says 0.08 is the standard crop. At 0.25 the art crops much tighter; back to 0.10 (the default) it is as before. `/kcd set units.target.icons.zoom 0.05` is clamped to 0.08 (the slider's minimum): the slider then reads 0.08. A profile saved earlier with a zoom below 0.08 draws at 0.08 and keeps its saved value. | owner reported pass (2026-12-25) |
| IR-3 | Settings → KickCD → Spells: each row's spell icon is cropped like the HUD's (no rough edge), with its 1 px edge when the panel wears the skin. The spec picker's spec icons and, where the client has no class atlas, the class icons are cropped too. | owner reported pass (2026-12-25) |
| IR-4 | Spells page, a list of five or more: drag a row by its handle to a new place. The ghost follows, the gold line marks the drop, the row lands there, the HUD's order follows. Then add a spell by id, remove one, and drag again: each time the rows show the new list at once, with no flash and no scroll jump, the spec picker and the add box (and what is typed in it) stay put, and every row's icon, name, enable box, known mark and category match its spell. | owner reported pass (2026-12-25) |
| IR-5 | Spells page: hover a row's icon and its name (the spell tooltip), untick its enable box (the icon dims, the HUD drops it), change its category, then click Remove on another row. Each acts on the row it was clicked on, also right after a drag moved that row. `/reload` → all kept. | owner reported pass (2026-12-25) |
| IR-6 | Spells page: switch the skin (`/kcd skin`, another skin), then pick another spec and back. The rows, their handles and boxes wear the new skin, with nothing left over from the old one. Start a drag and, holding it, press Escape to close Settings; reopen on Spells: no ghost or gold line is left on screen and the list is as it was. | owner reported pass (2026-12-25) |
| IR-7 | `/kcd debug window`, `/kcd perf start`, the sim step panel (`/kcd sim start pull`), then `/kcd skin`: each window's title is centered and shown whole; narrow the debug console as far as it goes: the title slides left and ends in an ellipsis rather than running under the close button (LibKa0s#140). Switch the rail and tabs on the Units page, then the profile: each page comes back at once with its rows (LibKa0s#160). | owner reported pass (2026-12-25) |

## Settings coverage (2026-12-24)

The settings coverage run (`docs/settings-coverage/2026-12-24/`, PIL-BLD-KC): the settings the owner
ruled **build**, each at a new path whose default draws exactly what KickCD drew before. Run on both
clients. Owner reported pass, 2026-12-25.

| ID | Check | Result |
|---|---|---|
| SCOV-1 | Upgrade with an existing profile, then `/kcd unlock` and a sim (`/kcd sim start pull`): the icons, their swipe, the countdown in the middle, the charges number at the bottom right in the same face, size and color, and the dim on cooldown (the number dims with the icon) all look exactly as before the update. | owner reported pass (2026-12-25) |
| SCOV-2 | Units → Target → Icons → Annotations → Cooldown text: set **Cooldown text X offset (px)** to 10 and **Y** to -10: the countdown moves right and down on every Target icon at once. Type `/kcd set units.target.icons.cooldownTextOffsetX 99`: it stores 32. Untick **Show cooldown text**: both offsets gray out. Back to 0, 0: centered as before. | owner reported pass (2026-12-25) |
| SCOV-3 | Icons → Annotations → Charges: on a charge spell, set **Charges anchor point** to Top left: the number jumps to the top-left corner, with the X/Y offsets now measured from there and not mirrored: at the default -2, 2 it sits 2 px left of and above the corner, and the anchor point's tooltip says so. Each of the nine points places it where its name says. Back to Bottom right: as before. | owner reported pass (2026-12-25) |
| SCOV-4 | Icons → Appearance → States: untick **Show cooldown swipe**: the radial swipe stops on cooldown and recharge, while the cooldown opacity, tint and countdown still show. Tick it: the swipe is back. | owner reported pass (2026-12-25) |
| SCOV-5 | Icons → Appearance → States: untick **Dim text with the icon**, then use a tracked spell: the icon art and border dim, the countdown and charges number stay at full opacity. When it comes ready the art is back at full. Tick it: the whole icon dims again, text with it. | owner reported pass (2026-12-25) |
| SCOV-6 | List an item you carry several of (`/kcd spells add item:5512` with Healthstones, or a potion stack): with **Show item count** off (the default) no number shows. Tick it (Icons → Annotations → Charges): the badge shows how many you carry, and it follows when you use or loot one. Untick **Show charges**: the row grays out. | owner reported pass (2026-12-25) |
| SCOV-7 | Icons → Annotations → Charges font: the block reads the skin's font, size and color by default (unchanged look). Untick **Use the skin's font** and pick another face, set Font size 20, a color and Font shadow: the charges number takes each at once; the countdown is untouched. Switch the skin with the box ticked again: the number follows the skin. `/reload` → kept. | owner reported pass (2026-12-25) |
| SCOV-8 | Units → Target → Cast bar → Text → Cast time: set **Cast time format** to *Remaining (2.1)*; on a target dummy cast the time reads `2.1`, not `2.1 / 3.0`, from the next frame, and the unlocked preview reads `0.0`. Untick **Show cast time**: the format row grays out. Back to *Remaining / total*: exactly as before. | owner reported pass (2026-12-25) |
| SCOV-9 | Cast bar → General: with **Hold after a cast** at 0 (the default) the bar hides the moment a cast ends, as before. Set it to 1.0: an interrupted, failed or finished cast leaves the bar frozen where it stopped for one second, then it hides; a new cast replaces it at once; changing target during the hold hides it at once. | owner reported pass (2026-12-25) |
| SCOV-10 | Cast bar → Size and position → Size: set **Cast bar scale** to 1.5 and **Cast bar opacity** to 50% on Target: the bar grows and shows at half opacity at once, also through its fade-in; a non-interruptible cast in the *casting an interruptible spell* visibility still hides it. Master scale and Master alpha still leave the bar alone. Back to 1.00 / 100%: exactly as before. | owner reported pass (2026-12-25) |
| SCOV-11 | Icons → Size and layout → Position: type **X position (px)** 200 for Target: the grid jumps 200 px right. `/kcd unlock` and drag it with the panel open: both sliders follow the drop. Master controls → *Reset position*: the grid and the sliders go back (0, 120). Link Focus to Target and pick Focus: the Icons strip stays live and Size and layout shows Focus's own two position sliders over the link note. | owner reported pass (2026-12-25) |
| SCOV-12 | Cast bar → Size and position: with Anchor mode *Anchored to primary icon* no X/Y position rows show; pick *Free*: **X position (px)** and **Y position (px)** appear and move the bar; a drag updates them. | owner reported pass (2026-12-25) |
| SCOV-13 | Settings → KickCD → General: the strip reads Master controls, Simulator, **Advanced**, Window, Skin. Advanced holds one row, **Frame strata**, at Medium; its tooltip names the HUD's three displays and the default. Pick *High*: the icon grids and cast bars draw over a Medium frame they sat under (a bag window or a map), the cast bar still over its grid and the label over both. Back to *Medium*: exactly as before. The General page's Defaults tooltip names the Advanced tab. | owner reported pass (2026-12-25) |
| SCOV-14 | Units → Icons: the strip starts with **Visibility**, one row, **Unit visibility**, at *Same as General visibility*; with General visibility at its default nothing changes. Set Focus's Unit visibility to *Always* with General visibility on *When the tracked unit is casting an interruptible spell*: the Focus grid and its label show all the time and its cast bar on any focus cast, interruptible or not, while Target still shows only on an interruptible target cast. Back to *Same as General visibility*: as before. | owner reported pass (2026-12-25) |
| SCOV-15 | Link Focus to Target and pick Focus on the Units page: Icons > Visibility still shows Focus's own Unit visibility (it is per unit), and General > Master controls > General visibility's tooltip says a unit's own Unit visibility can override it. | owner reported pass (2026-12-25) |

## Settings review (2026-12-25)

The settings panel review (`docs/settings-review/2026-12-25/findings.md`, PIL-REV), read from code: the
owner dropped screenshots on 2026-12-25, so how the panel looks is checked here and in ordinary play,
never from a capture checklist. Run on both clients. No stored setting moves: an existing profile keeps
every value. SREV-1 supersedes the General strip named in SKIN-4, FADE-1 and SCOV-13 and the Simulator
tab in SIM's step delay check. SREV-7 supersedes IR-2's label and readout: the row is now **Icon crop (%)**, the
slider reads 8% at its floor and 10% at the default, and its tooltip says "8% trims the game's own
icon border"; run IR-2's crop, clamp and saved-profile checks under the new label, reading 8%, 25% and
10% for 0.08, 0.25 and 0.10.

| ID | Check | Result |
|---|---|---|
| SREV-1 | Settings → KickCD → General: the strip reads **Master controls \| Advanced \| Window \| Skin**, with no Simulator tab. Advanced shows two headings: **Displays** with *Frame strata* at Medium, then **Simulator** with *Simulation step delay (seconds)* at 1. Set the delay to 3 and run `/kcd sim start pull`: the steps come three seconds apart; `/kcd sim stop`. Hover the page's **Defaults**: it reads "Restore every General setting on this profile to its default: ..." and says the Skin tab and the Minimap button keep theirs; press it: the delay is back at 1 and the skin and minimap button are unchanged. | owner reported pass (2026-12-25) |
| SREV-2 | Units → Target → Cast bar → General: untick **Enable cast bar**. Every row on General, Size and position, Text, Interruptible and Non-interruptible grays out, except Enable cast bar itself and each color swatch with its **Use class color** box, which stay live. Tick it again: every row is back as it was. | owner reported pass (2026-12-25) |
| SREV-3 | Cast bar → Size and position: with **Auto-size to icon grid** on and Orientation *Horizontal*, **Cast bar width (px)** is gray and **Cast bar height (px)** live; set Orientation to *Vertical*: the two swap. Untick Auto-size: both are live. With **Icon position** at *Off* (the default), **Icon size (px)** is gray; pick *Left*: it comes alive and sizes the icon. | owner reported pass (2026-12-25) |
| SREV-4 | Cast bar → Text: untick **Show spell name**: its Anchor point, X offset, Y offset and **Maximum characters (0 = no limit)** gray while the Cast time rows stay live; tick it, then untick **Show cast time**: Cast time format and the cast time's Anchor point and offsets gray. Hover the spell name's X offset: the tooltip ends "Default: 0 px. Needs Show spell name. Needs Enable cast bar (Cast bar > General)." | owner reported pass (2026-12-25) |
| SREV-5 | Text label → General: untick **Show label**: Label text and every Placement and Font row gray, the Font color swatch and its Use class color excepted. Link Focus to Target and pick Focus in the band: Focus's Label text grays and comes back with Target's Show label. | owner reported pass (2026-12-25) |
| SREV-6 | Icons → Annotations: untick **Show cooldown text**: the countdown's two offsets and its font block gray (its Font color swatch and Use class color stay live). Untick **Show charges**: Show item count, Charges anchor point, both charges offsets and the Charges font block gray. `/kcd unlock`: **Show tooltip on hover** is gray and its tooltip ends "Needs Lock frame (the General page > Master controls)."; `/kcd lock`: it is live. | owner reported pass (2026-12-25) |
| SREV-7 | Reworded rows, a sample. Icons → Size and layout reads **Icon spacing (px)**, **Icon crop (%)** reading 10%, **Secondary size (% of primary)** reading 50% and, under Secondary block, **Y offset (px)** (its tooltip says positive moves the block down); moving Icon crop or Secondary size changes the icons exactly as the old sliders did, and Icon crop stops at 8%. Appearance reads **Cooldown color**, and Ready opacity and Cooldown opacity read 100% and 25%. Cast bar → Size and position reads **Icon anchor point** and **Cast bar anchor point**. Master controls → Master scale's tooltip ends "The cast bars keep their own Cast bar scale (Units > Cast bar > Size and position)." Each row hovered ends with its "Default: ..." sentence, before any Needs. | owner reported pass (2026-12-25) |
| SREV-8 | Ready glow: set Primary glow trigger to *Always* and Primary glow style to *Pixel border*: the rows read **Primary frequency (laps per second)** and **Primary length (px, 0 = automatic)**; at 1 the lines go round the icon once a second. Frame strata's tooltip opens "Which layer the icon grids, cast bars and labels draw in, all three together." | owner reported pass (2026-12-25) |
| SREV-9 | Layout, on both clients, under Ka0s Default and one other skin with Ignore settings panel unticked: open every tab touched above at the panel's usual size. No label clips, overlaps its neighbor or wraps onto a second line, the two Advanced headings sit above their rows, and grayed rows read as grayed in both skins. | owner reported pass (2026-12-25) |
| SREV-10 | Offset and orientation tooltips. Text label → Placement: hover **X offset (px)** and **Y offset (px)**: they read "Horizontal offset from the anchor, in pixels (positive = right). Default: 0 px." and "Vertical offset from the anchor, in pixels (positive = up). Default: 12 px.". Cast bar → Size and position, Anchor mode *Anchored to primary icon*: the two offsets read "Horizontal offset from the icon's anchor point, in pixels (positive = right). Default: 0 px." and "Vertical offset from the icon's anchor point, in pixels (positive = up). Default: -1 px.". Cast bar → General → **Orientation**: its tooltip says a vertical bar stands upright and that Growth direction picks the side it fills toward. Moving each slider moves the label or bar exactly as before. | owner reported pass (2026-12-25) |

## Settings review (2026-12-30)

The changes the owner ruled in on 2026-12-31 (`docs/settings/2026-12-30/04_PLAN.md`). No stored setting
moves: an existing profile keeps every value. Run each on both clients.

| ID | Check | Result |
|---|---|---|
| SREV-11 | Units → Target → Icons → Ready glow: set the primary trigger to *Always* and the primary style to *Auto cast sparkles*. On a profile that never moved it, **Primary frequency (laps per second)** reads 0.125 and the sparkles look as before. Drag it away, then drag it back: it stops at 0.100, 0.125 and 0.150, so 0.125 can be picked by dragging. Do the same with the secondary style and **Secondary frequency (laps per second)**, and once on Focus (unlinked). Fail: a drag that jumps from 0.100 to 0.150. | pass (the owner's word, 2027-01-01) |
| SREV-12 | Units → Target → Cast bar → General: the hold row reads **Hold after a cast (seconds, 0 = off)** on one line, at the value it had before the update. Hover **Enable cast bar**: "Turn this unit's cast bar on. While it is off, no bar is drawn and the other Cast bar settings do nothing. Default: on." Untick it: the bar goes and the other rows gray, as before; tick it again. The same on Focus. | pass (the owner's word, 2027-01-01) |
| SREV-13 | Units → Target → Text label → Placement → Position: the anchor rows read **Attached display anchor point** and **Label anchor point**, each on one line. Hover **Attach to**: "Which display the label is attached to, the icon grid or the cast bar." Hover the two anchor rows: "The point of the display chosen in Attach to that the label is pinned to." and "The point of the label pinned to that display." Each keeps its default and "Needs Show label" at the end. The label sits where it did before the update. | pass (the owner's word, 2027-01-01) |

## Settings review (2026-12-31)

The change the owner ruled in on 2026-12-31 (`docs/settings/2026-12-31-2/04_PLAN.md`). Tooltips only: no
label, saved value or graying changes. Run it on both clients.

| ID | Check | Result |
|---|---|---|
| SREV-14 | Units → Target → Icons → Ready glow, both triggers at *Never* and both styles at *Pixel border*: the rows under Pixel border and Offset are gray. Hover **Primary lines**: "Number of lines running around the icon. Pixel style only. Default: 8. Needs Primary glow trigger." Hover **Secondary lines**: it ends "Needs Secondary glow trigger." Hover each glow style and each glow color with its **Use class color** and **Use the skin's color**: each ends by naming its own row's trigger, and the style no longer says "Not read while". Set Primary glow trigger to *Always*: the primary rows come live and the secondary ones stay gray, as before. The same on Focus (unlinked). Fail: a row that names the other slot's trigger, or none. | pass (the owner's word, 2027-01-01) |

## Release load check

- **REL-LOAD-1. The release build loads clean on each client (releasing-§2.B7).** With Lua errors on
  (`/console scriptErrors 1`, or BugSack), log in to the world on Retail, then `/reload`; repeat on WoW
  Forever. No Lua error and no taint warning at login or after the reload, on either client. **Fail:**
  any Lua error naming this addon or LibKa0s, at login or after the reload.
  Result: Retail: owner reported pass (2027-01-01); Forever: owner reported pass (2027-01-01)
