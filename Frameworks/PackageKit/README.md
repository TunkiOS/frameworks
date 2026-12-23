# PackageKit

The private framework behind macOS's installer. It has no public header or documentation, so only the part that programs need is here that look at
packages which they bring along: what a package on disk is, and whether it was installed.

## Layout

- `include/PackageKit`: headers written for this project. The names and types are the ones the Objective-C runtime lists on macOS 27.0.
- `Sources`: `PKPackage` and `PKReceipt`, and `Archive.m`, which reads a file out of a xar archive.

## Behavior

- A flat package is read for its identifier and version. Files in it may be stored as they are, or compressed by zlib or bzip2.
- There is no installer, so that nothing was installed: there are no receipts.

## Not implemented

Packages that are folders, distributions with more than one package, the components, files and scripts of a package, signatures, installing, and all
other classes and functions of the framework.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh PackageKit
```
