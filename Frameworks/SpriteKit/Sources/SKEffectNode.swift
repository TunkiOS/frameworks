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
extension SKEffectNode {
    var filter: CIFilter? = nil
    var shouldCenterFilter: Bool = false
    var shouldEnableEffects: Bool = false
    var shouldRasterize: Bool = false
    var blendMode: SKBlendMode = SKBlendMode(rawValue: 0)!
    var shader: SKShader? = nil
    @nonobjc private var _attributeValues: [String : SKAttributeValue] = [:]
    public override var attributeValues: [String : SKAttributeValue] { get { _attributeValues } set { _attributeValues = newValue } }
    @objc(valueForAttributeNamed:) public override func value(forAttributeNamed key: String) -> SKAttributeValue? { nil }
    @objc(setValue:forAttributeNamed:) public override func setValue(_ value: SKAttributeValue, forAttribute key: String) {}
    @objc(init) public required override init() { super.init() }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }
    var warpGeometry: SKWarpGeometry?
    var subdivisionLevels: Int = 0
}
