# NetworkExtension

The public C and Objective-C interface of NetworkExtension for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 62 headers, with the declarations the SDK fixes.
- Placeholders for 67 classes and 0 functions (`Sources/Placeholders.m`).
- 17 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).
- It re-exports Network, as the system's does.

## What is not

- Declarations the SDK's stub does not export are declared only: `NWBonjourServiceEndpoint`, `NWEndpoint`, `NWHostEndpoint`, `NWPath`, `NWTCPConnection`, `NWUDPSession`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh NetworkExtension .build/scaffolds/NetworkExtension
Scripts/check-scaffold.py NetworkExtension
```
