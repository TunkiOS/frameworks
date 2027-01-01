# ImageCapture

The public C and Objective-C interface of ImageCapture for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 1 header, with the declarations the SDK fixes.
- Placeholders for 0 classes and 0 functions (`Sources/Placeholders.m`).

## What is not

- Exports that no public header declares, and any Swift interface.

## The 32-bit Linux library

`Sources32` is built into `libImageCapture.so` for 32-bit i386 and ppc Linux
(`Scripts/build-imagecapture-32.sh`), for Carbon programs of those
processors. There is no Image Capture service there to reach a camera or a
scanner through, so the 35 calls of the 32-bit `ICAApplication.h` and
`ICADevice.h` answer `kICACommunicationErr`, in their result and in the
parameter block's header. They make no object and start nothing, so a
completion routine is never called. With no parameter block they answer
`paramErr`.

`kICACommunicationErr` with no service, and that a failed call calls no
completion routine, are our own choice.

`Tests/Load32.c` calls all 35; `Scripts/test-imagecapture-32.sh` runs it
under qemu.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh ImageCapture .build/scaffolds/ImageCapture
Scripts/check-scaffold.py ImageCapture
```
