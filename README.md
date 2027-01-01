# KickCD (Retail and Forever)

![Interface](https://img.shields.io/badge/Midnight-12.1.7-purple)
![Interface](https://img.shields.io/badge/Forever-1.60.1-brown)
![CurseForge Version](https://img.shields.io/curseforge/v/1530802)
<br>
[![License](https://img.shields.io/badge/License-MIT-orange)](LICENSE)
[![Standard](https://img.shields.io/badge/Ka0s-WoW_Addon_Standard-yellow)](https://github.com/tusharsaxena/WowAddonStandards)
[![Tests](https://img.shields.io/badge/Tests-2223%2F2223_passing-green)](docs/automated-tests/RESULTS.md)

![KickCD: Is this cast worth a kick?](https://media.forgecdn.net/attachments/2505/189/kickcd-showcase-webp.webp)

KickCD answers one question: is this cast worth a kick? It watches two enemy units, your target and your focus. Each one gets a grid of your own interrupts and cast-stopping crowd control, and every icon runs its cooldown timer and looks clearly ready or not ready. Each one also gets a cast bar showing what that unit is casting (the spell's name and the time left, plus its icon if you turn it on), colored by whether the cast can be interrupted at all. The grid comes already filled in for your class and spec (on WoW Forever, for your class, with each ability at the highest rank you know), so it's useful before you've opened a single settings page.

Focus tracking is on out of the box and copies your target set's styling, so the second pair takes no setting up. Both sets move, resize and lock together. If you don't want focus, switch it off. If you want it to look nothing like your target set, unlink it.

Supports Retail and WoW Forever.

## Screenshots

**_Is this cast worth a kick?_**

![Is this cast worth a kick?](https://media.forgecdn.net/attachments/2505/190/kickcd-showcase-01-jpg.jpg)

**_See the cast, know your kick_**

![See the cast, know your kick](https://media.forgecdn.net/attachments/2505/191/kickcd-showcase-02-jpg.jpg)

**_Two casters, one glance_**

![Two casters, one glance](https://media.forgecdn.net/attachments/2505/192/kickcd-showcase-03-jpg.jpg)

**_Every kick, ready or not_**

![Every kick, ready or not](https://media.forgecdn.net/attachments/2505/193/kickcd-showcase-04-jpg.jpg)

**_Nine skins, one click_**

![Nine skins, one click](https://media.forgecdn.net/attachments/2505/194/kickcd-showcase-05-jpg.jpg)

_[Watch on YouTube](https://youtu.be/-rUhkVdmZfo)_

## Usage

### Getting started

A fresh install puts an icon grid and a placeholder cast bar on screen for your target, and a second pair for your focus. KickCD starts unlocked, and unlocked is its preview: every grid and bar stays up so you have something to drag. There's no separate test mode. `/kcd lock` starts the real behavior, and `/kcd unlock` brings the preview back.

Setting it up takes four steps, in this order: place the sets, check your spells, pick when it shows, and make it look right.

### Positions and drag strips

While unlocked, drag each icon grid where you want it. The cast bar is anchored to its grid's primary icon and moves with it; to drag it on its own, set **Anchor mode** to *Free (drag to move)* on Units → Cast bar → Size and position. If a grid ends up off the edge, `/kcd resetposition` brings both grids back.

Each drag strip ends in three marks: `?` explains the strip, the gear (or a right-click on the strip) opens that grid's or bar's settings, and the X turns it off. The X on a grid turns off the whole unit, the X on a cast bar just that bar, and your settings are kept; the tooltip says how to bring it back.

### The spell list

The grid starts from a list for your class and spec, and shows only what you can cast right now, so it changes when you respec. On the Spells page you add to that list, disable rows you never use, or drag a row by its handle to reorder the icons. Enable more than the grid has room for and the extras are left off, with one warning in chat.

### Visibility

Once you lock, a set only appears while its unit is casting something you can interrupt. **General visibility** on General → Master controls changes that to always, in combat only, or any cast. The ready glow has its own trigger on Units → Icons → Ready glow.

### The Units page and skins

The Units page's rail holds Icons, Cast bar and Text label, and the band across the top picks which unit you're editing. Beside the picker are **Enable this unit** and, for Focus, **Link to Target** and **Copy from Target**. Focus copies your target's look until you untick **Link to Target**. Text label renames, restyles or hides the "Target" and "Focus" tags beside each grid.

`/kcd skin` opens the skin picker, the same window that greets each new profile. Hover over a skin or select it and the grids, cast bars and settings wear it at once; **Apply** keeps it, and closing the picker any other way puts your own skin back. While it's open the grids are unlocked so you can see them, the eye button locks and unlocks them, and closing it restores the lock. Unlocking is a saved setting, so a `/reload` with the picker open leaves the grids unlocked until `/kcd lock`.

### The minimap button

The minimap button opens the settings on a left-click, and a right-click gives you a menu with **Enabled**, **Locked** and **Sim mode**, plus **Open settings** and **Open skin selector**. `/kcd disable` turns the addon off and `/kcd enable` turns it back on. `/kcd resetall` puts every page, position and spec's spell list back to defaults, so keep it for a real fresh start. `/kcd list` prints every setting and its value.

### The simulator

`/kcd sim` opens a step panel and runs one of six made-up fights against your real grid and cast bar: `pull`, a Mythic+ pull (a dungeon pull on WoW Forever), where a cast bar hold keeps each kicked cast frozen a moment; `boss`, a kick rotation where one cast gets pushed back; `miss`, a caster whose shield breaks and goes back up while your kick is on cooldown; `leave`, a party member leaving mid-pull; `friend`, a friendly cast, then a kick you can't use yet (on Retail an Evoker's empowered cast too); and `item`, the first item on your list used beside your kick, gone, back and ready again (it needs an item on the list; with **Show item count** on, the use takes one off the badge). **Sim mode** on Master controls or in the minimap menu opens and closes the same panel.

Start one with `/kcd sim start pull` or from the panel; it plays on its own, one step a second, and you can pause it or click any step to play up to it. **Simulation step delay (seconds)** on the General page's Advanced tab changes the pace. Unlocking shows only the interruptible colors; `miss` shows your Non-interruptible ones. A cyan **Simulation** strip sits along the top of each grid while it runs. Grids and bars fade as usual, and under interruptible-spell visibility the shielded cast in `miss` never shows, even mid-fade. `/kcd sim stop` takes the session's grids, bars and strip away at once.

Nothing is cast, sent or saved, and the simulated party only narrates in chat, because KickCD tracks your cooldowns, not theirs. It won't start in combat, in a group or instance, or while unlocked, and combat, a loading screen, joining a group, unlocking or a profile change stops it.

Everything else is on the addon's page under Settings → AddOns, which `/kcd` on its own (or `/kcd config`) opens, and `/kcd help` (or `/kickcd help`) lists every command.

## How interrupt tracking works

In Midnight the game hides two things from addons during combat: how long is left on a cooldown, and whether an enemy's cast can be interrupted. KickCD doesn't need to read either one. It passes them straight to the game's own drawing (the cooldown sweep, the countdown text, the bar's color and fade), which is allowed to use them, so the grid and the bar stay accurate in the middle of a fight.

The master switch decides first. If the addon is off, nothing is on screen, whatever else you've set.

After that it comes down to a single visibility setting: always, only in combat, only while a tracked unit is casting, or only while a tracked unit is casting something interruptible. Every grid and cast bar follows that one setting unless you give a unit its own (Units → Icons → Visibility), which is why they show, hide, move and lock as a group. Each unit is still judged against its *own* cast, so your focus set can light up for the focus while the target set stays dark. On the default setting, a set stays hidden through a cast you can't stop and appears the instant its unit starts one you can.

The two halves of a set watch opposite ends of the fight. The icon grids watch you. They show your interrupts and cast-stopping crowd control for the class and spec you're playing, and each icon runs its cooldown and shows whether the ability is ready. Both units draw the same cooldowns, because they're your cooldowns, not the enemy's. The cast bars watch the enemy, one bar per unit, colored by whether the cast can be interrupted.

### Key settings

#### Target and focus

Target is tracked whenever the addon is on. Focus is tracked by default and starts linked, copying target's icon and cast-bar styling live. Turn it off with **Enable this unit** in the Units page's band while Focus is picked, or untick **Link to Target** beside it to give it a look of its own.

Position, label text and **Unit visibility** are per-unit whether the link is on or off, and that's why the two sets start well apart. While focus is linked it also mirrors target's label styling and whether the label shows at all. The drag lock, General visibility, the frame strata, and the grids' overall size and transparency are always shared across both units.

#### Visibility (General → Master controls → General visibility)

This is one setting with four values, and the master switch outranks all of them. A unit can override it with **Unit visibility** on Units → Icons → Visibility, which offers the same four plus *Same as General visibility* (the default).

| Value | When a unit's set shows |
| --- | --- |
| Always | Always. |
| In combat | Only while you're in combat. |
| When the tracked unit is casting | Only while that unit is casting or channeling. |
| When the tracked unit is casting an interruptible spell | Only while that unit is hostile and casting something you can interrupt. Casts you can't interrupt stay hidden. (Default.) |

The ready glow has its own version of this setting on Units → Icons → Ready glow: Always, the two "When the tracked unit is casting" choices, and Never to switch the glow off entirely. There is no In combat choice for the glow. Primary and secondary icons can use different triggers.

The same tab sets each glow's style (button, proc, pixel or auto cast), its color and that style's own controls, such as speed, line count and thickness. Primary and secondary icons each have their own set.

#### Cast bar placement (Units → Cast bar → Size and position)

By default the bar is anchored to the grid's primary icon and moves with it; you choose which points connect plus a small offset, and the bar itself can't be dragged. Set it to free and it floats on its own: unlock, drag, lock, and the position is saved. Out of the box it sits just below the grid, lined up with its left edge.

#### Cast bar direction, size and hold (Units → Cast bar → General, and Size and position → Size)

Orientation is horizontal or vertical, and growth direction picks which way the bar fills: right or left when it's horizontal, up or down when it's vertical. Auto-size to icon grid, at the head of Size and position, matches the bar's length to the grid and keeps it matched, so adding, removing or disabling icons resizes the bar in place. The bar's other dimension stays wherever you set it. Size and position also holds the bar's scale and opacity.

**Hold after a cast**, on the General tab, keeps the bar up, frozen where it stopped, for up to 3 seconds after a cast finishes, fails or is interrupted. It starts at 0, which hides the bar at once, and a new cast, or a target or focus change, still replaces or hides it straight away.

#### Cast bar colors (Units → Cast bar → Interruptible and Non-interruptible)

Each tab sets the bar's look for that kind of cast, in four blocks: Fill, Spell name, Background and Border. The spell name's color lives here too, not on the Text tab, so a name can read differently on a cast you can't stop.

#### Icon grid layout (Units → Icons → Size and layout)

**Primary icon anchor point** sets where the block of secondary icons sits relative to the main icon. **Growth direction** sets the order they fill in, and **Rows** and **Columns** set how many fit. Any anchor point works with any growth direction.

#### Fading (General → Window)

The icon grids and cast bars fade in when they appear and fade out when they go, and so do the debug console, the simulator's step panel and the copy windows. **Fade windows and displays** turns it on or off, and the two sliders set how long each way takes, from 0 to 1 second (0.2 to start with; 0 means no fade). A grid fades in to your **Master opacity**, not past it. With General visibility on the interruptible-spell choice, a cast you can't interrupt still never shows, even mid-fade, and a set disappears at once when its cast ends. On the same tab, **Tool window scale** makes the debug console and the copy, simulator, performance and skin picker windows bigger or smaller, from half to double size, without touching your grids.

#### Skins (General → Skin)

KickCD wears one of nine skins, Ka0s Default to start with (WoW Forever on the WoW Forever client), and each profile has its own. A skin restyles the settings pages, drag strips and debug and simulator windows, and on the grids, cast bars and labels it sets the font, bar texture, borders, text and glow colors and shadows. The cast bar's fill colors and the cooldown color carry meaning, so they never follow the skin, and your positions stay yours. Every picker the skin can change on the Units page has a **Use the skin's ...** box beside it; untick one to keep your own pick for that piece. Each **Font flags** menu starts on **From skin**, which follows the Skin tab's **Font outline** (HUD text only by default, all text, or off). The Skin tab can also lay one font or bar texture over the skin's own, leave the settings panel in the game's look (the default), copy the skin to your other Ka0s addons, or hand the look to EllesmereUI.

## FAQ

| Question | Answer |
| --- | --- |
| Does this replace Blizzard's cast bars? | No. It adds its own and leaves Blizzard's alone. If you don't want to see both, hide Blizzard's target and focus cast bars in Edit Mode. |
| Does it track my focus too? | Yes, out of the box, with its own grid and cast bar copying your target set's look. Turn focus off with **Enable this unit** in the Units page's band, with Focus picked, if you only want your target. |
| How do I make focus look different from target? | On the Units page, pick Focus in the band and untick **Link to Target** beside the picker (or press **Copy from Target** first, then edit). |
| I see a "Target" (or "Focus") label on my grid. What is it, and can I change or hide it? | That's the unit's identity label, and Units → Text label controls it. You can set its text, restyle it, attach it to the icon grid or the cast bar, or turn it off. Each unit has its own. While focus is linked it mirrors target's label styling and whether the label shows, but the text stays independent, and Text label → General still lets you edit it. |
| How do I move the grids or cast bars? | Run `/kcd unlock`, drag, then `/kcd lock`; one lock covers every unit. A cast bar drags only when set to move freely, otherwise it follows its grid. `/kcd resetposition` puts both icon grids back; a free cast bar stays put until `/kcd resetall`. |
| Where do my spell defaults come from, and why isn't every spell there? | Each class and spec (on WoW Forever, each class) comes with a starter list, set up the first time you use that character. The grid then shows only the spells you can cast right now, so spells from talents you didn't pick, spells you haven't learned and pet abilities without a pet are hidden. To start over, use `/kcd spells resetall` (all specs) or `/kcd spells reset` (one spec). |
| Can I add my own spells? | Yes, in Settings → Spells or with `/kcd spells add`. On Retail, for the spec you're currently playing, you can only add spells the game already tracks as cooldowns. On WoW Forever you can add anything you or your pet knows. |
| Does it track items or trinkets? | Yes, your own. On the Spells page, set **Add type** to **Item** and type the item's id or name or shift-click its link, or use `/kcd spells add item:id`. A trinket, potion or healthstone then shows its cooldown on the grid while you carry or wear it, and **Show item count** (Units → Icons → Annotations, with Show charges on) adds how many you carry. Items track your own cooldown only, never a party member's. |
| Why won't the settings panel open in combat? | The game blocks it mid-fight. Run `/kcd config` again once combat ends. |
| Are there per-character settings? | Yes, see Settings → Profiles. Every character starts on a shared default, and you can split off a per-character, per-class, per-realm or per-faction profile whenever you like. `/kcd profile` lists your profiles, and `/kcd profile name` switches to one without opening the panel. |
| Does the fill direction change for channels? | Yes. A channel drains the way the matching cast would fill, so a bar that fills to the right during a cast drains to the left during a channel. |
| How do I capture debug info for a bug report? | Follow [Reporting a bug](#reporting-a-bug) below. `/kcd diagnostics` covers the spell list, cooldowns, both grids and cast bars, the interrupt checks and any events your client refused to register. For one of those alone, `/kcd debug spells`, `castbar`, `interrupt` or `events` writes just that snapshot to the same window, even with logging off (add `focus` to `castbar` or `interrupt` for your focus). The window resets on every reload. |
| My fonts, cast bar and borders changed after an update. Can I have the old look back? | Since skins arrived, the grids, cast bars and labels follow the skin's font, bar texture, border, colors and shadows, and the updates that added them switched every profile over. Your own picks are still saved: untick **Use the skin's ...** beside any picker on the Units page and that piece goes back to what you had. |
| Why does the simulator not show my party's kicks? | KickCD tracks your own cooldowns; the simulated party only narrates. Their kicks print as `[sim]` lines in chat and never appear on your grid. |
| Can I measure how much KickCD costs my frame rate? | Yes. `/kcd perf start` begins a run. Play for a while, then `/kcd perf finish` ends and saves it, and `/kcd perf report` writes the summary and a JSON line to copy into the debug window. `/kcd perf` on its own shows where a run stands and lists every step, and the same steps are on a small panel. |

## Troubleshooting

| Symptom | Fix |
| --- | --- |
| The icon grid never appears. | Check three things: the addon is on (`/kcd get enabled` is `true`), your visibility setting fits the situation (`/kcd get visibility`; some modes need combat or a casting target), and your spec has at least one enabled spell that you know. `/kcd diagnostics` lists what it's watching. |
| The icon grid won't drag. | It's locked. Run `/kcd unlock`, drag it, then `/kcd lock`. If unlocking doesn't seem to take, run `/kcd toggle`. |
| The focus set sits on top of my target set. | They start apart, but you can drag them into each other. Run `/kcd unlock`, move one out of the way, then `/kcd lock`. `/kcd resetall` puts every unit back in its starting position. |
| I only want my target, not focus. | On the Units page, pick Focus and untick **Enable this unit**, or run `/kcd set units.focus.enabled false`. Everything focus-related disappears. |
| The cast bar still shows on casts I can't interrupt, even though General visibility is set to the interruptible-spell choice. | If the bar fades out on those casts, it's working as intended: the frame is still there, just invisible. For anything else, run `/kcd diagnostics` while the target is casting and follow [Reporting a bug](#reporting-a-bug). |
| Cooldown text sticks at `0.0` for a few seconds after a spell finishes. | This was fixed and shouldn't come back. If it does, first check that cooldown text is on (Units → Icons → Annotations), then run `/kcd diagnostics` during the stuck moment and follow [Reporting a bug](#reporting-a-bug). |
| The glow on secondary icons flickers or restarts constantly. | That shouldn't happen any more. If it still does, check that the glow trigger is set to one of the two "When the tracked unit is casting" choices, then send a short video with your settings. |
| The settings panel won't open mid-fight. | That's deliberate: the game blocks it in combat. Run `/kcd config` again after the fight. |
| The cast bar won't auto-size to the grid. | Toggle Auto-size off and on, or run `/kcd resetposition`, which puts both icon grids back and refreshes the bar. Auto-size only controls the bar's length; its other dimension stays where you set it. |
| I want a clean slate. | For one page, use that page's **Defaults** button. For one setting, `/kcd reset setting`. For everything but profiles, `/kcd resetall` or General → Master controls → Reset all settings. For just the icon grids' positions, `/kcd resetposition` puts both back. For one spec's spell list, `/kcd spells reset` or the Spells page's Defaults button; for every spec's, `/kcd spells resetall`. |
| Something looks wrong and I want to report it. | Follow [Reporting a bug](#reporting-a-bug) below. |

## Reporting a bug

- Type `/kcd debug on` and reproduce the bug.
- Type `/kcd diagnostics`.
- If the debug window isn't open, open it with `/kcd debug`. Press **Copy**, copy the entire output, and include it with your bug report.

The report is added after the debug trace in the same window, so one copy carries both.

## Issues and feature requests

If you've found a bug or want a feature, file it at [https://github.com/tusharsaxena/KickCD/issues](https://github.com/tusharsaxena/KickCD/issues). All reports and planned work live in the issue tracker, so please post there rather than in comments.

## Version History

| Version | Date | Highlights |
| --- | --- | --- |
| 2.3.0 | 2027-01-02 | - Added Tool window scale on the General page's Window tab. It makes the debug console and the copy, simulator, performance and skin picker windows bigger or smaller, from half to double size, and leaves your grids alone<br>- Updated the Retail starter spell lists: Fire and Frost Mages get Supernova, every Rogue spec gets Gouge and Enhancement Shamans get Thunderstorm. Repentance, Psychic Horror, Discipline's Silence and the Nightborne racial are gone. Lists you already have stay as they are until you run `/kcd spells reset`<br>- The simulator gained a `friend` scenario: a friendly healer's cast you can't kick, then a kick that is off cooldown but not usable. On Retail it ends with an Evoker's empowered cast<br>- The Auto cast frequency sliders for the ready glow can now be dragged back to their default<br>- Clearer settings text: more tooltips say what the default is, and each Ready glow row names the trigger it needs |
| 2.2.0 | 2026-12-26 | - The cast bar can hold for a moment after a cast ends, frozen where it stopped, and gained a time format choice, its own scale and opacity, and X/Y position rows<br>- The icons gained a cooldown text offset, a font and anchor point for the charges badge, an option to show how many of an item you carry, and switches for the cooldown swipe and for dimming the text<br>- Target and focus can each follow their own visibility rule, and a Frame strata setting on General's Advanced tab sets the layer the grids and cast bars draw on<br>- Settings rows that depend on another switch gray out while it is off, the tooltips name each row's default, and the simulator's settings moved to General's Advanced tab<br>- The Spells page is quicker: switching tabs or reopening Settings no longer rebuilds the list |
| 2.1.0 | 2026-12-17 | - Added items to the spell lists: a trinket or a Healthstone you carry or wear shows its cooldown beside your spells. Choose Item in the Spells page's Add type, or use `/kcd spells add item:id`<br>- The icon grids and cast bars fade in and out. The General page gained a Window tab to turn the fade off or set how long it takes<br>- Fixed the icon grid snapping back to full opacity over the Master alpha you set<br>- A large Text Label font now grows away from the icon grid instead of spreading down over the icons<br>- The simulator gained an `item` scenario that plays your item's cooldown beside your kick |
| 2.0.0 | 2026-12-13 | - Added WoW Forever support from the same download. Each class got its own starter list with every spell at the highest rank you know, Tauren got War Stomp, and Feral Charge follows your form<br>- Added skins: nine looks for the grids, cast bars, labels, drag strips and settings pages. A picker asks the first time each profile loads, and `/kcd skin` or the General page's Skin tab changes it later<br>- Added a simulator. `/kcd sim`, the Sim mode box or the minimap menu plays one of four made-up fights on your real grid and cast bar, with a step panel to pick a scenario and step through it<br>- Reorganized the settings: the Grid page became Units, with Enable this unit, Link to Target and Copy from Target in its top band, the cast bar went from eight tabs to five, and each ready glow style got its own controls<br>- Each drag strip got a `?`, a settings gear and an X that turns that display off, and a right-click on the strip opens its settings |
| 1.5.0 | 2026-10-09 | - `/kcd profile` lists your profiles and switches between them from chat<br>- The target-casting glow lights for any cast your target makes, friendly ones included, and clears when the cast ends<br>- Cast bar name truncation counts characters, so accented, Cyrillic and CJK spell names are no longer cut short or garbled<br>- The cast bar no longer sticks to a hidden icon when the icon grid empties<br>- Drag strip tooltips open beside the strip, and the Spells list no longer has a gap |
| 1.4.0 | 2026-09-27 | - A minimap button, also shown in broker displays: left-click opens the settings, right-click toggles Enabled and Locked, and hovering shows the version and state<br>- `/kcd enable` and `/kcd disable` switch the addon on and off without the panel. A disabled addon stands down completely, and a bare `/kcd` opens the settings<br>- `/kcd diagnostics` writes a bug-report snapshot into the debug window<br>- The Icons, Cast bar and Text Label pages are now one Grid page with a Target / Focus picker, and its Defaults button resets only the unit you're editing<br>- Spells are added from a box on the Spells page. The cast bar and grid have drag strips that no longer cover the unit label, and the color and font-flag upgrades now reach every profile |
| 1.3.0 | 2026-09-10 | - The global cooldown is now attributed per spell rather than per log line, so icons stop reading as ready when they are not (#15)<br>- Fixed the cast bar minting a closure on every cast<br>- Debug lines now mark which entries the global cooldown explains<br>- The download is about 7.5 MB smaller, because project-page art no longer ships to players<br>- Updated for game patch 12.1.0 |
| 1.2.1 | 2026-07-26 | - Fixed spell lists being empty on non-English clients. Spec lists are now keyed on Blizzard's spec ID rather than the translated spec name, and existing profiles migrate automatically on load.<br>- The Spells tab's spec dropdown now follows an in-game spec change while settings are open.<br>- The debug log no longer floods with repeated lines while a spell is on cooldown, and the rebuild line now names every watched and skipped spell.<br>- Icons skip redundant repainting as a cooldown ticks down. That's about a third less work per update, with no visual change. |
| 1.2.0 | 2026-07-13 | - Added target and focus tracking. Each unit gets its own icon grid and cast bar, with focus on by default and linked to target's look. New Text Label tab for custom identity labels on any grid or cast bar. Added an on-screen debug window with Copy/Clear buttons, controlled by `/kcd debug on\|off\|toggle\|window` (replacing `/kcd debug log`); debug messages now go there instead of chat and reset each reload. Refreshed the default layout: cast bar under the grid, cast time below it, and the two sets spaced apart. `/kcd resetall` now restores positions; added `/kcd version`. |
| 1.1.0 | 2026-05-03 | - Added texture, font, and border dropdowns with live previews. The settings panel's main page now shows the logo and command list, with breadcrumb headers on subpages. All chat output now uses a single cyan `[KCD]` label. |
| 1.0.1 | 2026-05-02 | - Rebuild only; nothing changed for players. |
| 1.0.0 | 2026-05-02 | - Initial release. Interrupt and CC cooldown icon grid with flexible layout, plus a target cast bar that colors itself by interruptibility and can auto-size to the grid. Five-tab settings panel with full `/kcd` command coverage and per-tab Defaults. Visibility modes (always / in combat / target casting / interruptible only) with a per-icon ready glow. Per-spec spell lists with hover tooltips and known/unknown markers. Saved profiles. |

## Credits

The **?** on the icon grid's and cast bar's drag strips is from [Phosphor](https://phosphoricons.com) by Phosphor Icons (MIT, the Fill weight). The other icons come from
[Open Iconic](https://github.com/iconic/open-iconic) by Waybury, MIT: the drag handles and remove marks on the Spells page,
the settings gear on those strips, the debug console's close, copy, clear, minimize and expand buttons, the
simulator's done check, the skin picker's settings gear and eye, and the small marks drawn beside skinned controls.

The icons ship inside the addon, with their license text beside them.
