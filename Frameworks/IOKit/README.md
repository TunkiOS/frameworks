# IOKit

The public C and Objective-C interface of IOKit for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 144 headers, with the declarations the SDK fixes.
- Placeholders for 0 classes and 383 functions (`Sources/Placeholders.m`).
- 2 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Inline functions, which compile into the program: `CDConvertLBAToMSF`, `CDConvertMSFToClippedLBA`, `CDConvertMSFToLBA`, `CDConvertTrackNumberToMSF`, `CDTOCGetDescriptorCount`, `IOVirtualRangeMake`.
- Function-like macros: `BIT`, `BitRange`, `BitRangePhase`, `CHAN_BIT`, `CHAN_MASK`, `CSRBitRange`, `CSRBitRangePhase`, `CSR_BIT`, `CalculateIOVideoDeviceNotificationMessageSize`, `EV_SCALE_BRIGHTNESS`, `EncodeRequest`, `EventCodeMask` and 42 more.
- Declarations the SDK's stub does not export are declared only: `AppleConvergedIPCControlUserClientCommands`, `AppleConvergedIPCLoggerKnobInterfaceFlavors`, `AppleConvergedIPCLoggerKnobSubsystems`, `AppleConvergedIPCUserClientCommands`, `IORPCMessageFromMach`, `IOURLWriteDataAndPropertiesToResource`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh IOKit .build/scaffolds/IOKit
Scripts/check-scaffold.py IOKit
```
