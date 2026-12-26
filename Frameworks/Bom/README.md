# Bom

The private framework that installers and other programs copy files and unpack archives with. It has no public header or documentation, so only the
part is here that programs use to copy a file or a folder, or to unpack a zip or cpio archive, and to hear how that goes.

## Layout

- `include/Bom/Bom.h`: a header written for this project. The names are those that the library exports, and what the functions take and give was
  observed on macOS 27.0 by calling them with made-up files.
- `Private/Sources/BomPrivate`: DEFLATE, the archives, and the copier. It builds on Linux.
- `Sources/Copier.swift`: the C functions.
- `Tests/main.m`: a program that also runs against the system's library, on macOS 27.0.

## Behavior

- A copy gives 0 when all of it worked, 1 when something is missing, and 2 when it was ended: by an answer of the program, by
  `BOMCopierCancelCopy`, or by an archive that can't be read.
- The program hears of each item before and after it is copied, and after each 128 KB of a file. When it answers 1 the item is left out, and with 2
  the copy ends. An error is passed over with 1, counted with 0, and ends the copy with others.
- A file goes into a folder that is there already. One that replaces a link doesn't touch what the link names.
- The names in an archive stay in the folder it is unpacked into: `..` and a leading `/` don't lead out of it.

## Differences

- Links in an archive are made after everything else, and folders that are links are never followed when unpacking, so that no archive can write
  outside of its folder.
- What the items of a zip archive have as checksums isn't compared, as on macOS 27.0.
- The data of an item that isn't readable ends the copy with a message of our own.

## Not implemented

Making archives (`createPKZip`, `createCPIO`), which is refused with a message, extended attributes on Linux, passwords, resource forks and
AppleDouble files, other options, bills of materials (`BOMBom…`), and all other functions of the library.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh Bom
```
