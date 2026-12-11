# Maple Field Atlas · Classic World Catalog R04

An independent offline guide for Nexon's MapleStory Classic World v3.0. It includes all **15 live job entries** (Beginner, four first jobs, and ten second-job branches) and all **135 records in the pinned public v3.0.0 enemy reference snapshot**, including available map references, boss flags, and records with unconfirmed placements. This is source-snapshot coverage, not a claim that every record spawns live.

The Drop Chances view distinguishes official drop sources without published odds, eight historical examples with raw occurrences and kill counts, and unknown chances. No current drop odds are inferred from older versions. See [ENEMY-DATA.md](ENEMY-DATA.md) for the record and map provenance, and the in-app source links for the drop examples.

The Mage Compendium remains available from the left rail, with levels 1–100, Ice/Lightning, Fire/Poison, and Cleric.

## Open and rebuild

Open `Maple-Field-Atlas-R04.html` in a modern browser. On Linux with a built executable and GTK 3 / WebKitGTK 4.1 installed, `bash launch.sh` opens the desktop app. On devices with older WebView builds the full content remains readable, but the tab selectors require CSS :has support.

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

## R04: Look up drops from the bestiary

Open **Bestiary → Drops & odds** on a row. Local evidence is keyed by enemy ID. Matching external drop pages are linked where verified. Unknown current odds and missing local evidence are shown explicitly. See [DROP-EVIDENCE.md](DROP-EVIDENCE.md).

R04 includes 58 documented item sources or rewards and eight historical samples across 28 of 135 local enemy records. It also links 92 exact enemy community report pages and one official event note. Local coverage and external link coverage overlap. No complete current official rates are available. The [link audit and sources](ENEMY-DROP-LINKS.md) and [reference export](data/enemy-drop-links.tsv) are separate from the local evidence.
