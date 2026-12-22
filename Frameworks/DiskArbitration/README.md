# DiskArbitration

The public C and Objective-C interface of DiskArbitration for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 4 headers, with the declarations the SDK fixes.
- Placeholders for 0 classes and 39 functions (`Sources/Placeholders.m`).
- 46 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Constants whose value could not be read here: `kDADiskDescriptionMatchMediaUnformatted`, `kDADiskDescriptionMatchMediaWhole`, `kDADiskDescriptionMatchVolumeMountable`, `kDADiskDescriptionMatchVolumeUnrecognized`, `kDADiskDescriptionWatchVolumeName`, `kDADiskDescriptionWatchVolumePath`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh DiskArbitration .build/scaffolds/DiskArbitration
Scripts/check-scaffold.py DiskArbitration
```
