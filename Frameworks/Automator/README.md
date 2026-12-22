# Automator

The public C and Objective-C interface of Automator for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 11 headers, with the declarations the SDK fixes.
- Placeholders for 8 classes and 0 functions (`Sources/Placeholders.m`).

## What is not

- Methods declared on other frameworks' classes that the system's classes do not have, since programs implement them, are declared only: `-[NSObject workflowController:didError:]`, `-[NSObject workflowController:didRunAction:]`, `-[NSObject workflowController:willRunAction:]`, `-[NSObject workflowControllerDidRun:]`, `-[NSObject workflowControllerDidStop:]`, `-[NSObject workflowControllerWillRun:]`, `-[NSObject workflowControllerWillStop:]`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh Automator .build/scaffolds/Automator
Scripts/check-scaffold.py Automator
```
