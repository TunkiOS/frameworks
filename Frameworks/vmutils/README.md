# vmutils

A private framework of older systems, which development tools of that time ask for the list of running processes, to offer the ones a
debugger can attach to. Today's systems and SDK don't have it, and it never had a public header or documentation. Its process list is here.

## Layout

- `include/vmutils`: headers written for this project. The names are those that programs built against the framework send.
- `Sources`: `NSProcList` and `VMProcInfo`.
- `Private/Sources/vmutilsPrivate`: the table of processes and the rule for which are shown. It builds without Objective-C.
- `Tests`: a program that uses the framework through its headers.

## Behavior

`-[NSProcList allProcInfos]` gives one `VMProcInfo` for each process of the user the program runs as that has a name, in the order of
their numbers. Each has the process's number and the name of its program; `requestedAppName` is that name too.

The table comes from the kernel's process list on Darwin and from `/proc` on Linux.

## Differences

- Apple's framework is not on a system this could be compared with, so nothing here is checked against it. The tests hold for this
  implementation alone.
- `isCFM` and `isApp` always answer no: no process is told apart as a Code Fragment Manager program or as an application with a bundle.
- A name is as long as the kernel keeps it, which on Darwin is 16 bytes.

## Not implemented

Everything else the framework had. Only these two classes, and of them only the messages above.

## Checking

```sh
swift test --filter vmutilsPrivateTests
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh vmutils
```
