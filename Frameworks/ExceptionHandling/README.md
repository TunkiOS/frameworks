# ExceptionHandling

The public C and Objective-C interface of ExceptionHandling for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 3 headers, with the declarations the SDK fixes.
- Placeholders for 1 class and 1 function (`Sources/Placeholders.m`).
- 3 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Methods declared on other frameworks' classes that the system's classes do not have, since programs implement them, are declared only: `-[NSObject exceptionHandler:shouldHandleException:mask:]`, `-[NSObject exceptionHandler:shouldLogException:mask:]`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh ExceptionHandling .build/scaffolds/ExceptionHandling
Scripts/check-scaffold.py ExceptionHandling
```
