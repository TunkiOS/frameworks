# PrintCore

The public C interface of PrintCore for 64-bit macOS: print sessions, page formats, papers, print settings, and the
generic printer. The same Swift sources are also built as a Linux library for 32-bit i386 and ppc, `libPrintCore.so`,
for loaders that run 32-bit Mac programs there.

## What is here

- 8 headers, with the declarations the SDK fixes.
- All 119 functions, in Swift. The portable part is the `PrintCorePrivate` module
  (`Private/Sources/PrintCorePrivate`), which uses nothing of the system and builds on Linux:
  - `Ticket.swift`: the named values that settings and page formats are made of, and the two forms they are saved in.
  - `Settings.swift`: copies, pages, sides and destination.
  - `Paper.swift` and `PageFormat.swift`: papers, and pages turned and scaled on them.
  - `Options.swift`: settings as options of the `lp` command.
  - `Session.swift`: a document and its pages, and what an error does to them.
  - `Framing.swift`: the wrapper of compressed data.
  - `Status.swift`: the error numbers.
- `Sources/Objects.swift`: the objects that references point to. `Sources/Settings.swift`,
  `Sources/PageFormats.swift`, `Sources/Sessions.swift` and `Sources/Printers.swift` have the C functions.
- `Legacy.swift` in the private module: what the calls of the first Mac OS X releases need.
- `Sources/DocumentFile.swift`: the PDF file a document is drawn into, through Core Graphics where there is a Swift
  interface to it.

## Behavior

- New settings and page formats are empty; a session fills them in: one collated copy of every page, on US Letter.
- A page format's adjusted rectangles follow its orientation and scale once a session validates it.
- Settings and page formats are saved as property lists that the system reads, and the system's are read here.
- A document whose destination is a PDF file is drawn through Core Graphics and written there. Its pages have the
  size of the turned sheet; the scale is for the program to apply.
- There are no print queues. The lists of printers are empty, a session has no current printer until one is set,
  and a document for a printer fails with `kPMNoDefaultPrinter`, which the session then holds.
- The generic printer has the system's 14 papers and answers as the system's does.

## What is not

- Print queues: finding printers, printing files or data to one, commands, presets and the usual printer.
- PostScript: documents in it, and drawing EPS files. `PMCGImageCreateWithEPSDataProvider` gives the preview.
- Previews, faxes and PDF workflows as destinations.
- Printer descriptions: none are found, and a compressed one is given as it is.
- The color device number among the options, which depends on the printer.
- Names of papers in other languages than English.
- Settings of kinds a property list doesn't have, which are refused with `kPMInvalidType`.
- Exports that no public header declares, and any Swift interface.

## The 32-bit Linux library

`Scripts/build-printcore-32.sh` builds `libPrintCore.so` from the same sources, after
`Scripts/build-hitoolbox-32-swift.sh`, which also calls it. `Scripts/test-printcore-32.sh` runs `Tests/Load32.c`
against it under qemu. References are objects of Foundation's there too, counted with `PMRetain` and `PMRelease`, and
the strings, arrays, data and URLs that calls take and give are Core Foundation's. What differs:

- It has the functions above, 86 of which the 32-bit `PMCore.h` of Mac OS X 10.3 declares, and the other 76 of that
  header in `Sources/Legacy32.swift`, over `Legacy.swift` of the private module:
  - The calls that go without a session use the one `PMBegin` makes until `PMEnd`. Outside the two they answer
    `kPMOutOfScope`; a second `PMBegin` keeps the first session.
  - `PMFlattenPageFormat`, `PMFlattenPrintSettings` and their opposites keep the property list in a handle of the
    Memory Manager's, which is why the library links CarbonCore.
  - A job's name as a Pascal string keeps ASCII's characters; any other is a question mark.
  - `PMSetPhysicalPaperSize`, `PMSetUnadjustedPaperRect` and `PMSetAdjustedPageRect` put the format on a paper of the
    program's own with that size, and the margins the format had where the call gives none.
  - The calls for a page's ColorSync matching, a color profile, the color mode and an idle procedure do nothing, as
    nothing draws with QuickDraw here.
  - Not written: print records of the classic Printing Manager and its `PrGeneral` (`kPMNotImplemented`), PostScript
    in a page and any document format but PDF (`kPMNotImplemented`), and a printing context's QuickDraw port.
  - Four exports of our own, for the Print library alone, which has the dialogs and is given these references by
    programs: `PrintCoreObjectKind`, `PrintCoreCurrentSession` (the session of `PMBegin`), `PrintCoreSessionSetSheet`
    and `PrintCoreSessionGetSheet`.
  - Later systems no longer have these calls to compare with, so where the documentation names no result these are
    our own choices: the results above, `kPMInvalidPrinter` for a printer by name, a caller-owned array from
    `PMSessionGetDocumentFormatSupported`, the key print settings keep a program's own data under
    (`com.apple.print.PrintSettingsTicket.` and the code), and `PMGetColorMode` leaving its answer untouched.
- No document goes to a PDF file yet: one with a file as its destination fails with `kPMNotImplemented`, which the
  session then holds.
- Compressed data (`kPMDataFormatXMLCompressed`) is neither made nor read yet, and fails with `kPMGeneralError`.
- A number with the encoding of a `char` counts as a Boolean among settings, as that is how Foundation keeps one there.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh PrintCore .build/framework-tests
swift test --filter PrintCorePrivateTests
Scripts/check-scaffold.py PrintCore
Scripts/build-printcore-32.sh i386 && Scripts/test-printcore-32.sh i386
```
