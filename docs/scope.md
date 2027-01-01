# Scope

What KickCD is, what's in scope, and what's not. The user-facing contract lives in [README.md](../README.md); this doc records the *boundary* decisions so a fresh contributor can tell whether a feature request is in or out of scope without re-litigating it.

## What KickCD is

KickCD is a WoW addon that tracks the player's interrupt and CC cooldowns and surfaces them on a movable, persistently-visible icon grid, with a sibling cast bar — for **both the player's target and focus unit**, each independently — driven from the same drag lock and visibility settings. Designed as an interrupt rotation helper — not a generic raid-frame replacement.

Both UI pieces are gated by the `db.profile.visibility` mode (`always` / `in_combat` / `target_casting` / `target_casting_interruptible`), which a unit can override with its own `units.<unit>.visibility`; both honor the master enable, the shared lock, and (per-unit, on top of those) each unit's own `units.<unit>.enabled` toggle. The tracked spell list itself stays player-centric (not unit-specific) — target and focus each render the *same* cooldowns against their own cast state. The full message contract between the cooldown poller, the icon grid, the cast bar, and the settings layer is documented in [message-bus.md](message-bus.md); per-unit config resolution (including "focus links to target's styling") lives in `core/Units.lua` (`NS.Units`) — see [schema.md](schema.md#unitsunit-shape).

Target clients: WoW 12.1.7 (Midnight) and WoW Forever 1.60.1, from one codebase ([ARCHITECTURE.md → Per-client features](ARCHITECTURE.md#per-client-features-clients-4)). Mainline branch: `master`. English-only.

Display name in the addon list and the Settings panel: `Ka0s KickCD` (the colored `## Title` field in `KickCD.toc`). The folder, addon ID, slash commands (`/kcd`, `/kickcd`), saved-variable namespace (`KickCDDB`), and global frame names all stay unprefixed `KickCD` for ergonomics — extended for target/focus dual tracking with a `Focus`-suffixed sibling per per-unit frame (`KickCDIconGridFocus`, `KickCDCastbarFocus`); target keeps the exact legacy unsuffixed names. See [common-tasks.md](common-tasks.md#frame-names).

## In scope

- **Cooldown tracking** for the player's interrupt + CC spells, with dynamic add/remove via talent / pet / racial events.
- **Movable icon grid** with anchor + grow model (13 anchor points × 8 grow directions × free row/col dims). Per-icon ready glow via LibCustomGlow. Tracked independently for target and focus (each unit's own enable, position, and — unless linked — appearance).
- **Cast bar** mirroring the tracked unit's (target and/or focus) cast via secret-value-gated `UnitCastingDuration` / `UnitChannelDuration`. Stacked dual widgets render distinct interruptible / uninterruptible appearance via `C_CurveUtil.EvaluateColorValueFromBoolean`.
- **Target + focus dual tracking.** Focus is on by default and links to target's icon grid + cast bar appearance (`units.focus.link`, default on) — or can be styled independently via "Copy from Target" and manual edits (both, with Link to Target, beside the Unit picker in the Units page's band). Position and the identity label's *text* stay independent regardless of link state; the label's styling and its on/off flag follow the link like `icons`/`castbar` do. One shared drag lock and one shared visibility mode still cover both units — see [ARCHITECTURE.md](ARCHITECTURE.md#invariants-worth-not-breaking).
- **Per-class+spec spell list** with default seed plus user add / remove / enable / disable / re-categorize, and **drag-to-reorder** on the Spells page (`LibKa0s-Widgets-1.0`'s `ReorderPool`, `options-ui-§18`) — the order of a list *is* the priority order the grid renders in. CLI parity for every list operation.
- **The player's own items** in the same lists (KickCD#5): a trinket, potion or healthstone row (`{ itemID }`, keyed `"item:N"` by `core/Items.lua`) shows its cooldown while the player carries or wears it. A party member's item cooldown is not observable, so items never track anyone else.
- **The fade** (LibKa0s#98): the icon grids and cast bars fade in on show and out on hide, set on the General page's Window tab (`general.fade` / `fadeIn` / `fadeOut`, `core/FadeSetup.lua`). The same tab's Tool window scale (`general.toolScale`, LibKa0s#167) sizes the library's own windows.
- **Settings panel** integrated into Blizzard's AddOns settings + matching `/kcd` slash CLI for every panel-shaped operation. Schema is the single source of truth — see [settings-panel.md](settings-panel.md).
- **AceDB profiles** (every character starts on the shared `"Default"` profile; user can opt into per-character / per-class / per-realm scope via the Profiles page).

## Out of scope

These have been considered and explicitly declined.

- **Localization.** English only for the addon's own strings: chat output, log lines and the slash CLI's canonical tokens are English on every client. Localization plumbing is a deliberate non-goal.

  This is **not** a license to be locale-*dependent*, which is a different thing and was a real bug (issue #8): persisted keys and lookups must never be derived from a localized string. Spell-list keys are the numeric specID (`Const.SPEC`), class keys are `UnitClass()`'s file token. Localized spec names are accepted as slash-command *input* and shown as dropdown *labels*, but never stored or compared as identity.
- **A separate test mode.** The unlocked view is the preview: while unlocked, every grid and cast bar ignores the visibility mode and the cast bar shows a static placeholder, so *Lock frame* (and `/kcd lock|unlock|toggle`) is the switch. The standard exempts exactly this case from the Test mode row and the `test` verb (`options-ui-§15`, `preview-mode`, v2.49.0). The original TestMode module was removed at commit `59fb5c0`. The placeholder draws the interruptible look only; the uninterruptible one is seen through the simulator's `miss` scenario, which the Non-interruptible tab's *Bar color* tooltip names (test and sim re-look 2026-12-09, TS-2). A listed item (KickCD#5) draws unlocked only in its real state, so its cooldown, its leaving and its coming back are seen through the simulator's `item` scenario, which the Spells page's *Add type* tooltip names (test and sim re-look 2026-12-14, TS-1, TS-7). The fade (the General page's Window tab) draws unlocked at the player's settings, except the interruptible-only visibility mode, which is never active while unlocked; its fade is seen through `miss`, played step by step inside a long fade-in (SIM-30). A session's grids and cast bars fade with the Window tab like live ones, and the stop finishes every fade-out its re-sync starts, so the session's last cast leaves at once with its strip (test and sim re-look 2026-12-16, TS-1, TS-2).
- **Generic raid-frame / unit-frame replacement.** KickCD is scoped to the player's own interrupt rotation; mirroring party / arena cooldowns is out.

  *(**LDB / minimap icon** used to sit on this list and no longer does: `launcher-§1` makes a launcher mandatory for every addon in the collection, and KickCD ships one — `core/LauncherSetup.lua`, one LibDataBroker-1.1 object registered with LibDBIcon-1.0. Left click opens the settings panel; right click opens the options menu, whose Enabled, Locked and Sim mode entries drive `/kcd enable`/`disable`, `/kcd toggle` and `/kcd sim`'s own handlers.)*
- **Per-encounter / per-boss visibility profiles.**

## Default spell coverage

`defaults/Spells.lua` is the per-class+spec default cast-stopper list. The canonical source for "what cast-stoppers does spec X have?" is Baratus's "Class Info - Wow" Google Sheet, **Midnight tab** (`gid=2092737897`):

  https://docs.google.com/spreadsheets/d/1lXIRuETd3s3wxLHE8mOwhXtz0xm71ayhrlYxwi6herU/edit?gid=2092737897

When syncing the defaults to the sheet, only columns **Q, S, T, U, V, X** matter (Interrupt, Stuns ST, Stuns AoE, CC Hard, CC Soft AoE, CC Other). Skip column **R** (Dispels / Soothes — not cast-stoppers) and column **W** (CC AoE Slow — slows don't stop casts in the categories KickCD tracks).

The sheet decides what belongs; the game's own data decides whether an id still exists, which spec can learn it and what it does. `tools/seeds/seeds.py` re-checks every list against one pinned Retail build on wago.tools and records each finding's ruling as data ([validate-seeds.md](validate-seeds.md), KickCD#39). Its first run (2026-11-15, build 12.1.5.70783) corrected two abilities shipped under an id the player never learns: Asphyxiate for Frost and Unholy, and Blinding Light for every paladin spec. On 2026-12-31 the owner ruled on what the second run (2026-12-30, build 12.1.7.71586) had left open: Supernova joined Fire and Frost, Gouge every rogue list and Thunderstorm Enhancement, and four abilities left (Repentance, Discipline's Silence, Psychic Horror and the Nightborne racial Arcane Pulse).

## Spell-list lifecycle and recovery

`Database:BuildSpells` (on Retail; WoW Forever seeds each absent class + spec pair instead, [schema.md](schema.md)) only re-seeds `db.profile.spells` when the WHOLE table is empty (i.e. on first profile creation or after `Database:ResetAllSpells`). Once any class entry exists, subsequent logins leave every spec list alone — including specs the user hasn't customized yet, since clearing every row in an active spec is a deliberate user choice that must survive a reload. This is intentional, not a missing re-seed pass.

If the user later changes their mind and wants defaults back, two slash commands cover the recovery surface:

- `/kcd spells resetall` — wipes every class+spec list and re-seeds from defaults plus the player's racial cast-stopper. Use this for a clean slate.
- `/kcd spells reset [CLASS SPEC]` — restores a single spec list to defaults, plus the player's racial cast-stopper when it is their own class; leaves every other spec untouched. The settings panel's per-spec "Defaults" button (the `KICKCD_RESET_SPELLS` popup) is the GUI entry point for the same recovery.

## Cast-bar removal history

The original cast-bar pipeline (Castbar / Tracker / TestMode modules) was removed at commit `59fb5c0` because its `OnUpdate` did arithmetic on `startTimeMS` / `endTimeMS` from `UnitCastingInfo`, which 12.0 returns as secret values. A fresh `modules/Castbar.lua` was re-added later with explicit secret-value gating (see [castbar.md](castbar.md)) — it now drives the bar entirely via `UnitCastingDuration` / `UnitChannelDuration` (CastingDuration objects whose methods are passed as direct C-method arguments), with stacked dual widgets curve-switched on the secret `notInterruptible` flag for per-state appearance.
