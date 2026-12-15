# Maple Field Atlas R30 · Linux, Windows and Android preview

All three ports use the illustrated offline guide, all 4,854 entries, and shared Vurze planning rules. Install from [GitHub Releases](https://github.com/VurzeReBooted/Maplestory_Classic_Guide_App/releases). The app needs no Vurze installation. The compiler and signing keys are private.

See the [snapshot audit](docs/snapshot-audit.md) for verified coverage, known gaps and the difference between a reported drop and a measured rate.

## New in R30

Open **Field tools → World map**. Select one of ten towns on the illustrated overview, browse by region or open all 396 maps. The overview is original artwork. Its roads are decorative. Routes use the 631 documented directed exits.

- **Explore local map** opens the minimap with filters for NPCs, portals and monsters. Tap a marker or a list row to focus it, cycle through nearby points with the arrows and switch between 1×, 2× and 4×. Select the focused entry to open its linked record when available.
- **Positions** include 8,678 monster locations, 1,525 portal records and 317 NPC placements. The snapshot omits minimap crop offsets, so pins are approximate. Read the listed X/Y coordinates for the source position. The 42 maps without minimap artwork use coordinate plots.
- **My trip** follows your chosen order. Select a map and choose **Start here**, then use **Add to trip** at each destination. Open **My trip** to see the shortest listed path to the first stop. Choose **I arrived** to advance. The stop list is saved per character on this device. The starting point is session-only. Travel fees, schedules and access conditions are not inferred.
- **Training maps** ranks Maple Island and Victoria Island maps by the count of recorded positions for EXP-bearing monsters within three levels of your character. Check the full level range before travelling. Counts do not measure respawn speed or guarantee access.
- **Android** installs separately. Copy your transfer code from R28 or R29 before switching to R30. Import it in Character transfer. Trip stops do not transfer.

## Field tools

Open **Field tools** from the desktop sidebar or the photo on Android Home. Choose **World map** to select a town, set a starting point and pick a destination. The overview is illustrative. Routing follows the shortest chain of listed exits, so missing exits can leave a route unavailable. Use **Links** on a guide entry to explore related records.

**Farming assistant** compares reported sources using base EXP and an assumed pace. It cannot predict drop odds. In **Collection**, record how many items you own. Add targets directly or choose a recipe to add its ingredients to **Shopping list**. Adding a recipe again plans another batch. Counts and **Achievements** belong to the active profile. Use **Skill trees** to explore prerequisites and adjust target ranks. **Reading settings** changes the theme and guide text size.

**Character transfer** uses the clipboard. Copy on the source, move the complete MFA1 code privately and import on the destination. Import creates a separate profile with build and stat choices, quest progress, saved entries, skills, supplies, training data, wardrobe marks and hunt logs. Names, region, run titles and recent history stay on the original device. Keep older Android previews installed. R27 and earlier have no compatible export and R30 cannot access their private storage.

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

## Windows x64

Run Maple-Field-Atlas-R30-Windows-x64.exe to install for your account and launch Maple Field Atlas from Start. This preview installer is unsigned. It uses the same desktop UI as Linux and stores profiles in the user's GLib data directory under maple-field-atlas. The bundled runtime comes from MSYS2 UCRT64. See runtime-packages.txt for versions and share/licenses for notices.

## Android preview

On Android 10 or newer (ARM64 or x86-64), open the signed APK to install Maple Atlas Preview. It runs in portrait mode and uses the separate ID org.vurze.atlas.preview30. This test key is unique to the build. A later build with a different signature can require uninstalling this preview, which erases its local profiles. Keep a separate record of anything you need.

- Tap a portrait on Home and select Use class in planner. Swipe vertically to see more cards or read a guide.
- Search matches names. Tap Change to choose a section. Open an equipment entry to set it as worn or as a target.
- Quests groups suggested, started and completed entries by active character. Verify any remaining requirements in each entry.
- Planner saves numbered profiles locally. Tap a field, enter its replacement and save. Pick a build, enter free SP and tap Suggest ranks. The plus and minus buttons record learned ranks. Scroll down for training estimates.

Android uses the system NativeActivity, Canvas, SQLite and input queue through Vurze bindings. This first mobile version has a smaller control set. Desktop backup import/export, text and numeric search, named profiles and custom skill ordering remain desktop features.

## Linux x86-64

Download the Linux .run file from the same release as the Windows installer and Android APK. On Arch or EndeavourOS, run these commands from your downloads folder.

```sh
sudo pacman -S --needed gtk3 sqlite xz
bash Maple-Field-Atlas-R30-Linux-x86_64.run
```

The installer adds Maple Field Atlas to your app launcher. Install as your regular user. Use --install for a silent install or --check to test the package without installing. New builds switch the current link under ~/.local/opt/maple-field-atlas. Profile data stays in the XDG data directory. Runtime requirements include GTK 3, glibc 2.34+, SQLite 3.38+ with JSON, GNU tar and xz.

## Desktop guide

The home screen has illustrated cards for all 15 jobs. Filter second jobs by first job, or choose a portrait to open its guide. The three shortcuts follow the active character. Select the character name to edit the profile. The top search looks across the entire guide. The menu button hides or restores the sidebar.

Use the sidebar to reach a collection, then choose a section in the upper left of the record viewer. Search within it by name, number or text and press Enter. Choose All records to search the whole guide. Select a result to read it. The numbers on collections such as class comparisons and hunting grounds are local record keys.

Under Character & gear choose your job and enter your level. Enter the exact region name to prioritize it. Suggested quests checks level, class region and recorded prerequisite states. Check remaining conditions, event availability and item requirements in the quest description. Start and complete quests from the guide.

Choose a build under Character & gear, then set the AP earned per level and the stat that takes spare points. Find equipment under Items and mark it as current or target. Use stats without the old equipment. The suggested quest list respects the Island build and the special quest toggle. The full Quests list stays available.

On Skill points, select the job tier. Each tier remembers its budget, learned ranks, goals and order. Suggest priorities replaces the current tier’s goals and order with a starter plan for the selected build. Learned ranks stay intact. First moves a skill to the front, with prerequisites always applied before the dependent ranks. Switching builds does not overwrite manually set goals.

Training uses a selected monster’s base EXP unless an override is supplied. Fractional minutes are stored to two decimal places. Named run history displays the latest 12 saved runs. Removing a character or run requires confirmation.

## Save data and migration

Close earlier versions before starting R23. R22 users keep the same profile database. Profiles live in $XDG_DATA_HOME/maple-field-atlas/profiles.sqlite, normally ~/.local/share/maple-field-atlas/profiles.sqlite. R23 automatically makes a profiles.sqlite.before-r22-* copy before upgrading an R21 database. Only open the upgraded database with R23 or later. To roll back, close the program, save the upgraded database elsewhere and put the pre-upgrade copy back at the original path.

From R20, use Show backup for each character. Paste that text in Character & gear and select Import copy. Importing creates a separate character. R23 also exports this version 1 format. Keep the original backup. If an older R21 import omitted preferences or names, import the original again for a separate copy with those settings. No changes made to the R21 character will merge into the copy.

The release includes 32 build choices, custom skill ordering, per-tier budgets, quest states, AP preferences and named runs. R21 profiles without a saved build get the first preset for their job, or Mainland for Beginner. R21 keeps special quests visible by default. The previous browser updater does not install native releases.

## Maintainer build

The Vurze toolchain is private. These commands assume the maintainer already has it, together with Clang, XZ and the Linux runtime libraries. Run from the repository root.

```sh
cat data/atlas.xz.* | xz -dc > atlas.db
"$HOME/vurze/vzc" emit source/main.vz > atlas.ll
clang -x ir atlas.ll -o maple-field-atlas -s -Wl,-z,relro,-z,now -l:libgtk-3.so.0 -l:libgdk-3.so.0 -l:libgobject-2.0.so.0 -l:libglib-2.0.so.0 -l:libgdk_pixbuf-2.0.so.0 -l:libsqlite3.so.0 -l:libcairo.so.2 -lm
./maple-field-atlas --check
xvfb-run -a ./maple-field-atlas --smoke
```

The two data pieces form one XZ stream. The R23 snapshot contains 4,854 plain-text guide records, PNG artwork and planner tables adapted from R20. Data notes and sample attribution accompany the release. Earlier filenames in provenance notes refer to the R20 snapshot. No compiler, compiler source, intermediate representation or private tooling belongs in a distribution.

The village banner is original AI-generated artwork from the earlier illustrated edition. Class portraits and skill icons use the existing offline records. Run `./maple-field-atlas --preview` from a writable folder in a graphical session to save four example screenshots with temporary data.
