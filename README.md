# Maple Field Atlas · Classic World Catalog R20

An independent offline guide for Nexon's MapleStory Classic World v3.0. It includes all **15 live job entries** (Beginner, four first jobs, and ten second-job branches) and all **135 records in the pinned public v3.0.0 enemy reference snapshot**, including available map references, boss flags, and records with unconfirmed placements. This is source-snapshot coverage, not a claim that every record spawns live.

The Drop Chances view distinguishes official drop sources without published odds, 118 historical observations with raw occurrences and kill counts, and unknown chances. No current drop odds are inferred from older versions. See [ENEMY-DATA.md](ENEMY-DATA.md) for the record and map provenance, and the in-app source links for the drop examples.

## Finding your way around R20

The home shortcuts follow the active character. Jump to their job, next suggested quest or training log. The World guide uses the quest contact's portrait and the crafted item's icon when available. A category symbol fills in for missing artwork. Missing evidence stays labeled as unknown.

Choose a portrait to open a job guide, or filter the level 30 branches by first job. Press `/` to search offline by name or record ID. Use the arrow keys and Enter to open a result. Escape closes the menu or results. Select your character in the top bar to open the planner. At phone and tablet widths the menu button opens the reference sections.

The illustrated village banner is original AI-generated artwork for this guide. The class gallery and reference tables also work with scripting disabled. Search, branch filters and character tools require JavaScript.

## Character planner · R20

Select **Character planner** under Choose a job. Name the first character, choose a job and set your actual level. Use New character for another slot. All profiles stay local. The planner uses one inline JavaScript program bound to a build-time SHA-256 hash. It makes no game or network requests. The static reference pages still work without JavaScript.

- **Quest route** sorts unfinished quests by active status, advancement, region and level. Check Blocked or upcoming for a prerequisite order. Start and Complete are manual records. Items, citizenship, map access, job tests and event availability still need checking in game. Mark a repeatable quest unfinished again to rerun it.
- **AP & gear** compares 1,240 catalog entries. Supply effective stats excluding any item you plan to remove. The planner reserves secondary requirements, then assigns spare AP to your chosen stat. Five AP per future level is an editable planning assumption. It does not model scrolls, set effects or final damage.
- **Skill points** keeps learned ranks separate from goals. Suggest priorities replaces goals for the selected tier with an editable starting plan. Enter available SP for that tier. The plan applies prerequisites and caps, and separates purchases from deferred points. It does not respec or modify the character.
- **Leveling** estimates the time to a user-supplied EXP goal from a timed sample. Use a quest’s EXP button to replace the projected reward field. Include only rewards outside your sample. Kill counts assume constant EXP per kill. Save up to 12 recent runs per character.

**Back up before updating.** Open Backup and character management, select Show backup and copy the text for each profile. Paste into the new copy and choose Restore a copy. A changed file path, different browser, cleared storage or private window may start empty. Session only means persistence is unavailable. Avoid editing the same profiles in multiple windows simultaneously.

### Planner tests

Run `node tests/check-planner.cjs` against the packaged HTML. The optional `node tests/check-planner-dom.mjs` uses linkedom 0.18.15 with Node 22+ to exercise storage, profile switching, recovery and controls without a graphical display.

## Leveling and questing

Choose **All classes** and select a portrait. The leveling section on each job page combines two training options with level-gated quest stops. Expand a quest for the contact, known maps, requirements, rewards and a completion checkbox. The first jobs cover the starting route and level 30 qualification. Select a second job for its full 1–100 path. Beginner also includes an optional permanent Beginner challenge. Islanders should follow the starter circuit only.

**Quests by level** groups all 433 records by minimum level and region. Six quests have no listed level. Checkboxes sync to the active character across the level index and all job routes with the planner enabled. Open **World guide** for the full random and choice reward pools.

**Thief** and **Bandit** have separate STR, DEX and low-secondary dagger comparisons. Check both weapon and armor gates before spending AP. The displayed requirements come from the same item cards as the full catalog.

The level windows are editorial suggestions for the pinned v3.0 snapshot. No quest in this snapshot has a listed minimum above 65. Levels 70–100 emphasize repeatable training comparisons and missed objectives. Check availability in game. See [route evidence](JOB-BUILD-EVIDENCE.md).

Run `python3 tests/check-routes.py` on the release archive to verify the 15 routes, 152 windows, 304 placements, advancement sequences and journal coverage.

## World guide in R20

Open **World guide** under Field reference. Use the index to jump to a directory or use Find. Browse 433 quests, 75 chains, 319 NPCs, 396 map records, 99 skills and 380 recipes. Follow a quest to its NPC, then follow a location to its minimap and exits. Quest #80117 is missing from the source and is shown as an unlisted prerequisite. Client entries can be inactive. The displayed skill parameters are raw client fields.

3,288 offline images cover 2,451 items, 135 enemies, 255 NPCs, 354 minimaps and 93 skills. Where a record has no image reference it remains text-only. See [World data and art credits](WORLD-DATA.md). Game art © Nexon.

The native build uses Python 3 at build time to expand the pinned data into Vurze source. No external downloads are required for the content. Run `python3 tests/check-world.py` to verify the release archive.

## Hunting maps

Choose **Hunting maps** in the sidebar, then an initial or use Find. Select a monster under a map to see its exact bestiary row above the directory. Expand **Drops & odds** there. The index groups 822 distinct references by 241 map names for 108 enemies. Same-name maps can share a heading. The remaining 27 enemies have no map reference. This is a reverse lookup of the pinned snapshot.

After editing monster placements, run `python3 tools/fields.py` before rebuilding. Run `python3 tools/fields.py --check` and `python3 tests/check-map-index.py` to verify the generated source and release. The optional `python3 tests/check-fields.py` browser test requires Playwright with Chromium installed.

## Open and rebuild

Extract `Maple-Field-Atlas-R20.html.gz` and open `Maple-Field-Atlas-R20.html` in a modern browser. On Linux with a built executable and GTK 3 / WebKitGTK 4.1 installed, `bash launch.sh` opens the desktop app. On devices with older WebView builds the full content remains readable, but the tab selectors require CSS :has support.

To build the Vurze Linux app using your own compiler and checkout:

```bash
env VURZE_PATH="$HOME/vurze" bash build.sh
bash launch.sh
```

The compiler, language/runtime source, signing keys, and compiled executables are not included in this repository. Windows and Android are separately packaged ports of the same HTML: Vurze emits the content; the Android shell only displays it offline. The game is not installed, connected to, or modified.

## Project layout

- `source/main.vz` · Common render primitives and imports.
- `source/compendium.vz` · Navigation, styling, and the mage compendium.
- `source/world-catalog.vz` · Class tree, source categories, and evidence views.
- `source/dataset.vz` · Factual enemy index and historical sample records.
- `source/desktop.vz` · Linux desktop window and find bar.

See [Windows build instructions](source/windows/README.md) and [Android build instructions](source/android/README.md). Release binaries are not in this repository.

## R20: Look up drops from the bestiary

Open **Bestiary → Drops & odds** on a row. Local evidence is keyed by enemy ID. R20 contains no outbound links in the player guide; source attribution and verified references remain in the repository’s evidence files. Unknown current odds and missing local evidence are shown explicitly. See [DROP-EVIDENCE.md](DROP-EVIDENCE.md).

R20 includes all 118 aggregate observations in the checked October 11 Founder’s Access export for 19 monsters, and preserves 58 other documented item sources or rewards. Those observations are not current v3.0 odds. See FOUNDER-SAMPLES.md for the historical component’s attribution and noncommercial, share-alike terms. Choose **Drop chances → Community reports** for 641 reported pairs across 92 enemies. The bestiary shows all 641. Full item cards show the 565 pairs with unique catalog name matches. Sources can overlap. No complete current official rates are available. The [link audit and sources](ENEMY-DROP-LINKS.md) and [reference export](data/enemy-drop-links.tsv) are separate from the local evidence.

## Offline references

The player guide has no outbound links and does not load external resources. Existing source and attribution details remain in the repository’s evidence files. The suggested MSCW Guidebook was evaluated as a potential source; its catalog was not imported or mirrored. Unknown live odds remain unknown.

## Choose your job in the sidebar

Pick Beginner, Warrior, Magician, Bowman, or Thief. Each first-job item expands its second-job paths beneath it. Each path page distinguishes standard choices, community variations, and challenge builds. Mage paths retain the existing level 1–100 guide, with branch-specific builds, encounters and gear. The Bestiary and Drop Chances tabs remain shared across all jobs. See JOB-BUILD-EVIDENCE.md for maintainer provenance.

The Item guide holds 63 local item entries (16 weapons, 12 armor/accessories, 5 consumables/ammo, 9 scrolls, 21 materials/quest items). It reverses all 66 existing enemy evidence and sample rows, preserving exact enemy IDs and evidence categories. It is not the complete live item catalog. Equipment facts come from the existing Atlas gear notes and the documented class/weapon sources; consult DROP-EVIDENCE.md and JOB-BUILD-EVIDENCE.md for provenance.

## R20: full client item catalog
Open **Full item catalog** in the shared sidebar. Browse 2,451 IDs by category, then use Find to locate an item by name or ID. Open an entry to see available requirements, stats, use guidance, recipe links and quest acquisition or use. The smaller **Item guide** remains the quickest place to reverse-search the documented monster drop evidence. Neither view implies every live item is obtainable or that drop odds are known. See ITEM-CATALOG-EVIDENCE.md for exact scope and source.

The Git checkout contains a compressed browser-ready guide. Run `bash launch.sh` from the checkout to open it; the launcher expands the verified release file if the HTML has not been built locally. The separately packaged Windows ZIP and Android APK contain the HTML already. No compiler, SDK, signing key or desktop/mobile binary is in the Git branch.

### R20: monster evidence on full item cards

Full item cards now show their existing monster, party-quest or quest-turn-in evidence directly, in a separate block from recipes and other quest records. Exact-ID sources and unique snapshot name matches are labeled separately. Three item IDs gain exact community identity matches for 12 uncounted rows. No live rates were inferred. Another 86 historical observations appear on 47 cards via unique item-name matches. Ambiguous Red Potion and Blue Potion samples remain in the bestiary and the historical odds view, not exact item cards. Live drop odds are still unknown.

### R20: rare loot

Open **Drop Chances → Rare gear & other drops**. R20 retains 35 source reports across 17 monsters, mirrored to the relevant enemy and item cards. These are 35 additional item/source pairs, not a complete loot census. Global community reports and the official event drop are labeled separately. See RARE-DROP-EVIDENCE.md for provenance and the Maple weapon region distinction. The historical view retains all 118 samples; 22 entries from four ambiguous monster names no longer assert an exact enemy variant.

### Estimated chances (from R11)

Open **Drop Chances → Estimated chances** for the low-confidence numeric reference estimates. There are 15 references for 14 documented creature/item pairs, including Pan Lid from Green Mushroom. Source differences are shown independently, not averaged. A missing estimate is explicitly labeled, never substituted with 0%. Historical counts and official sources remain separate. Rank-10 client recipes are labeled inactive under the documented Global rank-9 cap. See DROP-ESTIMATES.md for the cutoff and source details.

### Illustrated class paths in R20

**All classes** opens five starting and first-job covers and ten second-job cards. Select a portrait to open that job. The banner links back to the gallery and to related jobs. Each class page shows its skills and their maximum levels. The 93 skill icons reuse the snapshot artwork.

The 15 original AI-generated adventurer illustrations are unofficial guide art. Each entry in `data/jobs.json` maps a job to a portrait in `data/portraits.json.gz`, a compressed JSON dictionary of base64 WebP images. The build embeds the 414 × 246 illustrations offline. Run `python3 tests/check-portraits.py` to verify the gallery, chapter mappings and skill icons.

### R20: Optional local artwork

To override the bundled artwork with your own permitted PNGs, put them in a separate folder (not the Git checkout):

- `characters/beginner.png`, `warrior.png`, `magician.png`, `bowman.png` or `thief.png` inside `characters/`. Each replaces the original family illustration on its cover and chapter pages.
- To override only one second job, use the corresponding filename in `characters/`. For example, `characters/cleric.png` takes precedence over `characters/magician.png`. The file field in `data/jobs.json` lists the exact names.
- `bestiary/13.png` for Green Mushroom, or use the exact Bestiary record ID for another monster. A different ID, even one sharing a name, never inherits a thumbnail.
- `items/1472016.png` overrides the icon for Adamantium Avarice. Use the numeric Full item catalog ID for each other item. Icons stay separate from monster portraits.
- Each PNG can be up to 256 KiB and 1536 pixels per side. Missing or unsupported images leave the bundled artwork in place.

After building, run `./maple-field-atlas --art "$HOME/maple-atlas-art"` for the local desktop version, or run `./maple-field-atlas --html-art "$HOME/maple-atlas-art" > "$HOME/Maple-Field-Atlas-Personal-R20.html"` to get one self-contained offline file for your own use. The export contains the selected image bytes, so do not commit or redistribute the personal export without the appropriate rights. The normal build and launcher do not read an art folder.
