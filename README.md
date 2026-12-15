# Maple Field Atlas

A free, native offline guide for **MapleStory Classic World** on Linux, Windows and Android. Look up a monster’s drops, plan a quest route or compare two builds for your character. The illustrated guide includes 4,854 entries across 15 sections.

## Download and install

[Latest release](https://github.com/VurzeReBooted/Maplestory_Classic_Guide_App/releases/latest) · [R35 release notes and checksums](https://github.com/VurzeReBooted/Maplestory_Classic_Guide_App/releases/tag/r35-journey)

Choose one installer. The guide data and artwork come with the app. You can use it offline without a game account or a separate game installation.

| Platform | R35 download | Installation |
| --- | --- | --- |
| Linux x86-64 | [Linux installer (.run)](https://github.com/VurzeReBooted/Maplestory_Classic_Guide_App/releases/download/r35-journey/Maple-Field-Atlas-R35-Linux-x86_64.run) | Run the command below as your regular user. |
| Windows x64 | [Windows installer (.exe)](https://github.com/VurzeReBooted/Maplestory_Classic_Guide_App/releases/download/r35-journey/Maple-Field-Atlas-R35-Windows-x64.exe) | Run the unsigned installer, then open Maple Field Atlas from Start. |
| Android 10+ · ARM64 or x86-64 | [Signed Android app (.apk)](https://github.com/VurzeReBooted/Maplestory_Classic_Guide_App/releases/download/r35-journey/Maple-Field-Atlas-R35-Android.apk) | Install the APK. It appears separately from earlier versions. |

**Updating on Android?** Keep the old app installed until you’ve transferred your character and checked the new profile. R28 through R34 support clipboard transfer. Earlier versions keep their data in their own app storage.

### Linux installation and updates

From the folder where you downloaded the installer, run

```sh
bash Maple-Field-Atlas-R35-Linux-x86_64.run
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

Profiles are stored locally. To move a character, open **Field tools → Character transfer** on the original device, copy the complete `MFA1` code and transfer it privately. Import it on the destination to create a separate profile. Use R35 on both devices to include Journey records. Names, region, run titles and recent history stay on the original device.

## About the guide

Maple Field Atlas is an independent community project unaffiliated with Nexon. It uses a bundled data snapshot and the information you enter. It does not connect to your game client. Combat and drop estimates can differ from live results. Farming and crafting comparisons use your own prices and logs.

[Data coverage and known gaps](https://github.com/VurzeReBooted/Maplestory_Classic_Guide_App/blob/r35-journey/docs/snapshot-audit.md) · [Sources and credits](https://github.com/VurzeReBooted/Maplestory_Classic_Guide_App/blob/r35-journey/WORLD-DATA.md)
