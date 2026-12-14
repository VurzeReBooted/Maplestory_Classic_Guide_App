# R19 offline reference and artwork

Data from [OSMS Data Explorer](https://osmsdataexplorer.com), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted compact records from the [Dec 9 v3.0 manifest](https://github.com/ohmi69/osms_datamine_dashboard/tree/b33d3dcee1329d7a7bd091209a06219784a629d4/data/api/v1). We omit dialogue, descriptions, animation and unused fields, preserve numeric identifiers, group relationships and embed still PNGs in the offline guide. All game artwork © Nexon. The data license does not cover game artwork. The project owner reports permission for this free community guide. No rights to unrelated reuse are granted here.

The manifest supplies the image paths. Item, NPC, minimap and skill PNGs come from data/current/images at the same commit. Monster thumbnails use the exact content filenames from the [pre-migration image directory](https://github.com/ohmi69/osms_datamine_dashboard/tree/59521bc9f985fcaeef7592dd2b3cb30b46952dfb/data/images/monsters). Only static thumbnails are included. No game installation or runtime requests are needed.

To refresh from a separate checkout of ohmi69/osms_datamine_dashboard at b33d3dcee1329d7a7bd091209a06219784a629d4, restore data/images/monsters from 59521bc9f985fcaeef7592dd2b3cb30b46952dfb in that checkout and run `python3 tools/import_world.py /path/to/osms_datamine_dashboard`. The importer checks the build and each source JSON hash against its manifest. It outputs gzip-compressed JSON in data/. The generated records include client-only, event and development content. No live availability, shop inventory or server odds are inferred.

## Community reports

The [monster source list](data/enemy-drop-links.tsv) identifies 92 NiaMeowDB community pages. We compared each page’s summary of leading reported items against the snapshot using monster ID, level, HP and EXP. For example, [Green Mushroom #13](https://meowdb.com/msclassic/monsters/13) is level 14 with 233 HP and 26 EXP. These reports are not proof of rates, current availability or an exhaustive table.

The adapted [pair index](data/community.tsv) has 641 distinct monster and reported item combinations. 565 rows match a single catalog name across 293 item cards. 68 rows list multiple candidate IDs and 8 job-test reports have no exact catalog name. Both unresolved groups remain visible by enemy only. Rows may overlap existing rare reports and historical observations. Do not add source counts together or infer probabilities. Run `python3 tests/check-community.py` to check the release.
