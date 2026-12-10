# Candidates: LibKa0s v1.130.1 -> v1.131.0

Sources, in the spec's order: `git -C ../LibKa0s log --oneline v1.130.1..v1.131.0` (eight commits, 01_DELTA 3a), the tag's `CHANGELOG.md` block `## v1.131.0 — 2026-12-10`, and the `Since` markers and `Moving to` sections of the moved majors' API documents (`docs/api/Perf/version-18.1.1.14-docs.md`, `docs/api/TooltipBlock/version-3-docs.md`, `docs/api/Options/version-41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.13.3.1.2.5.2-docs.md`). No contract blocker (01_DELTA 3g), so nothing is withheld from this list as one.

## Class A: reached KickCD on the re-vendor alone (delivered, not offered)

1. **Perf minor 18, `(no bucket fired)` (PF-LK-01).** `P.FormatReport` prints the line under the bucket table's header when a record has no buckets. Evidence: CHANGELOG v1.131.0, *An empty bucket table says so*: "What a consumer owes: nothing in code; every perf host takes it at the v1.131.0 re-vendor." KickCD's perf harness (`core/PerfSetup.lua`) calls `P.FormatReport` through the library's own `/kcd perf` verbs, so its next empty capture reads as complete rather than cut off. No host change.
2. **OptionsSkinPicker minor 13 + OptionsSkinPickerQueue minor 3, the close default (PF-LK-04).** Every player close settles a store holding no skin on `Skin:DefaultSkin()`. Evidence: CHANGELOG v1.131.0, *A skin picker closed with no choice leaves the client's default skin*: "What a consumer owes: nothing in code". For KickCD this was already true before the copy, because its `get` (`NS.SkinChoice`, `core/SkinSetup.lua:284-286`) falls back to `NS.DEFAULT_SKIN = Skin:DefaultSkin()` (`core/SkinSetup.lua:129`), so the put-back wore the client default and the settle is a no-op. It is pinned anyway in this run (`tests/test_skin_picker.lua`, *a new profile's close with no choice leaves the client's default skin*), on the real library window, on both clients.

## Class B: host change required

1. **TooltipBlock `perfParent` (PF-LK-02, `NewBlock` field, `docs/api/TooltipBlock/version-3-docs.md`).** Not applicable: KickCD builds no tooltip block (no `LibKa0s-TooltipBlock-1.0` lookup, no `NewBlock` call outside `libs/`). Nothing to offer. Recorded so a later run does not re-derive it.

## Class C: whole-module adoption

None new in this range: no major is new (CHANGELOG v1.131.0: "no major is new"). The unconsumed majors KickCD already declined or never needed (TooltipBlock among them) are unchanged in premise by this range.
