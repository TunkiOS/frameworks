# AttributeGraph

The attribute graph SwiftUI is built on: attributes, rules, graphs and
subgraphs, and the update and invalidation of attributes' values. It is a
vendored copy of [Compute](https://github.com/OpenSwiftUIProject/Compute)
(MIT, see `LICENSE`) at
[`41ecaef`](https://github.com/OpenSwiftUIProject/Compute/commit/41ecaef85f8bd3f73c3ee42a253cc603fd8df0fe),
under the names Apple's AttributeGraph uses, and is linked into
SwiftUICore.framework, which SwiftUI re-exports. (The system has it in a
private framework of its own, under SwiftUICore.)

- `Sources/AttributeGraph`: the Swift module.
- `Sources/AttributeGraphCxx`: the graph itself, in C++.
- `Sources/AttributeGraphCxxSwiftSupport`, `Sources/Platform`,
  `Sources/Utilities`: its support code.
- `Sources/AttributeGraph/Shims`: what SwiftUI calls on top of the graph,
  from [OpenAttributeGraph](https://github.com/OpenSwiftUIProject/OpenAttributeGraph)'s
  shims (MIT, see `LICENSE.shims`) at
  [`d4d2376`](https://github.com/OpenSwiftUIProject/OpenAttributeGraph/commit/d4d237676e48356b292eb5b15936d4d7de4198c2):
  the Compute adapter and the debugging helpers.

Changes from Compute:

- The module is `AttributeGraph`, its C++ target `AttributeGraphCxx`, and
  the C names take `AG` in place of `IAG` (`AGGraphCreate`,
  `AGAttributeInfo`), as Apple's AttributeGraph's do.
- The shims are part of the module, built for Compute alone: their adapters
  for other graphs are removed.
- Tests and test support are left out.

`Scripts/build-swiftui.sh` fetches what the sources use under other
licenses from the same commit, into paths `.gitignore` lists: the
`SwiftBridging.h`, `CFRuntime.h` and `AGTargetConditionals.h` headers
(Apache 2.0, renamed as above) and Swift's runtime headers
(`Submodules/swift-runtime-headers`).

`Stubs/libswiftDemangle.tbd` lists the exports of Swift's
`libswiftDemangle.dylib` that the graph calls. The iOS SDK doesn't ship
this library, but the Swift runtime directory does.

`Frameworks/SwiftUI/Package.swift` builds it with the rest of the stack.
