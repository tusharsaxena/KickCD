# Summary: LibKa0s v1.130.1 -> v1.131.0

- **Tag:** v1.130.1 -> v1.131.0 (local tag, commit `1eb4f011`, not yet on origin). The base is the tag `CLAUDE.md:44` named (3a), confirmed by the last payload commit `8d16829` and by the payload matching the v1.130.1 extract. Step 0: ok, no base correction. 3h: no unrecorded vendored tag, so no span bundle.
- **Minors moved:** TooltipBlock 2 -> 3, OptionsSkinPicker 12 -> 13, OptionsSkinPickerQueue 2 -> 3, Perf 17 -> 18. No file added or removed, no floor raised, no cross-major skew. Kit stays at revision 74.
- **Free on the copy (class A):** Perf's `(no bucket fired)` line under an empty bucket table (PF-LK-01), and the skin picker's close default (PF-LK-04). KickCD's `get` already fell back to `Skin:DefaultSkin()` (`core/SkinSetup.lua:129, 284-286`), so a close already wore the client default. The library's new settle is a no-op here, and the behavior is now pinned on the real window (below).
- **Contract blocker:** none (3g). No host member's call site moved; `NS.HideSkinPicker` still routes through `O.HideSkinPicker`, which v1.131.0 marks quiet, so a stand-down or profile event still writes nothing.
- **Icons:** `LibKa0s icons:` kept unchanged (14 names). The prune (`lua <extract>/tools/prune-icons.lua .`) removed the same undeclared icon set the v1.130.1 prune removed, so `git status` shows no change under `media/`, and printed `sounds none (no LibKa0s sounds: line); kept 0 file(s), removed 362`. No provenance split, no README credit change, no dead stub mirror, no README provenance line to remove.
- **Refresh file:** none (the provenance line named the previous tag, so this is a new re-vendor).

## Step 4, recorded after the copy
- `cp -r <extract>/LibKa0s/. libs/LibKa0s/` and `cp -r <extract>/testkit/. tests/_kit/`. Both byte diffs (`diff -r`, and so both content diffs) were empty against the whole copy, before the prune. No file was deleted against an `Only in libs/LibKa0s` line (there was none). After the prune, `git status` lists only the four moved library files as modified payload files.
- Provenance: `CLAUDE.md:44` rolled to v1.131.0; the `LibKa0s icons:` line under it is unchanged. `docs/testing.md:17` rolled its source tag to v1.131.0 (kit still revision 74).

## Adopted
Nothing (03_DECISIONS). One host test was added under the same item id, in its own commit: `tests/test_skin_picker.lua`, *Skin picker: a new profile's close with no choice leaves the client's default skin*. A profile with no stored skin, a preview picked, the close control pressed; the worn skin and `NS.SkinChoice`'s skin are `Skin:DefaultSkin()` and `skin.pickerSeen` is true. It passes on Retail (Ka0s Default) and on Forever (WoW Forever). It is a characterization pin: it passed against v1.130.1 too, because KickCD's own fallback already gave this behavior.

## Declined
TooltipBlock `perfParent` (PF-LK-02): never, structural; KickCD builds no tooltip block. No issue filed (this run makes no GitHub writes, and a structural no-op needs none).

## Skipped or unreached
Nothing.

## Gates
| State | luacheck | Retail | WoW Forever | Seeds |
|---|---|---|---|---|
| re-vendor plus the new pin (working tree) | 0/0, 184 files | 1997 passed, 0 failed, 1 skipped | 1987 passed, 0 failed, 11 skipped | OK |

The re-vendor commit alone carries 1996 cases (the count before this run); the pin commit makes 1997 and rolls `docs/test-cases.md` (regenerated with `lua tests/run.lua --list`) and the README badge. No tool was skipped.
