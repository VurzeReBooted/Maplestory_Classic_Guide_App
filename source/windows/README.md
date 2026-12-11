# Windows x64 launcher

This Vurze launcher opens the exact offline guide from a UTF-16 path beside the executable, using Windows' default browser. There are no built-in network requests, game hooks, installer, administrator requirements, or CRT dependency.

To build on a Linux machine with private Vurze checkout, Clang and GNU binutils with `ld -m i386pep`:

```bash
cd source/windows
env VZC="$HOME/vurze/vzc" VURZE_PATH="$HOME/vurze" bash cross-build.sh
```

Keep the resulting `Maple-Field-Atlas.exe` next to the app's top-level `Maple-Field-Atlas-R04.html`. Extract both files if using the ZIP. You can open the HTML directly too.

The repository does not include a Vurze compiler, toolchain, language runtime, object files or generated binaries. The `.def` file lists ordinary Win32 imports for the PE linker.
