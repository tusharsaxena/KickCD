# Candidates: LibKa0s v1.150.0 -> v1.151.0

Read from the library's `CHANGELOG.md` block v1.151.0 and the two API documents it names.

## Delivered by the copy alone

Units > Text label > General > **Label text** is a save box: a Save button inside it, an orange edge until the text is
stored, green after, and typing that a page refresh no longer wipes.

## Candidates

None left to ask about.

- `O.SaveBox` and `W.SaveBox` are for a text box a host draws itself. This addon draws none: the Spells page's add box
  is the library's `O.IdInput` (`settings/Spells_Header.lua:250`, `:261`).
- `draftKey` is for a text row with no path. Both Label text rows have one.
