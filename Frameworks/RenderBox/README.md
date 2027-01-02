# RenderBox

Paths, colors, shapes and display lists for SwiftUI, from a vendored copy
of [OpenRenderBox](https://github.com/OpenSwiftUIProject/OpenRenderBox)
(MIT, see `LICENSE`) at
[`905042e`](https://github.com/OpenSwiftUIProject/OpenRenderBox/commit/905042eddc7c86d8f0a4c7a1a14c53e8e9e495f2),
under the names Apple's RenderBox uses, and linked into
SwiftUICore.framework, which SwiftUI re-exports. (The system has it in a
private framework of its own, under SwiftUICore.)

- `Sources/RenderBox`: the Swift module.
- `Sources/RenderBoxCxx`: its C and C++ core.

Changes from OpenRenderBox:

- The module is `RenderBox`, its C target `RenderBoxCxx`, and the C names
  take `RB` in place of `ORB` (`RBPath`, `RBColor`), as Apple's RenderBox's
  do.
- Its shims are part of the module (`Sources/RenderBox/Shims`), without the
  branch that forwards to Apple's RenderBox; the code for builds without
  CoreGraphics is removed.
- Tests are left out.
- `RBAnimation` takes every kind of term, and its `activeDuration` is what
  Apple's gives for them. It has no values over time yet, and display lists
  record nothing, so an `RBDisplayListInterpolator` is over as soon as it
  starts: content that changes in an animation is replaced without one.

`Scripts/build-swiftui.sh` fetches `RBTargetConditionals.h` (Apache 2.0,
renamed as above) from the same commit, into the path `.gitignore` lists.

`Frameworks/SwiftUI/Package.swift` builds it with the rest of the stack.
