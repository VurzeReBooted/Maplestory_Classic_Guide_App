# Maple Field Atlas R23

Native Linux x86-64 preview. The guide uses GTK 3, Cairo, GdkPixbuf and SQLite 3.38 or later with JSON support. All application code lives in source/*.vz. The executable opens a read-only atlas.db next to itself. It runs offline and needs no browser, compiler or language checkout.

## Run

Download Maple-Field-Atlas-R23-Linux-x86_64.tar.gz from Releases and extract it. Keep the executable, atlas.db and data folder together. From the extracted folder run

```sh
./maple-field-atlas --check
./maple-field-atlas
```

On Arch Linux, the runtime packages are gtk3 and sqlite. The binary requires glibc 2.34 or later. The preview runs on Linux only.

## Use the guide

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
