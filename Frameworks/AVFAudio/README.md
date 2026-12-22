# AVFAudio

The public C and Objective-C interface of AVFAudio for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 45 headers, with the declarations the SDK fixes.
- Placeholders for 67 classes and 0 functions (`Sources/Placeholders.m`).
- 84 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Inline functions, which compile into the program: `AVAudioMake3DAngularOrientation`, `AVAudioMake3DPoint`, `AVAudioMake3DVector`, `AVAudioMake3DVectorOrientation`, `AVMakeBeatRange`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh AVFAudio .build/scaffolds/AVFAudio
Scripts/check-scaffold.py AVFAudio
```
