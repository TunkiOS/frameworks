# OpenDirectory

A clean-room implementation of the OpenDirectory framework for 64-bit macOS: sessions, nodes, records and queries. The
directory is the system's own list of users and groups, as the C library finds them. The headers are in
`include/OpenDirectory`. It re-exports CFOpenDirectory, whose C functions are not part of this.

## OpenDirectoryPrivate

The logic is in `Private`, a Swift module that builds on Linux too: users and groups as records with attributes, which
types and attributes there are, how queries match, the nodes, and checking a password against a shadow file.

`Sources/Bridge.swift` gives it to the classes, which are in Objective-C. Many of these methods answer nil or NO without
an error, such as for a record that isn't there. Swift takes the error parameter as a method that throws, and can't
implement one that fails without an error.

## What is here

- The nodes `/Local/Default` and `/Search`, which have the users and groups, and `/Contacts`, which is empty.
- Queries by any attribute, with their results at once or for a delegate on a run loop or an operation queue.
- Membership of groups, and passwords where the program may read `/etc/shadow`.

## What is not

- Records and policies can't be changed: this fails as it does for a user with no privileges.
- No other directory can be configured, so there are no templates. The classes that describe a configuration keep what
  they are given, and saving one fails.
- Queries don't watch for later changes.
- Records have the attributes the C library knows. A Mac's have more, such as pictures and account policies.

## Checking

```sh
swift test --filter OpenDirectoryPrivateTests
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh OpenDirectory
Scripts/check-scaffold.py OpenDirectory
```
