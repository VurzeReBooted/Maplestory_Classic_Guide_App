# Maple Field Atlas

A free, native offline guide for **MapleStory Classic World** on Linux, Windows and Android. Look up a monster’s drops, plan a quest route or compare two builds for your character. The illustrated guide includes 4,854 entries across 15 sections.

## Download and install

**R36 is the latest tested installer release.** The development source on main adds features for the next release. See [development features and limitations](docs/usability.md#development-preview) for details.

[Latest release](https://github.com/VurzeReBooted/Maplestory_Classic_Guide_App/releases/latest) · [R36 release notes and checksums](https://github.com/VurzeReBooted/Maplestory_Classic_Guide_App/releases/tag/r36-sources)

Choose one installer. The guide data and artwork come with the app. You can use it offline without a game account or a separate game installation.

| Platform | R36 download | Installation |
| --- | --- | --- |
| Linux x86-64 | [Linux installer (.run)](https://github.com/VurzeReBooted/Maplestory_Classic_Guide_App/releases/download/r36-sources/Maple-Field-Atlas-R36-Linux-x86_64.run) | Run the command below as your regular user. |
| Windows x64 | [Windows installer (.exe)](https://github.com/VurzeReBooted/Maplestory_Classic_Guide_App/releases/download/r36-sources/Maple-Field-Atlas-R36-Windows-x64.exe) | Run the unsigned installer, then open Maple Field Atlas from Start. |
| Android 10+ · ARM64 or x86-64 | [Signed Android app (.apk)](https://github.com/VurzeReBooted/Maplestory_Classic_Guide_App/releases/download/r36-sources/Maple-Field-Atlas-R36-Android.apk) | Install the APK. It appears separately from earlier versions. |

**Updating on Android?** Keep the old app installed until you’ve transferred your character and checked the new profile. R28 through R35 support clipboard transfer. Earlier versions keep their data in their own app storage.

### Linux installation and updates

From the folder where you downloaded the installer, run

```sh
bash Maple-Field-Atlas-R36-Linux-x86_64.run
```

Open **Maple Field Atlas** from your application launcher. For future updates, download and run the installer from the latest release. Profiles stay in your user data directory.

On Arch Linux or EndeavourOS, install any missing dependencies with `sudo pacman -S --needed gtk3 sqlite xz`. Other distributions need GTK 3, glibc 2.34 or newer, SQLite 3.38 or newer with JSON support, GNU tar and xz.

## Start with your character

1. Open **Character & gear** on desktop or **Planner** on Android. Enter your job, level, build and base stats.
2. Return to **Home** for a training map, a gear suggestion and a quest that fits your progress.
3. Open **Field tools** to compare builds, plan your route or track your collection. On Android, tap the photo on Home to reach Field tools.

| What you want to do | Where to go |
| --- | --- |
| Compare equipment, skills and survival against a boss | **Character lab → Build advisor** |
| Follow exits and find quest NPCs | **Journey planner → Navigate** or **Quest chains** |
| Compare net mesos per hour and recipe costs | **Journey planner → Farm profits** or **Craft or buy** |
| Find missing items or save a progress checkpoint | **Journey planner → Completion** or **Character timeline** |
| Browse all 66 indexed chairs | **Item catalog → Browse groups → Chairs** on desktop, or **Search → Browse groups → Chairs** on Android |

On Android, the shortcuts are labeled **Lab** and **Journey**.

## Save and transfer

Profiles are stored locally. To move a character, open **Field tools → Character transfer** on the original device, copy the complete `MFA1` code and transfer it privately. Import it on the destination to create a separate profile. Use R36 on both devices to include Journey records. Names, region, run titles and recent history stay on the original device.

## About the guide

Maple Field Atlas is an independent community project unaffiliated with Nexon. It uses a bundled data snapshot and the information you enter. It does not connect to your game client. Combat and drop estimates can differ from live results. Farming and crafting comparisons use your own prices and logs.

[Data coverage and known gaps](https://github.com/VurzeReBooted/Maplestory_Classic_Guide_App/blob/r36-sources/docs/snapshot-audit.md) · [Sources and credits](https://github.com/VurzeReBooted/Maplestory_Classic_Guide_App/blob/r36-sources/WORLD-DATA.md)

## Item sources and uses

Open **Links → How to get it & uses** on any of the 2,451 items. Follow a quest, recipe or monster to its guide. A random reward, a choice and an item issued at quest start are shown separately. Recipes above the documented rank cap are flagged. Shop and event availability remains unverified.

- **Farming assistant → Rare hunts** lists historical estimates up to 0.1%. Open a monster from an item’s sources to log kills and successes. The 95% Wilson interval uses your sample only. For potion costs, enter an hourly budget and check the selected rate and pace.
- **Hunting locations** ranks maps by listed monster positions. Positions do not measure respawn speed. Set a start map to see known exit counts.
- **Upgrades & scrolls** links matching scrolls and equipment by subtype. Check class, stats and remaining slots in Character lab before choosing.

## Journey planner

Open **Field tools → Journey planner** on desktop or **Field tools → Journey** on Android. Use the six planning tools with your active character.

- **Navigate** follows one directed exit at a time through the 396-map atlas. Set a starting map, add stops, follow the next exit and mark visited locations manually.
- **Quest chains** covers 75 named chains and all 433 individual quests. Check prerequisite states, record progress and add linked NPC maps to a trip.
- **Farm profits** saves gross income, expenses, elapsed time and location. Compare net mesos per hour by map. Separate item estimates use your recorded successes, assumed pace and market values.
- **Craft or buy** compares 380 recipes, fees, owned stock, shortages, output quantities and alternate recipes. Enter unit prices to compare cash needed and full material value.
- **Completion** shows group checklists, unvisited maps, quest totals and style marks. Add missing group items to the shopping list without lowering existing targets.
- **Character timeline** saves dated checkpoints and shows changes in level, quests, item types and skill ranks. Upcoming quest levels are thresholds. Training time uses your entered EXP and measured pace.

## Field tools

Open **Field tools** from the desktop sidebar or the photo on Android Home. Choose **World map** to select a town, set a starting point and pick a destination. The overview is illustrative. Routing follows the shortest chain of listed exits, so missing exits can leave a route unavailable. Use **Links** on a guide entry to explore related records.

**Farming assistant** compares reported sources using base EXP and an assumed pace. It cannot predict drop odds. In **Collection**, record how many items you own. Add targets directly or choose a recipe to add its ingredients to **Shopping list**. Adding a recipe again plans another batch. Counts and **Achievements** belong to the active profile. Use **Skill trees** to explore prerequisites and adjust target ranks. **Reading settings** changes the theme and guide text size.

## Your next steps

Choose your character in Character & gear on desktop or Planner on Android. Check the level, class, build and base stats. Return Home for three recommendations. Open a card for the full guide. Other picks cycles up to three options per card for this session. It does not change gear or mark quests complete.

- **Train here** shows a nearby monster level, its base EXP and the highest listed level on that map. The guide skips maps whose listed enemies exceed your level by more than three. This is a level match, not an EXP per hour estimate. Time a run to compare actual results.
- **Gear check** prioritizes a target selected in Items. Otherwise it suggests a weapon by class, build, attack, requirements and current stats. If the worn item has a comparable attack value, the number in parentheses is the base attack gain. Check availability and restrictions before spending AP.
- **Next quest** prioritizes eligible active quests, excludes completed quests and uses the journal's class, region and prerequisite filters. Check event and item requirements in the full entry.

If no candidate fits, the card opens the corresponding planner or journal. The suggestions use the offline snapshot and your manual profile. They do not read your game client.

## Save a find and come back later

Choose Save on any guide, item, map, quest or other entry. On desktop, open Saved in the sidebar. On Android, tap Saved on Home. Select Saved on the entry itself to remove it. Each character has a separate list. Desktop character backups include saves.

Recent contains the last 20 distinct entries you explicitly opened on that character. Open it from the sidebar or Android Home. Clear history removes those visits only. They stay on the device and are excluded from backups.

Searching for Ice Lightning also matches Ice / Lightning. Android shows artwork beside results when it exists. Entries without art start directly with the title and guide.

## Browse groups

On Linux and Windows open Item catalog and select Browse groups → Chairs. On Android open Search → Browse groups → Chairs. The 66 indexed chair items include cushions, relaxers and thrones, excluding exchange coupons and recipes. Duplicate names can have different item IDs.

Select a section first to narrow the group menu, or use All records (All sections on Android) to browse across sections. Type a search inside a group to refine the list. Choose All or Show all to remove the group filter. Switching sections resets the group. Counts describe the group before search terms or character-specific quest filters.

The 176 groups cover all 4,854 bundled entries. Examples include equipment slots, weapon types, scroll success rates, crafting disciplines, skills by effect, map streets, quest regions and level bands. An entry can belong to several groups. NPC regions use the first listed location, quest chains use their opening quest, and hunting levels use the first listed monster. Coverage reflects this offline snapshot.

## Desktop guide

The home screen has illustrated cards for all 15 jobs. Filter second jobs by first job, or choose a portrait to open its guide. The three shortcuts follow the active character. Select the character name to edit the profile. The top search looks across the entire guide. The menu button hides or restores the sidebar.

Use the sidebar to reach a collection, then choose a section in the upper left of the record viewer. Search within it by name, number or text and press Enter. Choose All records to search the whole guide. Select a result to read it. The numbers on collections such as class comparisons and hunting grounds are local record keys.

Under Character & gear choose your job and enter your level. Enter the exact region name to prioritize it. Suggested quests checks level, class region and recorded prerequisite states. Check remaining conditions, event availability and item requirements in the quest description. Start and complete quests from the guide.

Choose a build under Character & gear, then set the AP earned per level and the stat that takes spare points. Find equipment under Items and mark it as current or target. Use stats without the old equipment. The suggested quest list respects the Island build and the special quest toggle. The full Quests list stays available.

On Skill points, select the job tier. Each tier remembers its budget, learned ranks, goals and order. Suggest priorities replaces the current tier’s goals and order with a starter plan for the selected build. Learned ranks stay intact. First moves a skill to the front, with prerequisites always applied before the dependent ranks. Switching builds does not overwrite manually set goals.

Training uses a selected monster’s base EXP unless an override is supplied. Fractional minutes are stored to two decimal places. Named run history displays the latest 12 saved runs. Removing a character or run requires confirmation.

## Desktop backups and migration from older versions

Close earlier versions before updating. R22 users keep the same profile database. Profiles live in $XDG_DATA_HOME/maple-field-atlas/profiles.sqlite, normally ~/.local/share/maple-field-atlas/profiles.sqlite. R23 automatically makes a profiles.sqlite.before-r22-* copy before upgrading an R21 database. Only open the upgraded database with R23 or later. To roll back, close the program, save the upgraded database elsewhere and put the pre-upgrade copy back at the original path.

From R20, use Show backup for each character. Paste that text in Character & gear and select Import copy. Importing creates a separate character. R23 also exports this version 1 format. Keep the original backup. If an older R21 import omitted preferences or names, import the original again for a separate copy with those settings. No changes made to the R21 character will merge into the copy.

The release includes 32 build choices, custom skill ordering, per-tier budgets, quest states, AP preferences and named runs. R21 profiles without a saved build get the first preset for their job, or Mainland for Beginner. R21 keeps special quests visible by default.
