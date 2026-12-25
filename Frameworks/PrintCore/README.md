# PrintCore

The public C interface of PrintCore for 64-bit macOS: print sessions, page formats, papers, print settings, and the
generic printer.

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

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh PrintCore .build/framework-tests
swift test --filter PrintCorePrivateTests
Scripts/check-scaffold.py PrintCore
```
