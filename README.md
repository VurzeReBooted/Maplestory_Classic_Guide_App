# Maple Field Atlas R21

Native Linux x86-64 preview. The guide uses GTK 3, GdkPixbuf and SQLite. All application code lives in source/*.vz. The executable opens a read-only atlas.db next to itself. It runs offline and needs no browser, compiler or language checkout.

## Run

Download Maple-Field-Atlas-R21-Linux-x86_64.tar.gz from Releases and extract it. Keep the executable and atlas.db together. From the extracted folder run

```sh
./maple-field-atlas --check
./maple-field-atlas
```

On Arch Linux, the runtime packages are gtk3 and sqlite. The binary requires glibc 2.34 or later. The preview runs on Linux only.

## Use the guide

Choose a section in the upper left. Search within it by name, number or text and press Enter. Choose All records to search the whole guide. Select a result to read it. The numbers on collections such as class comparisons and hunting grounds are local record keys.

Under Character & gear choose your job and enter your level. Enter the exact region name to prioritize it. Suggested quests checks level, class region and recorded prerequisite states. Check remaining conditions, event availability and item requirements in the quest description. Start and complete quests from the guide.

Find equipment under Items and mark it as current or target. Use stats without the old equipment. AP assumes five per future level. Skill goals use prerequisites first, then skill ID order. The calculator uses your timed sample and entered EXP per kill. Progress is saved as you edit.

## Save data and migration

Native profiles live in $XDG_DATA_HOME/maple-field-atlas/profiles.sqlite, normally ~/.local/share/maple-field-atlas/profiles.sqlite. Close the app before copying that file. The browser edition is independent. Use Show backup there, then paste the character text under Character & gear and click Import copy. Repeat once per character. The importer accepts version 1 backups and copies identity, job, whole-minute training inputs, gear, stats, skill ranks and goals, current job SP budget, quest states and up to twelve run rates and costs.

This preview does not carry over build presets, custom skill priorities, previous tiers' SP budgets, special quest filters or run names. Browser navigation and layout have changed. Keep previous saves. The older maple-update command targets the browser edition.

## Maintainer build

The Vurze toolchain is private. These commands assume the maintainer already has it, together with Clang, XZ and the Linux runtime libraries. Run from the repository root.

```sh
cat data/atlas.xz.* | xz -dc > atlas.db
"$HOME/vurze/vzc" emit source/main.vz > atlas.ll
clang -x ir atlas.ll -o maple-field-atlas -s -Wl,-z,relro,-z,now -l:libgtk-3.so.0 -l:libgdk-3.so.0 -l:libgobject-2.0.so.0 -l:libglib-2.0.so.0 -l:libgdk_pixbuf-2.0.so.0 -l:libsqlite3.so.0 -lm
./maple-field-atlas --check
xvfb-run -a ./maple-field-atlas --smoke
```

The two data pieces form one XZ stream. The R21 snapshot contains 4,854 plain-text guide records, PNG artwork and planner tables adapted from R20. Data notes and sample attribution accompany the release. Earlier filenames in provenance notes refer to the R20 snapshot. No compiler, compiler source, intermediate representation or private tooling belongs in a distribution.
