# DiscRecording

The public C and Objective-C interface of DiscRecording for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 29 headers, with the declarations the SDK fixes.
- Placeholders for 11 classes and 96 functions (`Sources/Placeholders.m`).
- 619 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Function-like macros: `DRDeviceCDXFactorForKPS`, `DRDeviceDVDXFactorForKPS`, `DRDeviceKPSForCDXFactor`, `DRDeviceKPSForDVDXFactor`.
- Constants whose value could not be read here: `kDRRefConCFTypeCallbacks`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh DiscRecording .build/scaffolds/DiscRecording
Scripts/check-scaffold.py DiscRecording
```
