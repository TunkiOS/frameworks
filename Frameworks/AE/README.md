# AE

The Apple Event Manager for 64-bit macOS: descriptors, lists and records, Apple events and their handlers, object
specifiers, and the functions that build, print and flatten descriptors.

## What is here

- 9 headers, with the declarations the SDK fixes.
- 4 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).
- All 132 functions. The public ones in `Sources` read and write the packed `AEDesc` structure and call the
  program's callbacks; what a descriptor is and does lives in the portable module `AEPrivate`:
  - `Descriptor`, `Coercion`: values with a type, the items in them, and the conversions between types.
  - `Flattening`: the form of a descriptor as bytes, the same as the system's for everything but events.
  - `Printing`, `Building`: descriptors as text, and from text.
  - `Stream`: descriptors written piece by piece.
  - `Handlers`, `Specifiers`: tables of callbacks, and object specifiers with how they are resolved.
- `Sources/Variadic.m`, in Objective-C because Swift can't declare functions with a variable list of arguments.

## On Linux

`Scripts/build-ae-32.sh i386|ppc|x86_64|aarch64` builds the same sources into `libAE.so`, for 32-bit Carbon
programs and for the machine's own processor: an `AEDesc` is its type and a pointer of the processor's size, four
bytes in, and the functions read it as that. `Sources/Variadic.m` is compiled as C, against the few types in
`Sources32/AE/AE.h`; `Sources32/Constants.c` makes the four exported strings as the library loads. A remote
process resolver doesn't keep the address it was made for. `Tests/Load32.c` opens the library by its path and
makes, reads, coerces, flattens and builds descriptors, and sends an event to a handler of its own
(`Scripts/test-ae-32.sh`). The headers in `include` compile there too: `AEPortableTypes.h` declares the few Core
Services types they name and leaves the availability macros empty, over swift-corelibs-foundation's Core
Foundation headers, and they can be included with HIToolbox's in either order. The two Mach types that
`AEMach.h` names are placeholders there, ours: a port's name is an unsigned integer and a message's header can't be
made. `Tests/Headers32.c` is a program written against the headers, which the same script builds and runs.

## How it differs from the system's

- Events reach only the process that sends them, whose handlers are called inside `AESendMessage`. An event for
  another process fails with `procNotFound`. No event arrives from outside: there is no port for them
  (`AEGetRegisteredMachPort` answers 0), and `AEProcessMessage` and `AEDecodeMessage` find nothing.
- `AEDeterminePermissionToAutomateTarget` never asks the user: this process may be automated, and no other is found.
- A remote process resolver can be made, and finds no processes: `AERemoteProcessResolverGetProcesses` gives an
  error, and the callback of `AERemoteProcessResolverScheduleWithRunLoop` is not called.
- The flattened form of an event is this implementation's own and can't be exchanged with the system's.
- `AEResolve` asks one accessor for each object. It doesn't go through the elements of a container for tests,
  ranges or marks, so the callbacks given to `AESetObjectCallbacks` are kept, and only the one that disposes of
  tokens is called.
- `AECreateList` ignores the data that items are to share, which only made lists smaller.
- `AEGetArray` follows the documentation: the system answered `paramErr` to every call that was tried.
- Of the coercions between files, a file reference (`typeFSRef`) becomes a file URL and a path in text
  (`typeChar`) a file reference, as on macOS 27.0.1, with the same characters left as they are in the URL. No
  alias or bookmark is made of a reference, and a reference asked for as `typeChar` fails where the system gives
  a file URL. They need the File Manager, which CarbonCore has: its `FSRefMakePath` and `FSPathMakeRef` are looked
  up when a coercion is asked for, and without them it fails with `errAECoercionFail`.
- `AEPrintDescToHandle` needs the Memory Manager, which CarbonCore has. It is looked up when the function is
  called, and without it the function answers `memFullErr`.
- Some mistakes that stop the program on the system are answered with an error: putting an item at a place far
  past the end of a list, sending something that is no event, and closing a stream's list that isn't open.

## What is not

- Function-like macros: `AEDeleteKeyDesc`, `AEGetKeyDesc`, `AEGetKeyPtr`, `AEInitializeDescInline`, `AEPutKeyDesc`, `AEPutKeyPtr`, `AESizeOfKeyDesc`, `DisposeAECoerceDescUPP`, `DisposeAECoercePtrUPP`, `DisposeAEDisposeExternalUPP`, `DisposeAEEventHandlerUPP`, `DisposeOSLAccessorUPP` and 31 more.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh AE
swift test --filter AEPrivateTests
Scripts/check-scaffold.py AE
```

`Tests/main.m` also runs against the system's framework, compiled with `-DSYSTEM` and linked with CoreServices. It
sends events to its own process only.
