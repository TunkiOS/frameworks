# Dispatch

The Swift overlay of the `Dispatch` module: `DispatchQueue` (serial,
concurrent and workloop queues, `sync`, `async`, `asyncAfter`, specific
values), `DispatchWorkItem`, `DispatchGroup`, `DispatchSemaphore`,
`DispatchSource` and its typed sources (timers, read and write, signals,
processes, memory pressure, file system objects, Mach ports, user data),
`DispatchData`, `DispatchIO`, `DispatchTime`, `DispatchWallTime` and
`DispatchTimeInterval`, `DispatchQoS`, `dispatchPrecondition`, queues as
Swift concurrency executors, and queues as Combine schedulers. Its
declarations are the module's public API and binary interface, which
programs built against the SDK link to; the code behind them is this
project's own, calling the C functions of libdispatch. It covers what the
Swift 5.0 overlay Xcode ships as a file has and the newer API beside it.

It is compiled as the module `Dispatch` over the SDK's C headers:

    OVERLAY_TARGET=x86_64-apple-macos15.0 Scripts/build-overlay.sh Dispatch <output directory>

which writes `libswiftDispatch.dylib`, installed as
`/usr/lib/swift/libswiftDispatch.dylib`. It builds for macOS (x86_64 and
arm64), iOS and the iOS simulator.

How it works:

- The headers leave some C functions and data out of Swift, because they
  point to this API instead. Those functions are declared with
  `@_silgen_name`, and the library's data (the main queue, the concurrent
  attribute, the source types, the empty data and the data destructors) is
  reached through its symbols' addresses.
- Work items, and blocks with a quality of service or flags, are blocks
  made with `dispatch_block_create`, which queues, groups and sources take.
- Sources are plain dispatch sources taken as the protocol of their kind
  without a conformance check.
- `Unavailable.swift` holds the C names the Swift API replaces, marked
  unavailable with the replacement they point to.

`Scripts/check-overlay.sh` compares its symbols with the SDK's
`libswiftDispatch.tbd`. What it still lacks:

- the initializing entry points (`fc`) of the convenience initializers on
  `DispatchQueue`, `DispatchSerialQueue`, `DispatchConcurrentQueue`,
  `DispatchWorkloop` and `DispatchIO`, which only a subclass's initializer
  calls (these classes can't be subclassed in Swift); the allocating ones
  programs call are there;
- `DispatchSource.makeExclavesNotificationSource`, which the SDK does not
  declare for use.
