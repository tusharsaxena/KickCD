# Settings review 2026-12-25: Ka0s KickCD

- **Addon:** Ka0s KickCD 2.1.0 (`KickCD.toc`), branch `feat/2026-12-24-settings-release`.
- **Vendored LibKa0s:** v1.141.0 (the root `CLAUDE.md` provenance line).
- **Standard fetched:** Ka0s WoW Addon Standard v2.138.0 (2026-12-24), from the clean sibling checkout
  `../WowAddonStandards` at `d95e280`, equal to `origin/master`.
- **Clients:** `retail+forever` (Retail and WoW Forever), from `scripts/roster_clients.py`.
- **Coverage pass this review follows:** `docs/settings-coverage/2026-12-24/` (its `06_PLAN.md` ledger:
  every approved item done, SC-6 and SC-8 through `docs/settings-rework/2026-12-24/`).
- **Earlier review bundles:** none; this is KickCD's first settings review.
- **Item:** PIL-REV-ID of Ka0sAddonsCommonTasks `docs/2026-12-24-SETTINGS_RELEASE/00_PLAN.md`.

Status: awaiting captures

The rules are cited as `filename-§N` from the fetched standard and are not restated here. The row
inventory was read from the live schema (`NS.Settings.Schema`) of a headless load through the repo's own
runner, once per client: both clients draw the same 390 rows, and only `skin.skin`'s default differs
(Ka0s Default on Retail, WoW Forever on Forever).

## Capture checklist

**Run once first:** `/console screenshotFormat png` and `/console screenshotQuality 10`.

**Before every shot:**

- Hide the chat frame, and keep it hidden for every capture.
- Use a neutral profile with no character name in it. The simplest is a new profile made for the review: on the Profiles page, type `Settings review` into *New* and press Enter. A new profile starts at every default, so a page's **Defaults** puts a state capture back without touching your own settings.
- Open the panel with `/kcd config`, then go to the page and tab the line names.
- On *the General page > Skin*, untick **Ignore settings panel**. It is ticked by default and keeps the panel in the game's own look, so with it ticked every skin would capture the same. Capture 103 puts it back.
- Take every capture full-screen and uncropped. If a tab still scrolls past the last part a line names, scroll on and take one more with the next letter in the file name, keeping the line's number.

**Group 1: every tab under Ka0s Default, on Retail** (on *the General page > Skin*, select **Ka0s Default**):

1. **`01-kickcd-landing-ka0s-default-retail.png`**: the *Ka0s KickCD* landing page (the parent entry above General in the AddOns list).
2. **`02-general-master-controls-ka0s-default-retail.png`**: the General page, *Master controls* tab.
3. **`03-general-simulator-ka0s-default-retail.png`**: the General page, *Simulator* tab.
4. **`04-general-advanced-ka0s-default-retail.png`**: the General page, *Advanced* tab.
5. **`05-general-window-ka0s-default-retail.png`**: the General page, *Window* tab.
6. **`06-general-skin-ka0s-default-retail.png`**: the General page, *Skin* tab, with Ka0s Default selected.
7. **`07-units-icons-visibility-ka0s-default-retail.png`**: the Units page with *Target* in the band's Unit picker, *Icons* on the rail, *Visibility* tab.
8. **`08-units-icons-size-and-layout-ka0s-default-retail.png`**: Units page, Target, *Icons*, *Size and layout* tab.
9. **`09-units-icons-appearance-ka0s-default-retail.png`**: Units page, Target, *Icons*, *Appearance* tab.
10. **`10-units-icons-annotations-a-ka0s-default-retail.png`**: Units page, Target, *Icons*, *Annotations* tab, scrolled to the top.
11. **`11-units-icons-annotations-b-ka0s-default-retail.png`**: the same tab, scrolled one screen down.
12. **`12-units-icons-annotations-c-ka0s-default-retail.png`**: the same tab, scrolled to the bottom.
13. **`13-units-icons-ready-glow-a-ka0s-default-retail.png`**: Units page, Target, *Icons*, *Ready glow* tab, scrolled to the top.
14. **`14-units-icons-ready-glow-b-ka0s-default-retail.png`**: the same tab, scrolled to the bottom.
15. **`15-units-castbar-general-ka0s-default-retail.png`**: Units page, Target, *Cast bar* on the rail, *General* tab.
16. **`16-units-castbar-size-and-position-a-ka0s-default-retail.png`**: Units page, Target, *Cast bar*, *Size and position* tab, scrolled to the top.
17. **`17-units-castbar-size-and-position-b-ka0s-default-retail.png`**: the same tab, scrolled to the bottom.
18. **`18-units-castbar-text-a-ka0s-default-retail.png`**: Units page, Target, *Cast bar*, *Text* tab, scrolled to the top.
19. **`19-units-castbar-text-b-ka0s-default-retail.png`**: the same tab, scrolled to the bottom.
20. **`20-units-castbar-interruptible-a-ka0s-default-retail.png`**: Units page, Target, *Cast bar*, *Interruptible* tab, scrolled to the top.
21. **`21-units-castbar-interruptible-b-ka0s-default-retail.png`**: the same tab, scrolled to the bottom.
22. **`22-units-castbar-non-interruptible-a-ka0s-default-retail.png`**: Units page, Target, *Cast bar*, *Non-interruptible* tab, scrolled to the top.
23. **`23-units-castbar-non-interruptible-b-ka0s-default-retail.png`**: the same tab, scrolled to the bottom.
24. **`24-units-text-label-general-ka0s-default-retail.png`**: Units page, Target, *Text label* on the rail, *General* tab.
25. **`25-units-text-label-placement-ka0s-default-retail.png`**: Units page, Target, *Text label*, *Placement* tab.
26. **`26-units-text-label-font-ka0s-default-retail.png`**: Units page, Target, *Text label*, *Font* tab.
27. **`27-spells-spell-list-ka0s-default-retail.png`**: the Spells page, *Spell list* tab, on your own class and spec, Add type *Spell*.
28. **`28-profiles-ka0s-default-retail.png`**: the Profiles page, with the review profile active.

**Group 2: every tab again under WoW Default, on Retail.** Every Ka0s skin sizes its fonts to Ka0s Default's text width (SkinDefs LK-05), so the face and the chrome are what differ. WoW Default changes both the most: a different face (Ubuntu, not Prototype) and the heaviest chrome (the 32 px dialog edge, 2 px beveled tabs, the client's own check box art), so it is the skin most likely to clip, wrap or misalign a row. On *the General page > Skin*, select **WoW Default** first.

29. **`29-kickcd-landing-wow-default-retail.png`**: as capture 1.
30. **`30-general-master-controls-wow-default-retail.png`**: as capture 2.
31. **`31-general-simulator-wow-default-retail.png`**: as capture 3.
32. **`32-general-advanced-wow-default-retail.png`**: as capture 4.
33. **`33-general-window-wow-default-retail.png`**: as capture 5.
34. **`34-general-skin-wow-default-retail.png`**: as capture 6, with WoW Default selected.
35. **`35-units-icons-visibility-wow-default-retail.png`**: as capture 7.
36. **`36-units-icons-size-and-layout-wow-default-retail.png`**: as capture 8.
37. **`37-units-icons-appearance-wow-default-retail.png`**: as capture 9.
38. **`38-units-icons-annotations-a-wow-default-retail.png`**: as capture 10.
39. **`39-units-icons-annotations-b-wow-default-retail.png`**: as capture 11.
40. **`40-units-icons-annotations-c-wow-default-retail.png`**: as capture 12.
41. **`41-units-icons-ready-glow-a-wow-default-retail.png`**: as capture 13.
42. **`42-units-icons-ready-glow-b-wow-default-retail.png`**: as capture 14.
43. **`43-units-castbar-general-wow-default-retail.png`**: as capture 15.
44. **`44-units-castbar-size-and-position-a-wow-default-retail.png`**: as capture 16.
45. **`45-units-castbar-size-and-position-b-wow-default-retail.png`**: as capture 17.
46. **`46-units-castbar-text-a-wow-default-retail.png`**: as capture 18.
47. **`47-units-castbar-text-b-wow-default-retail.png`**: as capture 19.
48. **`48-units-castbar-interruptible-a-wow-default-retail.png`**: as capture 20.
49. **`49-units-castbar-interruptible-b-wow-default-retail.png`**: as capture 21.
50. **`50-units-castbar-non-interruptible-a-wow-default-retail.png`**: as capture 22.
51. **`51-units-castbar-non-interruptible-b-wow-default-retail.png`**: as capture 23.
52. **`52-units-text-label-general-wow-default-retail.png`**: as capture 24.
53. **`53-units-text-label-placement-wow-default-retail.png`**: as capture 25.
54. **`54-units-text-label-font-wow-default-retail.png`**: as capture 26.
55. **`55-spells-spell-list-wow-default-retail.png`**: as capture 27.
56. **`56-profiles-wow-default-retail.png`**: as capture 28.

**Group 3: every tab under Ka0s Default, on WoW Forever.** A new profile on Forever starts on the WoW Forever skin, so on *the General page > Skin* select **Ka0s Default** first, and untick Ignore settings panel there too. No tab is client-gated (both clients draw the same 390 schema rows); the Spells page names a *Class* where Retail names a *Specialization*.

57. **`57-kickcd-landing-ka0s-default-forever.png`**: as capture 1.
58. **`58-general-master-controls-ka0s-default-forever.png`**: as capture 2.
59. **`59-general-simulator-ka0s-default-forever.png`**: as capture 3.
60. **`60-general-advanced-ka0s-default-forever.png`**: as capture 4.
61. **`61-general-window-ka0s-default-forever.png`**: as capture 5.
62. **`62-general-skin-ka0s-default-forever.png`**: as capture 6.
63. **`63-units-icons-visibility-ka0s-default-forever.png`**: as capture 7.
64. **`64-units-icons-size-and-layout-ka0s-default-forever.png`**: as capture 8.
65. **`65-units-icons-appearance-ka0s-default-forever.png`**: as capture 9.
66. **`66-units-icons-annotations-a-ka0s-default-forever.png`**: as capture 10.
67. **`67-units-icons-annotations-b-ka0s-default-forever.png`**: as capture 11.
68. **`68-units-icons-annotations-c-ka0s-default-forever.png`**: as capture 12.
69. **`69-units-icons-ready-glow-a-ka0s-default-forever.png`**: as capture 13.
70. **`70-units-icons-ready-glow-b-ka0s-default-forever.png`**: as capture 14.
71. **`71-units-castbar-general-ka0s-default-forever.png`**: as capture 15.
72. **`72-units-castbar-size-and-position-a-ka0s-default-forever.png`**: as capture 16.
73. **`73-units-castbar-size-and-position-b-ka0s-default-forever.png`**: as capture 17.
74. **`74-units-castbar-text-a-ka0s-default-forever.png`**: as capture 18.
75. **`75-units-castbar-text-b-ka0s-default-forever.png`**: as capture 19.
76. **`76-units-castbar-interruptible-a-ka0s-default-forever.png`**: as capture 20.
77. **`77-units-castbar-interruptible-b-ka0s-default-forever.png`**: as capture 21.
78. **`78-units-castbar-non-interruptible-a-ka0s-default-forever.png`**: as capture 22.
79. **`79-units-castbar-non-interruptible-b-ka0s-default-forever.png`**: as capture 23.
80. **`80-units-text-label-general-ka0s-default-forever.png`**: as capture 24.
81. **`81-units-text-label-placement-ka0s-default-forever.png`**: as capture 25.
82. **`82-units-text-label-font-ka0s-default-forever.png`**: as capture 26.
83. **`83-spells-spell-list-ka0s-default-forever.png`**: as capture 27, on your own class.
84. **`84-profiles-ka0s-default-forever.png`**: as capture 28.

**Group 4: the states that show hidden or dependent rows** (Retail, Ka0s Default, Ignore settings panel unticked). Set only the row the line names, and put it back afterwards (the page's **Defaults** does it on the review profile):

85. **`85-units-icons-visibility-focus-linked-ka0s-default-retail.png`**: Units page, pick *Focus* in the band's Unit picker (Link to Target ticked, as it ships), *Icons*, *Visibility* tab: the band's two Focus acts, the live strip, Unit visibility and the link note.
86. **`86-units-icons-size-and-layout-focus-linked-ka0s-default-retail.png`**: the same linked Focus, *Icons*, *Size and layout* tab: the two position rows and the link note.
87. **`87-units-castbar-general-focus-linked-ka0s-default-retail.png`**: the same linked Focus, *Cast bar*, *General* tab: the grayed strip and the link note.
88. **`88-units-text-label-general-focus-linked-ka0s-default-retail.png`**: the same linked Focus, *Text label*, *General* tab: Label text and the link note.
89. **`89-units-icons-size-and-layout-focus-unlinked-ka0s-default-retail.png`**: Focus picked, untick **Link to Target** in the band, then *Icons*, *Size and layout* tab (tick Link to Target again afterwards).
90. **`90-units-icons-ready-glow-a-trigger-always-ka0s-default-retail.png`**: Target, *Icons*, *Ready glow*, set **Primary glow trigger** and **Secondary glow trigger** to *Always* (the shipped *Never* grays the style rows), scrolled to the top.
91. **`91-units-icons-ready-glow-a-button-proc-ka0s-default-retail.png`**: as capture 90, then set **Primary glow style** to *Button (rotating rays)* and **Secondary glow style** to *Proc (flipbook)*, scrolled to the top (the Button, Proc and Offset sections).
92. **`92-units-icons-ready-glow-a-autocast-ka0s-default-retail.png`**: as capture 90, then set both glow styles to *Auto cast sparkles*, scrolled to the top (the Auto cast sparkles and Offset sections).
93. **`93-units-icons-annotations-a-text-charges-off-ka0s-default-retail.png`**: Target, *Icons*, *Annotations*, untick **Show cooldown text** and **Show charges**, scrolled to the top.
94. **`94-units-icons-annotations-b-text-charges-off-ka0s-default-retail.png`**: the same state, scrolled to the bottom.
95. **`95-units-icons-appearance-skin-border-off-ka0s-default-retail.png`**: Target, *Icons*, *Appearance*, untick **Use the skin's border** (Border style and Border thickness come alive).
96. **`96-units-castbar-size-and-position-a-free-ka0s-default-retail.png`**: Target, *Cast bar*, *Size and position*, set **Anchor mode** to *Free (drag to move)* (X position and Y position replace the four anchor rows), scrolled to the top.
97. **`97-units-castbar-text-a-castbar-off-ka0s-default-retail.png`**: Target, *Cast bar*, untick **Enable cast bar** on the *General* tab, then open the *Text* tab, scrolled to the top.
98. **`98-units-castbar-text-a-name-time-off-ka0s-default-retail.png`**: Target, *Cast bar*, *Text*, with Enable cast bar on, untick **Show spell name** and **Show cast time**, scrolled to the top.
99. **`99-units-castbar-size-and-position-b-icon-off-ka0s-default-retail.png`**: Target, *Cast bar*, *Size and position*, with **Icon position** at *Off* as it ships, scrolled to the bottom (the Spell icon section).
100. **`100-units-text-label-placement-label-off-ka0s-default-retail.png`**: Target, *Text label*, untick **Show label** on the *General* tab, then open the *Placement* tab.
101. **`101-general-window-fade-off-ka0s-default-retail.png`**: the General page, *Window* tab, untick **Fade windows and displays**.
102. **`102-spells-spell-list-item-ka0s-default-retail.png`**: the Spells page, set **Add type** to *Item* (the band's add box becomes Add an item).
103. **`103-general-master-controls-ignore-panel-on-ka0s-default-retail.png`**: on *the General page > Skin*, tick **Ignore settings panel** again (as it ships), then the *Master controls* tab: the panel in the game's own look, as most players see it.

**Group 5: the panel at its minimum size:**

104. **`104-units-castbar-general-min-size-ka0s-default-retail.png`**: Units page, Target, *Cast bar*, *General* tab (the longest labels, *Hold after a cast ends (seconds, 0 = hide at once)*), with Ignore settings panel unticked. Drag the settings window to its smallest if your client lets you resize it; if it does not, take it at the largest UI scale you play at (System > Graphics > UI Scale), and say which in the file's note to the review.

**No personal data:** hide the chat frame before the first shot, and switch to a profile with no character name in it (the Profiles page shows the active profile's name, often *Name - Realm*). A capture that shows a character name, realm, guild, chat or a whisper is refused at review and asked for again.

**Where they go:** WoW saves screenshots in its `Screenshots` folder. Drop each in `/mnt/d/Profile/Users/Tushar/Documents/GIT/KickCD/docs/settings-review/2026-12-25/captures/`, renamed to its file name, or keeping WoW's name with its checklist number in front (`04-WoWScrnShot_122426_201511.png` is capture 4).

**Then run:** `/dev-copilot:wow-settings-review review KickCD`

## Row inventory

The page's draw order, one row per schema row, Target's rows (Focus's `units.focus.*` rows draw the
same, and the band draws both units' *Enable this unit* and Focus's *Link to Target*). The tab strip is
partitioned by `group` in declaration order (TOC order of the settings files: `General.lua`, `Icons.lua`,
`Castbar.lua`, `Label.lua`); a section heading is drawn where `subgroup` changes. *Composed by* names the
library composer whose words a row keeps (options-ui-§21, §32); *host SkinRow* is the host's
hand-written *Use the skin's ...* companion, passed to a composer as `extra`. Pages with no schema rows:
the landing page (the library's `BuildLandingPage`), **Spells** (a hand-drawn host editor: the
Specialization or, on Forever, Class picker and the Add type / Add a spell box in the chrome band, the
one-tab *Spell list* strip and the pooled reorder list) and **Profiles** (AceDBOptions, drawn whole).
The General page has no *Keybindings* tab: KickCD ships no `Bindings.xml` (options-ui-§20 does not
apply).

| # | Page | Tab (`group`) | Section (`subgroup`) | Path | Type | Label | Tooltip | Default (AceDB) | min / max / step | disabledIf / shownWhen | Composed by |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | General | Master controls |  | `enabled` | bool | Enable KickCD | Turn the addon off without unloading it. | true |  |  | OptionsComposeMaster (§15) |
| 2 | General | Master controls |  | `visibility` | string | General visibility | When KickCD's displays (icon grids, cast bars and labels) are shown. A unit's own Unit visibility (Units > Icons > Visibility) can override it. Enable KickCD still wins: off hides everything. | target_casting_interruptible |  |  | OptionsComposeMaster (§15) |
| 3 | General | Master controls |  | `scale` | number | Master scale | Scales the whole addon's display. | 1 | 0.5 / 2 / 0.05 |  | OptionsComposeMaster (§15) |
| 4 | General | Master controls |  | `alpha` | number | Master opacity | Opacity of the whole addon's display. | 1 | 0 / 1 / 0.05 |  | OptionsComposeMaster (§15) |
| 5 | General | Master controls |  | `locked` | bool | Lock frame | Stop the frame being dragged. While it is unlocked the display shows placeholder content, or your own content, so it can be seen and placed; this is the addon's test mode. | false |  |  | OptionsComposeMaster (§15) |
| 6 | General | Master controls |  | `state.sim` | bool | Sim mode | Run the addon's simulation, the same as its sim slash command, so the display plays scripted data. Untick it to stop the simulation. Session state: a reload ends it. | session |  |  | OptionsComposeMaster (§15) |
| 7 | General | Master controls |  | `state.debugConsole` | bool | Debug console | Show this session's developer log window. | session |  |  | OptionsComposeMaster (§15) |
| 8 | General | Master controls |  | `global.minimap.shown` | bool | Minimap button | Show this addon's button on the minimap. | true (global) |  |  | OptionsComposeMaster (§15) |
| 9 | General | (Units page band; `Units`, skipRender) |  | `units.target.enabled` | bool | Enable this unit | Track this unit: its icon grid, cast bar and label. Off hides all three. | true |  |  | host (band act) |
| 10 | General | (Units page band; `Units`, skipRender) |  | `units.focus.enabled` | bool | Enable this unit | Track this unit: its icon grid, cast bar and label. Off hides all three. | true |  |  | host (band act) |
| 11 | General | (Units page band; `Units`, skipRender) |  | `units.focus.link` | bool | Link to Target | Focus mirrors Target's icon grid, cast bar and label appearance. Untick to give Focus its own. | true |  |  | host (band act) |
| 12 | General | Simulator |  | `sim.stepDelay` | number | Simulation step delay (seconds) | Paces /kcd sim: how many seconds the simulator waits between steps as it plays. A change takes effect from the next step. | 1 | 0.5 / 10 / 0.5 |  | host |
| 13 | General | Advanced |  | `general.strata` | string | Frame strata | The layer this frame draws in. Background and Low draw under most of the interface, Medium is the default for displays, and High draws over other windows, in the same layer as the game's Settings window. Sets the icon grids, cast bars and labels together. Default: Medium. | MEDIUM |  |  | host |
| 14 | General | Window |  | `general.fade` | bool | Fade windows and displays | Fade this addon's windows and displays in when they open and out when they close, instead of showing and hiding them at once. | true |  |  | FadeRows (§24) |
| 15 | General | Window |  | `general.fadeIn` | number | Fade-in duration (s) | How long a window or display takes to fade in, in seconds. 0 shows it at once. | 0.2 | 0 / 1 / 0.05 | disabledIf (predicate) | FadeRows (§24) |
| 16 | General | Window |  | `general.fadeOut` | number | Fade-out duration (s) | How long a window or display takes to fade out, in seconds. 0 hides it at once. | 0.2 | 0 / 1 / 0.05 | disabledIf (predicate) | FadeRows (§24) |
| 17 | General | Skin (`Appearance`) |  | `skin.source` | string | Skin source | Where this addon's look comes from: the Ka0s skin chosen below, or EllesmereUI. | ka0s |  |  | AppearanceTab (skinning-§3) |
| 18 | General | Skin (`Appearance`) |  | `skin.skin` | string | Skin | The Ka0s skin this addon wears. Changes the icon grids, cast bars, labels and settings pages right away. | ka0s |  |  | AppearanceTab (skinning-§3) |
| 19 | General | Skin (`Appearance`) |  | `skin.ignorePanel` | bool | Ignore settings panel | Keep this addon's settings panel in the game's own look. The rest still wears the skin. | true |  |  | AppearanceTab (skinning-§3) |
| 20 | General | Skin (`Appearance`) |  | `skin.ignoreFonts` | bool | Ignore fonts | Keep every font in this addon as the game draws it. The skin still colors the text. | false |  |  | AppearanceTab (skinning-§3) |
| 21 | General | Skin (`Appearance`) |  | `skin.font` | string | Font | The font this addon's text uses, over the skin's own. Empty keeps the skin's. | "" |  |  | AppearanceTab (skinning-§3) |
| 22 | General | Skin (`Appearance`) |  | `skin.texture` | string | Texture | The texture this addon's bars use, over the skin's own. Empty keeps the skin's. | "" |  |  | AppearanceTab (skinning-§3) |
| 23 | General | Skin (`Appearance`) |  | `skin.outline` | string | Font outline | Where the skin outlines this addon's text: all of it, its HUD text only, or nowhere. | hud |  |  | AppearanceTab (skinning-§3) |
| 24 | General | Skin (`Appearance`) |  | `skin.pickerSeen` | bool | Skin picker seen | Whether the first-run skin picker was closed on this profile. | false |  |  | AppearanceTab (skinning-§3) |
| 25 | Units > Icons | Visibility |  | `units.target.visibility` | string | Unit visibility | When this unit's displays (its icon grid, cast bar and label) are shown. Same as General visibility follows General visibility on the General page > Master controls. Enable KickCD still wins. Default: Same as General visibility. | general |  |  | host |
| 26 | Units > Icons | Size and layout | Size | `units.target.icons.primarySize` | number | Primary size (px) | Pixel size of the primary interrupt icon. | 64 | 24 / 96 / 2 |  | host |
| 27 | Units > Icons | Size and layout | Size | `units.target.icons.secondarySize` | number | Secondary size (fraction of primary) | Secondary icon size as a fraction of the primary. | 0.5 | 0.4 / 1 / 0.05 |  | host |
| 28 | Units > Icons | Size and layout | Size | `units.target.icons.gap` | number | Gap (px) | Pixel gap between adjacent icons. | 0 | 0 / 24 / 1 |  | host |
| 29 | Units > Icons | Size and layout | Size | `units.target.icons.zoom` | number | Icon zoom | Crop the inner area of each icon (0.08 = the standard crop that trims the Blizzard border, 0.25 = aggressive crop). | 0.1 | 0.08 / 0.25 / 0.01 |  | host |
| 30 | Units > Icons | Size and layout | Secondary block | `units.target.icons.anchor` | string | Primary icon anchor point | Side and alignment of the primary icon the secondary block attaches to. | RIGHT_MIDDLE |  |  | host |
| 31 | Units > Icons | Size and layout | Secondary block | `units.target.icons.secondaryGrow` | string | Growth direction | Fill order inside the secondary block. The first axis is the within-line direction; the second axis picks which way the next row/column wraps. | down_right |  |  | host |
| 32 | Units > Icons | Size and layout | Secondary block | `units.target.icons.secondaryRows` | number | Rows | Vertical extent of the secondary block — number of horizontal lines stacked up/down. | 2 | 1 / 6 / 1 |  | host |
| 33 | Units > Icons | Size and layout | Secondary block | `units.target.icons.secondaryCols` | number | Columns | Horizontal extent of the secondary block — number of vertical lines arranged left/right. | 3 | 1 / 12 / 1 |  | host |
| 34 | Units > Icons | Size and layout | Secondary block | `units.target.icons.secondaryOffsetX` | number | X offset (px) | Horizontal pixel shift applied to the secondary block (positive = right, negative = left). | 0 | -100 / 100 / 1 |  | host |
| 35 | Units > Icons | Size and layout | Secondary block | `units.target.icons.secondaryOffsetY` | number | Y offset (px, positive = down) | Vertical pixel shift applied to the secondary block (positive = down, negative = up). | 0 | -100 / 100 / 1 |  | host |
| 36 | Units > Icons | Size and layout | Position | `units.target.anchors.icons.x` | number | X position (px) | Where the icon grid sits, in pixels from its anchor point on the screen (positive = right). Dragging the grid sets it too, and Reset position puts it back. Default: 0 px. | 0 | -2000 / 2000 / 1 |  | host |
| 37 | Units > Icons | Size and layout | Position | `units.target.anchors.icons.y` | number | Y position (px) | Where the icon grid sits, in pixels from its anchor point on the screen (positive = up). Dragging the grid sets it too, and Reset position puts it back. Default: 120 px. | 120 | -2000 / 2000 / 1 |  | host |
| 38 | Units > Icons | Appearance | States | `units.target.icons.readyAlpha` | number | Ready opacity | Icon alpha when the spell is off cooldown. | 1 | 0 / 1 / 0.05 |  | host |
| 39 | Units > Icons | Appearance | States | `units.target.icons.cooldownAlpha` | number | Cooldown opacity | Icon alpha while the spell is on cooldown. | 0.25 | 0 / 1 / 0.05 |  | host |
| 40 | Units > Icons | Appearance | States | `units.target.icons.cooldownTint` | color | Cooldown tint | The cooldown tint. Not read while Use class color is on, except for its opacity, which always applies. | 1, 0.4, 0.4, 1 |  |  | ColorPair (§17) |
| 41 | Units > Icons | Appearance | States | `units.target.icons.useClassColorCooldownTint` | bool | Use class color | Take this color from the class color instead of the swatch beside it. | false |  |  | ColorPair (§17) |
| 42 | Units > Icons | Appearance | States | `units.target.icons.suppressGCDSwipe` | bool | Suppress GCD swipe and text | Hide the cooldown swipe and countdown text during the global cooldown period (1.6 seconds remaining or less). The icon body still returns to its ready opacity and tint regardless of this setting. | true |  |  | host |
| 43 | Units > Icons | Appearance | States | `units.target.icons.showCooldownSwipe` | bool | Show cooldown swipe | Show the radial swipe over an icon while its spell is on cooldown or recharging. While it is off, the cooldown opacity, tint and text still show the cooldown. Default: on. | true |  |  | host |
| 44 | Units > Icons | Appearance | States | `units.target.icons.dimTextWithIcon` | bool | Dim text with the icon | Dim the countdown and the charges number along with the icon while its spell is on cooldown. Off: the text stays at full opacity over a dimmed icon. Default: on. | true |  |  | host |
| 45 | Units > Icons | Appearance | Border | `units.target.icons.borderShow` | bool | Show border | Draw a border around this element. | true |  |  | BorderGroup (§16) |
| 46 | Units > Icons | Appearance | Border | `units.target.icons.borderTexture` | string | Border style | The border texture. | Blizzard Tooltip |  | disabledIf icons.borderTextureFromSkin | BorderGroup (§16) |
| 47 | Units > Icons | Appearance | Border | `units.target.icons.borderSize` | number | Border thickness (px) | Border edge width, in pixels. | 2 | 0 / 16 / 1 | disabledIf icons.borderTextureFromSkin | BorderGroup (§16) |
| 48 | Units > Icons | Appearance | Border | `units.target.icons.borderColor` | color | Border color | The color the border is drawn in. Not read while Use class color is on, except for its opacity, which always applies. | 0, 0, 0, 1 |  |  | BorderGroup (§16) |
| 49 | Units > Icons | Appearance | Border | `units.target.icons.useClassColorBorder` | bool | Use class color | Draw this border in the class color instead of the swatch beside it. | false |  |  | BorderGroup (§16) |
| 50 | Units > Icons | Appearance | Border | `units.target.icons.borderTextureFromSkin` | bool | Use the skin's border | Draw this border in the skin's icon border style and thickness. The border style and thickness pickers are not read while this is on. | true |  |  | BorderGroup (§16) |
| 51 | Units > Icons | Appearance | Border | `units.target.icons.borderColorFromSkin` | bool | Use the skin's color | Draw this in the skin's look. Border color is not read while this is on. | true |  |  | host SkinRow (composer `extra`) |
| 52 | Units > Icons | Annotations | Cooldown text | `units.target.icons.showCooldownText` | bool | Show cooldown text | Render numeric seconds remaining on each icon. | true |  |  | host |
| 53 | Units > Icons | Annotations | Cooldown text | `units.target.icons.cooldownTextFont` | string | Font | The face this text is drawn in. | Ka0s Prototype |  | disabledIf icons.cooldownTextFontFromSkin | FontGroup (§16) |
| 54 | Units > Icons | Annotations | Cooldown text | `units.target.icons.cooldownTextSize` | number | Font size | Height of the text, in points. | 14 | 6 / 32 / 1 |  | FontGroup (§16) |
| 55 | Units > Icons | Annotations | Cooldown text | `units.target.icons.cooldownTextColor` | color | Font color | The color the text is drawn in. Not read while Use class color is on, except for its opacity, which always applies. | 1, 1, 1, 1 |  |  | FontGroup (§16) |
| 56 | Units > Icons | Annotations | Cooldown text | `units.target.icons.useClassColorCooldownText` | bool | Use class color | Draw this text in the class color instead of the swatch beside it. | false |  |  | FontGroup (§16) |
| 57 | Units > Icons | Annotations | Cooldown text | `units.target.icons.cooldownTextFlags` | string | Font flags | Outline and monochrome rendering. From skin follows Font outline on the General page > Skin; any other choice is drawn as picked. | @skin |  |  | FontGroup (§16) |
| 58 | Units > Icons | Annotations | Cooldown text | `units.target.icons.cooldownTextShadow` | bool | Font shadow | Draw a soft shadow behind the text, for legibility over bright art. | false |  | disabledIf icons.cooldownTextShadowFromSkin | FontGroup (§16) |
| 59 | Units > Icons | Annotations | Cooldown text | `units.target.icons.cooldownTextFontFromSkin` | bool | Use the skin's font | Draw this text in the skin's font. The font picker is not read while this is on. The skin and its font are set on the General page > Skin. | true |  |  | FontGroup (§16) |
| 60 | Units > Icons | Annotations | Cooldown text | `units.target.icons.cooldownTextColorFromSkin` | bool | Use the skin's color | Draw this in the skin's look. Font color is not read while this is on. | true |  |  | host SkinRow (composer `extra`) |
| 61 | Units > Icons | Annotations | Cooldown text | `units.target.icons.cooldownTextShadowFromSkin` | bool | Use the skin's shadow | Draw this in the skin's look. Font shadow is not read while this is on. | true |  |  | host SkinRow (composer `extra`) |
| 62 | Units > Icons | Annotations | Cooldown text | `units.target.icons.cooldownTextOffsetX` | number | Cooldown text X offset (px) | Horizontal offset of the countdown from the icon's center, in pixels (positive = right). Default: 0 px. Needs Show cooldown text. | 0 | -32 / 32 / 1 | disabledIf (predicate) | host |
| 63 | Units > Icons | Annotations | Cooldown text | `units.target.icons.cooldownTextOffsetY` | number | Cooldown text Y offset (px) | Vertical offset of the countdown from the icon's center, in pixels (positive = up). Default: 0 px. Needs Show cooldown text. | 0 | -32 / 32 / 1 | disabledIf (predicate) | host |
| 64 | Units > Icons | Annotations | Charges | `units.target.icons.showCharges` | bool | Show charges | Render a charges badge for spells with charges. | true |  |  | host |
| 65 | Units > Icons | Annotations | Charges | `units.target.icons.showItemCount` | bool | Show item count | Show how many of the item you carry in the charges badge, on an item's icon. Default: off. Needs Show charges. | false |  | disabledIf (predicate) | host |
| 66 | Units > Icons | Annotations | Charges | `units.target.icons.chargesAnchor` | string | Charges anchor point | The point of the icon the charges badge is pinned to. The two offsets measure from it and are not mirrored, so the default -2, 2 is an inset only at Bottom right: at another point, set them to suit. Default: Bottom right. Needs Show charges. | BOTTOMRIGHT |  | disabledIf (predicate) | host |
| 67 | Units > Icons | Annotations | Charges | `units.target.icons.chargesOffsetX` | number | Charges X offset (px) | Horizontal pixel shift of the charges badge from its anchor point (positive = right). | -2 | -32 / 32 / 1 |  | host |
| 68 | Units > Icons | Annotations | Charges | `units.target.icons.chargesOffsetY` | number | Charges Y offset (px) | Vertical pixel shift of the charges badge from its anchor point (positive = up). | 2 | -32 / 32 / 1 |  | host |
| 69 | Units > Icons | Annotations | Charges font | `units.target.icons.chargesFont` | string | Font | The face this text is drawn in. Needs Show charges. | Ka0s Prototype |  | disabledIf icons.chargesFontFromSkin | FontGroup (§16) |
| 70 | Units > Icons | Annotations | Charges font | `units.target.icons.chargesSize` | number | Font size | Height of the text, in points. Needs Show charges. | 14 | 6 / 32 / 1 |  | FontGroup (§16) |
| 71 | Units > Icons | Annotations | Charges font | `units.target.icons.chargesColor` | color | Font color | The color the text is drawn in. Not read while Use class color is on, except for its opacity, which always applies. Needs Show charges. | 1, 1, 1, 1 |  |  | FontGroup (§16) |
| 72 | Units > Icons | Annotations | Charges font | `units.target.icons.useClassColorCharges` | bool | Use class color | Draw this text in the class color instead of the swatch beside it. Needs Show charges. | false |  |  | FontGroup (§16) |
| 73 | Units > Icons | Annotations | Charges font | `units.target.icons.chargesFlags` | string | Font flags | Outline and monochrome rendering. From skin follows Font outline on the General page > Skin; any other choice is drawn as picked. Needs Show charges. | @skin |  |  | FontGroup (§16) |
| 74 | Units > Icons | Annotations | Charges font | `units.target.icons.chargesShadow` | bool | Font shadow | Draw a soft shadow behind the text, for legibility over bright art. Needs Show charges. | false |  | disabledIf icons.chargesShadowFromSkin | FontGroup (§16) |
| 75 | Units > Icons | Annotations | Charges font | `units.target.icons.chargesFontFromSkin` | bool | Use the skin's font | Draw this text in the skin's font. The font picker is not read while this is on. The skin and its font are set on the General page > Skin. Needs Show charges. | true |  |  | FontGroup (§16) |
| 76 | Units > Icons | Annotations | Charges font | `units.target.icons.chargesColorFromSkin` | bool | Use the skin's color | Draw this in the skin's look. Font color is not read while this is on. | true |  |  | host SkinRow (composer `extra`) |
| 77 | Units > Icons | Annotations | Charges font | `units.target.icons.chargesShadowFromSkin` | bool | Use the skin's shadow | Draw this in the skin's look. Font shadow is not read while this is on. | true |  |  | host SkinRow (composer `extra`) |
| 78 | Units > Icons | Annotations | Tooltip | `units.target.icons.showTooltip` | bool | Show tooltip on hover | Show the in-game spell tooltip when hovering over an icon. Only active while the grid is locked — unlock to drag. | false |  |  | host |
| 79 | Units > Icons | Ready glow | Effect | `units.target.icons.primaryGlowTrigger` | string | Primary glow trigger | When to show the glow on the primary icon. | never |  |  | host |
| 80 | Units > Icons | Ready glow | Effect | `units.target.icons.secondaryGlowTrigger` | string | Secondary glow trigger | When to show the glow on secondary icons. | never |  |  | host |
| 81 | Units > Icons | Ready glow | Effect | `units.target.icons.primaryGlowType` | string | Primary glow style | Visual style of the primary-icon glow. Inert when the trigger is set to Never. | pixel |  | disabledIf (predicate) | host |
| 82 | Units > Icons | Ready glow | Effect | `units.target.icons.secondaryGlowType` | string | Secondary glow style | Visual style of secondary-icon glow. Inert when the trigger is set to Never. | pixel |  | disabledIf (predicate) | host |
| 83 | Units > Icons | Ready glow | Effect | `units.target.icons.primaryGlowColor` | color | Primary glow color | The primary glow color. Not read while Use class color is on, except for its opacity, which always applies. | 1, 1, 0, 1 |  |  | ColorPair (§17) |
| 84 | Units > Icons | Ready glow | Effect | `units.target.icons.useClassColorPrimaryGlowColor` | bool | Use class color | Take this color from the class color instead of the swatch beside it. | false |  |  | ColorPair (§17) |
| 85 | Units > Icons | Ready glow | Effect | `units.target.icons.primaryGlowColorFromSkin` | bool | Use the skin's color | Draw this in the skin's look. Primary glow color is not read while this is on. | true |  |  | host SkinRow (composer `extra`) |
| 86 | Units > Icons | Ready glow | Effect | `units.target.icons.secondaryGlowColor` | color | Secondary glow color | The secondary glow color. Not read while Use class color is on, except for its opacity, which always applies. | 1, 1, 0, 1 |  |  | ColorPair (§17) |
| 87 | Units > Icons | Ready glow | Effect | `units.target.icons.useClassColorSecondaryGlowColor` | bool | Use class color | Take this color from the class color instead of the swatch beside it. | false |  |  | ColorPair (§17) |
| 88 | Units > Icons | Ready glow | Effect | `units.target.icons.secondaryGlowColorFromSkin` | bool | Use the skin's color | Draw this in the skin's look. Secondary glow color is not read while this is on. | true |  |  | host SkinRow (composer `extra`) |
| 89 | Units > Icons | Ready glow | Button (rotating rays) | `units.target.icons.primaryGlowButtonFrequency` | number | Primary frequency | How fast the rays turn. Higher is faster. Button style only. | 0.25 | 0.05 / 2 / 0.05 | disabledIf (predicate); shownWhen icons.primaryGlowType = button or icons.secondaryGlowType = button | host |
| 90 | Units > Icons | Ready glow | Button (rotating rays) | `units.target.icons.secondaryGlowButtonFrequency` | number | Secondary frequency | How fast the rays turn. Higher is faster. Button style only. | 0.25 | 0.05 / 2 / 0.05 | disabledIf (predicate); shownWhen icons.primaryGlowType = button or icons.secondaryGlowType = button | host |
| 91 | Units > Icons | Ready glow | Proc (flipbook) | `units.target.icons.primaryGlowProcDuration` | number | Primary duration (seconds) | Seconds one loop of the flipbook takes. Proc style only. | 1 | 0.25 / 3 / 0.25 | disabledIf (predicate); shownWhen icons.primaryGlowType = proc or icons.secondaryGlowType = proc | host |
| 92 | Units > Icons | Ready glow | Proc (flipbook) | `units.target.icons.secondaryGlowProcDuration` | number | Secondary duration (seconds) | Seconds one loop of the flipbook takes. Proc style only. | 1 | 0.25 / 3 / 0.25 | disabledIf (predicate); shownWhen icons.primaryGlowType = proc or icons.secondaryGlowType = proc | host |
| 93 | Units > Icons | Ready glow | Proc (flipbook) | `units.target.icons.primaryGlowProcStartAnim` | bool | Primary start animation | Play the burst that opens the proc glow when it starts. Proc style only. | true |  | disabledIf (predicate); shownWhen icons.primaryGlowType = proc or icons.secondaryGlowType = proc | host |
| 94 | Units > Icons | Ready glow | Proc (flipbook) | `units.target.icons.secondaryGlowProcStartAnim` | bool | Secondary start animation | Play the burst that opens the proc glow when it starts. Proc style only. | true |  | disabledIf (predicate); shownWhen icons.primaryGlowType = proc or icons.secondaryGlowType = proc | host |
| 95 | Units > Icons | Ready glow | Pixel border | `units.target.icons.primaryGlowPixelLines` | number | Primary lines | Number of lines running around the icon. Pixel style only. | 8 | 1 / 20 / 1 | disabledIf (predicate); shownWhen icons.primaryGlowType = pixel or icons.secondaryGlowType = pixel | host |
| 96 | Units > Icons | Ready glow | Pixel border | `units.target.icons.secondaryGlowPixelLines` | number | Secondary lines | Number of lines running around the icon. Pixel style only. | 8 | 1 / 20 / 1 | disabledIf (predicate); shownWhen icons.primaryGlowType = pixel or icons.secondaryGlowType = pixel | host |
| 97 | Units > Icons | Ready glow | Pixel border | `units.target.icons.primaryGlowPixelFrequency` | number | Primary frequency | How fast the lines run around the icon. Higher is faster. Pixel style only. | 0.25 | 0.05 / 2 / 0.05 | disabledIf (predicate); shownWhen icons.primaryGlowType = pixel or icons.secondaryGlowType = pixel | host |
| 98 | Units > Icons | Ready glow | Pixel border | `units.target.icons.secondaryGlowPixelFrequency` | number | Secondary frequency | How fast the lines run around the icon. Higher is faster. Pixel style only. | 0.25 | 0.05 / 2 / 0.05 | disabledIf (predicate); shownWhen icons.primaryGlowType = pixel or icons.secondaryGlowType = pixel | host |
| 99 | Units > Icons | Ready glow | Pixel border | `units.target.icons.primaryGlowPixelLength` | number | Primary line length (0 = automatic) | Length of each line in pixels. 0 sizes the lines from the icon. Pixel style only. | 0 | 0 / 20 / 1 | disabledIf (predicate); shownWhen icons.primaryGlowType = pixel or icons.secondaryGlowType = pixel | host |
| 100 | Units > Icons | Ready glow | Pixel border | `units.target.icons.secondaryGlowPixelLength` | number | Secondary line length (0 = automatic) | Length of each line in pixels. 0 sizes the lines from the icon. Pixel style only. | 0 | 0 / 20 / 1 | disabledIf (predicate); shownWhen icons.primaryGlowType = pixel or icons.secondaryGlowType = pixel | host |
| 101 | Units > Icons | Ready glow | Pixel border | `units.target.icons.primaryGlowPixelThickness` | number | Primary thickness (px) | Thickness of each line in pixels. Pixel style only. | 1 | 1 / 6 / 1 | disabledIf (predicate); shownWhen icons.primaryGlowType = pixel or icons.secondaryGlowType = pixel | host |
| 102 | Units > Icons | Ready glow | Pixel border | `units.target.icons.secondaryGlowPixelThickness` | number | Secondary thickness (px) | Thickness of each line in pixels. Pixel style only. | 1 | 1 / 6 / 1 | disabledIf (predicate); shownWhen icons.primaryGlowType = pixel or icons.secondaryGlowType = pixel | host |
| 103 | Units > Icons | Ready glow | Pixel border | `units.target.icons.primaryGlowPixelBorder` | bool | Primary dark border | Draw a dark border inside the lines. Pixel style only. | true |  | disabledIf (predicate); shownWhen icons.primaryGlowType = pixel or icons.secondaryGlowType = pixel | host |
| 104 | Units > Icons | Ready glow | Pixel border | `units.target.icons.secondaryGlowPixelBorder` | bool | Secondary dark border | Draw a dark border inside the lines. Pixel style only. | true |  | disabledIf (predicate); shownWhen icons.primaryGlowType = pixel or icons.secondaryGlowType = pixel | host |
| 105 | Units > Icons | Ready glow | Auto cast sparkles | `units.target.icons.primaryGlowAutocastParticles` | number | Primary particles | Number of sparkles in each ring. Auto cast style only. | 4 | 1 / 12 / 1 | disabledIf (predicate); shownWhen icons.primaryGlowType = autocast or icons.secondaryGlowType = autocast | host |
| 106 | Units > Icons | Ready glow | Auto cast sparkles | `units.target.icons.secondaryGlowAutocastParticles` | number | Secondary particles | Number of sparkles in each ring. Auto cast style only. | 4 | 1 / 12 / 1 | disabledIf (predicate); shownWhen icons.primaryGlowType = autocast or icons.secondaryGlowType = autocast | host |
| 107 | Units > Icons | Ready glow | Auto cast sparkles | `units.target.icons.primaryGlowAutocastFrequency` | number | Primary frequency | How fast the sparkles circle the icon. Higher is faster. Auto cast style only. | 0.125 | 0.05 / 2 / 0.05 | disabledIf (predicate); shownWhen icons.primaryGlowType = autocast or icons.secondaryGlowType = autocast | host |
| 108 | Units > Icons | Ready glow | Auto cast sparkles | `units.target.icons.secondaryGlowAutocastFrequency` | number | Secondary frequency | How fast the sparkles circle the icon. Higher is faster. Auto cast style only. | 0.125 | 0.05 / 2 / 0.05 | disabledIf (predicate); shownWhen icons.primaryGlowType = autocast or icons.secondaryGlowType = autocast | host |
| 109 | Units > Icons | Ready glow | Auto cast sparkles | `units.target.icons.primaryGlowAutocastScale` | number | Primary scale | Size of the sparkles. Auto cast style only. | 1 | 0.5 / 3 / 0.1 | disabledIf (predicate); shownWhen icons.primaryGlowType = autocast or icons.secondaryGlowType = autocast | host |
| 110 | Units > Icons | Ready glow | Auto cast sparkles | `units.target.icons.secondaryGlowAutocastScale` | number | Secondary scale | Size of the sparkles. Auto cast style only. | 1 | 0.5 / 3 / 0.1 | disabledIf (predicate); shownWhen icons.primaryGlowType = autocast or icons.secondaryGlowType = autocast | host |
| 111 | Units > Icons | Ready glow | Offset | `units.target.icons.primaryGlowXOffset` | number | Primary X offset (px) | How far the glow reaches past the icon's sides, in pixels. Pixel, Proc and Auto cast styles. | 0 | -10 / 10 / 1 | disabledIf (predicate); shownWhen icons.primaryGlowType = proc/pixel/autocast or icons.secondaryGlowType = proc/pixel/autocast | host |
| 112 | Units > Icons | Ready glow | Offset | `units.target.icons.secondaryGlowXOffset` | number | Secondary X offset (px) | How far the glow reaches past the icon's sides, in pixels. Pixel, Proc and Auto cast styles. | 0 | -10 / 10 / 1 | disabledIf (predicate); shownWhen icons.primaryGlowType = proc/pixel/autocast or icons.secondaryGlowType = proc/pixel/autocast | host |
| 113 | Units > Icons | Ready glow | Offset | `units.target.icons.primaryGlowYOffset` | number | Primary Y offset (px) | How far the glow reaches past the icon's top and bottom, in pixels. Pixel, Proc and Auto cast styles. | 0 | -10 / 10 / 1 | disabledIf (predicate); shownWhen icons.primaryGlowType = proc/pixel/autocast or icons.secondaryGlowType = proc/pixel/autocast | host |
| 114 | Units > Icons | Ready glow | Offset | `units.target.icons.secondaryGlowYOffset` | number | Secondary Y offset (px) | How far the glow reaches past the icon's top and bottom, in pixels. Pixel, Proc and Auto cast styles. | 0 | -10 / 10 / 1 | disabledIf (predicate); shownWhen icons.primaryGlowType = proc/pixel/autocast or icons.secondaryGlowType = proc/pixel/autocast | host |
| 115 | Units > Cast bar | General |  | `units.target.castbar.enabled` | bool | Enable cast bar | Show this unit's cast bar. | true |  |  | host |
| 116 | Units > Cast bar | General |  | `units.target.castbar.orientation` | string | Orientation | Horizontal: bar stretches across width. Vertical: bar runs up/down. Needs Enable cast bar. | HORIZONTAL |  |  | host |
| 117 | Units > Cast bar | General |  | `units.target.castbar.growDirection` | string | Growth direction | Which side the cast bar fills toward. Options change with Orientation: horizontal gives Right / Left, vertical gives Up / Down. Needs Enable cast bar. | RIGHT |  |  | host |
| 118 | Units > Cast bar | General |  | `units.target.castbar.showSpark` | bool | Show spark | Render the leading-edge spark on the bar. Needs Enable cast bar. | true |  |  | host |
| 119 | Units > Cast bar | General |  | `units.target.castbar.holdAfterEnd` | number | Hold after a cast ends (seconds, 0 = hide at once) | How long the bar stays, frozen where it stopped, after a cast finishes, fails or is interrupted. A new cast replaces it at once, and a target or focus change still hides it at once. Default: 0 seconds. Needs Enable cast bar. | 0 | 0 / 3 / 0.1 |  | host |
| 120 | Units > Cast bar | Size and position | Size | `units.target.castbar.autoSize` | bool | Auto-size to icon grid | When on, a horizontal bar's width matches the icon grid's width and a vertical bar's height matches the icon grid's height. The orthogonal dimension stays as configured below. Needs Enable cast bar (Cast bar > General). | true |  |  | host |
| 121 | Units > Cast bar | Size and position | Size | `units.target.castbar.width` | number | Cast bar width (px) | Cast bar width in pixels. Overridden by Auto-size to icon grid while the bar is horizontal. Needs Enable cast bar (Cast bar > General). | 250 | 100 / 500 / 5 |  | host |
| 122 | Units > Cast bar | Size and position | Size | `units.target.castbar.height` | number | Cast bar height (px) | Cast bar height in pixels. Overridden by Auto-size to icon grid while the bar is vertical. Needs Enable cast bar (Cast bar > General). | 24 | 10 / 60 / 1 |  | host |
| 123 | Units > Cast bar | Size and position | Size | `units.target.castbar.scale` | number | Cast bar scale | Scales this unit's cast bar. Master scale does not reach the cast bar. Default: 1.0. Needs Enable cast bar (Cast bar > General). | 1 | 0.5 / 2 / 0.05 |  | host |
| 124 | Units > Cast bar | Size and position | Size | `units.target.castbar.alpha` | number | Cast bar opacity | Opacity of this unit's whole cast bar. The interruptible and non-interruptible states keep their own Bar opacity inside it. Default: 100%. Needs Enable cast bar (Cast bar > General). | 1 | 0 / 1 / 0.05 |  | host |
| 125 | Units > Cast bar | Size and position | Position | `units.target.castbar.anchorMode` | string | Anchor mode | Free: drag the bar anywhere. Anchored to primary icon: the bar follows the icon grid's primary icon at the configured anchor points and offsets. Needs Enable cast bar (Cast bar > General). | PRIMARY |  |  | host |
| 126 | Units > Cast bar | Size and position | Position | `units.target.castbar.anchorPoint` | string | Anchor on primary icon | Which point on the primary icon the cast bar attaches to (only used when Anchor mode is set to Anchored to primary icon). Needs Enable cast bar (Cast bar > General). | BOTTOM_LEFT |  | shownWhen castbar.anchorMode = PRIMARY | host |
| 127 | Units > Cast bar | Size and position | Position | `units.target.castbar.castbarPoint` | string | Anchor on cast bar | Which point on the cast bar attaches to the primary icon (only used when Anchor mode is set to Anchored to primary icon). Needs Enable cast bar (Cast bar > General). | TOP_LEFT |  | shownWhen castbar.anchorMode = PRIMARY | host |
| 128 | Units > Cast bar | Size and position | Position | `units.target.castbar.anchorOffsetX` | number | X offset (px) | Horizontal pixel offset between the cast bar's anchor point and the icon's anchor point (positive = right). Needs Enable cast bar (Cast bar > General). | 0 | -200 / 200 / 1 | shownWhen castbar.anchorMode = PRIMARY | host |
| 129 | Units > Cast bar | Size and position | Position | `units.target.castbar.anchorOffsetY` | number | Y offset (px) | Vertical pixel offset between the cast bar's anchor point and the icon's anchor point (positive = up). Needs Enable cast bar (Cast bar > General). | -1 | -200 / 200 / 1 | shownWhen castbar.anchorMode = PRIMARY | host |
| 130 | Units > Cast bar | Size and position | Position | `units.target.anchors.castbar.x` | number | X position (px) | Where the cast bar sits while Anchor mode is Free, in pixels from its anchor point on the screen (positive = right). Dragging the bar sets it too. Default: 0 px. Needs Enable cast bar (Cast bar > General). | 0 | -2000 / 2000 / 1 | shownWhen castbar.anchorMode = FREE | host |
| 131 | Units > Cast bar | Size and position | Position | `units.target.anchors.castbar.y` | number | Y position (px) | Where the cast bar sits while Anchor mode is Free, in pixels from its anchor point on the screen (positive = up). Dragging the bar sets it too. Default: 120 px. Needs Enable cast bar (Cast bar > General). | 120 | -2000 / 2000 / 1 | shownWhen castbar.anchorMode = FREE | host |
| 132 | Units > Cast bar | Size and position | Spell icon | `units.target.castbar.iconPosition` | string | Icon position | Where to place the spell icon, or hide it entirely. Off hides the icon; so does Icon size 0. Needs Enable cast bar (Cast bar > General). | OFF |  |  | host |
| 133 | Units > Cast bar | Size and position | Spell icon | `units.target.castbar.iconSize` | number | Icon size (px) | Spell icon size in pixels (0 hides the icon). Capped at the bar's short axis so the icon never overflows it. Needs Enable cast bar (Cast bar > General). | 24 | 0 / 60 / 1 |  | host |
| 134 | Units > Cast bar | Text | Spell name | `units.target.castbar.showName` | bool | Show spell name | Display the cast spell's name on the bar. Its color is set for each cast state, under Spell name on the Interruptible and Non-interruptible tabs. Needs Enable cast bar (Cast bar > General). | true |  |  | host |
| 135 | Units > Cast bar | Text | Spell name | `units.target.castbar.namePosition` | string | Anchor | Where to anchor the spell name relative to the bar. Needs Enable cast bar (Cast bar > General). | CENTER |  |  | host |
| 136 | Units > Cast bar | Text | Spell name | `units.target.castbar.nameOffsetX` | number | X offset (px) | Horizontal pixel shift on top of the anchor (positive = right, negative = left). Needs Enable cast bar (Cast bar > General). | 0 | -200 / 200 / 1 |  | host |
| 137 | Units > Cast bar | Text | Spell name | `units.target.castbar.nameOffsetY` | number | Y offset (px) | Vertical pixel shift on top of the anchor (positive = up, negative = down). Needs Enable cast bar (Cast bar > General). | 0 | -100 / 100 / 1 |  | host |
| 138 | Units > Cast bar | Text | Spell name | `units.target.castbar.nameTruncate` | number | Truncate after (characters) | Maximum visible characters in the spell name before replacing the tail with an ellipsis. 0 disables truncation. Needs Enable cast bar (Cast bar > General). | 0 | 0 / 60 / 1 |  | host |
| 139 | Units > Cast bar | Text | Cast time | `units.target.castbar.showTime` | bool | Show cast time | Display the remaining / total cast time on the bar. Needs Enable cast bar (Cast bar > General). | true |  |  | host |
| 140 | Units > Cast bar | Text | Cast time | `units.target.castbar.timeFormat` | string | Cast time format | What the cast time shows. Default: Remaining / total. Needs Show cast time. Needs Enable cast bar (Cast bar > General). | remaining_total |  | disabledIf (predicate) | host |
| 141 | Units > Cast bar | Text | Cast time | `units.target.castbar.timePosition` | string | Anchor | Where to anchor the remaining-time text relative to the bar. Needs Enable cast bar (Cast bar > General). | CENTER |  |  | host |
| 142 | Units > Cast bar | Text | Cast time | `units.target.castbar.timeOffsetX` | number | X offset (px) | Horizontal pixel shift on top of the anchor (positive = right, negative = left). Needs Enable cast bar (Cast bar > General). | 0 | -200 / 200 / 1 |  | host |
| 143 | Units > Cast bar | Text | Cast time | `units.target.castbar.timeOffsetY` | number | Y offset (px) | Vertical pixel shift on top of the anchor (positive = up, negative = down). Needs Enable cast bar (Cast bar > General). | -20 | -100 / 100 / 1 |  | host |
| 144 | Units > Cast bar | Text | Font (both texts) | `units.target.castbar.font` | string | Font | The face this text is drawn in. Needs Enable cast bar (Cast bar > General). | Ka0s Prototype |  | disabledIf castbar.fontFromSkin | FontGroup (§16) |
| 145 | Units > Cast bar | Text | Font (both texts) | `units.target.castbar.fontSize` | number | Font size | Height of the text, in points. Needs Enable cast bar (Cast bar > General). | 10 | 6 / 32 / 1 |  | FontGroup (§16) |
| 146 | Units > Cast bar | Text | Font (both texts) | `units.target.castbar.textColor` | color | Cast time color | The color the text is drawn in. Not read while Use class color is on, except for its opacity, which always applies. Needs Enable cast bar (Cast bar > General). | 1, 1, 1, 1 |  |  | FontGroup (§16) |
| 147 | Units > Cast bar | Text | Font (both texts) | `units.target.castbar.useClassColorText` | bool | Use class color | Draw this text in the class color instead of the swatch beside it. Needs Enable cast bar (Cast bar > General). | false |  |  | FontGroup (§16) |
| 148 | Units > Cast bar | Text | Font (both texts) | `units.target.castbar.fontFlags` | string | Font flags | Outline and monochrome rendering. From skin follows Font outline on the General page > Skin; any other choice is drawn as picked. Needs Enable cast bar (Cast bar > General). | @skin |  |  | FontGroup (§16) |
| 149 | Units > Cast bar | Text | Font (both texts) | `units.target.castbar.fontShadow` | bool | Font shadow | Draw a soft shadow behind the text, for legibility over bright art. Needs Enable cast bar (Cast bar > General). | false |  | disabledIf castbar.fontShadowFromSkin | FontGroup (§16) |
| 150 | Units > Cast bar | Text | Font (both texts) | `units.target.castbar.fontFromSkin` | bool | Use the skin's font | Draw this text in the skin's font. The font picker is not read while this is on. The skin and its font are set on the General page > Skin. Needs Enable cast bar (Cast bar > General). | true |  |  | FontGroup (§16) |
| 151 | Units > Cast bar | Text | Font (both texts) | `units.target.castbar.textColorFromSkin` | bool | Use the skin's color | Draw this in the skin's look. Cast time color is not read while this is on. Needs Enable cast bar (Cast bar > General). | true |  |  | host SkinRow (composer `extra`) |
| 152 | Units > Cast bar | Text | Font (both texts) | `units.target.castbar.fontShadowFromSkin` | bool | Use the skin's shadow | Draw this in the skin's look. Font shadow is not read while this is on. Needs Enable cast bar (Cast bar > General). | true |  |  | host SkinRow (composer `extra`) |
| 153 | Units > Cast bar | Interruptible | Fill | `units.target.castbar.interruptible.statusBarTexture` | string | Bar texture | The bar's fill texture. Needs Enable cast bar (Cast bar > General). | Ka0s Default |  | disabledIf castbar.interruptible.statusBarTextureFromSkin | BarGroup (§16) |
| 154 | Units > Cast bar | Interruptible | Fill | `units.target.castbar.interruptible.barAlpha` | number | Bar opacity | How opaque the bar's fill is. Needs Enable cast bar (Cast bar > General). | 1 | 0 / 1 / 0.05 |  | BarGroup (§16) |
| 155 | Units > Cast bar | Interruptible | Fill | `units.target.castbar.interruptible.barColor` | color | Bar color | The color the bar's fill is drawn in. Not read while Use class color is on, except for its opacity, which always applies. Needs Enable cast bar (Cast bar > General). | 1, 0.85, 0.05, 1 |  |  | BarGroup (§16) |
| 156 | Units > Cast bar | Interruptible | Fill | `units.target.castbar.interruptible.useClassColorBar` | bool | Use class color | Draw this bar in the class color instead of the swatch beside it. Needs Enable cast bar (Cast bar > General). | false |  |  | BarGroup (§16) |
| 157 | Units > Cast bar | Interruptible | Fill | `units.target.castbar.interruptible.statusBarTextureFromSkin` | bool | Use the skin's texture | Draw this bar in the skin's texture. The texture picker is not read while this is on. The skin and its texture are set on the General page > Skin. Needs Enable cast bar (Cast bar > General). | true |  |  | BarGroup (§16) |
| 158 | Units > Cast bar | Interruptible | Spell name | `units.target.castbar.interruptible.nameTextColor` | color | Spell name color | The spell name color. Not read while Use class color is on, except for its opacity, which always applies. Needs Enable cast bar (Cast bar > General). | 1, 1, 1, 1 |  |  | ColorPair (§17) |
| 159 | Units > Cast bar | Interruptible | Spell name | `units.target.castbar.interruptible.useClassColorNameTextColor` | bool | Use class color | Take this color from the class color instead of the swatch beside it. Needs Enable cast bar (Cast bar > General). | false |  |  | ColorPair (§17) |
| 160 | Units > Cast bar | Interruptible | Spell name | `units.target.castbar.interruptible.nameTextColorFromSkin` | bool | Use the skin's color | Draw this in the skin's look. Spell name color is not read while this is on. Needs Enable cast bar (Cast bar > General). | true |  |  | host SkinRow (composer `extra`) |
| 161 | Units > Cast bar | Interruptible | Background | `units.target.castbar.interruptible.bgColor` | color | Background color | The background color. Not read while Use class color is on, except for its opacity, which always applies. Needs Enable cast bar (Cast bar > General). | 0, 0, 0, 0.5 |  |  | ColorPair (§17) |
| 162 | Units > Cast bar | Interruptible | Background | `units.target.castbar.interruptible.useClassColorBgColor` | bool | Use class color | Take this color from the class color instead of the swatch beside it. Needs Enable cast bar (Cast bar > General). | false |  |  | ColorPair (§17) |
| 163 | Units > Cast bar | Interruptible | Background | `units.target.castbar.interruptible.bgColorFromSkin` | bool | Use the skin's color | Draw this in the skin's look. Background color is not read while this is on. Needs Enable cast bar (Cast bar > General). | true |  |  | host SkinRow (composer `extra`) |
| 164 | Units > Cast bar | Interruptible | Border | `units.target.castbar.interruptible.borderShow` | bool | Show border | Draw a border around this element. Needs Enable cast bar (Cast bar > General). | true |  |  | BorderGroup (§16) |
| 165 | Units > Cast bar | Interruptible | Border | `units.target.castbar.interruptible.borderTexture` | string | Border style | The border texture. Needs Enable cast bar (Cast bar > General). | Blizzard Tooltip |  | disabledIf castbar.interruptible.borderTextureFromSkin | BorderGroup (§16) |
| 166 | Units > Cast bar | Interruptible | Border | `units.target.castbar.interruptible.borderSize` | number | Border thickness (px) | Border edge width, in pixels. Needs Enable cast bar (Cast bar > General). | 2 | 0 / 16 / 1 | disabledIf castbar.interruptible.borderTextureFromSkin | BorderGroup (§16) |
| 167 | Units > Cast bar | Interruptible | Border | `units.target.castbar.interruptible.borderColor` | color | Border color | The color the border is drawn in. Not read while Use class color is on, except for its opacity, which always applies. Needs Enable cast bar (Cast bar > General). | 0, 0, 0, 1 |  |  | BorderGroup (§16) |
| 168 | Units > Cast bar | Interruptible | Border | `units.target.castbar.interruptible.useClassColorBorder` | bool | Use class color | Draw this border in the class color instead of the swatch beside it. Needs Enable cast bar (Cast bar > General). | false |  |  | BorderGroup (§16) |
| 169 | Units > Cast bar | Interruptible | Border | `units.target.castbar.interruptible.borderTextureFromSkin` | bool | Use the skin's border | Draw this border in the skin's icon border style and thickness. The border style and thickness pickers are not read while this is on. Needs Enable cast bar (Cast bar > General). | true |  |  | BorderGroup (§16) |
| 170 | Units > Cast bar | Interruptible | Border | `units.target.castbar.interruptible.borderColorFromSkin` | bool | Use the skin's color | Draw this in the skin's look. Border color is not read while this is on. Needs Enable cast bar (Cast bar > General). | true |  |  | host SkinRow (composer `extra`) |
| 171 | Units > Cast bar | Non-interruptible | Fill | `units.target.castbar.uninterruptible.statusBarTexture` | string | Bar texture | The bar's fill texture. Needs Enable cast bar (Cast bar > General). | Ka0s Default |  | disabledIf castbar.uninterruptible.statusBarTextureFromSkin | BarGroup (§16) |
| 172 | Units > Cast bar | Non-interruptible | Fill | `units.target.castbar.uninterruptible.barAlpha` | number | Bar opacity | How opaque the bar's fill is. Needs Enable cast bar (Cast bar > General). | 1 | 0 / 1 / 0.05 |  | BarGroup (§16) |
| 173 | Units > Cast bar | Non-interruptible | Fill | `units.target.castbar.uninterruptible.barColor` | color | Bar color | The color the bar's fill is drawn in. Unlocking previews the interruptible look only: to see this one on your bar, lock the frames and run /kcd sim start miss. Not read while Use class color is on, except for its opacity, which always applies. Needs Enable cast bar (Cast bar > General). | 0.85, 0.1, 0.1, 1 |  |  | BarGroup (§16) |
| 174 | Units > Cast bar | Non-interruptible | Fill | `units.target.castbar.uninterruptible.useClassColorBar` | bool | Use class color | Draw this bar in the class color instead of the swatch beside it. Needs Enable cast bar (Cast bar > General). | false |  |  | BarGroup (§16) |
| 175 | Units > Cast bar | Non-interruptible | Fill | `units.target.castbar.uninterruptible.statusBarTextureFromSkin` | bool | Use the skin's texture | Draw this bar in the skin's texture. The texture picker is not read while this is on. The skin and its texture are set on the General page > Skin. Needs Enable cast bar (Cast bar > General). | true |  |  | BarGroup (§16) |
| 176 | Units > Cast bar | Non-interruptible | Spell name | `units.target.castbar.uninterruptible.nameTextColor` | color | Spell name color | The spell name color. Not read while Use class color is on, except for its opacity, which always applies. Needs Enable cast bar (Cast bar > General). | 1, 1, 1, 1 |  |  | ColorPair (§17) |
| 177 | Units > Cast bar | Non-interruptible | Spell name | `units.target.castbar.uninterruptible.useClassColorNameTextColor` | bool | Use class color | Take this color from the class color instead of the swatch beside it. Needs Enable cast bar (Cast bar > General). | false |  |  | ColorPair (§17) |
| 178 | Units > Cast bar | Non-interruptible | Spell name | `units.target.castbar.uninterruptible.nameTextColorFromSkin` | bool | Use the skin's color | Draw this in the skin's look. Spell name color is not read while this is on. Needs Enable cast bar (Cast bar > General). | true |  |  | host SkinRow (composer `extra`) |
| 179 | Units > Cast bar | Non-interruptible | Background | `units.target.castbar.uninterruptible.bgColor` | color | Background color | The background color. Not read while Use class color is on, except for its opacity, which always applies. Needs Enable cast bar (Cast bar > General). | 0, 0, 0, 0.5 |  |  | ColorPair (§17) |
| 180 | Units > Cast bar | Non-interruptible | Background | `units.target.castbar.uninterruptible.useClassColorBgColor` | bool | Use class color | Take this color from the class color instead of the swatch beside it. Needs Enable cast bar (Cast bar > General). | false |  |  | ColorPair (§17) |
| 181 | Units > Cast bar | Non-interruptible | Background | `units.target.castbar.uninterruptible.bgColorFromSkin` | bool | Use the skin's color | Draw this in the skin's look. Background color is not read while this is on. Needs Enable cast bar (Cast bar > General). | true |  |  | host SkinRow (composer `extra`) |
| 182 | Units > Cast bar | Non-interruptible | Border | `units.target.castbar.uninterruptible.borderShow` | bool | Show border | Draw a border around this element. Needs Enable cast bar (Cast bar > General). | true |  |  | BorderGroup (§16) |
| 183 | Units > Cast bar | Non-interruptible | Border | `units.target.castbar.uninterruptible.borderTexture` | string | Border style | The border texture. Needs Enable cast bar (Cast bar > General). | Blizzard Tooltip |  | disabledIf castbar.uninterruptible.borderTextureFromSkin | BorderGroup (§16) |
| 184 | Units > Cast bar | Non-interruptible | Border | `units.target.castbar.uninterruptible.borderSize` | number | Border thickness (px) | Border edge width, in pixels. Needs Enable cast bar (Cast bar > General). | 2 | 0 / 16 / 1 | disabledIf castbar.uninterruptible.borderTextureFromSkin | BorderGroup (§16) |
| 185 | Units > Cast bar | Non-interruptible | Border | `units.target.castbar.uninterruptible.borderColor` | color | Border color | The color the border is drawn in. Not read while Use class color is on, except for its opacity, which always applies. Needs Enable cast bar (Cast bar > General). | 0, 0, 0, 1 |  |  | BorderGroup (§16) |
| 186 | Units > Cast bar | Non-interruptible | Border | `units.target.castbar.uninterruptible.useClassColorBorder` | bool | Use class color | Draw this border in the class color instead of the swatch beside it. Needs Enable cast bar (Cast bar > General). | false |  |  | BorderGroup (§16) |
| 187 | Units > Cast bar | Non-interruptible | Border | `units.target.castbar.uninterruptible.borderTextureFromSkin` | bool | Use the skin's border | Draw this border in the skin's icon border style and thickness. The border style and thickness pickers are not read while this is on. Needs Enable cast bar (Cast bar > General). | true |  |  | BorderGroup (§16) |
| 188 | Units > Cast bar | Non-interruptible | Border | `units.target.castbar.uninterruptible.borderColorFromSkin` | bool | Use the skin's color | Draw this in the skin's look. Border color is not read while this is on. Needs Enable cast bar (Cast bar > General). | true |  |  | host SkinRow (composer `extra`) |
| 189 | Units > Text label | General |  | `units.target.label.show` | bool | Show label | Show this unit's identity label. | true |  |  | host |
| 190 | Units > Text label | General |  | `units.target.label.text` | string | Label text | Text shown on this unit's label. Needs Show label. | Target |  |  | host |
| 191 | Units > Text label | Placement | Position | `units.target.label.style.attach` | string | Attach to | Which widget the label anchors to. Needs Show label (Text label > General). | icons |  |  | host |
| 192 | Units > Text label | Placement | Position | `units.target.label.style.relPoint` | string | Attached widget anchor point | Which point of the widget chosen in Attach to the label attaches to. Needs Show label (Text label > General). | TOP |  |  | host |
| 193 | Units > Text label | Placement | Position | `units.target.label.style.point` | string | Label anchor point | Which point of the label attaches. Needs Show label (Text label > General). | BOTTOM |  |  | host |
| 194 | Units > Text label | Placement | Position | `units.target.label.style.offsetX` | number | X offset (px) | Horizontal pixel shift (positive = right). Needs Show label (Text label > General). | 0 | -200 / 200 / 1 |  | host |
| 195 | Units > Text label | Placement | Position | `units.target.label.style.offsetY` | number | Y offset (px) | Vertical pixel shift (positive = up). Needs Show label (Text label > General). | 12 | -200 / 200 / 1 |  | host |
| 196 | Units > Text label | Placement | Alignment | `units.target.label.style.justifyH` | string | Horizontal alignment | Horizontal text alignment. Needs Show label (Text label > General). | CENTER |  |  | host |
| 197 | Units > Text label | Placement | Alignment | `units.target.label.style.justifyV` | string | Vertical alignment | Vertical text alignment. Needs Show label (Text label > General). | MIDDLE |  |  | host |
| 198 | Units > Text label | Placement | Alignment | `units.target.label.style.rotation` | number | Rotation (degrees) | Rotate the label. 0 = upright. Needs Show label (Text label > General). | 0 | -180 / 180 / 5 |  | host |
| 199 | Units > Text label | Font |  | `units.target.label.style.font` | string | Font | The face this text is drawn in. Needs Show label (Text label > General). | Ka0s Prototype |  | disabledIf label.style.fontFromSkin | FontGroup (§16) |
| 200 | Units > Text label | Font |  | `units.target.label.style.size` | number | Font size | Height of the text, in points. Needs Show label (Text label > General). | 14 | 6 / 32 / 1 |  | FontGroup (§16) |
| 201 | Units > Text label | Font |  | `units.target.label.style.color` | color | Font color | The color the text is drawn in. Not read while Use class color is on, except for its opacity, which always applies. Needs Show label (Text label > General). | 1, 0.82, 0, 1 |  |  | FontGroup (§16) |
| 202 | Units > Text label | Font |  | `units.target.label.style.useClassColor` | bool | Use class color | Draw this text in the class color instead of the swatch beside it. Needs Show label (Text label > General). | false |  |  | FontGroup (§16) |
| 203 | Units > Text label | Font |  | `units.target.label.style.flags` | string | Font flags | Outline and monochrome rendering. From skin follows Font outline on the General page > Skin; any other choice is drawn as picked. Needs Show label (Text label > General). | @skin |  |  | FontGroup (§16) |
| 204 | Units > Text label | Font |  | `units.target.label.style.shadow` | bool | Font shadow | Draw a soft shadow behind the text, for legibility over bright art. Needs Show label (Text label > General). | false |  | disabledIf label.style.shadowFromSkin | FontGroup (§16) |
| 205 | Units > Text label | Font |  | `units.target.label.style.fontFromSkin` | bool | Use the skin's font | Draw this text in the skin's font. The font picker is not read while this is on. The skin and its font are set on the General page > Skin. Needs Show label (Text label > General). | true |  |  | FontGroup (§16) |
| 206 | Units > Text label | Font |  | `units.target.label.style.colorFromSkin` | bool | Use the skin's color | Draw this in the skin's look. Font color is not read while this is on. Needs Show label (Text label > General). | true |  |  | host SkinRow (composer `extra`) |
| 207 | Units > Text label | Font |  | `units.target.label.style.shadowFromSkin` | bool | Use the skin's shadow | Draw this in the skin's look. Font shadow is not read while this is on. Needs Show label (Text label > General). | true |  |  | host SkinRow (composer `extra`) |

### Density (options-ui-§34) and the two-line floor (options-ui-§13)

Rows per section count composed rows, and `shownWhen` rows in the state that shows the most at once.

| Page > tab | Sections | Rows per section | Floor |
|---|---|---|---|
| General > Master controls | 1 | 8 schema rows, plus the composer's *Reset position* and *Reset all settings* buttons (10) | met |
| General > Simulator | 1 | 1 | **below** (PF-2) |
| General > Advanced | 1 | 1 | **below** (accepted at the coverage ruling; PF-2) |
| General > Window | 1 | 3 | met |
| General > Skin | 1 (library tab) | 8 schema rows (7 drawn, *Skin picker seen* is state) and the skin list | met |
| Units > Icons > Visibility | 1 | 1 | exempt (the entry's first tab) |
| Units > Icons > Size and layout | 3 | Size 4, Secondary block 6, Position 2 | met |
| Units > Icons > Appearance | 2 | States 7, Border 7 | met |
| Units > Icons > Annotations | 4 | Cooldown text **12** (at the ceiling), Charges 5, Charges font 9, Tooltip 1 | met |
| Units > Icons > Ready glow | **6** declared (at the ceiling), at most 4 shown at once | Effect 10, Button (rotating rays) 2, Proc (flipbook) 4, Pixel border 10, Auto cast sparkles 6, Offset 4 | met |
| Units > Cast bar > General | 1 | 5 | met |
| Units > Cast bar > Size and position | 3 | Size 5, Position 7 declared (5 at once: *Anchor mode* and the four anchored rows), Spell icon 2 | met |
| Units > Cast bar > Text | 3 | Spell name 5, Cast time 5, Font (both texts) 9 | met |
| Units > Cast bar > Interruptible | 4 | Fill 5, Spell name 3, Background 3, Border 7 | met |
| Units > Cast bar > Non-interruptible | 4 | Fill 5, Spell name 3, Background 3, Border 7 | met |
| Units > Text label > General | 1 | 2 (one line) | exempt (the entry's first tab) |
| Units > Text label > Placement | 2 | Position 5, Alignment 3 | met |
| Units > Text label > Font | 1 | 9 | met |
| Spells > Spell list | host editor | the reorder list | exempt (a host editor) |
| Profiles | AceDBOptions | library-drawn | not measured |

No section is over 12 rows and no tab is over 6 sections.

## Picture-free findings

Draft findings from the code read (1.2's checks), by tab in draw order. Each is confirmed or dropped
against the captures at `review`; none is a ruling. The kinds are the ones `review` assigns: *wording*,
*definition*, *move* (for `/dev-copilot:wow-settings-rework`), *library* (filed on `LibKa0s`),
*coverage* and *defect*. Rows are quoted for Target; Focus draws the same rows.

### General > Master controls

- **PF-1** (*wording*). *Master scale* ("Scales the whole addon's display.") and *Master opacity*
  ("Opacity of the whole addon's display.") say they reach every display, but neither reaches the cast
  bar, which has had its own *Cast bar scale* and *Cast bar opacity* since SC-26 (whose tooltip already
  says "Master scale does not reach the cast bar."). Rule: options-ui-§32 (what it changes, its side
  effect). Fix: the host's `tooltips` option on the Master controls composer (options-ui-§15: it appends
  one sentence after the canonical tooltip) adds, for both rows, "The cast bars keep their own Cast bar
  scale (Units > Cast bar > Size and position)." and the opacity form. The canonical text is not touched.

### General > Simulator

- **PF-2** (*move*). A one-row tab, below options-ui-§13's two-line floor. Its exception (a *Simulator*
  tab alone on a General page with no other schema-drawn tab) lapsed when SC-6 added the schema-drawn
  *Advanced* tab, and options-ui-§21 (*Shared family names*) then places the pacing row as a *Simulator*
  subsection of that tab. *Advanced* is itself one row (the owner accepted that at the coverage ruling,
  "for now"); folding *Simulator* into it gives *Advanced* two lines and two subsections (*Simulator*,
  and one for *Frame strata*), and leaves no tab under the floor. Rule: options-ui-§13, §21, §31. Fix:
  through `/dev-copilot:wow-settings-rework`; `sim.stepDelay` keeps its path.

### General > Advanced

- **PF-3** (*wording*). *Frame strata*'s tooltip ("The layer this frame draws in. ...") departs from the
  glossary's Strata pattern ('Which layer <the object> draws in. A higher layer draws over a lower
  one.'), and says "this frame" for a row that sets every icon grid, cast bar and label. Rule:
  options-ui-§33, anti-pattern #147. Fix: "Which layer the icon grids, cast bars and labels draw in. A
  higher layer draws over a lower one. Background and Low draw under most of the interface, Medium is
  the default for displays, and High draws in the same layer as the game's Settings window. Default:
  Medium."

### General page header (Defaults)

- **PF-4** (*wording*). The General page's **Defaults** is a page reset (`H.RestoreDefaults("general")`,
  `settings/General.lua:460`), not the global one, so its tooltip takes the glossary's page-Defaults
  pattern ('Restore every <Page> setting on this profile to its default: <what it covers>.'). It reads
  "Restore the Master controls, Simulator, Advanced and Window tabs to their defaults. ..." and does not
  say that the Skin tab and *Minimap button* are left alone (the seam's `resetExempt`,
  `settings/SchemaSetup.lua:481`). Rule: options-ui-§33 (*Reset to defaults*), options-ui-§13 (the
  tooltip says what it resets). Fix: "Restore every General setting on this profile to its default: the
  Master controls, Simulator, Advanced and Window tabs, and both units' Enable this unit and Focus's
  Link to Target, which sit in the Units page's band. The Skin tab and the Minimap button keep theirs."
  (re-worded again if PF-2 folds *Simulator*).

### Units > Icons > Visibility

- **PF-5** (*move*, recommended *keep*). *Unit visibility* decides when the unit's icon grid, cast bar
  **and** label show, but sits on the *Icons* entry's first tab. On a rail page a row that governs all
  three entries is an orphan under one of them. Rule: options-ui-§31. Proposed ruling: **keep**, with
  the reason that the 2026-12-24 rework placed it here by the owner's SC-8 ruling, that the band (the
  only place all three entries share) holds the instance acts only (options-ui-§14), and that its
  tooltip names all three displays. The one-row tab meets options-ui-§13 as its entry's first tab.

### Units > Icons > Size and layout

- **PF-6** (*wording*). *Gap (px)* uses a *Not* form of the glossary's Spacing concept. Rule:
  options-ui-§33, #147. Fix: *Icon spacing (px)*, tooltip 'Gap between the icons, in pixels.' plus its
  default sentence.
- **PF-7** (*wording* and *definition*). *Icon zoom* has no unit and reads as a bare fraction
  (0.08 to 0.25); the glossary has no entry for an icon crop, and the row is not a size, though it sits
  under *Size*. Rule: options-ui-§21 (units), §32 (units and range), §31 (a row sits where its section's
  name says). Fix: label *Icon crop (%)* with a percent readout (the slider's `fmt` only; the stored
  fraction, its range and step stay), tooltip "How much of each icon's edge is cropped away. 8% trims
  the game's own icon border. Default: 10%." The section question rides with any rework; the missing
  glossary concept is noted for the next standard release (options-ui-§33).
- **PF-8** (*wording* and *definition*). *Secondary size (fraction of primary)*: "fraction" is not one of
  options-ui-§21's unit forms, and the readout is a bare 0.4 to 1. Rule: options-ui-§21, §32. Fix: *Secondary
  size (% of primary)* with a percent readout (`fmt` only; the stored value stays a fraction), and
  "Default: 50%."
- **PF-9** (*wording*). *Y offset (px, positive = down)* puts the sign convention in the label's
  parenthesis, which holds a unit and a sentinel only. Rule: options-ui-§21, §32. Fix: *Y offset (px)*;
  the tooltip keeps "positive = down" (the block's inverted sign is behavior and stays).
- **PF-10** (*wording*). The tab's hand-written tooltips depart from the glossary patterns: *Primary
  size (px)* ("Pixel size of ..." for 'Width and height of the primary icon, in pixels.'), *Primary
  icon anchor point* ("Side and alignment of ..." for 'The point of <the object> pinned to <its
  target>.'), *Growth direction* ("Fill order inside ..." for 'Which way new icons are added.') and the
  two secondary offsets ("pixel shift applied to ..." for 'Horizontal offset from the anchor, in
  pixels.'). *Rows* and *Columns* also write "up/down" and an em dash where a sentence would do. Rule:
  options-ui-§33, #147. Fix: each tooltip in its pattern, then its default sentence.

### Units > Icons > Appearance

- **PF-11** (*wording* and *definition*). *Ready opacity* and *Cooldown opacity* say "Icon alpha" in their
  tooltips (*Alpha* is a *Not* form of Opacity) and read as fractions where the glossary's Opacity entry
  uses a percent readout (as *Master opacity* and *Bar opacity* do). Rule: options-ui-§21 (opacity),
  §33, #147. Fix: tooltips "Opacity of the icon while its spell is ready. Default: 100%." and "Opacity of
  the icon while its spell is on cooldown. Default: 25%.", and `isPercent` on both (display only).
- **PF-12** (*wording*). *Cooldown tint*: *Tint* is a *Not* form of the glossary's Color concept. The
  label is the host's, passed to the class-color pair (`settings/Icons.lua:286`). Rule: options-ui-§33,
  #147. Fix: *Cooldown color*; the words "tint" in the *Show cooldown swipe* and *Suppress GCD swipe and
  text* tooltips follow it.
- **PF-13** (*wording*). *Suppress GCD swipe and text* says the swipe hides "1.6 seconds remaining or
  less", but the code classifies by the cooldown's **total** length (`modules/IconGrid_Render.lua:194` to
  `:197`, `evaluateByTotal` at `:716`; the coverage bundle's side finding 6): a GCD-length cooldown hides
  throughout, and a real cooldown's last 1.6 seconds does not. Rule: options-ui-§32 (what it changes).
  Fix: "Hide the cooldown swipe and countdown text on a cooldown 1.6 seconds long or shorter, the global
  cooldown. The icon still returns to its ready opacity and color. Default: on." The fix step confirms
  each client's path first (`evaluateByTotal` falls back to the remaining time on a client without
  `EvaluateTotalDuration`), and words the tooltip to match both.

### Units > Icons > Annotations

- **PF-14** (*definition* and *wording*). The *Cooldown text* font block (*Font*, *Font size*, *Font
  color*, *Use class color*, *Font flags*, *Font shadow*, *Use the skin's font* and the two skin
  companions) does nothing while *Show cooldown text* is off, but its FontGroup is composed without
  `needs` (`settings/Icons.lua:388`), so no row carries the *Needs Show cooldown text.* tail, and none is
  grayed; the two offsets beside it carry both. Rule: options-ui-§21 (dependent rows), §32 (its parent).
  Fix: pass `needs = L["Show cooldown text"]` to the FontGroup and route its skin companions through the
  same tail, and gray the block with `disabledIf` while the parent is off, leaving the class-color pair
  undimmed (options-ui-§17).
- **PF-15** (*definition* and *wording*). *Charges*: *Charges X offset (px)* and *Charges Y offset (px)*
  carry neither the *Needs Show charges.* tail nor a `disabledIf`, where *Show item count* and *Charges
  anchor point* carry both; the *Charges font* block carries the tail but is never grayed. Rule:
  options-ui-§21, §32. Fix: the tail and `disabledIf` on both offsets, and `disabledIf` on the font
  block (class-color pair excepted, options-ui-§17).
- **PF-16** (*wording*). *Show tooltip on hover* works only while the frames are locked ("Only active
  while the grid is locked — unlock to drag."), a dependency on *Lock frame* on another page with no
  tail. Rule: options-ui-§21 (dependent rows), §32. Fix: "Show the spell's tooltip while the pointer is
  over an icon. Default: off. Needs Lock frame (the General page > Master controls)."
- **PF-17** (*wording*). Tooltips that depart from the glossary: *Show cooldown text* ("Render numeric
  seconds remaining ...") and *Show charges* ("Render a charges badge ...") for the Show pattern ('Show
  <the thing> <where or when>.'); the charges offsets ("pixel shift of ...") for the offsets pattern.
  Rule: options-ui-§33, #147. Fix: each in its pattern, with its default sentence.

### Units > Icons > Ready glow

- **PF-18** (*wording*). Units missing from numeric labels: the three *frequency* pairs (*Primary
  frequency* and its siblings, 0.05 to 2) carry no unit, and *Primary line length (0 = automatic)* and its
  pair carry the sentinel without the unit the tooltip names ("Length of each line in pixels"). Rule:
  options-ui-§21 (units, sentinels share the parenthesis), §32. Fix: *Primary line length (px, 0 =
  automatic)*; the frequency rows take the unit the glow library's knob is measured in, confirmed at fix
  time from `LibCustomGlow-1.0`, or a tooltip sentence saying what the number counts.
- **PF-19** (*wording*). *Primary scale* and *Secondary scale* ("Size of the sparkles.") depart from the
  glossary's Scale pattern ('Scales <the object>.'). Rule: options-ui-§33, #147. Fix: "Scales the
  sparkles. Auto cast style only. Default: 1."

### Units > Cast bar (every tab)

- **PF-20** (*definition*). Every row on the five Cast bar tabs does nothing while *Enable cast bar* is
  off and says so in its tail, but none is grayed: the panel doc records the choice ("It is wording
  only: no row is disabled", `docs/settings-panel.md`, *Dependent rows say what they need*). From this
  bundle's fixes options-ui-§32 binds every existing row, and it asks that a dependent row "never sits
  live while its parent is off". Rule: options-ui-§32, §21. Fix: `disabledIf` on every dependent row
  (the host rows directly, the composed blocks through the host's own stamp, which the composer leaves
  to the host), the class-color companions excepted (options-ui-§17); the panel doc's sentence changes
  with it.

### Units > Cast bar > Size and position

- **PF-21** (*definition*). *Cast bar width (px)* is not read while *Auto-size to icon grid* is on and
  the bar is horizontal, nor *Cast bar height (px)* while it is vertical, but both stay live. Rule:
  options-ui-§21 (the inverse case: a row not read while a companion is on is dimmed through
  `disabledIf`, and the companion's tooltip names it), §32. Fix: a `disabledIf` predicate on each over
  *Auto-size to icon grid* and *Orientation*; *Auto-size to icon grid*'s tooltip names the row it
  overrides ("Cast bar width (px) is not read while this is on and the bar is horizontal; Cast bar height
  (px) while it is vertical.").
- **PF-22** (*wording*). *Anchor on primary icon* and *Anchor on cast bar* are anchor points not named in
  the glossary's form (*Anchor point*, with the object first), and both tooltips say "(only used when
  Anchor mode is set to Anchored to primary icon)", a state the player never sees, because the rows are
  hidden under *Free*. Rule: options-ui-§33, #147, §32. Fix: *Icon anchor point* and *Cast bar anchor
  point*, tooltips in the Anchor pattern ('The point of the primary icon the cast bar is pinned to.',
  'The point of the cast bar pinned to the primary icon.') with the default sentence, and the
  parenthesis dropped.
- **PF-23** (*definition*; range recommended *keep*). *Icon size (px)* stays live while *Icon position*
  is *Off*, which hides the icon. Its 0 to 60 range runs past the drawn size, which is capped at the
  bar's short axis (`modules/Castbar_Skin.lua:272` to `:275`, the coverage bundle's side finding 7), but
  60 is the largest bar height the *Cast bar height (px)* slider offers, so every value is reachable on
  some bar, and the tooltip already names the cap. Rule: options-ui-§32 (its parent; units and range).
  Fix: `disabledIf` while *Icon position* is *Off*; keep the range.

### Units > Cast bar > Text

- **PF-24** (*definition* and *wording*). Under *Spell name*, *Anchor*, the two offsets and *Truncate
  after (characters)* do nothing while *Show spell name* is off; under *Cast time*, *Anchor* and the two
  offsets do nothing while *Show cast time* is off. Neither group carries the tail or a `disabledIf`
  (only *Cast time format* does). Rule: options-ui-§21, §32. Fix: the *Needs Show spell name.* and *Needs
  Show cast time.* tails (before the *Enable cast bar* tail) and a `disabledIf` on each.
- **PF-25** (*wording*). Both subsections label their anchor point *Anchor*, which the glossary lists as
  a *Not* form ("*Anchor* alone for the point"), and the cast time's tooltip calls the text "the
  remaining-time text" though *Cast time format* can show remaining over total. Rule: options-ui-§33,
  #147. Fix: *Anchor point* in both (each under its own subsection heading), tooltips 'The point of the
  bar the spell name is pinned to.' and the cast time form.
- **PF-26** (*wording*). *Truncate after (characters)* keeps its sentinel out of the label ("0 disables
  truncation" in the tooltip). Rule: options-ui-§21 (a sentinel shares the parenthesis), §33 (Maximum).
  Fix: *Maximum spell name length (characters, 0 = no limit)*, tooltip "The most characters of the spell
  name the bar shows before an ellipsis. Default: 0 (no limit)."
- **PF-27** (*wording*). *Show cast time* still says it displays "the remaining / total cast time"; since
  SC-3 *Cast time format* picks between that and the remaining time alone (C-6 of the coverage plan left
  it for this review). *Show spell name* ("Display the cast spell's name ...") departs from the Show
  pattern too. Rule: options-ui-§32, §33. Fix: "Show the cast time on the bar, in the form Cast time
  format picks. Default: on. Needs Enable cast bar (Cast bar > General)." and the Show form for the
  spell name.
- **PF-28** (*move*, recommended *keep*). *Cast time color* sits under *Font (both texts)* though it colors
  only the cast time (the spell name's color is per cast state). Rule: options-ui-§31 (orphans). Proposed
  ruling: **keep**, with the reason that the row is one of the composed FontGroup block, which stays
  whole (options-ui-§16), and its label already names what it colors.

### Units > Text label

- **PF-29** (*definition*). Every row on *Placement* and *Font*, and *Label text*, does nothing while
  *Show label* is off and carries the tail, but none is grayed, as PF-20. Rule: options-ui-§32, §21. Fix:
  `disabledIf` on each (class-color companion excepted, options-ui-§17).
- **PF-30** (*wording*). *Horizontal alignment* ("Horizontal text alignment.") and *Vertical alignment*
  ("Vertical text alignment.") say only what the label says. Rule: options-ui-§32, #146. Fix: "Which
  side of the label the text lines up with when the label wraps or is rotated. Default: Center." and
  the vertical form.

### Across every tab

- **PF-31** (*wording*). Host rows with no 'Default: <value>.' sentence (options-ui-§32, #146). Counts per
  tab, every row on the tab (host and composed), Target's rows: Master controls 8 of 8 (all composed),
  Simulator 1 of 1, Window 3 of 3 (composed), Skin 8 of 8 (composed), the band's *Enable this unit* and
  *Link to Target*, Icons > Size and layout 10 of 12, Appearance 12 of 14, Annotations 23 of 27, Ready
  glow 36 of 36, Cast bar > General 4 of 5, Size and position 10 of 14, Text 18 of 19, Interruptible 18 of
  18, Non-interruptible 18 of 18, Text label > General 2 of 2, Placement 8 of 8, Font 9 of 9. The host
  rows among them, including the hand-written *Use the skin's color* and *Use the skin's shadow*
  companions (`SkinRow`), take the sentence in the label's unit or the entry's on-screen label. Rule:
  options-ui-§32. Fix: a default sentence on every host row, in each row's file, before its tails.
- **PF-32** (*library*). The composed rows carry no default sentence at the vendored v1.141.0: the
  Master controls, *Window* and *Skin* rows, and every FontGroup, BorderGroup, BarGroup and class-color
  pair. Their generated tooltips also depart from the glossary: the class-color pair's swatch reads
  "The <label>." ("The cooldown tint.", "The spell name color.", "The background color.", "The primary
  glow color."), which says only what the label says, for 'The color <the object> is drawn in.'; the
  bar block's *Bar opacity* ("How opaque the bar's fill is.") for 'Opacity of <the object>.'; and the
  *Use class color* companion reads two ways ("Take this color from the class color ..." beside "Draw
  this text in the class color ..."). Rule: options-ui-§32 (composed rows: a missing part is a
  `LibKa0s` finding), §33. Fix: filed on `LibKa0s` (the pilot's PIL-COV-LK / PIL-BLD-LK run); KickCD
  picks it up at its next re-vendor and never patches the rows.
- **PF-33** (*wording*, recommended *keep*). The dependent tails write their location as *Cast bar >
  General* and *Text label > General*, which names the rail entry and the tab but not the page
  (*Units*). Rule: options-ui-§21 (location strings). Proposed ruling: **keep**, with the reason that on a
  railed page the entry stands for the folded page (options-ui-§13), so the string is in the
  <Page> > <Tab> form a player reads on that page, and every tail names a parent on the same Units page.

### Checks with no hit

- **Names.** No tab or section is named for a module, file, key or stored path, and none uses a
  catch-all. *Annotations* is the ratified options-ui-§16 deviation in `docs/ARCHITECTURE.md`.
- **Words.** No '&', no '+' as a word, no bare *Test*, no *Preview* that draws nothing, no unit in a
  forbidden form outside the *Window* tab's recorded exception. No settings button opens a confirmation
  without '…' (*Copy from Target* opens none; *Reset all settings* and the header **Defaults** are
  options-ui-§21's two exceptions).
- **Complete.** Every setting the coverage ledger records as built is reached by a row: SC-1 (the
  cooldown text offsets), SC-2 (*Charges font*), SC-3 (*Cast time format*), SC-4 (*Show cooldown swipe*),
  SC-5 (the icon grid's and the free cast bar's positions), SC-6 (*Frame strata*), SC-7 (*Charges anchor
  point*), SC-8 (*Unit visibility*), SC-9 (*Hold after a cast ends*), SC-26 (*Cast bar scale*, *Cast bar
  opacity*), SC-27 (*Dim text with the icon*) and SC-31 (*Show item count*). Every page has a reset
  route: General's page **Defaults** and *Reset all settings*, the Units page's railed **Defaults**
  (the ratified options-ui-§13 deviation), the Spells page's **Defaults** behind its confirmation, and
  AceDBOptions' own controls on Profiles.
- **Defaults agree.** Every stored row's default equals the AceDB default it resolves to
  (`NS.DEFAULT_PROFILE`), checked over all 390 rows on both clients, and every existing *Default:*
  sentence names its row's default.
- **Live and safe.** Rows write through the one seam and refresh in place; the one structural refresh is
  the Focus link row's, by design (it changes what the page draws, and fires only when the link moves).
  Structural renders and the band's acts refuse in combat through the library.
- **Density.** No section is over 12 rows and no tab over 6 sections; *Cooldown text* (12) and the
  Ready glow tab's 6 declared sections sit at the ceilings, so nothing may join them without a split.

## Findings

Written at `review`, from the captures.

## Taste notes

Written at `review`. Two noted from the code read, citing no rule, for the owner only:

- The Ready glow *X offset* and *Y offset* rows say "How far the glow reaches past the icon's sides",
  which is an outset, not a shift from an anchor; the label follows the glow library's own name for the
  knob.
- The Spells page's per-row **Remove** drops a spell from the list where options-ui-§21's instance acts
  say *Delete <noun>*; the list is not an instance picker, so the rule does not reach it.

## Rulings

Recorded at `review`, one per finding, with the date.

## Fix ledger

Filled at `fix`, one row per finding ruled *fix*.

## Carried forward

None: this is KickCD's first settings review bundle.
