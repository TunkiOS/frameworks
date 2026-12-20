# Metal

## Behavioral specification

Use the public SDK declarations for [Metal](https://developer.apple.com/documentation/metal) and the TunkiPlatform Metal extension. A device factory returns a retained Objective-C object, or nil if the platform cannot initialize one. A device binds one operations table for its lifetime. Child objects retain their parent device. Creation transfers one handle to the wrapper. A failed allocation returns nil. A shared buffer exposes exactly its byte length and CPU address. Library creation reads the bundle's default.metallib and looks up functions by name.

Queues create command buffers. A command buffer records commands against its own device only. The encoder transfers ownership on endEncoding and releases an unfinished handle on destruction. Completion handlers keep the command buffer alive until the provider calls back. Failed submissions report error status 5 without retry. Render descriptors copy Metal enum values into fixed-width PAL fields. Index offsets are bytes. Only a successfully completed frame may present.

## Building and tests

Set TKP_ROOT to the tunki-platform source directory and TKP_LIB to the build directory containing libTunkiPlatform.dylib. Run ./build.sh to produce build/Metal.framework, then Tests/run.sh. The framework uses the system install name and requires the PAL on the runtime search path. The test compiles an Objective-C client against SDK declarations and uses a deterministic PAL fixture. It prefixes the descriptor class names only in the fixture to prevent collisions with Apple's loaded classes. It checks handle cleanup, buffer bounds, render and blit encoding, submission errors, callbacks and presentation. For a staged install use CMake 3.25 or later with Ninja and a Darwin toolchain. The Swift compiler and PAL must target the same architecture.

```sh
cmake -S . -B build/cmake -G Ninja
cmake --build build/cmake
ctest --test-dir build/cmake --output-on-failure
cmake --install build/cmake --prefix "$PWD/build/stage"
```

The staged bundle belongs in a target runtime image. Do not replace the host system framework. The standalone CMake build does not modify the distribution packaging.

## Compatibility limits

Exported C entry points are MTLCreateSystemDefaultDevice and MTLCopyAllDevices. Exported Objective-C classes are MTLVertexDescriptor, MTLDepthStencilDescriptor, MTLTextureDescriptor, MTLRenderPassDescriptor and MTLRenderPipelineDescriptor, each with partial selector coverage. The SDK overlay check covers Swift names only. All other Metal C functions, constants, classes and Swift overlay APIs remain missing. The wrapper objects do not yet declare full Metal protocol conformance. Compute, argument buffers, heaps, shader compilation from source, advanced render state, complete texture transfers, events, counters and ray tracing are outside the implemented subset. Only precompiled default libraries are handled. Texture transfers currently cover 2D images. The host still needs compatible MetalKit and QuartzCore implementations. A full application launch with this framework remains unverified.
