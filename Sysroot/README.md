# Sysroot

What `Scripts/darwin-sysroot.sh` needs, beyond the macOS SDK, to assemble a
Darwin sysroot for building this repository's Mach-O libraries on Linux (see
`docs/BUILDING-ON-LINUX.md`). The sysroot covers the layer below the
frameworks: the C library and kernel interfaces, libdispatch, the
Objective-C runtime, and the C and Objective-C interfaces of CoreFoundation
and Foundation.

The declarations are not stored here. The script writes them from the SDK's
each time it assembles the sysroot, so it runs on a Mac; what it assembles
is then used on Linux without one. What is stored is this project's own.

Nothing in the sysroot is a library. Code built against it links through
stubs made from the symbol lists, and loads the system's libraries where it
runs.

## Layout

| Path | What it is |
|---|---|
| `roots.txt`, `roots-frameworks.txt` | The headers the sysroot starts from. Every header they reach is written. |
| `usr/include/` | The module maps Swift imports the C library, libdispatch and the Objective-C runtime through. |
| `usr/include/_macros/`, `usr/include/_inlines/` | The function-like macros and the inline functions of those headers, written by hand. |
| `System/Library/Frameworks/` | The same for the frameworks whose headers are written from the SDK's (CoreFoundation's, Foundation's and CoreGraphics' `CGBase.h`): macros, inline functions and module maps. |
| `frameworks.txt` | Frameworks whose headers the sysroot takes from `Frameworks/<Name>/include`. |
| `**/*.apinotes` | API notes written by hand: `Darwin.apinotes`, and `CarbonCore.apinotes`, which keeps names of the Collection Manager from hiding the standard library's. |
| `Tests/` | Programs that pin what the hand-written code does, with their recorded output. |
| `exports/` | The symbols each system library exports that code built here binds to. |

## How the headers are made

A header has two parts.

**Declarations** (types, functions, variables, constants, and the headers
each one includes) are fixed by compatibility. `Scripts/sysroot-headers.py`
writes them on a Mac from the macOS SDK's declarations: the SDK's compiler
resolves each header's conditionals for arm64 and x86_64, as C, C++,
Objective-C and Objective-C++ (with and without automatic reference
counting) and as Swift's importer reads Objective-C, and the script
prints what is declared, token by token, in its own layout. A declaration
that only some of those configurations have is written under a condition.
No comment of the SDK's reaches the script.

**Code** is ours. The script leaves out every function-like macro and every
function defined in a header, and lists them by name and parameters. They
are written by hand from the C and POSIX standards, the manual pages and
Apple's public documentation, in `_macros/<header>` and `_inlines/<header>`,
which the generated header includes. What is not written yet is listed
below.

`Scripts/check-sysroot-headers.py` compares the result with the SDK as a
compiler sees both: every function's type and linker symbol, every
structure's fields, size and alignment, every enumerator's and object-like
macro's value, the attributes, and, for function-like macros, the constants
they give for sample arguments. `Scripts/test-sysroot-headers.sh` builds
the programs in `Tests/` against the SDK and against the sysroot, runs them
and compares what they print with what is recorded.

The script also writes a report of what is left to write by hand, in
`report/` beside the sysroot. To check a sysroot against the SDK:

```bash
Scripts/darwin-sysroot.sh
sysroot=.build/darwin-sysroot/MacOSX.sdk
Scripts/check-sysroot-headers.py Sysroot/roots.txt $sysroot --report .build/darwin-sysroot/report/check.txt
```

The frameworks' headers include those of other frameworks, so they are
checked one framework at a time:

```bash
Scripts/check-sysroot-headers.py Sysroot/roots-frameworks.txt $sysroot --only /Foundation.framework/
```

```bash
Scripts/test-sysroot-headers.sh $sysroot
```

### API notes

Swift takes some names from API notes, files beside the headers that rename
or hide a declaration or give its type. `Scripts/sysroot-apinotes.py`
writes Foundation's, ObjectiveC's, os's and XPC's into the sysroot: the
names and types the macOS SDK's notes give what its headers declare, with
messages of our own.

### Not written

- `AssertMacros.h`'s debugging macros, most of `os/trace.h` and
  `os/activity.h`, and `sys/queue.h`'s debugging hooks.
- `CF_CALENDAR_DEPRECATED`, `NS_CALENDAR_DEPRECATED` and their variants,
  which only the declarations of the headers that define them use.
- `tgmath.h`: the compiler's own is used.
- Helpers that only a macro of the SDK's uses (`__NS_*`, `__CF_*`,
  `_XPC_*`), SPI availability macros, and a few macros for the kernel's
  own code.

The lists of the last run, in the report directory, are exact.

## Symbol lists

`exports/<library>.txt` lists, for a library and the libraries it
re-exports, the symbols that code built against the sysroot can bind to:
what the headers here declare, what `exports/extra.txt` names (symbols that
compilers and this repository's code refer to without a header), and, for
the libraries reached mostly from compiled code (the compiler's runtime,
blocks, the unwinder, the Objective-C runtime, libc++), every export. Each
symbol is under the library that exports it on macOS, so that what links to
it binds as it does against Xcode's SDK. A library re-exports what it does
on macOS (Foundation gives CoreFoundation and libobjc), so linking it is
enough. `Scripts/sysroot-exports.py` writes
the lists on a Mac, taking names and library versions from the SDK's `.tbd`
stubs; `Scripts/sysroot-stubs.py` turns them into the sysroot's stubs
anywhere.

When code built against the sysroot fails to link for a symbol that macOS
exports, add its name to `exports/extra.txt` and write the lists again.
