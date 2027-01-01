# HTMLRendering

Carbon's HTML Rendering Library, which was a subframework of the 32-bit
Carbon. It is built only as a Linux library for 32-bit i386 and ppc,
`libHTMLRendering.so`, for loaders that run 32-bit Mac programs on Linux.
There is no Mach-O build, and there are no headers here.

## What is here

`Sources32/HTMLRendering.swift` exports the 77 functions of the 32-bit
`HTMLRendering.h`, for a machine with no HTML renderer:

- The 44 calls that answer a result code answer
  `hrHTMLRenderingLibNotInstalledErr`, which the library's reference gives
  for the library not being available. `HRNewReference` and
  `HRNewReferenceInWindow` make no reference, so a program has none to pass.
- A call that gives a reference, a string, a size, a title or a version back
  clears it first.
- `HRFreeMemory` frees 0 bytes, `HRIsHREvent` is false, and
  `HRScreenConfigurationChanged` and the calls that register and unregister a
  procedure do nothing.
- The six universal procedure pointers are their procedures.

Build it with `Scripts/build-htmlrendering-32.sh`, after
`Scripts/build-hitoolbox-32-swift.sh`, which also calls it.
`Tests/Load32.c` finds all 77 exports and calls a range of them;
`Scripts/test-htmlrendering-32.sh` runs it under qemu.

## Our own choices

These aren't confirmed against a Mac:

- The one result code for every call, whatever is passed as a reference.
- The clearing of what a failed call would give back.
