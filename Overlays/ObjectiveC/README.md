# ObjectiveC

The Swift overlay of the `ObjectiveC` module: `ObjCBool`, `Selector`,
`NSZone`, `NSObject`'s equality, hashing and C variadic encoding,
autorelease pools and `objc_enumerateClasses`. Its declarations are the
module's public API and binary interface, which programs built against the
SDK link to; the code behind them is this project's own, written from the
public API of the macOS SDK's `ObjectiveC` module. It covers what the Swift
5.0 overlay Xcode ships as a file has, and the newer API beside it.

It is compiled as the module `ObjectiveC` over the SDK's headers:

    OVERLAY_TARGET=x86_64-apple-macos15.0 Scripts/build-overlay.sh ObjectiveC <output directory>

which writes `libswiftObjectiveC.dylib`. It builds for macOS (x86_64 and
arm64), iOS and the iOS simulator.

`Scripts/check-overlay.sh` compares its symbols with the SDK's
`libswiftObjectiveC.tbd`. What it still lacks:

- the accessors and property descriptor of `ObjCBool._value` as a `Bool`,
  which the `.tbd` lists for its arm64e slices: `BOOL` is a `bool` there
  and a `signed char` on Intel, where `_value` is an `Int8` (as this
  overlay lays it out, from the platform it is built for).

`objc_enumerateClasses` is made from the runtime's class list
(`objc_copyClassList`, `class_getImageName`, `class_conformsToProtocol`,
`class_getSuperclass`) rather than the C function of the same name. A
`.image` handle is matched by opening each class's image again with
`RTLD_NOLOAD`; a `.machHeader` by its path from `dladdr`.
