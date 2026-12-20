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
extension SKUniform {
    var name: String { "" }
    var uniformType: SKUniformType { SKUniformType(rawValue: 0)! }
    var textureValue: SKTexture? = nil
    var floatValue: Float = 0
    var vectorFloat2Value: vector_float2 = vector_float2()
    var vectorFloat3Value: vector_float3 = vector_float3()
    var vectorFloat4Value: vector_float4 = vector_float4()
    var matrixFloat2x2Value: matrix_float2x2 = matrix_float2x2()
    var matrixFloat3x3Value: matrix_float3x3 = matrix_float3x3()
    var matrixFloat4x4Value: matrix_float4x4 = matrix_float4x4()
    @objc(initWithName:) init(name: String) { super.init() }
    @objc(initWithName:texture:) init(name: String, texture: SKTexture?) { super.init() }
    @objc(initWithName:float:) init(name: String, float value: Float) { super.init() }
    @objc(initWithName:vectorFloat2:) init(name: String, vectorFloat2 value: vector_float2) { super.init() }
    @objc(initWithName:vectorFloat3:) init(name: String, vectorFloat3 value: vector_float3) { super.init() }
    @objc(initWithName:vectorFloat4:) init(name: String, vectorFloat4 value: vector_float4) { super.init() }
    @objc(initWithName:matrixFloat2x2:) init(name: String, matrixFloat2x2 value: matrix_float2x2) { super.init() }
    @objc(initWithName:matrixFloat3x3:) init(name: String, matrixFloat3x3 value: matrix_float3x3) { super.init() }
    @objc(initWithName:matrixFloat4x4:) init(name: String, matrixFloat4x4 value: matrix_float4x4) { super.init() }
    @objc(init) public required override init() { super.init() }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init() }
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {}
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any { self }
#if !targetEnvironment(macCatalyst)
    var floatVector2Value: GLKVector2 = GLKVector2()
    var floatVector3Value: GLKVector3 = GLKVector3()
    var floatVector4Value: GLKVector4 = GLKVector4()
    var floatMatrix2Value: GLKMatrix2 = GLKMatrix2()
    var floatMatrix3Value: GLKMatrix3 = GLKMatrix3()
    var floatMatrix4Value: GLKMatrix4 = GLKMatrix4()
    @objc(initWithName:floatVector2:) init(name: String, float value: GLKVector2) { super.init() }
    @objc(initWithName:floatVector3:) init(name: String, float value: GLKVector3) { super.init() }
    @objc(initWithName:floatVector4:) init(name: String, float value: GLKVector4) { super.init() }
    @objc(initWithName:floatMatrix2:) init(name: String, float value: GLKMatrix2) { super.init() }
    @objc(initWithName:floatMatrix3:) init(name: String, float value: GLKMatrix3) { super.init() }
    @objc(initWithName:floatMatrix4:) init(name: String, float value: GLKMatrix4) { super.init() }
#endif
}
