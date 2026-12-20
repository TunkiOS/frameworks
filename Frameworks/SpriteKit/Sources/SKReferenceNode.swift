import Foundation
import CoreGraphics
import AVFoundation
import CoreImage
#if !targetEnvironment(macCatalyst)
import GLKit
#endif
import SpriteKitPrivate
#if canImport(AppKit) && !targetEnvironment(macCatalyst)
import AppKit
#else
import UIKit
#endif

@objc @implementation
extension SKReferenceNode {
    @objc(initWithURL:) init(url: URL?) { super.init() }
    @objc(initWithFileNamed:) init(fileNamed fileName: String?) { super.init() }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }
    @objc(referenceNodeWithFileNamed:) convenience init(fileNamed fileName: String) { self.init() }
    @objc(referenceNodeWithURL:) convenience init(url referenceURL: URL) { self.init() }
    @objc(didLoadReferenceNode:) func didLoad(_ node: SKNode?) {}
    @objc(resolveReferenceNode) func resolve() {}
    @objc(init) public required override init() { super.init() }
}
