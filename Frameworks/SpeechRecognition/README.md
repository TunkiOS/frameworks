# SpeechRecognition

The public C and Objective-C interface of SpeechRecognition for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 1 header, with the declarations the SDK fixes.
- Placeholders for 0 classes and 42 functions (`Sources/Placeholders.m`).

## What is not

- Function-like macros: `DisposeSRCallBackUPP`, `InvokeSRCallBackUPP`, `NewSRCallBackUPP`.
- Exports that no public header declares, and any Swift interface.

## The 32-bit Linux library

`Sources32` is built into `libSpeechRecognition.so` for 32-bit i386 and ppc
Linux (`Scripts/build-speechrecognition-32.sh`), for Carbon programs of those
processors. There is no speech recognizer there: `SROpenRecognitionSystem`
fails, so a program never has a speech object, and every call of the Speech
Recognition Manager answers `unimpErr`. A call that gives an object or a
count back clears it first. `SRSpeechBusy` is false, and the callback's
universal procedure pointer is its procedure.

`unimpErr` for every call is our own choice; the system's codes for a machine
with no recognizer aren't documented.

`Tests/Load32.c` calls all 42; `Scripts/test-speechrecognition-32.sh` runs it
under qemu.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh SpeechRecognition .build/scaffolds/SpeechRecognition
Scripts/check-scaffold.py SpeechRecognition
```
