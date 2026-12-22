# JavaScriptCore

The public C and Objective-C interface of JavaScriptCore for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 15 headers, with the declarations the SDK fixes.
- Placeholders for 4 classes and 119 functions (`Sources/Placeholders.m`).
- 7 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Function-like macros: `JSC_CF_ENUM`, `JSExportAs`.
- Constants whose value could not be read here: `kJSClassDefinitionEmpty`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh JavaScriptCore .build/scaffolds/JavaScriptCore
Scripts/check-scaffold.py JavaScriptCore
```
