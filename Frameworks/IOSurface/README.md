# IOSurface

A clean-room implementation of the IOSurface framework: memory for images that programs can share, as the class
`IOSurface` and as the C functions on `IOSurfaceRef`, which are the same object. The headers are in
`include/IOSurface`, and the class and the functions are written in Objective-C over a Swift module (`Sources`).

## IOSurfacePrivate

The rules are in `Private`, a Swift module that builds on Linux too: how the memory of a surface and its planes is laid
out, which properties make no surface, the components of an element, the limits of properties, and the counts of locks.

## How it works

A surface is a Mach memory entry. The pages in front of the contents describe it: its number, its properties, the seed, the
number of uses and the purgeable state. A program that gets the memory, by a Mach port or an XPC object, finds the same
surface there. All objects of one program for a surface share its memory, its locks and its attached values.

## What differs

- `IOSurfaceLookup` finds the surfaces that the program itself has. There is no system service that knows those of
  others, so `kIOSurfaceIsGlobal` has no effect. Pass a port or an XPC object instead.
- Values that are attached to a surface stay in the program, and other programs don't see them. The properties the surface
  was made with are shared, as far as a property list can have them.
- Memory is ordinary memory of the processor: the cache mode has no effect, volatile memory is never taken back, and
  `IOSurfaceSetOwnershipIdentity` always fails.
- A port or an XPC object that stands for a surface isn't counted as a use of it. On macOS a surface is in use as long as one
  exists, so a program that sends a surface away and reuses those that aren't in use has to count its uses itself.
- The uses of a program that crashes are never ended, so a surface it shared stays in use.
- `-removeAttachmentForKey:` removes the value. On macOS 27.0 the system's method crashes, and only the function
  `IOSurfaceRemoveValue` works.
- The system may give back a copy of an attached value or the value itself. Here it is always the value itself.
- The inline functions `_IOSurfaceObjToRef` and `_IOSurfaceRefToObj` are left out, as are the methods and functions that no
  public header declares.

Sharing has been tested between two programs through a Mach port, and inside one program through an XPC object. Sending a
surface through `NSXPCConnection` has not been tried.

## Checking

```sh
swift test --filter IOSurfacePrivateTests
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh IOSurface
Scripts/check-scaffold.py IOSurface
```
