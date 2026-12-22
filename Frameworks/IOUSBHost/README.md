# IOUSBHost

The public C and Objective-C interface of IOUSBHost for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 16 headers, with the declarations the SDK fixes.
- Placeholders for 11 classes and 43 functions (`Sources/Placeholders.m`).
- 24 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Inline functions, which compile into the program: `IOUSBHostDeviceRequestType`.
- Function-like macros: `IOUSBHostCIMessageStatusFromMessage`, `IOUSBHostCIMessageTypeFromMessage`.
- Constants whose value could not be read here: `IOUSBHostVersionString`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh IOUSBHost .build/scaffolds/IOUSBHost
Scripts/check-scaffold.py IOUSBHost
```
