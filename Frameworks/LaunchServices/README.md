# LaunchServices

The public C interface of LaunchServices for 64-bit macOS, and a few of its private classes. Only the classes have behavior:
every function stops the program when it is called.

## What is here

- 10 headers, with the declarations the SDK fixes.
- Placeholders for 0 classes and 77 functions (`Sources/Placeholders.m`).
- 163 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).
- `LSApplicationWorkspace` and `_LSOpenConfiguration` (`Sources/Workspace.m`), which open links with the program that the system picks, through the
  platform library's desktop. Without one, no program is found. The only program that is known to be installed is the running one.
- `UTTypeRecord` (`Sources/TypeRecord.m`), which knows the types that `UTCoreTypes.h` names and those that the program itself declares.

The classes have headers of their own, written for this project, that `LaunchServices.h` leaves out. Their names and types are the ones the
Objective-C runtime lists on macOS 27.0.

## What is not

- Function-like macros: `CS_SWIFT_UNAVAILABLE`.
- Other private classes, functions and constants, and any Swift interface.

## 32-bit Linux

`Sources32` is a separate library, `libLaunchServices.so`, for 32-bit i386 and ppc Linux, with twenty-three of the calls `LSInfo.h` had in
Mac OS X 10.3, the four of `LSOpen.h` and the ten of `UTType.h` (`Scripts/build-launchservices-32.sh`):

- `LSGetExtensionInfo`, over `FileNameExtension` of Graphite's GraphiteFiles. The extension follows the name's last period. What
  comes before the period can't be empty, `.` or `..`, and what comes after can't be empty or hold a space or a slash. The reference
  says only that an extension has no spaces; the rest is what the call answers on macOS 27.0.1, as is `paramErr` for no name buffer.
- `LSInit` and `LSTerm`, which the reference says do nothing.
- The searches for an application: `LSGetApplicationForItem`, `LSGetApplicationForInfo`, `LSGetApplicationForURL`,
  `LSCopyApplicationForMIMEType` and `LSFindApplicationForInfo` answer `kLSApplicationNotFoundErr`, and
  `LSCopyApplicationURLsForURL` gives no array, because there is no database of applications here. What would name the application
  is cleared.
- `LSCanRefAcceptItem` and `LSCanURLAcceptURL` say the target doesn't accept the item.
- `LSCopyDisplayNameForURL`, `LSCopyDisplayNameForRef`, `LSCopyItemInfoForURL` and `LSCopyItemInfoForRef`, over `LaunchItem` of
  Graphite's GraphiteFiles, which goes by the item's name and whether it is a file, a folder or a symbolic link. A file is a plain
  file, a folder a container, a link an alias file and a symbolic link; a name that starts with a period is invisible; a folder
  whose extension is `bundle` is a package; an item whose extension is `app` is an application, shown without its extension. A
  colon in a name is shown as a slash. These are what the calls answer on macOS 27.0.1, as are `fnfErr` for an item that isn't
  there, the display name left alone and the record cleared on a failure, and flags given whatever is asked for. Nothing inside an
  item is looked at: the file type, creator, icon file name and kind are zero, no name is localized, and the root, a container and a volume, is shown as `/`.
  An FSRef's path is CarbonCore's (`libCarbonCore.so`).
- `LSCopyKindStringForURL`, `LSCopyKindStringForRef`, `LSCopyKindStringForTypeInfo` and `LSCopyKindStringForMIMEType`, over
  `LaunchItem`'s kind string. With no application to name a kind of document, a kind is one of the general ones, in English:
  "Application" for the extension `app`, "Alias" for a symbolic link, "Folder", "Volume" for the root, and "Document" for any other
  file, type or MIME type. Those are what the calls answer on macOS 27.0.1 where no application claims the extension. The
  reference says one of a type, a creator and an extension has to be given; without any the call answers `paramErr`.
- `LSSetExtensionHiddenForURL` and `LSSetExtensionHiddenForRef` set or clear bit 0x0010 of the item's Finder flags, through
  CarbonCore's `FSSetCatalogInfo`, which keeps them beside the item. An item with the bit has the extension-hidden flag, and its
  display name has no extension. On macOS 27.0.1 the two calls do this for any item, whatever its name, and that is followed; the
  reference's `kLSCannotSetInfoErr` cases aren't. A symbolic link is followed to what it is to, and its own name is shown whole.
  Launch Services keeps an extension whose hiding would leave a name that ends in another registered extension; no type is
  registered here, so it is always dropped.
- `LSRegisterURL` and `LSRegisterFSRef` answer `kLSNotAnApplicationErr` for an item whose extension isn't `app`, as on macOS
  27.0.1, and `fnfErr` for one that isn't there. An application is taken without being kept, which is our own choice: there is no
  database to add it to, and the searches still find none.
- `LSOpenFSRef`, `LSOpenCFURLRef`, `LSOpenFromRefSpec` and `LSOpenFromURLSpec` hand each item to the desktop's opener,
  `xdg-open`, found along `PATH`, which picks the program for it; a URL that is no file's goes to it as it is. The opener is started
  in the background and isn't waited for. The rules are `LaunchRequest`'s in Graphite's GraphiteFiles. A request that names
  nothing is `paramErr` and one that names what isn't there is `fnfErr`, as on macOS 27.0.1. The rest is our own choice: there are
  no Mac applications to launch, so a request that names an application, or asks to print, answers `kLSApplicationNotFoundErr`, as
  does any request where there is no opener; `kLSUnknownErr` if the opener can't be started; and the application that opened the
  item isn't known, so the launched application is given as NULL or as a cleared `FSRef`.
- `UTCreateStringForOSType` and `UTGetOSTypeFromString`, over `FourCharCode`'s tag string in Graphite's GraphiteCore. A type is
  its four MacRoman characters, zero bytes included, and zero is an empty string; a string gives the type of its first four
  characters, padded with zero bytes, or zero when one has no MacRoman byte. That is what the two answer on macOS 27.0.1. Zero for no
  string, or for an object that isn't a string, is our own choice.

That a missing item, URL or MIME type is `paramErr`, that the outputs are cleared, and that nothing accepts an item, are our own
choice.

`UniformTypes.swift` has the other eight calls of `UTType.h`, over `UniformTypeDatabase` in Graphite's GraphiteFiles, and `TypeKeys.c`
the thirteen strings the header exports. The types are the ones macOS 27 declares, read through its public interface; no bundle
declares any here, and a program's own aren't read.

- `UTTypeCreatePreferredIdentifierForTag` and `UTTypeCreateAllIdentifiersForTag` find the types with a tag, the preferred one first,
  among those that conform to the type given. When none is declared, the answer is a dynamic identifier, in the system's own form.
- `UTTypeCopyPreferredTagWithClass` gives a type's first tag of a class, and reads one back out of a dynamic identifier.
- `UTTypeEqual` compares identifiers in any case. `UTTypeConformsTo` follows conformance all the way; an identifier nothing
  declares conforms to itself alone.
- `UTTypeCopyDescription` and `UTTypeCopyDeclaration` answer for declared types only. A declaration has the identifier, the
  description, the types conformed to (left out when there are none) and the tags by class.

These answers are those of macOS 27.0.1, and `Tests/Load32.c` records them. Our own choice: NULL for an empty tag, where macOS
answers with a type some installed program declares; NULL from `UTTypeCopyDeclaringBundleURL` for every type, there being no bundle;
and a declaration without `UTTypeIsWildcard`, which macOS adds to `public.item`.

`Scripts/test-launchservices-32.sh` runs `Tests/Load32.c` against it under qemu.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh LaunchServices .build/scaffolds/LaunchServices
Scripts/check-scaffold.py LaunchServices
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh LaunchServices
```
