# Ghostscript configuration

Rubrium uses two parts of Ghostscript: the PostScript interpreter and the
`pdfwrite` device. The source is downloaded and checked by
`cmake/ghostscript.cmake`. Ghostscript's own makefile needs Unix tools and runs
programs it has just compiled, so what it would generate is kept here.

| File | What it is |
| --- | --- |
| `sources.cmake` | Every C file the makefile compiles for this configuration |
| `gconfig.h`, `iconfig.h` | Devices, operators and start-up files, written by `genconf` |
| `arch.h` | Sizes and alignment, rewritten to follow the compiler |
| `gconfigd.h` | Version and search paths; Rubrium has no search paths |
| `opdfread.h` | Empty stand-in for a program only `ps2write` needs |
| `mingw.h` | Lets the tests build with llvm-mingw on Windows |

The `%pipe%` device is removed from `gconfig.h`, so a PostScript file can never
start another program. Files are read with `-dSAFER`.

## Updating to a new release

1. On Linux, or in MSYS2, unpack the release and delete `tesseract`,
   `leptonica`, `cups/libs`, `gpdl`, `pcl` and `xps`.
2. Run `./configure --with-drivers=PS --without-tesseract --without-libtiff
   --disable-cups --disable-gtk --disable-fontconfig --disable-dbus --without-x`
   and set `DEVICE_DEVS=$(DD)pdfwrite.dev` and every `DEVICE_DEVS1` to
   `DEVICE_DEVS21` to nothing in the `Makefile`.
3. Run `make libgs`, copy `obj/gconfig.h` (without `gs_iodev_pipe`) and
   `obj/iconfig.h` here, and list the files that were compiled in
   `sources.cmake`. Leave out `base/gsiodevs.c`, `psi/inobtokn.c` and
   `psi/inouparm.c`, which only stand in for the interpreter's versions.
4. Update the version and date in `gconfigd.h` and `rubrium_ps`' definitions, then
   run `dart test` in `packages/rubrium_engine`.
