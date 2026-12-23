# Accessibility

[Accessibility](https://developer.apple.com/documentation/accessibility): what programs tell assistive technologies beyond the labels
of their views. There is no assistive technology here, so these objects keep what they are given and answer it back. The Swift
interface is the overlay in `Overlays/Accessibility`.

## Behavior

The tests expect what Apple's Accessibility does, and pass with it too. These are different on purpose:

- Copies of charts keep their direction and frame, and copies of axes their scale. Apple's lose them.
- `AXMathExpressionTable` and `AXMathExpressionRow` have the expressions they are made with. Apple's have none.
- Equal contents have equal hashes.
- The settings have the values of a new system, and no settings open.
- `AXLiveAudioGraph` makes no sound.

## Not implemented

These stop the program (`Sources/Placeholders.m`):

- Braille: maps, tables and translation.
- `AXNameFromColor`.

And there is nothing for hearing devices, which are on iOS only, nor for exports that no public header declares.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh Accessibility
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh Accessibility .build/scaffolds/Accessibility
Scripts/check-scaffold.py Accessibility
```
