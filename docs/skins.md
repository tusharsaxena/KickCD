# Skins

How KickCD wears a skin: the `LibKa0s-Skin-1.0` seam, the `skin.*` keys and the Skin tab, the HUD's
"Use the skin's ..." companions, the one-time HUD style reset, the first-run skin picker and what a
skin never touches. Moved out of [ARCHITECTURE.md](ARCHITECTURE.md#skins) to keep the hub near
documentation-§3's roughly-400-line size (KCD-12); a Tier 3 doc, registered in its Documentation map.

KickCD wears a skin (skinning-§1 to §7), adopted in the 2026-10-29 skinning rollout
(Ka0sAddonsCommonTasks `docs/2026-10-29-SKINNING_ROLLOUT/`, KC-01 to KC-04). LootHistory is the
collection's reference adopter, and every piece below copies its shape.

- **The seam.** `core/SkinSetup.lua` registers the owner `"KickCD"` (the folder name) at file load with
  its read and write seams (`NS.SkinChoice`, `NS.WriteSkinChoice`, both through `NS.Settings.Store`, so
  a pick lands like any other setting) and publishes `NS.Skin`, the owner's facade (`Skin:For`). Its
  call-site helpers: `NS.SkinColor` (a color token with the arity the literal had), `NS.SkinEscape` (a
  token as a `|cffrrggbb` escape, byte-rounded, so markup keeps its bytes on Ka0s Default),
  `NS.SkinResolve` (a HUD media pick as drawn), `NS.OnSkinLooksChanged` (a HUD module's repaint) and
  `NS.SkinPaintAce` / `NS.SkinPaintAceTree` / `NS.SkinOnRelease` (the AceGUI widgets this addon acquires
  itself), and `NS.SkinPanelPainted` (whether the settings pages wear the skin, which gates the Spells
  rows' icon edge). It registers **one owner token**, `kc.glow`, the ready glow's color: every other
  color it draws is one a library token holds exactly. Without the library its degraded arm answers every facade name
  (painting names are no-ops) from `NS.SKIN_FALLBACK`, the host copy of the Ka0s Default tokens it
  reads, which `tests/test_surface_parity.lua` holds to the live library key for key and value for
  value.
- **The stored choice.** Eight profile keys, `skin.source`, `.skin`, `.ignorePanel`, `.ignoreFonts`,
  `.font`, `.texture`, `.outline` and `.pickerSeen` ([schema.md](schema.md)), each a `skipRender` schema row (so
  `/kcd get|set` validate them) drawn by the library's Skin tab (`H.AppearanceTab`, key `Appearance`,
  labeled *Skin*), the General page's last tab, after Advanced and Window ([settings-panel.md](settings-panel.md)).
  Each row's `onChange` applies only its own half, so a tab pick or another addon's copy is one
  effective `Skin:SetChoice`. The eight are on the schema seam's `resetExempt`: the General page's
  Defaults restores Master controls and leaves the skin; *Reset all settings*, a profile reset, takes it
  back to Ka0s Default.
- **Repaint flow.** `NS.ApplySkinChoice()` applies the stored pair, Scope and overrides right after
  `Database:Init` in `NS:OnInitialize` (before any module builds a frame) and in every
  `Database:OnProfileChanged`, before anything rebuilds. `Skin:SetChoice` resolves the skin, repaints
  every frame recorded for this owner and then fires `OnLooksChanged`. Nothing skin-related keys off
  `Ka0s_KickCD_ConfigChanged`; the bus stays five messages.
- **The HUD (skinning-§6, KC-03).** The icon grids, cast bars and labels are config-driven and never
  recorded: a pooled icon, or a bar whose tint a curve writes on a secret value, must not be handed to a
  recording primitive. Each HUD media pick has a **"Use the skin's ..."** companion beside it (nine per
  unit, from the composers' `fromSkin`, default true, decision X3), and the config paths
  (`IconGrid:Layout` → `ApplyAppearance` / `ApplyTextConfig`, `Castbar:Reskin`, `UnitLabel:Apply`, never
  the 0.1 s ticker) draw `NS.SkinResolve(token, pick, companion)`: the skin's token while the companion
  is set, the stored pick otherwise. Sizes stay stored (cause L11), and the colors and shadows follow too
  (see **The colors and the shadows** below). Every HUD border follows the icon family
  (`icon.borderStyle` and `icon.borderSize`, so the skin sets its thickness too): the icon border, and
  both cast-bar states' borders (KC-A1, the owner's ruling: they followed `bar.borderStyle`, which was
  `None` in every skin then, so the reset left the cast bar with no edge; now it keeps the skin's flat
  icon-style edge, Solid 1 px in every skin since LibKa0s v1.85.0's R3-FIX). The panel and the HUD agree: the three `BorderGroup`s
  take `fromSkin = "icon"` and `Castbar.BorderStyle` / `Castbar.BorderSize` in
  `modules/Castbar_Skin.lua` resolve the same two tokens. That thickness is the one size that
  follows the skin, a departure taken with the library's icon-family contract
  (`O.BorderGroup{ fromSkin = "icon" }`, C13, which grays the thickness slider while the box is
  ticked): a player who chose a 3 or 4 px border draws the skin's 1 px until they untick
  the box. The texts follow `hud.font`, each skin's own HUD face since LibKa0s v1.81.0 (R-4), as
  LibKa0s v1.83.0 left them (D-06): Prototype under Ka0s Default, Expressway under Obsidian, Open Sans
  Semibold under Azeroth, Avant Garde under Glass, Doris PP under High Contrast, Emblem under Ember,
  Segoe UI Semibold under WoW Midnight, Fira Sans SemiBold under WoW Forever and the shipped Ka0s
  Ubuntu under WoW Default (LibKa0s R3-L6; Ka0s Friz Quadrata TT before, which v10 moves a stored pick of);
  the charges badge takes `hud.font`'s face too while its own box is ticked, at the stored Charges font
  size, which defaults to `NumberFontNormal`'s. While
  the Scope's **Ignore fonts** is on, the library's `S.Resolve` answers each text's stored pick for
  `hud.font` whatever its box says (R-1), so every HUD text draws its own face and the badge, its box
  still ticked, draws `NumberFontNormal`'s rather than its stored pick; `NS.SkinResolve` needs no gate of its own. `core/MediaSetup.lua` registers
  LibSharedMedia's `"Solid"` border (the flat `WHITE8X8` edge the skins name). `IconGrid`, `Castbar` and
  `UnitLabel` subscribe to `OnLooksChanged` and re-run their config path, guarded on the stand-down; the
  cast bar's structure signature signs the resolved picks, so a skin switch rebuilds what moved.
- **The colors and the shadows (FS-KC-FLIP, the owner's rulings of 2026-11-01, causes D2, D4, D5, D6).**
  Reversing X4, each color and shadow has a **"Use the skin's color"** or **"Use the skin's shadow"**
  bool of its own (seventeen per unit, in each composed block's `extra`, default true), and the HUD draws
  through `NS.SkinHudColor`: a class color that resolved first, then the skin's while the box is
  ticked, then the stored swatch, so an unresolved class (an NPC, no target) follows the skin (LibKa0s
  `FollowColor`, options-ui-§17, FB-KC-01). Unlocked or in Sim mode, a Target or Focus surface with no
  such unit resolves the player (`NS.ClassStandIn`), and the label and the cast bar's colors repaint on
  PLAYER_TARGET_CHANGED and PLAYER_FOCUS_CHANGED. Text is `hud.text` (`S.HudTextColor`), the unit label `hud.label` (`S.HudLabelColor`),
  backgrounds `bar.bg`, borders `icon.border`, and the ready glow the owner token `kc.glow`: yellow
  under Ka0s Default, `glow.color` everywhere else, so Ka0s Default keeps every pixel. The charges badge
  has its own boxes since SC-2 and follows `hud.text` while its color box is ticked. Shadows go through `S.HudFont`, the only way a 12.0.7 client
  draws one, on all HUD text; the cast bar's structure signature signs `S.HudShadow`'s answers
  (`Castbar.ShadowKey`), so a skin that moves only the shadow still redraws it. **Meaning stays:** the
  cooldown tint and the cast bar's interruptible and non-interruptible fills have no companion.
- **Gloss (cause A3).** Both cast-bar states call `S.BarGloss` with their own
  `statusBarTextureFromSkin`, so a skin with `bar.gloss` (Glass) shines the fill and a state on the
  player's own texture stays plain.
- **Font outline, From skin and the HUD size (LibKa0s v1.82.0, KC-01).** The Skin tab's Font outline
  is `skin.outline` (`hud`, the default since LibKa0s v1.83.0, D-10; `all`; `off`), stored through the write seam's
  `media.outline` and applied with `Skin:SetOutline` beside the pair, the Scope and the overrides
  (`NS.ApplySkinOutline`, at load and on every profile event). Every Font flags row leads with
  **From skin** (`"@skin"`, the composer's `flagsFromSkin`) and defaults to it; the HUD draws a
  stored flag through `NS.SkinFontFlags` (the facade's `S.FontFlags`: From skin follows the Font
  outline, a pick wins), and the one-time v6→v7 step moved a stored `OUTLINE`, the old default, onto
  From skin per profile ([schema.md](schema.md)). A text on the skin's face draws its stored size
  through `NS.SkinHudSize` (`S.HudFontSize`), scaled to the skin's HUD face so it is as wide in
  every skin as in Ka0s Default; on its own face, or under Ignore fonts, it draws the stored size.
  The charges badge takes its own flags row (From skin by default) and its scaled stored size, and, while
  its shadow box is ticked, the skin's `hud.shadow` through `S.HudFont` like the countdown beside it (SD-SK-KC.1, cause D6), where
  a raw `SetFont` had kept the template's shadow under every skin. The
  cast bar's signature signs the resolved size and flags too. `/kcd skin` (a feature verb, refused
  while disabled) opens the picker through `O.SkinVerb` (`NS.RunSkinVerb`).
- **The one-time HUD style reset (owner ruling O2).** Adopting skins put every companion on the skin
  once, for every player: `Database:MigrateHudSkin`, the v5→v6 step, per profile and recorded per
  profile in `skin.hudReset`, so a companion the player turns off afterwards stays off
  ([schema.md](schema.md#migration-the-one-time-hud-style-reset-v5--v6)). The v7→v8 step
  (`Database:MigrateSkinFontPicks`, KC-03 of the 2026-10-30 skin fonts run, the owner's ruling D-15)
  then turns "Use the skin's font" back off, once per profile (`skin.fontPicksKept`), on every HUD
  text whose stored face is the player's own pick (not the default, not the worn skin's HUD face,
  not a pre-v1.82.0 skin face), so a face such as the owner's Ka0s Kait came back. The v8→v9 step
  (`Database:MigrateFullSkin`, `Skin.FollowOnce`, recorded in `skin.fullSkinReset`) then puts every
  companion and Font flags row on the skin once, per profile, for every player, on the owner's ruling of
  2026-11-01 that overwriting player choices is accepted. That includes the boxes the v7→v8 step turned
  off: the stored faces, colors and picks are kept for a player who unticks the box again
  ([schema.md](schema.md#migration-the-one-step-onto-the-skin-v8--v9)).
- **What Ka0s Default looks like.** As before skins, except two things. The HUD after the reset (X5):
  Prototype on every HUD text (Oxanium before LibKa0s v1.82.0), the Ka0s Default bar texture on both cast-bar states, a flat 1 px icon
  border and the same flat 1 px edge on both cast-bar states, each in `icon.border`, black (2 px
  until LibKa0s v1.85.0's R3-FIX made every skin's icon border Solid 1px). And
  the tool windows, now that the
  owner is registered: the debug console, its copy window, the perf panel and the sim panel keep their
  edge and colors but take Ka0s Default's faces (Prototype, the log lines JetBrains Mono), where before
  they were stock, and since LibKa0s v1.81.0 that reaches their title-bar, column, row and button
  labels too (D-13); that is the library's Ka0s Default, inherited, not a KickCD choice (SKIN-1).
  The settings pages are the client's while the Scope's **Ignore settings panel** is on, the default.
  With it off, Ka0s Default is the Ka0s look there too: v1.81.0 retired the stock look under Ka0s
  Default (R-2), and a player who wants the client's look picks WoW Default.
- **The settings pages (KC-02).** The library's chrome (header, rail, tabs, drawers, every `O.*` row,
  the Units band's `O.PageBanner`, the Skin tab) follows the owner the Options descriptor names. The
  AceGUI widgets this addon acquires itself are painted for it: the Spells page through
  `Spells.Acquire` (`AceGUI:Create`, then `NS.SkinPaintAce`), and the Profiles page with
  `NS.SkinPaintAceTree` after `AceConfigDialog:Open`. The typed looks are tokens equal on Ka0s Default
  to the literals they replaced: the Spells rows' Remove mark (`close.hot`), the add box's *not tracked*
  tag (`sem.warn`, through `NS.SkinEscape`), the rows' tooltip hint titles (`gtip.title`) and the
  AceGUI-missing label (`text.accent`, through `S.Text` with `panel = true`, so the Scope gives it back
  stock). `NS.SkinColor` and `NS.SkinEscape` answer the Ka0s Default host
  copy (`NS.SKIN_FALLBACK`) while the Scope's **Ignore settings panel** is on (`Skin:GetIgnore`), so
  those token colors stay the client's with the rest of the page; `S.Color` itself does not consult the
  Scope.
- **The tool surfaces (KC-01, KC-04).** The drag handles, the Spells reorder list and the
  sim session are handed `owner = addonName`; the debug console, its copy window and the perf panel take
  the owner from their descriptors' `addonName`, and neither descriptor passes `skin` or `applySkin`.
  The launcher, the minimap button and its tooltip frame and every `GameTooltip` frame stay stock, and
  chat output is not a skinned surface (X7). They obey the Scope as LibKa0s v1.81.0 defines it (D-01):
  **Ignore fonts** reaches every string they draw; **Ignore settings panel** reaches only the reorder
  list, which sits on the Spells page and is panel-scoped by default, while the drag handles, the sim
  strip and the tool windows are windows and wear the skin whatever it says.
- **The first-run skin picker (owner ruling O3, KC-04).** `NS.MaybeShowSkinPicker` shows the library's
  picker (`O.SkinPicker`), titled *Choose a skin* with **Ka0s KickCD** on its own line above the
  dropdown (`frame.ownerLabel`, LibKa0s v1.81.0), while the profile's `skin.pickerSeen` is false and the addon stands up: from
  `NS:OnEnable` once a session, and after every profile event, so a new or reset profile shows it once;
  a start in combat waits for `PLAYER_REGEN_ENABLED` and shows on the frame after it, never in it. The
  login showing is queued on LibKa0s-Stepper-1.0's idle queue (`NS.FIRST_RUN_IDLE_KEY`, performance-§13):
  it comes a few seconds after the world entry, out of combat, never in PLAYER_LOGIN's frame. That job
  only ever shows (`NS.MaybeShowSkinPicker(true)`): on a profile that has seen the picker it leaves a
  window the player opened with `/kcd skin` in those seconds alone. A profile
  event and `/kcd skin` still show it at once. A pick only previews; **Apply** and the gear save
  through `NS.WriteSkinChoice` (the gear opens General on its Skin tab), and the close control and
  Escape put the stored skin back. Since LibKa0s v1.83.0 (LK-A3) the window also carries the Skin tab's Font, Texture, Font outline and Scope rows under the same contract: a change previews and writes nothing, Apply and the gear write what moved, and a dismissal puts back what the window opened with. The library's `onClose`, by any of those routes, sets `pickerSeen`;
  `NS.HideSkinPicker` (the stand-down, and first on every profile event) takes it down without setting
  it. **The eye is unlock mode** (R6-PV, LibKa0s OptionsSkinPicker minor 11, the round 6 lead's call
  2): the spec passes `spec.preview = { mode = "unlock", enter, exit, isActive, isShown }`, where
  `isActive` and `isShown` answer "unlocked" and `enter` / `exit` are `NS.SetLocked(false)` /
  `NS.SetLocked(true)`, the one writer `/kcd unlock` / `/kcd lock`, the launcher's *Locked* entry and
  the *Lock frame* checkbox share, so its refusal (no unlock beside a running simulation) applies. A
  picker shown with the frames locked unlocks them; the eye locks and unlocks them, lit while
  unlocked; every close (Apply, the gear, the close control, Escape, `NS.HideSkinPicker`) puts the lock
  back as it was at open, and frames already unlocked are left alone. Unlock is a stored write, so a
  `/reload` with the picker up leaves the frames unlocked until `/kcd lock`. A profile switch takes the
  picker down on AceDB's `OnProfileShutdown` (`Database:OnProfileShutdown`), while the old profile is
  still current, so the restore relocks the profile the picker unlocked and never the new one; a copy
  or a reset rewrites the profile in place, so `OnProfileChanged`'s hide passes `dropPreview` and the
  restore writes nothing. The simulator (`/kcd sim`) is not the preview: it is a scripted session with
  its own step panel that refuses a start while unlocked.
- **The EllesmereUI provider.** The library's (`SkinEUI.lua`). The TOC lists EllesmereUI in
  `## OptionalDeps`, so it loads first and is offered the owner at file load. With source `eui` and its
  gate holding, the settings pages and tool windows take EllesmereUI's accent, panel color and font, and
  the HUD's tokens are Ka0s Default's; without the gate the addon wears its Ka0s skin and the Skin tab
  names the failing condition. Leaving EllesmereUI after it painted needs a reload.
- **What a skin never touches** (skinning-§7; the inventory's E1 to E10): the cooldown swipe, the spell
  icons, the cast bar's spark, the interruptible and non-interruptible fill colors, class colors and the
  class and spec icons, the ready-check glyphs, the cooldown tint and the ready and cooldown alphas, and
  the `[KCD]` chat banner.
