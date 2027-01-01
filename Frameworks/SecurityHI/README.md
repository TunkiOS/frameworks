# SecurityHI

The public C and Objective-C interface of SecurityHI for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 4 headers, with the declarations the SDK fixes.
- Placeholders for 0 classes and 26 functions (`Sources/Placeholders.m`).

## What is not

- Function-like macros: `DisposeURLNotifyUPP`, `DisposeURLSystemEventUPP`, `InvokeURLNotifyUPP`, `InvokeURLSystemEventUPP`, `NewURLNotifyUPP`, `NewURLSystemEventUPP`.
- Exports that no public header declares, and any Swift interface.

## The 32-bit Linux library

`Sources32` is built into `libSecurityHI.so` for 32-bit i386 and ppc Linux
(`Scripts/build-securityhi-32.sh`), for Carbon programs of those processors,
with the two managers the 32-bit SecurityHI held, neither of which is there:

- `URLAccess.swift`, the 25 functions of `URLAccess.h`.
  `URLGetURLAccessVersion` answers `kURLAccessNotAvailableError`, which the
  manager's reference gives for the manager not being available, and so do
  the calls that would begin with a URL (`URLNewReference`,
  `URLSimpleDownload`, `URLSimpleUpload`, `URLIdle`, `URLGetFileInfo`). No
  URL reference can be made, so a call that takes one answers
  `kURLInvalidURLReferenceError`. What a call would give back is cleared
  first. The two universal procedure pointers are their procedures.
- `KeychainHI.swift`, the 14 functions of `KeychainHI.h` (the calls that add
  a password, unlock or create a keychain or change its settings, and their
  C string forms). Each answers `errKCNotAvailable`, that the Keychain
  Manager isn't loaded; those that add a password give no item back.

Which of the two URL Access codes a call answers, and the clearing, are our
own choice.

Not written: `SecCertificateSupport.h`'s calls.

`Tests/Load32.c` finds all 39 exports and calls a range of them;
`Scripts/test-securityhi-32.sh` runs it under qemu.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh SecurityHI .build/scaffolds/SecurityHI
Scripts/check-scaffold.py SecurityHI
```
