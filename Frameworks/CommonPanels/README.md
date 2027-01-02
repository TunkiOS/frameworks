# CommonPanels

The public C and Objective-C interface of CommonPanels for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 4 headers, with the declarations the SDK fixes.
- Placeholders for 0 classes and 26 functions (`Sources/Placeholders.m`).
- 17 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Function-like macros: `DisposeCalibrateEventUPP`, `DisposeCalibrateUPP`, `DisposeCanCalibrateUPP`, `DisposeNColorChangedUPP`, `InvokeCalibrateEventUPP`, `InvokeCalibrateUPP`, `InvokeCanCalibrateUPP`, `InvokeNColorChangedUPP`, `NewCalibrateEventUPP`, `NewCalibrateUPP`, `NewCanCalibrateUPP`, `NewNColorChangedUPP`.
- Exports that no public header declares, and any Swift interface.

## The 32-bit Linux library

`Sources32` is built into `libCommonPanels.so` for 32-bit i386 and ppc Linux
(`Scripts/build-commonpanels-32.sh`), for Carbon programs of those processors.
There is no color picker and no Fonts panel to show there, so:

- `GetColor` answers false, as when the user cancels, and gives out the color
  that came in. `PickColor` and `NPickColor` answer `userCanceledErr` and set
  `newColorChosen` to false, leaving the color as it was.
- `FPIsFontPanelVisible` is false and `FPShowHideFontPanel` answers
  `fontPanelShowErr`. `SetFontInfoForSelection` only checks the style type.
- The color picker's universal procedure pointers are their procedures.

These answers are our own choice for a machine with no panels. Whether the
system's `PickColor` gives `userCanceledErr` or `noErr` for a cancelled
dialog isn't documented; both are covered by `newColorChosen`.

`FontCollections.swift` has the font collections of `FontPanel.h`: the eight
`FC…` calls, over Graphite's `FontCollections`, and `FontPanelKeys.c` the six
`kFCFont…` keys of a font descriptor's attributes. A descriptor is an object
of Foundation's, so `CFRetain`, `CFRelease` and arrays count its references.
Our own choices, `FontPanel.h` saying only that a failing call answers an
error code:

- The collections last as long as the program and start empty: a Mac keeps
  them as files of the user's, in a form that isn't documented.
- `dupFNErr` for a collection name that is taken, `fnfErr` for a collection
  or descriptor that isn't there, `paramErr` for a missing argument.
- A collection holds a font once: a descriptor of the same name, family,
  face, visible name and size as one it has is not added again, and removes
  that one. The color is kept with the descriptor but doesn't tell two apart.
- The array of a collection's descriptors has the descriptors that were
  added, not copies.

`Calibrator.swift` has `CMCalibrator.h`: `CMCalibrateDisplay` and the
procedure pointers of a calibrator. There is no calibrator to show, so
calibrating answers `userCanceledErr`, with `isGood` cleared in a record
that says it is long enough to hold it, and no profile location given.

`NetworkServices.swift` has the old `NSL.h`, which only the 32-bit library
held: the dialog that picks a service found on the network.

- `NSLStandardGetURL` answers `userCanceledErr` with no URL, calling
  neither procedure: there is no dialog, and nothing looks for services.
- `NSLGetDefaultDialogOptions` clears the options: the default flags, and
  an empty string where the header says an empty string asks for the
  default. The version is left zero, the header naming none.
- `NSLFreeURL` gives NULL, as the header says, and frees nothing, since no
  URL is ever given.
- `NSLSaveURLAliasToFolder` answers `kNSLNotImplementedYet`: the file it
  would make has no documented form.
- A call with no place for its answer, or no URL or name to save, answers
  `kNSLErrNullPtrError`.

Apart from NULL from `NSLFreeURL` and `kNSLErrNullPtrError` for the alias,
which the header gives, these answers are our own choice. The color
conversions of `ColorPicker.h` (`RGB2HSV` and the rest) are in the shared
Graphite library.

`Tests/Load32.c` calls each of these; `Scripts/test-commonpanels-32.sh` runs
it under qemu.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh CommonPanels .build/scaffolds/CommonPanels
Scripts/check-scaffold.py CommonPanels
```
