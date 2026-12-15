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

The combat model adapts the [release formula research and contributor credits](https://github.com/ohmi69/osms_datamine_dashboard/blob/b33d3dcee1329d7a7bd091209a06219784a629d4/tabs/formulas.js) and [average multipliers](https://github.com/ohmi69/osms_datamine_dashboard/blob/b33d3dcee1329d7a7bd091209a06219784a629d4/tabs/formulas-stat-equivalency.js). See also [MapleStory Quest accuracy](https://maplestory.quest/formulas/accuracy) and [damage](https://maplestory.quest/formulas/damage). These are community estimates. Auto chooses spells for Magicians. Manual mastery ranges from 0 to 10. Missing defense or evasion leaves the relevant estimate unknown. Unlisted elemental responses are neutral.

## R32 combat tuning

The techniques table derives from the same pinned skills.json. Poison Breath and Arrow Bomb use per-rank English descriptions for missing or zero potency. Double Shot and Lucky Seven model two projectiles hitting one target. Magic Claw and Savage Blow use the rank hit count. Lucky Seven uses a fixed 0.5 mastery multiplier and a 3.0 claw multiplier. Savage Blow uses dagger stab. For physical attacks set weapon mastery manually or enable Fighter Axe Mastery. Skill selection snapshots the learned rank with a minimum preview of 1. A class change suppresses incompatible presets.

Per-cast direct damage uses the non-critical range midpoint × lines × hit probability × (1 + critical chance × extra critical damage), with fractions for both percentages. Learned Precise Strikes, Critical Shot and Critical Throw and equipment contribute before manual adjustments. Enter only missing bonuses. Power Knockback always crits. DPS divides by the greater of the entered interval and cooldown in seconds. Rage modifies physical attack power and Meditation adds magic. Party buffs assume full uptime. Resource use excludes buff costs.

Fire Arrow, Poison Breath and axe bleed show expected damage per successful application, before weighting by hit and trigger chance. They use the level penalty, critical expectation and immunity, bypass defense and are displayed separately because stacking and refresh behavior are uncertain. The model omits triggered follow-up attacks, special target rules, extra damage on secondary targets, exact rounding, animation data and enforcement of weapon or SP requirements.

Scores weight class-appropriate attack by 5, the standard family primary stat by 2, other basic stats and accuracy by 1, and HP, MP and defenses by 0.1. Ranking compares unscrolled items in the same slot. Use the replacement preview to check actual changes, especially for unconventional builds and multi-slot conflicts.

## R33 build advisor

The threats table preserves is_boss, PADamage and MADamage from the same monsters.json. The 19 boss records include duplicate names with distinct IDs. The incoming damage estimates follow the pinned OSMS formulas.js Damage Taken section, which marks these formulas stale. For incoming I at 1.2 and 1.4 times the listed attack and corresponding defense D, truncate I × (1 − D / (D + 2I + 300)) − D / 25 − level / 10, clamped to 1 through 50 million. Use equipped defense and subtract the Rage penalty from physical defense. This models landed hits without avoidance, special monster modifiers, guards, resistances, healing or defensive skills. Base HP and MP exclude gear. A pool of exactly one maximum hit is lethal. A missing attack is excluded from the worst listed hit.

A rotation repeats one primary followed by N secondary casts. Its period is the maximum of primary recovery, N secondary recoveries, and two cast intervals plus N−1 secondary recoveries. Recovery is the larger of cast interval and cooldown. Direct damage uses expected values. Time is HP divided by sustained DPS. The full-cycle resource budget rounds cycles up, so a partial final cycle can cost less. User-supplied timing applies to both skills. Unlearned secondary skills preview rank one.

Each eligible gear candidate replaces its slot and removes conflicts and their scroll effects in temporary tables. Gains compare one replacement at a time with the current primary attack or remaining HP after the largest listed hit. Interactions between several simultaneous upgrades, skill-specific equipment legality, animation differences and alternate SP allocations require manual review. Learned skill recommendations use primary DPS. Both builds retain independent rotation and supply settings.

## R34 expanded planning

The same snapshot supplies 59 recovery items with positive HP or MP effects, excluding transformations, and 125 ranks for six defensive skills. Each item retains its ID, flat and percentage restores and listed cooldown. NPC sell values cannot stand in for buying costs. Enter a purchase quote per item. Efficiency caps recovery at the selected deficit, leaving at least one HP before use. The MP budget assumes repeated use at the same recovery per dose. It does not schedule consumables around cooldowns. Extra food effects are excluded.

Full-set search retains the best eligible primary-DPS or HP-margin candidate per slot, distinguishing bulky weapons. It evaluates up to 15 combinations of torso and hand choices alongside independent improvements. Current slots remain when compatible. It recomputes aggregate stats, lost scroll effects, defense and expected damage before ranking. This heuristic can miss synergies among lower-ranked candidates. It does not enforce every skill restriction, search SP allocations, consider market cost or optimize full rotation damage.

The extended rotation uses up to five distinct attacks. Empty, duplicate and incompatible steps are skipped. For N casts at interval I and recovery R = max(I, cooldown), each block takes (N−1)R + I before the next skill starts. The repeating period is at least N×R for every included block. Each skill appears in at most one block. The model excludes interruptions, triggered skills and damage over time.

Defensive previews use job-specific skill data. Iron Will and Magic Armor add flat defense, Iron Body scales physical defense, Invincible reduces physical damage, and Bless reduces both hit types. These stacking and rounding assumptions are estimates. Magic Guard diverts at most the available MP. For repeated identical hits without healing, survival is limited by both HP after diversion and the combined HP and MP pool. MP is the amount available after activation. Buff costs are shown separately. Offensive and defensive budgets are independent scenarios, so simultaneous casting can exhaust MP sooner.

My progression uses the active character's existing AP and SP plans, training picks, quest eligibility and upgrade suggestions. Encounter warnings use the current lab build. It never spends points or marks quests complete.

## R35 Journey planner

The pinned quest_chains.json supplies 75 named sequences with 267 members. The full quest list contains 433 quests. Display order comes from each chain. Actual prerequisite checks walk the atlas gates recursively and distinguish active from complete. The app permits manual corrections even if a listed gate is unmet. Quest contacts use NPC IDs from quests.json and named NPC links in the atlas. A contact can appear on several maps. Routes use directed exit links and exclude return-only links, unlisted requirements and travel-time estimates. Route advancement never marks a map visited.

The session ledger groups saved runs by the selected start map. Net hourly mesos equal 60 times total gross less total expenses, divided by total minutes. An unassigned run is counted separately. Item gross estimates use personal successful kills divided by logged kills, multiplied by the chosen kills per hour and entered unit price, assuming one copy per successful kill. Estimates are independent of the saved ledger and exclude fees and travel.

The snapshot supplies 380 recipes for 362 products and 1,101 grouped ingredient rows. Batches round up to cover the requested output. Cash cost includes fees and missing materials at entered prices. Full cost values all consumed materials including stock. Comparing full cost against the purchase price of the requested quantity assigns no value to surplus units. Missing prices remain unknown. Compare alternatives for the same target quantity and open material prices to inspect upstream recipes. Each calculation covers one recipe at a time. Shopping targets use the higher of existing and required quantities and never spend inventory.

Checkpoints are manually saved snapshots. Differences use the immediately preceding saved entry, including negative changes after corrections. Future quest records filter by current and goal levels. They can have additional job or prerequisite restrictions. EXP time is limited to the amount entered in the training planner. Group counts overlap, while the overall item count uses distinct catalog IDs.
