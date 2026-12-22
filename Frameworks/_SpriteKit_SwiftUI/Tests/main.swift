// A client built against the SDK's SwiftUI creates SpriteView with each initializer.
import SwiftUI
import SpriteKit
import _SpriteKit_SwiftUI

@MainActor func check() {
    let scene = SKScene(size: CGSize(width: 100, height: 100))
    let a = SpriteView(scene: scene)
    let b = SpriteView(scene: scene, transition: .fade(withDuration: 1), isPaused: true, preferredFramesPerSecond: 30, options: [.allowsTransparency, .ignoresSiblingOrder])
    let c = SpriteView(scene: scene, debugOptions: [.showsFPS, .showsPhysics])
    _ = [AnyView(a), AnyView(b), AnyView(c)]
    // The system's values, which compiled programs may have kept.
    precondition([SpriteView.Options.allowsTransparency, .ignoresSiblingOrder, .shouldCullNonVisibleNodes].map(\.rawValue) == [1, 2, 4])
    precondition(SpriteView.DebugOptions([.showsFPS, .showsFields]).contains(.showsFields))
}
MainActor.assumeIsolated { check() }
