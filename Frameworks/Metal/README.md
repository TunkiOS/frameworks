# Metal

[Metal](https://developer.apple.com/documentation/metal), whose devices are those of the platform library's Metal extension.
The descriptors work without one. Without the library, or on a machine it finds no device on, there is no default device.

## How it is made

- `include/Metal` declares what the SDK does, and `Metal.apinotes` gives it the same names in Swift.
- `Private/Sources/MetalPrivate` has what needs no Objective-C: the sizes of pixel formats, textures and function constants,
  what feature sets stand for, sample positions, and the values that events wait for. It builds and is tested on Linux.
- `Sources/*Descriptors.m`, `Rasterization.m` and `Tensors.m` are the classes that only keep values. `Values.m` copies,
  compares and resets them.
- `Sources/Platform.m`, `Device.m`, `Resources.m`, `Libraries.m`, `Commands.m`, `Encoders.m` and `Events.m` are the objects of a
  device, over the operations in `TKPMetal.h`.

## How a device behaves

- An object keeps its device, and releases its handle in the platform library when it goes. Ending an encoder uses up its handle.
- What a command buffer is given stays until its work is done. Its handlers are then called once, and drawables are presented
  only if the work succeeded. If the platform library refuses a buffer, it has the status `error` and says why.
- An operation that fails writes a line in the log, once for each reason. So does one that is missing: it returns nothing, and an
  error if it can.

## What is not here

- Compiling source: only compiled libraries work, those that the platform library reads.
- Metal 4's queues, compilers and argument tables, ray tracing, mesh and tile functions, tessellation, indirect command buffers,
  binary archives, dynamic libraries, function tables, counters, sparse textures, residency sets, tensors on a device, and
  files that a device loads. Their descriptors work.
- Capturing for a debugger, and certificates of devices, of which there are none.

These work, but not as fully as they could:

- `encodeWaitForEvent:value:` doesn't hold the work back. An event gets its value when the whole command buffer is done.
- Heaps only count what is made from them: each resource has memory of its own.
- A buffer over a program's memory is a copy of it.
- A texture over an `IOSurface` is a copy too: it takes the pixels when it is made, and gives them back when a pass or a copy
  into it is done.
- Textures' channels are read in their own order, whatever the swizzle says.
- Of several viewports or scissor rectangles, the first is used. Vertices are never amplified, and depth is always clipped.
- Handles of shared events and textures work only in the program that made them.
- Exports that no public header declares are missing.
- iOS: it is only known to build.

## Checking

The tests run over a platform library that is a mock, `Tests/MockPlatform.c`. No real device has been tried.

```sh
swift test --filter MetalPrivateTests
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh Metal
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh Metal .build/scaffolds/Metal
Scripts/check-scaffold.py Metal
FRAMEWORK_TARGET=arm64-apple-ios18.0 Scripts/build-implemented-framework.sh Metal .build/ios
```
