# Print

Carbon's printing dialogs, which was a subframework of the 32-bit Carbon. It
is built only as a Linux library for 32-bit i386 and ppc, `libPrint.so`, for
loaders that run 32-bit Mac programs on Linux. There is no Mach-O build, and
there are no headers here.

## What is here

`Sources32/PrintDialogs.swift` exports the 45 functions of the 32-bit
`PMApplication.h`: the Page Setup and Print dialogs, the print loop's calls
that show status, and their procedure pointers. The sessions, page formats
and print settings a program passes are PrintCore's, which the library
links:

- The print loop (`PMSessionBeginDocument`, `PMSessionBeginPage`,
  `PMSessionEndPage`, `PMSessionEndDocument`) is PrintCore's loop without
  dialogs, as no status is shown. It answers what that does: a document for
  a printer fails with `kPMNoDefaultPrinter`, since there is no print queue.
- No dialog is shown yet. `PMSessionPageSetupDialog`, `PMSessionPrintDialog`
  and their `Main` forms check what they are given, say the user didn't
  accept, and leave the page format or print settings unchanged, as a
  cancelled dialog does.
- `PMSessionUseSheets` keeps a window and a procedure with the session.
  A dialog of that session then calls the procedure, with the session, the
  window and false, before it returns.
- The `Init` calls, which make a dialog object for a program to add its own
  items to, answer `kPMNotImplemented`, so a call given a dialog object
  (`PMGetDialogPtr`, `PMSetItemProc` and the like) answers
  `kPMInvalidObject`.
- The calls that go without a session (`PMPrintDialog`, `PMBeginDocument`
  and the like) use the session of PrintCore's `PMBegin`, and answer
  `kPMOutOfScope` outside `PMBegin` and `PMEnd`. The printing context of
  `PMBeginDocument` is that session.
- A reference that isn't the object a call needs is named by the result:
  `kPMInvalidPrintSession`, `kPMInvalidPrintSettings` or
  `kPMInvalidPageFormat`. The Print dialog's page format may be left out.
- What a call would give back is cleared first: whether the user accepted,
  the dialog made, the printing context.
- The four kinds of universal procedure pointer are their procedures.

Build it with `Scripts/build-print-32.sh`, after
`Scripts/build-hitoolbox-32-swift.sh`, which also calls it.
`Tests/Load32.c` finds all 45 and calls most of them, with sessions, page
formats and print settings it makes; `Scripts/test-print-32.sh` runs it
under qemu.

## Our own choices

These aren't confirmed against a Mac:

- Which result code a call answers for a missing or wrong object, the order
  they are checked in (the session first), and the clearing.
- That a dialog which can't be shown counts as cancelled, and that a sheet's
  procedure is called before the dialog call returns.
- `kPMNotImplemented` for the `Init` calls, `kPMInvalidParameter` for a
  printing context that isn't `PMBeginDocument`'s, and that enabling
  printer presets succeeds with none to show.
- Four exports of PrintCore that only this library uses, to tell what a
  reference is and to keep a session's sheet window (see its README).

## What is not

The dialogs themselves, dialog objects with a program's own items, status
while a document prints, and `PMPrinterBrowsers.h` and
`PMPrintingDialogExtensions.h`, which declare no functions.
