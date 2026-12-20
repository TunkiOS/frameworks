# simd

The Swift overlay of the `simd` module: the vector functions (`abs`, `min`,
`max`, `clamp`, `mix`, `step`, `smoothstep`, `dot`, `length`, `normalize`,
`reflect`, `refract`, `cross`, `project`...), the element-wise math
functions of the vector types (`sin`, `exp`, `pow`, `fma`, `isnan`...), the
matrix types' initializers, subscripts, operators, `inverse`, `determinant`
and `transpose`, the deprecated `matrix_*` functions, the `float2`...
`double4x4` aliases, and quaternions. Its declarations are the module's
public API and binary interface, which programs built against the SDK link
to; the code behind them is this project's own, written from the API the
SDK's `simd.swiftinterface` declares and from simd's C functions.

It is compiled as the module `simd` over the SDK's C headers:

    OVERLAY_TARGET=x86_64-apple-macos15.0 Scripts/build-overlay.sh simd <output directory>

which writes `libswiftsimd.dylib`, installed as
`/usr/lib/swift/libswiftsimd.dylib`. It builds for macOS (x86_64 and
arm64), iOS and the iOS simulator.

Most of the overlay is one declaration per vector or matrix type, so
`Sources/*.generated.swift` are written by `generate.py`: it reads every
declaration of the SDK's interface (signature and attributes, never the
bodies) and gives it a body of its own that calls simd's C functions
(`simd_mul`, `simd_inverse`, `simd_quaternion`, `__tg_cos`...), which the
headers define inline or libSystem exports, and a documentation comment.
Rerun it after an SDK update:

    simd/generate.py

`QuaternionLog.swift` is the quaternion logarithm, which the C headers leave
out, and `Float16.swift` the Float16 vector functions, which exist on arm64
only.

`Scripts/check-overlay.sh` compares its symbols with the SDK's
`libswiftsimd.tbd`. On arm64 nothing is missing. For x86_64 it still lacks
the 60 functions of Float16 vectors (`abs`, `min`, `max`, `ceil`, `floor`,
`trunc`, `rint`, `sqrt` of `SIMD2...SIMD32<Float16>`), which the SDK exports
only for arm64 because Swift has no Float16 on x86_64 macOS.
