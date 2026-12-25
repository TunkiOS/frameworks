# SharedFileList

The public C interface of SharedFileList for 64-bit macOS: the lists of recent documents, applications and
servers, the favorites and the login items, kept for the process that asks.

## What is here

- 2 headers, with the declarations the SDK fixes.
- All 22 functions, in Swift. The portable part is the `SharedFileListPrivate` module
  (`Private/Sources/SharedFileListPrivate`), which uses nothing of the system and builds on Linux:
  - `ListKind.swift`: what a list's name means, the names of the properties, and the status numbers.
  - `ItemList.swift`: the items of a list in order, their identifiers, the seed and the bound.
  - `DisplayName.swift`: the name an item is shown under when it was given none.
  - `Observers.swift`: who is told of a list's changes.
- `Sources/Objects.swift`: lists and items, which are Core Foundation types of their own.
  `Sources/Functions.swift` has the C functions.
- `Sources/PlaceholderData.m`: the exported strings, and the two places an item can be put at.

## Behavior

- `LSSharedFileListCreate` answers one list for each name, the same object every time, and a list for any name.
- A list starts empty and lives as long as the process. Nothing is read from the user's lists or written to them.
- `kLSSharedFileListItemBeforeFirst` and `kLSSharedFileListItemLast` are the addresses 1 and 2, as the system's are.
- An item is put first, last, or after an item of the same list. A list has one item for an address: putting
  the address in again moves that item and keeps its identifier.
- The lists of recent items keep 10 items, as the system's say they do, and drop from the end. The bound is
  the `kLSSharedFileListRecentItemsMaxAmount` property, which can be set. The other lists have no bound.
- The seed is different after every change to a list's items, and a snapshot has the seed of its moment.
- An observer's function is called on its run loop, in its mode, once for each change to the items.
- An item's name is the one it was given, else the last part of its address, else the address's host.
- An item's address is answered as it was put in. A file reference goes through Core Foundation
  (`CFURLCreateFromFSRef`, `CFURLGetFSRef`), so a file that is not there has none: `fnfErr`.
- Properties of lists and items are kept under their names and answered as they were set.

## What is not

- The user's own lists: what the Finder, the Apple menu and the login window show is not read or changed.
- Icons: an item answers the icon it was given, not retained again, and none when it was given none.
- Resolving: no alias or bookmark is kept, so an item whose file has moved still answers the old address, and
  the resolution flags do nothing.
- Authorization: `LSSharedFileListSetAuthorization` takes any reference and answers no error.
- What the system does when an address is put in a list twice, and whether it bounds the recent lists itself,
  were not observed, since that would change the user's lists. Both are choices made here.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh SharedFileList .build/framework-tests
swift test --filter SharedFileListPrivateTests
Scripts/check-scaffold.py SharedFileList
```
