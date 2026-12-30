# RealityFoundation

The `RealityFoundation` framework, the core of RealityKit (entities,
components, meshes, materials, animation, physics). The framework is written
in Swift alone and has no C interface.

`Sources/Declarations.swift` was generated from the SDK's module interface by
`Scripts/stub-interface.py` and is now maintained by hand: it keeps the
module's declarations (its binary interface), each with a placeholder body
that stops the program until the behavior is written. Hand changes to the
generated output:

- three types (`LightmapComponent.FinalShadedColorBakeMaterial`,
  `CustomMaterial.GeometryModifier`, `CustomMaterial.SurfaceShader`) gain the
  protocol members the interface leaves out;
- `Scene.ancestorSpace` returns an empty value of its opaque type;
- `IOSurfaceRef` is named without the module the interface gives it, CoreGraphics: this repository's headers declare it
  in IOSurface;
- the `ShaderGraph` import and the three members that use its type are left
  out, because that module is an internal part of RealityKit that this build
  cannot import yet.

Build it with:

    FRAMEWORK_TARGET=arm64-apple-macos27.0 Scripts/build-implemented-framework.sh RealityFoundation <output directory>

Its `swiftc-flags` turn off the check of the module interface the build
writes: the compiler prints some attributes of the generated declarations
twice there, and then rejects them.

`Scripts/check-overlay.sh` against the SDK's stub reports about 10,000 of its
28,333 Swift symbols missing: members the interface does not list, and the
`ShaderGraph` ones.
