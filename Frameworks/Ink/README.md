# Ink

Carbon's Ink Services, which was a subframework of the 32-bit Carbon. It is
built only as a Linux library for 32-bit i386 and ppc, `libInk.so`, for
loaders that run 32-bit Mac programs on Linux. There is no Mach-O build, and
there are no headers here.

## What is here

`Sources32/Ink.swift` and `Ink.c` export the 17 functions of the 32-bit
`Ink.h`, for a machine with no handwriting recognizer:

- `InkUserWritingMode` answers `kInkWriteNowhere`, which is how a program
  learns that Ink isn't available. The calls that set a mode do nothing.
- No phrase is ever in progress: `InkIsPhraseInProgress` is false, and a
  stroke given to `InkAddStrokeToCurrentPhrase` is dropped.
- There is never an Ink text object, so the calls that read one answer
  empty: no alternates, no string, no menu items, no modifiers, no copy, an
  empty rectangle, nothing drawn, and no bytes flattened.
  `InkTextCreateFromCFData` answers NULL.

Build it with `Scripts/build-ink-32.sh`, after
`Scripts/build-hitoolbox-32-swift.sh`, which also calls it.
`Tests/Load32.c` calls each function; `Scripts/test-ink-32.sh` runs it under
qemu.

## Our own choices

These aren't confirmed against a Mac with Ink turned off:

- That an address passed as an Ink text object isn't looked at.
- That `InkTextCreateFromCFData` makes nothing from any data.

## What is not

The Carbon events Ink Services sends (`kEventClassInk`), which nothing here
has cause to send, and the Ink stroke calls of later systems.
