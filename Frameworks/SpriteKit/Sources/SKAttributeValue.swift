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

@objc @implementation
extension SKAttributeValue {
    @nonobjc final fileprivate var components: [Float] = [0, 0, 0, 0]
    /// The number of components of the first value given: 1 to 4, or 0 for none.
    @nonobjc final fileprivate var kind: Int = 0
    @objc(valueWithFloat:) convenience init(float value: Float) { self.init(); floatValue = value }
    @objc(valueWithVectorFloat2:) convenience init(vectorFloat2 value: vector_float2) { self.init(); vectorFloat2Value = value }
    @objc(valueWithVectorFloat3:) convenience init(vectorFloat3 value: vector_float3) { self.init(); vectorFloat3Value = value }
    @objc(valueWithVectorFloat4:) convenience init(vectorFloat4 value: vector_float4) { self.init(); vectorFloat4Value = value }
    @objc(init) public required override init() { super.init() }
    var floatValue: Float {
        get { components[0] }
        set { components[0] = newValue; adopt(1) }
    }
    var vectorFloat2Value: vector_float2 {
        get { vector_float2(components[0], components[1]) }
        set { components[0] = newValue.x; components[1] = newValue.y; adopt(2) }
    }
    var vectorFloat3Value: vector_float3 {
        get { vector_float3(components[0], components[1], components[2]) }
        set { components[0] = newValue.x; components[1] = newValue.y; components[2] = newValue.z; adopt(3) }
    }
    var vectorFloat4Value: vector_float4 {
        get { vector_float4(components[0], components[1], components[2], components[3]) }
        set { components = [newValue.x, newValue.y, newValue.z, newValue.w]; adopt(4) }
    }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init() }
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {}
}

extension SKAttributeValue {
    @nonobjc final fileprivate func adopt(_ count: Int) {
        if kind == 0 { kind = count }
    }

    /// The value in the form shaders take, or `nil` when none has been given.
    @nonobjc final var engineValue: ShaderValue? {
        switch kind {
        case 1: .float(components[0])
        case 2: .vector2(Vector2(components[0], components[1]))
        case 3: .vector3(SIMD3(components[0], components[1], components[2]))
        case 4: .vector4(SIMD4(components[0], components[1], components[2], components[3]))
        default: nil
        }
    }
}

extension Dictionary where Key == String, Value == SKAttributeValue {
    /// The values in the form shaders take, left out where none has been given.
    @nonobjc var engineValues: [String: ShaderValue] { compactMapValues { $0.engineValue } }
}
