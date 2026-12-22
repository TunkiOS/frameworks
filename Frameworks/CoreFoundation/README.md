# CoreFoundation

The public C and Objective-C interface of CoreFoundation for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 47 headers, with the declarations the SDK fixes.
- Placeholders for 0 classes and 824 functions (`Sources/Placeholders.m`).
- 371 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Inline functions, which compile into the program: `CFByteOrderGetCurrent`, `CFConvertDoubleHostToSwapped`, `CFConvertDoubleSwappedToHost`, `CFConvertFloat32HostToSwapped`, `CFConvertFloat32SwappedToHost`, `CFConvertFloat64HostToSwapped`, `CFConvertFloat64SwappedToHost`, `CFConvertFloatHostToSwapped`, `CFConvertFloatSwappedToHost`, `CFRangeMake`, `CFStringGetCharacterFromInlineBuffer`, `CFStringGetLongCharacterForSurrogatePair` and 22 more.
- Function-like macros: `CFCopyLocalizedString`, `CFCopyLocalizedStringFromTable`, `CFCopyLocalizedStringFromTableInBundle`, `CFCopyLocalizedStringWithDefaultValue`, `CF_AVAILABLE`, `CF_AVAILABLE_IOS`, `CF_AVAILABLE_IPHONE`, `CF_AVAILABLE_MAC`, `CF_BRIDGED_MUTABLE_TYPE`, `CF_BRIDGED_TYPE`, `CF_CALENDAR_DEPRECATED`, `CF_CALENDAR_ENUM_DEPRECATED` and 44 more.
- Constants whose value could not be read here: `kCFAllocatorDefault`, `kCFAllocatorMalloc`, `kCFAllocatorMallocZone`, `kCFAllocatorNull`, `kCFAllocatorSystemDefault`, `kCFAllocatorUseContext`, `kCFBooleanFalse`, `kCFBooleanTrue`, `kCFCopyStringBagCallBacks`, `kCFCopyStringDictionaryKeyCallBacks`, `kCFCopyStringSetCallBacks`, `kCFNull` and 9 more.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh CoreFoundation .build/scaffolds/CoreFoundation
Scripts/check-scaffold.py CoreFoundation
```
