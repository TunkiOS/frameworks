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

Not written: the font collection calls (`FC…`), the display calibrator, and
the Network Services Location dialog of the old `NSL.h`. The color
conversions of `ColorPicker.h` (`RGB2HSV` and the rest) are in the shared
Graphite library.

`Tests/Load32.c` calls each of these; `Scripts/test-commonpanels-32.sh` runs
it under qemu.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh CommonPanels .build/scaffolds/CommonPanels
Scripts/check-scaffold.py CommonPanels
```
