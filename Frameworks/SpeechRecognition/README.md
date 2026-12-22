# SpeechRecognition

The public C and Objective-C interface of SpeechRecognition for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 1 header, with the declarations the SDK fixes.
- Placeholders for 0 classes and 42 functions (`Sources/Placeholders.m`).

## What is not

- Function-like macros: `DisposeSRCallBackUPP`, `InvokeSRCallBackUPP`, `NewSRCallBackUPP`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh SpeechRecognition .build/scaffolds/SpeechRecognition
Scripts/check-scaffold.py SpeechRecognition
```
