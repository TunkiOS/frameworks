# CrashReporterSupport

The private framework that crash reports are prepared with. It has no public header or documentation; only the function is here that takes the
private names out of a path.

## Layout

- `include/CrashReporterSupport`: a header written for this project. The name is in the SDK's list of exports.
- `Private/Sources/CrashReporterSupportPrivate`: the rules that say which parts of a path stay. It builds on Linux.
- `Sources`: `CRCopySanitizedPath`.
- `Tests`: a program in Objective-C, which also runs against Apple's framework.

## Behavior

- Folders of the system (`/System`, `/usr`, `/bin` and others) keep every name below them.
- Below `/Users`, the user's name becomes `*`. The usual folders of a home keep their names, and what is in them doesn't.
- In a `Library`, the folder keeps its name, and a few folders keep more: those with code in them keep everything, and those with a folder for
  each program keep that folder's name.
- A file whose name goes keeps its extension, and folders in a row whose names go become one `*`.
- An application, framework, bundle or plug-in keeps its name and everything inside it, wherever it is.

## Differences

- The rules are those that Apple's framework showed for the paths in the tests. A folder that isn't among them is treated as private here, so that
  more of a path may be taken out than Apple's takes.
- The options change nothing. With Apple's some of them do, which was seen for too few paths to tell what they stand for.

## Not implemented

All other functions and all classes of the framework.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh CrashReporterSupport
swift test --filter CrashReporterSupportPrivateTests
```
