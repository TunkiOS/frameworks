# FSEvents

The public C interface of FSEvents for 64-bit macOS: streams that tell a program what changed below the
directories it watches.

## What is here

- 1 header, with the declarations the SDK fixes.
- All 22 functions, in Swift. The work is in the `FSEventsPrivate` module (`Private/Sources/FSEventsPrivate`),
  which uses POSIX only and builds on Linux; `Sources` holds the stream a program gets a reference to
  (`Stream.swift`) and the C functions (`Functions.swift`), each a line or two that calls it.
  - `Snapshot.swift`: what is in a directory tree at one moment, and what differs between two such moments.
  - `FileSystem.swift`: reading a tree with `lstat` and `readdir`.
  - `Watcher.swift`: the places of one stream, its exclusions, and the events of each new look.
  - `EventFlags.swift`: the bits of events and of a stream's options.

## Behavior

- A stream learns of changes by looking at its directories again and comparing, at the interval of its latency
  and no more often than ten times a second. Nothing comes from the kernel, so a change that is undone between
  two looks isn't told, and looking at a large tree costs time.
- Without `kFSEventStreamCreateFlagFileEvents` an event names the directory something changed in, with a slash at
  its end and no flags. With it, an event names the item, with what happened (created, removed, renamed,
  modified, owner or permissions changed, other metadata) and what it is (file, directory, symbolic link). A
  rename is told for both names, the old one first; an item is recognized by its file number.
- A watched path where something is, is answered and told resolved, with links followed; one where nothing is
  yet, as it was given. With `kFSEventStreamCreateFlagWatchRoot`, a watched path that appears, goes away or is
  replaced is told with `kFSEventStreamEventFlagRootChanged`.
- Paths are C strings, or strings in an array with `kFSEventStreamCreateFlagUseCFTypes`, or dictionaries of path
  and file number with `kFSEventStreamCreateFlagUseExtendedData` as well.
- A stream is scheduled on a queue or on run loops, and doesn't start while it is scheduled nowhere, nor twice.
  A stopped stream tells nothing of what happens while it is stopped.
- `FSEventStreamSetExclusionPaths` takes one to eight paths.
- Event numbers count up from 1 in each process, across all its streams.

## What is not

- A history of events. A stream made with an earlier event number is told at once that the history is done
  (`kFSEventStreamEventFlagHistoryDone`); `FSEventsCopyUUIDForDevice` answers nothing,
  `FSEventsGetLastEventIdForDeviceBeforeTime` 0, and `FSEventsPurgeEventsForDeviceUpToEventId` false.
- Events of mounting and unmounting, of changes to extended attributes and Finder information, of hard links
  and clones, and the flags that mark a process's own events (`kFSEventStreamCreateFlagIgnoreSelf`,
  `kFSEventStreamCreateFlagMarkSelf`). `kFSEventStreamCreateFlagNoDefer` changes nothing.
- Document identifiers (`kFSEventStreamCreateWithDocID`).
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh FSEvents .build/framework-tests
swift test --filter FSEventsPrivateTests
Scripts/check-scaffold.py FSEvents
```
