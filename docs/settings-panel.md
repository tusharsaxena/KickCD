# Settings panel — schema-driven canvas layout

## The pages

Four pages sit under **Ka0s KickCD** in the game's own settings. This is the page-granularity view; the tab strip below is the same thing one level finer.

| Page | Covers |
|---|---|
| **General** | The master on/off switch, when the UI shows, the drag lock, and overall size and transparency. The "Reset position" and "Reset all settings" buttons live here too, plus a "Debug console" checkbox that shows or hides the on-screen debug window for this session. A second tab, **Advanced**, sets the layer the HUD draws in (**Frame strata**, under *Displays*) and how fast `/kcd sim` plays (under *Simulator*). **Window** sets the fade. The last tab, **Skin**, picks the skin the addon wears: where the look comes from (Ka0s skins or EllesmereUI), the nine skins, a font and a bar texture over the skin's own, the Scope (keep the settings panel in the game's look, keep every font) and a copy to every Ka0s addon. |
| **Units** (page key `grid`; labeled *Grid* before item 020) | A band across the top: the **Unit** picker (Target / Focus), **Enable this unit**, and while Focus is picked **Link to Target** and **Copy from Target**. Under it, three entries on a nav rail: **Icons** (icon size and grid layout, ready and cooldown looks, borders, cooldown text and charges, tooltips, the ready glow and each glow style's own knobs), **Cast bar** (turn it on, place and size it, its spell icon, its direction, its two texts and their font, and separate colors for casts you can and can't interrupt) and **Text label** (a custom identity label on a unit's icon grid or cast bar: its text, where it attaches, its offset, alignment, rotation and font). |
| **Spells** | Choose which spells (and your own items: trinkets, potions, healthstones) to track for each class and spec, and drag a row by its handle to change its priority order. Only spells you can actually cast right now, and items you carry or wear, show up. |
| **Profiles** | Save separate settings per character, class, realm, or faction. |

On the Units page, the Unit picker in the band above the rail and the tabs scopes every entry. The focus set starts **linked** to target, copying its icon and cast-bar styling; **Link to Target**, beside the picker while Focus is picked, is where that link is broken. Position and label text stay per-unit either way, and a linked Focus still edits its label text (Text label > General).

## The tab strip

**Every page draws a strip** (`options-ui-§13`). It is not a size threshold and not a choice: a Ka0s page has a strip, so a player who has learned one page has learned all of them. For the four schema-driven pages the strip is partitioned from the rows themselves — one tab per distinct `group`, **in declaration order**, with no second list naming the tabs. So the schema array's order *is* the strip's order, and a group's rows must stay **contiguous**: a row filed under a group the array has already left prints that tab a second time further down.

A page with exactly **one** section draws a **one-tab** strip. That is the library's behavior as of `OptionsWidgets` minor 13 — the `#groups < 2` fallback to `RenderSchema` is gone — and it is why the Spells page, which has no schema rows at all, draws its single tab by hand.

**Every row carries a `group`.** A page whose rows declare none cannot draw a strip; the library reports the page by key through the descriptor's `print` and renders it untabbed, and the missing `group` is the defect (anti-pattern #69). Pinned by a loop over `allRows()` in `tests/test_schema.lua`.

| Page | Tabs, in strip order (rows per tab) | Rows |
|---|---|---|
| **General** | Master controls (8) \| Advanced (2, under two headings: *Displays* holds `general.strata`, *Frame strata*, SC-6 of the 2026-12-24 settings coverage run, through that day's rework; *Simulator* holds `sim.stepDelay`, the simulator's step delay, R3-SIM-KC, its own one-row tab until the 2026-12-25 settings review folded it in, PF-2, options-ui-§13 and §21; last among the addon's own tabs and directly before Window, options-ui-§30) \| Window (4: the library's `O.FadeRows{ base = "general", toolScale = TOOL_SCALE }`, LibKa0s#98, #167 and #179: *Fade windows and displays*, *Fade-in duration (s)*, *Fade-out duration (s)* at `general.fade` / `fadeIn` / `fadeOut`, the sliders disabled while the fade is off; *Tool window scale* at `general.toolScale`, 0.5 to 2, step 0.05, default 1, the size of the debug console, copy, simulator, performance and skin picker windows, separate from Master scale, its tooltip composed from the windows `settings/General.lua`'s `TOOL_SCALE` names: "Scales this addon's debug console, copy, simulator, performance and skin picker windows. Separate from Master scale."; section `window`) \| Skin (8: the group is the library tab's key, `Appearance`, and every row is `skipRender`, drawn by `O.AppearanceTab`). Skin is last (`skinning-§3`) because the strata, `sim.stepDelay` and fade rows are declared ahead of the skin rows: the host tab takes its group's slot, and the strip follows each group's first row (settings rework 2026-12-09, D1). The `Units` group's 3 rows (two enables and the Focus `link` row) are `skipRender` and drawn by the Units page's band, so they make no tab here (`untabbedSkipRender`) | 24 |
| **Units > Icons** | Visibility (1: *Unit visibility*, SC-8, first since the 2026-12-24 rework) \| Size and layout (12) \| Appearance (14) \| Annotations (27) \| Ready glow (36) | 90 per unit |
| **Units > Cast bar** | General (5) \| Size and position (14) \| Text (19) \| Interruptible (18) \| Non-interruptible (18) | 74 per unit |
| **Units > Text label** | General (2) \| Placement (8) \| Font (9) | 19 per unit |
| **Spells** | Spell list (1 tab, hand-drawn — the page has no schema rows) | — |
| **Profiles** | **no strip** — AceDBOptions draws the whole page, so it never reaches the flow engine | — |

Counts are **per unit** on the Units page's three entries, because that is what a reader sees: the page renders only the unit its band names. The General-stamped band rows keep their `panel = "general"` stamp (item 020's KIC-L01), so General's Defaults, *Reset all settings* and `/kcd list` reach them exactly as before; both pages' Defaults tooltips say so.

**Two pages are exempt, and both are exempt for the same reason** — the host does not render them through the flow engine. They are the **Profiles** sub-page (`options-ui-§3`, AceConfigDialog draws it whole) and the **landing page** (`options-ui-§5`, whose body is this addon's own `buildMain`, drawn through the library's `BuildLandingPage`: the logo, the tagline, a *Slash Commands* heading and one Label per `COMMANDS` row). The landing page declares no `group` and names no sections, so there is nothing for a strip to be a strip of; its untabbed `Heading` form is its mandated rendering, not a deviation.

The table is pinned by `tests/test_schema.lua`, which asserts the strip order, the per-tab counts, that no group's rows resume after the page has left it, that every row anywhere carries a `group`, and that Target and Focus partition identically.

### Cast bar: what moved, and why

The **General** tab held nine rows and most of them were other subjects wearing its name. The two size sliders (`width`, `height`) moved onto the tab that already held the bar's placement — renamed **Size and position**, because that is what it now answers. Item 020 then finished the job: **Auto-size to icon grid** sits alone at the head of Size and position > Size, directly above the two sliders it overrides (KIC-L16); the two-row **Icon** tab folded in as a third subsection, **Spell icon** (KIC-L17); and **Font**, **Spell name** and **Cast time** merged into one **Text** tab with subsections Spell name, Cast time and **Font (both texts)** (KIC-L18). The font block's color row keeps its label, *Cast time color*, because it colors only the cast time, and it now sits directly under the Cast time block.

Renaming a group **detaches any `afterGroup` hook on it**, because the group name *is* the hook key and nothing errors when it stops matching. This entry renders through `Helpers.RenderUnitPanel` (under the Units page's rail) with no `afterGroup` at all, so there was nothing to re-key — but the rule is why the rename is called out here rather than left to the diff.

### Dependent rows say what they need (`options-ui-§21`)

Every Cast bar row does nothing while **Enable cast bar** is off, and every Text label row does nothing while **Show label** is off, so each one ends its tooltip with the dependent tail: *Needs Enable cast bar.* on the parent's own General tab, *Needs Enable cast bar (Cast bar > General).* on every other tab, and the same pair for *Show label* (*Text label > General*). Hand-built rows get it from `addDep` in `settings/Castbar.lua` and `settings/Label.lua`, the composed blocks pass `needs` and the composer appends it, and their skin companions go through `dep` (LibKa0s#135, KickCD RV130-1). Since the 2026-12-25 settings review (PF-20, PF-29; options-ui-§32, "It never sits live while its parent is off") each one is also **grayed** while its parent is off: hand-built rows through `H.DisableWhile`, composed blocks through `H.GrayWhile` (`settings/Panel.lua`), which ORs the parent in front of whatever `disabledIf` the library already set (a picker under its *Use the skin's ...* companion keeps that rule) and leaves both halves of every class-color pair live (`options-ui-§17`). The Text label rows read the parent link-resolved (`NS.Units.LabelShow`), so a linked Focus's *Label text* follows Target's *Show label*. The same review grayed the nearer parents too: the countdown's font block under **Show cooldown text** (PF-14), the charges offsets and the *Charges font* block under **Show charges** (PF-15), **Show tooltip on hover** while the frames are unlocked (*Needs Lock frame (the General page > Master controls).*, PF-16), *Cast bar width (px)* while **Auto-size to icon grid** sizes a horizontal bar and *Cast bar height (px)* a vertical one (PF-21), *Icon size (px)* while **Icon position** is *Off* (PF-23), and each text's *Anchor point*, offsets and length under **Show spell name** or **Show cast time**, whose *Needs* comes before the bar's own (PF-24). The words are localized (`Needs %s.`, `Needs %s (%s).` and the locations in `locales/enUS.lua`).

### Subsection headings

**A tab that mixes kinds of control breaks them up with subsection headings** (`options-ui-§7`), declared by the row's `subgroup` field and drawn through `H.Section` whenever it changes within a group. Unlike the section heading — which the tab label already carries and which is therefore suppressed — a subsection heading is **not** suppressed. A `subgroup` names the KIND of control and never repeats its tab's own name.

| Tab | Subsections |
|---|---|
| Icons > Size and layout | Size · Secondary block · Position |
| Icons > Appearance | States · Border |
| Icons > Annotations | Cooldown text · Charges · Charges font · Tooltip |
| Icons > Ready glow | Effect · Button (rotating rays) · Proc (flipbook) · Pixel border · Auto cast sparkles · Offset |
| Cast bar > Size and position | Size · Position · Spell icon |
| Cast bar > Text | Spell name · Cast time · Font (both texts) |
| Cast bar > Interruptible / Non-interruptible | Fill · Spell name · Background · Border |
| Text label > Placement | Position · Alignment |

`tests/test_schema.lua`'s `SUBSECTIONS` table pins each of these headings in order.

There are no hand-rolled headings anywhere — a colored full-width `Label` standing in for a `Heading` is anti-pattern #71, and `tests/test_schema.lua` scans `settings/` for the gold it would be written in.

**Every other tab is one subject, and that is a recorded decision rather than an omission.** `tests/test_schema.lua` classifies **every** tab on every page into one of two tables — `TAB_MIXED`, whose rows must *all* carry a `subgroup`, and `TAB_SINGLE_SUBJECT`, whose rows must carry *none* — reading the tab list off the live schema, so a tab added later belongs to neither and fails until somebody decides which it is. The earlier gate was a literal list of the four mixed tabs, which asserted nothing about a tab not on it; a new bare mixed tab passed in silence. Each single-subject entry carries its reason. Item 020 retired the closest call this list used to name, Icons > Visual states, by merging it with Border into **Appearance** (two subjects, two headings: States and Border).

**Sections a choice does not use are hidden (`options-ui-§22`, LibKa0s#67).** A style's knob group, *Offset* included, carries `shownWhen`'s `any` form over both Style dropdowns, so it is drawn while either picks a style it applies to; the Cast bar's four anchor rows carry the single form over *Anchor mode* and go while the bar is Free. `disabledIf` stays for the column of a shown group its own slot does not pick, and under a trigger of Never, where the picked group stays shown and dimmed. The rows stay in the schema, so `/kcd list`, `get`, `set` and the resets still reach them. Pinned by `tests/test_switched_sections.lua`.

**Icons → Ready glow was single-subject until it grew each style's knobs** (trigger, style and color only, every row's label saying *glow*). Its rows now answer two kinds of question — *what fires the glow and in what color* (**Effect**), and *how this style draws* (one heading per style, named as the Style dropdown names it, plus **Offset** for the two offsets the pixel, proc and auto cast styles share) — so it is in `TAB_MIXED`. The primary | secondary interleave holds under every heading: each knob reads across one line, the primary's on the left. A knob row is dimmed (`disabledIf`, a predicate over its own slot's trigger and style) under any style it does not apply to and while its slot's trigger is *Never*; the style dropdown is dimmed under *Never* too. The two glow swatches are never dimmed (`options-ui-§17`). The knob set, its ranges and its defaults are `core/Constants.lua`'s `Const.GLOW_KNOBS`, shared with Ka0s Drop Watcher's upgrade glow.

## Master controls — the canonical tab (`options-ui-§15`)

The **General** page's first tab is named exactly `Master controls`, and **KickCD is the collection's reference implementation of it**: eight sibling addons copy the shape below, so changing it here changes it everywhere.

It is **composed, not written out**. `H.MasterControls` (`libs/LibKa0s/OptionsCompose.lua`) emits the canonical set from one declaration and returns **two** values — the rows, and the `afterGroup` that draws the tab's closing button pair:

| | |
|---|---|
| Enable KickCD | General visibility |
| Master scale | Master alpha |
| Lock frame | Sim mode |
| Debug console | Minimap button |
| Reset position | Reset all settings |

The two resets are a **button pair**, not rows: they are acts rather than settings, so they belong in neither the CLI nor the reset sweep. The pair is wired as `H.RenderTabbedSchema(ctx, "general", { [H.MASTER_GROUP] = masterTail }, …)` — and because **the group name is the hook key**, renaming the group detaches the hook and nothing says so. The *Reset all settings* tooltip is the composer's too, chosen by the descriptor: with `resetProfile` and `profilesPage = true` it reads *"Reset the current profile to its defaults — the same thing Profiles → Reset Profile does. Your other profiles are not affected."*

Two things about this tab are this addon's rather than the composer's:

* **`visibility` keeps its own four values.** KickCD's visibility is cast-state driven — *when target is casting an interruptible spell* is the mode the whole addon exists for — and the canonical `Always / Only in combat / Only out of combat / Never` cannot express it. Only the option list and its prose differ; the stored keys are untouched, so nothing migrates. Recorded as a ratified deviation in [ARCHITECTURE.md](ARCHITECTURE.md#documented-deviations).
* **`state.debugConsole` resolves outside the profile.** It is the composer's session-only row, and its path names a live object rather than a saved key, so `settings/General.lua` wires a `get`/`set` pair onto the row that answers it off `NS.DebugLog`, and the schema seam (`Store.Get` / `Store.Set`) calls that pair instead of touching the profile. `debug-logging-§5` still holds — nothing about the console ever reaches SavedVariables — and `/kcd get|set|list state.debugConsole` now works, which the bespoke `SessionToggle` it replaced never allowed.
* **No `Test mode` row.** `options-ui-§15` (v2.49.0) exempts an addon whose unlocked view already shows its placeholder preview, and KickCD's does: unlocked, the grids ignore the visibility mode and the cast bar shows its placeholder. *Lock frame* is the switch, so the spec passes no `testModePath` and there is no `/kcd test` verb. It is also why the minimap button's hover tooltip (`launcher-§1`, drawn by `LibKa0s-Launcher-1.0`) reports `Enabled` and `Locked` and has no `Test mode` line, why its right-click options menu (`launcher-§2`, standard v2.67.0) has no *Test mode* entry, only *Enabled* (`NS.SetMasterEnabled`, the handler `/kcd enable` / `disable` run), *Locked* (`NS.ToggleLock`, the handler `/kcd toggle` runs) and *Sim mode* (Launcher minor 7), and why **Sim mode** sits beside Lock frame rather than beside a Test mode row (below).
* **`Sim mode` is the simulator's switch** (compose minor 19, R6-SIM, the owner's "a sim checkbox in settings, next to test"). The spec passes `isSimMode = NS.IsSimMode` and `toggleSim = NS.ToggleSim`, the ONE pair `core/SimSetup.lua` defines and the launcher's *Sim mode* entry takes too, so the box, the menu entry and `/kcd sim` are one act. The box is ticked while the sim step panel is shown **or** a sim runs, and unticked when neither is (R7-SIM, the owner's round 7 rule). Ticking runs the bare `/kcd sim` verb (its status, its usage and the sim step panel, from which a scenario plays), so the box stays ticked with the panel open and idle. Unticking runs `/kcd sim stop` if a sim runs and hides the panel. A tick in combat opens the panel as `/kcd sim` does there, and a scenario started from it is still refused. The row is session-only at the library's default path `state.sim`, with the pair as its own get / set, so nothing reaches SavedVariables and a reload ends the sim as it always did. *Reset all settings* and the page's *Defaults* write its default, false, which stops a running sim and never starts one. `modules/Sim.lua` calls `Helpers.RefreshScalars` from a `Sim:AddListener` and from the panel descriptor's `onShown` (Sim minor 7, LibKa0s v1.129.0: the library reports every change of the window's shown flag, its close mark and Escape included), so an open page follows a sim that starts or ends, and a panel that opens or closes, anywhere else. The launcher's menu asks `NS.IsSimMode` on every open and needs no refresh. With no Test mode row, the composer places it beside Lock frame, and Debug console then opens the next line with Minimap button beside it.
* **`Minimap button` inverts, and stores in the GLOBAL tree.** The row is the composer's (`minimapPath`, compose minor 7) and its path is `global.minimap.shown`, taken verbatim — it addresses **LibDBIcon-1.0's own table**, `db.global.minimap`, which is outside the block's profile prefix. The path reads in the row's own sense (`launcher-§3`, standard v2.65.0) while the stored boolean is LibDBIcon's `hide`, which says *hidden* — no `shown` key is ever written — so the row's own get/set, wired onto it in `settings/General.lua`, **invert** it — and the schema seam calls that pair, so the row still goes through the addon's single write seam (`options-ui-§1`). The `set` also calls `NS.Launcher:SetShown`, so the button follows the checkbox immediately rather than at the next reload.

  There is **one** boolean, and LibDBIcon writes it too (its own `Hide` / `Show`, which a broker display's hide toggle calls); a second `minimap.show` beside it would be a copy free to disagree (anti-pattern #81). The **global** scope is `launcher-§3`'s decision rather than an accident: a minimap button belongs to the installation, so a profile switch must not move a player's buttons. The row is **stored**, never `sessionOnly`, which is what keeps `vetoedFromResetAll` off it.

  **No reset may touch it, and `launcher-§3` (v2.54.0) states that as a property of the setting** rather than deriving it from the store: whether the button is shown is a per-installation display preference, like the position LibDBIcon keeps in the same table. *Reset all settings* never reached it here — it is a profile reset and the table is global, and the walk narrows to `sessionOnly` rows besides — but **the General page's *Defaults* button did**, because `RestoreDefaults` walks every row on the page and reads no veto. The schema seam's `resetExempt` (`settings/SchemaSetup.lua`) now refuses the row inside `Store.ApplyDefault` **while a bulk bracket is open**, and both resets write through `applyDefault` inside the bracket the Options descriptor hands them, so the one row is exempt from both from one place while `/kcd reset global.minimap.shown` — one row named out loud, outside any bracket — still resets it. The object behind it is `core/LauncherSetup.lua`; see [ARCHITECTURE.md](ARCHITECTURE.md).

## The Skin tab (`skinning-§3`)

General's last tab (the page has no Keybindings tab; the Advanced and Window tabs precede it) is the library's own entry, `H.AppearanceTab({ owner, get, set })` (`settings/General.lua`), passed in `RenderTabbedSchema`'s `opts.tabs`. Its key is `Appearance` and its label **Skin**; the eight `skin.*` rows ([schema.md](schema.md#skin--the-skin-this-addon-wears)) take that key as their `group`, so the host tab takes the group's place in the strip instead of adding a second one. The library draws the whole tab from `LibKa0s-Skin-1.0` for the owner `core/SkinSetup.lua` registered: a **Skin source** heading (*Ka0s skins*, *EllesmereUI* with the reason when it cannot skin this addon), a **Look** heading over the nine skins with their swatches, **Font and texture** (*Skin's default* first; each row is the library's media preview picker, `Ka0sMedia_Font` and `Ka0sMedia_Statusbar`, LibKa0s v1.83.0, or the stock `Dropdown` without it), the **Font outline**, the Scope (**Ignore settings panel**, on by default, and **Ignore fonts**), **Copy to every Ka0s addon…** and the note. `get` and `set` are the seam's read and write (`NS.SkinChoice`, `NS.WriteSkinChoice`), so a pick lands through `Store.Set` like every other setting; the tab moves the applied skin first and each row's `onChange` then finds its half already applied.

With **Ignore settings panel** off, the panel's own chrome and every AceGUI widget the addon acquires follow the skin: the library paints what it builds, the Units band with it (`O.PageBanner` draws the picker and the acts), the Spells page acquires through `Spells.Acquire` (`AceGUI:Create`, then `NS.SkinPaintAce`), and the Profiles page paints the tree AceConfigDialog drew (`NS.SkinPaintAceTree`). A released widget goes back to AceGUI's shared pool stock, so another addon never inherits KickCD's skin.

## The composed control groups (`options-ui-§16`)

Font, border and bar blocks are **emitted by the library**, never typed out — a hand-written copy is anti-pattern #73. Each composer returns an array of ordinary schema rows, so `rowsForPage`, `applyDefault`, `RestoreDefaults`, the CLI and the reset sweep all keep working with nothing added to them. `Helpers.AddComposed(rows, stamp)` (`settings/Panel.lua`) stamps this addon's own `panel` / `section` / `unit` onto what comes back and appends it in declaration order.

| Composer | Emits | Used by |
|---|---|---|
| `H.FontGroup` | Font · Font size · Font color · Use class color · Font flags · Font shadow · *(Use the skin's font)* | Icons > Annotations > Cooldown text and Charges font, Cast bar > Text > Font (both texts), Text label > Font |
| `H.BorderGroup` | *(Show border)* · Border style · Border thickness (px) · Border color · Use class color · *(Use the skin's border)* | Icons > Appearance > Border, Cast bar > Interruptible / Non-interruptible |
| `H.BarGroup` | Bar texture · Bar opacity · Bar color · Use class color · *(Use the skin's texture)* | Cast bar > Interruptible / Non-interruptible (the Non-interruptible *Bar color* tooltip overridden to name `/kcd sim start miss`, TS-2) |
| `H.ColorPair` | a swatch and its companion, and nothing else | the cooldown tint, the two glow colors, both background swatches, both spell-name swatches |
| `H.MasterControls` | the **seven** canonical rows above, plus the button-pair hook that draws the two resets | General > Master controls |

**`keys` and `defaults` are what keep the stored shape this addon's.** Every composer call passes the leaf names this addon already shipped — `borderStyle` → `borderTexture`, `fontSize` → `size` on the label, `fontColor` → `textColor` on the cast bar — so the composer changes what is *declared* and how it is *laid out*, never what is *stored*.

Rows a composer does not emit but this addon legitimately has go in `spec.extra` and are appended **after** the mandated block, never interleaved.

**The "Use the skin's ..." companion (`fromSkin`, skinning-§6).** Every HUD media pick asks its composer for one (OptionsCompose minors 12 and 13; the 2026-10-29 skinning rollout's KC-03): the icon border (`fromSkin = "icon"`, the icon family, so it also grays and governs the thickness slider), the countdown font, the cast bar's font (both texts) and each state's bar texture and border (`fromSkin = "icon"` too, so it governs that state's thickness slider, KC-A1), and the label font — eight per unit. Each defaults **true**, in the row and in `defaults/Profile.lua`. While it is set the composer grays the picker beside it and shows the skin's value, and the HUD draws the skin's token through `NS.SkinResolve`; the stored pick is never overwritten, so unticking it draws exactly what the player had. The colors and the shadows have a bool row of their own, `Use the skin's color` or `Use the skin's shadow`, in the block's `spec.extra` (`NS.Settings.SkinCompanionRow`, FS-KC-FLIP): fifteen per unit, default **true**, their tooltips naming the swatch or row they govern. A swatch stays live under its box and keeps its value (`options-ui-§17`), and the cooldown tint and the cast bar's fills carry a meaning and have no box. From LibKa0s v1.108.0 (OptionsCompose minor 20, R-2) a composer emits these companions unasked; KickCD's already sit in `spec.extra`, so none is emitted twice, and the two bar groups and the cooldown tint's `H.ColorPair` pass `colorFromSkin = false` for their meaning (MC, D5). Font shadow is disabled while its `Use the skin's shadow` is on, and reads the skin's shadow meanwhile. Sizes carry no companion. Copy from Target carries the companions with the pickers. The one-time reset that ticked them on adoption is [schema.md](schema.md#migration-the-one-time-hud-style-reset-v5--v6)'s.

**A group over a background is not a bar group.** The cast bar's `bgColor` is a `SetColorTexture` with no fill, so it takes the swatch and its companion and nothing else — inventing a texture picker for a surface with no texture is a control wired to nothing.

### What the composers added that this addon did not have

| Setting | Honored at |
|---|---|
| `units.<unit>.icons.cooldownTextColor` + companion | `modules/IconGrid_Render.lua` → `Icon:ApplyTextConfig` |
| `units.<unit>.icons.cooldownTextShadow` | same |
| `units.<unit>.castbar.textColor` + companion (the **cast time** text) | `modules/Castbar_Skin.lua` → `ReskinColors` |
| `units.<unit>.castbar.fontShadow` | `modules/Castbar_Skin.lua` → `applyLabelFonts`, through `S.HudFont` (and in the structure signature with `S.HudShadow`'s answers, `Castbar.ShadowKey`, or a toggle would never take effect) |
| `units.<unit>.castbar.<state>.barAlpha` | `modules/Castbar.lua` → `ApplyState`, folded into the per-state alpha curve |
| `units.<unit>.label.style.shadow` | `modules/UnitLabel.lua` → `applyLabelFont` |
| **fifteen** `useClassColor*` companions per unit | see below |

The cast bar's new color governs the **cast time** text, and is labeled *Cast time color* for that reason. The spell name keeps its two per-state `nameTextColor` swatches: the choice between them is a curve evaluation on a possibly-secret flag, so a third writer over the same `FontString` would simply lose to them. Those swatches sit under each state tab's **Spell name** subsection, which follows **Fill** and comes before Background and Border (the house block order, `options-ui-§16`; settings rework 2026-12-09, D4), and *Show spell name* on Text > Spell name says in its tooltip that the color is set there (D3).

## The class-color companion (`options-ui-§17`)

**Every color picker carries a `Use class color` checkbox immediately to its right**, and the composers set `startsLine` on the swatch so an odd number of widgets above the pair can never split it across two lines. Thirty swatches, fifteen per unit, every one of them paired.

Resolution goes through **one** resolver — `NS.ResolveColor` (`core/CoreSetup.lua`, handed over from `LibKa0s-Core-1.0`) — which owns the three rules a host would otherwise re-decide per surface: the stored **alpha** always applies, an **unresolvable class falls through to the stored swatch** (never to white, never to a substitute hue), and the swatch is therefore **never disabled**. A row that also has a `Use the skin's color` companion goes through `NS.SkinHudColor` (LibKa0s `FollowColor`): an unresolved class falls to the skin's color while that box is ticked, and to the swatch only when it is not; a preview (unlocked, Sim mode) resolves the player when the unit is absent (FB-KC-01). `disabledIf` on a color row is forbidden (anti-pattern #74) and the rule is said in the swatch's tooltip instead.

**Which class — and the path does not decide it:**

| Surface | Source | Why |
|---|---|---|
| Icons: cooldown tint, icon border, cooldown-text color, both glow colors | **player** | the grid counts down the PLAYER'S OWN interrupts — `modules/Cooldowns.lua`'s `ResolveClassSpec` and `modules/IconGrid.lua`'s `getActiveSpecKey` both key the watched list on `UnitClass("player")`. That these settings live under `units.<unit>.` says nothing about whose class they mean. |
| Cast bar: both bar colors, both backgrounds, both spell names, both borders, the cast-time color | **unit** | the bar describes the tracked unit |
| Text label: the label color | **unit** | the label names the unit it is drawn beside |

The intent is **declared on the row** (`classColorSource`, plus `classColorUnit` for the unit-scoped half), because the path cannot be trusted — and that declaration is what an audit reads. Pinned by `tests/test_schema.lua`.

**A linked Focus resolves on the RENDERING unit.** `units.focus.link` makes Focus draw with *Target's* appearance tables, but the bar and label on screen are the focus's, so every drawing site passes its own `inst.unit` and never the unit whose table the value came out of. Pinned in `tests/test_castbar_skin.lua` and `tests/test_unitlabel_apply.lua`.

Against an NPC boss — which is most of what this addon watches — the class is unresolvable and the stored swatch renders. That is intended, and the tooltip says so.


All four pages (General, Units, Spells, Profiles) are registered as **canvas-layout subcategories** so they share one custom header design:

* `GameFontNormalHuge` title on the left
* `Defaults` button on the right (AceGUI `Button`, which wraps `UIPanelButtonTemplate`) — present on General / Units / Spells, omitted on Profiles. It is **created lazily**, on the panel's first `OnShow`, by `Helpers.EnsureDefaultsButton(panel)`: AceGUI is a shared library and UI skins restyle its widgets by hooking `RegisterAsWidget`, so a widget built during load (when the category is registered) keeps Blizzard's stock red `UI-Panel-Button-Up` art whenever this addon happens to load before the skinner. Builders therefore park the handler as `ctx.panel.defaultsOnClick = fn` (a plain function — `EnsureDefaultsButton` wires it with `:SetCallback("OnClick", …)`, NOT `:SetScript`, since the AceGUI widget object isn't a Blizzard Frame) and the **library** calls `EnsureDefaultsButton` as the first statement of the `OnShow` that `SetRenderer` installs — no page calls it itself any more, Spells having been the last to (`CX03`). As of Options minor 5 that parked handler feeds a **second** control as well: `CreatePanel` stamps `OnCommit` / `OnRefresh` / `OnDefault` on the canvas frame, which is what the Settings window's own **footer** Defaults control calls. `OnDefault` is a *forwarder* — it reads `panel.defaultsOnClick` at click time, not at `CreatePanel` time, which is the only ordering that works when every builder parks its handler after `CreatePanel` has returned — so every page that parks a handler (General, Units, Spells) has a working footer control with no host edit, and Profiles (which parks nothing) gets a callable, inert one. Pinned by three cases in `tests/test_options_panel.lua`; nothing else here would notice losing it, since the header button keeps working and looks equivalent to the user.
* `Options_HorizontalDivider` atlas underneath, full panel width.

The header is built by `Helpers.CreatePanel(name, title, opts)` in `settings/Panel.lua`. It returns a `ctx` table (`{ panel, body, chrome, chromeHeight, scroll, refreshers, lastGroup, lastSubgroup, pageKey }`) that the per-tab builder threads through the rest of the layout helpers. `ctx.scroll` is the AceGUI `ScrollFrame` (created lazily on first widget add) that hosts schema widgets; Profiles parents its own AceGUI container to `ctx.body` directly and never triggers the lazy scroll; **Spells no longer does** — it renders into `ctx.scroll` like every other page, because its own hand-anchored ScrollFrame hardcoded a top inset that cannot be right both with and without a chrome band.

The opts key is **`pageKey`**, not `panelKey`. Every page here handed `CreatePanel` a `panelKey` it silently dropped — the library reads `opts.pageKey` — which left `ctx.pageKey` nil, `O.__panelFor` unable to find any page, and the library's render-failure line naming `"?"` instead of the page that raised. Inert until something asked, which is why it survived; corrected in the settings-revamp-v2 pass.

Every panel ctx is stashed in `NS.Settings._panels` so `Helpers.RefreshAllPanels` can re-sync widgets after a slash-cmd write.

## The Units page

**Icons, Cast bar and Text label are one page, Units** (KickCD#33, `options-ui-§13` and
`options-ui-§14`; the page was labeled *Grid* until item 020's KIC-L06 and its key is still `grid`, so
the panel stamps and `Helpers.__panelFor("grid")` are unchanged). It has three pinned
pieces, drawn in the library's order on every full render: `PageBanner`, `NavRail`, `TabStrip`.

- **The band** is one `O.PageBanner` with `acts` (KIC-L01, LibKa0s#59), drawn by `Helpers.RenderUnitPanel`:
  one row of equal cells, `[Unit] [Enable this unit] [Link to Target]* [Copy from Target]*` (* while Focus is the
  unit in the band). The Unit picker is the page's only picker, shared by every entry through
  `Helpers.ViewedUnit` / `Helpers.SetViewedUnit`. The cells are equal, so the picker is half the band
  for Target and a quarter for Focus. The band is the same height and the picker starts at the same
  place for both units.
- **The rail** (LibKa0s `O.NavRail`, 120 wide) lists the **entries** Icons · Cast bar · Text label, in
  `GRID_ORDER` (`settings/Panel_Render.lua`). An entry **is** the old page key (`icons`, `castbar`,
  `label`), so every row keeps `panel`, `section`, `unit` and its `units.<unit>.<page>.*` path, and
  `/kcd`, the defaults and profiles never see the rail. Each page file registers its entry at load
  with `Helpers.RegisterGridSection`, which is host code on both arms.
- **The strip** is the entry's own, through `Helpers.RenderUnitPanel(ctx, entry, nil, chrome)`. The
  rail goes in through the `chrome` hook, after the band and before **either** strip path, so a
  linked Focus keeps the rail over its strip and link note.

`Helpers.RenderGridPage` draws the page. `ctx.activeSection` is the entry on screen, and
`ctx.sectionTabs[entry]` holds each entry's tab. Both are session state and never persisted. The tab
is stashed **before anything moves the entry**, because the library's own strip click never calls
back into the host. So Cast bar > Text, then Icons, then Cast bar again lands on Text. Picking the
other unit in the band keeps the entry and its tab. Pinned by `tests/test_grid.lua`.

**Defaults** reads the entry **at click time** (the library captures the handler once, at the first
show) and restores that entry's rows **for the unit in the band only**
(`Helpers.RestoreGridSection`). The other unit keeps its values. That is the owner's ruling, and a
[documented deviation](ARCHITECTURE.md#documented-deviations) from `options-ui-§13`, whose railed
Defaults would reset both units as the three pages' buttons did. It is one bulk act, so the console
logs one `[Set] reset <entry>: N rows` line. The library's `H.RestoreDefaults(page)` is unchanged and
still resets every unit when called directly. Its tooltip names that blast radius (KIC-L31) and ends
with the WS-33 disclosure: *"The band's Enable this unit and Link to Target are reset by the General
page's Defaults."*

**The band's rows keep their General stamp.** `units.<u>.enabled` and `units.focus.link` are General
rows (`settings/General.lua`), `skipRender`, with `panel = "general"`, `section = "units"`. The band
draws them as `Helpers.PageBanner` acts that read `Store.Get` and write `Helpers.SetAndRefresh`, so they write through the one seam. General's
Defaults, *Reset all settings* and `/kcd list` (grouped by panel) reach them exactly as before item
020, and General's Defaults tooltip says it resets them. Re-stamping them to the Units page was a
SHOULD that this run did not take (the item's binding note over LAYOUT_CROSS_ADDON's XC-14).

**Selecting an entry.** `Helpers.SelectSection(entry, tab)` is the one seam that moves the entry, and
the host's `Helpers.SelectTab` routes an entry key to it. A hidden page is marked owed a render and
draws the entry on its next show. Both refuse under combat.

## The Units page's entries (Icons / Cast bar / Text label)

These three render through `Helpers.RenderGridPage`, which hands each to `Helpers.RenderUnitPanel(ctx, panelKey, afterGroup, chrome)` (`settings/Panel_Render.lua`). That call does three things in this order, and the order matters. The rail goes in through `chrome`, between the first and the other two:

1. **The band** (`Helpers.PageBanner`, `options-ui-§14`). It is pinned in the page's **chrome band, above the tab strip** — not added to the scroll, and not a tab. It scopes the whole page: `ctx.unit` is stashed on the panel ctx so `Helpers.SchemaForPanel(panelKey, ctx.unit)` filters rows to the selected unit's `units.<unit>.icons.*` / `.castbar.*` / `.label.*` paths, and every tab on the page edits that unit. The picker and every act are the library's: it releases each widget after its replacement exists, because the picker's own callback may be what is re-rendering, and it refuses the picker and the acts in combat.

   **The selection is shared by all three entries, and it is session-only.** `Helpers.ViewedUnit` / `Helpers.SetViewedUnit` read and write one value on `NS.State` (`core/State.lua`), and `RenderUnitPanel` reads it rather than defaulting from the ctx. It was per-ctx, so picking Focus on Icons and walking to Cast bar arrived back on Target — the reader re-picked the unit on each page and nothing on screen said why it had moved. The picker names which half of the addon you are configuring, which is a property of the reader's session and not of the page they happen to have open. It is deliberately **not** a SavedVariable: where someone is looking is not something they configured, and persisting it would open a fresh login on whichever unit was selected weeks ago with nothing explaining why. Selecting a unit publishes a **structural** `Helpers.RefreshAllPanels`: the Units page re-renders on the new unit and keeps its entry and tab, and a hidden page is marked dirty so it repaints on its next `OnShow`.

   Putting it in the chrome band is load-bearing rather than cosmetic. A tab click clears the **scroll** and redraws the rows; the chrome band survives it. A picker added to the scroll therefore looks right on the render that drew it and vanishes the first time the reader clicks a tab — which no static reading of the builder shows. Pinned by `tests/test_schema.lua`.

   It is also the page's **only** picker, which is the other half of `options-ui-§14`: two controls over one piece of state is a synchronization problem the design invents and then owns forever. `PageBanner` releases the chrome band before it draws, so a unit switch cannot leave the previous unit's tabs stranded above the note.

2. **The linked-Focus branch** (`Helpers.RenderLinkedUnit`). When `ctx.unit` is a linked Focus, the page draws **the strip first, always**, then the tab's `alwaysPerUnit` rows and a plain-text note (KIC-L04): *"Linked to Target. Untick Link to Target above to give this unit its own look."* The note used to be a link to the General page's Units tab, where the tick lived; the tick is in this page's own band now, so there is nowhere to go.

   **Four rows are `alwaysPerUnit`**: Text label > General's *Label text* (`units.<u>.label.text`, KIC-L05), which is per-unit by design and still renders while linked, so a linked Focus can rename its label without unlinking; and, since the 2026-12-24 settings coverage run (SC-5), Icons > Size and layout's *X position (px)* and *Y position (px)* (`units.<u>.anchors.icons.x` / `.y`), because the anchors are per unit and never link-resolved, and Icons > Visibility's *Unit visibility* (`units.<u>.visibility`, SC-8), per unit for the same reason. The flag changes the UI only: `Units.CopyStyling` copies by path prefix and leaves `label.text` out, and only `Helpers.PartitionUnitRows` reads it.

   **A strip is inert unless its entry has an `alwaysPerUnit` row.** On Cast bar every tab of a linked page draws the same thing, the note, so a strip you can click redraws the identical page — a control that appears to do something and does not. `Helpers.RenderLinkedUnit` therefore runs `deadenStrip` over the buttons `TabStrip` returns: every one disabled, every one of their textures desaturated so it reads as deliberate rather than broken. Text label and Icons keep a **live** strip (Icons since SC-5), or their per-unit rows would be unreachable from the other tabs, and a unit switch must leave the entry's tab alone (`options-ui-§14`). The strip always **draws** (`options-ui-§13` — the page must not change shape when the picker flips). Done on the returned buttons rather than through a flag on the tab spec because the spec has none and this is one page in one addon; if a second page ever needs it, that is when it becomes `disabled` on the spec and moves into LibKa0s.

   It used to return **before** the strip, on the argument that a strip over a note is chrome for its own sake. That is a true sentence about one page and the wrong rule for a panel (`options-ui-§13`): flipping the Unit picker to a linked Focus made the whole page change shape under the reader, and the page with no strip is the one that reads as broken. The link is a **state of the page**, so it is content inside it.

   Editable-but-inert appearance widgets are still worse than none — a linked Focus renders with Target's tables, so any styled row here would write to a table nothing reads (`NS.Units.Icons("focus")` / `.Castbar("focus")` resolve to `units.target.*` while linked) — so the tab's CONTENT is still only its `alwaysPerUnit` rows plus the note. `RenderLinkedUnit` draws the strip by hand rather than through `RenderTabbedSchema`, which would render the very rows that must not be shown; the tab selection, the stale-pointer heal and the re-render on click are the same three things it does.

   **The library's `RenderTabbedSchema` opts were evaluated for this page and declined** (KC-20, [issue #23](https://github.com/tusharsaxena/KickCD/issues/23), closed as `state:will-not-do`). Its `disabledFor` draws `disabledNotice` **above** the rows and still draws every row disabled, where this page needs the note **in place of** them (beside the `alwaysPerUnit` rows); and the library leaves the strip operable, reachable from `chrome(ctx)` only through the private `ctx.__tabLayout` (LibKa0s `docs/api/Options/version-24.31.4.7.4-docs.md`). `tests/test_options_panel_degraded.lua` pins the page — full strip, the note, and only the `alwaysPerUnit` rows — so a later adoption must keep that case green unchanged.

3. **The strip and the rows**, via `Helpers.RenderTabbedSchema`.

The **Link to Target** checkbox (the `units.focus.link` schema row, declared `skipRender` so the flow engine does not draw it, and drawn by the band as a `PageBanner` act over that row) and the **Copy from Target** button (`NS.Units.CopyStyling("target", "focus")`, a one-time copy that also flips `link = false`) sit in the Units page's band beside the picker while Focus is the unit in it (item 020, KIC-L01 and KIC-L-new1: the XC-15 link vocabulary). They lived on the General page's Units tab before, which made unlinking Focus a trip to another page; before that they were drawn three times over, once in each unit page's hand-built header. Both end in `Ka0s_KickCD_ConfigChanged{section="units"}` (from the schema seam's announce, through the link row's section) and one `Helpers.RefreshAllPanels`, which is a **structural** refresh: it re-renders every page that declared a renderer and marks the hidden ones dirty so they repaint on their next `OnShow`. The refresh is the link row's `onChange`, and it fires **only when the link moves**. The seam hands `onChange` the new value and nothing else, so the row stores through its own `set`, which notes whether the stored link moved before it writes, and `onChange` reads that note — so a write that leaves the link where it was (a Defaults on an already-linked Focus, a repeated `/kcd set`) rebuilds nothing. When the General page's Defaults does flip it, that refresh re-renders the pages **inside** the library's `RestoreDefaults` row loop, and they come back whole (`tests/test_units.lua` pins both).

**The copy is one batch through the seam** (`architecture-§5`: a copy-from that touches rows is a helper write). `CopyStyling` reads every row under the source unit's `icons.`, `castbar.` and `label.style.`, plus `label.show`, and hands the lot, with `link = false` last, to **`Store.SetMany(entries, { act = "copy", scope = "target→focus" })`** — `LibKa0s-Schema-1.0`'s all-or-nothing batch. Every entry is checked first, and one refusal stores nothing. Then every row is stored, then every row's `onChange` runs in order, and the seam's `announceBatch` (`settings/SchemaSetup.lua`) sends each section the batch touched **once**, rather than once per row. `act` makes the batch one bulk bracket, so the console shows one `[Set] copy target→focus: N rows` instead of about 110 lines (the owner's call; `debug-logging-§10`). N is the rows whose read-back value the copy changed, not the rows it walked: a Focus row already equal to Target's is not counted, and the link counts when the copy flips it. There is no scalar sweep per row, and there is exactly one structural refresh. When the copy flips the link, that refresh is the link row's own `onChange`, which runs last. When Focus is already unlinked, the link does not move, so that `onChange` stays quiet and `CopyStyling` repaints by itself, once. **Stores come before reactions**, which is why `castbar.orientation`'s `onChange` resets `growDirection` only when the stored direction is off the new axis: by the time it runs, the copied `growDirection` is already stored, on the axis, and kept. `label.text` stays per-unit and is never copied. Every leaf under the copied subtrees is a schema row, so walking rows loses nothing a whole-table copy carried, and `tests/test_units.lua` pins that.

General has no unit picker — its only per-unit rows are the two `units.<unit>.enabled` toggles, tagged with `unit = "target"|"focus"` so `RestoreDefaults`/`RestoreAllDefaults` reset both units together. Since item 020 they are `skipRender` and drawn by the Units page's band, one at a time, for the unit in the band; General draws only its Master controls tab (`RenderTabbedSchema`'s `untabbedSkipRender` keeps the all-skipRender `Units` group off the strip). (`label.show` / `label.text` used to live here; they moved to the Text label entry, which does use the picker.)

### Bulk resets log one line

A bulk copy or reset is logged as **one** `[Set] <act> <scope>: N rows` line, never one `[Set]` per row (`debug-logging-§10`). LibKa0s v1.32.0 brackets its reset walks for this (Options minor 16 around `RestoreDefaults` and `RestoreAllDefaults`, Slash minor 8 around `CliResetAll`). Both descriptors hand the bracket to the schema seam's own pair, `Store.BulkBegin` / `Store.BulkEnd` (`LibKa0s-Schema-1.0`), and `Store.SetMany` with an `act` opens the same bracket for a batch:

- **While an act is open, the seam logs no per-write line and tallies each write whose read-back value moved.** A row already at its default is not counted. The library's own `count` argument is every row `applyDefault` returned, so the line does not carry it. Validation and each row's `onChange` still run per row.
- **Acts nest and log once.** One tally is kept across the levels, and only the outermost close logs, with every level's rows. A level that reset the whole profile silences the act.
- **The line is kept at N = 0.** A Defaults press on a page already at its defaults logs `[Set] reset castbar: 0 rows`.
- **An act that ends with an error still logs its one line, marked.** The line counts what was written before the raise and ends ` (stopped by an error)`, e.g. `[Set] reset general: 0 rows (stopped by an error)`. The bracket closes, and then the error is re-raised unchanged. This holds for the library's reset walks and for a `SetMany` whose `onChange` raised (every entry was stored before the reactions ran, so they all count).
- **A write still pending when an act opens is logged first.** A per-write `[Set]` line is debounced per path by the host's `debug` sink (`settings/SchemaSetup.lua`), and an act's line is not, so a write made just before a Defaults press used to print after the act's line, carrying a value the act had replaced. The Options descriptor's `bulkBegin` flushes the pending lines, in write order, before it opens the bracket, and any other line the sink is handed flushes them first too.
- **A library-less load logs none of these.** The schema seam's degradation stub is log-silent: its bracket is a depth for the sweep veto and nothing else, and it takes no reset count. The degraded DebugLog stub has nowhere to show those lines anyway; the writes themselves still land.

| Act | Lines logged |
|---|---|
| A page's **Defaults** (Cast bar, Icons, Text label, General walk 148, 180, 38 and 25 rows) | `[Set] reset <page>: N rows`, where `<page>` is the page key (`castbar`, `icons`, `label`, `general`) |
| **Reset all settings** and `/kcd resetall`, live or with LibKa0s absent | `[Set] reset profile '<name>' to defaults (N rows)` alone, from `Database:OnProfileChanged` ([profiles.md](profiles.md#reacting-to-a-profile-change)). N is the profile rows not at their default just before the reset, counted by `Store.ResetCounted`; a profile already at its defaults logs `(0 rows)`. The bracket sees `info.profileReset` (and the handler's `Store.ConsumeResetCount` marks it too) and adds nothing. With LibKa0s absent the degraded Options stub drives the stub seam's bracket itself, which counts nothing, so the handler's line carries no count |
| The Profiles page's **Reset Profile**, or `db:ResetProfile()` from `/run` | `[Set] reset profile '<name>' to defaults`, with no count, since nothing counted the rows before the reset |
| **Copy from Target** | `[Set] copy target→focus: N rows`, from `Store.SetMany` with `act = "copy"` |
| `Sl:CliResetAll`, which no KickCD route reaches today | `[Set] reset all: N rows` |

`/kcd reset <path>` writes one row and keeps its one `[Set] <path> = <value>` line. The Spells page's per-spec reset and `/kcd spells resetall` are registry acts, traced as `[Spells]` lines by the registry writer, and are unchanged.

## `NS.Settings.Schema` is the single source of truth

`settings/General.lua`, `settings/Icons.lua`, and `settings/Castbar.lua` declare every option as a row in a flat array. Each row:

```lua
{
    panel    = "general",                    -- which tab renders it
    section  = "general",                    -- Ka0s_KickCD_ConfigChanged section
    group    = L["Master controls"],         -- THE TAB. One tab per distinct
                                             --   group, in declaration order
    path     = "scale",                      -- dotted db.profile path (per-unit rows use
                                             --   "units.<unit>.icons.<field>" etc.)
    unit     = "target"|"focus",             -- optional; tags a row as belonging to one
                                             --   unit for RestoreDefaults grouping.
                                             --   SchemaForPanel(panelKey, ctx.unit) filters
                                             --   Icons/Castbar rows on this
    type     = "bool"|"number"|"string"|"color",
    label    = L["Master scale"],
    desc     = L["..."],                     -- the tooltip BODY. A schema row may key it
                                             --   `desc` OR `tooltip`; the library reads either.
                                             --   A BESPOKE spec (InlineButtonPair, PageBanner)
                                             --   must key it `tooltip` -- those makers
                                             --   read spec.tooltip and nothing else, so `desc`
                                             --   there draws the label with an empty body,
                                             --   silently and only in game.
    default  = 1.0,
    min, max, step, fmt,                     -- numbers
    values   = { { value=, label= }, ... },  -- strings (dropdown); array or fn
    onChange = function(v) ... end,          -- optional reaction, run by the seam AFTER the
                                             --   store and BEFORE the announce; it gets the
                                             --   new value only. Errors propagate.
    get, set = function() ... end, ...       -- optional: the row's own storage, for a row
                                             --   that does not live in db.profile
}
```

`type ∈ { bool, number, string, color }`. The same row drives:

| Surface | How |
|---|---|
| Panel widget | `Helpers.RenderField(ctx, def)` dispatches by type to `makeCheckbox` / `makeSlider` / `makeDropdown` / `makeColorPicker`; each registers a refresher closure on `ctx.refreshers` |
| `/kcd list` | Groups schema by `panel`, prints `path = formattedValue` |
| `/kcd get <path>` | `Store.FindRow(path)` + `Store.Get` + `formatValue` |
| `/kcd set <path> <value>` | Type-aware parse (clamp numbers, validate dropdown values, parse `r g b [a]` for colors) → `Helpers.SetAndRefresh` → `Store.Set` (store, `onChange`, `Ka0s_KickCD_ConfigChanged`) → `Helpers.RefreshScalars`. A refusal (`false, err, why`) is printed instead of an echo |
| `Defaults` button | `Helpers.RestoreDefaults(panelKey, ctx)` resets every panel row to `def.default` through `Store.ApplyDefault` inside one bracket, runs each `onChange`, fires per-section `Ka0s_KickCD_ConfigChanged`, re-runs the panel's refreshers |

**Adding an option = one schema row.** UI widget, slash CLI, and Defaults reset are wired automatically.

A row may declare `solo = true` to be rendered alone in the left half of its own line — a genuine pivot above the controls it governs, never spacing. Six rows use it: Cast bar > General > "Enable cast bar" (everything under it is inert without it), Cast bar > Size and position > "Auto-size to icon grid" (so the two sliders it overrides read across the line below it), Cast bar > Size and position > "Anchor mode" (it decides whether the two attach-point dropdowns below it are read at all), Text label > Placement > "Attach to" (it decides what the two anchor points beneath it even refer to), Icons > Annotations > "Show cooldown text" (the switch heading the cooldown text's own block) and Icons > Annotations > "Show charges" (so the badge's two offsets read across one line rather than the first of them pairing with the toggle that governs whether the badge exists).

Two further row fields arrived with `OptionsWidgets` 13 and are worth distinguishing from `solo`: `wide = true` renders a row alone at FULL width (`solo` is alone in the LEFT HALF), and `startsLine = true` flushes the pending line *before* the row, which is what makes a declared pair unsplittable. No row here declares `wide`; every composed color swatch declares `startsLine`.

A row may declare `skipRender = true` to stay a full schema row — `/kcd get|set|list`, Defaults reset, validation — while being left out of the automatic render pass, because the panel builder draws it by hand somewhere specific. **No row uses it today.** Its one user was General's `locked`, drawn by an `afterGroup` so it could share a line with the bespoke session-only "Debug console" toggle; both are ordinary composed rows on the Master controls tab now and the flow engine pairs them by itself.

A row may declare `valueGate = "<sibling.path>"` for dropdowns whose option list depends on another setting (the canonical case: cast bar `growDirection`'s `RIGHT`/`LEFT` vs `UP`/`DOWN` options gated on `orientation`). The `values` function should re-evaluate the option list against the gate's current value, and the row should also declare `valuesFor = function(gateValue) ... end`, a pure function answering what `values` would return were the gate set to `gateValue` (share one table between the two so the rule is written once). `/kcd set` will surface `(depends on <gate> = <current>; flip <gate> to <other> for <other-options>)` on rejection so a confused user can see why their value was refused AND what to flip to enable it. The flip clauses come from `valuesFor`; a row without it is answered by temporarily swapping the gate's stored value around `values` under `pcall` and restoring it, which is a write to the live profile from a read and is kept only as the fallback.

The 13-option `<SIDE>_<ALIGN>` / `CENTER` anchor dropdown shared by Icons > Size and layout > Primary icon anchor point and Cast bar > Size and position > Icon anchor point / Cast bar anchor point comes from `Helpers.AnchorValues()`. Both dropdowns must use it so the option lists stay in lockstep when new anchors are added.

## Custom-body tabs (Spells / Profiles)

Spells and Profiles share the unified header but render custom bodies:

* **Spells** — no schema rows, but it is drawn the way every other page is drawn now:

  1. the spec picker and the **Add spell** button in a page-wide **chrome block** (`H.PageHeader`, `options-ui-§14`). Both apply to every tab — choosing what the page edits, and creating a new one — so neither may sit in the scroll, where a tab click would clear it away. The block asks `layout = "List"` (LibKa0s v1.130.0, OptionsHeader minor 2) and draws into the AceGUI group the library parents to the band, shows, re-flows and releases one render late: the picker's row, a 6 px spacer, then the add box `H.IdInput` builds. The picker shares its row (a Flow `SimpleGroup`) with the add box's **Add type** dropdown, *Spell* or *Item* (KickCD#5): two labeled dropdowns are one height, so they line up and the band stays two rows. *Item* re-renders the page with the box on the library's `kind = "item"` (the bags as suggestions, the item tooltip), labeled **Add an item**; it adds an `{ itemID }` row through `Database:AddSpell("item:N")`, refusing in chat an id the game does not have. The Type is session state, never stored, and every open starts on *Spell*;
  2. a **one-tab strip** under it (`H.TabStrip`, `options-ui-§13`), labeled *Spell list*. Drawn directly rather than through `RenderTabbedSchema`, because there are no rows to partition;
  3. the rows in the library's own scroll (`H.EnsureScroll`), which anchors itself under whatever band the two above reserved. They are drawn through `H.RenderGrid(ctx, items, scroll, { gap = false })` (KickCD#10, LibKa0s v1.66.0's `parent` and `opts.gap`): one wide item, the **holder**, which carries the pooled reorder list's frame at the list's height (below; LibKa0s#161). An empty list is the grid's one item too, the *No spells tracked* label. With no `ReorderPool` (an older `LibKa0s-Widgets`) the grid takes one wide item per entry, built *into* the group the grid hands it, and the list does not drag. RenderGrid does not lay out; `renderRows` calls `container:DoLayout()` after it returns.

  The chrome block is drawn **before** the strip: the strip's own band reservation reads `ctx.__bannerHeight`, and the other way round it would not know about it. The header `Defaults` button opens the existing `KICKCD_RESET_SPELLS` StaticPopup, which resets only the currently selected class+spec; the library refuses the press in combat, and the popup's Yes asks `H.RefuseInCombat` again.

  **The rows drag** (`LibKa0s-Widgets-1.0`'s `ReorderPool`, `options-ui-§18`, LibKa0s#161) — see below.

  **What each change redraws** (the 2026-12-19 perf run, Ka0sAddonsCommonTasks
  `docs/2026-12-19-PERF_LOADS_WINDOWS/`, performance-§13). The page draws only what moved:

  - *An enable check or a category pick* patches its row in place: the write goes through the
    in-place commit (`commitInPlace`), whose `CONFIG_CHANGED` carries `inPlace = true`, and the page's
    own subscriber skips it. Nothing is rebuilt.
  - *A list change* (add, remove, a drop, a reset, a slash write) redraws the rows only
    (`Spells:RefreshList`): the band and the strip stay, and the pooled rows are rebound in place,
    building nothing unless the list grew past the pool (LibKa0s#161). A spec pick renders the
    whole page, since the band names the selection.
  - *The add box's Type pick* redraws the band only (`Spells:RefreshBand`), never the rows.
  - *A spellbook event*, or a bag or equipment event (an item row's *carried* mark), while the page
    is up repaints the known glyphs in place, once a 50 ms burst (`Spells.RefreshGlyphs`); while it
    is hidden it only marks them stale for the next show, and marks the add box stale too (a
    spellbook event in Spell mode, a bag or equipment event in Item mode): the library builds the
    box's suggestion index once a render, so a kept box would never offer what was learned or looted.
  - *A hide keeps the tree.* A tab-away or a full close keeps every widget; the next show draws
    nothing, or only what moved: the rows when the list changed while hidden (`Spells.MarkDirty`, the
    library's dirty flag), the glyphs when the spellbook or the bags moved, the band when its add box
    is stale, and, in place, the name of an item row whose name was still loading
    (`Spells.NameRows`). A show the library just rendered owes none of these. In combat the band
    waits for a show out of combat, as the library's own structural renders do; the glyphs and the
    names are set in place and are not held. The tree is released only when a drag is held at the hide (the list's
    `IsDragging()`, LibKa0s#161) or the addon stands down. A full close still re-seeds the selection to the
    player's class and spec, and marks the page dirty only if that moved it.

  Each render runs under the debug log's open timer (`NS.TimeOpen`): *Spells page* (the full draw,
  `open` the first time in a session, then `transition`), *Spells rows* and *Spells band*.
* **Profiles** — AceDBOptions options table rendered into an AceGUI `SimpleGroup` parented to `ctx.body`. `AceConfigDialog:Open("KickCD-Profiles", container)` is called on first show, then `NS.SkinPaintAceTree(container)`: AceConfigDialog acquires its widgets past the Options proxy, so the tree is painted for the skin right after it is drawn (nothing while Ignore settings panel is on). **No Defaults button** — profile management has its own destructive controls inside the AceDBOptions UI.

## The Spells reorder list (`options-ui-§18`)

The order of a spell list *is* the setting — it is the priority order the icon grid renders in — so the player drags it.

The paired up/down **arrow buttons are gone** (anti-pattern #75): two clicks per position, no feedback about where an item is going, and a different set of arrows drawn in every addon that had them. So is this page's row background: **the library owns the chrome** — the hamburger handle in a fixed 30px gutter at the row's far left, the row's bounded box (fill `1,1,1,0.06`, 1px edge `1,1,1,0.12`), the ghost that follows the cursor, the gold insertion line and the index arithmetic. Drawing our own box under the library's would stack two fills.

The row's **contents** are still entirely ours: each pooled row carries the AceGUI Flow group `Spells.BuildRow` makes, whose leading spacer is sized from `W.ROW_BOX.HANDLE_W` — read off the library, never restated — so nothing sits under the handle.

**The list is LibKa0s-Widgets' `ReorderPool`** (LibKa0s#161, IR-R-KickCD; it replaced `ReorderList`). The library owns one row frame a data row, a `ROW_HEIGHT` stride apart, each with its handle and box, made once a session; `Spells.BindPoolRow` builds a row's group on its first bind and rebinds its widgets in place on every later one. The builders' closures read the row's *current* entry (a proxy over `row.__kcdEntry`), so a click, a hover or the enable box acts on what the row shows now, and Remove reads `row.index` at click time. The group is never a child of an AceGUI container; the page gives it back when it puts the pool away.

Four things about the adoption are load-bearing:

* **Rows are a uniform height** (`ROW_HEIGHT = 28`, the pool's `stride` and `rowHeight`). The drop position is arithmetic on the stride, not a hit test. The holder is the grid's one wide item, called with **`gap = false`**, its auto-height off and its height set from `rl:Height()` after every bind. `tests/test_settings_spells_grid.lua` pins it: the one holder at the pool's height, one bound row per entry in list order, a list change that builds nothing while the length holds, the kept pool across a full render, the per-entry rows with no pool and the empty-list label.
* **`onMove(from, to)` is a splice to an index, one write.** It calls `Database:MoveSpell`, which does `table.insert(list, to, table.remove(list, from))`, then calls `commitSoon` once. The page never writes the list itself: `Database` is the spell lists' one writer (`architecture-§5`).
* **A list change rebinds; a full render rebuilds the widgets on the kept pool.** `renderList` binds the new list into the rows already made. A full render (a spec pick, a skin switch, a dirty show) gives every row's group back to AceGUI and lays the same pool under the new holder, where the next bind builds the widgets in the skin of the moment.
* **The pool is put away at the TOP of the render**, before the first widget is created. Its frame is parented to the holder's, an AceGUI frame `releaseAceGUITree` hands straight back to AceGUI, so the page cancels any drag, gives the rows' groups back and takes the pool's frame off the holder first. `tests/test_settings_spells_editor.lua` asserts the cancel/clear ORDER.

There is **one** list here — one flat list with no section a drag must not cross — so no `boundary` is passed. Without `LibKa0s-Widgets` (or with one older than v1.138.0) there is no handle and no box and the list is not reorderable; that is an accepted cosmetic degradation and the arrows are deliberately not re-added as a fallback.

## Widget primitives (canvas mode)

All widgets read and write through the schema seam: the Options descriptor's `get` is `Store.Get` and its `set` is `Helpers.SetAndRefresh`, which is `Store.Set` plus a scalar refresh. Blizzard's `Settings.RegisterAddOnSetting` shim was deleted in CR-8 — the canvas widgets never went through Blizzard's Setting object lifecycle, so the shim was dead code. Don't reach for it when adding new UI; use the schema + `Helpers.RenderField` instead.

Each widget creator pushes a refresher closure into `ctx.refreshers` so its display can re-sync after a Defaults reset or a slash-cmd `/kcd set`.

### The refresher lifetime rule

**A refresher is valid only while the widget it captures is live, so `Helpers.ClearScroll` wipes `ctx.refreshers` at the same time it calls `ReleaseChildren`.** Every maker registers immediately after `parent:AddChild(...)`, which is what makes the wholesale wipe safe — no entry in the registry belongs to a widget outside the scroll. If you ever add a refresher for a persistent widget, it must **not** live in `ctx.refreshers`.

Getting this wrong is not a leak, it is corruption. AceGUI's pool recycles the *same widget objects* into whatever the next render creates, so a closure that outlives its widget doesn't quietly no-op — it writes its old row's value and dropdown list onto an unrelated widget. That shipped once: the **Unit** dropdown rendered anchor-point values on Icons and text-position values on Cast bar, because a stale anchor/position refresher fired against the recycled object now serving as the unit selector.

It reproduces through ordinary use, since the page clears and rebuilds on every unit switch, every **tab click**, and every structural refresh (the band's Link to Target tick, Copy from Target, a profile switch) — then any `/kcd set` fires the whole registry. Guarded by `tests/test_settings_refreshers.lua`.

`Helpers.SetAndRefresh` — the addon's single write seam — ends in `Helpers.RefreshScalars`, **never** `RefreshAllPanels`. A value write changes what a widget *shows*; it does not make a row appear or vanish. A structural sweep there would clear and rebuild every rendered page on each committed change, including the page holding the slider or the color swatch the user is still dragging, which AceGUI would take back into its pool mid-gesture. Structural refreshes have their own callers: `NS.RefreshOptionsPanel` on a profile switch, and the `units.focus.link` row's `onChange` (`settings/General.lua`), because the link really does change what the unit pages draw. Every write of that row reaches it (the band's Link to Target tick, `/kcd set units.focus.link`, the General page's Defaults, Copy from Target), and it runs only when the link actually moves. The tick itself does no refresh; it writes the row through the descriptor's `set`, which is `Helpers.SetAndRefresh`, like any widget.

Schema widgets are AceGUI primitives:

- `CheckBox` for `bool`
- `Slider` for `number` — **unless** the row also declares a `values` list. As of OptionsWidgets minor 5 the library reads that shape as a constrained enum, not a range, and renders it as a `Dropdown` (matching what `LibKa0s-Slash-1.0` has always parsed it as). No row in this addon is a `number` carrying `values` today, so no widget here changed; a new one would draw as a dropdown, not a 0-to-1 slider.
- `Dropdown` for `string` rows that declare a `values` list (fixed-choice), or a function returning one. This addon supplies the **key-map** shape — `{ TOP_LEFT = "Top left", ... }` — paired with an explicit `sorting` array where the order matters, because alphabetizing an anchor list scrambles it. `Helpers.LSMValues(mediaType)` is the standard wrapper around LibSharedMedia listings and hands back the **deferred reader**, not the listing — the composers assign it into `values` once at row-declaration time, so a hash there would freeze the list before any media addon has registered — and `Helpers.AnchorValues()` returns the canonical 13-option `<SIDE>_<ALIGN>` / `CENTER` set. As of OptionsWidgets minor 4 the library also reads an **ordered array** of `{ value =, text = }`; either shape works, and note the key is `text` — never `label`.
- `EditBox` (`makeEditBox`) for `string` rows that **declare `dialogControl = "EditBox"`** — free text, which today is the two per-unit `label.text` caption rows (`maxLetters = 32`). Since LibKa0s v1.151.0 it is a **save box** (`OptionsSaveBox` minor 1): a **Save** button sits inside its right end, and the text is stored on Enter or that button, never on focus loss, so a half-typed label never writes a partial string to `db.profile`. The edge is orange while the text is not stored and green for two seconds after a save; Escape puts the stored text back. Unsaved text survives a redraw of the page, kept for the unit it was typed for, and is forgotten when the profile is switched, copied or reset ([profiles.md](profiles.md#reacting-to-a-profile-change)) or the page's Defaults resets the row (`Helpers.RestoreGridSection`). `tests/test_savebox.lua` pins this addon's half.

  **The opt-in is explicit, and that is a fixed bug rather than a quirk.** `Helpers.RenderField` sends every `string` row that is not `dialogControl == "EditBox"` to `makeDropdown`, and `makeDropdown` calls `SetList({}, {})` when `values` is nil — so `label.text`, which shipped with neither key, rendered as a dropdown that opened on nothing, in game only. The library does **not** infer free text from a missing `values`: inference would silently turn a row whose `values` FUNCTION returned empty (an LSM list queried before registration) into a text box. As of the re-vendor it prints a warning for exactly that shape the first time such a page is opened, and `tests/test_schema.lua` asserts no row in this addon has it.
- `ColorPicker` for `color`
- `Heading` (bumped to `GameFontNormalLarge`) for sections

Non-schema action rows are built by `Helpers.InlineButtonPair` (two 50/50 `Button`s — the Master controls tab's "Reset position" beside "Reset all settings", drawn by the composer's own `afterGroup`). The band's Copy from Target is a cell of the band's flow host, not a button pair: a button sharing a row with something that is not a button is not one. `Helpers.InlinePair` is **gone**: it existed for exactly one line, the Lock-frame / Debug-console pairing, and that line is two ordinary schema rows now.

Paired into 50%/50% Flow rows inside a single AceGUI `ScrollFrame` per tab (see `Helpers.RenderSchema`). Spacers between rows give the airy look. Two-column rows are produced by wrapping a 50%-width pair into a Flow-laid `SimpleGroup`. A schema row tagged `solo = true` is forced onto its own row (left half, right half empty).

LSM-backed dropdowns (`borderTexture`, `statusBarTexture`, font rows) carry a `dialogControl` that `H.FontGroup`, `H.BorderGroup` and the bar group write, so `makeDropdown` draws the matching `Ka0sMedia_Statusbar`, `Ka0sMedia_Border` or `Ka0sMedia_Font` picker from the vendored LibKa0s (`libs/LibKa0s/OptionsMedia.lua`). The closed row and every row of the pull-out show the entry's own face or swatch, and the skin paints both as a Dropdown. It is the only media picker in the collection (the owner's ruling of 2026-11-01), so this addon no longer vendors AceGUI-3.0-SharedMediaWidgets. The picker reads LibSharedMedia-3.0, which stays vendored. The types share the `SetLabel` / `SetList(items, order)` / `SetValue` / `OnValueChanged` interface with the stock `Dropdown`, so the rest of `makeDropdown` is unchanged either way, and a client without the picker draws the stock `Dropdown`. The Skin tab and the skin picker draw their Font and Texture rows the same way.

This matches the visual style of AceConfig-driven addons (e.g. Consumable Master) and keeps every widget on the `Store.Set` / `Store.Get` data path. The slider's editbox is left to AceGUI's default formatter (integer step → integer text, float step → 2-decimal text); unit hints (`px`, `×`) belong in `def.label`, not appended to the value. `def.fmt` is still consulted by `/kcd get|list` slash output where text-only context benefits from a `"48 px"` / `"1.50x"` rendering.

## Deferred render

Rendering is **deferred**, because at build time (`PLAYER_LOGIN`) `ctx.body` has zero width and AceGUI's List-layout pass would size every fullwidth child to zero.

All four pages declare *how* they draw with `Helpers.SetRenderer(ctx, fn)` and let the **library** own *when*: first show, and again when a refresh marked the page dirty while it was hidden. That second half is what makes a structural refresh from another page work — see the `units.focus.link` row's `onChange` above, which the General page's Defaults reaches from another page — and it is why these pages no longer carry the hand-rolled `local rendered = false; OnShow{...}` guard. `SetRenderer` also installs the combat refusal (`options-ui-§2`): the Blizzard AddOns sidebar reaches a panel without going through `OpenOptionsPanel`, so its combat guard was bypassed on exactly the path a user is most likely to take mid-fight.

Spells and Profiles arrived on that seam last (`CX03`), and they came for the **guard**, not for the deferral — they render bespoke bodies with their own lifecycles, not schema rows, so a zero-width `ctx.body` was never their problem. What was their problem is that a hand-parked `OnShow` is reached by the Blizzard AddOns sidebar with nothing in front of it, which is precisely the case the refusal exists for. Both keep the every-show behavior they had, by marking themselves dirty from their own `OnHide` with `Helpers.RefreshPanel(ctx, true)`: Spells hands its entire widget tree back to AceGUI's pool there and would otherwise draw an empty page on the second show, and Profiles re-`Open`s the AceConfigDialog so the page describes the profile that is active now rather than the one that was active the first time it was shown. Neither touches the library's private dirty flag directly — `RefreshPanel` is published precisely so a host does not have to guess at it.

## ColorPicker

The ColorPicker's confirmation flow is a quirk of WoW 12.0's `SetupColorPickerAndShow` — KickCD listens to **both** `OnValueChanged` (treats every drag-step as a commit, giving a live preview) and `OnValueConfirmed` (fires only on Cancel, with the original color, so the value reverts cleanly).

The `OnValueChanged` commit is wrapped in `Util.Throttle(50, ...)` so dragging a color slider fires `Ka0s_KickCD_ConfigChanged` at most ~20 times/sec instead of every render frame. Without it the live cast bar / icon grid would re-skin per-frame during a drag, jankily on slower systems. `OnValueConfirmed` (which only fires on Cancel under WoW 12.0's flow) stays immediate so the snap-back is instantaneous.

## Always-visible scrollbar

The schema-driven panels share a lazy AceGUI `ScrollFrame` patched to **always** display its scrollbar (`Helpers.PatchAlwaysShowScrollbar`), even when the content fits. Without the patch, short panels (General) would render edge-to-edge while long ones (Icons / Cast bar) would gain a 20 px right-side scrollbar gutter — visually asymmetric. The patch parks the thumb at the top and grays the scrollbar out when there's nothing to scroll, but leaves the gutter reserved so every panel's body content has the same right-edge x-coordinate. The original `FixScroll` / `MoveScroll` / `OnRelease` are restored when the AceGUI widget pool recycles the frame, since the pool is shared across addons.

## Schema validation

The Options descriptor's `validate` hook runs **`Store.Validate`** (`LibKa0s-Schema-1.0`) at panel-register time. It checks every row for a non-empty `path` (or an Options bound row's `get`/`set`), a known `type` (`bool` / `number` / `string` / `color`), a non-empty **`group`** (`options-ui-§13`; required on every row), and a duplicate `path`, and it resolves every stored path against `NS.DEFAULT_PROFILE`, so a typo'd path that reads and writes nothing is reported too. A row with its own `get` (the console, the Sim mode box, the minimap button) lives in no defaults tree and is skipped. The **panel** and **section** enums (`general` / `icons` / `castbar` / `label` / `spells` / `profiles`, and `general` / `icons` / `castbar` / `label` / `spells` / `units` / `debug`) are this addon's own vocabulary and are a test now — `tests/test_schema.lua`'s *every row's panel and section are known* — rather than a runtime print. The debug **capture** flag is still session-only and still not a schema row (`NS.State.debug`, toggled via the console header button or `/kcd debug on|off|toggle`). The console **window** is a schema row — `state.debugConsole`, `sessionOnly`, filed under section `general` — but it never reaches SavedVariables either: its own `get`/`set` answer it off `NS.DebugLog`, so the write never touches `db.profile`. Failures print a `schema error` line per offending row through `NS.Util.print` but don't refuse to load — a diagnostic guard rail for future contributors, not a hard gate.

## The write seam (`LibKa0s-Schema-1.0`)

Every settings write lands on **`NS.Settings.Store`**, the `LibKa0s-Schema-1.0` instance `settings/SchemaSetup.lua` builds (the first file of the TOC's settings block). The panel's widgets, `/kcd set` and `/kcd reset`, both resets, Copy from Target and the host verbs (`/kcd lock|unlock|toggle`, the launcher menu's two entries, the master switch) all reach it, and every member is dot-called and taken by value (`get = Store.Get`, `findRow = Store.FindRow`). What the library does, in order, for `Store.Set(path, value)`: refuse a path no row declares (`Setting not found: <path>` — **never stored**); `validate`; store (a table is **copied** in; a row with its own `set` gets the value); the `[Set]` line; the row's `onChange` (errors **propagate**); the host's `announce`. What the host adds:

- **`announce`** sends `Ka0s_KickCD_ConfigChanged` with the row's own `section`, through `Helpers.FireConfigChanged`. A `sessionOnly` row or one with its own `get` sends nothing — nothing on the bus renders the console window or the minimap button. **`announceBatch`** sends each distinct section of a `SetMany` once, in first-seen order.
- **The master switch** is the `enabled` row's `onChange` (`settings/General.lua`), which the seam runs **before** it announces, so the addon has stood down or woken by the time the bus message goes out.
- **`writeThrough = { "enabled", "locked" }`** (`NS.Settings.WRITE_THROUGH`, `options-ui-§1` route (a)). Both are composed rows, so a load where the composer is absent has no row for either, and the host verbs that write them still run there. The seam stores a listed path with no row raw (a copy) and announces it with a synthetic `{ path, writeThrough = true }` row, and the host's `announce` takes the disabled hold itself for a written-through `enabled`. Every other row-less path is still refused. A listed path that has a row takes the row.
- **The debounced `[Set]` line** — the host's `debug` sink holds a single-write line per path for 0.3 s (a cancelable `C_Timer.NewTimer` handle) so a color drag logs once, and flushes the pending lines before any other line and at the stand-down, which leaves no debounce armed (KCD-3).
- **`resetExempt = { ["global.minimap.shown"] = true }`** — the launcher-§3 sweep veto (see Master controls above).

**With LibKa0s absent** the seam is `settings/SchemaSetup.lua`'s own degradation stub (`NS.Settings.HostSchemaStub`), the one the library's version-2 document prescribes: **write-completing and log-silent**. Reads, writes, `validate`, `onChange`, the announce, the batch and the sweep veto all work; the `[Set]` line, the bracket's tally and the reset count do not. Its refusals are this addon's own words (`locales/enUS.lua`). `tests/test_surface_parity.lua` holds its instance to a live instance and its library half to the major by name.

## Reset helpers

The Master controls tab's "Reset all settings" button — drawn by `H.MasterControls`' returned `afterGroup`, not by this page — funnels through `Helpers.ResetAll`, and **`ResetAll` is now one call**: `Helpers.RestoreAllDefaults`, the library's. That is because the global reset **is a profile reset** (`options-ui-§12`). The descriptor supplies `resetProfile` (`settings/OptionsSetup.lua`), which does `NS.db:ResetProfile()` — AceDB empties the ACTIVE profile only, `aceDBDefaults()` merges `NS.DEFAULT_PROFILE` back over it, and `Database:OnProfileChanged` folds legacy units, migrates spec keys, **re-seeds every spec's spell list** through `BuildSpells` and refreshes, exactly as it does for a profile switch. The library's own row walk narrows to the `sessionOnly` rows before calling it, because everything else is about to be discarded whole.

The library refuses the button's press in combat (the Master controls button pair logs `[Cfg] button Reset all settings refused (in combat)`), and the `KICKCD_RESET_ALL` popup's **Yes** asks `H.RefuseInCombat("reset", "all")` again before `ResetAll` (LibKa0s v1.130.0, Options minor 41, options-ui-§2): a popup opened out of combat sits at DIALOG above the page's combat cover and could otherwise be accepted mid-pull. A refused Yes writes nothing and prints the library's one gray notice per combat. The Spells page's `KICKCD_RESET_SPELLS` Yes asks the same refusal ([Custom-body tabs](#custom-body-tabs-spells--profiles)). Pinned by `tests/test_refuse_in_combat.lua`; smoke COMBAT-12.

Three things follow, and each was a separate call in this helper until this pass:

* **The anchors and the Focus `link` flag come back for free**, since both live in the profile, so `Helpers.ResetAllPositions`, which used to put every anchor back on its own, is gone. Its sibling `Helpers.RestoreUnitLinks` is gone: `units.focus.link` is a schema row, so the General page's **Defaults** and `/kcd reset units.focus.link` restore it too.
* **So do the spell lists.** `db.profile.spells` goes with the profile, so `Database:ResetAllSpells` left this path too; it still backs `/kcd spells resetall`.
* **The descriptor's `afterRestoreAll` hook is gone**, replaced by `resetProfile` at `LibKa0s-Options-1.0` minor 9. `ResetAll` used to re-run the hook's work itself (KCD-R-04), which made the hook look optional while the library's own footer Defaults control depended on it; there is no hook to duplicate now.

The slash command `/kcd resetall` shares this same helper — the popup and the CLI cannot diverge. Profiles rows are intentionally skipped (`descriptor.skipRestoreAll`) because the AceDBOptions UI has its own destructive controls and resetting them would delete user data — and the profile **list** is untouched either way: `ResetProfile` empties one profile, it does not remove any.

`Helpers.ResetIconPosition` is the corresponding helper for the "Reset position" button and `/kcd resetposition` — it walks `NS.Units.LIST` and writes each unit's `db.profile.units.<unit>.anchors.icons` from `NS.DEFAULT_PROFILE.units.<unit>.anchors.icons`, so the default coordinates live in one place — literally one: a unit with no default there is skipped, and if the tree is absent altogether it writes nothing and publishes nothing, rather than falling back to a coordinate of its own (the fallback it used to carry disagreed with `defaults/Profile.lua` by 300 px in the opposite direction). It moves the icon grids only; a cast bar set to move freely keeps its `anchors.castbar`, and an anchored bar follows its grid anyway. It fires `Ka0s_KickCD_ConfigChanged { section = "general" }` once, and only that — IconGrid's `general` branch already re-anchors every enabled unit's grid from its own anchor, and firing `icons` would just be a wasted relayout. It writes the anchor directly rather than through `NS.Units.SetAnchor`, the anchors' owner, and [ARCHITECTURE.md](ARCHITECTURE.md#settings-schema) lists it as one of their writers (`architecture-§5` named non-setting state).

## Settings added by the 2026-12-24 coverage run

The settings coverage run (`docs/settings-coverage/2026-12-24/`, PIL-BLD-KC; options-ui-§25 to §30) built the gaps the owner ruled **build**. Every one is at a new path, its default is what the addon drew or did before it existed (options-ui-§26), so nothing changes until a player moves it, and every one applies live. Pinned by `tests/test_settings_coverage.lua`; smoke rows under *Settings coverage (2026-12-24)* in [smoke-tests.md](smoke-tests.md).

| Item | Page → tab → subsection | Row | Path (`units.<u>.`) | Default | Range |
|---|---|---|---|---|---|
| SC-4 | Units > Icons → Appearance → States | Show cooldown swipe | `icons.showCooldownSwipe` | on | — |
| SC-27 | Units > Icons → Appearance → States | Dim text with the icon | `icons.dimTextWithIcon` | on (the whole button dims, its text with it); off dims only the art and border | — |
| SC-1 | Units > Icons → Annotations → Cooldown text | Cooldown text X offset (px), Cooldown text Y offset (px) | `icons.cooldownTextOffsetX`, `icons.cooldownTextOffsetY` | 0, 0 (the icon's center) | -32 to 32, step 1 |
| SC-31 | Units > Icons → Annotations → Charges | Show item count | `icons.showItemCount` | off | — |
| SC-7 | Units > Icons → Annotations → Charges | Charges anchor point | `icons.chargesAnchor` | Bottom right | the nine points (`Const.CHARGES_ANCHORS`); the badge's X and Y offsets are measured from it |
| SC-2 | Units > Icons → Annotations → Charges font | the composed font block (Font, Font size, Font color, Use class color, Font flags, Font shadow, and the three "Use the skin's ..." companions) | `icons.chargesFont`, `chargesSize`, `chargesColor`, `useClassColorCharges`, `chargesFlags`, `chargesShadow`, `chargesFontFromSkin`, `chargesColorFromSkin`, `chargesShadowFromSkin` | the skin's HUD face, `NumberFontNormal`'s size read at load (`NS.CHARGES_FONT_SIZE`), the skin's text color, flags and shadow | size 6 to 32 |
| SC-5 | Units > Icons → Size and layout → Position | X position (px), Y position (px); `alwaysPerUnit`, section `general` | `anchors.icons.x`, `anchors.icons.y` (the keys a drag writes) | the shipped anchor: 0, 120 (Target) / 260 (Focus) | -2000 to 2000, step 1 |
| SC-9 | Units > Cast bar → General | Hold after a cast ends (seconds, 0 = hide at once) | `castbar.holdAfterEnd` | 0 (hide at once) | 0 to 3, step 0.1 |
| SC-26 | Units > Cast bar → Size and position → Size | Cast bar scale, Cast bar opacity | `castbar.scale`, `castbar.alpha` | 1.0, 100% | 0.5 to 2.0 step 0.05; 0 to 100% step 5 |
| SC-5 | Units > Cast bar → Size and position → Position | X position (px), Y position (px); shown only while Anchor mode is Free | `anchors.castbar.x`, `anchors.castbar.y` | the shipped anchor: 0, 120 / 260 | -2000 to 2000, step 1 |
| SC-6 | General → Advanced | Frame strata: Background, Low, Medium, High; the host sentence, then the library's `O.StrataTooltip` | `general.strata` (not per unit) | Medium | the four |
| SC-8 | Units > Icons → Visibility (first tab) | Unit visibility: *Same as General visibility*, then General visibility's four; `alwaysPerUnit`, section `general` | `visibility` | Same as General visibility (`"general"`) | the five entries |
| SC-3 | Units > Cast bar → Text → Cast time | Cast time format: *Remaining / total (2.1 / 3.0)*, *Remaining (2.1)* | `castbar.timeFormat` | Remaining / total | the two entries |

The Charges font block has its own subsection because Charges would otherwise hold fourteen rows (options-ui-§34). Show item count and the Charges font rows end with *Needs Show charges.* The countdown's offsets end with *Needs Show cooldown text.* The cast bar rows carry the page's *Needs Enable cast bar* tail, and Cast time format *Needs Show cast time.* too.

**Where each is read.** The cast time format is cached on the cast record with *Show cast time* (`Castbar.CacheCastConfig`: at the cast's start, on a pushback and on a config change mid-cast; a profile switch re-starts the cast), so the per-frame `OnUpdate` reads a plain flag. The hold is read once, at the cast's own end (`Castbar:EndCast`); a new cast or any other stop (a target change, a stand-down) cancels it, and there is no hold while the bar is unlocked. The bar's scale and opacity are set by `Castbar:Reskin`; the opacity is the fader's resting alpha and the interruptible mask's *true* arm, so a non-interruptible cast still hides the bar. The position rows read and write the anchors a drag writes; a drop and *Reset position* refresh an open page. The free cast bar's position rows are not drawn on a linked Focus, whose live Anchor mode is Target's. Frame strata is applied by `IconGrid:ApplyGeneral` and `Castbar:ApplyStrata` only when it moved, then each band root's level is set again (frame-layering-§3); the label re-sets its own on every config change. Unit visibility is resolved by `NS.Units.VisibilityMode(unit)` wherever General visibility was read: the grid's gate, the cast bar's gate and mask, and `Fade.Masked(unit)`. *General visibility*'s tooltip names the override. SC-6 and SC-8 needed a new tab each, so they went through the settings rework of the same day (`docs/settings-rework/2026-12-24/`).

## Fixed by design

What KickCD draws or decides that a player cannot change, on purpose (options-ui-§27). Each row was ruled **fixed** by the owner in the 2026-12-24 settings coverage run (`docs/settings-coverage/2026-12-24/`, 06_PLAN.md), says why, and names what would reopen it; a row whose trigger fires goes back on the next coverage run's gap list. Color and texture literals the skin facts already allow (`tests/skin_facts.lua`, `Kit.skinValues`, skinning-§9) are not repeated here.

| Element | Where | Fixed value | Why | Re-open when | Ruled |
|---|---|---|---|---|---|
| Decimal places in the cooldown countdown | `modules/IconGrid_Ticker.lua` `Icon:_PaintCooldown` | one decimal (`%.1f`) | A client limit: on Retail the remaining time is a secret value that only the C side may format, and no comparison on it is legal, so the format cannot switch by time left (whole seconds above 10, tenths below). One fixed format keeps both clients alike. | The client allows a conditional format on a secret duration (a curve or formatter API), or a player asks for whole seconds only and accepts a single fixed whole-second format. | 2026-12-24, settings-coverage/2026-12-24 SC-10 |
| Edge line and finish flash on the cooldown swipe | `modules/IconGrid_Render.lua` `CreateIconWidget` | both off (`SetDrawEdge(false)`, `SetDrawBling(false)`) | A value a setting would break: the edge line crosses the countdown text and the finish flash draws over the ready glow at the very moment the glow starts, which is the signal the display exists to give. | The ready glow gains a delay after a cooldown ends, or a player asks for the client's edge or flash. | 2026-12-24, settings-coverage/2026-12-24 SC-11 |
| How often the countdown, the cooldown opacity and the tint repaint | `modules/IconGrid_Ticker.lua` `IconGrid:_RegisterCdIcon` | every 0.1 seconds, one shared ticker | No player meaning beyond the one-decimal readout (SC-10): a faster tick shows nothing new, a slower one makes the tenths skip. It is a performance value (`performance-§13`), measured by the in-game `cdText` probe. | The countdown format changes (SC-10 re-opened), or a perf capture shows the ticker over its budget. | 2026-12-24, settings-coverage/2026-12-24 SC-12 |
| Shortest cooldown treated as a real cooldown rather than the global cooldown | `core/Constants.lua` `GCD_UPPER` | 1.6 seconds | No player meaning: it separates the global cooldown (at most 1.5 seconds on both clients) from a real cooldown, with a margin. A lower value would dim and tint icons on every GCD; a higher one would miss short real cooldowns. *Suppress GCD swipe and text* is the player's control over the result. | The client's GCD ceiling changes, or a tracked interrupt gains a cooldown at or under 1.6 seconds. | 2026-12-24, settings-coverage/2026-12-24 SC-13 |
| Where the icon tooltip opens | `modules/IconGrid_Render.lua` `placeIconTip` | beside the display, else above the icon, never at the cursor | The library's placement (`LibKa0s-Tooltip`, `PlaceOr` and `FollowGrowth`), shared by every Ka0s addon so their tooltips open alike; an addon row would fork it. A preference would be a library spec field (03_GAP_LIST.md U-1). | A player asks for another placement, or `LibKa0s-Tooltip` gains a host placement field. | 2026-12-24, settings-coverage/2026-12-24 SC-14 |
| Size of the cast bar's spark | `modules/Castbar_Skin.lua` `applySpark` | bar thickness + 6 px by 20 px | Game art sized to the bar it rides: it grows with *Cast bar height (px)* already, and the client's spark texture is drawn for this aspect. *Show spark* is the player's control. | A player asks for a thinner or longer spark, or the spark texture becomes a picker. | 2026-12-24, settings-coverage/2026-12-24 SC-15 |
| Gap between the cast bar's texts and the bar's end | `core/Constants.lua` `CASTBAR_INSIDE_INSET`, `CASTBAR_OUTSIDE_INSET` | 4 px inside, 4 px outside | A setting would duplicate an existing one: *X offset (px)* under Spell name and under Cast time already moves each text from this zero point, so an inset row would be a second control over the same pixel. | The text offset rows go away, or the bar gains a layout where the offsets cannot reach (vertical text). | 2026-12-24, settings-coverage/2026-12-24 SC-16 |
| Crop of the cast bar's spell icon | `modules/Castbar_Frame.lua` `Castbar:EnsureFrame` | 0.08 each edge (`NS.CropIcon`) | The standard's crop for game icon art (skinning-§11), applied through the library. The icon grid's *Icon crop (%)* exists because the grid's icons are the display; the cast bar's icon is a 24 px marker. | A player asks for zoom on the cast bar icon, or the cast bar icon gains a border of its own. | 2026-12-24, settings-coverage/2026-12-24 SC-17 |
| Order the grid, cast bar, label and handles draw in, inside their strata | `core/Constants.lua` `LAYERS.LEVEL` | grid 1, cast bar 21, label 25, handle 40 (above `UIParent`) | A value a setting would break: the levels are bands (frame-layering-§3) that keep the cast bar over the grid, the label over both and the drag handle on top (KIC-Z05). Strata, the layer a player might want, is SC-6. | A player asks for the cast bar under the grid, or the HUD gains a display that needs its own band. | 2026-12-24, settings-coverage/2026-12-24 SC-18 |
| Chat line when the grid has more spells than slots | `modules/IconGrid.lua` `warnTruncation` | one line per class, spec and slot count | An error report, not a notice: it says why spells the player tracks are not drawn, and is printed once per cause. Silencing it would hide a misconfiguration. Chat lines are fixed by slash-commands. | A player reports it as noise, or the grid gains an overflow indicator on screen. | 2026-12-24, settings-coverage/2026-12-24 SC-19 |
| Spells the player cannot cast are left out of the grid | `modules/IconGrid.lua` `isRenderable`, `seedList` | always left out | No player meaning: an interrupt the character does not know has no ready state and no cooldown, so an icon for it would sit permanently gray. The Spells page lists only castable spells for the same reason. | A player asks to see untalented interrupts, or the grid gains a "not known" state. | 2026-12-24, settings-coverage/2026-12-24 SC-20 |
| Displays show regardless of the visibility mode while unlocked | `modules/IconGrid_Visibility.lua` | always shown while unlocked | It is the preview (preview-mode): unlocking is how a player sees and places the displays with nothing casting, and KickCD has no separate *Test mode* because of it (`options-ui-§15` exemption). A setting would leave nothing to drag. | KickCD gains a *Test mode* row separate from *Lock frame*. | 2026-12-24, settings-coverage/2026-12-24 SC-21 |
| Icon tooltips only while the frame is locked | `modules/IconGrid_Handle.lua` `IconGrid:ApplyLock` | tooltips off while unlocked | A value a setting would break: unlocked, the grid takes the mouse to be dragged, and a tooltip opening under the cursor would cover the grid being placed. *Show tooltip on hover* is the player's control. | Dragging moves to the handle only, so the icons could take the mouse while unlocked. | 2026-12-24, settings-coverage/2026-12-24 SC-22 |
| Row height in the Spells page list | `settings/Spells_Rows.lua:436` | 28 px | Complex window geometry (options-ui-§25): the reorder list's drag math, the icon and the checkbox are sized to it. | The Spells list gains a compact mode, or a player asks for denser rows. | 2026-12-24, settings-coverage/2026-12-24 SC-23 |
| Column widths in the Spells page list | `settings/Spells_Rows.lua:105`, `:178`, `:216`, `:230`, `:359`, `:388` | handle 30 x 26, icon 28 x 24, name 238, toggle 40, status 22 x 24, category 120 px | Complex window geometry (options-ui-§25). | A column's text is clipped in a locale or at the panel's minimum size, or the list gains or loses a column. | 2026-12-24, settings-coverage/2026-12-24 SC-24 |
| Heights and gaps of the Spells page's chrome band | `settings/Spells.lua:69` to `:86` | picker 40, add row 44, status 12 px; gaps 6 and 3 px | Complex window geometry (options-ui-§25), measured from the library widgets it holds (the comment at `settings/Spells.lua:68`: "Read, not chosen"). | The band's widgets change size in a LibKa0s release, or the band gains a row. | 2026-12-24, settings-coverage/2026-12-24 SC-25 |
| How an icon looks while a charge recharges | `modules/IconGrid_Render.lua` `renderChargeRecharge`; `modules/IconGrid_Ticker.lua` `Icon:_PaintCooldown` | swipe and countdown drawn; body at *Ready opacity*, untinted | No player meaning apart from the controls that already reach it: the spell has a charge and is castable, so the body must read as ready (a dimmed body would say "on cooldown"). The swipe is SC-4's (one `Cooldown` frame for both branches), the countdown is *Show cooldown text*, the GCD part is *Suppress GCD swipe and text*. | A player asks for the recharge to look different from a full cooldown in a way those rows cannot give (for example a dimmed recharge swipe). | 2026-12-24, settings-coverage/2026-12-24 SC-28 |
| Which way the cast bar moves | `modules/Castbar.lua` `Castbar:RenderCast`, `onUpdate` | casts fill from empty, channels drain from full | The client's own cast bar convention, which players read without thinking: a filling bar is a cast, a draining one a channel. A setting would remove the one cue that tells them apart at a glance. | A player asks for one direction for both, or the bar gains another cue for a channel (a label or color). | 2026-12-24, settings-coverage/2026-12-24 SC-29 |
| Items the player does not have are left out of the grid | `modules/IconGrid.lua` `isRenderable`, `core/Items.lua` `Items.Owned` | hidden while not carried and not equipped | No player meaning, the item twin of SC-20: an item the player does not have cannot be used, so an icon for it would sit permanently gray. It comes back the moment one is looted or equipped (`BAG_UPDATE_DELAYED`, `PLAYER_EQUIPMENT_CHANGED`). | A player asks to see a missing healthstone or potion as a reminder, or the grid gains a "not carried" state. | 2026-12-24, settings-coverage/2026-12-24 SC-30 |
| Largest size the cast bar's spell icon draws at | `modules/Castbar_Skin.lua` `applyIconLayout` | the bar's thickness (24 px at the default height) | A value a setting would break: an icon larger than the bar's short axis overflows the bar and its border. *Icon size (px)* reaches every size up to the cap, and *Cast bar height (px)* moves the cap. The slider's 0 to 60 range running past the cap is a panel-review note (03_GAP_LIST.md side finding 7). | A player asks for an icon that sticks out of the bar, or the icon gains a place outside the bar. | 2026-12-24, settings-coverage/2026-12-24 SC-32 |
