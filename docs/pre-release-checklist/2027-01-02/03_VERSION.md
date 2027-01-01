# KickCD: version, 2027-01-02

- Base: 2.2.0
- Released as: **2.3.0** (minor), in 1899a303. The owner confirmed it on 2027-01-02.
- Set by:
  - 656c7e87d9 RV-KC: re-vendor LibKa0s v1.148.0 and add Tool window scale
  - b890203623 Sim: a friendly caster, a kick you cannot use and an empowered cast

The whole proposal is in the ready record: `git show 1899a303^:docs/pre-release-checklist/2027-01-02/03_VERSION.md`.

## Release notes, as they stand in the README

- Added Tool window scale on the General page's Window tab. It makes the debug console and the copy, simulator, performance and skin picker windows bigger or smaller, from half to double size, and leaves your grids alone
- Updated the Retail starter spell lists: Fire and Frost Mages get Supernova, every Rogue spec gets Gouge and Enhancement Shamans get Thunderstorm. Repentance, Psychic Horror, Discipline's Silence and the Nightborne racial are gone. Lists you already have stay as they are until you run `/kcd spells reset`
- The simulator gained a `friend` scenario: a friendly healer's cast you can't kick, then a kick that is off cooldown but not usable. On Retail it ends with an Evoker's empowered cast
- The Auto cast frequency sliders for the ready glow can now be dragged back to their default
- Clearer settings text: more tooltips say what the default is, and each Ready glow row names the trigger it needs
