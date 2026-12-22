# AudioToolbox

The public C and Objective-C interface of AudioToolbox for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 34 headers, with the declarations the SDK fixes.
- Placeholders for 9 classes and 361 functions (`Sources/Placeholders.m`).
- 2 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Inline functions, which compile into the program: `GetAudioUnitParameterDisplayType`, `MusicSequenceGetSMPTEResolution`, `MusicSequenceSetSMPTEResolution`, `NextAudioFileRegion`, `NumAudioFileMarkersToNumBytes`, `NumBytesToNumAudioFileMarkers`, `SetAudioUnitParameterDisplayType`.
- Function-like macros: `AUGRAPH_DEPRECATED`, `AudioUnitDisplayTypeIsCubeRoot`, `AudioUnitDisplayTypeIsCubed`, `AudioUnitDisplayTypeIsExponential`, `AudioUnitDisplayTypeIsLogarithmic`, `AudioUnitDisplayTypeIsSquareRoot`, `AudioUnitDisplayTypeIsSquared`, `NextCAFRegion`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh AudioToolbox .build/scaffolds/AudioToolbox
Scripts/check-scaffold.py AudioToolbox
```
