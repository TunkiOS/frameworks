import Foundation
import CoreGraphics
import AVFoundation
import CoreImage
#if !targetEnvironment(macCatalyst)
import GLKit
#endif
import SpriteKitPrivate
import SpriteGraph
#if canImport(AppKit) && !targetEnvironment(macCatalyst)
import AppKit
#else
import UIKit
#endif

@objc @implementation @MainActor
extension SKReachConstraints {
    @nonobjc final fileprivate var lowerLimit: CGFloat = 0
    @nonobjc final fileprivate var upperLimit: CGFloat = 2 * CGFloat.pi
    @nonobjc final fileprivate var watchers: [SKWeakReference<SKNode>] = []
    var lowerAngleLimit: CGFloat { get { lowerLimit } set { lowerLimit = newValue; publish() } }
    var upperAngleLimit: CGFloat { get { upperLimit } set { upperLimit = newValue; publish() } }
    @objc(initWithLowerAngleLimit:upperAngleLimit:) init(lowerAngleLimit: CGFloat, upperAngleLimit: CGFloat) {
        super.init()
        lowerLimit = lowerAngleLimit
        upperLimit = upperAngleLimit
    }
    @objc(init) public required override init() { super.init() }
    /// Reads the limits from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        lowerLimit = CGFloat(coder.decodeDouble(forKey: "_lowerAngleLimit"))
        upperLimit = CGFloat(coder.decodeDouble(forKey: "_upperAngleLimit"))
    }
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }
    /// Writes the limits.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(Double(lowerLimit), forKey: "_lowerAngleLimit")
        coder.encode(Double(upperLimit), forKey: "_upperAngleLimit")
    }
}

@MainActor extension SKReachConstraints {
    /// The limits as the engine's nodes take them.
    @nonobjc final var engineLimits: ReachConstraints {
        ReachConstraints(lowerAngleLimit: Float(lowerLimit), upperAngleLimit: Float(upperLimit))
    }

    /// Passes later changes of the limits on to `node`.
    @nonobjc final func watch(_ node: SKNode) {
        watchers.removeAll { $0.value == nil }
        if !watchers.contains(where: { $0.value === node }) { watchers.append(SKWeakReference(node)) }
    }

    /// Updates the nodes that use these limits.
    @nonobjc fileprivate func publish() {
        for node in watchers.compactMap(\.value) where node.linkedReachConstraints === self {
            node.engineNode.reachConstraints = engineLimits
        }
    }
}
