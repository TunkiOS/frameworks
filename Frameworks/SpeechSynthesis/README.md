# SpeechSynthesis

The public C and Objective-C interface of SpeechSynthesis for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 1 header, with the declarations the SDK fixes.
- Placeholders for 0 classes and 50 functions (`Sources/Placeholders.m`).
- 69 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Function-like macros: `DisposeSpeechDoneUPP`, `DisposeSpeechErrorUPP`, `DisposeSpeechPhonemeUPP`, `DisposeSpeechSyncUPP`, `DisposeSpeechTextDoneUPP`, `DisposeSpeechWordUPP`, `InvokeSpeechDoneUPP`, `InvokeSpeechErrorUPP`, `InvokeSpeechPhonemeUPP`, `InvokeSpeechSyncUPP`, `InvokeSpeechTextDoneUPP`, `InvokeSpeechWordUPP` and 6 more.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh SpeechSynthesis .build/scaffolds/SpeechSynthesis
Scripts/check-scaffold.py SpeechSynthesis
```
