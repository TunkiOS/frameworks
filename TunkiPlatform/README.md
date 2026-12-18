# Platform abstraction layer

What the frameworks here need from the system under them (windows, input
events, timers, the clipboard, displays, text input) is one contract, so
that each platform can provide its own: Linux, Android, ChromeOS, PureDarwin,
or a test double.

- `include/TKP.h` is the contract: a versioned table of C function pointers,
  returned by the one symbol a platform library exports,
  `TKPGetInterface`.
- `Posix/` is a platform library for systems with POSIX threads and clocks,
  built as an ELF shared object (`libTunkiPlatform.so`) for Linux, Android and
  ChromeOS. It is headless: a drawing backend replaces its window functions.
- `Swift/` is the Swift side: a `Platform` protocol, and `CPlatform`, which
  loads a platform library by path and adapts its table to the protocol.
  Frameworks and tests use the protocol; a double implements it directly.
- `Tests/` has a C test that checks any implementation through its table,
  and a Swift test of the adapter over the real library.

    Scripts/test-platform.sh                                      # builds and tests for this Mac
    TKP_TARGET=aarch64-linux-gnu TKP_SYSROOT=<sysroot> Scripts/build-platform.sh

## From Swift

The C types are declared so that Swift imports them as Swift would write
them: enumerations are open `enum`s with short case names (`TKPStatus.success`,
`TKPEventType.windowResized`), bit sets are `OptionSet`s
(`TKPModifierFlags.shift`), and string and number macros are constants. On
top of the imported types, `Swift/Overlay.swift` adds `PlatformError`,
conversions between the C geometry types and `CGPoint`, `CGSize` and
`CGRect`, `KeyModifiers`, and the event types the wrapper returns, so code
using the layer works in Swift types throughout.

## Extensions

Beyond the core (loop, timers, windows, clipboard, displays, text input), a
platform may offer capabilities by name through `extension(name, version)`,
each its own table and header, and null when it has none:

| Name | Header | For |
|---|---|---|
| `display` | `TKPDisplay.h` | Frame timing (a display link) and showing a frame; what the compositor under QuartzCore needs |
| `bluetooth` | `TKPBluetooth.h` | Scanning, connecting and GATT as a central, and advertising; what Core Bluetooth is built on |
| `storage` | `TKPStorage.h` | Small persistent values by domain and key: pairing keys, settings |
| `network` | `TKPNetwork.h` | A TCP listener and non-blocking streams on the event loop, and advertising a service on the local network |
| `wifi` | `TKPWiFi.h` | Interfaces, power, scanning, joining and the current network; what Core WLAN is built on |

`Swift/Capabilities.swift` has the Swift protocols for each (`DisplayProviding`,
`BluetoothProviding`, `WiFiProviding`), `PlatformStorage`, and
`CPlatform.supports(_:)`.

The core also has what any platform can give: a monotonic clock, entropy, a
log, a loop that can be run and stopped, and `postCallback`, the one safe
way for another thread to hand work to the loop's thread. `bluetooth`
includes the peripheral side (a published GATT table, with reads, writes and
subscriptions delivered to a handler), for accessories as well as clients.

## Why a C table and not Swift protocols

The library on the other side of the contract is not always built by the
same compiler or loaded by the same loader as the framework calling it: under
a Linux loader it is an ELF object beside Mach-O frameworks, on a device with
32-bit Arm or an architecture Swift never served it may be built by C
compilers only, and on PureDarwin it is Mach-O with Apple's runtime.

| | C function table | Swift protocols across the boundary |
|---|---|---|
| Needs a shared Swift runtime | No | Yes: metadata, witness tables and conformance records must agree between two builds, and the Linux and Darwin runtimes do not |
| Provider can be written in | C, Swift, anything | Swift of the same release |
| Calling convention across ELF and Mach-O | Plain C, one definition | Swift's own, which differs by target |
| Evolves | Struct size prefix, fields added at the end | Library evolution on both sides, or lockstep releases |
| Ergonomics | Raw | Good |

The table wins on every row that decides whether the contract can cross a
loader at all. What Swift is good for is the code that uses it, so the Swift
protocol sits on top of the table, inside the consumer: the frameworks see
`Platform`, never a function pointer, and a test double needs no library.

## Not done

Only the headless POSIX backend exists. It implements the core, `display` and
`storage` (files, in `TKP_STORAGE_DIRECTORY` or `~/.local/share/tunki-platform`);
`network` has a header and no backend; `bluetooth` and `wifi` have headers and Swift protocols
but no backend and no adapter from the C tables to the protocols yet (BlueZ
and NetworkManager or wpa_supplicant are the Linux candidates, the Android
APIs on Android). No window or input comes from a real display yet (Wayland, an Android surface, Argon on PureDarwin). The ELF
build is written but not run here, which has no Linux or Android sysroot
installed; the library is built and tested for the Mac, with the same
source. Text input and key events have table entries and no producers.
