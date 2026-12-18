# MetalKit

The Swift overlay of the `MetalKit` module: the throwing forms of
`MTKMesh.newMeshes(asset:device:)`,
`MTKModelIOVertexDescriptorFromMetalWithError` and
`MTKMetalVertexDescriptorFromModelIOWithError`, over the Objective-C calls
that report errors through an `NSError` out parameter (Swift-private in
the headers). Its declarations are the module's public API and binary
interface, which programs built against the SDK link to; the code behind
them is this project's own.

It is compiled as the module `MetalKit` over the SDK's headers:

    OVERLAY_TARGET=x86_64-apple-macos15.0 Scripts/build-overlay.sh MetalKit <output directory>

which writes `libswiftMetalKit.dylib`, installed as
`/usr/lib/swift/libswiftMetalKit.dylib`. `swiftc-flags` makes it
force-loadable (`-autolink-force-load`).

`Scripts/check-overlay.sh` compares its symbols with the SDK's
`libswiftMetalKit.tbd`: nothing is missing.
