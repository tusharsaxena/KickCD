-- modules/Castbar_Skin.lua — config-driven re-skin of the cast bar (peeled from
-- Castbar.lua, KCD-19)
--
-- Everything that turns the `castbar` config table into widget geometry and
-- color: frame sizing (including auto-size against the icon grid), orientation
-- and reverse fill, the icon/bar inset split, the spark, fonts and text
-- anchoring, per-state backgrounds, status-bar textures and colors, and the
-- per-state border backdrops. Castbar.lua keeps the instances, the frame build
-- (EnsureFrame), the per-cast paint (RenderCast), the OnUpdate loop, the
-- lifecycle, and every event/message handler.
--
-- Peeled because Castbar.lua reached 1489 LOC against the standard's 1500 hard
-- cap (layout-§1) with no room left for the next change. The seam is the one
-- the file's own header comment nominated: "a further split of the config-driven
-- build (Reskin / sizing / anchors) from the per-cast update path".
--
-- Shared helpers come off the module table (Castbar.UnpackColor, .StateConfig,
-- .FetchFont, …) rather than being duplicated — they are already published
-- there for the headless suites, and Castbar.lua loads first so they exist by
-- the time anything here runs. Same pattern as IconGrid_Render.lua.
--
-- ---------------------------------------------------------------------------
-- The structural / color split (F-015)
-- ---------------------------------------------------------------------------
--
-- Reskin used to be one ~40-widget-call pass that ran on EVERY
-- Ka0s_KickCD_ConfigChanged for section "castbar". Dragging a color picker
-- commits at 50 ms intervals, so a two-second drag re-ran frame sizing, icon
-- insets, spark rotation, font loading and text anchoring ~40 times over — none
-- of which a color can change.
--
-- It is now two halves behind the same public entry point:
--
--   * ReskinStructure — geometry: size, orientation, insets, spark, fonts, text
--     anchors, border backdrops (edgeFile / edgeSize). Guarded by a signature
--     over exactly the config fields it reads, so it is skipped outright when
--     none of them moved.
--   * ReskinColors — the cheap half: background colors, status-bar textures and
--     colors, border colors, the shared time-text color. Always runs.
--
-- The guard is a signature rather than a bus payload change on purpose. The
-- alternative — adding the written path to Ka0s_KickCD_ConfigChanged so
-- subscribers could tell a color edit from a layout edit — would widen the
-- closed five-message bus for one subscriber's benefit. The signature keeps the
-- knowledge of "which fields are structural" in the one file that reads them.
--
-- The resolved bar dimensions are folded INTO the signature, not just the raw
-- config: with castbar.autoSize on, the bar's long axis tracks the icon grid's
-- footprint, which moves on Ka0s_KickCD_GridLayout while the config table sits
-- perfectly still. Signing the resolved size is what keeps auto-size working.

local _, NS = ...
local Castbar = NS:GetModule("Castbar")

-- A 4px inset on the inside positions keeps text from touching the bar
-- border. The user's offsetX is added on top so they can pull the text
-- further out or push it back in. Sourced from KickCD.Const so the
-- value lives in exactly one place across the addon.
local INSIDE_INSET  = NS.Const.CASTBAR_INSIDE_INSET
local OUTSIDE_INSET = NS.Const.CASTBAR_OUTSIDE_INSET

local function anchorTextElement(fs, bar, position, ox, oy)
    fs:ClearAllPoints()
    if position == "INSIDE_RIGHT" then
        fs:SetJustifyH("RIGHT")
        fs:SetPoint("RIGHT", bar, "RIGHT", -INSIDE_INSET + ox, oy)
    elseif position == "CENTER" then
        fs:SetJustifyH("CENTER")
        fs:SetPoint("CENTER", bar, "CENTER", ox, oy)
    elseif position == "OUTSIDE_LEFT" then
        -- Text floats just to the left of the bar (right-justified so the
        -- text grows outward from the bar's left edge).
        fs:SetJustifyH("RIGHT")
        fs:SetPoint("RIGHT", bar, "LEFT", -OUTSIDE_INSET + ox, oy)
    elseif position == "OUTSIDE_RIGHT" then
        fs:SetJustifyH("LEFT")
        fs:SetPoint("LEFT", bar, "RIGHT", OUTSIDE_INSET + ox, oy)
    else
        -- INSIDE_LEFT (default).
        fs:SetJustifyH("LEFT")
        fs:SetPoint("LEFT", bar, "LEFT", INSIDE_INSET + ox, oy)
    end
end

--- Border backdrop — the STRUCTURAL half of a per-state border. edgeFile is an
--- LSM border texture; edgeSize is the thickness of that texture's edge slices.
--- BackdropTemplate's SetBackdrop wants the table verbatim each call, which is
--- exactly why this belongs on the guarded side: it allocates a fresh table per
--- call and reloads a texture.
local function applyBorderBackdrop(borderFrame, sc)
    borderFrame:SetBackdrop({
        edgeFile = Castbar.FetchBorderTexture(Castbar.BorderStyle(sc)),
        edgeSize = math.max(1, Castbar.BorderSize(sc)),
    })
end

--- Border tint — the COLOR half. Colors the already-configured backdrop
--- texture, so it is safe to run without a preceding SetBackdrop.
---
--- `unit` is the RENDERING unit, never the unit whose config table `sc` came
--- out of (options-ui-§17). A linked Focus draws with Target's tables, and the
--- class the reader is looking at is the one on their focus frame.
local function applyBorderColor(borderFrame, sc, unit)
    borderFrame:SetBackdropBorderColor(NS.SkinHudColor(sc.borderColor, sc.useClassColorBorder, unit,
        sc.borderColorFromSkin, "Color", "icon.border"))
end

--- Resolve the bar's long / thick axes from config, applying the auto-size
--- override against the unit's own icon grid.
---
--- "Cast bar width" / "Cast bar height" in the settings UI are semantic, NOT
--- physical: width = the bar's long axis (the direction that fills during a
--- cast), height = its thickness perpendicular to fill. WoW Frames have no
--- native rotation, so we fake the user's "rotate 90° in vertical mode" mental
--- model by swapping which physical axis each maps to. With defaults
--- (width=250, height=24):
---   * Horizontal → frame is 250×24 (wide, short).
---   * Vertical   → frame is 24×250 (narrow, tall).
--- Everything downstream — bar sub-frame insets, spark rotation, the iconPos
--- LEFT→TOP / RIGHT→BOTTOM remap — already works once the physical dimensions
--- reflect the rotated geometry.
---
--- Auto-size matches the bar's long axis to the icon grid's corresponding
--- screen-axis extent; thickness stays user-configured. Re-runs on every
--- Ka0s_KickCD_GridLayout so the bar tracks the grid as icons are added /
--- removed / resized.
---
--- @return number barLong, number barThick
local function resolveBarSize(inst, c, isVertical)
    local barLong  = math.max(40, c.width  or 250)
    local barThick = math.max(8,  c.height or 24)

    if c.autoSize then
        local gridFrame = Castbar.ResolveGridFrame(inst)
        local frame = inst.frame
        if gridFrame and frame then
            local gs = gridFrame:GetEffectiveScale()
            local bs = frame:GetEffectiveScale()
            if isVertical then
                barLong = Castbar.AutoSizeLong(gridFrame:GetHeight(), gs, bs, barLong)
            else
                barLong = Castbar.AutoSizeLong(gridFrame:GetWidth(), gs, bs, barLong)
            end
        end
    end

    return barLong, barThick
end

--- Flatten every input ReskinStructure reads into one comparison key.
---
--- Anything absent from this list is, by construction, something the structural
--- half does not look at — so if you add a config read to ReskinStructure or to
--- any of the apply* helpers it delegates to, add it here in the same edit or
--- the new field will silently fail to take effect until some other structural
--- field happens to move.
---
--- All plain values out of SavedVariables plus the resolved dimensions; nothing
--- here is ever secret.
--- The media picks the skin can own (KC-03; the border's thickness too, KC-A1), as the bar
--- draws them: each the stored pick, or the skin's token while its "Use the skin's ..." companion
--- is set (NS.SkinResolve). The signature below signs these RESOLVED keys, not the stored ones,
--- so a skin switch, an override or a companion toggle moves it although no stored pick did.
function Castbar.LabelFont(c)
    return NS.SkinResolve("hud.font", c.font, c.fontFromSkin)
end
-- The size and flags both texts draw at (LibKa0s v1.82.0): the stored size scaled to the skin's HUD
-- face while the face follows the skin (D-09), and the stored flags with From skin resolved through
-- the Font outline (D-07). Resolved, so a skin switch or an outline change moves the signature.
function Castbar.LabelSize(c)
    return NS.SkinHudSize(c.fontSize or 12, c.fontFromSkin)
end
function Castbar.LabelFlags(c)
    return NS.SkinFontFlags(c.fontFlags)
end
-- The shadow both texts draw, signed as S.HudFont will resolve it (the LibKa0s Options doc, section
-- 5): S.HudShadow's answers beside the companion and the stored row. S.HudFont is not recorded, so a
-- skin change reaches it only through this signature, and two skins alike in face, size and flags
-- must still move it.
function Castbar.ShadowKey(c)
    local x, y, r, g, b, a = NS.Skin.HudShadow()
    return table.concat({ tostring(c.fontShadow), tostring(c.fontShadowFromSkin), tostring(x), tostring(y),
        tostring(r), tostring(g), tostring(b), tostring(a) }, ",")
end
-- The border is the skin's ICON border family, style and thickness both (KC-A1, the owner's
-- ruling: bar.borderStyle is "None" on Ka0s Default and most skins, which would leave this bar's
-- edge to the bar family's deferral), as settings/Castbar.lua's `fromSkin = "icon"` says in the panel.
function Castbar.BorderStyle(sc)
    return NS.SkinResolve("icon.borderStyle", sc.borderTexture, sc.borderTextureFromSkin)
end
function Castbar.BorderSize(sc)
    return tonumber(NS.SkinResolve("icon.borderSize", sc.borderSize, sc.borderTextureFromSkin)) or 1
end
function Castbar.BarTexture(sc)
    return NS.SkinResolve("bar.texture", sc.statusBarTexture, sc.statusBarTextureFromSkin)
end

local function structureSignature(c, intCfg, unintCfg, barLong, barThick)
    return table.concat({
        barLong, barThick,
        tostring(c.orientation), tostring(c.growDirection),
        tostring(c.iconPosition), tostring(c.iconSize),
        tostring(c.showSpark),
        tostring(Castbar.LabelFont(c)), tostring(Castbar.LabelSize(c)), tostring(Castbar.LabelFlags(c)),
        Castbar.ShadowKey(c),
        tostring(c.namePosition), tostring(c.nameOffsetX), tostring(c.nameOffsetY),
        tostring(c.timePosition), tostring(c.timeOffsetX), tostring(c.timeOffsetY),
        tostring(c.showName), tostring(c.showTime),
        tostring(Castbar.BorderStyle(intCfg)),   tostring(Castbar.BorderSize(intCfg)),
        tostring(Castbar.BorderStyle(unintCfg)), tostring(Castbar.BorderSize(unintCfg)),
    }, "|")
end

--- The icon / bar inset matrix, as data. Outer key is the bar orientation,
--- inner key the configured iconPosition; anything that is not "RIGHT" falls
--- back to the LEFT arm, exactly as the hand-written if/else chain did.
---
--- `icon` is the point the icon pins to on BOTH itself and the frame. `tl` and
--- `br` are the TOPLEFT / BOTTOMRIGHT bar offsets as MULTIPLES of the resolved
--- iconSize, so the inset lands on the side the icon occupies.
---
--- In VERTICAL orientation, LEFT is remapped to TOP and RIGHT to BOTTOM since
--- literal left/right doesn't make sense for a tall bar. Transposing an entry
--- here is invisible to every test and obvious to every user, so the four arms
--- are spelled out rather than derived.
local ICON_LAYOUT = {
    HORIZONTAL = {
        LEFT  = { icon = "LEFT",   tl = {  1, 0 }, br = {  0, 0 } },
        RIGHT = { icon = "RIGHT",  tl = {  0, 0 }, br = { -1, 0 } },
    },
    VERTICAL = {
        LEFT  = { icon = "TOP",    tl = { 0, -1 }, br = { 0, 0 } },   -- TOP in vertical mode (default)
        RIGHT = { icon = "BOTTOM", tl = { 0,  0 }, br = { 0, 1 } },   -- BOTTOM in vertical mode
    },
}

--- Which edge of the bar's inner status texture the spark rides, by
--- orientation and reverse fill:
---   * HORIZONTAL non-reverse  → texture grows L→R, fill edge = RIGHT
---   * HORIZONTAL reverse      → texture grows R→L, fill edge = LEFT
---   * VERTICAL   non-reverse  → texture grows B→T, fill edge = TOP
---   * VERTICAL   reverse      → texture grows T→B, fill edge = BOTTOM
local SPARK_ANCHOR = {
    HORIZONTAL = { [true] = "LEFT",   [false] = "RIGHT" },
    VERTICAL   = { [true] = "BOTTOM", [false] = "TOP"   },
}

--- Frame size plus orientation + reverse-fill on both stacked StatusBars.
--- Blizzard handles all the C-side texture growth math, so we never have to do
--- per-frame arithmetic ourselves (which would error on secret CastingDuration
--- values in combat).
local function applyBarGeometry(frame, barOrient, reverseFill, barLong, barThick)
    if barOrient == "VERTICAL" then
        frame:SetSize(barThick, barLong)
    else
        frame:SetSize(barLong, barThick)
    end

    frame.bar.interruptible:SetOrientation(barOrient)
    frame.bar.uninterruptible:SetOrientation(barOrient)
    frame.bar.interruptible:SetReverseFill(reverseFill)
    frame.bar.uninterruptible:SetReverseFill(reverseFill)
end

--- Icon position decides bar inset. "OFF" hides the icon entirely and gives
--- the bar the full frame; every other position insets the bar on the
--- corresponding side per ICON_LAYOUT.
local function applyIconLayout(frame, c, barOrient, barThick)
    local iconPos  = c.iconPosition or "LEFT"
    local iconSize = math.max(0, c.iconSize or barThick)
    -- Cap iconSize at the bar's thickness (the perpendicular-to-fill
    -- dimension) so the icon never overflows the bar's short axis.
    if iconSize > barThick then iconSize = barThick end
    local showIcon = (iconPos ~= "OFF") and (iconSize > 0)

    frame.icon:ClearAllPoints()
    frame.bar:ClearAllPoints()
    if not showIcon then
        frame.icon:Hide()
        frame.bar:SetAllPoints(frame)
        return
    end

    local arm = ICON_LAYOUT[barOrient][iconPos] or ICON_LAYOUT[barOrient].LEFT
    frame.icon:Show()
    frame.icon:SetSize(iconSize, iconSize)
    frame.icon:SetPoint(arm.icon, frame, arm.icon, 0, 0)
    frame.bar:SetPoint("TOPLEFT",     frame, "TOPLEFT",
        arm.tl[1] * iconSize, arm.tl[2] * iconSize)
    frame.bar:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT",
        arm.br[1] * iconSize, arm.br[2] * iconSize)
end

--- Spark — anchor to the fill edge of the interruptible bar's inner status
--- texture. Both stacked bars receive identical SetMinMaxValues / SetValue
--- calls every frame, so their textures are the same size; anchoring to either
--- gives the same fill-edge position.
---
--- The natural Blizzard spark is a tall vertical line; for VERTICAL
--- orientation we rotate it 90° so it reads as a horizontal slash across the
--- bar's fill edge.
local function applySpark(frame, c, barOrient, reverseFill, barThick)
    if c.showSpark == false then
        frame.spark:Hide()
        return
    end

    frame.spark:Show()
    frame.spark:ClearAllPoints()
    if barOrient == "VERTICAL" then
        -- Spark sized to span the bar's thickness (now the
        -- horizontal axis); 90° rotation turns the texture's
        -- tall line into a horizontal slash across the fill edge.
        frame.spark:SetSize(barThick + 6, 20)
        if frame.spark.SetRotation then frame.spark:SetRotation(math.pi / 2) end
    else
        frame.spark:SetSize(20, barThick + 6)
        if frame.spark.SetRotation then frame.spark:SetRotation(0) end
    end

    local fill = frame.bar.interruptible:GetStatusBarTexture()
    if fill then
        frame.spark:SetPoint("CENTER", fill, SPARK_ANCHOR[barOrient][reverseFill], 0, 0)
    end
end

--- Font for both labels (shared across states). The flags are NS.SkinFontFlags': "NONE" (the
--- PRE-v5 token, which core/Database.lua rewrites, still reaching here on the first frame after
--- login on a profile not yet migrated) is "", and From skin, the default since LibKa0s v1.82.0,
--- follows the Font outline. The size is scaled to the skin's HUD face while the face follows it.
---
--- Through the library's one call, S.HudFont: a 12.0.7 client draws only a font object's shadow, so
--- each string wears one of its own, and the drop shadow (options-ui-§16's sixth font row) is set or
--- cleared with the face. The stored row and its companion go in as they are; S.HudShadow's answers
--- are the library's to apply. One table, refilled: the library reads it and keeps nothing.
local fontOpts = {}

local function applyLabelFonts(frame, c)
    fontOpts.face, fontOpts.size, fontOpts.flags =
        Castbar.FetchFont(Castbar.LabelFont(c)), Castbar.LabelSize(c), Castbar.LabelFlags(c)
    fontOpts.shadow = c.fontShadow
    fontOpts.shadowFromSkin = c.fontShadowFromSkin == true
    NS.Skin.HudFont(frame.nameText, fontOpts)
    NS.Skin.HudFont(frame.timeText, fontOpts)
end

--- Position labels per their independent anchor settings, and honor the two
--- show flags. INSIDE_* variants pin the text to a bar edge (with a 4px
--- breathing-room inset that the user's offsetX adds to). OUTSIDE_* variants
--- float the text just past the bar edge so multi-line layouts can put name
--- above and time below the bar by combining OUTSIDE positions with
--- appropriate Y offsets. CENTER pins to bar center.
local function applyLabelPlacement(frame, c)
    anchorTextElement(frame.nameText, frame.bar,
        c.namePosition or "INSIDE_LEFT",  c.nameOffsetX or 0, c.nameOffsetY or 0)
    anchorTextElement(frame.timeText, frame.bar,
        c.timePosition or "INSIDE_RIGHT", c.timeOffsetX or 0, c.timeOffsetY or 0)

    if c.showName == false then frame.nameText:Hide() else frame.nameText:Show() end
    if c.showTime == false then frame.timeText:Hide() else frame.timeText:Show() end
end

--- Geometry half of the re-skin: everything whose cost is a frame resize, a
--- re-anchor, a texture reload or a font load. Skipped when its signature is
--- unchanged (F-015).
---
--- @param force boolean pass true to rebuild regardless of the signature —
---        used after EnsureFrame builds fresh widgets, which start with no
---        geometry at all while the cached signature may still match.
local function ReskinStructure(inst, c, intCfg, unintCfg, force)
    local frame = inst.frame
    local isVertical = (c.orientation == "VERTICAL")
    local barLong, barThick = resolveBarSize(inst, c, isVertical)

    local sig = structureSignature(c, intCfg, unintCfg, barLong, barThick)
    if not force and inst.structureSig == sig then return end
    inst.structureSig = sig

    -- For HORIZONTAL: grow="LEFT" reverses fill (right-anchored texture grows
    -- right→left). For VERTICAL: grow="DOWN" reverses fill (top-anchored
    -- texture grows top→bottom). The default non-reverse case is
    -- HORIZONTAL/RIGHT (left→right) and VERTICAL/UP (bottom→top), which is
    -- what most cast bars use.
    local reverseFill
    if isVertical then
        reverseFill = (c.growDirection == "DOWN")
    else
        reverseFill = (c.growDirection == "LEFT")
    end

    local barOrient = isVertical and "VERTICAL" or "HORIZONTAL"
    applyBarGeometry(frame, barOrient, reverseFill, barLong, barThick)
    applyIconLayout(frame, c, barOrient, barThick)
    applySpark(frame, c, barOrient, reverseFill, barThick)
    applyLabelFonts(frame, c)
    applyLabelPlacement(frame, c)

    -- Per-state border backdrops. Visibility is folded into alpha switching in
    -- ApplyState; here we just configure the backdrop on each frame so it's
    -- ready when the curve unhides it. The tint is ReskinColors' job.
    applyBorderBackdrop(frame.borderInterruptible,   intCfg)
    applyBorderBackdrop(frame.borderUninterruptible, unintCfg)
end

--- Color half of the re-skin: per-state backgrounds, status-bar textures and
--- colors, border tints, and the shared time-text color. Always runs — this
--- is the half a color-picker drag legitimately needs at 50 ms intervals, and
--- it is a handful of widget calls.
---
--- nameText color is deliberately absent: it is per-state and applied in
--- ApplyState via curve-evaluated channels, because the interruptible flag
--- driving the choice can be secret in combat. So is bar OPACITY, for the same
--- reason -- it folds into that curve's parameters rather than being a SetAlpha
--- here, which ApplyState would overwrite on the next cast anyway.
---
--- Every color here goes through NS.ResolveColor (LibKa0s-Core-1.0), so the
--- "Use class color" companion beside each swatch is honored in one place, with
--- one set of rules: the stored ALPHA always applies, and an unresolvable class
--- -- an NPC boss, which is most of the time -- falls through to the stored
--- swatch rather than to a substitute hue.
local function ReskinColors(inst, intCfg, unintCfg)
    local frame = inst.frame
    local c     = NS.Units.Castbar(inst.unit)
    -- THE UNIT THE SURFACE DESCRIBES, which is the one being RENDERED. A linked
    -- Focus reads Target's appearance tables and still draws on the focus frame,
    -- so resolving on the table's source unit would paint a focus bar in the
    -- target's class color (options-ui-§17).
    local unit  = inst.unit

    -- Per-state backgrounds (alpha-switched in ApplyState).
    frame.bgInterruptible:SetColorTexture(NS.SkinHudColor(intCfg.bgColor, intCfg.useClassColorBgColor,
        unit, intCfg.bgColorFromSkin, "Color", "bar.bg"))
    frame.bgUninterruptible:SetColorTexture(NS.SkinHudColor(unintCfg.bgColor, unintCfg.useClassColorBgColor,
        unit, unintCfg.bgColorFromSkin, "Color", "bar.bg"))

    -- Per-state bar textures + colors. Both bars share size/anchors so
    -- the spark anchor (to the interruptible inner status texture) is
    -- always at the correct fill edge regardless of which one is visible.
    frame.bar.interruptible:SetStatusBarTexture(
        Castbar.FetchStatusBarTexture(Castbar.BarTexture(intCfg)))
    -- The fill colors carry a meaning and have no skin companion, so they are class, then swatch;
    -- a preview resolves the player (NS.ClassStandIn, FB-KC-01).
    local standIn = NS.ClassStandIn()
    frame.bar.interruptible:SetStatusBarColor(
        NS.ResolveColor(intCfg.barColor, intCfg.useClassColorBar, unit, standIn))
    -- The skin's gloss (cause A3), once the bar has its texture. It belongs to the skin's texture, so
    -- a state on the player's own stays plain; a skin change reaches it with no call of ours.
    NS.Skin.BarGloss(frame.bar.interruptible, intCfg.statusBarTextureFromSkin == true)
    frame.bar.uninterruptible:SetStatusBarTexture(
        Castbar.FetchStatusBarTexture(Castbar.BarTexture(unintCfg)))
    frame.bar.uninterruptible:SetStatusBarColor(
        NS.ResolveColor(unintCfg.barColor, unintCfg.useClassColorBar, unit, standIn))
    NS.Skin.BarGloss(frame.bar.uninterruptible, unintCfg.statusBarTextureFromSkin == true)

    -- The CAST TIME text. Shared across the two states and hardcoded white until
    -- the Font tab grew a swatch for it (options-ui-§16); the spell name's color
    -- is per-state and stays in ApplyState, where the curve can switch it.
    frame.timeText:SetTextColor(NS.SkinHudColor(c.textColor, c.useClassColorText, unit,
        c.textColorFromSkin, "HudTextColor"))

    applyBorderColor(frame.borderInterruptible,   intCfg,   unit)
    applyBorderColor(frame.borderUninterruptible, unintCfg, unit)
end

--- Config-driven re-skin of the cast bar widgets. Recomputes orientation,
--- size, child anchors, fonts, backdrops, status-bar textures + colors,
--- spark rotation, and per-state border backdrops. Does NOT touch the
--- per-cast texture, spell name, or bar fill values — those are
--- Castbar:RenderCast's job.
---
--- Called from:
---   * OnConfigChanged (section == "castbar") — config flip
---   * OnGridLayout — auto-size needs to re-track the grid frame
---   * OnProfileChanged — profile swap
---   * ShowPreview — the placeholder bar still depends on config
---   * EnsureFrame — first skin of a freshly built frame (force = true)
---
--- This used to be Castbar:ApplyConfig and was called on every cast
--- start, recomputing ~40 widget calls per cast. CR-17 split it: cast
--- start now goes through Castbar:RenderCast (~6 widget calls) and
--- only re-skins on actual config changes. F-015 then split THIS into the
--- guarded structural half and the always-run color half above.
---
--- @param force boolean rebuild geometry even if its signature is unchanged.
---        EnsureFrame passes true: a fresh frame has no geometry yet, but the
---        instance may still carry a matching signature from a previous frame.
--- The color half alone, for a unit swap (FB-KC-01): a target or focus change moves the class every
--- "Use class color" companion on this bar reads, and nothing else. Plain values, no curve, so it is
--- a handful of widget calls and legal in combat; a bar not built yet has nothing to repaint.
function Castbar:ReskinColors(inst)
    if not (inst and inst.frame) then return end
    local c = NS.Units.Castbar(inst.unit)
    ReskinColors(inst, self.StateConfig(c, "interruptible", self.INT_FALLBACK),
        self.StateConfig(c, "uninterruptible", self.UNINT_FALLBACK))
end

--- SC-26's two numbers, clamped to their rows' ranges; anything else reads as the default 1.
local function clampScale(v)
    v = tonumber(v)
    if not v then return 1 end
    if v < 0.5 then return 0.5 end
    if v > 2 then return 2 end
    return v
end
local function clampAlpha(v)
    v = tonumber(v)
    if not v then return 1 end
    if v < 0 then return 0 end
    if v > 1 then return 1 end
    return v
end

function Castbar:Reskin(inst, force)
    local frame = inst.frame
    if not frame then return end
    local c = NS.Units.Castbar(inst.unit)

    local intCfg   = self.StateConfig(c, "interruptible",   self.INT_FALLBACK)
    local unintCfg = self.StateConfig(c, "uninterruptible", self.UNINT_FALLBACK)

    -- SC-26 (settings-coverage/2026-12-24): the bar's own scale, set before the structure pass so
    -- auto-size measures at it, and its resting opacity, cached on the frame for the fader and the
    -- interruptible mask (Castbar.lua). 1 and 1 by default: the bar as it always drew.
    self:ApplyStrata(inst)   -- SC-6: a moved Frame strata (a profile switch reaches it here)
    local scale, alpha = clampScale(c.scale), clampAlpha(c.alpha)
    if frame.kcdScale ~= scale then
        frame:SetScale(scale)
        frame.kcdScale = scale
    end
    local alphaMoved = frame.kcdAlpha ~= nil and frame.kcdAlpha ~= alpha
    frame.kcdAlpha = alpha

    ReskinStructure(inst, c, intCfg, unintCfg, force)
    ReskinColors(inst, intCfg, unintCfg)
    -- The structure pass can resize the bar (size, orientation, auto-size): the drag strip is
    -- placed again while it shows (modules/Castbar_Handle.lua, PS-KC).
    if self.PlaceHandle then self.PlaceHandle(inst) end

    -- Apply the secret-bool-driven alpha + name color now so a config
    -- change that arrives mid-cast picks up the new per-state values.
    self:ApplyState(inst)
    -- A moved opacity on a bar already up re-applies its mask (the fader, if a fade runs).
    if alphaMoved and frame:IsShown() then self.ApplyVisibilityMask(frame, inst.unit) end

    -- Per-cast texture / name re-paint is the responsibility of
    -- Castbar:RenderCast. OnConfigChanged calls RenderCast(current)
    -- after Reskin when a cast is active so the texture / name pick
    -- up any structural change (iconSize toggling on / off,
    -- nameTruncate change, ...). See CR-17 for the split.
end

-- ---------------------------------------------------------------------------
-- Exposed for unit testing
-- ---------------------------------------------------------------------------
--
-- Pure functions with no frame dependency, published on the module the same way
-- Castbar.lua publishes its own helpers. Nothing inside the addon calls them
-- through these fields.
Castbar.StructureSignature = structureSignature
Castbar.ResolveBarSize     = resolveBarSize
