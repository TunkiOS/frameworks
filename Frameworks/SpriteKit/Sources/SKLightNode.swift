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
extension SKLightNode {
    @nonobjc private var _isEnabled: Bool = false
    @objc(enabled) var isEnabled: Bool { @objc(isEnabled) get { _isEnabled } @objc(setEnabled:) set { _isEnabled = newValue } }
    var lightColor: SKColor = SKColor.clear
    var ambientColor: SKColor = SKColor.clear
    var shadowColor: SKColor = SKColor.clear
    var falloff: CGFloat = 0
    var categoryBitMask: UInt32 = 0
    @objc(init) public required override init() { super.init() }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }
}
