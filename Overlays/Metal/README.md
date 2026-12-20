# Metal

The Swift overlay of the `Metal` module: the array and range forms of the
encoder, buffer, texture, residency set and function table calls (over the
Swift-private pointer-and-count and `NSRange` ones), the device's sample
positions, timestamps and mesh pipelines, `MTLLogContainer`, the async
waits of command buffers and shared events, the rasterization-rate and
tensor-extent initializers, and Metal 4's queues, encoders, compiler and
archives. Its declarations are the module's public API and binary
interface, which programs built against the SDK link to; the code behind
them is this project's own, written from the API described in the SDK's
`Metal.swiftinterface` declarations and public documentation. It replaces
the Swift 5.0 overlay Xcode ships.

It is compiled as the module `Metal` over the SDK's headers:

    OVERLAY_TARGET=x86_64-apple-macos15.0 Scripts/build-overlay.sh Metal <output directory>

which writes `libswiftMetal.dylib`, installed as
`/usr/lib/swift/libswiftMetal.dylib`. `swiftc-flags` makes it
force-loadable (`-autolink-force-load`).

Platforms: it builds for macOS (x86_64 and arm64) and for iOS devices. It
does not build for the x86_64 iOS simulator, whose SDK ships Metal headers
that declare almost none of the types the overlay extends (`MTL4Compiler`,
`MTLTensorExtents`, `MTLIOCompressionContext` and the like).

How it differs from a plain forwarding of the Objective-C methods:

- `MTLCommandBuffer.scheduled()` and `completed()` wait for the buffer with
  `waitUntilScheduled`/`waitUntilCompleted` on a thread of their own; the
  interface's inlinable code on macOS 26 and later sends Metal's private
  `__waitUntil...Async:` messages instead, which `__MTLObjCProxy` declares
  as the interface does.
- `MTLSharedEvent.valueSignaled(_:)` listens with a listener of its own
  rather than the shared one of macOS 26.
- The Metal 4 compiler's async calls wrap the completion-handler forms.

`Scripts/check-overlay.sh` compares its symbols with the Swift 5.0 overlay
and the SDK's `libswiftMetal.tbd`. What it still lacks are the
initializing entry points (`fc`) of the convenience initializers on
Objective-C classes, which Swift doesn't emit for them (only a subclass's
initializer would call one); the allocating ones programs call are there:

- `MTLTensorExtents.init(_:)`
- `MTLRasterizationRateLayerDescriptor.init(horizontal:vertical:)`
- `MTLRasterizationRateMapDescriptor.init(screenSize:label:)`,
  `init(screenSize:layer:label:)` and `init(screenSize:layers:label:)`
