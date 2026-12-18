# _SpriteKit_SwiftUI

The Swift overlay of `_SpriteKit_SwiftUI`, the module SpriteKit and SwiftUI
cross-import when a file imports both. It provides `SpriteView`, the SwiftUI
view that presents an `SKScene`, with its `Options` and `DebugOptions` option
sets and its initializers. Its declarations are the module's public API and
binary interface, which programs built against the SDK link to; the code
behind them is this project's own.

It is compiled as the module `_SpriteKit_SwiftUI` over `SwiftUI`, `SpriteKit`
and `UIKit`:

    OVERLAY_TARGET=arm64-apple-ios18.0 Scripts/build-overlay.sh _SpriteKit_SwiftUI <output directory>

which writes `libswift_SpriteKit_SwiftUI.dylib`. The module has no
Objective-C declarations; `include/` holds an empty module map that gives the
build script the underlying module it expects.

How it works:

- `SpriteView` wraps a `SKView` in a `UIViewRepresentable`. At each update
  it copies the view's options, debug options, frame rate and pause state to
  the `SKView`, and presents the scene when it changes (with the transition,
  if one was given and a scene is already showing).
- `shouldRender` is called from the `SKView` delegate before each frame.

Platforms: it builds for iOS and the iOS simulator. It does not build for
macOS, because the view is written over UIKit (`UIViewRepresentable`).

The SDK ships no `.swiftinterface` or `.tbd` for this module, so the
declarations were written from the public API, and `Scripts/check-overlay.sh`
has nothing to compare the exported symbols with.
