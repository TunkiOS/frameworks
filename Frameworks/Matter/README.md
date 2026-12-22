# Matter

The public C and Objective-C interface of Matter for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 61 headers, with the declarations the SDK fixes.
- Placeholders for 1508 classes and 8 functions (`Sources/Placeholders.m`).
- 49 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Function-like macros: `MTR_AVAILABLE`, `MTR_DEPRECATED`, `MTR_DEPRECATED_WITH_REPLACEMENT`, `MTR_NEWLY_DEPRECATED`.
- Constants whose value could not be read here: `MTRDeviceControllerRegistrationInterestedPathAttributeIDKey`, `MTRDeviceControllerRegistrationInterestedPathClusterIDKey`, `MTRDeviceControllerRegistrationInterestedPathEndpointIDKey`, `MTRDeviceControllerRegistrationInterestedPathEventIDKey`, `MTRDeviceControllerRegistrationInterestedPathsForAttributesKey`, `MTRDeviceControllerRegistrationInterestedPathsForEventsKey`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh Matter .build/scaffolds/Matter
Scripts/check-scaffold.py Matter
```
