# OpenGLES

[OpenGL ES](https://developer.apple.com/documentation/opengles) for iOS programs: contexts, and the 444 functions of versions 1.1, 2.0
and 3.0 with Apple's extensions. It draws with an implementation of [EGL](https://registry.khronos.org/EGL) that the system has.

## Layout

- `include/OpenGLES`: the declarations the SDK fixes.
- `Private/Sources/OpenGLESPrivate`: PVRTC textures, names of functions, shaders, and when frames are shown. It builds on Linux.
- `Sources/Engine.m`: finds the engine, and gives each thread its context.
- `Sources/Functions.m`: the functions that go straight on to the engine. `Sources/Fitted.m` has those that need more.
- `Sources/Context.m`: `EAGLContext`, `EAGLSharegroup` and drawables.

## Behavior

- The engine is the library that `TKP_EGL_LIBRARY` names, or else `libEGL.dylib` or `libEGL.so.1`. Without one, contexts are nil, as on
  a device that lacks the version. A call without a context does nothing.
- A context can be current on more than one thread, and moves to the one that calls. A thread that has it and makes no calls for a
  second keeps it, and the other's calls are left out meanwhile. The main thread gives it up whenever it waits for events.
- PVRTC textures are decoded to RGBA. The decoder gives the same pixels as an Apple M4 does through Metal, on macOS 27.0.
- `glResolveMultisampleFramebufferAPPLE` and its companion are made of OpenGL ES 3's functions.
- Shaders lose text after `#endif` and `#else`, and `#extension` goes to their top: stricter compilers refuse both, and so
  does Apple's on macOS 27.0.
- A renderbuffer is shown as an image in its layer, which is read back from the engine for each frame.

## Not known, or different

- The SDK has no OpenGLES for Mac Catalyst, but macOS 27.0 has Apple's. The constants, contexts, sharegroups and the storage of drawables
  were compared with it through the public API, and one part of the test passes when it is linked to it. The functions weren't compared
  one by one, and nothing with a device.
- `presentRenderbuffer:` returns false when there is nothing to show. Apple's returns true, and leaves an OpenGL error.
- `texImageIOSurface:…` copies the surface. On iOS both share their memory.
- `multiThreaded` and the retained backing have no effect.
- Exports that no public header declares are missing.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh OpenGLES
swift test --filter OpenGLESPrivateTests
# Over a real engine, after the first command:
TKP_EGL_LIBRARY=<path>/libEGL.dylib .build/framework-tests/OpenGLESTests
FRAMEWORK_TARGET=arm64-apple-ios18.0 Scripts/build-implemented-framework.sh OpenGLES .build/ios
```
