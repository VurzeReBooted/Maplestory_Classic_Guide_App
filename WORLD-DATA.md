# R21 offline reference and artwork

Data from [OSMS Data Explorer](https://osmsdataexplorer.com), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted compact records from the [Dec 9 v3.0 manifest](https://github.com/ohmi69/osms_datamine_dashboard/tree/b33d3dcee1329d7a7bd091209a06219784a629d4/data/api/v1). We omit dialogue, descriptions, animation and unused fields, preserve numeric identifiers, group relationships and embed still PNGs in the offline guide. All game artwork © Nexon. The data license does not cover game artwork. The project owner reports permission for this free community guide. No rights to unrelated reuse are granted here.

The manifest supplies the image paths. Item, NPC, minimap and skill PNGs come from data/current/images at the same commit. Monster thumbnails use the exact content filenames from the [pre-migration image directory](https://github.com/ohmi69/osms_datamine_dashboard/tree/59521bc9f985fcaeef7592dd2b3cb30b46952dfb/data/images/monsters). Only static thumbnails are included. No game installation or runtime requests are needed.

R21 stores the adapted reference records and artwork in the read-only atlas.db. R20 is the archival import baseline.

## Community reports

The [monster source list](data/enemy-drop-links.tsv) identifies 92 NiaMeowDB community pages. We compared each page’s summary of leading reported items against the snapshot using monster ID, level, HP and EXP. For example, [Green Mushroom #13](https://meowdb.com/msclassic/monsters/13) is level 14 with 233 HP and 26 EXP. These reports are not proof of rates, current availability or an exhaustive table.

The adapted [pair index](data/community.tsv) has 641 distinct monster and reported item combinations. 565 rows match a single catalog name across 293 item cards. 68 rows list multiple candidate IDs and 8 job-test reports have no exact catalog name. Both unresolved groups remain visible by enemy only. Rows may overlap existing rare reports and historical observations. Do not add source counts together or infer probabilities. See the [snapshot audit](docs/snapshot-audit.md) for reproducible checks.

## R29 supplementary data

The same [OSMS Data Explorer snapshot](https://github.com/ohmi69/osms_datamine_dashboard/tree/b33d3dcee1329d7a7bd091209a06219784a629d4/data/api/v1) under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) supplies the adapted beauty, Cash Shop and local position tables in data/extra.db. The conversion in tests/extra.sql omits descriptions and artwork, groups catalog categories and formats quantity and price labels. The audit rebuilds and compares both tables.

## R30 illustrated atlas

The world overview in data/world.jpg was created with OpenAI image generation for this guide. The placement of towns is illustrative. The local maps use the existing snapshot minimaps. R30 extends the supplementary tables from the same attributed OSMS source with map regions, street names, town flags and individual monster positions. Pin placement uses an approximate 16 map units per minimap pixel, expanding bounds to include outlying coordinates. No source artwork is used to infer walkable paths.

## R31 character lab

[OSMS Data Explorer](https://github.com/ohmi69/osms_datamine_dashboard/tree/b33d3dcee1329d7a7bd091209a06219784a629d4/data/api/v1) supplies the December 9 client snapshot under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The transformations in tests/simulator.sql retain slot restrictions, scroll effects, elemental responses and monster stats. Pet equipment scrolls are recorded but the snapshot has no corresponding player equipment slot.

The combat model adapts the [release formula research and contributor credits](https://github.com/ohmi69/osms_datamine_dashboard/blob/b33d3dcee1329d7a7bd091209a06219784a629d4/tabs/formulas.js) and [average multipliers](https://github.com/ohmi69/osms_datamine_dashboard/blob/b33d3dcee1329d7a7bd091209a06219784a629d4/tabs/formulas-stat-equivalency.js). See also [MapleStory Quest accuracy](https://maplestory.quest/formulas/accuracy) and [damage](https://maplestory.quest/formulas/damage). These are community estimates for one non-critical normal attack or spell. No skill-specific overrides, multiple hits, buffs, criticals, attack timing, damage-over-time, server rounding or skill-specific target rules are modeled. Mastery ranges from 0 to 10. Auto uses spells for Magician and physical attacks otherwise. A missing evasion or defense field leaves its calculation unknown. Unlisted elemental responses are treated as neutral. Displayed expected damage uses the midpoint of the range times the hit probability.

Scores weight class-appropriate attack by 5, the standard family primary stat by 2, other basic stats and accuracy by 1, and HP, MP and defenses by 0.1. Ranking compares unscrolled items in the same slot. Use the replacement preview to check actual changes, especially for unconventional builds and multi-slot conflicts.
