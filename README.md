# KickCD

![WoW](https://img.shields.io/badge/WoW-Midnight_12.1.5_and_Forever_1.60.1-purple)
![CurseForge Version](https://img.shields.io/curseforge/v/1530802)
![License](https://img.shields.io/badge/License-MIT-orange)
![Standard](https://img.shields.io/badge/Ka0s-WoW_Addon_Standard-yellow)
![Tests](https://img.shields.io/badge/Tests-1996%2F1996_passing-green)

Supports Retail and WoW Forever. KickCD answers one question: is this cast worth a kick? It watches two enemy units, your target and your focus. Each one gets a grid of your own interrupts and cast-stopping crowd control, and every icon runs its cooldown timer and looks clearly ready or not ready. Each one also gets a cast bar showing what that unit is casting (the spell's icon, its name and the time left), colored by whether the cast can be interrupted at all. The grid comes already filled in for your class and spec (on WoW Forever, for your class, with each ability at the highest rank you know), so it's useful before you've opened a single settings page.

Focus tracking is on out of the box and copies your target set's styling, so the second pair takes no setting up. Both sets move, resize and lock together. If you don't want focus, switch it off. If you want it to look nothing like your target set, unlink it.

## Screenshots

**_KickCD in Action_**

![KickCD in Action](https://i.ibb.co/8LSRBj0n/kickcd-video-07-compressed.gif)

_[Watch on YouTube](https://youtu.be/-rUhkVdmZfo)_


**_Zoomed in view of the icon grid and cast bar_**

![Zoomed in view of the icon grid and cast bar](https://media.forgecdn.net/attachments/1806/482/kickcd-image-01-addon-png.png)

## Usage

A fresh install puts an icon grid and a placeholder cast bar on screen for your target, and a second pair for your focus. KickCD starts unlocked, and unlocked is its preview: every grid and bar stays up so you have something to drag. There's no separate test mode. `/kcd lock` starts the real behavior, and `/kcd unlock` brings the preview back.

Setting it up takes four steps, in this order.

- Place the sets. While unlocked, drag each icon grid where you want it. The cast bar is anchored to its grid's primary icon and moves with it. To drag the bar on its own, set **Anchor mode** to *Free (drag to move)* on Units > Cast bar > Size and position. If a grid ends up off the edge, `/kcd resetposition` brings both grids back. Each drag strip ends in three marks: `?` explains the strip, the gear opens that grid's or bar's own settings (a right-click anywhere on the strip does the same), and the X turns it off. The X on a grid turns off the whole unit (grid, cast bar and label), the X on a cast bar turns off that bar, and your settings are kept. Its tooltip says how to bring it back: tick the switch again on the Units page, or use the `/kcd set` line it shows.
- Check your spells. The grid starts from a list for your class and spec, and it only shows what you can cast right now, so it changes when you respec. The Spells page is where you add to that list, disable rows you never use, or drag a row by its handle to reorder the icons. Enable more than the grid has room for and the extras are left off, with one warning in chat.
- Pick when it shows. Once you lock, a set only appears while its unit is casting something you can interrupt. **General visibility** on General > Master controls changes that to always, in combat only, or any cast. The ready glow has its own trigger on Units > Icons > Ready glow.
- Make it look right. The Units page's rail holds Icons, Cast bar and Text label, and the band across the top picks which unit you're editing. Beside the picker are **Enable this unit**, which turns that unit off, and, for Focus, **Link to Target** and **Copy from Target**. Focus copies your target's look until you untick **Link to Target**. Text label renames, restyles or hides the "Target" and "Focus" tags beside each grid.

The minimap button opens the settings on a left-click, and a right-click gives you a menu with **Enabled**, **Locked** and **Sim mode**, plus **Open settings** and **Open skin selector**. `/kcd disable` turns the addon off without opening anything, and `/kcd enable` turns it back on. `/kcd resetall` puts every page, position and spec's spell list back to defaults, so keep it for when you really want a fresh start. To see every setting and its value without clicking through the pages, run `/kcd list`.

`/kcd skin` opens the skin picker. Hover over a skin or select it and the grids, cast bars and settings wear it at once; **Apply** keeps it, and closing the picker any other way puts your own skin back. The picker previews in unlock mode: locked grids are unlocked while it is open, the eye button locks and unlocks them, and closing it puts the lock back as it was. Skins below says what a skin changes.

Everything else is on the addon's page under Settings → AddOns, and `/kcd` on its own opens it. `/kcd help` (or `/kickcd help`) lists every command.

### Simulator

`/kcd sim` opens a step panel and runs one of four scenarios against your real grid and cast bar: a Mythic+ pull (a dungeon pull on WoW Forever), a boss kick rotation where one cast gets pushed back, a caster whose shield breaks and later goes back up while your kick is on cooldown, and a party member leaving mid-pull. Start one with `/kcd sim start pull` (or `boss`, `miss`, `leave`) or from the panel, and it plays on its own. Unlocking shows the cast bar's interruptible colors only, so `miss` is also the way to see your Non-interruptible colors on the bar. You can pause it and click any step to play up to it, and **Simulation step delay (seconds)** on the General page's Simulator tab sets how long it waits between steps (1 second to start with, from the next step).

The panel stays open while the simulation runs, so you can always see one is on, and a cyan **Simulation** strip sits along the top of each icon grid (and of a cast bar you placed on its own) whenever that grid shows, so you can tell simulated cooldowns from real ones. Nothing is cast, sent or saved, and your settings aren't touched. It won't start in combat, in a group or an instance, or while the grids are unlocked, and combat, a loading screen or joining a group stops it. While it runs, `/kcd resetall` and the spell-list resets wait for you to stop it first. `/kcd sim stop` ends it and brings back your real target, focus and cooldowns. The **Sim mode** box beside **Lock frame** on the General page's Master controls does the same as `/kcd sim`: tick it to open the step panel, untick it to stop the simulation and close the panel. It shows ticked while the step panel is open or a simulation runs, and unticked when neither is; the minimap button's right-click **Sim mode** entry reads the same. The party in a scenario is made up (the Ka0s addons' shared sample characters, Samplehunter, Sampleblade, Mockflame and Mockshield) and only narrates in chat, because KickCD tracks your own cooldowns, not your party's.

## How interrupt tracking works

In Midnight the game hides two things from addons during combat: how long is left on a cooldown, and whether an enemy's cast can be interrupted. KickCD doesn't need to read either one. It passes them straight to the game's own drawing (the cooldown sweep, the countdown text, the bar's color and fade), which is allowed to use them, so the grid and the bar stay accurate in the middle of a fight.

The master switch decides first. If the addon is off, nothing is on screen, whatever else you've set.

After that it comes down to a single visibility setting: always, only in combat, only while a tracked unit is casting, or only while a tracked unit is casting something interruptible. Every grid and cast bar follows that one setting, which is why they show, hide, move and lock as a group. Each unit is still judged against its *own* cast, so your focus set can light up for the focus while the target set stays dark. In "interruptible only" mode a set stays hidden through a cast you can't stop and appears the instant its unit starts one you can.

The two halves of a set watch opposite ends of the fight. The icon grids watch you. They show your interrupts and cast-stopping crowd control for the class and spec you're playing, and each icon runs its cooldown and shows whether the ability is ready. Both units draw the same cooldowns, because they're your cooldowns, not the enemy's. The cast bars watch the enemy, one bar per unit, colored by whether the cast can be interrupted.

### Key settings

These are the settings that change the most about how KickCD looks and behaves.

#### Target and focus

Target is tracked whenever the addon is on. Focus is tracked by default and starts linked, copying target's icon and cast-bar styling live. Turn it off with **Enable this unit** in the Units page's band while Focus is picked, or untick **Link to Target** beside it to give it a look of its own.

Position and label text are per-unit whether the link is on or off, and that's why the two sets start well apart. While focus is linked it also mirrors target's label styling and whether the label shows at all. The drag lock, the visibility mode, and overall size and transparency are always shared across both units.

#### Visibility (General > Master controls > General visibility)

This is one setting with four values, and the master switch outranks all of them.

| Value | When a unit's set shows |
| --- | --- |
| `always` | Always. |
| `in_combat` | Only while you're in combat. |
| `target_casting` | Only while that unit is casting or channeling. |
| `target_casting_interruptible` | Only while that unit is hostile and casting something you can interrupt. Casts you can't interrupt stay hidden. (Default.) |

The ready glow has its own copy of this setting on Units > Icons > Ready glow, with the same four choices plus `never` to switch the glow off entirely. Primary and secondary icons can use different triggers.

The same tab sets each glow's style (button, proc, pixel or auto cast), its color, and that style's own controls: how fast it moves, how many lines or sparkles it draws, how thick or long they are, how far the glow reaches past the icon, and whether the proc glow opens with a burst. Only the chosen style's controls are active, and a change shows on a glowing icon straight away. Primary and secondary icons each have their own set.

#### Cast bar placement (Units > Cast bar > Size and position)

The default is anchored to the primary icon. The bar sticks to the main icon in the grid and moves with it, and you choose which points connect plus a small offset. You can't drag the bar itself in this mode. The other option is free, where the bar floats on its own: unlock, drag, lock, and the position is saved. Out of the box the bar sits just below the icon grid, lined up with its left edge.

#### Cast bar direction and auto-size (Units > Cast bar > General, and Size and position > Size)

Orientation is horizontal or vertical, and growth direction picks which way the bar fills: right or left when it's horizontal, up or down when it's vertical. Auto-size to icon grid, at the head of Size and position, matches the bar's length to the grid and keeps it matched, so adding, removing or disabling icons resizes the bar in place. The bar's other dimension stays wherever you set it.

#### Cast bar colors (Units > Cast bar > Interruptible and Non-interruptible)

Each tab sets the bar's look for that kind of cast, in four blocks: Fill, Spell name, Background and Border. The spell name's color lives here too, not on the Text tab, so a name can read differently on a cast you can't stop.

#### Icon grid layout (Units > Icons > Size and layout)

The primary anchor sets where the block of secondary icons sits relative to the main icon. The grow direction sets the order they fill in, and Rows × Cols sets how many fit. Any anchor works with any grow direction.

If you enable more spells than the grid can hold, the extras are left off and you get one warning in chat, so you can make room or trim the list.

#### Skins (General > Skin)

KickCD wears one of nine skins, Ka0s Default to start with (WoW Forever on the WoW Forever client). A skin changes the settings pages, the drag strips and the debug and simulator windows, and on the grids, cast bars and labels it changes the font, the cast bar's texture and the borders, the text and glow colors and the shadows, plus the outline and the text size that go with its font. The cast bar's fill colors and the cooldown tint carry a meaning, so they never follow, and your positions stay yours. Every font, texture, border and color picker the skin can change on the Units page has a **Use the skin's ...** box beside it, and so does each Font shadow. Untick one to keep your own pick for that piece. While a text uses the skin's font, its size is scaled so it reads as wide in every skin as it does in Ka0s Default; your stored size never changes. Each **Font flags** menu starts on **From skin**, which follows the Skin tab's **Font outline**: on HUD text only (the default), on all text, or off. Pick any other flag and it stays. The Skin tab can also lay one font or one bar texture over the skin's own, and each list shows its entries as they will look (choosing another skin puts both back to that skin's own), leave the settings panel in the game's look (the default), copy the skin to your other Ka0s addons, or hand the look to EllesmereUI. Each profile has its own skin, and a small window offers you one the first time each profile loads, with the same font, texture, outline and scope choices as the tab. `/kcd skin` opens that window again whenever you want it. If your grids are locked when the window opens, it unlocks them so you can see the skin on them, and its eye button locks and unlocks them while you choose; closing the window puts the lock back the way it was. Unlocking is a saved setting, so a `/reload` with the window open leaves the grids unlocked until `/kcd lock`.

## FAQ

| Question | Answer |
| --- | --- |
| Does this replace Blizzard's cast bars? | No. It adds its own and leaves Blizzard's alone. If you don't want to see both, hide Blizzard's target and focus cast bars in Edit Mode. |
| Does it track my focus too? | Yes, out of the box, with its own grid and cast bar copying your target set's look. Turn focus off with **Enable this unit** in the Units page's band, with Focus picked, if you only want your target. |
| How do I make focus look different from target? | On the Units page, pick Focus in the band and untick **Link to Target** beside the picker (or press **Copy from Target** first, then edit). |
| I see a "Target" (or "Focus") label on my grid. What is it, and can I change or hide it? | That's the unit's identity label, and Units > Text label controls it. You can set its text, restyle it, attach it to the icon grid or the cast bar, or turn it off. Each unit has its own. While focus is linked it mirrors target's label styling and whether the label shows, but the text stays independent, and Text label > General still lets you edit it. |
| How do I move the grids or cast bars? | Run `/kcd unlock`, drag, then `/kcd lock`. One lock covers every unit. An icon grid always drags when unlocked. A cast bar drags only when it's set to move freely; when it's anchored, it follows its grid. `/kcd resetposition` puts both icon grids back in their default spots. A cast bar that moves freely stays where you left it, and `/kcd resetall` resets that too. |
| Where do my spell defaults come from, and why isn't every spell there? | Each class and spec (on WoW Forever, each class) comes with a starter list, set up the first time you use that character. The grid then shows only the spells you can cast right now, so spells from talents you didn't pick, spells you haven't learned and pet abilities without a pet are hidden. To start over, use `/kcd spells resetall` (all specs) or `/kcd spells reset` (one spec). |
| Can I add my own spells? | Yes, in Settings → Spells or with `/kcd spells add`. On Retail, for the spec you're currently playing, you can only add spells the game already tracks as cooldowns. On WoW Forever you can add anything you or your pet knows. |
| Does it track items or trinkets? | Not yet. It tracks spells only. |
| Why won't the settings panel open in combat? | The game blocks it mid-fight. Run `/kcd config` again once combat ends. |
| Are there per-character settings? | Yes, see Settings → Profiles. Every character starts on a shared default, and you can split off a per-character, per-class, per-realm or per-faction profile whenever you like. `/kcd profile` lists your profiles, and `/kcd profile name` switches to one without opening the panel. |
| Does the fill direction change for channels? | Yes. A channel drains the way the matching cast would fill, so a bar that fills to the right during a cast drains to the left during a channel. |
| How do I capture debug info for a bug report? | Follow [Reporting a bug](#reporting-a-bug) below. `/kcd diagnostics` writes one report into the debug window, after your trace. It covers the spell list, cooldowns, both grids and cast bars, the interrupt checks and any events your client refused to register. If you only need one of those, the single snapshots (`/kcd debug spells`, `/kcd debug castbar`, `/kcd debug interrupt`, `/kcd debug events`) and `/kcd spells list` write to the same window, even with logging off, and chat says how many lines they wrote. `castbar` and `interrupt` show your target, or your focus if you add `focus`; with no such unit they just say `no target` (or `no focus`) in chat. The window resets on every reload. |
| My fonts, cast bar and borders changed after an update. Can I have the old look back? | Since skins arrived, the grids, cast bars and labels follow the skin's font, bar texture and border, and that update switched every profile over once. On Ka0s Default that means the Prototype font, the Ka0s Default bar and a flat 1 px border on the icons and the cast bar. Your own picks are still saved: untick **Use the skin's ...** beside any picker on the Units page and that piece goes back to what you had. Your colors and shadows joined them in a later update, which ticked every box again, the font ones too. Nothing you picked is lost: untick a box and your own font, color or shadow comes back, and it stays that way. |
| Why does the simulator not show my party's kicks? | KickCD tracks your own cooldowns; the simulated party only narrates. Their kicks print as `[sim]` lines in chat and never appear on your grid. |
| Can I measure how much KickCD costs my frame rate? | Yes. `/kcd perf start` begins a run. Play for a while, then `/kcd perf finish` ends and saves it, and `/kcd perf report` writes the summary and a JSON line to copy into the debug window. `/kcd perf` on its own shows where a run stands and lists every step, and the same steps are on a small panel. |

## Troubleshooting

| Symptom | Fix |
| --- | --- |
| The icon grid never appears. | Check three things: the addon is on (`/kcd get enabled` is `true`), your visibility setting fits the situation (`/kcd get visibility`; some modes need combat or a casting target), and your spec has at least one enabled spell that you know. `/kcd diagnostics` lists what it's watching. |
| The icon grid won't drag. | It's locked. Run `/kcd unlock`, drag it, then `/kcd lock`. If unlocking doesn't seem to take, run `/kcd toggle`. |
| The focus set sits on top of my target set. | They start apart, but you can drag them into each other. Run `/kcd unlock`, move one out of the way, then `/kcd lock`. `/kcd resetall` puts every unit back in its starting position. |
| I only want my target, not focus. | On the Units page, pick Focus and untick **Enable this unit**, or run `/kcd set units.focus.enabled false`. Everything focus-related disappears. |
| The cast bar still shows on casts I can't interrupt, even in "interruptible only" mode. | If the bar fades out on those casts, it's working as intended: the frame is still there, just invisible. For anything else, run `/kcd diagnostics` while the target is casting and follow [Reporting a bug](#reporting-a-bug). |
| Cooldown text sticks at `0.0` for a few seconds after a spell finishes. | This was fixed and shouldn't come back. If it does, first check that cooldown text is on (Units > Icons > Annotations), then run `/kcd diagnostics` during the stuck moment and follow [Reporting a bug](#reporting-a-bug). |
| The glow on secondary icons flickers or restarts constantly. | That shouldn't happen any more. If it still does, check that the glow trigger is set to one of the "target casting" options, then send a short video with your settings. |
| The settings panel won't open mid-fight. | That's deliberate: the game blocks it in combat. Run `/kcd config` again after the fight. |
| The cast bar won't auto-size to the grid. | Toggle Auto-size off and on, or run `/kcd resetposition`, which puts both icon grids back and refreshes the bar. Auto-size only controls the bar's length; its other dimension stays where you set it. |
| I want a clean slate. | For one page, use that page's **Defaults** button. For one setting, `/kcd reset setting`. For everything but profiles, `/kcd resetall` or General > Master controls > Reset all settings. For just the icon grids' positions, `/kcd resetposition` puts both back. For one spec's spell list, `/kcd spells reset` or the Spells page's Defaults button; for every spec's, `/kcd spells resetall`. |
| Something looks wrong and I want to report it. | Follow [Reporting a bug](#reporting-a-bug) below. |

## Reporting a bug

- Type `/kcd debug on` and reproduce the bug.
- Type `/kcd diagnostics`.
- If the debug window isn't open, open it with `/kcd debug`. Press **Copy**, copy the entire output, and include it with your bug report.

The report is added after the debug trace in the same window, so one copy carries both.

## Issues and feature requests

If you've found a bug or want a feature, file it at [https://github.com/tusharsaxena/kickcd/issues](https://github.com/tusharsaxena/kickcd/issues). All reports and planned work live in the issue tracker, so please post there rather than in comments.

## Version History

| Version | Date | Highlights |
| --- | --- | --- |
| Unreleased | Unreleased | - Runs on WoW Forever as well as Retail, from the same download. There each class gets its own starter list with every spell at the highest rank you know, Tauren get War Stomp, and Feral Charge follows your form<br>- Skins: nine looks for the grids, cast bars, labels, drag strips and settings pages. A picker asks the first time each profile loads, and `/kcd skin`, the minimap menu's **Open skin selector** or the new Skin tab on the General page change it any time. Every font, texture, border and color on the Units page follows the skin until you untick its **Use the skin's** box. On WoW Forever a new profile wears the WoW Forever skin<br>- Simulator: `/kcd sim`, the **Sim mode** box next to **Lock frame** or the minimap menu plays one of four made-up fights on your real grid and cast bar, with a step panel to pick a scenario and jump between steps. **Simulation step delay** on the General page's Simulator tab sets its pace, and a cyan strip marks each grid while it runs<br>- Each ready glow style has its own controls: speed, line count, thickness, length, how far it reaches past the icon and the proc burst, set separately for primary and secondary icons<br>- Each drag strip ends in `?`, a settings gear and an X. The X turns off that unit or cast bar, and a right-click on the strip opens its settings<br>- The Grid page is now called Units. **Enable this unit**, **Link to Target** (was **Use same styling as Target**) and **Copy from Target** (was **Copy styling from Target**) moved from the General page to the band at the top of the Units page<br>- The Icons tabs are now Size and layout, Appearance, Annotations and Ready glow, and the Cast bar's eight tabs are now five: General, Size and position, Text, Interruptible and Non-interruptible<br>- On the cast bar's Interruptible and Non-interruptible tabs the **Bar** block is now **Fill**, followed by Spell name, Background and Border. The Text label's **Label color** is now **Font color**, and the General page's tabs read Master controls, Simulator, Skin<br>- The debug snapshots write to the debug window and say in chat how many lines they wrote, and hovering an icon opens its tooltip beside the grid<br>- Switching, copying or resetting a profile with the settings open updates the open page at once, and a confirmation popup can't be accepted in combat |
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
the settings gear on those strips, the debug console's close, copy and clear buttons, the
simulator's done check, the skin picker's settings gear and eye, and the small marks drawn beside skinned controls.

The icons ship inside the addon, with their license text beside them.
