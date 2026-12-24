# Settings coverage 2026-12-24: mockups

Status: **for the owner's rulings.** Text sketches of each tab that would gain rows, on the two-column grid
(options-ui-§6), new rows marked `[NEW]`, and of each visual knob at its default and at both ends of its
range. Rows not shown are unchanged. Labels are the proposed ones (03_GAP_LIST.md).

## Units > Icons > Annotations (SC-1, SC-2)

```
 Cooldown text
 [x] Show cooldown text                 |
 Font            [Ka0s Prototype v]     | Font size          [ 14 ]---o-----
 [x] Use the skin's font                |
 Font color      [####]                 | [ ] Use class color
 [x] Use the skin's color               |
 Font flags      [From skin v]          | [ ] Font shadow
 [x] Use the skin's shadow              |
 Cooldown text X offset (px) [ 0 ]-o-   | Cooldown text Y offset (px) [ 0 ]-o-     [NEW] SC-1
                                                                     (section: 10 -> 12 rows)
 Charges
 [x] Show charges                       |
 Charges X offset (px) [ -2 ]           | Charges Y offset (px) [ 2 ]
 Font            [Ka0s Prototype v]     | Font size          [ 12* ]---o----    [NEW] SC-2
 [x] Use the skin's font                |                                       [NEW]
 Font color      [####]                 | [ ] Use class color                   [NEW]
 [x] Use the skin's color               |                                       [NEW]
 Font flags      [From skin v]          | [ ] Font shadow                       [NEW]
 [x] Use the skin's shadow              |                                       [NEW]
                                                                     (section: 3 -> 12 rows)
 Tooltip
 [ ] Show tooltip on hover              |
```

`*` The *Font size* default is the size the client's `NumberFontNormal` reports at load, on each client;
12 is drawn here as a stand-in, not a claim. The composer's exact row order and companion placement are its
own; the sketch shows the set.

## Units > Icons > Appearance > States (SC-4, SC-27)

```
 States
 Ready opacity    [1.00]------o         | Cooldown opacity   [0.25]--o-------
 Cooldown tint    [####]                | [ ] Use class color
 [x] Suppress GCD swipe and text        | [x] Show cooldown swipe               [NEW] SC-4
 [x] Dim text with the icon             |                                       [NEW] SC-27
                                                                     (section: 5 -> 7 rows)
```

## Units > Icons > Size and layout (SC-5)

```
 Size
 Primary size (px) [64]                 | Secondary size (fraction of primary) [0.50]
 Gap (px)          [0]                  | Icon zoom          [0.10]
 Secondary block
 Primary icon anchor point [Right v]    | Growth direction   [Down, then right v]
 Rows              [2]                  | Columns            [3]
 X offset (px)     [0]                  | Y offset (px, positive = down) [0]
 Position                                                                      [NEW] SC-5
 X position (px)   [ 0 ]                | Y position (px)    [ 120 ]            [NEW]
                                       (tab: 2 -> 3 sections; Focus shows 260 for Y)
```

## Units > Cast bar > Size and position (SC-5, SC-26)

```
 Size
 [x] Auto-size to icon grid             |
 Cast bar width (px) [250]              | Cast bar height (px) [24]
 Cast bar scale    [1.00]----o----      | Cast bar opacity   [100%]--------o    [NEW] SC-26
                                                                     (section: 3 -> 5 rows)
 Position
 Anchor mode       [Free (drag to move) v]
 X position (px)   [ 0 ]                | Y position (px)    [ 120 ]            [NEW] SC-5, Free only
   -- while Anchor mode is "Anchored", the four anchor rows show instead:
 Anchor on primary icon [...]           | Anchor on cast bar [...]
 X offset (px)     [0]                  | Y offset (px)      [-1]
 Spell icon
 ...
```

## Units > Cast bar > Text > Cast time (SC-3)

```
 Cast time
 [x] Show cast time                     | Cast time format [Remaining / total v]  [NEW] SC-3
 Anchor            [Center v]           |
 X offset (px)     [0]                  | Y offset (px)      [-20]
```

## General > Advanced, a new tab (SC-6, `rework`)

```
 [ Master controls | Simulator | Advanced | Window | Skin | Keybindings ]   <- strip, Advanced [NEW]

 Frame strata      [Medium v]           |                                       [NEW] SC-6
```

A one-row tab is under options-ui-§13's two-line floor; the rework decides whether *Advanced* waits for a
second row, or SC-6 takes the fallback place (a *Layer* subsection on Cast bar > Size and position).

## The visual knobs at their default and at each end

### SC-1, countdown offset (on a 64 px icon)

```
 X -32, Y 0          default 0, 0          X 32, Y 0           X 0, Y 32 (up)
 +--------+          +--------+          +--------+          +---4.2--+
 |        |          |        |          |        |          |        |
4.2       |          |  4.2   |          |       4.2         |        |
 |        |          |        |          |        |          |        |
 +--------+          +--------+          +--------+          +--------+
 (half the text off the left edge)                (half off the right edge)
```

### SC-2, charges badge size (bottom right, offset -2, 2)

```
 size 8                  default (template size)     size 24
 +--------+              +--------+                  +--------+
 |        |              |        |                  |        |
 |        |              |        |                  |      2 |
 |       2|              |      2 |                  |      2 |   (a 24 pt digit fills a
 +--------+              +--------+                  +--------+    quarter of the icon)
```

### SC-3, cast time format (a 3.0 second cast, 0.9 seconds in)

```
 Remaining / total (default)          Remaining
 [=====         Polymorph   2.1 / 3.0]  [=====         Polymorph   2.1]
```

### SC-4, cooldown swipe

```
 Show cooldown swipe on (default)     off
 +--------+                           +--------+
 |\\\\    |  swipe sector drawn,      |        |  no sector; the icon still dims to
 |\\\\ 9.8|  icon dimmed and tinted   |   9.8  |  *Cooldown opacity*, tints and counts
 |\\\\    |                           |        |
 +--------+                           +--------+
```

### SC-26, cast bar scale and opacity (a 250 x 24 bar)

```
 scale 0.5, 100%          default 1.0, 100%            scale 2.0, 100%
 [=====  Poly 2.1/3.0]    [=========  Polymorph  2.1 / 3.0]    [==================  Polymorph   2.1 / 3.0 ...]
 (125 x 12 on screen)                                  (500 x 48 on screen)

 opacity 0%: the bar draws nothing (the row's floor); 50%: half-transparent; 100% (default): as today.
 A non-interruptible cast still hides the bar at every opacity (the mask's "false" arm stays 0).
```

### SC-27, dim text with the icon (Cooldown opacity 0.25)

```
 on (default)                         off
 +--------+                           +--------+
 |\\    |  icon and countdown       |\\    |  icon at 25%, countdown at
 |\\ 9.8|  both at 25%              |\\ 9.8|  full strength
 |\\    |                           |\\    |
 +--------+                           +--------+
```

### SC-6, frame strata

```
 BACKGROUND      LOW        MEDIUM (default)        HIGH
 under most of   under      where it draws today    over the action bars and most
 the UI          unit frames                        unit frames; under dialogs
```

## Added with the rulings (2026-12-24)

The sketches the proposal lacked, written before anything was built (the run lead's instruction): the four
items ruled in from *later* (SC-7, SC-8, SC-9, SC-31) and the General > *Advanced* tab SC-6 opens. Each new
row's default is today's (options-ui-§26).

### Units > Icons > Annotations, with SC-7 and SC-31 (supersedes the Charges block above)

SC-2's composed block, SC-7 and SC-31 together would put 14 rows under one *Charges* heading, past the
12-row ceiling (options-ui-§34). The block takes its own subsection, *Charges font*, the way the countdown's
font sits under *Cooldown text*; the tab goes from 3 to 4 sections.

```
 Cooldown text                                       (as above, with SC-1: 12 rows)
 Charges
 [x] Show charges                       |
 [ ] Show item count                    | Charges anchor point [Bottom right v]   [NEW] SC-31, SC-7
 Charges X offset (px) [ -2 ]           | Charges Y offset (px) [ 2 ]
                                                                     (section: 3 -> 5 rows)
 Charges font                                                                  [NEW] SC-2
 Font            [Ka0s Prototype v]     | Font size          [ 13* ]---o----
 Font color      [####]                 | [ ] Use class color
 Font flags      [From skin v]          | [ ] Font shadow
 [x] Use the skin's font                | [x] Use the skin's color
 [x] Use the skin's shadow              |
                                                                     (section: 9 rows)
 Tooltip
 [ ] Show tooltip on hover              |
```

*Charges anchor point* offers the nine points of the icon (Top left, Top, Top right, Left, Center, Right,
Bottom left, Bottom, Bottom right). The two offsets keep their stored values and measure from the chosen
point, so their tooltips say "from its anchor point" rather than "from the bottom-right corner". *Show item
count* needs *Show charges* (grayed while it is off): an item has no charges, so the badge shows the
carried count instead, for an item icon only.

### SC-7, the charges badge at three anchor points (offsets at their defaults, -2 and 2)

```
 Top left                 Bottom right (default)     Center
 +--------+               +--------+                 +--------+
 |2       |  (offsets     |        |                 |        |
 |        |   still -2,2: |        |                 |   2    |
 |        |   2 px in     |        |                 |        |
 +--------+   from left   +-------2+                 +--------+
              and up)
```

### SC-31, item count (a healthstone icon, 3 carried)

```
 Show item count off (default)   on
 +--------+                      +--------+
 |        |                      |        |
 |  (no   |                      |        |
 |  badge)|                      |       3|   drawn by the charges badge, its font and anchor
 +--------+                      +--------+
```

### Units > Cast bar > General, with SC-9

```
 [x] Enable cast bar                    |
 Orientation       [Horizontal v]       | Growth direction   [Right v]
 [x] Show spark                         | Hold after a cast ends (seconds, 0 = hide at once) [0.0]-o----   [NEW] SC-9
                                                                     (tab: 4 -> 5 rows)
```

Range 0 to 3 seconds, step 0.1. At 0 the bar hides the moment the cast ends, as today. Above 0 the bar
stays, frozen where the cast ended, for that long after the cast's own end (stop, interrupt, failure), then
hides; a new cast replaces it at once. A target or focus change still hides it at once.

```
 hold 0 (default)                       hold 1.0
 cast ends -> [                     ]   cast ends -> [=====  Polymorph  0.0 / 3.0] for 1.0 s -> hidden
             (hidden at once)
```

### Units > Icons, with SC-8: a new first tab, *Visibility* (`rework`)

```
 [ Visibility | Size and layout | Appearance | Annotations | Ready glow ]   <- strip, Visibility [NEW]

 Unit visibility   [Same as General visibility v]   |                              [NEW] SC-8
```

Entries: *Same as General visibility* (the default, so both units follow General > Master controls >
*General visibility* exactly as today), then General visibility's own four, *Always*, *In combat*, *When
the tracked unit is casting* and *When the tracked unit is casting an interruptible spell*. The row is per
unit even while Focus is linked to Target (like the label text and the positions), so a linked Focus still
shows it. It reaches the unit's icon grid, cast bar and label, and its tooltip says so. Stored at the new
key `units.<unit>.visibility`, additive, no migration.

```
 General visibility = When ... casting an interruptible spell
 Target: Same as General visibility  ->  shows on an interruptible target cast (today)
 Focus:  Always                      ->  focus grid always shown; target unchanged
```

### General > Advanced, a new tab (SC-6, `rework`; supersedes the sketch above)

```
 [ Master controls | Simulator | Advanced | Window | Skin ]   <- strip, Advanced [NEW] before Window

 Frame strata      [Medium v]           |                                       [NEW] SC-6
```

One row, accepted by the owner as a one-row tab for now. The page's Defaults tooltip names the tab. KickCD's
General page has no Keybindings tab, so the strip ends at *Skin*.
