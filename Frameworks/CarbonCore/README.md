# CarbonCore

The public C and Objective-C interface of CarbonCore for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 48 headers, with the declarations the SDK fixes.
- Placeholders for 0 classes and 841 functions (`Sources/Placeholders.m`).
- 11 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Inline functions, which compile into the program: `LongDoubleToSInt64`, `LongDoubleToUInt64`, `S32Set`, `S64Add`, `S64And`, `S64BitwiseAnd`, `S64BitwiseEor`, `S64BitwiseNot`, `S64BitwiseOr`, `S64Compare`, `S64Div`, `S64Divide` and 44 more.
- Function-like macros: `ATTASKLEVEL0`, `CALL_EIGHT_PARAMETER_UPP`, `CALL_ELEVEN_PARAMETER_UPP`, `CALL_FIVE_PARAMETER_UPP`, `CALL_FOUR_PARAMETER_UPP`, `CALL_NINE_PARAMETER_UPP`, `CALL_ONE_PARAMETER_UPP`, `CALL_SEVEN_PARAMETER_UPP`, `CALL_SIX_PARAMETER_UPP`, `CALL_TEN_PARAMETER_UPP`, `CALL_THIRTEEN_PARAMETER_UPP`, `CALL_THREE_PARAMETER_UPP` and 239 more.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh CarbonCore .build/scaffolds/CarbonCore
Scripts/check-scaffold.py CarbonCore
```
