# CarbonCore

The public C interface of CarbonCore for 64-bit macOS: numbers, memory, threads, text, files, resources and
components.

## What is here

- 48 headers, with the declarations the SDK fixes.
- 11 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).
- 836 of the 841 functions. `Sources` has the exports in Swift, over `Private/Sources/CarbonCorePrivate`, which
  also builds on Linux and holds what needs no Mac: the arithmetic, the tables, the byte layouts and the order of
  things. `Sources/Atomics.c` and `Sources/Characters.c` are in C, for the C library's atomics and ICU's macros.
- **Numbers and strings**: `FixMath`, `Math64`, `fp`, `ToolUtils`, `PLStringFuncs`, `Endian`.
- **Clocks and dates**: `UpTime` and its conversions, `Delay`, `UTCUtils` and `UnicodeUtilities`' dates.
- **Memory and collections**: the Memory Manager over `malloc`, and the Collection Manager.
- **The system**: `Gestalt`, `LowMem`, `Script`, error names and debugging options.
- **Threads and tasks**: cooperative threads, each a POSIX thread that runs only in its turn, the Time Manager
  and Multiprocessing Services.
- **Text**: encodings and their names, both encoding converters, locales, collation, text breaks, type selection
  and keyboard layouts, over Core Foundation and ICU.
- **Files**: `FSRef`s, catalog information, forks, parameter blocks, copying and moving, volumes, file security,
  folders, aliases and file notifications.
- **Resources**: Graphite's resource files behind the Resource Manager's calls, reading and writing.
- **Components**: those that the program registers itself.

## How it differs from the system's

- An `FSRef` keeps a file's own number on its volume. The system's functions take it, and its references are taken
  here. Node numbers in catalog information are those numbers too, and one with more than 32 bits gets a number of
  this process.
- Volumes, forks and resource files get other reference numbers, and iterators give files in another order.
- Many nil arguments that stop the program on the system give an error.
- `FSRefMakePath` with too little room leaves the reference usable.
- `FSReplaceObject` keeps a backup under the name it is given.
- Asynchronous file and volume operations tell of their progress less often.
- File notifications reach only the program that sends them.
- Trigonometry differs from the system's in the last bits, up to 3984 / 2^30 for `FracSin` and `FracCos`.
  `num2dec` rounds a few numbers just between two others up where the system rounds them down, such as 1.25.
- `GetMacOSStatusErrorString` knows only the errors that CarbonCore's headers declare, and
  `GetMacOSStatusCommentString` has no comments.
- Debugging components can be listed and disposed of; the system's functions for it do nothing useful.
- The converters know some encodings the system doesn't, and not all of its direct conversions. Names of encodings
  and of locale operations are in English only.
- A few pairs of texts collate in another order, and collation keys can only be compared with others made here.
- A flattened collection can't be exchanged with the system's.
- Components in component files aren't found, so components have no resources either.
- `CSBackupSetItemExcluded` doesn't leave files out by their path, which takes an administrator.
- `CSDiskSpaceStartRecovery` only tells whether there is room; it frees nothing.
- Mounting a server's volume gives `errFSOperationNotSupported`.

These were not compared with the system's, for they would change the computer: moving files to the trash,
mounting, unmounting and ejecting volumes, and recovering disk space.

## What is not

- Placeholders that stop the program (`Sources/Placeholders.m`): `GetComponentPublicResourceList`,
  `RegisterComponentFileRef`, `RegisterComponentFileRefEntries`, `RegisterComponentResource` and
  `RegisterComponentResourceFile`, which are for component files.
- Inline functions, which compile into the program: `LongDoubleToSInt64`, `LongDoubleToUInt64`, `S32Set`, `S64Add`, `S64And`, `S64BitwiseAnd`, `S64BitwiseEor`, `S64BitwiseNot`, `S64BitwiseOr`, `S64Compare`, `S64Div`, `S64Divide` and 44 more.
- Function-like macros: `ATTASKLEVEL0`, `CALL_EIGHT_PARAMETER_UPP`, `CALL_ELEVEN_PARAMETER_UPP`, `CALL_FIVE_PARAMETER_UPP`, `CALL_FOUR_PARAMETER_UPP`, `CALL_NINE_PARAMETER_UPP`, `CALL_ONE_PARAMETER_UPP`, `CALL_SEVEN_PARAMETER_UPP`, `CALL_SIX_PARAMETER_UPP`, `CALL_TEN_PARAMETER_UPP`, `CALL_THIRTEEN_PARAMETER_UPP`, `CALL_THREE_PARAMETER_UPP` and 239 more.
- Exports that no public header declares, and any Swift interface.

## The 32-bit library for Linux

`Scripts/build-carboncore-32.sh` builds a 32-bit CarbonCore for i386 and ppc Linux,
`libCarbonCore.so`, after `Scripts/build-hitoolbox-32-swift.sh` in the same directory.
Its code is the Swift of `Sources32`, which exports C functions over `CarbonCorePrivate`,
and the placeholders of `Sources32/Placeholders.c` for every other export of the 32-bit
library (`Scripts/carboncore-placeholders.py`, from the i386 list of a 10.13 or earlier
SDK's `CarbonCore.tbd`). `Scripts/test-carboncore-32.sh` runs `Tests/Load32.c` against
it under qemu.

- **Memory Manager** (31 functions): handles are master pointers to blocks in the
  process's memory; blocks move only when `SetHandleSize` grows an unlocked one, and
  are never purged. Pointers can shrink but not grow. Handles another library made,
  such as QuickDraw's regions, are left alone by `HLock` and the like.
- **Resource Manager** (30 functions): `GetResource` and its kin read resources through
  Graphite's resource files. A resource is one handle until it is released, detached or
  its file closes. The program's own resources are its bundle's, the shared file named
  for the executable and the localized one, opened as one map the first time any is
  asked for.
- **Writing resources, and resource files** (37 functions): files are made and opened by an `FSRef`,
  an `FSSpec`, or a volume, a folder and a name, in the resource fork or the data fork. What is
  added, changed or removed is written by `UpdateResFile` and when a file closes, in the format of
  a resource fork. There is no System file, so 0 is the first file opened, and a file put below
  the System's is the last. `SetResPurge` does nothing, since nothing is purged, and `GetNextFOND`
  finds nothing, since fonts aren't resources.
- **Collection Manager** (42 functions) and the pointers for callback functions (83):
  the sources of the library for Apple platforms, linked into `Sources32`.
- **File Manager** (38 functions): the calls that name an item by an `FSSpec`, or by a volume, a
  folder's ID and a name, and those that read and write an open file by its reference number, over
  Graphite's file system. There is one volume, `Macintosh HD` (-100), whose top folder is `/`. A
  file's type, creator and resource fork are in the AppleDouble file beside it. Names with no
  folder are in the working folder, or beside the executable of a program in a bundle; `HSetVol`
  changes that, and a volume alone is its top folder. `Allocate` and `AllocContig` only check
  that there is room, since the file systems underneath give it as it is written.
- **Parameter blocks** (80 functions, 40 calls): the calls above with everything in one block, and
  those that only have a block: `PBGetCatInfo`, `PBSetCatInfo`, `PBGetFCBInfo`, file IDs and what a
  volume is and can do. The `Async` form of each is done when it returns: it answers `noErr`, and
  the result is in the block when the completion routine is called. Deny modes only give the
  access asked for; others aren't kept out. A file ID lasts as long as the program. `PBHCopyFile`
  and `PBHMoveRename` are for file servers and give `paramErr`.
- **Searching, ranges, access and the Desktop Manager** (76 functions): `PBCatSearch` and `FSCatalogSearch`
  go through every folder but `/dev`, `/proc` and `/sys`; a program can leave 16 `PBCatSearch`es before
  their end. Locking a range of a file only checks it. `PBHGetDirAccess` and `PBHMapID` answer with the
  Linux owner, mode and accounts. The desktop database lasts as long as the program and has only what
  the program adds; a comment stays with a file that is renamed. The volume can't be unmounted (`fBsyErr`),
  and the calls of file servers give `paramErr`.
- **Blocks for `FSRef`s, forks and volumes** (66 functions, 33 calls): each does what the function
  with separate parameters does.
- **Volumes** (4 functions): `FSGetVolumeInfo`, `FSGetVolumeParms` and `FSFlushVolume`.
  `FSSetVolumeInfo` accepts the information that can be set, but nothing here keeps it.
- **Mounting, disks and file security** (45 functions, with a few of other parts): the volume can't be mounted again (`volOnLinErr`), unmounted or
  ejected (`fBsyErr`), and a server's can't be mounted (`errFSOperationNotSupported`); the `Async` calls tell that in the
  run loop. A disk's ID is the name of its device, such as `sda1`. An `FSFileSecurityRef` keeps an owner, a group, a mode and
  their UUIDs, and has no access control list. `CSBackupSetItemExcluded` marks a file with an extended attribute. The
  calls with a `DADiskRef` and those that free disk space aren't written.
- **`FSRef`s and forks** (37 functions): an `FSRef` has the number of a file that the library
  remembers by its path, device and inode, so it finds the file after it is renamed or moved, but
  means nothing to another process. A file moved by another program is looked for in the folders
  around its old one. `FSResolveNodeID` finds folders, and files that the program had an `FSRef`
  of. Every file has a data fork and a resource fork, and no others. `FSOpenIterator` goes through
  the items a folder has at that moment, and with `kFSIterateSubtree` those in its folders too. Of the catalog information, the
  Finder information, the lock, the modification date and the mode can be set; the other dates
  can't, and are left alone.
- **Folder Manager** (23 functions): `FindFolder` and its kin find the user's folders where the XDG
  directories are, the library being `~/.local/share` and preferences `~/.config`. The system's and
  the local domain's folders are at the paths they have on a Mac, if they are there. With no domain
  the user's folder comes first. The descriptors and routings that a program adds last as long as it does.
- **Alias Manager** (39 functions): records are the classic Alias Manager's, version 2, with the inode
  as the file's number, so a file that was renamed or moved is looked for in the folders around its
  old one. An inode of more than 32 bits doesn't fit, and its file is found by its path alone.
  Linux gives a deleted file's inode to a new one, which an alias can then take for its target. An alias
  file is one with the Finder's flag and an `'alis'` resource, or a symbolic link. No volumes are
  mounted, and there are no servers or zones.
- **Utilities** (305 functions): Fixed, 64-bit and decimal arithmetic, bits, atomic operations and strings with a
  length byte are the sources of the library for Apple platforms. The clock counts nanoseconds.
  `Gestalt` answers as Mac OS X 10.5.8 on a PowerPC G4 or an Intel processor. Nothing reads the
  low memory variables a program sets but the Memory Manager's result. The free memory is always
  512 MB, and grow zone functions are kept and never called. A deferred task runs at once.
  The functions of `long double` aren't written, since its form isn't the Mac's.
- **Dates, strings and scripts** (78 functions): the system is one for the United States with the Roman
  script alone, whatever international table a program gives. Dates are written as `1/31/92`,
  `Fri, Jan 31, 1992` or `Friday, January 31, 1992`, and read in those forms and others; a year of two
  digits is the nearest one. The clock can't be set (`clkWrErr`). `GetIntlResource` gives a program's own
  tables, or an `'itl4'` of our own, since there is no System file. Strings sort by the order
  that `RelString` has on Mac OS 9.2.2, and `CompareText` counts case and accents only between texts that
  are otherwise the same.
- **`ReplaceText`** and the Navigation Services calls for loading (4 functions): `ReplaceText` is Graphite's,
  a byte at a time since the script is Roman. The search goes on after each substitute, and an empty key is found
  nowhere; the reference says neither. `NavLoad` and `NavUnload` succeed with nothing to load, and
  `NavServicesCanRun` says yes: the reference only names it, and that answer is ours.
- **Threads, tasks and timers** (93 functions): the same files as the Apple-platform library's, over
  CarbonCorePrivate's `ThreadFamily`, `TaskWorld` and `TimeTasks`. Each cooperative thread is a POSIX thread
  that runs in its turn, and threads made ahead of time are only counted. `MPRemoteCall` needs the main
  thread's run loop to run. The Time Manager is Graphite's, with one thread for every timer.
- **Components, trees and debugging** (95 functions): components that the program registers itself, or
  from the `'thng'` resources of a file; the system's folders aren't looked through. The code of one in a file is the function
  that its `'dlle'` resource names, in the executable of the file's bundle or in the program. The
  block of parameters a component gets has the last parameter first and the instance after them all, which is
  what the ProcInfo values of `Components.h` describe. The reference doesn't say so, and no 32-bit Mac has
  confirmed it. The trees are those of `AVLTree.h`. `Debugger` and its kin write a line, and send `SIGINT`
  when `USERBREAK` is 1.
- **Whole items and notifications** (30 functions): copies, moves, the trash and replacement of files and folders, at
  once or on a thread of their own that tells its progress in a run loop. A copy has its name when all of it is there.
  Extended attributes other than the Finder information aren't copied. The trash is the user's, on whatever disk the
  item is. `FNNotify` and its kin reach the subscriptions of the same program, in its main run loop.
- **Text encodings, Unicode and locales** (107 functions): the Text Encoding Conversion Manager, the Unicode Converter,
  comparing and breaking text, `UCKeyTranslate` and the locale calls are the same files as the Apple-platform
  library's, over Core Foundation's converters and locales. Only encodings that Core Foundation has a converter for are
  listed and converted. Words and lines break by the default rules of Unicode Standard Annexes 29 and 14, with no
  dictionary, so an ideograph is a word and a run of Thai is one. `UCGetCharProperty` has no table for the direction of
  a character; it follows from the category and the block.
- **Formats for numbers, and tokens** (5 functions): `StringToFormatRec` and its kin follow the examples of Inside
  Macintosh: Text. Where it doesn't say, a decimal point is shown only with a digit after it, a separator or a literal
  between digits only with digits on both sides, and a number has at most the 17 digits of a `double`. `IntlTokenize`
  makes one token of what is inside a comment. The `'itl4'` resource has the tokens of the Roman script, their texts and
  the characters of numbers, and no list of white space.
- **Code fragments** (7 functions) and **data flippers** (3): no fragment can be loaded, so `GetSharedLibrary` gives
  `cfragNoLibraryErr`. A flipper that a program installs for a type of resource swaps those that it reads and writes.
- Not written yet: the `RM` calls on resource files, and the rest of CarbonCore.

The package (`Package.swift`) adds `CarbonCorePrivate` on every platform, with its tests,
and the `CarbonCore` target of `Sources32` off Apple platforms. It depends on Graphite's
`GraphiteCore`, `GraphiteFiles` and `GraphiteResources`, or its shared Toolbox library
under `FRAMEWORKS_SHARED_GRAPHITE`.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh CarbonCore .build/scaffolds/CarbonCore
Scripts/check-scaffold.py CarbonCore
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh CarbonCore
swift test --manifest-cache none --filter CarbonCorePrivateTests
```

`Tests/main.m` holds for the system's library too:

```sh
clang -DSYSTEM -fobjc-arc Frameworks/CarbonCore/Tests/main.m -framework CoreServices -framework Foundation -o .build/CarbonCoreSystemTests
.build/CarbonCoreSystemTests
```
