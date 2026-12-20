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
extension SKFieldNode {
    var region: SKRegion? = nil
    var strength: Float = 0
    var falloff: Float = 0
    var minimumRadius: Float = 0
    @nonobjc private var _isEnabled: Bool = false
    @objc(enabled) var isEnabled: Bool { @objc(isEnabled) get { _isEnabled } @objc(setEnabled:) set { _isEnabled = newValue } }
    @nonobjc private var _isExclusive: Bool = false
    @objc(exclusive) var isExclusive: Bool { @objc(isExclusive) get { _isExclusive } @objc(setExclusive:) set { _isExclusive = newValue } }
    var categoryBitMask: UInt32 = 0
    var direction: vector_float3 = vector_float3()
    var smoothness: Float = 0
    var animationSpeed: Float = 0
    var texture: SKTexture? = nil
    @objc(dragField) class func dragField() -> SKFieldNode { self.init() }
    @objc(vortexField) class func vortexField() -> SKFieldNode { self.init() }
    @objc(radialGravityField) class func radialGravityField() -> SKFieldNode { self.init() }
    @objc(linearGravityFieldWithVector:) class func linearGravityField(withVector direction: vector_float3) -> SKFieldNode { self.init() }
    @objc(velocityFieldWithVector:) class func velocityField(withVector direction: vector_float3) -> SKFieldNode { self.init() }
    @objc(velocityFieldWithTexture:) class func velocityField(with velocityTexture: SKTexture) -> SKFieldNode { self.init() }
    @objc(noiseFieldWithSmoothness:animationSpeed:) class func noiseField(withSmoothness smoothness: CGFloat, animationSpeed speed: CGFloat) -> SKFieldNode { self.init() }
    @objc(turbulenceFieldWithSmoothness:animationSpeed:) class func turbulenceField(withSmoothness smoothness: CGFloat, animationSpeed speed: CGFloat) -> SKFieldNode { self.init() }
    @objc(springField) class func springField() -> SKFieldNode { self.init() }
    @objc(electricField) class func electricField() -> SKFieldNode { self.init() }
    @objc(magneticField) class func magneticField() -> SKFieldNode { self.init() }
    @objc(customFieldWithEvaluationBlock:) class func customField(evaluationBlock block: @escaping SKFieldForceEvaluator) -> SKFieldNode { self.init() }
    @objc(init) public required override init() { super.init() }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }
}
