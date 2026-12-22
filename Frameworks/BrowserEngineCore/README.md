# BrowserEngineCore

The public C and Objective-C interface of BrowserEngineCore for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 5 headers, with the declarations the SDK fixes.
- Placeholders for 0 classes and 3 functions (`Sources/Placeholders.m`).

## What is not

- Inline functions, which compile into the program: `be_memory_inline_jit_restrict_rwx_to_rw_with_witness`, `be_memory_inline_jit_restrict_rwx_to_rx_with_witness`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh BrowserEngineCore .build/scaffolds/BrowserEngineCore
Scripts/check-scaffold.py BrowserEngineCore
```
