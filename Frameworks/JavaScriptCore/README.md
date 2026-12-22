# JavaScriptCore

The public C and Objective-C interface of JavaScriptCore for 64-bit macOS.

**It has no JavaScript engine, and none comes with it.** The C functions call the ones of the same names in an engine's
library: any build of WebKit's JavaScriptCore has them. The Objective-C classes are written here, over those functions.

## The engine

The engine is a dynamic library that is opened at the first call:

1. the one that the environment variable `JAVASCRIPTCORE_ENGINE_LIBRARY` names, or
2. `Libraries/libJavaScriptCoreEngine.dylib` in the framework's folder.

Without an engine, or for a function it lacks, a function gives 0 or `NULL` and a line is logged once, and there is no
`JSContext` or `JSVirtualMachine` to make (`init` gives nil).

## What is here

- 15 headers, with the declarations the SDK fixes.
- The C functions (`Engine.m`), and the constants (`Constants.m`).
- `JSVirtualMachine`, `JSContext`, `JSValue` and `JSManagedValue`.
- Conversion between Objective-C's objects and JavaScript's values (`Conversion.m`).
- `JSExport`: the classes, methods and properties that protocols export, `JSExportAs`, and blocks as functions
  (`Wrappers.m`).
- `JavaScriptCorePrivate`, which builds without Objective-C: names of exported methods, type encodings, number conversion
  and where the engine is.

## What is not

- An engine.
- A class that exports several initializers: only the first, by the order of their selectors, is used, and a line is logged.
- Methods with an argument or a result that is a class, a pointer, a block or a structure other than a point, a size, a
  rectangle and a range aren't exported.
- An engine without `WeakRef`: an object gets a new wrapper each time, and a managed value keeps its value.
- The function-like macro `JSC_CF_ENUM`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh JavaScriptCore
swift test --filter JavaScriptCorePrivateTests
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh JavaScriptCore .build/scaffolds/JavaScriptCore
Scripts/check-scaffold.py JavaScriptCore
```

The tests of the classes use the system's library as the engine, unless the variable names another.
