# MediaPlayer

The public C and Objective-C interface of MediaPlayer for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 34 headers, with the declarations the SDK fixes.
- Placeholders for 25 classes and 0 functions (`Sources/Placeholders.m`).
- 84 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Function-like macros: `MP_API`, `MP_DEPRECATED`, `MP_DEPRECATED_WITH_REPLACEMENT`, `MP_DEPRECATED_WITH_REPLACEMENT_BEGIN`, `MP_HAS`, `MP_HAS_HEADER`, `MP_UNAVAILABLE`, `MP_UNAVAILABLE_BEGIN`, `__MP_OVERRIDE_HAS`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh MediaPlayer .build/scaffolds/MediaPlayer
Scripts/check-scaffold.py MediaPlayer
```
