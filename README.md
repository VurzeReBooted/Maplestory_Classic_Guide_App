# Maple Field Atlas · Mage Compendium R02

An independent offline reference for Nexon's MapleStory Classic World v3.0 (December 2026). Includes all three live mage paths, 12 level ranges covering 1–100, three playstyle options per path, AP and wand requirements, selected enemy and documented item drops, quests, bosses, and a world systems index. This is the mage compendium, not a complete database of every class, mob, item or rate. Source links show the difference between official notes, data references and community drop observations. No game assets, compiler, language runtime source, SDK or signing files are included.

## Open

Run `bash launch.sh` from this folder or open `Maple-Field-Atlas-R02.html` in a modern browser. Linux x86-64 native mode uses GTK 3 and WebKitGTK 4.1. The offline guide does not require a game client or network.

## Rebuild

`env VURZE_PATH="$HOME/vurze" bash build.sh`

`source/main.vz` provides HTML building blocks, `source/compendium.vz` contains the guide and navigation, and `source/desktop.vz` opens the Linux window. Vurze emits HTML and CSS; there is no JavaScript.

## Verification

Compiled with Vurze 3.74 and Clang 19. GTK/WebKit native smoke test verified all seven navigation sections, the Lv 17 default, all three mage paths, and the 420px layout on a virtual display. Not checked on the owner's desktop.

Windows and Android platform shell source and build instructions: [Windows](source/windows/README.md) · [Android](source/android/README.md). No binaries are published here.
