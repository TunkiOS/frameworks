# Sysroot

The headers, module maps and symbol lists of a Darwin sysroot, for building
this repository's Mach-O libraries on Linux (see
`docs/BUILDING-ON-LINUX.md`). They cover the layer below the frameworks: the
C library and kernel interfaces, libdispatch, XPC, simd, the Objective-C
runtime, the C and Objective-C interfaces of CoreFoundation and Foundation,
and the parts of zlib, bzip2, libcompression, SQLite, ICU, CommonCrypto, DNS-SD,
LDAP and CUPS that the frameworks' headers and sources use.

`Scripts/darwin-sysroot.sh` assembles the sysroot from them in a few
seconds, on Linux or a Mac. It needs no Xcode and no SDK. It copies the
headers, writes link stubs from the symbol lists, and fetches one thing: the
headers of libc++ (LLVM, Apache-2.0 with exceptions, at a pinned tag).

Nothing in the sysroot is a library. Code built against it links through
the stubs, and loads the system's libraries where it runs.

## Layout

| Path | What it is |
|---|---|
| `usr/include/` | The headers of the C library, the kernel, libdispatch, XPC, simd, the Objective-C runtime and the other libraries, and the module maps Swift imports them through. |
| `usr/include/_darwin/` | Types and macros that several of those headers have. Not for including by themselves. |
| `usr/include/_DarwinModules/` | Headers that name another, for modules that share one. |
| `System/Library/Frameworks/` | CoreFoundation's and Foundation's headers and module maps, and the one header of Kernel's that Hypervisor's include. |
| `exports/` | The symbols each system library exports that code built here binds to. |
| `framework-install-names.txt` | Where macOS keeps each framework: the install names `Scripts/build-frameworks-linux.py` builds with. |
| `Tests/` | Programs that pin what the macros and inline functions do, with their recorded output. |

## The headers

They are written by hand. They declare what the code built against them
uses, not all that macOS has, in an arrangement of their own: which header
declares what follows the standards and macOS where programs depend on it,
and everything else (grouping, comments, guards, parameter names, macro and
function bodies) is ours.

What each declaration says is fixed by compatibility: names, types,
layouts, constants and linker symbols are macOS's. They come from:

- the C and POSIX standards, and the manual pages, for the C library and the
  BSD and Mach calls;
- the textbook definitions of vector, matrix and quaternion arithmetic, for
  simd;
- Apple's public documentation, for libdispatch, XPC, the Objective-C
  runtime, CoreFoundation and Foundation;
- the macOS SDK's declarations, as the compiler reports them: the type of a
  function, the size of a structure, the value of a constant;
- programs that call the system and print what it does, for what a macro or
  an inline function has to give.

Swift's view of them (names, nullability, `Sendable`) is given by attributes
in the headers, and by two small files of API notes for what attributes
can't do. `Foundation.apinotes` makes two generic classes plain ones, and
`dispatch/Dispatch.apinotes` is empty: without one there, the Swift
toolchain applies its own to the module, which are for another arrangement
of the headers and hide its types.

### Checks

Both need a Mac with Xcode, and neither writes anything into the headers:

```bash
Scripts/check-sysroot-headers.py .build/darwin-sysroot/MacOSX.sdk
```

compiles the sysroot's headers and the SDK's for arm64 and x86_64, as C,
C++, Objective-C and Objective-C++ (with and without automatic reference
counting) and as Swift's importer reads Objective-C. It fails if something
declared here has another type, layout, value or linker symbol than in the
SDK, or is not in the SDK. What the sysroot leaves out is only counted.
Both are compiled as C++ with the sysroot's libc++ headers, so it needs a
sysroot that has them. It does not compare Swift's names.

```bash
Scripts/test-sysroot-headers.sh .build/darwin-sysroot/MacOSX.sdk
```

builds the programs in `Tests/` against the SDK and against the sysroot,
runs them and compares what they print with what is recorded.

### Adding to them

When code does not compile because a declaration is missing, write it in the
header that has it on macOS, from the sources above, with a comment of our
own. Do not copy a header's text, its comments or a macro's or inline
function's body, from the SDK or from any system's source. Then run both
checks, and write the symbol lists again if the declaration has a symbol.
Every header is in a module map (`dispatch/` by its umbrella header); a new
one has to be, too.

### Not written

- Other frameworks' headers. This repository's own, in `Frameworks/`, are used.
- Link stubs for LDAP: its headers are here, but nothing can link to it yet.
- Of SQLite and ICU, all but the calls that this repository's sources make.
- iOS's and the other systems' declarations, and 32-bit and big-endian
  machines.
- Availability of single declarations: something added in a later macOS than
  the target gives no warning. The macros that programs write availability
  with (`API_AVAILABLE` and its family, with their `_BEGIN` and `_END`) do
  work, and so do the `AVAILABLE_MAC_OS_X_VERSION_...` families up to 10.9;
  `SPI_AVAILABLE` and the later families are not written.
- Commonly used things that nothing here needs yet: `task_info`,
  `thread_info`'s flavors but for the thread's identity, `round_page` and
  `trunc_page`, Mach exception ports, `sys/param.h`'s
  `howmany` and its neighbours, `W_EXITCODE`, the members of `union wait`,
  `LOG_UPTO`, `SUN_LEN`, the block forms of `qsort` and `bsearch`,
  `malloc_zone_t`'s members, `os_activity_initiate` and most `SYS_` numbers.
  The macros of `sys/queue.h` are those of queue(3).
- In XPC: `xpc/debug.h`, `launch.h` and most of its attribute macros. In
  `bsm/audit.h`: all but the session identifier and the calls next to it.
- In simd: C++'s `simd::` namespace, functions of half-precision vectors,
  matrices and quaternions (their types are there), and the deprecated
  `vector2` to `vector32`. The `fast_` functions give what the precise ones
  do, and `recip`, `rsqrt` and `normalize` of floats can differ from macOS in
  the last digits. `reduce_min` and `reduce_max` leave NaNs out for every
  size of vector, where macOS differs by size and machine.
- In CoreFoundation: bookmarks and resource keys of `CFURL`, the keys of
  `CFUserNotification`, some calendars and the resource map of `CFBundle`.
- In Foundation: `NS_DURING` and the exception macros with it, the XML
  documents, `NSFileSecurity`, `NSSpellServer`, `NSUbiquitousKeyValueStore`,
  `NSBackgroundActivityScheduler`, `NSAppleEventManager`, most of the script
  specifiers and suites, morphology, and many of `NSURL`'s resource keys.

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
enough. `Scripts/sysroot-stubs.py` turns the lists into the sysroot's stubs,
anywhere.

`Scripts/sysroot-exports.py` writes the lists, on a Mac, taking names and
library versions from the SDK's `.tbd` stubs:

```bash
Scripts/sysroot-exports.py Sysroot .build/darwin-sysroot/MacOSX.sdk
```

When code built against the sysroot fails to link for a symbol that macOS
exports, add its name to `exports/extra.txt` and write the lists again.
