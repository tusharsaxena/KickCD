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
