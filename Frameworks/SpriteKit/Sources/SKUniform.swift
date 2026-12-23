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
extension SKUniform {
    @nonobjc final fileprivate var uniformName: String = ""
    /// The type, which is set by the first value given and never changes after.
    @nonobjc final fileprivate var typeCode: Int = 0
    /// Every kind of value shares these components, so a vector's first component is also the float.
    @nonobjc final fileprivate var components: [Float] = [Float](repeating: 0, count: 16)
    @nonobjc final fileprivate var textureReference: SKTexture?
    /// The engine's uniform, which draws read from.
    @nonobjc final var engineUniform: ShaderUniform = MainActor.assumeIsolated { ShaderUniform(name: "", value: .float(0)) }
    var name: String { uniformName }
    var uniformType: SKUniformType { SKUniformType(rawValue: typeCode)! }
    var textureValue: SKTexture? {
        get { textureReference }
        set { textureReference = newValue; adopt(8); publish() }
    }
    var floatValue: Float {
        get { components[0] }
        set { components[0] = newValue; adopt(1); publish() }
    }
    var vectorFloat2Value: vector_float2 {
        get { vector_float2(components[0], components[1]) }
        set { put([newValue.x, newValue.y], type: 2) }
    }
    var vectorFloat3Value: vector_float3 {
        get { vector_float3(components[0], components[1], components[2]) }
        set { put([newValue.x, newValue.y, newValue.z], type: 3) }
    }
    var vectorFloat4Value: vector_float4 {
        get { vector_float4(components[0], components[1], components[2], components[3]) }
        set { put([newValue.x, newValue.y, newValue.z, newValue.w], type: 4) }
    }
    var matrixFloat2x2Value: matrix_float2x2 {
        get { matrix_float2x2(columns: (vector_float2(components[0], components[1]), vector_float2(components[2], components[3]))) }
        set { put(Self.flat(newValue), type: 5) }
    }
    var matrixFloat3x3Value: matrix_float3x3 {
        get { matrix_float3x3(columns: (vector_float3(components[0], components[1], components[2]), vector_float3(components[3], components[4], components[5]), vector_float3(components[6], components[7], components[8]))) }
        set { put(Self.flat(newValue), type: 6) }
    }
    var matrixFloat4x4Value: matrix_float4x4 {
        get { matrix_float4x4(columns: (vector_float4(components[0], components[1], components[2], components[3]), vector_float4(components[4], components[5], components[6], components[7]), vector_float4(components[8], components[9], components[10], components[11]), vector_float4(components[12], components[13], components[14], components[15]))) }
        set { put(Self.flat(newValue), type: 7) }
    }
    @objc(initWithName:) init(name: String) { super.init(); configure(name: name, type: 0) }
    @objc(initWithName:texture:) init(name: String, texture: SKTexture?) { super.init(); configure(name: name, type: 8); textureReference = texture; publish() }
    @objc(initWithName:float:) init(name: String, float value: Float) { super.init(); configure(name: name, type: 1); components[0] = value; publish() }
    @objc(initWithName:vectorFloat2:) init(name: String, vectorFloat2 value: vector_float2) { super.init(); configure(name: name, type: 2); put([value.x, value.y], type: 2) }
    @objc(initWithName:vectorFloat3:) init(name: String, vectorFloat3 value: vector_float3) { super.init(); configure(name: name, type: 3); put([value.x, value.y, value.z], type: 3) }
    @objc(initWithName:vectorFloat4:) init(name: String, vectorFloat4 value: vector_float4) { super.init(); configure(name: name, type: 4); put([value.x, value.y, value.z, value.w], type: 4) }
    @objc(initWithName:matrixFloat2x2:) init(name: String, matrixFloat2x2 value: matrix_float2x2) { super.init(); configure(name: name, type: 5); put(Self.flat(value), type: 5) }
    @objc(initWithName:matrixFloat3x3:) init(name: String, matrixFloat3x3 value: matrix_float3x3) { super.init(); configure(name: name, type: 6); put(Self.flat(value), type: 6) }
    @objc(initWithName:matrixFloat4x4:) init(name: String, matrixFloat4x4 value: matrix_float4x4) { super.init(); configure(name: name, type: 7); put(Self.flat(value), type: 7) }
    @objc(init) public required override init() { super.init(); configure(name: "", type: 0) }
    /// Reads the name, the type and the value.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        readArchive(coder)
    }
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }
    /// Writes the name, the type and the value.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) { writeArchive(coder) }
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any {
        let result = SKUniform(name: uniformName)
        result.typeCode = typeCode
        result.components = components
        result.textureReference = textureReference
        result.publish()
        return result
    }
#if !targetEnvironment(macCatalyst)
    var floatVector2Value: GLKVector2 {
        get { GLKVector2Make(components[0], components[1]) }
        set { put([newValue.x, newValue.y], type: 2) }
    }
    var floatVector3Value: GLKVector3 {
        get { GLKVector3Make(components[0], components[1], components[2]) }
        set { put([newValue.x, newValue.y, newValue.z], type: 3) }
    }
    var floatVector4Value: GLKVector4 {
        get { GLKVector4Make(components[0], components[1], components[2], components[3]) }
        set { put([newValue.x, newValue.y, newValue.z, newValue.w], type: 4) }
    }
    var floatMatrix2Value: GLKMatrix2 {
        get { GLKMatrix2(m: (components[0], components[1], components[2], components[3])) }
        set { put([newValue.m00, newValue.m01, newValue.m10, newValue.m11], type: 5) }
    }
    var floatMatrix3Value: GLKMatrix3 {
        get { GLKMatrix3Make(components[0], components[1], components[2], components[3], components[4], components[5], components[6], components[7], components[8]) }
        set { put([newValue.m00, newValue.m01, newValue.m02, newValue.m10, newValue.m11, newValue.m12, newValue.m20, newValue.m21, newValue.m22], type: 6) }
    }
    var floatMatrix4Value: GLKMatrix4 {
        get { GLKMatrix4Make(components[0], components[1], components[2], components[3], components[4], components[5], components[6], components[7], components[8], components[9], components[10], components[11], components[12], components[13], components[14], components[15]) }
        set { put([newValue.m00, newValue.m01, newValue.m02, newValue.m03, newValue.m10, newValue.m11, newValue.m12, newValue.m13, newValue.m20, newValue.m21, newValue.m22, newValue.m23, newValue.m30, newValue.m31, newValue.m32, newValue.m33], type: 7) }
    }
    @objc(initWithName:floatVector2:) init(name: String, float value: GLKVector2) { super.init(); configure(name: name, type: 2); put([value.x, value.y], type: 2) }
    @objc(initWithName:floatVector3:) init(name: String, float value: GLKVector3) { super.init(); configure(name: name, type: 3); put([value.x, value.y, value.z], type: 3) }
    @objc(initWithName:floatVector4:) init(name: String, float value: GLKVector4) { super.init(); configure(name: name, type: 4); put([value.x, value.y, value.z, value.w], type: 4) }
    @objc(initWithName:floatMatrix2:) init(name: String, float value: GLKMatrix2) { super.init(); configure(name: name, type: 5); put([value.m00, value.m01, value.m10, value.m11], type: 5) }
    @objc(initWithName:floatMatrix3:) init(name: String, float value: GLKMatrix3) { super.init(); configure(name: name, type: 6); put([value.m00, value.m01, value.m02, value.m10, value.m11, value.m12, value.m20, value.m21, value.m22], type: 6) }
    @objc(initWithName:floatMatrix4:) init(name: String, float value: GLKMatrix4) { super.init(); configure(name: name, type: 7); put([value.m00, value.m01, value.m02, value.m03, value.m10, value.m11, value.m12, value.m13, value.m20, value.m21, value.m22, value.m23, value.m30, value.m31, value.m32, value.m33], type: 7) }
#endif
}

extension SKUniform {
    /// Names the uniform and fixes its type, which is none until a value is given.
    @nonobjc final fileprivate func configure(name: String, type: Int) {
        uniformName = name
        typeCode = type
        let initial = ShaderValue.zero(Self.valueType(type))
        engineUniform = MainActor.assumeIsolated { ShaderUniform(name: name, value: initial) }
    }

    /// Takes the type of the first value given.
    @nonobjc final fileprivate func adopt(_ type: Int) {
        if typeCode == 0 { typeCode = type }
    }

    /// Stores the leading components and takes the type if there is none yet.
    @nonobjc final fileprivate func put(_ values: [Float], type: Int) {
        for (index, element) in values.enumerated() where index < components.count { components[index] = element }
        adopt(type)
        publish()
    }

    @nonobjc fileprivate static func flat(_ matrix: matrix_float2x2) -> [Float] {
        [matrix.columns.0.x, matrix.columns.0.y, matrix.columns.1.x, matrix.columns.1.y]
    }

    @nonobjc fileprivate static func flat(_ matrix: matrix_float3x3) -> [Float] {
        let c = matrix.columns
        return [c.0.x, c.0.y, c.0.z, c.1.x, c.1.y, c.1.z, c.2.x, c.2.y, c.2.z]
    }

    @nonobjc fileprivate static func flat(_ matrix: matrix_float4x4) -> [Float] {
        let c = matrix.columns
        return [c.0.x, c.0.y, c.0.z, c.0.w, c.1.x, c.1.y, c.1.z, c.1.w, c.2.x, c.2.y, c.2.z, c.2.w, c.3.x, c.3.y, c.3.z, c.3.w]
    }

    /// Copies the uniform's value to the engine's uniform.
    @nonobjc final fileprivate func publish() {
        let value = shaderValue()
        MainActor.assumeIsolated { engineUniform.value = value }
    }

    @nonobjc fileprivate static func valueType(_ code: Int) -> ShaderValueType {
        switch code {
        case 2: .vector2
        case 3: .vector3
        case 4: .vector4
        case 5: .matrix2
        case 6: .matrix3
        case 7: .matrix4
        case 8: .texture
        default: .float
        }
    }

    /// The value in the form shaders take.
    @nonobjc final func shaderValue() -> ShaderValue {
        switch typeCode {
        case 2: return .vector2(Vector2(components[0], components[1]))
        case 3: return .vector3(SIMD3(components[0], components[1], components[2]))
        case 4: return .vector4(SIMD4(components[0], components[1], components[2], components[3]))
        case 5: return .matrix2(Array(components[0..<4]))
        case 6: return .matrix3(Array(components[0..<9]))
        case 7: return .matrix4(Array(components[0..<16]))
        case 8: return .texture(textureReference?.engineTexture ?? .none)
        default: return .float(components[0])
        }
    }
}

extension SKUniform {
    /// The keys of the types whose values are lists of numbers, with how many each has.
    @nonobjc private static let lists: [Int: (key: String, count: Int)] = [
        2: ("_floatVector2Value", 2), 3: ("_floatVector3Value", 3), 4: ("_floatVector4Value", 4),
        5: ("_floatMatrix2Value", 4), 6: ("_floatMatrix3Value", 9), 7: ("_floatMatrix4Value", 16),
    ]

    @nonobjc final func writeArchive(_ coder: NSCoder) {
        coder.encode(uniformName, forKey: "_name")
        coder.encode(typeCode, forKey: "_type")
        if typeCode == 1 { coder.encode(components[0], forKey: "_floatValue") }
        if typeCode == 8 { coder.encode(textureReference, forKey: "_textureValue") }
        if let list = Self.lists[typeCode] {
            coder.encode(components.prefix(list.count).map { NSNumber(value: $0) } as NSArray, forKey: list.key)
        }
    }

    @nonobjc final func readArchive(_ coder: NSCoder) {
        let type = coder.decodeInteger(forKey: "_type")
        configure(name: coder.string("_name") ?? "", type: (0...8).contains(type) ? type : 0)
        if typeCode == 1 { components[0] = coder.decodeFloat(forKey: "_floatValue") }
        if typeCode == 8 { textureReference = coder.decodeObject(of: SKTexture.self, forKey: "_textureValue") }
        if let list = Self.lists[typeCode] {
            let values = coder.objects(of: NSNumber.self, forKey: list.key)
            for (index, value) in values.prefix(list.count).enumerated() { components[index] = value.floatValue }
        }
        if typeCode != 0 { publish() }
    }
}
