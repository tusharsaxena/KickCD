# Decisions: LibKa0s v1.129.0 -> v1.130.0

No owner was present. The run lead's rulings decide each candidate: adopt every candidate Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/GAPS.md` names for KickCD in a consumer list, plus any other whose value clearly beats its cost; decline the rest with a reason here. This run makes no GitHub writes: a decline worth tracking is a row in that run's `plan-data/side-findings/KickCD.md`, never an issue. Order: a live defect first, then a recorded gap, then new capability, ties by the smaller blast radius.

| # | Candidate | Decision | Basis | Record |
|---|---|---|---|---|
| 2 | `O.RefuseInCombat` on the two settings-page confirmations, and the public name in `Panel_Render.lua` (LG-07) | **adopt** | Live defect: `KICKCD_RESET_ALL` and `KICKCD_RESET_SPELLS` can be accepted mid-combat past the page lock. GAPS.md G-37 sweeps every host with a settings-page StaticPopup. Small, additive. | 04 item 2 |
| 1 | `d.panel.close = "session"`; delete `Host.PinPanel` / `Host.UnpinPanel` (LG-02) | **adopt** | GAPS.md G-21 names KickCD first; the library names KickCD as its adopter. Ends the reach into the unpublished `KickCDSimPanel` frame and its private `closeButton`. | 04 item 1 |
| 3 | `O.PageHeader{ layout = "List" }` for the Spells band (LG-06) | **adopt** | GAPS.md G-36 names KickCD; the library names `settings/Spells_Header.lua`. Ends the hand-acquired bridge and the picker's release inside its own callback. | 04 item 3 |
| 4 | `docs/settings-rework/` in the Documentation map's out-of-scope sentence (LG-13) | **adopt** | GAPS.md G-23 names KickCD (`docs/ARCHITECTURE.md:367`). Documentation only. | 04 item 4 |
| 5 | Composer `needs` on the Cast bar and Text label groups (LG-04) | **not now** | KickCD writes the options-ui-§21 tail on no row; `needs` covers only the composed half, so adopting it alone makes the two tabs less consistent. Worth one dedicated sweep of both pages' dependent rows. | side-findings `KickCD.md`, `RV130-1`, low |
| 6 | `O.Section` with `opts.parent` (LG-08) | **never** | KickCD has no bespoke editor with a hand-built heading (`grep -rn '"Heading"\|H.Section\|O.Section' settings` is empty). Structural, so no tracking row. | this file |

Class C (Callout 8, WaypointArrow 4) is not offered: KickCD looks up neither major and draws neither surface (02_CANDIDATES). Nothing was left unreached.
