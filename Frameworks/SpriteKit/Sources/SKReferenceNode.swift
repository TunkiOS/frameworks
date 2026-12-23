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
    /// The name the file was given by, if any.
    @nonobjc final fileprivate var referenceName: String?
    @nonobjc final fileprivate var isResolved = false
    /// The node that holds what the file gave.
    @nonobjc final fileprivate var content: SKNode?
    /// Makes a node holding the content of the scene file at the URL.
    @objc(initWithURL:) init(url: URL?) {
        super.init()
        referenceURL = url as NSURL?
        resolve()
    }
    /// Makes a node holding the content of a scene file from the app's resources.
    @objc(initWithFileNamed:) init(fileNamed fileName: String?) {
        super.init()
        referenceName = fileName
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
            for child in scene.children {
                child.removeFromParent()
                content.addChild(child)
            }
        } else {
            content = loaded
        }
        self.content = content
        addChild(content)
        didLoad(content)
    }
    @objc(init) public required override init() { super.init() }
}

extension SKReferenceNode {
    /// QUIRK: an archive keeps the file's place and not the nodes that came from it, and reading the archive loads the
    /// file again. Observed on macOS 27.0 with a reference that has a child of its own; pinned by the node archive
    /// checks in Tests/ArchiveTests.swift.
    @objc(sk_archivedChildren) override var archivedChildren: [SKNode] { children.filter { $0 !== content } }

    @objc(sk_writeArchive:) override func writeArchive(_ coder: NSCoder) {
        super.writeArchive(coder)
        coder.encode(referenceName == nil ? referenceURL : nil, forKey: "_referenceURL")
        coder.encode(referenceName, forKey: "_referenceFileName")
    }

    @objc(sk_readArchive:) override func readArchive(_ coder: NSCoder) {
        super.readArchive(coder)
        referenceName = coder.string("_referenceFileName")
        referenceURL = coder.decodeObject(of: NSURL.self, forKey: "_referenceURL")
            ?? referenceName.flatMap { SKSceneArchiveLoader.url(forFileNamed: $0) } as NSURL?
        resolve()
    }
}
