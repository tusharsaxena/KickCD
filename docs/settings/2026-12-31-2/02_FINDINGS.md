# Settings review 2026-12-31, second pass: findings

## Coverage now

The same as the first pass, on both clients: 113 elements and knobs. 75 are reached by a row, 7 by a library row or spec,
2 by a skin allow row, 20 are on the register and 9 do not apply. **No gap.** No register trigger has fired.

## Missing (SC)

None.

## Misplaced (SL)

None new. SL-1 of the 2026-12-30 bundle is carried forward.

## Badly worded (SR)

### Units > Icons > Ready glow

- **SR-1.** The rows under *Primary glow trigger* and *Secondary glow trigger* do nothing while that trigger is *Never*,
  and most of them do not say so. *Never* is the default, so on a new profile the *Pixel border* and *Offset* rows are gray
  while their tooltips say only "Pixel style only.", with *Pixel border* already picked. Rule: options-ui-§32 and §21 (a
  dependent row says what it needs), #146. Earlier reviews missed it. Kind: wording. Per slot, on Target and Focus alike:
  - the 13 style knobs (`settings/Icons.lua:854`, `units.<u>.icons.<slot>Glow<Knob>`) gray and do not name the trigger;
  - the glow color, its *Use class color* and its *Use the skin's color* do not name it either. The color and its *Use
    class color* rightly stay live (options-ui-§17);
  - *Primary glow style* and *Secondary glow style* do name it, in words of their own: "Not read while Primary glow
    trigger is Never."

  Fix: each ends with the fixed tail "Needs Primary glow trigger." or "Needs Secondary glow trigger.", after its default.

### Checks with no hit

- **Text boxes.** *Label text* is the only text row the addon's own tabs draw, and it is AceGUI's box (options-ui-§36). No
  save box is left in the addon's code.
- **Defaults.** Every schema default equals the stored default on both clients. Every tooltip gives its default after what
  the row does, and only the *Needs* tails follow it. The exceptions are the three color swatches with no short name for
  their color, which options-ui-§32 allows, and the *Skin* tab's rows, which are the library's.
- **Numbers.** Every slider has its range and step, and its default is one of its stops.
- **Labels.** The longest is 37 characters, against a budget of 40.
- **Names, glossary, density, location texts:** nothing changed and nothing found.

## Upstream items

Nothing new to ask. Two are open on `LibKa0s` already:

- LibKa0s#187 holds U-1 of the 2026-12-30 bundle, and the two fade sliders that gray without naming *Fade windows and
  displays*.
- LibKa0s#188 holds the rows under *Show border*, which stay live while it is off. Here that is Icons > Appearance > Border
  and the *Border* section of the two Cast bar state tabs.

## Side findings

None.

## Taste notes

None new.

## For another part

None: all three parts ran.

## Carried forward

| Item | Ruling | Reason |
|---|---|---|
| SL-1, *Icon crop (%)* under the heading *Size* (`SETTINGS:move:Units.Icons/Size and layout`) | later, 2026-12-31 | Not in this release: the row is easy to find where it is. |
| U-1, thin tooltips on some library rows (`SETTINGS:words:LibKa0s/composed rows`) | reported, 2026-12-31 | LibKa0s#187. KickCD gets the fix at a later re-vendor. |
| PF-5, *Unit visibility* on the Icons entry | keep, 2026-12-25 | Placed by the owner's SC-8 ruling; its tooltip names all three displays. |
| PF-28, *Cast time color* under *Font (both texts)* | keep, 2026-12-25 | Part of a composed block, and its label says what it colors. |
| PF-33, tails that name the entry and not the page | keep, 2026-12-25 | On a railed page the entry stands for the page. |
| PF-7, no glossary entry for an icon crop | for the next standard release | options-ui-§33 still has none in v2.154.0. |
| The taste notes of 2026-12-25 and 2026-12-30 | no change | Unchanged since. |
| The Spells page's *Category* column, which drives nothing | ratified | The `architecture-§5` row in `docs/ARCHITECTURE.md`. |
