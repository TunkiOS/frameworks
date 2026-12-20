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
extension SKAttributeValue {
    @objc(valueWithFloat:) convenience init(float value: Float) { self.init() }
    @objc(valueWithVectorFloat2:) convenience init(vectorFloat2 value: vector_float2) { self.init() }
    @objc(valueWithVectorFloat3:) convenience init(vectorFloat3 value: vector_float3) { self.init() }
    @objc(valueWithVectorFloat4:) convenience init(vectorFloat4 value: vector_float4) { self.init() }
    @objc(init) public required override init() { super.init() }
    var floatValue: Float = 0
    var vectorFloat2Value: vector_float2 = vector_float2()
    var vectorFloat3Value: vector_float3 = vector_float3()
    var vectorFloat4Value: vector_float4 = vector_float4()
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init() }
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {}
}
