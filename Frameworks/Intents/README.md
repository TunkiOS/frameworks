# Intents

The public C and Objective-C interface of Intents for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 405 headers, with the declarations the SDK fixes.
- Placeholders for 93 classes and 0 functions (`Sources/Placeholders.m`).
- 17 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Constants whose value could not be read here: `IntentsVersionString`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh Intents .build/scaffolds/Intents
Scripts/check-scaffold.py Intents
```
