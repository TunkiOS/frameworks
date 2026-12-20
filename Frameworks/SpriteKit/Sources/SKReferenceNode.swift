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
    @nonobjc final fileprivate var referenceURL: NSURL?
    @nonobjc final fileprivate var isResolved = false
    /// Makes a node holding the content of the scene file at the URL.
    @objc(initWithURL:) init(url: URL?) {
        super.init()
        referenceURL = url as NSURL?
        resolve()
    }
    /// Makes a node holding the content of a scene file from the app's resources.
    @objc(initWithFileNamed:) init(fileNamed fileName: String?) {
        super.init()
        referenceURL = fileName.flatMap { SKSceneArchiveLoader.url(forFileNamed: $0) } as NSURL?
        resolve()
    }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }
    @objc(referenceNodeWithFileNamed:) convenience init(fileNamed fileName: String) { self.init(fileNamed: Optional(fileName)) }
    @objc(referenceNodeWithURL:) convenience init(url referenceURL: URL) { self.init(url: Optional(referenceURL)) }
    /// Called with the loaded content, for subclasses to override.
    @objc(didLoadReferenceNode:) func didLoad(_ node: SKNode?) {}
    /// Loads the referenced file's content as a child, once.
    @objc(resolveReferenceNode) func resolve() {
        guard !isResolved, let url = referenceURL as URL? else { return }
        isResolved = true
        guard let loaded = try? SKSceneArchiveLoader.load(contentsOf: url, as: nil) else { return }
        // A scene file's root is a scene; as a reference its contents hang from a plain node.
        let content: SKNode
        if let scene = loaded as? SKScene {
            content = SKNode()
            content.name = scene.name
            let held = scene.children
            for child in held {
                child.removeFromParent()
                content.addChild(child)
            }
            content.keepAlive(held)
        } else {
            content = loaded
        }
        addChild(content)
        keepAlive([content])
        didLoad(content)
    }
    @objc(init) public required override init() { super.init() }
}
