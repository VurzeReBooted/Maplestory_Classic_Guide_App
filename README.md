# Maple Field Atlas

An independent, offline reference app for Nexon's MapleStory Classic World. Written in Vurze on Linux. R01 starts with **Ice / Lightning Wizard**: eight training ranges from level 17, AP and gear LUK targets, second-job skill order, and solo and party options. Other classes are not yet available.

## Open the guide

Open `Maple-Field-Atlas-R01.html` in a browser. This is the checked-in output of the Vurze program and works locally without a compiler, account, or game installation.

## Build the desktop app

With your own Vurze checkout and compiler available:

```bash
env VURZE_PATH="$HOME/vurze" bash build.sh
bash launch.sh
```

The native Linux window uses GTK 3 and WebKitGTK 4.1. If those libraries are absent, the launcher opens the offline guide in the default browser. The Vurze compiler, language checkout, and compiled binaries are **not** included in this repository.

## Add a class

Start with the `Guide` and `Route` structures in `source/main.vz`. A class's spotlight and full route should use the same map records; add its AP and SP advice separately. Give new guide views distinct IDs and radio groups. Check advice against the current Classic World patch and mark unavailable systems clearly.

R01 was compiled with Vurze 3.74 and Clang 19. All eight training buttons were checked in a GTK / WebKit desktop window under Linux. Not affiliated with Nexon.
