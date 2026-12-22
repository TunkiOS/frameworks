# AVFoundation

The public C and Objective-C interface of AVFoundation for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 160 headers, with the declarations the SDK fixes.
- Placeholders for 267 classes and 10 functions (`Sources/Placeholders.m`).
- 1064 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).
- It re-exports AVFAudio, AVRouting, as the system's does.

## What is not

- Function-like macros: `AVF_DEPRECATED_FOR_SWIFT_ONLY`.
- Constants whose value could not be read here: `AVMediaCharacteristicSignLanguageInterpretationForAccessibility`, `AVMetadataIdentifierISOUserDataAudioStreamLoudness`, `AVMetadataIdentifierISOUserDataContentTypeForLoudnessControl`, `AVMetadataIdentifierQuickTimeUserDataAudioStreamLoudness`, `AVMetadataIdentifierQuickTimeUserDataContentTypeForLoudnessControl`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh AVFoundation .build/scaffolds/AVFoundation
Scripts/check-scaffold.py AVFoundation
```
