# MediaAccessibility

The public C and Objective-C interface of MediaAccessibility for 64-bit macOS: the style captions are drawn in, the
caption of a picture file, and what the system offers for described audio, flashing lights and music haptics.

## What is here

- 8 headers, with the declarations the SDK fixes.
- The 27 functions and 3 classes, in Swift. The styles and the choices of a process are in the
  `MediaAccessibilityPrivate` module (`Private/Sources/MediaAccessibilityPrivate`), which uses nothing of the system
  and builds on Linux; `Sources` turns them into colors, font descriptors and arrays:
  - `CaptionAppearance.swift`: the `MACaptionAppearance` functions.
  - `ImageCaptioning.swift`: the `MAImageCaptioning` functions, over ImageIO.
  - `Accommodations.swift`: `MAAudibleMediaCopyPreferredCharacteristics`, `MADimFlashingLightsEnabled`,
    `MAFlashingLightsProcessor` and its result, and `MAMusicHapticsManager`.
- 7 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## Behavior

- The system's domain answers the style a Mac starts with, each value to be used as it is. Every other domain is the
  user's, and answers the profile in use; for most values it says that content with a style of its own keeps it.
- The four profiles of the system, Classic, Large Text, Outline Text and Transparent Background, have the values
  macOS 27.0 answers for them. `MACaptionAppearanceExecuteBlockForProfileID` puts one in use for the length of a
  block. An identifier no profile has stands for a bare style, opaque and with square corners, that counts as
  customized, as the system answers.
- Font descriptors name a face and the width of the outline of the text, and no size.
- A picture's caption is the XMP tag `Iptc4xmpExt:ArtworkContentDescription` of the file. Setting it writes the file
  again with the same pixels; a nil caption removes the tag. An address nothing can be read at is an error of the
  domain `com.apple.media.accessibility`; a file that is no picture has no caption and can't be given one.

## Differences

- Choices last as long as the process and are its own: the display type, the selected languages and the profile in
  use are not read from the Mac's settings or written to them, and no notification is posted when they change.
- The selected languages start empty, where the system starts with languages of the Mac. A language is accepted
  when it has the shape of a BCP 47 tag.
- `MACaptionAppearanceSetActiveProfileID` keeps any identifier, known or not.
- A picture's caption can be set in the formats ImageIO here can copy with other metadata, which is JPEG.

## Not implemented

- Captions made for people who can't hear, described audio and the dimming of flashing lights are never asked for:
  the two lists of preferred characteristics are empty and `MADimFlashingLightsEnabled` is false.
- `MAFlashingLightsProcessor` processes nothing: it can't process any surface, and its result says the surface was
  left alone.
- `MAMusicHapticsManager` is never active, answers that no recording has a haptic track, and never calls a status
  observer.
- `MACaptionAppearanceDidDisplayCaptions` tells nobody.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh MediaAccessibility
swift test --filter MediaAccessibilityPrivateTests
Scripts/check-scaffold.py MediaAccessibility
```

`Tests/main.m` holds for the system's framework too, compiled with `SYSTEM` defined; it then leaves out what would
change the Mac's settings.
