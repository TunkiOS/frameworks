# XCTest

A part of the Objective-C interface of XCTest, the framework of Xcode that tests are written
with, for 64-bit macOS: the declarations that the Swift overlay in `Overlays/XCTest` is
compiled over and names in its own API. Nothing in it has behavior: every function and method
stops the program when it is called.

Xcode keeps XCTest in its platform directory (`Developer/Library/Frameworks`), not in the SDK,
so a build without Xcode (`Scripts/build-frameworks-linux.py`) has no XCTest to compile the
overlay over. These headers are there for that build, and the library for the overlay to be
linked to. Its install name is Xcode's, `@rpath/XCTest.framework/Versions/A/XCTest`
(`Sysroot/framework-install-names.txt`), so an overlay linked to it loads the XCTest that the
program running it has.

## What is here

- 15 headers, by the names Xcode's have, written by hand. Each declaration has the name, the
  types, the nullability and the attributes that Xcode's has; the arrangement and the comments
  are this repository's. The classes: `XCTest`, `XCTestCase`, `XCTestExpectation`, `XCTWaiter`,
  `XCTContext`, `XCTAttachment`, `XCTIssue` and `XCTMutableIssue`, `XCTExpectedFailure` and its
  options, and `XCTSourceCodeContext` with its locations, frames and symbols.
- `XCTest.apinotes`, with the Swift names of those declarations (`XCTIssueReference` for the
  class `XCTIssue`, whose Swift value is the overlay's).
- Placeholders for 14 classes and 6 functions (`Sources/Placeholders.m`), written by hand in the
  form `Scripts/scaffold-framework.py` gives: that script reads a framework of the SDK and its
  stub, and XCTest has neither.
- 3 constants, with the values the library of Xcode 27.3 holds (`Sources/PlaceholderData.m`).

Three of these are in no header of Xcode's, and are here because the overlay links to them: the
function `_XCTCurrentTestCase`, and the constants `XCTestErrorUserInfoKeyShouldIgnore` and
`XCTestErrorUserInfoKeySkippedTestContext`. Their names are among the library's exports; the
two constants were read from it as strings, and each holds its own name.

## What is not

- The rest of XCTest: the assertion macros, test suites and runs, observers, the measuring of
  performance and its metrics, and the expectations for key-value observing, notifications and
  predicates. Of the classes above, the members whose types are among those are left out:
  `testRun` and `performTest:` of `XCTest`; `defaultTestSuite`, the measuring methods and the
  deprecated `recordFailure...` of `XCTestCase`, and its expectations for key-value observing,
  notifications and predicates.
- The messages of the attributes that make a declaration unavailable are not Xcode's: where
  Swift needs one, it is in this repository's words.
- XCTest does not re-export XCUIAutomation here, as Xcode's does.
- `XCTSkippedTestContext`, which the overlay makes through the runtime, by name.

## Checking

On a Mac, the framework and the overlay over it build with

```sh
FRAMEWORK_TARGET=arm64-apple-macos15.0 FRAMEWORK_INSTALL_NAME=@rpath/XCTest.framework/Versions/A/XCTest \
    Scripts/build-implemented-framework.sh XCTest .build/xctest
```

and the overlay's sources compile against `.build/xctest` in place of Xcode's
`Developer/Library/Frameworks`. Built both ways, `libswiftXCTest.dylib` exports the same symbols,
and clang reads every declaration here as it reads Xcode's of the same name.
