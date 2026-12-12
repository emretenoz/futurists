---
version: 1
slug: "lib-main-dart"
primary_target: "lib/main.dart"
related_targets: ["lib/app","lib/features","lib/core"]
---

# Surface: FUT Fan app shell (all tabs)

Mode: operate. Audience: FUT fans checking next match time and live/recent scores, equally. Native Android, Material 3 structure (bottom NavigationBar, top app bars, system Back).
Constraints: no purple/blue gradients, no official logos, unofficial disclaimer visible, Turkish copy. User delegated the visual choice ("ne yaparsan yap"); decision page skipped on that basis.

## Direction contract

THESIS: Every number a fan opens the app for (kickoff time, series score, map score) is printed like a jersey numeral: extra-condensed black-weight figures, chalk white with a red under-print. Refuses the category default of grey cards, small red accent, neon glow.

OWN-WORLD: Black jersey fabric ground, charcoal panels, chalk white, one FUT red that owns whole regions: the headline match panel on Takvim and Skorlar is solid red. Archivo variable: wdth 62 / wght 800-900 for numerals and headings in caps, normal width for body. Hairline-ruled rows instead of stacked cards. Raise (japanese-high-density-web): map results packed as tight ruled rows with tabular figures. Raise (cassette j-card): times right-aligned tight to the margin like running times. Raise (terminal wayfinding): FUT side always the highlighted, followed line.

STORY: Open app, read the one number that matters (next kickoff or live score) from across the room, scroll for the rest of the schedule or past maps.

FIRST VIEWPORT: Takvim: large-title app bar; full-width red panel with tournament line, FUT vs opponent, monumental kickoff time, day and countdown; below, later matches as black ruled rows, opponent left, time numerals right. Bottom NavigationBar, red indicator.

FORM: grounded candidate 4 of 7 (jersey back / forma sırtı numerals). seed:71b01a2ab721cdd8

FINISH: unreviewed and undocumented is unfinished; this build ends with the finish review, the verdict, DESIGN.md, and every shipping raster carrying its provenance
