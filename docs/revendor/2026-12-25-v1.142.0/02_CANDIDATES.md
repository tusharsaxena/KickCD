# Candidates: LibKa0s v1.141.0 -> v1.142.0

Sources: `git -C ../LibKa0s log --oneline v1.141.0..v1.142.0`, the v1.142.0 CHANGELOG block, and the tag's
`docs/api/Callout/version-9.1.1.8-docs.md`, `docs/api/WaypointArrow/version-6.4.1-docs.md`,
`docs/api/Toast/version-6-docs.md`, `docs/api/Feed/version-6.10.9.3.4.4-docs.md`.

- **Class A (delivered):** nothing this addon draws. The moved files load through `LibKa0s.xml`, but KickCD
  creates no call-out, waypoint arrow, toast or feed, and every new setting defaults to the old literal.
- **Class B (host change):** none. No consumed major moved.
- **Class C (new surface):** the library's first settings coverage pass (LibKa0s#164):
  - Callout 9: `alpha`, `tagScale`, `fade` settings and their CalloutSettings 8 rows.
  - WaypointArrow 6: `alpha` and its WaypointArrowSettings 4 row.
  - Toast 6: `d.alpha`, `d.channel` (sound channel), `SetAlpha`.
  - Feed 6 / FeedModel 10 / FeedInput 4: `layout.alpha`.

  None applies today: this addon uses none of the four modules (01_DELTA.md 3e). Per the run's instruction no
  surface is adopted in this re-vendor; should KickCD ever take up one of these modules, its opacity / sound /
  tag-size settings are **deferred to the addon's next settings coverage pass**
  (`/dev-copilot:wow-settings-coverage`). No GitHub issue filed.
