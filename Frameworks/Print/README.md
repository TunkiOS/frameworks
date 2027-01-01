# Print

Carbon's printing dialogs, which was a subframework of the 32-bit Carbon. It
is built only as a Linux library for 32-bit i386 and ppc, `libPrint.so`, for
loaders that run 32-bit Mac programs on Linux. There is no Mach-O build, and
there are no headers here.

## What is here

`Sources32/PrintDialogs.swift` exports the 45 functions of the 32-bit
`PMApplication.h`: the Page Setup and Print dialogs, the print loop's calls
that show status, and their procedure pointers. There is no printing system
on these processors yet to make a printing session, a page format or print
settings with, so nothing a program passes as one is valid, and no dialog
is shown:

- A call given a session (`PMSessionPrintDialog`, `PMSessionBeginDocument`,
  `PMSessionUseSheets` and the like) answers `kPMInvalidPrintSession`.
- The calls that go without a session (`PMPrintDialog`, `PMBeginDocument`
  and the like) are valid only between `PMBegin` and `PMEnd`, and answer
  `kPMOutOfScope`.
- A call given a dialog object (`PMGetDialogPtr`, `PMSetItemProc` and the
  like) answers `kPMInvalidObject`.
- What a call would give back is cleared first: whether the user accepted,
  the dialog made, the printing context.
- The four kinds of universal procedure pointer are their procedures.

Build it with `Scripts/build-print-32.sh`, after
`Scripts/build-hitoolbox-32-swift.sh`, which also calls it.
`Tests/Load32.c` finds all 45 and calls most of them;
`Scripts/test-print-32.sh` runs it under qemu.

## Our own choices

These aren't confirmed against a Mac:

- Which of the three result codes a call answers, and the clearing.
- That an address passed as a session or a dialog isn't looked at.

## What is not

The dialogs themselves and printing, which wait for a 32-bit PrintCore to
make sessions with, and `PMPrinterBrowsers.h` and
`PMPrintingDialogExtensions.h`, which declare no functions.
