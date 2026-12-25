# DiskArbitration

The public C interface of DiskArbitration for 64-bit macOS: sessions, the disks that are mounted and what is
known of them, and dissenters.

## What is here

- 4 headers, with the declarations the SDK fixes.
- All 39 functions, in Swift. The portable part is the `DiskArbitrationPrivate` module
  (`Private/Sources/DiskArbitrationPrivate`), which uses nothing of the system and builds on Linux:
  - `DiskName.swift`: BSD names taken apart ("disk3s1" is a slice of "disk3").
  - `Mounts.swift`: the list of mounted file systems, and which of them a path or a name means.
  - `Description.swift`: a disk's description, and patterns that choose disks by it.
  - `Callbacks.swift`: a session's registered callbacks and the order they are told in.
  - `Status.swift`: the status numbers and a dissenter's keys.
- `Sources/Objects.swift`: sessions and disks, which are Core Foundation types of their own.
  `Sources/Volumes.swift` reads what is mounted through `getmntinfo`. `Sources/Functions.swift` has the C functions.
- `Sources/Constants.m`: the exported patterns and watch lists, which are objects made at load.
  `Sources/PlaceholderData.m` has the exported strings.

## Behavior

- The disks are the ones the system's list of mounts names: each mounted slice, and the whole disk it is on.
- `DADiskCreateFromVolumePath` gives the disk mounted exactly at a path, and nothing for a path inside a volume.
  A file system with no disk (the one of device files, say) gives a disk with no BSD name and no description.
- `DADiskCreateFromBSDName` gives a disk for any name, with or without "/dev/"; one that names no disk has no
  description and no whole disk. Two references to one disk are equal.
- A description has the volume's kind, name, path and whether it is on a network; the media's BSD name, unit,
  device numbers, block size, size, and whether it is whole, a leaf and writable. A whole disk says that it
  holds no volume to mount.
- A callback for disks that appear, or a peek callback, is told of every disk there is that fits its pattern,
  once the session is scheduled on a queue or a run loop; peek callbacks first, by their order.
- A claim is kept in the process and holds for every reference to the disk. Its holder's release function is
  asked before another claim succeeds.
- A dissenter is a dictionary with `DAStatus`, `DAProcessID` and, with words, `DAStatusString`, as the system's is.

## What is not

- Mounting, unmounting, ejecting and renaming: the callback is told `kDAReturnUnsupported`.
- Watching for disks that come, go or change: those callbacks, and the approval callbacks, are kept and never called.
- The I/O registry: `DADiskCopyIOMedia` answers no object and `DADiskCreateFromIOMedia` no disk.
- These keys of a description: the UUIDs, the media's content, type, path and icon, encryption, and the
  device's and bus's names, models and paths. Ejectable and removable are always false, and internal always true.
- A network volume has a description with the volume's keys here. What the system says of one was not observed.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh DiskArbitration .build/framework-tests
swift test --filter DiskArbitrationPrivateTests
Scripts/check-scaffold.py DiskArbitration
```
