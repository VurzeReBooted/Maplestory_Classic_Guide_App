# Enemy index provenance

**Scope:** All **135 records** in the OSMS Data Explorer v1 public monster index for MapleStory Classic World v3.0.0. This is a complete inventory of that client-derived source snapshot, not a complete observation of the live servers. A separate fan index lists 111 mobs; that is a differently scoped reference, not grounds to remove current client IDs.

- Source: [OSMS Data Explorer](https://osmsdataexplorer.com), [versioned public manifest](https://github.com/ohmi69/osms_datamine_dashboard/blob/b33d3dcee1329d7a7bd091209a06219784a629d4/data/api/v1/meta.json), [dataset license](https://github.com/ohmi69/osms_datamine_dashboard/blob/b33d3dcee1329d7a7bd091209a06219784a629d4/data/api/v1/LICENSE). Source commit b33d3dcee1329d7a7bd091209a06219784a629d4, client build 02576acaad3c1500e01ac72bb0418b0f2f822b36, data timestamp Dec 9, 2026 19:02:58 UTC.
- **Data from OSMS Data Explorer (https://osmsdataexplorer.com), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).** Adapted by retaining identifiers, names, numerical facts, elemental categories, and map relationships; joining map labels by numeric key; and adding explicit roster-scope labels and selected patch-note evidence. No textures, sprites, names of assets, descriptions, animations, or proprietary binaries were included. MapleStory game content is © Nexon and is not covered by that license; this fan guide does not claim a license to Nexon content.
- Release evidence: [December v3.0 notes](https://www.nexon.com/maplestory/news/update/49578/updated-12-9-december-update-hearth-and-hollow-patch-notes) ([readable mirror](https://gcmaple.com/en/news/49578)); [Grand Launch notes](https://www.nexon.com/maplestory/news/general/46506/grand-launch-release-notes) ([mirror](https://gcmaple.com/en/news/46506)). The December notes independently confirm King Clang, Darkwood and The Road Home PQ, and the temporary Lost Rudolph and Delinquent Rudolph appearances (through January 5, 2027 at 23:59 UTC). A published patch schedule is not a live-client observation.
- Cross-check: [Classic Maple Wiki roster](https://classicmaplewiki.com/mobs/) is a smaller curated reference (111 mobs when checked). [MS-Classic client-patch changelog](https://ms-classic.com/changelog) identifies the same Dec. 8 client snapshot and explains that server-side timers, events and drop probabilities cannot be established from client files.

## Evidence labels

- `world_map_placement`: source lists a normal-world map relationship; this is client evidence, not a live spawn guarantee.
- `tutorial_placement`, `hazard_placement`, `special_map_placement`, `job_test_placement`, `kerning_pq_placement`, `road_home_pq_placement`: client map relationship in the labeled context. Hard-to-kill hazards and duplicate PQ/job versions are not ordinary leveling targets.
- `event_confirmed`: publisher announced the event appearance. Respect the explicit end date, and do not infer activation beyond the announced window.
- `event_not_confirmed_current`, `client_only_no_placement`, `boss_variant_no_placement`, `party_quest_variant_no_placement`, `training_dummy_no_placement`: client record with no placement in this versioned index, not proof it never spawns.
- `test_record`: explicit Test name and no placement. Included so counts are auditable, not presented as live.
- `kind` follows the client boss flag. A spawn association is not a spawn count, rate, or activation guarantee. ID 800018 has an empty source name and is represented as null rather than guessed. Duplicate display names keep separate IDs.

## Integrity

Verified input hashes, byte counts, and record counts against the pinned manifest: monsters.json 135 unique IDs, maps.json 396 unique IDs. The normalized index has 135 rows, 19 with the boss flag, and 108 with one or more client placements. Every one of its 825 mob-to-map associations resolves to an indexed map. Two event monsters with no client map placement have separate official event evidence. The resulting JSON SHA-256 is `5ea259ba5bb7667d34457971ca5342a82d4308f3df81ccaa403c93a7d76794cf`; TSV SHA-256 is `213ae4b8e491cb851a2c7b84c8fd56433aeb3e85a83a5605f9e4520cca19cf1c`. The publisher's source does not include server drop tables or rates.

### R04 phase correction

The pinned King Clang record #700010 lists #700009 in its `revives_into` relationship. #700010 is the map-placed first phase; #700009 is the second phase reached through the first even though it has no direct map placement. Both retain distinct IDs. Drop reports on #700009 are not copied to #700010.
