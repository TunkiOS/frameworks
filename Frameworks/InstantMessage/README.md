# InstantMessage

The public C and Objective-C interface of InstantMessage for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 3 headers, with the declarations the SDK fixes.
- Placeholders for 6 classes and 1 function (`Sources/Placeholders.m`).
- 24 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Methods declared on other frameworks' classes that the system's classes do not have, since programs implement them, are declared only: `-[NSObject getOpenGLBufferContext:pixelFormat:]`, `-[NSObject getPixelBufferPixelFormat:]`, `-[NSObject renderIntoOpenGLBuffer:onScreen:forTime:]`, `-[NSObject renderIntoPixelBuffer:forTime:]`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh InstantMessage .build/scaffolds/InstantMessage
Scripts/check-scaffold.py InstantMessage
```
