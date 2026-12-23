import Foundation
import CoreGraphics
import AVFoundation
import CoreImage
#if !targetEnvironment(macCatalyst)
import GLKit
#endif
import SpriteKitPrivate
import SpriteCore
import SpriteGraph
import simd
#if canImport(AppKit) && !targetEnvironment(macCatalyst)
import AppKit
#else
import UIKit
#endif

/// The engine's effect filter for a Core Image filter, or `nil` for one the engine has no
/// counterpart of. Only the filter's values when this is called are taken.
func engineEffectFilter(_ filter: CIFilter?) -> EffectFilter? {
    guard let filter else { return nil }
    func number(_ key: String) -> Float? { (filter.value(forKey: key) as? NSNumber)?.floatValue }
    func vector(_ key: String, _ fallback: SIMD4<Float>) -> SIMD4<Float> {
        guard let value = filter.value(forKey: key) as? CIVector else { return fallback }
        return SIMD4(Float(value.x), Float(value.y), Float(value.z), Float(value.w))
    }
    switch filter.name {
    case "CIGaussianBlur": return .gaussianBlur(radius: number("inputRadius") ?? 10)
    case "CIColorControls":
        return .colorControls(saturation: number("inputSaturation") ?? 1, brightness: number("inputBrightness") ?? 0, contrast: number("inputContrast") ?? 1)
    case "CIColorInvert": return .colorInvert
    case "CIExposureAdjust": return .exposureAdjust(ev: number("inputEV") ?? 0)
    case "CIGammaAdjust": return .gammaAdjust(power: number("inputPower") ?? 1)
    case "CIColorMatrix":
        return .colorMatrix(red: vector("inputRVector", [1, 0, 0, 0]), green: vector("inputGVector", [0, 1, 0, 0]),
                            blue: vector("inputBVector", [0, 0, 1, 0]), alpha: vector("inputAVector", [0, 0, 0, 1]),
                            bias: vector("inputBiasVector", .zero))
    default: return nil
    }
}

@objc @implementation
extension SKEffectNode {
    @nonobjc final fileprivate var effect: SpriteGraph.EffectNode { engineNode as! SpriteGraph.EffectNode }
    @nonobjc final fileprivate var filterReference: CIFilter?
    @nonobjc final fileprivate var blendModeValue: Int = 0
    @nonobjc final fileprivate var shaderReference: SKShader?
    @nonobjc final fileprivate var warpReference: SKWarpGeometry?
    var filter: CIFilter? {
        get { filterReference }
        set { filterReference = newValue; effect.filter = engineEffectFilter(newValue) }
    }
    /// Whether the filter is centered on the node's contents. Measured against the system with blur, distortion and vignette filters, a node draws the same either way, so the value is only kept.
    var shouldCenterFilter: Bool { get { effect.shouldCenterFilter } set { effect.shouldCenterFilter = newValue } }
    var shouldEnableEffects: Bool { get { effect.shouldEnableEffects } set { effect.shouldEnableEffects = newValue } }
    var shouldRasterize: Bool { get { effect.shouldRasterize } set { effect.shouldRasterize = newValue } }
    var blendMode: SKBlendMode {
        get { SKBlendMode(rawValue: blendModeValue) ?? SKBlendMode(rawValue: 0)! }
        set { blendModeValue = newValue.rawValue; effect.blendMode = engineBlendMode(newValue.rawValue) }
    }
    var shader: SKShader? {
        get { shaderReference }
        set { shaderReference = newValue; effect.shader = newValue?.engineShader }
    }
    @nonobjc private var _attributeValues: [String : SKAttributeValue] = [:]
    public override var attributeValues: [String : SKAttributeValue] {
        get { _attributeValues }
        set { _attributeValues = newValue; effect.attributeValues = newValue.engineValues }
    }
    @objc(init) public required override init() {
        super.init()
        install()
    }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }
    var warpGeometry: SKWarpGeometry? {
        get { warpReference }
        set { warpReference = newValue; effect.warpGeometry = (newValue as? SKWarpGeometryGrid)?.engineGrid }
    }
    var subdivisionLevels: Int { get { effect.subdivisionLevels } set { effect.subdivisionLevels = max(newValue, 0) } }
}

extension SKEffectNode {
    /// Replaces the engine node with an effect node.
    @nonobjc final fileprivate func install() {
        let node = SpriteGraph.EffectNode()
        node.retainedOwner = self
        engineNode = node
    }
}

extension SKEffectNode {
    @objc(sk_installEngineNode) override func installEngineNode() { install() }
}
