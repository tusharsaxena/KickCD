# Test Cases

The full inventory of every headless test case in this repo, grouped by the suite file it
lives in. The `## Totals` table below counts the cases that run: its **Total** is the
authoritative pass count, and the README test badge and any count quoted in the docs must equal
it. A declared skip is listed by name in its group and counted on the `Skipped` row, never in
Total.

**Generated — do not hand-edit.** Regenerate with `lua tests/run.lua --list > docs/test-cases.md`.

### test_util.lua (15)

- Util.Unpack array-style color
- Util.Unpack hash-style color
- Util.Unpack nil defaults to opaque white
- Util.NormalizeSpecToken strips whitespace and upper-cases
- Util.PlayerSpecID returns the numeric spec ID, not the localized name
- Util.SpecTokenForID maps a spec ID to its English token
- Util.SpecDisplay prefers the English token and falls back to the raw ID
- Util.ResolveSpecID accepts a number, a numeric string and an English token
- Util.ResolveSpecID rejects unknown input rather than guessing
- Util.NormalizeClassToken upper-cases
- Util.DeepCopy clones nested tables (no shared refs)
- Util.Throttle coalesces a burst to one trailing-args call
- a zero-argument throttle fires fn once per burst with no arguments
- a zero-arg burst after an args burst does not leak the old args
- NewUnitCastFilter arms its filter frame for the named unit

### test_coresetup.lua (35)

- the harness loads the vendored LibKa0s majors, so the suite is not measuring a stub
- the runner FEEDS the derived library list, and it is not empty
- every file the runner loads for LibKa0s exists on disk
- the TOC-derived addon list leaks no libs/ entry
- the TOC loads AceGUI-3.0 before AceConfig-3.0
- the suite list and tests/test_*.lua on disk agree in both directions
- NS.SafeToString renders ordinary values through tostring
- NS.SafeToString answers nil and booleans up front, never masking them
- NS.SafeToString renders an unconcatable value as the shared <secret> sentinel
- NS.SECRET is the library's sentinel, the one NS.SafeToString renders
- NS.IsConcatSafe probes table.concat, not the .. operator
- NS.Util.print renders prefix, one space, then the body — byte for byte
- NS.Util.print space-joins its arguments, mirroring print()
- NS.Util.print is secret-safe: an unconcatable argument cannot raise
- NS.Util.print resolves the prefix at call time, not at load time
- NS.Util.print is the library printer, not a host reimplementation
- core/Util.lua no longer defines a printer of its own
- no addon file emits a bare "secret" sentinel of its own
- the <secret> literal is spelled only in core/CoreSetup.lua's library-absent arm
- with LibKa0s absent the addon still loads and still prints tagged lines
- the degraded printer is still secret-safe and still says <secret>
- with LibKa0s absent NS.SECRET is still published, as the stub literal
- LibKa0s-Core-1.0 still has no user-visible strings to trap
- the Core descriptor passes no locale table, and the printer renders no key
- the shared cause clause is published on the healthy path too
- with LibKa0s absent every seam names the missing library
- no seam re-spells the cause in its own words
- CoreSetup: the close button is the library's, told which addon folder is asking
- CoreSetup: nothing reaches the close-button seam around the wrapper
- NS.ICON_CROP is the library's crop, 0.08
- NS.IconFloor floors a player's zoom at the crop and lets a tighter one stand
- NS.CropIcon crops a Texture ICON_CROP a side, or z when given
- the degraded arm publishes the same icon seam, floored at 0.08
- NS.IconText is the library's inline markup, cropped 8..92 of 100
- no addon file crops game icon art with a hand-written constant (anti-pattern #140)

### test_mediasetup.lua (11)

- MediaSetup: NS.Icon answers the vendored path, extensionless
- MediaSetup: an icon the library does not ship answers nil
- MediaSetup: NS.MediaFont answers the vendored face, and only a face it ships
- MediaSetup: the font this addon names is a face the library actually registers
- MediaSetup: the face is registered with LibSharedMedia at file load
- MediaSetup: the LSM fake carries LibSharedMedia's real locale bits
- MediaSetup: every declared mark is one the library's catalog carries
- MediaSetup: every literal NS.Icon name in authored code is declared
- MediaSetup: the library-drawn marks are declared, because the debug console is wired
- MediaSetup: the skin picker's eye is declared, because the spec passes a preview
- MediaSetup: with no library there is no art and no face, and that is not an error

### test_envsetup.lua (6)

- EnvSetup: NS.Meta reads THIS addon's TOC manifest
- EnvSetup: the TOC version and the in-code stamp cannot drift
- EnvSetup: NS.Version answers the TOC version
- EnvSetup: NS.Version falls back to this addon's own NS.VERSION stamp
- EnvSetup: no file inlines its own C_AddOns ladder any more
- EnvSetup: with no LibKa0s the seam still reads this addon's own TOC

### test_util_anchor.lua (37)

- SaveAnchor snapshots a frame's first anchor point
- SaveAnchor stores no frame reference, only serializable fields
- SaveAnchor falls back to a centered anchor for a nil frame
- SaveAnchor falls back to centered for a frame with no points set
- SaveAnchor reads point ONE, ignoring later anchors
- ApplyAnchor positions the frame against UIParent
- ApplyAnchor clears stale points instead of stacking them
- ApplyAnchor fills in centered defaults for a partial saved anchor
- ApplyAnchor is a no-op for a nil frame or nil anchor
- SaveAnchor and ApplyAnchor round-trip a dragged position exactly
- Throttle passes the LAST call's arguments, not the first
- Throttle re-arms after firing, so a later burst is not swallowed
- Throttle preserves embedded nils in the argument list
- Throttle survives a nil delay by treating it as immediate
- SpecDisplayName returns the client's LOCALIZED name for display
- SpecDisplayName returns the empty string for a non-number
- SpecDisplayName title-cases the English token for a spec the client can't name
- SpecDisplayName falls back to the raw ID for a spec nothing knows
- SpecTokenForID rejects a non-number rather than indexing with it
- SpecOrderForClass returns Blizzard's order, not numeric order
- SpecOrderForClass normalizes a lower-case class token
- SpecOrderForClass is nil for a class the client can't enumerate
- NormalizeClassToken upper-cases and tolerates nil
- NewUnitCastFilter forwards the event into the routed handler
- NewUnitCastFilter tolerates a handler that isn't defined yet
- NewUnitCastFilter Disarm empties the frame's registrations
- Arm twice registers each event once
- a non-UNIT_SPELLCAST route is refused
- a bad EMPOWER name is rejected and the other routes still arm
- /kcd resetposition restores the focus grid too
- /kcd resetposition: the target grid is still restored
- a drag strip's tooltip is attached centered above the strip when there is room
- a drag strip's tooltip flips below the strip when the screen has no room above
- a drag strip's ? mark places its tooltip against the STRIP, not the mark
- a drag strip's tooltip is measured in screen units, so a scaled strip centers true
- a secret strip read attaches the tooltip above the strip's nearest readable ancestor, never the cursor
- a strip whose rect and every ancestor's read nil shows no tooltip, and raises nothing

### test_constants.lua (28)

- Constants: the chat prefix is the cyan [KCD] tag and closes its color code
- Constants: the notice gray is an opener with no closer (callers add |r)
- Constants: the GCD upper bound covers an unhasted 1.5s global
- Constants: the cast bar's inside and outside insets are symmetric
- Constants: the host declares no panel header metric of its own
- Constants: the library publishes every panel layout metric as a positive number
- Constants: a rendered unit panel spaces its rows by a real number of pixels
- Constants: no host copy of a LibKa0s-Options layout constant
- Constants: FONT_MONO points at a font that is actually shipped
- Constants: the shipped mono font ships its OFL license alongside it
- Constants: this addon no longer ships its own copy of the mono font
- Constants: FONT_MONO is the face FONT_MONO_NAME names, not a hand-typed path
- Constants: every spec ID is a positive integer
- Constants: every spec token is UPPER_SNAKE_CASE
- Constants: no two spec tokens share a spec ID
- Constants: the three Midnight-era spec IDs are present and correct
- Constants: SPEC covers all thirteen player classes at three specs each
- Constants: SPEC_FOREVER keys each Forever class's one spec id by its class token
- Constants: no SPEC_FOREVER id collides with a Retail spec id
- Constants: every spec ID has a reverse token
- Constants: the reverse map is exactly as large as the forward map
- Constants: the reverse map strips the disambiguating class suffix
- Constants: a non-shared token survives the suffix strip unchanged
- Constants: exactly the four reused spec names carry a class suffix
- Constants: every shared spec name is suffixed on every class that has it
- Constants: every spec key in defaults/Spells.lua is a known spec ID
- Constants: every spec ID in Const.SPEC has a shipped default list
- Constants: defaults ship one class table per class, all UPPER-case tokens

### test_spells_forever.lua (9)

- Forever lists: one list per Forever class, at its SPEC_FOREVER id and nowhere else
- Forever lists: each list is the ruled membership in the ruled order
- Forever lists: Pummel leads the Warrior list, and every list leads with an interrupt where its class has one
- Forever lists: every entry is the stored shape, in the closed category set, enabled
- Forever lists: War Stomp is in the four classes a Tauren plays, as a racial, and the racial table names it
- Forever lists: every shipped entry is an accepted ruling, and every accepted ruling is shipped
- Retail lists: defaults/Spells.lua is the text its last Retail seed run pinned
- Retail lists: the Forever file touches neither Retail table, and every Forever list is a SPEC_FOREVER key
- Forever lists: the TOC loads defaults/Spells_Forever.lua straight after defaults/Spells.lua

### test_spell_ranks.lua (28)

- Ranks: the Forever rank table is the frozen seed run's rank families, id for id
- Ranks: every family's first rank is its key, and no rank sits in two families
- Ranks (Forever): a row resolves to the highest rank the player knows
- Ranks (Forever): a pet's ranks resolve on the pet's bank
- Ranks (Forever): usable when ANY known rank is (critic C3)
- Ranks (Forever): the known set is cached until Invalidate
- Ranks (Forever): Cooldowns polls the live rank under the stored row's id
- Ranks (Forever): the ready flag uses any known rank's usability
- Ranks (Forever): a poll reads the cache, never the spellbook's rank walk
- Ranks (Forever): the grid draws the live rank's icon, deduped on the live id
- Ranks (Forever): the ticker reads the live rank's cooldown
- Ranks (Forever): the icon tooltip shows the live rank
- Ranks (Forever): the simulator's kick is the live rank
- Ranks (Forever): the diagnostics list calls a known higher rank learned, and names it
- Ranks (Forever): the Spells page's name, icon and known mark follow the live rank
- Ranks (Forever): adding any rank stores the family's rank-1 id
- Ranks (Forever): disable, category and remove find the row by any rank's id (KC-REV-3)
- Ranks (Forever): a row stored under a rank's own id is still found by that id
- Ranks (Retail): every answer is the id itself and the Forever table is never read
- Ranks (Retail): IsUsable is Compat.IsSpellUsable's first value
- Ranks (Retail): two rank ids stay two rows, two icons and two stored entries
- Ranks (Retail): every consumer asks the client the stored id
- Feral Charge (Forever): the bear form's override carries the cooldown and the icon
- Feral Charge (Forever): in cat form the slot stays and is never ready (no interrupt)
- Feral Charge (Forever): with no form aura the base id is asked
- Feral Charge (Forever): a form change re-reads the override on UPDATE_SHAPESHIFT_FORM
- Feral Charge (Retail): UPDATE_SHAPESHIFT_FORM is not registered and no override is read
- Feral Charge (Forever): UPDATE_SHAPESHIFT_FORM routes to both rebuilds

### test_seed_clients.lua (10)

- Seed (Forever): a fresh profile holds the nine Forever lists and no Retail pair
- Seed (Forever): a profile an out-of-date run left gains the absent lists and keeps its Retail pairs
- Seed (Forever): a list the player emptied keeps its key and is never re-seeded
- Seed (Forever): a Tauren Warrior's War Stomp appears once
- Seed (Forever): the racial comes from Forever's table
- Seed (Forever): the customized count reads Forever's pairs only
- Seed (Forever): a one-list reset restores Forever's list
- Seed (Forever): resetall gives back Forever's nine lists and nothing else
- Seed (Retail): the Retail lists are seeded and the Forever tables are never read
- Seed (Retail): a populated profile is never re-seeded, as before

### test_admission_clients.lua (11)

- Admission (Forever): a spell the player knows is admitted on the live pair
- Admission (Forever): any rank of a known family is admitted
- Admission (Forever): a spell the pet knows is admitted
- Admission (Forever): an unlearned spell on the class's Forever list is admitted
- Admission (Forever): an unlearned spell outside the list is refused, naming no Cooldown Manager
- Admission (Forever): another class's list takes any spell
- Admission (Forever): /kcd spells add refuses an unlearned spell off the list and adds nothing
- Admission (Forever): the Cooldown Manager gate, its tag, invalidator and section are absent
- Admission (Forever): the section list is Retail's in order with cmcache alone dropped (KC-REV-5)
- Admission (Retail): the Cooldown Manager gate still refuses an untracked spell on the live pair
- Admission (Retail): the tag, the invalidator and the cmcache section are still there

### test_spells_page_clients.lua (13)

- Spells page (Forever): the spec maps reach Druid, the class a 1..GetNumClasses loop loses
- Spells page (Forever): a spec's token is its class's, and a Retail token is refused
- Spells page (Forever): an early nil spec answer falls back to the class's one spec
- Spells page (Forever): a class the Forever lists do not carry is unknown
- Spells page (Forever): reset refuses a Retail spec token and writes no orphan list
- Spells page (Forever): reset refuses a Retail-only class
- Spells page (Forever): a CLASS alone names that class's one list, for every verb
- Spells page (Forever): the command words say [CLASS], never [CLASS SPEC]
- Spells page (Forever): the picker reads Class, one row per Forever class with one name
- Spells page (Forever): the page opens on the player's own class list
- Spells page (Retail): the picker, the tokens, the classes and the words are as before
- Spells page (Retail): reset still takes what it is given, as before
- Spells page (Forever): the Defaults popup and the list tab speak of a class

### test_state.lua (25)

- State: the combat flag starts false and holds `debug` session-only
- State.SetInCombat coerces any truthy value to a real boolean
- State: the combat listener owns all three combat/login events
- State: the combat listener is an AceEvent registration, not a frame
- State: PLAYER_REGEN_DISABLED / _ENABLED drive the flag both ways
- State: PLAYER_LOGIN seeds the flag from InCombatLockdown
- State: PLAYER_LOGIN releases its own registration after seeding
- State: a stand-up never re-registers PLAYER_LOGIN
- State: every combat transition fans out COMBAT_STATE with the new flag
- IsHostileUnitCasting is false for a nil unit or one that doesn't exist
- IsHostileUnitCasting is false for a friendly caster
- IsHostileUnitCasting is true for a hostile CAST
- IsHostileUnitCasting is true for a hostile CHANNEL
- IsHostileUnitCasting is false for a hostile unit doing nothing
- IsHostileUnitCasting only truth-tests the cast name, never reads it
- IsHostileUnitCasting collapses the API multi-return to position 1
- ApplyInterruptibleAlpha refuses a frame that can't take the secret
- ApplyInterruptibleAlpha declines when the unit is absent or friendly
- ApplyInterruptibleAlpha declines when the unit has no cast at all
- ApplyInterruptibleAlpha maps interruptible -> alpha, uninterruptible -> 0
- ApplyInterruptibleAlpha defaults the visible alpha to 1
- ApplyInterruptibleAlpha passes a SECRET notInterruptible through verbatim
- ApplyInterruptibleAlpha reads the CHANNEL flag from position 7, not 8
- ApplyInterruptibleAlpha prefers the cast over a simultaneous channel
- ApplyInterruptibleAlpha never inspects the cast name it gates on

### test_events.lua (6)

- one bad name does not stop the rest of Cooldowns' block
- one bad name does not stop the block on a client without C_EventUtils (the pcall rung)
- one bad name does not stop the block without LibKa0s (the stub bodies)
- /kcd debug events names the rejected event
- the [Init] line is unchanged when nothing was rejected
- a frame RegisterEvent honors __badEvents

### test_event_routes.lua (14)

- DeliverEvent: SPELL_UPDATE_COOLDOWN runs Cooldowns' OnCooldownEvent once and answers 1
- DeliverEvent: PLAYER_TARGET_CHANGED runs every module that registered it, and counts them
- DeliverEvent: PLAYER_REGEN_DISABLED reaches core/State.lua's boot listener
- DeliverEvent: a UNIT_SPELLCAST_ event reaches only the filters for its unit
- DeliverEvent: a disarmed filter runs nothing
- DeliverEvent: a stood-down addon delivers nothing, with no latch check of its own
- DeliverEvent: an event nobody registered answers 0
- DeliverEvent: a handler that raises costs only itself and names itself on the console
- DeliverEvent: a raising cast handler costs only itself
- EventRoutes: a registration made through NS.SafeRegisterEvent directly is not a route
- EventRoutes: a target is recorded once, and a filter once per (module, unit)
- DeliverEvent: an unreadable AceEvent registry answers 0 and says so once
- each module's RegisterLifecycleEvents sits directly under its own doc block (KC-REV-6)
- DeliverEvent: a raise builds nothing for the log while logging is off

### test_locale.lua (17)

- frFR Elemental Shaman seeds a non-empty default spell list (issue #8)
- frFR and enUS Elemental Shaman seed byte-identical spell lists
- frFR player spec resolves to the locale-invariant numeric spec ID
- frFR client resolves a localized spec name typed at the slash command
- frFR Elemental Shaman actually watches its cooldowns end-to-end (issue #8)
- the Spells editor labels specs in the client's own language
- SpecDisplayName falls back to the English token for an unknown spec
- a spec-name lookup that ran before the client was ready retries later
- every default spell list is reachable on a French client
- the locale scan actually reads the surface it is meant to guard
- every L[...] key the addon subscripts is defined in locales/enUS.lua
- every user-facing literal in the settings surface is routed or recorded
- every recorded residue literal is still unrouted in the file that names it
- every residue entry carries one of the declared classes
- the three reworded cast-bar descs are keyed as the panel renders them
- every slash help row in core/KickCD.lua reads its description through NS.L
- every slash-row and probe key locales/enUS.lua defines is read (no dead keys)

### test_units.lua (26)

- Units.LIST is target then focus
- target is never linked; focus honors its link flag
- Icons(focus) resolves to target's icons when linked
- IsEnabled combines master and per-unit enable
- CopyStyling snapshots target appearance into focus and unlinks
- Label.text is per-unit and not link-resolved
- IconGrid:ReconcileUnits enables focus once units.focus.enabled is true
- Castbar:ReconcileUnits mirrors IconGrid's enable/disable transitions
- master-enable off then on disables then revives both units without a reload
- LabelStyle resolves to target's style when focus is linked
- LabelShow follows the link: a linked focus mirrors target's show (spec 2b)
- CopyStyling snapshots target label.style + show, keeps focus text (spec 2a/2b)
- CopyStyling carries every icons, castbar, label.style and label.show row onto focus
- CopyStyling's copy is deep: focus gets its own color tables
- CopyStyling writes every copied row, and the link, as ONE Store.SetMany
- CopyStyling runs each row's onChange, and orientation's cannot undo the copied growDirection
- CopyStyling announces each section once and refreshes the panels structurally once
- CopyStyling logs ONE [Set] summary line counting the rows it changed
- CopyStyling still runs onChange per row with the log muted
- a CopyStyling the seam refuses writes nothing at all
- units.focus.link is a General-stamped row, drawn by the Units page's band
- `/kcd set units.focus.link` writes it, announces units and repaints structurally
- the band's Link to Target tick writes the link through Helpers.SetAndRefresh
- General's Defaults re-links Focus and survives the refresh raised inside the library's loop
- the link row repaints structurally only when the link actually changes
- CopyStyling onto an already-unlinked Focus still refreshes the panels once

### test_schema.lua (47)

- Settings.Schema is assembled from the settings/* files
- Validate reports 0 errors on the shipped schema
- every stored row resolves against DEFAULT_PROFILE
- every row's panel and section are known
- Every schema row has a string path and a known type
- Store.Get walks a dotted path into db.profile
- icons/castbar/label schema rows are unit-scoped and valid
- Store.FindRow locates a row by path
- General exposes focus rows; unit-selector panels still filter them out
- label panel carries per-unit label rows; General no longer does
- every label-panel row's default is a member of its static values list
- PartitionUnitRows splits alwaysPerUnit rows from styled rows
- debug console stays session-only: it is a row, and it never reaches the db
- Show spell name's tooltip points to where the spell name's color is set
- castbar: every row under Enable cast bar ends with the Needs tail
- label: every row under Show label ends with the Needs tail
- Non-interruptible > Fill's Bar color tooltip names /kcd sim start miss as the way to see the look
- Text label > Placement pairs the attached widget's point first, then the label's
- every pinned tab draws its subsection headings in the designed order
- every page partitions into the designed tab strip, in strip order
- no page draws a tab twice: every group's rows are contiguous
- every schema page names at least one tab, so every one draws a strip
- every schema row on every page carries a `group`
- every color row is followed IMMEDIATELY by its class-color companion
- no color row anywhere carries `disabledIf`
- every swatch's tooltip says the alpha still applies under class color
- each color pair declares WHICH class it means, on both halves
- a unit page's strip is identical for Target and for Focus
- the Unit picker is drawn in the page's chrome band, never into the scroll
- the Unit banner retargets the page and every tab follows it
- the Unit picker is one selection shared by every per-unit page
- a linked Focus draws the strip FIRST and the note as content
- a linked Focus's tab strip is disabled and desaturated
- an unlinked Focus's tab strip is left operable and undimmed
- the General page's FIRST tab is named exactly `Master controls`
- Lock frame carries the library's unlocked-is-the-preview tooltip (lockIsPreview)
- Master controls holds exactly the canonical rows, in canonical order
- every canonical Master control is declared exactly ONCE in the repo
- the tab's closing button pair is the composer's afterGroup, not a page hook
- Label text declares itself an EditBox, so it is not an empty dropdown
- no string row in the addon is a dropdown over nothing
- every media row draws Ka0sMedia_*, and the TOC loads no second picker
- every tab on every page is classified as mixed-kind or single-subject
- a tab that mixes kinds of control carries a subgroup on every row
- a single-subject tab draws NO subsection heading
- no page draws a hand-rolled heading in place of H.Section
- General > Advanced draws Displays (Frame strata) then Simulator (the step delay), paths unchanged

### test_schema_store.lua (10)

- the settings seam is a LibKa0s-Schema-1.0 instance
- a write announces CONFIG_CHANGED once with the row's section
- `/kcd set enabled false` stands the addon down in the same turn
- Copy styling is one SetMany: one [Set] copy target→focus: N rows line, each section announced once
- a bad value in a batch writes nothing
- an unknown path is refused, never stored
- a stored table is a copy
- a raising onChange propagates after the store
- degraded: Store.Set("enabled", false) writes through and takes the disabled hold, with no Lua error
- degraded: Store.Set on any other composed path is refused

### test_database.lua (32)

- DEFAULT_PROFILE carries the expected top-level shape
- OnInitialize built a live db with a merged profile
- Schema version lives in db.global, not the profile (KCD-20)
- NS.SCHEMA_VERSION is the migration target and a fresh install ends on it
- MigrateProfile is a no-op at the current schema version
- MigrateProfile treats a missing version as v1 and walks forward to current
- MigrateProfile adopts a legacy per-profile dbVersion even past AceDB backfill (KCD-20)
- GetSpellList returns nil for an unseeded class/spec
- MigrateSpecKeys rewrites an English spec-name key to its numeric spec ID
- MigrateSpecKeys rewrites a LOCALIZED spec-name key to its numeric spec ID (issue #8)
- MigrateSpecKeys is idempotent on an already-numeric profile
- MigrateSpecKeys leaves an unmappable key in place rather than dropping data
- MigrateSpecKeys does not clobber an existing numeric key on collision
- DEFAULT_PROFILE nests appearance under units.target / units.focus
- FoldLegacyUnits moves a legacy top-level config under units.target
- FoldLegacyUnits is idempotent and leaves a fresh v2 profile untouched
- DEFAULT_PROFILE ships an identical label.style for target and focus
- BackfillLabelStyle adds a missing label.style and preserves show/text
- BackfillLabelStyle is idempotent and leaves an existing style untouched
- BackfillLabelStyle key-fills a missing field onto an existing style, leaving other keys untouched
- DB label.style.color default matches the settings schema color row default (DB<->schema sync)
- a stored NONE font flag reads back as the empty string after migration
- the font-flag migration leaves every other token exactly as it found it
- the font-flag migration is idempotent and survives a half-built profile
- a raising OnInitialize fails T.load instead of passing silently
- allowInitError keeps the OnInitialize raise on the instance for the case to assert
- the v9 -> v10 step moves a stored Ka0s Friz Quadrata TT to Ka0s Ubuntu in every profile (R3-FRIZ)
- a migration at login is one line, held until logging goes on
- the first spell lists of a new install are counted in that line
- a login that changes nothing holds nothing
- a step that fails at login is named in that line, with its error
- a profile switched to with logging on logs the lists it was given

### test_color_shape.lua (28)

- the schema declares at least one color row per color-bearing panel
- every schema color default is keyed, never positional
- every schema color default carries all four channels
- every color row declares hasAlpha, so the picker keeps its alpha channel
- the built profile stores colors keyed
- DEFAULT_PROFILE and the schema agree on every color
- Util.Unpack reads the keyed shape
- Util.Unpack still reads a positional array, so a stray one renders rather than blanks
- no module reads a color by positional index any more
- a pre-migration profile's array colors convert to the keyed shape
- the migration bumps the stored schema version so it runs once
- an already-keyed color passes through the migration untouched
- a second stored profile has its positional colors converted when it becomes active
- a second stored profile has its 'NONE' font flags rewritten when it becomes active
- a hybrid whose keys differ from the default keeps its keys and loses its array
- AceDB defaults declare schemaVersion 0
- a fresh install ends at v6 with no step raising
- a raising step leaves the stamp where it was
- the slash layer needs no color codec now the shapes agree
- set and get round-trip a color through the library with no translation
- every dropdown row's values is a keyed hash, never an array of records
- every static dropdown declares its order, so nothing silently alphabetizes
- the anchor dropdown still reads top row, bottom row, sides, center
- an LSM-backed row resolves its values at call time, never at declaration
- the valueGate hint explains WHY a gated dropdown value was rejected
- a rejected gated value carries the hint through the slash layer
- a valueGate probe whose values() raises leaves the gating setting restored
- GateHint never writes the profile when the row declares valuesFor

### test_bus.lua (13)

- AceEvent mock fans one message out to two distinct targets
- Two receivers on the SAME target clobber (proves keying is by target)
- Addon SendMessage reaches a registered module target
- a batch holds a nil-section announcement and sends it once, as nil
- NewBusTarget gives each receiver its own target — both fire (KCD-09)
- a string method is dispatched as target:Method(message, payload)
- a registration with no handler calls the method named after the message
- UnregisterMessage stops delivery to that target and no other
- after enable, each module is subscribed to exactly its own set of wire names
- NS.MSG declares the five bus messages with the wire names the modules use
- no authored file types a bus message literal outside the catalog
- with LibKa0s present, reading an undeclared NS.MSG key raises at the call site
- with LibKa0s absent, NS.MSG is the plain table with the same keys and wire names

### test_compat.lua (8)

- Compat exposes the spec shims
- GetSpecialization prefers C_SpecializationInfo
- GetSpecializationInfo passes the multi-return through
- GetSpecialization falls back to the deprecated global when C_ is absent
- GetSpecializationInfo falls back to the deprecated global when C_ is absent
- GetSpecializationInfo(nil) answers nil without calling the client
- with LibKa0s absent, every routed reader answers the major's absent value
- with LibKa0s absent, the IsSecret guard answers what the library answers

### test_compat_client.lua (10)

- compat client: the six members are functions on NS.Compat on both arms
- compat client: ClientKey, IsForever and IsRetail answer the kit profile on both arms
- compat client: ForClient(nil) is true, a declared client only on that client, an unknown token raises
- compat client: a client that is neither answers nil and serves undeclared features only
- compat client: RegionalNames follows RegionalUniqueNamesEnabled, false where it is absent
- compat client: UnitCharacterName is the whole name with regional names, name and realm without
- compat client: UnitCharacterName never joins a secret part
- compat client: no shipped file but core/CompatClient.lua reads a project id or the regional-names switch
- compat client: the boundary check is falsifiable, a planted read is found
- compat client: core/CompatClient.lua loads straight after core/Compat.lua and before core/SimSetup.lua

### test_forever_world.lua (11)

- Forever world: the instance is a WoW Forever client on both kit profiles
- Forever world: nine classes at their real ids, and a 1..GetNumClasses loop loses Druid
- Forever world: one spec per class at its real id, named for the class
- Forever world: the player is a Hunter at 1485 until a case makes it another class
- Forever world: the spec count is the namespaced member only; the bare spec globals are absent
- Forever world: C_SpellBook knows each rank only once it is taught, per bank
- Forever world: the deprecated spellbook shims are absent
- Forever world: there is no global cooldown spell 61304
- Forever world: a character is First Surname
- Forever world: a typed secret answers its underlying type and reads secret
- typed secrets install alone on a mock set of either client

### test_compat_api.lua (57)

- Compat._firstReturn tolerates a nil API (pre-12.0 client)
- Compat._firstReturn collapses a multi-return to position 1
- Compat._firstReturn forwards its arguments to the API
- Compat._firstReturn returns a nil first value even when later ones are set
- GetSpellCooldown reads the modern C_Spell info table
- GetSpellCooldown returns the inert tuple when the API yields no info
- GetSpellCooldown treats a missing isEnabled as enabled, missing isActive as inactive
- GetSpellCooldown coerces a non-boolean isActive to false
- GetSpellCooldown passes SECRET timings through without touching them
- GetSpellCooldown falls back to the deprecated global on a pre-12.0 client
- GetSpellCooldown's legacy path reports a zero duration as off cooldown
- GetSpellCooldown's legacy path reads an isEnabled of 0 as DISABLED, nil as enabled
- GetSpellCooldown's legacy path refuses to compare a secret duration
- GetSpellCooldown returns the inert tuple when NO cooldown API exists
- GetSpellCooldown answers exactly five values on every branch
- GetSpellCooldownDuration hands back the opaque handle unchanged
- GetSpellCooldownDuration is nil on a client without the 12.0 API
- GetSpellTexture prefers C_Spell and falls back to the global
- GetSpellTexture is nil when neither API exists
- GetSpellInfo flattens the modern info table into the legacy tuple order
- GetSpellInfo resolves a typed NAME and hands back the spellID at position 6
- GetSpellInfo is nil for an unknown spell, without falling through
- GetSpellInfo falls back to the deprecated global's multi-return
- GetSpellInfo's legacy rung drops a real rank rather than reporting it as the icon
- GetSpellTexture answers exactly one value when the client answers two
- IsSecret is LibKa0s-Compat-1.0's member when the payload is present
- IsSecret answers a strict boolean, and false on a client without secrets
- no authored file outside core/Compat.lua reads issecretvalue itself
- GetSpellCharges flattens the modern charge table
- GetSpellCharges is nil for a spell without charges
- GetSpellCharges passes a SECRET charge count through untouched
- GetSpellCharges falls back to the deprecated global
- IsSpellAvailable rejects a non-number spell ID outright
- IsSpellAvailable is true when C_SpellBook knows it on the player's bank
- IsSpellAvailable falls back to the player's spellbook for racials and professions
- IsSpellAvailable catches PET spells on the pet's bank
- IsSpellAvailable is false for an unpicked talent choice-node sibling
- IsSpellAvailable never asks the deprecated shims, which a client may not load
- IsSpellAvailable answers false with C_SpellBook absent, never raising
- IsSpellAvailable on WoW Forever: a taught rank, a pet's Spell Lock, nothing untaught
- IsSpellUsable reads the SpellUsabilityInfo table form
- IsSpellUsable reads the two-boolean form some Midnight builds return
- IsSpellUsable normalizes the legacy API's 1/nil into real booleans
- IsSpellUsable defaults to usable when no API is available
- GetCastingInfo builds a record from the CAST API's positions
- GetCastingInfo falls through to the channel shim when not casting
- GetCastingInfo is nil when the unit is neither casting nor channeling
- GetChannelInfo reads notInterruptible from position 7, spellID from 8
- GetChannelInfo is nil when the API itself is missing
- a FRIENDLY unit's cast is forced to uninterruptible regardless of the API
- a HOSTILE unit's raw notInterruptible flag is returned unchanged
- the friendly override applies to CHANNELS too, not just casts
- the cast record carries SECRET name/texture/flag/id without inspecting them
- the cast record attaches the plain-number CastingDuration object
- a channel record sources its duration from UnitChannelDuration
- a record survives a client with no duration API at all
- isChannel is a real boolean on both record paths

### test_compat_debug.lua (13)

- DebugInterrupt bails with the unit name when the unit does not exist
- DebugInterrupt defaults the unit to target
- DebugInterrupt's header quotes the unit name and reports canAttack
- DebugInterrupt renders a secret-tainted unit name as <secret>
- DebugInterrupt reports 'not casting' / 'not channeling' when nothing is cast
- DebugInterrupt dumps all nine UnitCastingInfo positions, in order
- DebugInterrupt dumps eight UnitChannelInfo positions — notInterruptible at 7
- DebugInterrupt renders a secret notInterruptible without touching tostring
- with LibKa0s absent the interrupt dump still renders secrets as <secret>
- DebugInterrupt renders a nil position as the literal nil
- DebugInterrupt skips the casting block entirely when the API is absent
- DebugInterrupt closes with the addon's own visibility and glow decisions
- DebugInterrupt writes every line through a caller's emit sink, and nothing to chat

### test_compat_units.lua (27)

- Compat.UnitExists passes the unit through and answers the API's value
- Compat.UnitIsDead passes the unit through and answers the API's value
- Compat.UnitCanAttack asks the client with the player as the first argument
- Compat.UnitCastingInfo returns every value, nil holes included
- Compat.UnitChannelInfo returns every value, nil holes included
- Compat.UnitCastingDuration returns every value, nil holes included
- Compat.UnitChannelDuration returns every value, nil holes included
- Compat.UnitExists answers false with the API absent
- Compat.UnitCanAttack answers true with the API absent
- Compat.UnitIsDead answers false with the API absent
- Compat.UnitCastingInfo answers nil with the API absent
- Compat.UnitChannelInfo answers nil with the API absent
- Compat.UnitCastingDuration answers nil with the API absent
- Compat.UnitChannelDuration answers nil with the API absent
- Compat.NewDuration answers nil with C_DurationUtil absent
- Compat.NewDuration builds a duration and sets it from start and length
- Compat.NewDuration answers nil, without raising, when the constructor raises
- Compat.NewDuration answers nil, without raising, when the setter raises
- Compat.NewDuration answers nil when the constructor yields nothing
- GetCastingInfo builds its record from the swapped NS.Compat members
- GetCastingInfo falls through to the swapped channel members
- GetCastingInfo forces uninterruptible through the swapped UnitCanAttack
- State.IsHostileUnitCasting reads the unit through NS.Compat
- State.ApplyInterruptibleAlpha feeds the swapped member's flag to SetAlphaFromBoolean
- IconGrid.InstanceCasting reads the unit through NS.Compat
- IconGrid's interruptible resolve reads positions 8 and 7 through NS.Compat
- Castbar:Reevaluate starts the bar from the swapped NS.Compat members

### test_spec_reads.lua (8)

- PlayerSpecID: a spec id of 0 is no spec; on WoW Forever the class's one spec stands in
- PlayerSpecID: a negative spec id is no spec either
- PlayerSpecID: a real spec id still answers, on both clients
- spec count: NS.Compat reads the namespaced member, never the deprecated global
- spec count: absent member answers 0, never raising
- spec info by class: NS.Compat passes the client global's returns through
- spec names on WoW Forever come from the namespaced count: Warrior is 1491
- spec names on Retail keep Blizzard's order and localized names

### test_interrupt_flag.lua (5)

- GetCastingInfo: a plain nil notInterruptible reads false, on both clients
- GetChannelInfo: a plain nil notInterruptible reads false, on both clients
- the cast record keeps a plain flag, and a secret one untouched
- ApplyInterruptibleAlpha hands SetAlphaFromBoolean false for a plain nil, on both clients
- ApplyInterruptibleAlpha passes a secret flag through untouched

### test_sim_seam.lua (9)

- Sim seam: NS.SimSeam is the library's seam and NS.SimHost the host's own table
- Sim seam: Unwrapped() is EMPTY after the whole addon loads (host contract H2)
- Sim seam: Keys() carries every read the simulator answers, and no PURE member
- Sim seam: idle, a wrapped member answers exactly what the client answers
- TOC: core/SimSetup.lua loads straight after the compat family, under a LOAD-BEARING comment
- Sim stubs: surface parity with a live instance and the live seam, both ways
- Sim absent: NS.Sim:RunVerb prints the needs-library line once and answers absent
- LibKa0s absent: `/kcd sim` reaches the stub through the degraded dispatcher
- `/kcd sim` while disabled is refused with the library's line and does not reach NS.Sim

### test_sim_world.lua (21)

- SimWorld: Build answers the empty world shape
- TOC: modules/SimWorld.lua loads straight after modules/UnitLabel.lua
- SimWorld cooldowns: an idle spell answers ready, usable and a zeroed duration
- SimWorld cooldowns: StartCooldown answers t, 12, true, 1, true and a 12 s duration
- SimWorld cooldowns: the expiry timer clears the cooldown and fires SPELL_UPDATE_COOLDOWN once
- SimWorld cooldowns: ClearCooldown ends it at once and cancels the expiry timer
- SimWorld GCD: an on-GCD spell answers the GCD, an offGcd spell answers ready
- SimWorld GCD: an on-GCD spell's own longer cooldown wins over the GCD
- SimWorld charges: SetCharges, UseCharge, the recharge timer and the 0-charge lockout
- SimWorld units: target exists, is attackable and alive; party1 is absent; player exists
- SimWorld casts: UnitCastingInfo answers the client's nine positions and a 3 s duration
- SimWorld casts: a channel answers through UnitChannelInfo and nil through UnitCastingInfo
- SimWorld casts: the same enemy set as focus answers the same cast on focus
- SimWorld items: a listed item reads carried and ready; an unlisted one answers the live client
- SimWorld items: UseItem runs a cooldown whose expiry fires BAG_UPDATE_COOLDOWN; ClearItemCooldown ends it
- SimWorld items: SetItemOwned takes a carried item away and back; a worn one answers equipped
- SimWorld: W.PROVIDED is the fourteen keys, the three item reads included
- SimWorld idle: with no session every member answers the live client
- SimWorld no world while active: the providers answer fallback(...)
- SimWorld.CanBuild: true with a duration constructor, false when NewDuration answers nil
- SimWorld: the mutators are no-ops with no world installed

### test_sim_session.lua (25)

- TOC: modules/Sim.lua loads straight after modules/SimDrivers.lua, under a LOAD-BEARING comment
- Sim session: NS.Sim is the live instance bound to NS.SimSeam, not core/SimSetup.lua's stub
- Sim refusals: each condition alone refuses with exactly its line and builds nothing
- Sim refusals: stood down with no slash instance refuses with the fallback line, not an error
- Sim refusals: InCombatLockdown alone refuses as combat
- Sim refusals: with every condition set they refuse in CHECKS order, one by one
- Sim refusals: `item` with no enabled item row refuses with its own line; other scenarios still start
- Sim refusals: a list of items alone is refused with the no-spell line, for `item` too
- Sim refusals: the library refuses an unknown scenario and a second session first
- Host.ResolveSpells: the first watched interrupt is the kick, the first other kept spell the CC
- Sim start: STARTED, the engine rebuilt on the world, the spells resolved, the panel asked, ready
- Sim deliver: NS.Sim:Fire('SPELL_UPDATE_COOLDOWN') runs Cooldowns' handler
- Sim stop: the world dropped, combat cleared, and the engine re-synced with the seam OFF
- Sim stop: reason `combat` with simulated combat delivers NO PLAYER_REGEN_ENABLED
- Sim stop: no simulated combat, no PLAYER_REGEN_ENABLED
- Sim saved data: KickCDDB is identical before a start and after a start, a step and a stop
- Host.Play: an unknown step kind raises a clear error, and the run pauses
- Sim panel: PanelRows while idle previews the first scenario's steps
- Sim panel: stepLabel names `your kick` by the real spell while running, the role word idle
- Sim panel: stepTip names the events, the engine and, once played, the detail
- Sim panel: anchorTo is the target grid while shown, else the focus grid, else nil
- sim.stepDelay: a 0.5 to 10 s slider in 0.5 s steps, default 1, on the General page (R3-SIM-KC)
- Host.DelayAfter reads the sim.stepDelay setting, else a step's wait, else 1 s (R3-SIM-KC)
- Sim run: waits the sim.stepDelay setting between steps, and a change lands from the next step (R3-SIM-KC)
- Sim stop: a listed item follows REAL possession again, whatever the session answered

### test_sim_interference.lua (13)

- Sim interference: a REAL PLAYER_REGEN_DISABLED stops with `combat`, and real combat stays
- Sim interference: a REAL PLAYER_ENTERING_WORLD stops with `world`
- Sim interference: a REAL GROUP_ROSTER_UPDATE stops with `group` only when the player is in a group
- Sim interference: a SIMULATED GROUP_ROSTER_UPDATE never reaches the watch target
- Sim interference: a profile switch stops with `profile`
- Sim interference: unticking Lock frame (Store.Set locked false) stops with `unlocked`
- Sim interference: /kcd unlock, /kcd toggle and NS.ToggleLock refuse while a session runs
- Sim interference: /kcd resetall refuses while a session runs, and KickCDDB is unchanged
- Sim interference: the spells resets and the Spells Defaults popup refuse while a session runs
- Sim interference: /kcd disable stops the session FIRST, before any module suspends
- Sim interference: a REAL target change and a REAL cast start are absorbed
- Sim interference: the watch target registers only while a session runs
- Sim diagnostics: the sim section says idle, then names the running session

### test_sim_drivers.lua (39)

- SimDrivers: the module publishes DRIVERS and EVENTS, one EVENTS row per driver
- TOC: modules/SimDrivers.lua loads between modules/SimWorld.lua and modules/Sim.lua
- SimDrivers: the host's Play runs the driver and the step tip names its events
- SimDrivers Combat: on fires PLAYER_REGEN_DISABLED, marks the session, and the engine enters combat
- SimDrivers Setup: your kick gets the step's charges, all ready, then SPELL_UPDATE_CHARGES
- SimDrivers Target / Focus: set the unit (named from the scenario's enemies) and fire the change
- SimDrivers CastStart: fires UNIT_SPELLCAST_START for every unit showing the enemy
- SimDrivers CastStart: an uninterruptible cast, shown on no unit, fires nothing
- SimDrivers ChannelStart: fires UNIT_SPELLCAST_CHANNEL_START with (unit, castGUID, spellID)
- SimDrivers Interruptible: flips the flag and fires UNIT_SPELLCAST_INTERRUPTIBLE
- SimDrivers Delay: lengthens the held cast and fires UNIT_SPELLCAST_DELAYED per unit showing it
- SimDrivers Delay: a channel fires UNIT_SPELLCAST_CHANNEL_UPDATE; no cast fires nothing
- SimDrivers Delay: a pushed-back cast runs to its new end, not the old one
- SimDrivers Kick (a): no cast narrates, fires nothing, and answers `no cast`
- SimDrivers Kick (b): an uninterruptible cast narrates and fires nothing
- SimDrivers Kick (d): lands: cooldown, then SUCCEEDED, SPELL_UPDATE_COOLDOWN, then INTERRUPTED and STOP per unit
- SimDrivers Kick: an empowered cast ends with UNIT_SPELLCAST_EMPOWER_STOP, which the Fires lines name
- SimDrivers Kick (d): a channel ends with UNIT_SPELLCAST_CHANNEL_STOP
- SimDrivers Kick (c): on cooldown narrates the seconds left, fires nothing, and the cast goes on
- SimDrivers Kick (d): a charge spell spends a charge and also fires SPELL_UPDATE_CHARGES
- SimDrivers Kick: with no kick resolved it narrates and fires nothing
- SimDrivers PartyKick: narrates the member, spec, enemy and spell, then fires INTERRUPTED and STOP
- SimDrivers PartyKick: with no cast only narrates
- SimDrivers PartyKick: a member with a specID names its spec in the client's own words
- SimDrivers Complete: fires SUCCEEDED then STOP for each unit and ends the cast
- SimDrivers Cc: starts the 30 s CC cooldown and a 1.5 s GCD, fires SUCCEEDED and the cooldown update
- SimDrivers Cc: no CC resolved narrates only; a CC still cooling refuses truthfully
- SimDrivers Die: kills, ends the cast with STOP, and clears target and focus that show it
- SimDrivers Die: an enemy shown on no unit and not casting fires nothing
- SimDrivers Leave: narrates, then fires GROUP_ROSTER_UPDATE to no handler without raising
- SimDrivers Expire: kick: cancels the timer, clears the cooldown and fires SPELL_UPDATE_COOLDOWN
- SimDrivers Expire: a charge spell is back to full and fires CHARGES then COOLDOWN; cc resolves too
- SimDrivers ItemUse: puts your item on its cooldown and fires BAG_UPDATE_COOLDOWN
- SimDrivers ItemUse: with no item tracked it narrates and fires nothing
- SimDrivers Expire: item clears your item's cooldown, cancels its timer and fires BAG_UPDATE_COOLDOWN
- SimDrivers ItemGone / ItemBack: BAG_UPDATE_DELAYED hides your item's icon and brings it back, still cooling
- SimDrivers ItemGone / ItemBack: a worn item fires PLAYER_EQUIPMENT_CHANGED; no item fires nothing
- SimDrivers item count (TS3-1): with Show item count on, a use takes one from an unworn stack of 3; a worn item reads 1
- SimDrivers item count (TS3-1): a use never takes an unworn stack below 1

### test_sim_e2e.lua (24)

- SimScenario: the four #38 scenarios, `item` and `friend` fill NS.SimHost.SCENARIOS in order, each labeled
- SimScenario: each party member is a library sample character, its name never localized
- SimScenario: without LibKa0s the party is empty, and the load raises nothing
- TOC: modules/SimScenario.lua loads straight after modules/Sim.lua, under a LOAD-BEARING comment
- SimScenario: every timeline is pure: two calls answer equal steps and fire nothing
- SimScenario: the panel's idle preview lists exactly the first scenario's step labels
- Sim e2e pull: combat, both bars, your kick, the party's kicks, the CC's GCD, a death
- Sim e2e boss: your kick's charges go 2 -> 1 -> 0, and the expire step brings both back
- Sim e2e miss: the shield refuses a kick, breaks, the kick lands, the shield comes up, the cast completes
- Sim e2e leave: the roster update reaches no handler; the target swap snaps onto the cast
- Sim e2e item: your item is drawn carried and ready, cools on use, leaves and comes back, and is ready again
- Sim e2e friend: a friendly cast opens nothing, an unusable kick is not ready, an empowered cast is kicked
- Sim friend: the empowered cast left alone ends on its own time with EMPOWER_STOP
- SimScenario: the friendly caster is the library's healer, never a name of our own
- Sim e2e auto-run: `start pull` plays every step at the step delay, then FINISHED
- Sim pace: at a step delay of 4 s no kick lands on a cast that has already run out
- Sim pace: at 4 s the story holds: the pull's kick lands and is still cooling; miss refuses on cooldown
- Sim stop with fades live: `stop` mid-cast under Always leaves the bar hidden, no fade running, no strip
- Sim stop with fades live: in the masked mode the same stop already hid the bar at once
- Sim e2e miss with fades live, masked: 0 through the fade-in, up on the break, 0 mid-fade, gone at once
- Sim e2e pull with fades live, Always: the first cast's bar fades in, and your kick fades it out
- Sim e2e hold (TS3-2): your kick ends the cast with the client's pair, and the held bar keeps its hold
- Sim e2e hold (TS3-2): a party kick ends a cast with the same pair
- Sim e2e hold (TS3-3): `stop` during a held bar hides it, drops the hold, and its timer shows nothing

### test_sim_clients.lua (22)

- Sim (Forever): the party is the samples with a Forever kick, Counterspell and Shield Bash
- Sim (Forever): a party member is named whole, First Surname (forever-quirks-§4)
- Sim (Forever): without LibKa0s the party is empty (no copy of the library's rows)
- Sim (Forever): the story's kickers are the Mage and the Warrior, picked by class
- Sim (Retail): the party stays the four Retail kickers, by first name
- Sim (Forever): every enemy casts a spell WoW Forever has
- Sim (Retail): the enemies keep Retail's casts
- Sim (Forever): the boss story has no charge step, and its expiry is the kick's cooldown
- Sim (Retail): the boss story keeps its two charges
- Sim (Forever): every party step of every story names a member of the Forever party
- Sim (Forever): the pull is a dungeon pull; Retail keeps Mythic+
- Sim (Forever): only Counterspell and the bear Feral Charge are off the global cooldown
- Sim (Retail): every kick stays off the global cooldown
- Sim (Forever): the prepare leaves an on-GCD kick on the global cooldown
- Sim (Forever): all four stories play to their end for a Mage and a Warrior
- Sim (Forever): `item` plays to its end for a Mage and a Warrior, your item cooling and ready again
- Sim (Forever): `friend` plays to its end with no empowered step, every known rank of your kick unusable at once
- Sim (Forever): the pull narrates the whole names and Counterspell
- Sim (Forever): with no usable spell the refusal speaks of the class
- Cast routes (Retail): both filters route the empowered cast
- Cast routes (Forever): the empowered cast is absent by declaration, the rest kept
- Util.AddClientRoutes: adds the routes only on a client the declaration names

### test_probe.lua (23)

- Probe: a bare probe and `status` answer one line, stopped and empty before a start
- Probe: start stamps the client, its build and the addon, and writes a start entry
- Probe: the start entry records each rank's answers and the rank the resolver picks
- Probe: the start entry says whether the global cooldown spell answers
- Probe: stop unregisters every event and stamps the record; start again resumes it
- Probe: clear drops the record; while running a fresh, stamped one goes on
- Probe: an unknown word prints the usage line
- Probe: its chat lines are read through NS.L (KCD-15)
- Probe: `/kcd probe` is a top-level verb and `debug probe` its alias, the same line each
- Probe: the `/kcd debug` list names the probe
- Probe: a target's cast records whether its flag is nil, plain or secret
- Probe: a cast on a unit the addon does not track is not recorded
- Probe: a form change records the form and Feral Charge's override (U16)
- Probe: a spellbook change is recorded only when its answers changed (U17)
- Probe: clear forgets the last spellbook answers, so the next change records a baseline
- Probe: the spellbook signature walks every Spell Lock rank in P.SPELL_LOCK
- Probe: a fired after-cast read drops its handle, so the list stays bounded
- Probe: combat start records the tracked kick's cooldown secrecy (U20)
- Probe: past the cap the oldest entry that is not a start goes, and is counted
- Probe: a long string is cut, and a table or function is stored as its type
- Probe: a handler that raises is recorded as an error entry, never thrown
- Probe: nothing is recorded while a simulation runs, and the start refuses during one
- Probe: Retail records the same start entry, stamped retail

### test_client_shape.lua (10)

- Client shape: the TOC carries the Retail and WoW Forever numbers and no load-gating line
- Client shape: the Forever number arms the kit's missing-globals scan for both clients
- Client shape: the README names both clients in its H1, its WoW badge and its closing clients sentence
- Client shape: the CLAUDE.md gate, DEPENDENCIES.md and docs/testing.md name both suite runs
- Client shape: docs/testing.md names the hybrid default instance as a known limitation (KC-REV-2)
- Client shape: docs/forever-quirks.md carries the vendored Forever catalog, then its own section
- Client shape: the ARCHITECTURE per-client table names every declared feature
- Client shape: each per-client feature's answer is the running client's
- Client shape: docs/smoke-tests.md names each theme's client and carries the WoW Forever theme
- Client shape: DEPENDENCIES.md's runtime section carries its Large data row, and the kit's load gate is wired

### test_sim_marker.lua (24)

- sim marker: modules/SimStrip.lua loads straight after modules/SimScenario.lua, before Diagnostics
- sim marker: the strip's line is in the locale
- sim marker: idle, no strip is built and no bus target is held
- sim marker: a start shows a cyan strip docked on each enabled grid's top edge, parented to it
- sim marker: with the label above the grid, the grid's strip stacks clear of the label
- sim marker: with a 200 px label font the grid's strip stacks clear of the label's text, not its holder
- sim marker: with no label above the grid, an anchored cast bar under the grid bounds the block below
- sim marker: with the label above a cast bar anchored above the grid, the block reaches that label
- sim marker: with the label on a cast bar above the grid but not above the bar, the bar bounds the block
- sim marker: a cast bar anchored to its grid carries no strip of its own
- sim marker: a free cast bar carries its own strip, docked on it and parented to it
- sim marker: a CONFIG_CHANGED mid-session re-docks: a bar set free gains its strip
- sim marker: a grid hidden between casts hides its strip with it, and the panel stays
- sim marker: a disabled unit's grid carries no shown strip
- sim marker: the strip's level is the library's (display + 5): no HUD.MARKER slot
- sim marker: a stop hides every strip and releases the bus
- sim marker: without the library's strip, no error, and the panel marks the session
- sim marker: a start opens the step panel with no close mark
- sim marker: Escape does not take the panel down while a session runs
- sim marker: the panel stays up across the session's steps
- sim marker: a stop gives the idle panel its close mark back
- sim marker: a stop puts the panel back on UISpecialFrames, once
- sim marker: the pin is the library's, d.panel.close = "session" (Sim minor 8)
- sim marker: PS-KC: a layout pass mid-session places the drag strip's stack, though it is hidden

### test_sim_checkbox.lua (14)

- Sim mode is a session-only Master controls row at state.sim, beside Lock frame
- the launcher and the box share NS.IsSimMode / NS.ToggleSim, the acts of `/kcd sim`
- ticking runs the bare `/kcd sim` verb, unticking runs `/kcd sim stop`
- the box reads the live sim: unticked idle, ticked while a scenario plays, unticked after
- a sim that starts or stops elsewhere repaints the open panel (RefreshScalars)
- R7-SIM: an open, idle sim window reads ticked, and closing it unticks the box
- R7-SIM: ticking opens the sim window and the box stays ticked
- R7-SIM: a sim running with its window hidden reads ticked
- R7-SIM: unticking a running sim stops it and hides its window
- R7-SIM: the sim window's OnShow and OnHide repaint the open settings page
- R7-SIM: the repaint rides the library's panel.onShown, not a host hook on the frame
- R7-SIM: the launcher's Sim mode entry reads the same rule
- TS-4: with fades live, `/kcd sim panel` closing the idle panel unticks the box at once, mid fade-out
- Reset all settings stops a running sim and never starts an idle one

### test_sim_start_panel.lua (10)

- sim start panel: `/kcd sim start <scenario>` starts and shows the pinned step panel
- sim start panel: the panel is asked once per start, by the library alone
- sim start panel: the bare `/kcd sim` shows the panel and starts nothing
- sim start panel: a typed start after the player closed the panel shows it again
- sim start panel: a session's panel takes the Tool window scale, live too, and the grid does not
- sim start panel: a Restart after the panel was hidden mid-run shows it again
- sim start panel: the panel's Start starts with the panel up and pinned
- sim start panel: the Master controls Sim mode box opens the panel, and its Start runs pinned
- sim start panel: the launcher's Sim mode entry (NS.ToggleSim) opens the panel
- sim start panel: a refused start (the grids unlocked) shows no panel

### test_sim_panel_header.lua (2)

- sim panel header: idle before any session, the gear sits beside the close
- sim panel header: after a session stops, the gear moves back beside the close

### test_sim_real_name.lua (5)

- real name: the check is live on this host, a planted read of the player's name is caught
- real name: the unlocked preview (KickCD's test mode) never names the player
- real name: the four Retail scenarios and `friend` never name the player
- real name: the four WoW Forever scenarios and `friend` never name the player, surname included
- real name: `item` never names the player on either client (test and sim re-look 2026-12-14, TS-REV)

### test_sample_names.lua (3)

- sample names: no Sample/Mock name literal in the addon's own shipped code
- sample names: the scan is falsifiable (a planted literal is found, prose and plain words are not)
- sample names: the scan reads the addon's own files, the simulator's party among them

### test_debuglog.lua (13)

- DebugLog module loaded with its public API
- FormatPlain is clean, un-colored, and well-shaped (debug-logging-§3)
- FormatColored carries the same fields as FormatPlain (no drift)
- debug flag defaults OFF and lives in State, never in SavedVariables (debug-logging-§5)
- SetEnabled is the single write seam and toggles State.debug
- SetEnabled brackets each session with a console line at both ends (debug-logging-§5)
- NS.Debug is a no-op when disabled (zero capture) and appends when enabled
- NS.Debug sanitizes secret args and never errors
- NS.Debug passes plain args through unchanged
- scrollbar + line-counter sync methods exist (debug-logging-§11)
- sync methods are a clean no-op before the window is built (debug-logging-§11)
- building the console + Add/Clear run the guarded sync headlessly (debug-logging-§11)
- console WINDOW visibility is decoupled from the capture flag (debug-logging-§5)

### test_debuglogsetup.lua (24)

- modules/DebugLog.lua has been deleted, not left beside the library
- the TOC lists core/DebugLogSetup.lua and no longer lists modules/DebugLog.lua
- FormatPlain renders <ts> | [<tag>] <msg> byte for byte
- FormatColored keeps the steel-blue stamp, tan tag and escaped pipe
- a nil tag renders as empty brackets rather than the string 'nil'
- the console registers under the same frame name modules/DebugLog.lua hardcoded
- the console title is the plain name (no Ka0s) plus the library's own suffix
- the debug flag stays the addon's — the library never keeps a copy
- the enable ack renders the state word green, through the addon's tagged printer
- the disable ack renders the state word red
- enabling brackets the session and follows it with the host's [Init] summary
- NS.Debug is bound bare off the instance and takes no self
- NS.Debug is zero-cost when the flag is off
- a numeric format slot still renders correctly now the library stringifies every arg
- a secret argument renders as the shared sentinel and cannot raise
- with LibKa0s absent the stub answers every DebugLog member the addon calls
- the degraded stub still flips the flag and still prints the ack
- the degraded stub's RunDiagnostics prints the library-absent line, writes nothing, returns 0
- the degraded stub renders no line of its own
- the degraded stub carries no copy of the line format or the state hexes
- every string the debug console renders resolves to prose, not to its own key
- the console title and checkbox carry prose, reached the way the UI reaches them
- the vendored DebugLog major falls THROUGH a key-returning locale table
- DebugLogSetup: the library is told the FOLDER name, not just the frame name

### test_diagnostics.lua (24)

- `diagnostics` is a COMMANDS row and a `debug` word, and nothing else runs it
- no source file under core, modules or settings spells a report alias
- the addon hands the library its sections with the lifecycle first
- the report runs every section and none of them fails on a live load
- the state section says stored enabled, stood down, holds and both schema versions
- while disabled every section still runs and the runtime ones say they are stood down
- the report stands nothing up: no hold, no registration, no stored write
- the settings section prints the always rows and only the rows that differ
- the spells section lists the live class and spec with unlearned and disabled flags
- the spells section counts the lists that differ from their defaults
- the CM cache line reads the memo and never forces the walk
- the CM cache accessor names the three states without walking
- the units section reports each unit's enabled and link state
- the events section names every event this client refused
- the runtime sections carry the three chat dumps, and chat receives none of them
- the IconGrid and Castbar sections give saved and live anchors per unit
- the IconGrid section counts what the grid draws, and what it dropped
- the IconGrid gate line names all three cached gate scalars, the raw cast state included
- a raising section costs exactly one line and the next section still runs
- a raising interrupt dump for one unit costs one line and the other unit still reports
- an over-cap report ends in the truncated line and then the end marker
- secret values in the cast record and the charges do not raise
- `/kcd diagnostics` turns logging on, then writes one chat line naming the count and Copy
- with LibKa0s absent both forms print the library-absent line and raise nothing

### test_reports.lua (9)

- /kcd spells list is a report: console, ungated, one chat pointer
- /kcd debug spells is a report: console, ungated, one chat pointer
- /kcd debug castbar is a report, on target or the named unit
- /kcd debug interrupt is a report, on target or the named unit
- /kcd debug events is a report when the client refused a name
- /kcd debug events answers an empty list in one chat line and writes nothing
- /kcd debug castbar|interrupt with no such unit answer in one chat line and write nothing
- a refused report verb writes nothing to the console and stays in chat
- without LibKa0s a report streams to chat with no pointer

### test_icongrid_layout.lua (8)

- Layout math is published on the IconGrid module
- IconGrid:Layout method survives alongside the geometry table
- parseAnchor normalizes modern, legacy, and CENTER tokens
- parseAnchor rejects invalid combos with the RIGHT/CENTER default
- parseGrow accepts perpendicular axes and defaults otherwise
- placeBlock RIGHT/CENTER geometry (primary left, block right, centered)
- placeBlock TOP/CENTER geometry (block above primary)
- placeBlock CENTER stacks both on the grid center

### test_icongrid_layout_pass.lua (10)

- Layout returns at once when the instance has no grid frame
- Layout re-reads the unit's config and binds every button, primary first
- Layout resolves every unset config field to its default
- Layout passes every configured field through
- an empty list keeps the frame at primary size and announces no primary
- a laid-out grid takes the block's size and announces the primary with it
- a truncated grid warns once per class/spec/cap, and re-arms when the cap changes
- a pass with no truncation clears the dedup key so a later overflow warns again
- the warning names ?/? when the player's class cannot be read
- the icons a small grid drops are one line, on a change, and so is their return

### test_icongrid_apply.lua (15)

- Icon:Apply skips glow work when no plain state field moved
- Icon:Apply arms the swipe ONLY on state work, not per payload
- a steady-state Icon:Apply refreshes the charges badge and nothing else
- Icon:Apply redoes glow work when `ready` actually flips
- Icon:Apply redoes glow work when the cooldown ends
- Icon:Apply forced re-apply redoes state work even when nothing moved
- Icon:Apply keeps the charges badge live when charges are secret
- the countdown takes its configured color, which it never had before
- the countdown's class color is the PLAYER's, on the Focus grid too
- the countdown's drop shadow is applied, and CLEARED again
- the icon border honors its class-color companion, player-scoped
- the ready glow's class color is the player's, and a toggle restarts it
- toggling the cooldown tint's companion rebuilds the alpha/tint curves
- master scale and master alpha reach the grid frame
- the icon zoom is floored at the library's crop at draw time, a tighter zoom standing

### test_icongrid_visibility.lua (27)

- the visibility deciders are published for testing
- visibilityMode reads the addon-wide setting
- visibilityMode defaults to 'always' when the field is missing
- the cast bar reads the SAME visibility setting as the grid
- master enable off hides the grid in every mode
- a fresh profile with no enable field reads as enabled
- unlocked shows the grid even in a mode that would hide it
- locked restores the mode's own decision
- 'always' shows regardless of combat or casting
- an unrecognized mode falls back to always-visible
- 'in_combat' follows State.inCombat in both directions
- 'in_combat' ignores InCombatLockdown, which lags the regen events
- 'target_casting' shows while the unit casts and hides when it stops
- 'target_casting' counts a CHANNEL as casting
- 'target_casting' hides when the unit doesn't exist
- 'target_casting' does NOT filter on hostility, unlike the interruptible mode
- 'target_casting_interruptible' shows for any HOSTILE cast
- 'target_casting_interruptible' hides for a FRIENDLY cast
- 'target_casting_interruptible' hides when nothing is being cast
- each unit's decision is made against its OWN unit token
- instanceCasting truth-tests the cast name without ever reading it
- instanceCasting is false for a unit that doesn't exist
- an empower start re-evaluates target_casting visibility
- a grid already hidden says so on the first refresh after logging goes on, once
- while unlocked the visibility line names the preview, not the mode
- in the interruptible mode a cast is two lines, and the gate line is only for a flip inside it
- the other modes keep the separate gate line

### test_icongrid_render.lua (46)

- the render helpers are published for testing
- SafeUnpackColor reads both the array and hash color shapes
- SafeUnpackColor honors the caller's cooldown-tint fallback
- SafeUnpackColor falls back to opaque white with no fallback given
- UnpackGlowColor reads a configured array color
- UnpackGlowColor falls back to the shipped yellow glow for a non-table
- UnpackGlowColor fills missing channels rather than returning nils
- the 'always' trigger glows unconditionally
- the 'never' trigger and any unknown token keep the glow off
- 'target_casting' asks the INSTANCE whether its unit is casting
- 'target_casting' is false for an instance with no predicate yet
- 'target_casting_interruptible' glows for ANY hostile cast
- 'target_casting_interruptible' does NOT glow for a friendly cast
- 'target_casting_interruptible' resolves per-unit, defaulting to target
- PlainStateMoved treats a first render as a change
- PlainStateMoved is false when nothing plain moved
- PlainStateMoved fires on a ready or isActive flip
- PlainStateMoved watches handle PRESENCE, not handle identity
- PlainStateMoved watches the charge timer's presence independently
- PlainStateMoved deliberately IGNORES charges, unlike the cooldown gates
- PlainStateMoved never compares a secret charge value
- an icon on a full cooldown is ticked even with the countdown text OFF
- a tick never re-arms a running swipe
- a tick after the cooldown ends hides the swipe and the text
- a recast inside the event lag is re-armed by the ticker, not lost
- a finished swipe on a still-active spell is re-armed on the next tick
- a charge-recharge tick never touches the icon body
- the ticker never compares a duration getter in Lua
- an icon's tooltip is owned at ANCHOR_NONE, never at a corner or the cursor
- an icon's tooltip opens right of the display, top level with the icon, when it fits
- an icon's tooltip opens left of the display when the right side would leave the screen
- an anchored cast bar is part of the display: the tooltip clears the bar, not just the grid
- the display group lists the grid first and only the members that show
- the drag strip is never a member: it shows only unlocked, when no icon takes the mouse
- a shown sim strip is part of the display: the tooltip clears the strip
- the unit label's text is part of the display while shown on the grid
- a label attached to the cast bar is a member only while the bar is anchored (KC-REV-1)
- a tooltip that grows after it is placed is placed again, re-clamped to the screen
- a tooltip refilled before its first size event is placed again on the next frame (RV124A-KC)
- OnLeave hides only a tooltip the icon still owns (RV124A-KC)
- with a Tooltip 1 copy winning LibStub the icon's tooltip is still placed beside the display
- the icon tooltip keeps no growth hook of its own: Tooltip.FollowGrowth owns it (RV124A-KC)
- with no room on either side the icon's tooltip is attached above the icon
- an icon whose geometry cannot be read gets its tooltip above the icon, never at the cursor
- an icon shows no tooltip while the tooltip option is off
- no HUD file anchors a tooltip at the cursor or a corner, nor hooks the strips' placement

### test_settings_coverage.lua (42)

- SC-1 cooldown text offset: the default anchors CENTER 0, 0 as before
- SC-1 cooldown text offset: a set offset reaches SetPoint
- SC-1 cooldown text offset: /kcd set clamps to -32..32 and a hand edit draws clamped
- SC-7 charges anchor: the default pins BOTTOMRIGHT -2, 2 as before
- SC-7 charges anchor: a set point reaches SetPoint, the offsets measured from it
- SC-7 charges anchor: /kcd set refuses a token outside the nine, a hand edit falls back
- SC-4 cooldown swipe: the default draws the swipe as before
- SC-4 cooldown swipe: off turns the swipe off on the pooled frame
- SC-27 text dim: the default dims the button, which carries the text, as before
- SC-27 text dim: off writes the dim to the art and leaves the button, and the text, opaque
- SC-31 item count: off by default, the badge stays hidden on an item as before
- SC-31 item count: on, the badge draws the count
- SC-31 item count: a secret count reads as none, a moved count is a state change
- SC-2 charges font: the default is NumberFontNormal's size, on the skin's face as before
- SC-2 charges font: a set size with the face companion off reaches the badge
- SC-2 charges font: /kcd set clamps the size to the composer's range
- SC-3 cast time format: the default reads remaining / total as before
- SC-3 cast time format: Remaining reaches the per-frame text through the cast's cache
- SC-3 cast time format: /kcd set refuses a value outside the two entries
- SC-9 hold: the default hides the bar the moment the cast ends, as before
- SC-9 hold: a set hold keeps the bar for that long, then hides it; a new cast cancels it
- SC-9 hold: /kcd set clamps to 0..3
- SC-9 hold: UNIT_SPELLCAST_INTERRUPTED then UNIT_SPELLCAST_STOP keeps the one hold
- SC-9 hold: UNIT_SPELLCAST_STOP then UNIT_SPELLCAST_INTERRUPTED keeps the one hold
- SC-9 hold: UNIT_SPELLCAST_FAILED then UNIT_SPELLCAST_STOP keeps the one hold
- SC-26 scale and opacity: the defaults leave the bar at scale 1 and alpha 1 as before
- SC-26 scale and opacity: a set scale reaches SetScale and a set opacity the resting alpha
- SC-26 scale and opacity: /kcd set clamps to the rows' ranges
- SC-5 position: the rows read the stored anchors, defaults 0, 120 / 260 as shipped
- SC-5 position: a typed X reaches the grid's SetPoint and a drag writes the key the row reads
- SC-5 position: the free cast bar's rows show only while Anchor mode is Free
- SC-8 unit visibility: the default follows General visibility for both units, as before
- SC-8 unit visibility: a unit's own mode reaches its grid's gate, its cast bar and the mask, alone
- SC-8 unit visibility (TS3-4): unlocked, placement outranks each unit's own mode; re-locked, the modes rule again
- SC-8 unit visibility: /kcd set refuses a mode that is not on the list
- SC-6 frame strata: the default draws every HUD display in MEDIUM, as before
- SC-6 frame strata: a set strata reaches the grids and the cast bars, their band order kept
- SC-6 frame strata: /kcd set refuses a strata outside BACKGROUND..HIGH, a hand edit reads MEDIUM
- PBR-KC-2 Unit visibility's tooltip names General visibility and the General page > Master controls
- PBR-KC-3 Frame strata's tooltip reads what it changes, then the library's tiers, then the default
- PBR-KC-3 Cast bar scale and the hold use the glossary pattern and the label's unit
- PBR-KC-4 the charges anchor tooltip says the offsets are not mirrored

### test_settings_review.lua (21)

- PF-14: the countdown's font block grays and says Needs Show cooldown text, the pair excepted
- PF-15: the charges offsets and font block gray while Show charges is off, each with its tail
- PF-16: Show tooltip on hover grays while the frames are unlocked and names Lock frame
- PF-20: every Cast bar row but Enable cast bar and the class-color pairs grays while the bar is off
- PF-21: Cast bar width grays under Auto-size while horizontal, height while vertical
- PF-23: Icon size grays while Icon position is Off
- PF-24: each text's anchor, offsets and length gray while its Show row is off, tails in order
- PF-29: every Text label row but Show label and the class-color pair grays while the label is off
- PF-29: a linked Focus's Label text follows Target's Show label, as the label itself does
- PF-31: every host-written row carries 'Default: <value>.', before any Needs tail
- PF-1: Master scale and Master opacity say the cast bars keep their own
- PF-3: Frame strata opens with the displays it sets, keeps the library's tiers and ends on its default
- PF-6 to PF-12: the Icons rows read in the glossary's words, with percent readouts
- PF-13: Suppress GCD swipe and text says it reads the cooldown's whole length
- PF-18: the glow's line length and lap rates carry their units
- PF-22, PF-25, PF-26: the cast bar's anchor points and the spell name's length
- PF-30: the label's two alignments say what they line up
- SR-1: every slider can be dragged back to its own default
- SR-2: the cast bar's hold row fits the label budget, and so does every other row
- SR-3: Enable cast bar says what stops while it is off
- SR-4: the label's attach and anchor rows name the display it is pinned to

### test_layers.lua (14)

- LAYERS names the HUD strata once, as MEDIUM
- LAYERS orders the icon ladder fill < border < effect < effect frames < overlay
- LAYERS puts the cast bar band above every grid level and the handles above both
- the grid is a MEDIUM, clamped root at UIParent + HUD.GRID
- an icon's swipe, border, glow host and text overlay sit on the named rungs
- the countdown and the charges badge draw on the text overlay, which takes no mouse
- the glow is started with the named ICON.GLOW frame level, not LibCustomGlow's +8
- the cast bar is a MEDIUM, clamped root at UIParent + HUD.CASTBAR, above its grid
- the cast bar's spark and text overlay sit above its borders, which sit above the fill
- both drag handles sit at UIParent + HUD.HANDLE, above the cast bar's content
- a label attached to the cast bar draws over the cast bar, not under it
- a label attached to the grid draws over the grid's text, and re-levels after each reparent
- every SetFrameStrata in core/, modules/ and settings/ reads LAYERS.STRATA
- every SetFrameLevel in core/, modules/ and settings/ names a LAYERS.LEVEL member

### test_icongrid_curves.lua (13)

- each unit gets its own curve pair
- an unlinked focus builds its curve from ITS OWN readyAlpha
- an unlinked focus builds its tint curve from ITS OWN cooldownTint
- a LINKED focus resolves to target's values
- CurvesFor never falls back to another unit's curves
- rebuilding with an unchanged config reuses the same curve objects
- an unrelated icons edit does NOT recreate the curves
- a readyAlpha edit DOES recreate the curve
- a cooldownAlpha edit DOES recreate the curve
- a cooldownTint edit DOES recreate the curve
- one unit's rebuild does not disturb the other's cached curves
- CurveSignature covers exactly the three curve-shaping fields
- the GCD -> real-cooldown handoff dims and tints the icon by ticks alone

### test_icongrid_curve_link.lua (6)

- the mock's curve evaluation actually reads control points
- a LINKED focus renders with target's cooldown alpha
- unlinking focus via the `units` section re-renders with ITS OWN alpha
- re-linking focus via the `units` section restores target's alpha
- unlinking picks up focus's own cooldown TINT, not target's
- a per-unit enable toggle also refreshes curves

### test_icongrid_gcd_classify.lua (5)

- a real cooldown in its final second still renders as ON cooldown
- a GCD-only lockout still renders as READY
- the swipe stays visible through a real cooldown's final second
- the swipe is still suppressed for a GCD-only lockout
- classification falls back to remaining on a client without the total API

### test_icongrid_buildlist.lua (26)

- BuildActiveList renders one icon per enabled entry
- BuildActiveList preserves the saved list's ORDER
- the first entry becomes the primary icon the cast bar anchors to
- BuildActiveList replaces the previous list rather than appending to it
- an empty list produces an empty grid, not an error
- a disabled entry is skipped
- an entry with no enabled field is treated as enabled
- an entry with no spellID is skipped rather than acquiring a nil-keyed icon
- a spell the player cannot currently cast is not rendered
- a spell missing from the client's spell DB is not rendered
- a pet spell appears only while its pet is out
- a duplicate spellID is skipped, keeping the pool 1:1 with the ID
- the FIRST occurrence of a duplicated spellID is the one kept
- a duplicate that is DISABLED doesn't suppress the enabled original
- a duplicate is reported to the debug console when logging is on
- a SECRET icon texture is skipped instead of erroring the whole build
- a plain texture IS applied to the icon widget
- a class+spec with no saved list renders nothing and creates no entry
- BuildActiveList caches the unit's resolved icon config on the instance
- each unit builds from its own resolved config
- pool: a release/rebuild cycle allocates NOTHING new
- pool: the rebuild draws from the EXISTING widgets, not new ones
- pool: a release leaves no icon shown
- an icon rebuilt after Cooldowns already emitted keeps its cooldown
- with no Cooldowns state the seed is ready
- every unwatched seed is the shared READY_SEED table

### test_icongrid_glowgate.lua (10)

- RefreshAllGlows pushes the glow decision through every icon
- an unmoved gate short-circuits the per-icon loop
- an interruptibility flip moves the gate and re-iterates
- cast start and cast stop each move the gate
- the gate cache is per-instance, so target and focus don't clobber
- a SECRET interruptibility reading defeats the short-circuit
- the debug line dedups on the printed label
- each gate state gets its own debug label
- a friendly cast moves the gate for the target_casting trigger
- an unmoved friendly-cast gate still short-circuits

### test_icongrid_glow_knobs.lua (13)

- every glow knob's default is defaults/Profile.lua's, for both slots
- the Ready glow tab draws each knob as a primary | secondary pair with the knob's range
- a knob row is dimmed under another style and under Never, and live under its own
- the style dropdown is dimmed while its slot's trigger is Never; the swatch never is
- each style's _Start receives its own knobs, the slot's and not the other's
- the knob defaults draw the glow the library drew before the knobs existed
- a stored knob out of range is clamped, and a wrong type reads the default
- a moved knob restarts a running glow; an unchanged re-apply does not
- UpdateGlow hands the icon's slot config to StartGlow
- StopGlow stops all four styles under the KickCD key, the button style keyless
- a glow start hands the driver a fresh color array every restart
- no authored file drives LibCustomGlow-1.0 itself
- a LibKa0s-less load draws no glow and raises nothing

### test_switched_sections.lua (4)

- Ready glow draws only the styles a dropdown picks, and a hidden one comes back
- a column inside a shown glow group keeps dimming, and Never keeps its picked group
- Anchor mode draws the anchor rows only while the bar is anchored
- a switched row stays reachable while hidden

### test_icongrid_handle.lua (36)

- the grid carries a drag strip once its frame exists
- the strip's label names the addon and which grid it moves
- the strip's label carries no Ka0s brand (WT-KC)
- hovering the grid's strip attaches its tooltip centered above the strip
- ApplyLock shows the strip when it registers the drag and hides it when it clears it
- the strip is sized to its label plus the widget's reserve
- the grid's strip reads [?][settings][close]
- the grid strip's settings mark says what its click does
- a left click on the grid strip's settings mark opens this addon's settings
- a right-click anywhere on the grid strip opens what its gear opens
- the grid strip's gear opens the Units page on THIS unit's Icons entry
- the grid strip's X turns this unit off and keeps its settings
- the grid strip's X says what it hides and how to bring it back
- dragging the strip moves the GRID and saves its anchor
- the strip refuses to move a LOCKED grid
- the strip hangs above the unit LABEL when one is parked on the grid
- the strip keeps its old place when no label is above the grid
- a label parked on the CAST BAR is not in the grid strip's way
- a label anchored UNDER the grid is not in the strip's way either
- after a plain load both units' strips already clear the default label
- toggling the label re-places both units' strips through the bus
- PS-KC: the strip's extent is the unit's block, a child of the grid
- PS-KC: a grid growing down carries its strip centered on the block's top, one GAP clear
- PS-KC: the strip sits on the edge the grid grows away from
- PS-KC: the strip flips under the block when on top it would leave the screen
- PS-KC: the default grid's strip does not flip
- PS-KC: the strip spans the block, or its own natural width over a narrower one
- PS-KC: the default anchored cast bar, under the primary, bounds the block's bottom
- PS-KC: a cast bar anchored above the primary bounds the block's top, beyond it its label
- PS-KC: a label under the grid bounds the block's bottom
- PS-KC: a cast bar under the primary with its label under it: the label bounds the bottom
- PS-KC: the grid's own label wins its edge over a cast bar on that edge
- PS-KC: the block spans the grid's width from its top region to its bottom region
- PS-KC: a drop, a layout, a scale pass, a lock pass and a cast bar edit each place the strip
- PS-KC: a locked grid's passes place nothing
- PS-KC: the strip keeps all three marks and no host point

### test_lifecycle.lua (7)

- addon + all modules enable cleanly on the Ace3 login path
- IconGrid:OnEnable installs its bus subscriptions
- Cooldowns and Castbar subscribe to CONFIG_CHANGED after enable
- post-enable CONFIG_CHANGED re-layout runs end-to-end without error
- the enable cascade runs the addon's OnEnable first, then each module in creation order
- kit reach: NS carries AceConsole's Printf, rendered under the addon's name
- kit reach: module game events are recorded, validated and fireable

### test_unitlabel.lua (4)

- UnitLabel module is registered
- UnitLabel.ApplyAll runs without error for both units
- Castbar:GetCastbarFrame does not create an instance for an unknown unit
- UnitLabel:Apply parents the label to the icon grid, not the cast bar (General-visibility, not cast-gated)

### test_unitlabel_apply.lua (28)

- Apply writes the unit's own label text
- Apply writes an empty string rather than nil for a cleared label
- label TEXT stays per-unit even when the units are linked
- Apply pushes the configured size and color onto the FontString
- Apply always resolves a non-nil font path
- Apply falls back to a 14pt outline for a style with no size or flags
- Apply applies the configured horizontal justification
- Apply defaults justification to CENTER
- a LINKED focus renders target's styling but its own text
- Apply positions the label against its chosen ATTACH frame
- Apply parents the label to the ICON GRID even when attached to the cast bar
- Apply anchors POSITION to the cast bar while parenting to the grid
- re-applying never stacks anchors on the holder frame
- the label shows when the unit is enabled and show is on
- turning the label's show off hides it
- disabling the unit hides its label regardless of the show flag
- the master enable gates the label too
- a LINKED focus mirrors target's show flag (spec 2b)
- EnsureFrame builds the holder once and reuses it
- target and focus each get their own label widgets
- ApplyAll renders every unit in one pass
- Apply sets the drop shadow, and CLEARS it again
- the label color falls through to the stored swatch with the companion off
- the label takes the TRACKED unit's class color, keeping the stored alpha
- an unresolvable class falls through to the swatch, never to white
- a LINKED Focus resolves on the unit being drawn, not on the table's source
- a large label font grows UP, never down into the icon grid (KC-35)
- the text hangs off its holder by the label's own point (KC-35)

### test_castbar.lua (8)

- Castbar exposes the pure AutoSizeLong helper
- AutoSizeLong copies the grid extent verbatim when scales match
- AutoSizeLong shrinks the bar when the grid is scaled down (master scale < 1)
- AutoSizeLong grows the bar when the grid is scaled up (master scale > 1)
- AutoSizeLong honors the bar's own effective scale
- AutoSizeLong returns the fallback for a zero/nil grid extent
- AutoSizeLong treats a zero/nil scale as 1 (never divides by zero)
- UNIT_SPELLCAST_EMPOWER_START on target starts the bar and EMPOWER_STOP stops it

### test_castbar_helpers.lua (33)

- the Castbar pure helpers are published for testing
- UnpackColor reads an array-style color
- UnpackColor reads a hash-style color
- UnpackColor uses the CALLER's fallback for a nil color
- UnpackColor falls back to opaque white when the caller gives no fallback
- UnpackColor defaults a missing alpha to fully opaque
- TruncateName leaves a name shorter than the cap alone
- TruncateName leaves a name EXACTLY at the cap alone
- TruncateName clips and appends an ellipsis past the cap
- TruncateName treats 0 and nil as 'no truncation'
- TruncateName treats a negative cap as 'no truncation'
- TruncateName returns an empty string for a nil name
- TruncateName counts an accented name in characters, not bytes
- TruncateName counts a CJK name in characters, not bytes
- TruncateName leaves a Cyrillic name of exactly the cap alone
- TruncateName output is valid UTF-8 at every cap
- TruncateName passes a SECRET name through without measuring it
- StateConfig returns the configured per-state table when present
- StateConfig falls back when the state key is missing
- StateConfig rejects a non-table value stored under the state key
- the fallbacks are the shipped defaults, and defaults/Profile.lua declares them
- a malformed per-state config renders exactly like a fresh profile
- the interruptible fallback is gold, the uninterruptible red with a heavier border
- both state fallbacks carry every field the reskin path reads
- ToSetPoint maps every schema anchor token to a real SetPoint token
- ToSetPoint defaults a nil anchor to CENTER
- ToSetPoint passes an already-valid SetPoint token straight through
- FetchStatusBarTexture returns the LSM path when the key resolves
- FetchStatusBarTexture degrades to a client-shipped path for an unknown key
- FetchBorderTexture degrades to a client-shipped border
- FetchFont always yields a usable font path
- AutoSizeLong matches on-screen extents for frames at different scales
- AutoSizeLong accounts for scale INHERITED from a parent frame

### test_castbar_frame.lua (63)

- EnsureFrame builds the full widget stack once and reuses it
- EnsureFrame creates BOTH state bars and both backgrounds
- EnsureFrame parents the state bars inside the bar container
- EnsureFrame seeds both bars to an empty 0..1 range
- target and focus get separate frames, not one shared bar
- cast start installs ONE cached OnUpdate handler, per unit, not one per cast
- GetCastbarFrame never creates an instance for an unknown unit
- Start renders the cast name into the bar's FontString
- Start applies the user's name truncation
- Start blanks the name entirely when showName is off
- Start renders a record with no name without error and draws an empty name
- Start pushes the cast's icon texture onto the icon widget
- a CAST fills the bar 0 -> total
- a CHANNEL drains the bar total -> 0
- both stacked bars carry identical values so the alpha switch is seamless
- Start shows the frame and arms the per-frame OnUpdate
- Start refuses a record with no duration object rather than faking one
- the OnUpdate tick advances the bar as the cast progresses
- the OnUpdate tick writes the remaining/total countdown when showTime is on
- the OnUpdate tick leaves the countdown alone when showTime is off
- the OnUpdate script disarms itself once the cast record is gone
- an INTERRUPTIBLE cast shows the interruptible widgets and hides the others
- an UNINTERRUPTIBLE cast flips the whole stack the other way
- the alpha switch never branches on notInterruptible in Lua
- the no-cast state falls back to interruptible visuals
- the uninterruptible warning border is on and the interruptible one off
- the user's spell-name color reaches the label, in the keyed storage shape
- Stop clears the cast, empties both bars and disarms the animation
- Stop HIDES the bar while locked
- Stop leaves a PREVIEW on screen while unlocked, so it stays draggable
- the preview resets the bar range so it doesn't inherit the last cast's total
- Stop is safe before the frame has ever been built
- a cast starting out of combat is suppressed in the in_combat mode
- the same cast shows once combat is flagged
- disabling the cast bar for a unit keeps its frame hidden through a cast
- the interruptible mode masks the bar's alpha from the SECRET flag
- an interruptible cast in that mode stays fully visible
- ApplyAnchor in FREE mode restores the saved anchor against UIParent
- re-anchoring never stacks a second point on the frame
- EnsureFrame builds the library's drag strip in place of the hint text
- hovering the strip attaches its tooltip centered above the strip, the mark's too
- the cast bar's strip carries the settings mark beside its help mark
- the cast bar strip's settings mark says what its click does
- a left click on the cast bar strip's settings mark opens this addon's settings
- a right-click anywhere on the cast bar strip opens what its gear opens
- the cast bar strip's gear opens the Units page on THIS unit's Cast bar entry
- the cast bar strip's X turns this unit's cast bar off and keeps its settings
- a linked Focus's cast bar X writes Target's switch, the one that governs it
- the Target cast bar X hides a linked Focus's bar too, and only Target's when unlinked
- the cast bar strip's X says what it hides and how to bring it back
- the focus bar's strip is labeled for ITS unit
- the cast bar's strip hangs BOTTOM on the bar's block TOP, one GAP clear
- near the screen's top the cast bar's strip flips under its bar
- with the label parked on the bar's top, the bar's block reaches the label
- the cast bar's strip spans its bar, or its natural width over a thin one
- a drop, a re-anchor, a re-skin and a label edit each place the cast bar's strip
- ApplyLock shows the strip exactly where a drag would move the bar
- a drag finished on the strip persists the bar's new position
- the strip refuses a drag in PRIMARY mode and persists nothing
- an empty grid announcement drops the cached primary icon and anchors to the grid frame
- a focus grid announcement never touches the target bar's cache
- the cast bar's spell icon is cropped at the library's 0.08, through the library
- SC-3 Remaining (Retail): the tick hands the secret remaining duration to SetFormattedText and raises nothing

### test_fade.lua (18)

- the Window tab carries the library's three fade rows at general.*, defaults on, 0.2 s, 0.2 s
- window tab: Tool window scale is the fourth row, 0.5 to 2, default 1
- window tab: Tool window scale's tooltip names this addon's own tool windows and Master scale
- window tab: a new Tool window scale reaches the open debug console at once
- the owner's fade config is the live profile's Window tab, for KickCD's displays and the library's windows
- the icon grid fades in to its Master alpha and out to hidden
- a show during the grid's fade-out reverses it, and the grid is never hidden
- 0 s and the switch off show and hide the grid at once
- the Master alpha holds after a visibility refresh
- in the interruptible-only mode an uninterruptible cast's icons stay at 0 through the fade-in
- in the interruptible-only mode an interruptible cast fades in, and the cast's end hides at once
- the cast bar fades in, fades out to hidden, and a show mid-fade reverses it
- in the interruptible-only mode the cast bar of an uninterruptible cast stays at 0 through the fade-in
- a cast's start fades the locked cast bar in
- locking an idle unlocked cast bar fades its preview out
- a unit switched off fades its grid and its cast bar out
- a stand-down hides the grid and the cast bar at once and leaves no fade running
- the masked fade (Retail) hands SetAlphaFromBoolean the cast's secret flag at every step, grid and bar

### test_castbar_skin.lua (49)

- StructureSignature is stable for identical inputs
- StructureSignature moves when a structural field moves
- StructureSignature moves when the RESOLVED size moves
- StructureSignature ignores pure color fields
- StructureSignature DOES move for border size/texture
- Reskin stamps a structure signature on the instance
- a structural config change re-sizes the frame
- a SECOND structural change still lands (the guard is not one-shot)
- re-skinning with no config change leaves the signature untouched
- a color-only change does NOT move the structure signature
- a color-only change still repaints the bar
- force rebuilds the geometry even when the signature matches
- Reskin is safe before the frame has ever been built
- target and focus carry independent structure signatures
- ResolveBarSize floors the long and thick axes
- ResolveBarSize returns the configured size when auto-size is off
- ResolveBarSize leaves thickness alone in vertical orientation
- HORIZONTAL + iconPosition LEFT insets the bar from the left
- HORIZONTAL + iconPosition RIGHT insets the bar from the right
- VERTICAL remaps iconPosition LEFT to the TOP of the bar
- VERTICAL remaps iconPosition RIGHT to the BOTTOM of the bar
- iconPosition OFF hides the icon and gives the bar the whole frame
- a zero iconSize hides the icon as surely as OFF does
- iconSize is clamped to the bar's thickness
- HORIZONTAL grow RIGHT puts the spark on the bar's RIGHT fill edge
- HORIZONTAL grow LEFT reverses the fill and the spark rides LEFT
- VERTICAL grow UP puts the spark on the TOP fill edge
- VERTICAL grow DOWN reverses the fill and the spark rides BOTTOM
- the spark is sized across the bar and rotated 90 degrees when vertical
- the spark is unrotated and tall when horizontal
- showSpark=false hides the spark outright
- showSpark defaults to shown when unset
- both labels share the config font, and NONE flags normalize to empty
- absent fontFlags read as From skin: the Font outline's flags, OUTLINE under HUD text only
- showName / showTime false hide their labels, and only theirs
- the labels default to shown when the flags are unset
- name and time labels anchor per their independent position settings
- Reskin survived the peel as a method on the Castbar module
- the skin sibling reads its helpers off the module, not a private copy
- modules/Castbar.lua sits under the 1500-LOC hard cap (layout-§1)
- bar opacity folds into the per-state alpha, and is not a second SetAlpha
- a bar opacity outside 0..1 is clamped rather than passed through
- the cast time text takes its own color, which it never had before
- the font shadow is applied, and CLEARED again
- the font shadow is part of the structure signature
- every cast-bar swatch takes the TRACKED unit's class, not the player's
- the spell name takes the tracked unit's class, per state
- an NPC target falls through to the stored swatch, which is the common case
- a LINKED Focus paints in the FOCUS's class, not the linked-from target's

### test_castbar_debug.lua (19)

- DebugDump opens with the resolved unit and bails when it does not exist
- DebugDump defaults the unit to target
- DebugDump's unit line reports name, isUnit and canAttack
- DebugDump reports isUnit=self for the player's own unit
- DebugDump falls back to '?' when the unit has no name
- DebugDump stops after the no-cast line when nothing is tracked
- DebugDump flags a missed event when Compat still sees a cast
- DebugDump reports a plain boolean notInterruptible by value
- DebugDump reports a nil notInterruptible as interruptible
- DebugDump reports a secret notInterruptible without touching tostring
- DebugDump still reports a secret value when the curve evaluator is missing
- DebugDump reports the channel flag and the record's field TYPES only
- DebugDump reports secret record fields by type, never by value
- DebugDump renders the configured per-state colors from the live profile
- DebugDump reads colors through Util.Unpack, in the keyed storage shape
- DebugDump reports a missing color table as (missing)
- DebugDump reports the colors live on the StatusBar widgets
- DebugDump says (no widget) before the frame has ever been built
- DebugDump writes every line through a caller's emit sink, and nothing to chat

### test_debug_secrets.lua (9)

- castbar dump: a secret notInterruptible is reported secret, never as a plain value
- castbar dump: a plain flag still reports its value
- castbar dump: a secret unit name is rendered secret, never joined
- castbar dump: a secret UnitIsUnit or UnitCanAttack is reported secret, never branched on
- castbar dump: the unit is named in full, First Surname on WoW Forever
- interrupt dump: the header names the unit in full, First Surname on WoW Forever
- interrupt dump: a secret canAttack is rendered secret, never branched on
- interrupt dump: a typed secret flag at position 8 is described as secret
- cooldowns dump: a secret spell name is rendered secret, and every row still prints

### test_cooldowns.lua (22)

- SPELL_UPDATE_* burst coalesces to one Refresh per frame
- Refresh logs one coalesced line only when a spell changed
- Refresh marks a line the global cooldown explains (#15)
- Refresh marks the ready half of a GCD too (#15)
- Refresh does not mark a real cooldown that merely coincides with a GCD (#15)
- Refresh leaves a line MIXED with a real transition unmarked (#15)
- Refresh does not cry GCD when the global cooldown is not running (#15)
- Refresh coalesces multiple simultaneous changes into ONE line
- Refresh does not log when only the cooldown handle identity changed
- Refresh does NOT emit SPELL_STATE when only the cooldown handle changed
- a spell parked on an unchanged cooldown emits ONCE across many polls
- an isActive flip still emits on the poll it happens
- a secret charge count still emits on every poll (the conservative rule)
- Refresh logs a genuine on-cooldown -> ready transition
- Rebuild summary names the class/spec IDs and every watched + skipped spell
- Rebuild summary distinguishes an empty watched set from an empty skipped set
- Rebuild summary re-logs when only the SKIPPED set changes
- Rebuild summary logs on a material change and is silent on a repeat
- Refresh logs nothing when no spell changed
- debug spells prints a class/spec header then one sorted line per watched spell
- debug spells says so when nothing is watched
- Cooldowns:DebugDump writes every line through a caller's emit sink, and nothing to chat

### test_cooldowns_gates.lua (23)

- both gates are published for testing
- both gates treat a missing previous state as a change (first poll)
- both gates are silent when nothing at all moved
- both gates fire on a ready flip — the transition that matters most
- both gates fire on an isActive flip
- both gates fire when a cooldown handle APPEARS
- both gates fire when a cooldown handle DISAPPEARS
- both gates fire when a charge-recharge timer appears
- StateChanged is SILENT on a new handle for the same cooldown
- MaterialChange ignores a new handle for the same cooldown
- MaterialChange ignores a new CHARGE handle too
- both gates ignore charges that stayed nil
- both gates fire on a plain charge count that moved
- both gates ignore a plain charge count that held still
- both gates fire when charges appear from nothing
- StateChanged EMITS conservatively when either charge count is secret
- MaterialChange stays QUIET when either charge count is secret
- one secret side is enough to trigger each gate's secret rule
- a secret charge count never blocks a real ready/isActive transition
- neither gate ever reads a secret charge value itself
- Cooldowns.MasterEnabled defaults to true when the field is absent
- Cooldowns.MasterEnabled is false only for an explicit false
- module readers answer what NS.MasterEnabled answers

### test_cooldowns_refresh.lua (13)

- Refresh does nothing while the master enable is off
- Refresh does nothing before the first Rebuild
- a vanished spell is dropped, emits the ready sentinel, and is named drop=[]
- the summary line lists ready, then active, then drop, over the watched count
- a material change replaces the record and emits every field of the new state
- a secret-charges emit is not logged, so no line is written for it
- with the console off no GCD attribution is written onto any record
- an unchanged record keeps its GCD attribution only while a GCD runs
- a changed record is stamped with whose doing its transition was
- Refresh closes its spellPoll bracket once and a stateEmit bracket per emit
- an item's state reads the carried count with one GetItemCount call
- with Show item count off, a moved count emits nothing and the record follows it in place
- with Show item count on, a moved count emits and the payload carries it

### test_items.lua (25)

- Items: an item travels as 'item:N'; a spell keeps its number
- Items.ParseKey takes the key or a whole item link, anchored at both ends
- Items.ParseKey takes a Retail link, whose color is |cnIQ<n>: rather than hex (KC-REV)
- Items.Cooldown: running only with enable, a start and a duration
- Items.Cooldown (Retail): a secret start or duration (Kit.secret) reads as not running, without raising
- Items.Owned and Items.Texture (Retail): a secret count or icon reads as none, without raising
- The ticker's item path (Retail) draws a secret item cooldown as ready, without raising
- Items.Cooldown: a secret enable flag is tested for secrecy before any boolean test (KC-REV)
- Items.Owned: carried or equipped
- Compat item readers answer fixed values with no client API
- Database:AddSpell stores an item key as an item entry, and finds it by key
- Database:AddSpell refuses a string that is neither a spell id nor an item key
- Cooldowns polls an item the player has, and drops one they do not
- Cooldowns:Rebuild watches an item row under its key, and the dump takes a mixed list
- IconGrid draws a carried item with its own icon, and hides one the player has none of
- A bag update rebuilds only when a listed item's possession moved
- A spell-only spell list in between forgets the signature, so a possession change back is seen (KC-REV)
- PLAYER_EQUIPMENT_CHANGED: a listed trinket taken off and put away hides its icon; worn again, it is back
- Hovering an item icon while locked shows the item's own tooltip; unlocked, the icon takes no mouse
- A list with no item pays nothing for a bag update
- /kcd spells add item:<id> adds the item; remove item:<id> takes it out
- /kcd spells add refuses an item id the game does not have
- Spells page: an item row reads known while the player has it
- Spells page: the Type switches the add box to items, and an item id adds an item row
- Spells page: an item id the game does not have is refused and adds nothing

### test_settings_log.lua (21)

- Store.Set logs one debounced [Set] line with the settled value
- Store.Set formats an RGBA table compactly
- Store.Set prints a color in the keyed shape it is stored in
- ResetIconPosition restores units.target.anchors.icons to the default (Task 8 fix)
- ResetIconPosition writes nothing when the defaults tree is absent (M4-18 / KICKCD-R-08)
- the castbar page's Defaults logs ONE [Set] reset line counting the rows it changed
- the icons page's Defaults logs ONE [Set] reset line counting the rows it changed
- the label page's Defaults logs ONE [Set] reset line counting the rows it changed
- the general page's Defaults logs ONE [Set] reset line counting the rows it changed
- a Defaults on a page already at its defaults logs 0 rows, and no per-row line
- nested bulk acts log ONE line, the outermost's, with every level's rows
- the per-row [Set] line comes back after a Defaults, even one whose row raised
- Reset all logs ONE line in total, the profile handler's, counting the rows it changed
- with LibKa0s absent, Reset all logs only the profile handler's line, with no count
- with LibKa0s absent, a Reset all that reset no profile still closes its bracket
- a profile reset driven straight at the db logs its one line with no count
- a count taken for a reset that raised does not leak into the next reset
- a profile copy logs one [Set] copied line and announces the profile that is active
- the schema CLI's resetall, handed the same bracket, logs one [Set] reset all line
- a write still pending when an act opens logs BEFORE the act's line, with its own value
- a bulk copy that raises logs its one line once, marked, releases the mute and re-raises

### test_settings_spells.lua (4)

- Spells editor seeds its selection to the player's own class and spec
- Spells editor selection follows an in-game spec change (dropdown regression)
- Spells editor spec change also tracks a class it can render
- Spells editor exposes specs in Blizzard's order, not numeric order

### test_settings_spells_editor.lua (43)

- the Add-spell popup appends a validated spell to the selected list
- input the spell DB does not resolve is refused and nothing is added
- re-adding a spell already in the list re-enables it in place
- adding to a spec the user has never customized lazy-creates its list
- the band stacks the picker, a 6px gap and the add box in the library's List group
- a re-render from the picker's own callback does not release the picker under it
- the chrome band reserves room for the status line it writes refusals on
- an Icon in a row lines its ART up with the checkbox, not its frame
- a spell the Cooldown Manager does not track is tagged before the click
- a spell the Cooldown Manager does not track for the player's own spec is refused
- a spell the Cooldown Manager does track passes the gate
- the gate is DROPPED when the editor is not on the player's live spec
- an absent C_CooldownViewer falls through leniently rather than refusing
- an API that answers nothing is remembered as empty and never re-walked
- a category the client throws on is survived rather than aborting the walk
- a spell row carries its eight widgets in the visual column order
- every row in the list is the same height, which the drop arithmetic needs
- the row's status glyph reflects Compat.IsSpellAvailable and does not gate the row
- the row checkbox writes the entry's enabled flag as a real boolean
- a disabled row renders its spell icon and checkbox from the stored flag
- no row carries a move button any more
- Remove deletes exactly the row's entry
- the category dropdown writes the entry's category
- no Spells row widget hooks its pooled frame
- hovering the spell name shows the spell tooltip
- hovering the category dropdown shows the category tooltip
- the remove button draws the catalog mark, and the atlas only without LibKa0s
- a reorder drag never writes a row frame's OnUpdate
- RefreshRows builds the chrome block, then the rows, in that order
- the page draws its strip, and the rows land in the LIBRARY's scroll
- an empty list renders the guidance label instead of rows
- RefreshRows refuses to run against a hidden panel
- one commitSoon flush renders the Spells page once
- a raising render does not latch the guard
- while stood down a commit still repaints the open page
- a rebuild drains the scroll before building a new tree into it
- a re-render cancels the reorder controller BEFORE it clears the tree
- the selection cascade falls back to the first sorted class the defaults know
- a stale remove click after a rebuild cannot run off the end of the list
- a hide that releases the tree cancels the reorder controller too
- a hide with a drag in flight releases the tree, read through IsDragging() (LibKa0s#161)
- kit reach: a rebuild hands the previous header widgets back through AceGUI:Release
- the Add type tooltip names `/kcd sim start item`, the scenario that shows an item (TS-7)

### test_settings_spells_grid.lua (8)

- the list renders through H.RenderGrid into the page's scroll, as one holder item with no gap
- the holder is the scroll's one child, exactly as tall as the pooled rows
- the pool binds one row per entry, in list order, a ROW_HEIGHT stride apart
- a list change rebinds the rows in place, building only what the list grew by (#161)
- a rebound row shows its new entry exactly as a freshly built row would (#161)
- a full render lays the same pool under the new holder and builds the rows' widgets afresh
- with no ReorderPool the rows still draw, one group per entry
- an empty list renders the guidance label as the grid's one item

### test_spells_page_perf.lua (28)

- an enable toggle commits without rebuilding the page (fix 1)
- a category change commits without rebuilding the page (fix 1)
- a remove in the same commit window as a toggle still rebuilds the rows (fix 1)
- a remove redraws the rows and leaves the band and the strip up (fix 2)
- an add through the box keeps the box it was typed into (fix 2)
- a slash write while the page is shown redraws the rows only (fix 2)
- the add box's Spell/Item switch redraws the band and keeps the rows (fix 2)
- a class or spec pick still rebuilds the whole page (fix 2)
- a SPELLS_CHANGED burst updates the glyphs in place and builds nothing (fix 3)
- a burst of spellbook events reads the list's known state once (fix 3)
- the glyph's hint follows its in-place update (fix 3)
- a tab-back shows the kept rows and builds nothing (fix 4)
- closing Settings on the player's own spec and opening it again builds nothing (fix 4)
- closing Settings while browsing another spec still re-seeds the next open (fix 4)
- a tab switch keeps a browsed spec (fix 4)
- a slash write while the page is hidden shows on the next show (fix 4)
- a spellbook change while the page is hidden repaints the glyphs on the next show (fix 4)
- a spec change while the page is hidden shows the new spec's list on the next show (fix 4)
- a write made while the addon stands down shows on the next show (fix 4)
- an item row drawn before its name loaded is named on the next show (fix 4)
- a bag change while the page is hidden repaints an item row's glyph on the next show
- a spellbook change while the page is hidden redraws the add box on the next show
- a bag change while hidden redraws the add box in Item mode only
- in combat a show builds no widget, and the box waits for a show out of combat
- a show that renders the page does not build the rows a second time for a missing name
- an item the client never names costs a tab-back no widget
- the Spells page's full render, rows-only render and band are each timed (fix 5)
- the diagnostics report carries the library's timing section (fix 5)

### test_spell_registry.lua (30)

- `/kcd spells add` appends { id, other, enabled } and re-adding re-enables in place
- `/kcd spells add` lazy-creates the list of a spec that has none
- `/kcd spells remove` deletes exactly that spell, and a missing one writes nothing
- `/kcd spells enable|disable` stores a real boolean on the entry
- `/kcd spells category` writes the entry's category, and refuses an unknown one
- `/kcd spells reset` rebuilds ONE spec from the defaults and leaves the others alone
- the Spells page's Defaults popup rebuilds the selected spec from the defaults
- the Defaults popup rebuilds a class the profile holds no table for
- the page's Defaults popup and `/kcd spells reset` leave the same list
- a finished drag on the Spells page splices the dragged row to its drop index
- a per-spec reset of the player's own class keeps the racial, on both surfaces
- neither the Spells page nor `/kcd spells` writes a stored spell list itself
- Database:AddSpell appends, re-enables in place, and lazy-creates
- Database:RemoveSpell removes by spellID and reports whether it did
- Database:MoveSpell is a SPLICE to the index, not a swap
- Database:MoveSpell writes nothing for a move that goes nowhere or off the ends
- Database:SetSpellEnabled and :SetSpellCategory write one entry's field
- `/kcd spells remove` traces one [Spells] line with debug on, none with it off
- `/kcd spells reset` traces one [Spells] line with debug on, none with it off
- `/kcd spells resetall` traces one [Spells] line for the bulk rewrite
- each Database spell-list verb traces one [Spells] line
- a verb that writes nothing traces no write, only its refusal
- the Spells page's actions trace once, from the writer, not again at the call site
- Database:ResetSpellList rebuilds IN PLACE, so a held reference stays valid
- SpellInput.Resolve answers by id, by name, and nil for an unknown
- the page's ValidateSpellInput is SpellInput.Resolve, not a second copy
- SpellInput.ParseTail matches the longest name, then CLASS and SPEC
- the CM cache is invalidated by TRAIT_CONFIG_UPDATED even when the Spells page was never built
- SpellInput.Admissible has no opinion off the live pair or without the viewer API
- Database:AddSpell refuses a class token no client or default knows

### test_refuse_in_combat.lua (6)

- out of combat, Reset all settings' Yes resets the profile
- out of combat, the Spells page's Yes rebuilds the selected spec
- in combat, Reset all settings' Yes writes nothing
- in combat, the Spells page's Yes leaves the list as it was
- in combat, the library refuses the Reset all settings press: no popup, one line
- the host reaches the published refusal, never the library's internal name

### test_settings_widgets.lua (20)

- the settings helpers are published for testing
- SortedKeys returns a deterministic ordering
- SortedKeys returns an empty list for a nil or non-table input
- SpecOrder lists specs in Blizzard's order, not numeric order
- SpecOrder falls back to sorted numeric keys when the client can't be queried
- SpecOrder only offers specs the addon ships defaults for
- SpecOrder lists EVERY spec the defaults ship for that class
- SpecOrder is empty for a class with no shipped defaults
- Druid's four specs all survive the ordering
- ValidateSpellInput accepts a numeric spell ID and resolves its name
- ValidateSpellInput accepts an ID typed as a string
- ValidateSpellInput rejects empty and nil input
- ValidateSpellInput rejects an ID the client doesn't know
- ValidateSpellInput resolves a spell NAME to its numeric ID
- ValidateSpellInput rejects a name that resolves to no spell
- ValidateSpellInput refuses a name whose lookup yields no ID
- ClassDisplayName spaces the two-word class tokens
- TitleCaseToken lower-cases everything after the first letter
- TitleCaseToken returns an empty string for nil rather than erroring
- every shipped class token produces a non-empty display name

### test_options_panel.lua (35)

- the canvas frame carries OnCommit, OnDefault and OnRefresh from the library
- OnDefault reaches a defaultsOnClick parked AFTER the panel is built
- a page that parks no defaults action still has a callable, inert OnDefault
- NS.Settings.Helpers IS the library instance, decorated in place
- the host ships no widget maker, flow engine or layout constant of its own
- every page registers exactly once, through the library's registry
- no page file reaches a registry other than the library's
- a bool row renders a checkbox labeled from the row
- every schema row in the addon carries a tooltip body under one key or the other
- a number row renders a slider carrying the row's range
- a string row renders a dropdown listing the KEYED options in declared order
- a color row renders a picker with alpha and the decoded color
- ticking a checkbox writes through the addon's single write seam
- a checkbox write fires CONFIG_CHANGED with the row's section
- dragging a slider commits on mouse-up
- choosing a dropdown option stores the option KEY, never its index
- confirming a color stores the keyed shape the modules read
- the descriptor's scheduleTimer answers a cancelable handle
- a color drag commits once per throttle window
- an external write re-syncs an open widget through its refresher
- releasing a page's widgets drops that page's refreshers
- the Profiles page is vetoed from a global reset
- the Profiles page SHOWS the container AceConfigDialog fills, even a pooled (hidden) one
- a global reset also clears the state no schema row owns
- General's builder draws no bespoke control, and the band's Copy button keeps its tooltip
- every schema row the panel renders is labeled with prose, not with a key
- the panel's group and section headings are prose too
- libs/LibKa0s/Options.lua takes no locale override, so none can be mis-passed
- OptionsSetup: the Options descriptor is told the FOLDER name, and `info` is declared iff an IdList draws it
- General's Reset all settings tooltip says it is the same act as Profiles -> Reset Profile
- the General page's strip reads Master controls, Advanced, Window, Skin, with Skin last
- the panel's schema reader hands back a stored FALSE as false, not nil
- the landing page is drawn by the library's BuildLandingPage, logo and commands
- the descriptor queues the font preload and the skin picker's warm on the idle queue
- a composed row's tooltip says its default once

### test_options_panel_degraded.lua (11)

- with LibKa0s absent the schema loads complete BAR the composed blocks
- the hollow composers cost the degraded path no CLI reach beyond WS-02's route (a)
- the degraded stub keeps the global reset real
- the degraded stub opens no panel and says so once
- the linked-Focus note is plain text naming the band's Link to Target
- the General page draws Master controls, Advanced, Window and Skin tabs, with no empty Units tab
- a linked Focus page draws the full strip and only the link note, plus its alwaysPerUnit rows
- the Units band is one row: picker and enable, plus link and copy for Focus
- the band's acts carry each row's label and body, and the copy act its own
- clicking the band's Copy from Target copies Target onto Focus and unlinks
- the degraded stub carries no widget maker or layout constant

### test_skinsetup.lua (14)

- Skin seam: the owner is the folder name, and NS.Skin is its facade
- Skin seam: the read answers the client's default skin before the profile store exists
- Skin seam: the eight skin keys default to the client's skin, today's Scope and HUD text only
- Skin seam: every skin key is a skipRender row of the General page's Skin tab
- Skin seam: the skin row's values are every registered skin, in the library's order
- Skin seam: /kcd set refuses an unregistered skin and applies a registered one
- Skin seam: the registered setter writes through the store, and a copy repaints once
- Skin seam: /kcd set reaches an exception, and only its own half
- Skin seam: /kcd set reaches an override, and an empty one is the skin's own
- Skin seam: a profile switch applies the new profile's skin, Scope and overrides
- Skin seam: a profile reset takes the skin back to the client's default
- Skin seam: every LibKa0s-Widgets factory call names the owner
- Skin seam: the debug console, its copy window and the perf panel take the owner from addonName
- the profile default and the pre-store fallback name the library's DefaultSkin, never a literal

### test_skin_settings.lua (15)

- skin settings: under a non-default skin the Spells rows and chrome block paint, past the proxy
- skin settings: a release hands the Spells widgets back stock
- skin settings: under the defaults nothing on the Spells page is painted
- skin settings: the Units band's picker and Copy from Target paint through the proxy
- skin settings: the Profiles page paints the tree AceConfigDialog drew
- skin settings: the Remove mark is close.hot, { 1, 0.3, 0.3 } on Ka0s Default
- skin settings: the not-tracked tag is sem.warn, ff8000 on Ka0s Default
- skin settings: a row's own tooltip hint is titled in gtip.title
- skin settings: the host copy carries every token the settings pages read
- skin settings: with Ignore settings panel on, the page's tokens stay Ka0s Default's
- skin settings: the AceGUI-missing label is on the settings panel, so Ignore settings panel leaves it stock
- icon rule: a row's spell icon is cropped the library's 0.08 a side through SetImage, panel skinned or not
- icon rule: on a skinned panel the spell icon is edged in icon.outline on KickCD's own frame
- icon rule: with the settings panel left the client's the spell icon takes no edge
- icon rule: the spec picker's inline spec and class icons are cropped 8..92 of 100 (W.IconText)

### test_skin_hud.lua (18)

- HUD skin: every HUD media pick has a companion row, default true in the row and the defaults
- HUD skin: the icon border follows the ICON family, governing its thickness too
- HUD skin: the cast bar draws the skin's face, texture and border while following
- HUD skin: a companion turned off draws the player's stored pick again
- HUD skin: the icon border takes the skin's icon family, style and thickness
- HUD skin: a following cast bar draws the skin's flat icon edge, style and thickness
- HUD skin: "Solid" is registered as a LibSharedMedia border, the flat edge
- HUD skin: the countdown follows hud.font and the charges badge takes the skin's face
- HUD skin: with Ignore fonts on, every HUD text draws its own pick and the badge the client's number face
- HUD skin: the unit label follows hud.font, and a false companion is the player's face
- HUD skin: a skin switch repaints the HUD with no stored value moved
- HUD skin: no repaint while the addon is stood down
- HUD skin: the reset puts every companion on the skin once, keeps the picks, and walks past v6
- HUD skin: a pick turned off after the reset is never reset again
- HUD skin: a profile that was not active at the upgrade is reset when it becomes active
- HUD skin: without the library the step still sets the companions
- HUD skin: the step names only companions that read a boolean
- HUD skin: Copy from Target carries the companions with the pickers

### test_skin_fonts.lua (26)

- outline: a fresh profile stores HUD text only, the library's default, and wears it
- outline: a stored All text stays, the default's move migrates nothing (D-10)
- outline: the schema row offers the library's three modes, in its order
- outline: the write seam stores media.outline, and leaves it alone when it is nil
- outline: another addon's copy reaches the store through WriteChoice
- outline: the row's write applies the mode live
- outline: /kcd set refuses a mode the library does not know
- outline: the stored mode is applied at load and on a profile switch
- outline: without the skin engine the apply is a quiet no-op
- skin verb: the row sits right after config, with the library's help words
- skin verb: NS.RunSkinVerb hands O.SkinVerb this addon's picker spec
- skin verb: /kcd skin shows the picker on a profile that has closed it
- skin verb: without LibKa0s it prints the library-absent line
- From skin: every Font flags row leads with @skin and defaults to it, in the row and the defaults
- From skin: the HUD draws the Font outline's flags, and a picked flag wins
- From skin: without the library From skin draws OUTLINE, a pick as stored
- From skin: the step moves a stored OUTLINE onto From skin once, and keeps a pick
- From skin: an OUTLINE picked after the step is never moved again
- From skin: a profile that was not active at the upgrade is moved when it becomes active
- HUD size: on the skin's face 12 draws at 13 under Obsidian, 12 on its own face or under Ignore fonts
- HUD size: without the library a size is drawn as stored
- skin font kept: a picked face other than the skin's turns Use the skin's font off, once
- skin font kept: the skin's own face is the one the profile wears
- skin font kept: a box ticked again after the step is never turned off again
- skin font kept: a profile that was not active at the upgrade is stepped when it becomes active
- skin font kept: without the library the step still keeps the picks

### test_skin_flip.lua (33)

- skin flip: every color and shadow companion is a bool row defaulting on, in both places
- skin flip: a meaning color has no companion, and no class toggle has one
- skin flip: the picks' defaults moved to the Ka0s picks, in both places
- skin flip: Ka0s Default keeps this addon's pixels, with no shadow
- skin flip: a skin switch redraws every flipped surface with the skin's tokens
- skin flip: a live cast's spell name follows the skin through the curve, per state
- skin flip: each slot's glow reaches the driver in the skin's color through UpdateGlow
- skin flip: the meaning colors do not move with the skin
- skin flip: a companion off draws the stored swatch under every skin
- skin flip: a class color comes first, whatever the companion says
- skin flip: the shadow lands on a font object on all three texts
- skin flip: the charges badge draws the skin's HUD shadow, as the countdown beside it does
- skin flip: Ignore fonts leaves the stored shadow standing
- skin flip: a shadow alone moves the guarded half of the cast bar's re-skin
- skin flip: the companion toggle moves the signature too
- skin flip: with no library HudFont still draws and the stored colors stand
- skin gloss: a glossy skin shines both states' fills; Ka0s Default does not
- skin gloss: a player's own interruptible texture stays plain, through a replay
- skin gloss: a player's own uninterruptible texture stays plain, through a replay
- skin marks: the known glyph is the Ka0s mark in its meaning's color, the client's while ignored
- skin marks: a built Spells row marks its known glyph
- skin marks: the seam forgets a texture, with the library and without
- the step: every listed key follows and every stored pick and color is byte-identical
- the step holds the sentinel to the flags keys alone
- the step names no size, meaning color, class toggle, Scope key, color or pick
- a second run writes nothing, and a companion turned off afterwards stays off
- no schema row walks the record, so a companion off survives another page's Defaults
- the v8 -> v9 upgrade moves the active profile, and a profile change moves another
- the ladder's v8 row runs the step
- a stamp already at 9 still moves a login profile with no record
- a player's picked face goes back on the skin, the pick kept, with the rulings of 2026-11-01
- the step creates the record's table on a raw profile with none
- the step is the same write with the library absent

### test_class_color_follow.lua (10)

- class follow: an unresolved class falls to the skin's color while its companion is on
- class follow: a class that resolved still comes first, skin companion on or off
- class follow: the ladder answers four numbers, never the rung's name
- class follow: unlocked with no target, the Target and Focus labels draw the player's class
- class follow: locked with no target there is no stand-in; the skin, then the swatch
- class follow: NS.ClassStandIn is the player while unlocked or in Sim mode, else nil
- class follow: unlocked with no target, the cast bar's fill, background and time text draw the player's class
- class follow: a target swap repaints the Target label's class color
- class follow: a focus swap repaints the Focus label's class color
- class follow: a target swap reruns the cast bar's colors

### test_skin_picker.lua (32)

- Skin picker: the spec names this owner, its seams, General's Skin tab, and the unlock eye
- Skin picker: the login queued the showing for idle on the unseen default profile
- Skin picker: an unseen profile shows it; a seen one does not
- Skin picker: it shows after login, from NS:OnEnable's idle job, never in the login frame
- Skin picker: the idle job on a seen profile leaves a picker the player opened
- Skin picker: in combat a start waits for PLAYER_REGEN_ENABLED, once
- Skin picker: the hold and the showing after combat are one log line each
- Skin picker: the combat edge shows it even while State still reads in combat
- Skin picker: a held start is dropped by HideSkinPicker
- Skin picker: never while the addon is switched off
- Skin picker: a new profile and a reset profile show it again
- Skin picker: the title is Choose a skin, this addon's name is on its own line, and the eye shows
- Skin picker: the player's close marks it seen; this addon's own hide does not
- Skin picker: a profile that has seen it takes a shown picker down, unmarked
- Skin picker: the stand-down takes the picker down, unseen
- Skin picker: a pick previews, unsaved; Apply saves it and marks the picker seen
- Skin picker: the close control puts the old skin back, saves nothing, and marks it seen
- Skin picker: a new profile's close with no choice leaves the client's default skin
- Skin picker: the gear saves the pick and opens General on its Skin tab
- Skin picker eye: opened with the frames locked, the picker unlocks them through NS.SetLocked
- Skin picker eye: the eye locks and unlocks, and the close puts back the opening state
- Skin picker eye: the apply route relocks frames the picker unlocked
- Skin picker eye: the close route relocks frames the picker unlocked
- Skin picker eye: the escape route relocks frames the picker unlocked
- Skin picker eye: the gear route relocks frames the picker unlocked
- Skin picker eye: the hide route relocks frames the picker unlocked
- Skin picker eye: frames already unlocked are left alone, and stay unlocked after an eye round trip
- Skin picker eye: a lock the player made with /kcd lock while up is not undone
- Skin picker eye: a profile switch relocks the profile the picker unlocked, not the new one
- Skin picker eye: a profile reset while up leaves the reset profile's own lock
- Skin picker eye: a /kcd skin refused in combat does not unhook a later reset's drop
- Skin picker eye: an unlock the simulation refuses leaves nothing to undo

### test_skin_notice.lua (7)

- stood down at login: the notice shows no picker and answers standdown
- stood down at login: a notice another addon claimed is recorded, silently
- stood down in combat: the notice arms no retry timer
- in combat: the notice waits, and asking twice arms ONE retry
- the retry asks again once combat ends, and the notice is claimed
- a stood-down retry does nothing: the cancel puts it out, and NS.CancelSkinNotice is idempotent
- the host carries no hand-rolled notice retry: O.SkinNoticeArm owns it

### test_grid.lua (12)

- grid: Icons, Cast bar and Text label register as Units entries under their page keys, on both builds
- grid: the Unit band, then the rail Icons, Cast bar, Text label, 120 wide, opening on Icons
- grid: the draw order is PageBanner, NavRail, TabStrip
- grid: a rail click draws that entry's own strip under the same band
- grid: each entry keeps its own tab, including one chosen by the library's own strip click
- grid: choosing the other unit in the band keeps the entry and its tab
- grid: a linked Focus keeps the rail; each entry draws its full strip over the link note, inert unless it has a per-unit row
- grid: the band's ticks still follow a scalar write after a tab click, unlinked and linked
- grid: Defaults restores only the active entry's rows, for the unit in the band
- grid: the Defaults tooltip names the rail entry, the unit in the band, and who resets the band
- grid: SelectTab on an entry key selects the entry and its tab; other pages stay the library's
- grid: selecting an entry is refused in combat and moves nothing

### test_savebox.lua (6)

- Label text is a save box: typing stores nothing, Enter stores it
- Label text: unsaved text survives a redraw, on its own unit alone
- Label text: unsaved text is forgotten when the profile is switched
- Label text: unsaved text is forgotten when the profile is copied over
- Label text: unsaved text is forgotten when the profile is reset
- Label text: the Units page's Defaults forgets the unsaved text of the rows it resets

### test_settings_layout_guard.lua (1)

- layout guard: every stored path, type, default and range is the one it was before item 020

### test_settings_refreshers.lua (5)

- rendering rows registers refreshers
- ClearScroll empties the refresher registry
- a clear-and-rebuild cycle does not grow the registry
- RefreshAllPanels never runs a refresher from a cleared render
- ClearScroll is safe on a ctx that never rendered

### test_flow_traces.lua (14)

- OnProfileChanged logs a [Profile] line
- BuildActiveList writes ONE list summary for an unchanged list, however often it rebuilds
- the list summary names the spells it could not draw and the duplicates it skipped
- a cast bar logs its outcome once per change, not once per cast
- a per-unit enable and disable edge is one line from each module
- a rebuild that watches nothing says why, once for a repeated reason
- Cooldowns:Refresh stays silent across passes that change nothing
- a Clear re-arms the change-gated lines, so the next pass says where it stands
- a settings open refused in combat names the guard in the log
- the Cooldown Manager walk logs one build line, with the calls that raised
- a refused spell-list write names its guard, once, from the writer or the verb
- an optional library that did not load is named when logging is first turned on
- a cast that starts while the bar may not show says why, once per reason
- a loading screen is one line, from one handler

### test_library_lines.lua (9)

- an unknown /kcd verb is one [Cmd] line from the library
- a feature verb while disabled is the library's disabled-gate line, once
- a /kcd set the library cannot parse names the path and the guard
- a profile switch in combat is the library's in-combat line
- with logging off a Slash refusal writes nothing
- the stand-down and stand-up edges are one [Lifecycle] line each, naming the hold
- a hold call that fires no edge writes no Lifecycle line
- the launcher's registration lands the first time logging is turned on
- a missing LibDBIcon is the launcher's own line at enable, and nothing else names it

### test_version.lua (3)

- `version` is a registered COMMANDS verb (slash-commands-§3)
- `/kcd version` prints v<version> on exactly one line
- `version` falls back to the NS.VERSION stamp when TOC metadata is absent

### test_source_style.lua (3)

- a WoW global on the standing _G. list is never read bare
- no module reads profile.enabled directly
- no authored file falls back to the global print

### test_glyphs.lua (1)

- glyphs: display strings use only characters every shipped skin face draws

### test_prose.lua (16)

- prose: no authored file carries a British spelling from localization-§5's published list
- prose: the gate carries localization-§5's two lists whole, and nothing of its own
- prose self-test: the carve-out suppresses the named generated folder, and only it
- prose self-test: a path the carve-out does not name is not covered by one that looks like it
- prose self-test: a carve-out that is not a set of path strings is a failure, not a silence
- prose self-test: a TOC's file lines are read as paths, and its directives and comments are not
- prose self-test: a .pkgmeta's ignore block is read, and the keys around it are not
- prose self-test: an ignore entry covers a path exactly, by folder, and by wildcard
- prose self-test: the carve-out admits a generated dump and refuses a file the TOC loads
- prose self-test: a waiver-file exclusion meets the same two refusals as the carve-out
- prose self-test: each list is refused on the matching rule its own scan uses
- prose self-test: the scan and the refusals read the added exclusions through one reader
- prose self-test: a narrowing is refused by what it suppresses, not by how it is written
- prose self-test: the disclosure names what each entry suppressed, and says when it is bounded
- prose self-test: the seed-research, test-sim and settings-rework bundles are skipped, docs/testing.md is not
- prose self-test: a malformed waived is a failure, not a silence

### test_slash_style.lua (10)

- /kcd help emits no line ending in ':' (slash-commands-§4)
- padded /kcd help emits no line ending in ':'
- /kcd debug sub-header emits no line ending in ':'
- /kcd spells sub-header emits no line ending in ':'
- every COMMANDS verb description is free of a trailing ':'
- an unknown verb's error line does not end in ':'
- /kcd debug spells emits no line ending in ':'
- /kcd debug castbar emits no line ending in ':'
- /kcd debug interrupt emits no line ending in ':'
- no addon source passes a ':'-terminated literal to a printer

### test_slash.lua (53)

- the dispatcher instance is built from LibKa0s-Slash-1.0
- NS.COMMANDS stays the host's, as ordered positional triples
- every COMMANDS handler takes (rest), not (self, rest)
- an unknown verb names it and then prints the help index
- only the verb is lowercased — a schema path keeps its case
- the `options` alias still reaches `config`
- the help header now carries the em dash the standard mandates
- a help row is the one shared formatter, two-space indented
- the landing page renders the SAME rows, un-indented
- the panel no longer carries a second command-row formatter
- `/kcd debug` prints one shared-format row per debug sub-verb, in table order
- `/kcd spells` prints one shared-format row per spells sub-verb, then the default class/spec line
- core/KickCD.lua carries no second sub-help formatter, verb split or lookup
- an unknown debug word refuses, then reprints the list
- an unknown debug word leaves the debug console as it was (KC-R-03)
- `/kcd debug castbar` still dumps the target bar
- `/kcd debug castbar focus` dumps the focus bar (KC-R-04)
- `/kcd debug interrupt focus` dumps the focus unit (KC-R-04)
- `/kcd debug interrupt` and `castbar` refuse an unknown unit and run nothing
- a debug sub-verb is matched case-insensitively
- list groups by the row's panel, in the addon's declared page order
- get echoes the shared key = value pair
- set clamps out of range and echoes what was actually STORED
- set routes through the host's single write seam
- a color round-trips through the library with no host translation
- a color given in 0-255 rescales jointly
- an unknown path says so rather than writing anything
- reset takes a PATH and resets exactly that one row
- the old page-shaped reset names its replacement instead of going quiet
- `reset spells` names the verb its database rebuild moved to
- the spell-database rebuild survives, under its new verb
- resetall keeps its four-part host semantics rather than becoming CliResetAll
- with LibKa0s absent /kcd still answers and host verbs still work
- bare /kcd opens the settings landing page through `config`
- whitespace-only /kcd is bare and reaches `config` too
- with LibKa0s absent bare /kcd still reaches `config`
- /kcd lock with no `locked` row still writes it, through the seam's writeThrough
- /kcd lock before the settings layer is up writes nothing and says why
- with LibKa0s absent /kcd lock and /kcd toggle still write, through the stub's writeThrough
- the degraded stub carries no copy of the row formatter or the parser
- every string the Slash CLI renders resolves to prose, not to its own key
- no chrome line /kcd prints is a raw SCREAMING_SNAKE key
- the vendored Slash major falls THROUGH a key-returning locale table
- set stores a multi-word label text whole
- `/kcd get` on a bool stored FALSE prints false, not the literal `nil`
- `/kcd spells add Wind Shear` adds 57994 for a Shaman
- `/kcd spells add Wind Shear SHAMAN ENHANCEMENT` takes the trailing pair
- the CLI refuses a spell the Cooldown Manager does not track for the live spec
- the CLI gate is dropped for a pair other than the player's live one, as on the page
- `spells add <id> WARLORD 99999` writes nothing
- `spells add <id> SHAMAN 99999` names the spec it could not resolve
- bare `/kcd spells` names the default spec by SpecDisplay
- a spells sub-verb is matched case-insensitively and its remainder keeps its case

### test_slash_degraded.lua (22)

- a disabled feature verb says so on ONE line, and does NOT act
- every feature verb refuses, and NONE of them reaches the write seam
- the live verbs still answer while disabled, and none of them refuses
- `/kcd set` still writes while disabled — repair, not just read
- `/kcd enable` above all — the switch is never one-way
- nothing refuses while the addon is ENABLED
- the refusal line is the LIBRARY's, and this addon does not re-spell it
- the stub's DisabledLine format is the library constant, byte for byte
- the stub's PerfHeldLine reads the library constant's bytes through the locale
- the stub carries no copy of the library's reserved verbs
- the host's feature verbs are exactly the verbs the live gate refuses
- degraded gate while disabled refuses feature verbs and nothing else
- degraded gate while disabled refuses `sim`, the simulator's feature verb
- degraded help rows print `cmd  desc` plainly, with no em dash
- degraded `/kcd debug` and `/kcd spells` print their sub-lists without raising
- the degraded sub-command vocabulary splits, finds and renders like the library
- degraded `/kcd list` prints the library-absent line
- degraded CliProfile and ProfileSwitch print the library-absent line and switch nothing
- degraded `/kcd set visibility always` writes nothing and prints the library-absent line
- degraded `/kcd set` refuses a non-bool value even on a writeThrough path
- degraded `/kcd lock` writes locked, and confirms
- degraded `/kcd lock` while disabled prints the DisabledLine and does not act

### test_slash_profile.lua (15)

- COMMANDS carries `profile` beside the settings verbs, in a pinned order
- the `profile` description is the locale's, and names the <name> form
- `/kcd help` lists `profile` once, one row per COMMANDS entry
- bare `/kcd profile` lists the stored profiles, the current one marked
- `/kcd profile Alt` switches, and the host's profile handler runs
- a quoted name with spaces switches, case kept
- an unknown name is refused, lists the profiles, and creates nothing
- a name that differs only in case is refused with a did-you-mean
- the current profile answers `Already on`, and switches nothing
- in combat the switch is refused, and the profile does not move
- a profile switch repaints the open options panel, from the verb and from AceDB
- `profile` is on the addon's own live verbs, not the library's reserved list
- while disabled `/kcd profile <name>` still switches, with no refusal line
- with LibKa0s absent `/kcd profile` prints the library-absent line and switches nothing
- with LibKa0s absent and the addon disabled, `/kcd profile` is not refused

### test_disabled.lua (27)

- baseline: an ENABLED addon registers something worth standing down
- DISABLED: the registration set is EMPTY, by count and by name
- DISABLED: nothing is left armed to wake up
- DISABLED: the skin notice's combat retry is canceled with the addon
- DISABLED: a debounced set-log line is settled, its timer canceled, with the addon
- DISABLED: the cast bar's hold timer is canceled with the addon
- DISABLED: every frame that was on screen is off it
- DISABLED: firing every event it USED to watch changes nothing
- DISABLED: a settings change does not bring it back
- DISABLED: every reserved verb still answers, and the bare /kcd opens the panel
- DISABLED: a feature verb refuses on ONE line and reaches no write seam
- PERF HOLD: a feature verb answers the perf line on ONE line, never the disabled line
- DISABLED: both diagnostics forms write the report and stand nothing up
- DISABLED: the launcher's LEFT click opens the settings panel and writes nothing
- DISABLED: the RIGHT click's menu keeps Enabled live and grays Locked
- DISABLED: a running Forever probe stops with the addon: no registration, no timer, no write
- DISABLED: `debug probe start` refuses on the disabled line and writes nothing
- RE-ENABLED: the registration set comes back, exactly
- the Cooldown Manager cache's invalidator is in the set, and stands down with it
- DISABLED at a combat /reload: the parked options build registers no Spells-page events
- RE-ENABLED: it rebuilds from CURRENT state, not from a snapshot
- two disable/enable cycles create no frames
- LATCH: releasing the perf hold does NOT resurrect a disabled addon
- LATCH: the holds are order-independent
- LATCH: a profile switch that flips `enabled` is honored
- DEGRADED: `/kcd disable` writes enabled = false, stands down, confirms, raises nothing
- DEGRADED: `/kcd enable` brings it back up

### test_opensettings.lua (8)

- OpenSettings refuses in combat
- OpenSettings also reads combat off InCombatLockdown
- the combat refusal is KickCD's and never reaches the library
- OpenSettings opens through the library forwarder, not a private copy
- OpenSettings prints the plain notice when the settings layer never loaded
- with LibKa0s absent the open says so instead of touching the category API
- OpenUnitSettings opens the Units page on that unit and entry
- OpenUnitSettings refuses in combat like OpenSettings, and moves nothing

### test_perfsetup.lua (25)

- NS.Perf is the library instance, with the hot-path gate as a plain field
- the capture ring is declared in the TOC as a second SavedVariables global
- every bracket call site reads the gate through a load-time upvalue
- the perf descriptor names the FOLDER and leaves the close control to the library
- every declared bucket is reached by a real bracket
- the declared bucket list and the bracketed call sites agree exactly
- nesting is declared for every bucket that runs inside another
- the nesting the descriptor declares is the nesting a run OBSERVES
- stateEmit's observed parent is spellPoll
- every spellState note names its real parent
- the descriptor declares rebuildEmit as a root
- instrumentation is inert when capture is off
- `perf` is a host verb in NS.COMMANDS, not registered by the library
- a bare /kcd perf answers through the addon's tagged printer
- the perf panel resolves real English, never a raw STRINGS key
- no LibKa0s descriptor is handed the key-returning locale table
- the panel title is the plain name (no Ka0s) plus the library's resolved suffix
- the VENDORED library ignores a fallback-synthesized locale entry
- the record stamps a real addon version, never "?"
- the perf version agrees with the one /kcd version prints
- the version fallback is reachable, not dead
- every PollSpell exit is measured, including the rejections
- every castTick exit is measured, including the teardown frame
- no bracketed function leaks an exit — every return closes the bracket
- the record stamps a real client interface version, never 0

### test_perfsetup_latch.lua (7)

- the show decisions consult the LATCH as step 0, at the source
- suspend disarms the per-unit cast filters AceEvent cannot reach
- enabling a unit while suspended does not re-register its frames mid-capture
- resume restores from CURRENT state, not from a snapshot
- the suspended flag is session-only and never persisted
- with LibKa0s absent the probe stub answers every member the addon calls
- with LibKa0s absent the bracketed paths still run

### test_launcher.lua (40)

- the launcher is ONE LibDataBroker object of type `launcher`, wearing the addon's own logo
- the broker label is the BRAND NAME in plain text, `Ka0s KickCD`
- `label` and the TOC's ## Title are NOT wired to each other
- the TOC's ## IconTexture and the launcher's icon are the SAME file
- the 128 logo is on disk, uncompressed 32-bit TGA at 128x128
- it registers under the addon's FOLDER name, with the table the settings row writes
- Register is idempotent: a second call builds no second button
- LEFT click opens the settings panel and touches nothing else
- RIGHT click opens the options menu: the label, then Enabled and Locked, nothing else
- the menu reads the state when it opens, every time
- Enabled routes to the handler `/kcd enable` and `/kcd disable` run
- Enabled writes through the single write seam, one write on the `enabled` row
- Locked routes to NS.ToggleLock, the handler `/kcd toggle` runs
- Locked goes through the SAME write seam the Lock frame checkbox does
- with no client menu API the right click falls back to the settings panel
- the descriptor passes the pairs KickCD has, and no retired or absent field
- the tooltip, enabled and locked: title with the TOC version, Enabled, Locked, the fixed hints
- the tooltip reads the lock on EVERY show
- the version is the TOC's ## Version, not a second constant
- the tooltip still shows while DISABLED: Enabled: No, the same hints
- the row's get INVERTS LibDBIcon's `hide`, so the label can say shown
- the row's set inverts AND moves the button, in the one write seam
- `/kcd get global.minimap.shown` answers true while minimap.hide is false
- `/kcd set global.minimap.shown false` stores hide = true
- a legacy store keeps its setting across the CLI rename, with no migration
- `Reset all settings` does NOT un-hide a button the player hid
- the General page's DEFAULTS button does NOT un-hide a button the player hid
- nor does it RE-HIDE a button the player is happy with
- the exemption is ONE row — the page's Defaults still resets everything else
- `/kcd resetall` does not un-hide it either — the SECOND reset, by its own route
- a profile switch does not move the player's button
- `/kcd enable` and `/kcd disable` write the Enable row's own stored path
- the verbs hold NO state of their own — the checkbox and the CLI cannot disagree
- the disable confirmation reports FALSE, not `nil`
- the dispatcher answers while the addon is DISABLED, so the pair is never one-way
- both verbs are registered on the COMMANDS table, so `/kcd help` lists them
- a host with NEITHER broker library loads, and says so instead of raising
- a host with the broker but no LibDBIcon still gets the plugin, and reports false
- with LibKa0s absent the seam still answers, and the store still records the choice
- the degraded stub carries every member the addon calls on the launcher

### test_launcher_skin_entry.lua (1)

- launcher descriptor passes openSkinPicker, which runs the skin verb

### test_list_mode.lua (5)

- --list emits a generated '# Test Cases' inventory header + regen note
- --list stdout is inventory-only, no run output
- --list emits CRLF line endings (matches the repo eol=crlf policy)
- --list per-suite header counts match their bullet counts
- --list Totals row plus the Skipped row equals the grand total of bullets

### test_surface_parity.lua (11)

- sanity: the degraded arm really has no LibKa0s
- the whole namespace survives a LibKa0s-less load
- the Core printer seam degrades with its whole surface intact
- the DebugLog stub carries the whole live surface
- the Slash stub carries the whole live surface
- the Options stub carries every member the host calls
- the Schema stub carries the whole live surface, instance and library
- the Compat stub carries every LibKa0s-Compat-1.0 member the host wires
- the Glow stub carries the whole LibKa0s-Glow-1.0 surface
- the degraded Skin facade answers every name the live facade carries
- each host-copy skin token is the live library's Ka0s Default value

### test_doc_structure.lua (4)

- docs/ARCHITECTURE.md carries the section names documentation-§3 mandates
- every anchor pointing into docs/ARCHITECTURE.md resolves to a heading
- every deviation id the register cites is assigned by a bundle in docs/audits/
- every file-scope NS:GetModule sits below its parent under a LOAD-BEARING comment

### test_lintconfig.lua (5)

- lintconfig: .luacheckrc sets no top-level ignore
- lintconfig: .luacheckrc switches no warning class off wholesale
- lintconfig: every files[...] ignore is narrowed to a file or a name
- lintconfig: no source file carries a bare inline luacheck ignore
- lintconfig: no deprecated spell/spec global is whitelisted for shipped code

### test_vendor_sync.lua (3)

- libs/LibKa0s is the LibKa0s release CLAUDE.md says this addon bundles
- tests/_kit is the test kit that shipped with that release
- the automated-test runner is recorded executable (100755)

### test_eol.lua (2)

- eol: every tracked file carries the terminator .gitattributes declares for it
- eol: .gitattributes is line-endings-§5's canonical body for this repo kind

### test_layout_cap.lua (13)

- layoutcap: every authored file over the 1500-line cap is named in the census
- layoutcap: no census row outlives the breach it records
- layoutcap: every over-cap census row carries one of layout-§1's three terminal states
- layoutcap: the census and the exempt set agree about which paths were exempted
- layoutcap: an empty census is written as a result rather than left standing empty
- layoutcap self-test: the parser reads the census nested under the register, and stops there
- layoutcap self-test: a census outside its register, or at the wrong level, is not read
- layoutcap self-test: an over-cap file missing from the census is reported, and an exempt one is not
- layoutcap self-test: a census row that outlives its breach is reported
- layoutcap self-test: an over-cap row that names no terminal state is reported
- layoutcap self-test: the census and the exempt set are held to naming the same paths
- layoutcap self-test: a census that states nothing is told apart from one that states none
- layoutcap self-test: the exempt set takes folders as well as paths

### test_diagnostics_contract.lua (9)

- diagnostics contract: both forms run the report
- diagnostics contract: the debug word is matched in any case
- diagnostics contract: both markers carry the brand and the end counts the report
- diagnostics contract: the report appends after what the console already holds
- diagnostics contract: the report lands with logging off and turns it on for the session
- diagnostics contract: an addon that opts out lands the report and leaves logging off (skipped: this addon keeps the default (Kit.diagnostics.enablesLogging is not false), so its report turns logging on; the case above holds it)
- diagnostics contract: with logging already on, the report writes no second enable line
- diagnostics contract: both forms run while the addon is disabled
- diagnostics contract: no other name runs the report

### test_lizard_sighted.lua (9)

- lizard sighted: every hazard lizard loses a function over is neutralized
- lizard sighted: fields, strings, comments and look-alike names come through unchanged
- lizard sighted: a method definition is rewritten to its dot form with self
- lizard sighted: no line is added or removed, CRLF included
- lizard sighted: a multi-line loop header keeps its line count
- lizard sighted: countFunctions counts the keyword, not strings, comments or longer names
- lizard sighted: listedCounts reads the per-file table, once per file
- lizard sighted: parity names every file whose counts differ, and only those
- lizard sighted: lizard lists every function of a hazard fixture once it is sanitized

### test_skin_values.lua (3)

- skin values: every host row carries its file, substring, why and a cause id or kit row category
- skin values: no typed value outside the kit's categories and the host's rows
- skin values: the check is falsifiable, a planted value of each shape is reported

### test_skin_switch.lua (23)

- skin switch: the check is falsifiable, a surface that redraws a literal is reported
- skin switch: the check is falsifiable, a bar whose texture never moves is reported
- skin switch: an icon's border changes
- skin switch: an icon's countdown changes
- skin switch: an icon's charges badge changes
- skin switch: an icon's charges badge changes with the Scope ignored
- skin switch: an icon's charges badge's shadow changes
- skin switch: the primary icon's ready glow changes
- skin switch: a secondary icon's ready glow changes
- skin switch: the cast time changes
- skin switch: the spell name on a live cast changes
- skin switch: the unit label changes
- skin switch: a Spells row's known glyph changes
- skin switch: a Spells row's Remove mark changes
- skin switch: a Spells row's own tooltip hint changes
- skin switch: the add box's not-tracked tag changes
- skin switch: the Spells page's no-AceGUI line changes
- skin switch: the interruptible background changes
- skin switch: the interruptible border changes
- skin switch: the interruptible fill's texture changes
- skin switch: the uninterruptible background changes
- skin switch: the uninterruptible border changes
- skin switch: the uninterruptible fill's texture changes

### test_client_globals.lua (3)

- client globals: no call of a global a client lacks
- client globals: every allowlist row has a reason and a finding to excuse
- client globals: the check is falsifiable, a planted bare call is flagged for both clients

### test_toc_paths.lua (2)

- toc paths: every core/modules/settings path a TOC comment names exists
- toc paths: the check is falsifiable, a planted stale path fails and a live one passes

### test_foreverdb_loads.lua (3)

- foreverdb loads: no addon code loads ForeverDB, ForeverDB_Full or ForeverDB_Locales itself
- foreverdb loads: every allowlist row has a path, a reason and a load to excuse
- foreverdb loads: the check is falsifiable, a planted load is flagged and a comment is not

## Totals

| Suite | Cases |
|-------|------:|
| test_util.lua | 15 |
| test_coresetup.lua | 35 |
| test_mediasetup.lua | 11 |
| test_envsetup.lua | 6 |
| test_util_anchor.lua | 37 |
| test_constants.lua | 28 |
| test_spells_forever.lua | 9 |
| test_spell_ranks.lua | 28 |
| test_seed_clients.lua | 10 |
| test_admission_clients.lua | 11 |
| test_spells_page_clients.lua | 13 |
| test_state.lua | 25 |
| test_events.lua | 6 |
| test_event_routes.lua | 14 |
| test_locale.lua | 17 |
| test_units.lua | 26 |
| test_schema.lua | 47 |
| test_schema_store.lua | 10 |
| test_database.lua | 32 |
| test_color_shape.lua | 28 |
| test_bus.lua | 13 |
| test_compat.lua | 8 |
| test_compat_client.lua | 10 |
| test_forever_world.lua | 11 |
| test_compat_api.lua | 57 |
| test_compat_debug.lua | 13 |
| test_compat_units.lua | 27 |
| test_spec_reads.lua | 8 |
| test_interrupt_flag.lua | 5 |
| test_sim_seam.lua | 9 |
| test_sim_world.lua | 21 |
| test_sim_session.lua | 25 |
| test_sim_interference.lua | 13 |
| test_sim_drivers.lua | 39 |
| test_sim_e2e.lua | 24 |
| test_sim_clients.lua | 22 |
| test_probe.lua | 23 |
| test_client_shape.lua | 10 |
| test_sim_marker.lua | 24 |
| test_sim_checkbox.lua | 14 |
| test_sim_start_panel.lua | 10 |
| test_sim_panel_header.lua | 2 |
| test_sim_real_name.lua | 5 |
| test_sample_names.lua | 3 |
| test_debuglog.lua | 13 |
| test_debuglogsetup.lua | 24 |
| test_diagnostics.lua | 24 |
| test_reports.lua | 9 |
| test_icongrid_layout.lua | 8 |
| test_icongrid_layout_pass.lua | 10 |
| test_icongrid_apply.lua | 15 |
| test_icongrid_visibility.lua | 27 |
| test_icongrid_render.lua | 46 |
| test_settings_coverage.lua | 42 |
| test_settings_review.lua | 21 |
| test_layers.lua | 14 |
| test_icongrid_curves.lua | 13 |
| test_icongrid_curve_link.lua | 6 |
| test_icongrid_gcd_classify.lua | 5 |
| test_icongrid_buildlist.lua | 26 |
| test_icongrid_glowgate.lua | 10 |
| test_icongrid_glow_knobs.lua | 13 |
| test_switched_sections.lua | 4 |
| test_icongrid_handle.lua | 36 |
| test_lifecycle.lua | 7 |
| test_unitlabel.lua | 4 |
| test_unitlabel_apply.lua | 28 |
| test_castbar.lua | 8 |
| test_castbar_helpers.lua | 33 |
| test_castbar_frame.lua | 63 |
| test_fade.lua | 18 |
| test_castbar_skin.lua | 49 |
| test_castbar_debug.lua | 19 |
| test_debug_secrets.lua | 9 |
| test_cooldowns.lua | 22 |
| test_cooldowns_gates.lua | 23 |
| test_cooldowns_refresh.lua | 13 |
| test_items.lua | 25 |
| test_settings_log.lua | 21 |
| test_settings_spells.lua | 4 |
| test_settings_spells_editor.lua | 43 |
| test_settings_spells_grid.lua | 8 |
| test_spells_page_perf.lua | 28 |
| test_spell_registry.lua | 30 |
| test_refuse_in_combat.lua | 6 |
| test_settings_widgets.lua | 20 |
| test_options_panel.lua | 35 |
| test_options_panel_degraded.lua | 11 |
| test_skinsetup.lua | 14 |
| test_skin_settings.lua | 15 |
| test_skin_hud.lua | 18 |
| test_skin_fonts.lua | 26 |
| test_skin_flip.lua | 33 |
| test_class_color_follow.lua | 10 |
| test_skin_picker.lua | 32 |
| test_skin_notice.lua | 7 |
| test_grid.lua | 12 |
| test_savebox.lua | 6 |
| test_settings_layout_guard.lua | 1 |
| test_settings_refreshers.lua | 5 |
| test_flow_traces.lua | 14 |
| test_library_lines.lua | 9 |
| test_version.lua | 3 |
| test_source_style.lua | 3 |
| test_glyphs.lua | 1 |
| test_prose.lua | 16 |
| test_slash_style.lua | 10 |
| test_slash.lua | 53 |
| test_slash_degraded.lua | 22 |
| test_slash_profile.lua | 15 |
| test_disabled.lua | 27 |
| test_opensettings.lua | 8 |
| test_perfsetup.lua | 25 |
| test_perfsetup_latch.lua | 7 |
| test_launcher.lua | 40 |
| test_launcher_skin_entry.lua | 1 |
| test_list_mode.lua | 5 |
| test_surface_parity.lua | 11 |
| test_doc_structure.lua | 4 |
| test_lintconfig.lua | 5 |
| test_vendor_sync.lua | 3 |
| test_eol.lua | 2 |
| test_layout_cap.lua | 13 |
| test_diagnostics_contract.lua | 8 |
| test_lizard_sighted.lua | 9 |
| test_skin_values.lua | 3 |
| test_skin_switch.lua | 23 |
| test_client_globals.lua | 3 |
| test_toc_paths.lua | 2 |
| test_foreverdb_loads.lua | 3 |
| Skipped | 1 |
| **Total** | **2224** |
