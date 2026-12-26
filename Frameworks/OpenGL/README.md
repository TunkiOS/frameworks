# OpenGL

[OpenGL](https://developer.apple.com/documentation/opengl) for macOS programs: CGL's contexts and pixel formats, the functions of OpenGL
2.1 and 4.1 with Apple's extensions, and GLU. It draws with an implementation of [EGL](https://registry.khronos.org/EGL) that has desktop
OpenGL.

## Layout

- `include/OpenGL`: the declarations the SDK fixes.
- `Private/Sources/OpenGLPrivate`: pixel formats, parameters, matrices, quadrics, images and mipmaps, the tessellator, and NURBS. It
  builds on Linux.
- `Sources/*.swift`: CGL (`PixelFormats`, `Contexts`) and GLU (`Utility…`).
- `Sources/Engine.m`: finds the engine, and gives each thread its context.
- `Sources/Functions.m`: the functions that go straight on to the engine. `Sources/Fitted.m` has those that need more.
- `Sources/Table.m`: the table of functions in a context, which programs with `CGLMacro.h` call.
- `Sources/Surfaces.m`: textures over an `IOSurface`.
- `InternalHeaders`: what the Swift and the C have of each other.

## Behavior

- The engine is the library that `TKP_EGL_LIBRARY` names, or else `libEGL.dylib` or `libEGL.so.1`. Without one that has OpenGL,
  `CGLCreateContext` gives `kCGLBadCodeModule`. A call without a context does nothing.
- A context can be current on more than one thread, and moves to the one that calls. A thread that has it and makes no calls for a second
  keeps it, and the other's calls are left out meanwhile. The main thread gives it up whenever it waits for events.
- Contexts say that they have version 2.1 or 4.1, as on macOS, even when the engine has a later one.
- The table of a context works on that context, whichever is current.
- Whole-screen, off-screen and pixel buffer drawables fail as they do on macOS 27.0.
- Fences and purgeable objects need nothing of the engine: a test waits until it is done, and nothing is ever purged.

## Not known, or different

- Nothing shows a context's own framebuffer in a window yet. Programs can draw into framebuffer objects, and into textures over surfaces.
- `CGLTexImageIOSurface2D` copies the surface. A change shows when the texture is bound again, and what is drawn is in the surface after a
  flush. On macOS both share their memory.
- There is one renderer. On macOS a format can have more.
- `CGLCopyContext` leaves out lights, materials, fog, textures, evaluators, lists and accumulation.
- `gluScaleImage` and the mipmaps don't take `GL_BITMAP`.
- `gluTessNormal` chooses the two coordinates that are kept, and triangles can be others than macOS has. They cover the same.
- `GLU_CULLING` makes no difference in NURBS. `GLU_OUTLINE_PATCH` outlines each piece of a surface with trims, not the whole, and curved
  trims are always followed in 32 steps per piece.
- 17 entries of the table have no public function, and do nothing: NVIDIA's register combiners, compiled vertex arrays and a few more.
- The tests run over an engine that has only what they call, and without a drawable against macOS. No real engine was tried.
- Exports that no public header declares are missing.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh OpenGL
swift test --filter OpenGLPrivateTests
# Against the system's framework:
clang -DSYSTEM -fobjc-arc Frameworks/OpenGL/Tests/main.m -framework OpenGL -framework Foundation -o .build/opengl-system && .build/opengl-system
Scripts/check-scaffold.py OpenGL
```
