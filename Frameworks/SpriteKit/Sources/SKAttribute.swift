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
extension SKAttribute {
    @nonobjc final fileprivate var attributeName: String = ""
    @nonobjc final fileprivate var typeCode: Int = 0
    @objc(initWithName:type:) init(name: String, type: SKAttributeType) {
        super.init()
        attributeName = name
        typeCode = type.rawValue
    }
    var name: String { attributeName }
    var type: SKAttributeType { SKAttributeType(rawValue: typeCode) ?? SKAttributeType(rawValue: 0)! }
    @objc(init) public required override init() { super.init() }
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        attributeName = (coder.decodeObject(of: NSString.self, forKey: "name") as String?) ?? ""
        typeCode = coder.decodeInteger(forKey: "type")
    }
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(attributeName, forKey: "name")
        coder.encode(typeCode, forKey: "type")
    }
}

extension SKAttribute {
    /// The shader declaration of this attribute, or `nil` for a type shaders can't take.
    /// Half-precision types are read as full floats.
    @nonobjc final func engineDeclaration() -> ShaderProgram.Declaration? {
        switch typeCode {
        case 1, 5: ShaderProgram.Declaration(name: attributeName, type: .float)
        case 2, 6: ShaderProgram.Declaration(name: attributeName, type: .vector2)
        case 3, 7: ShaderProgram.Declaration(name: attributeName, type: .vector3)
        case 4, 8: ShaderProgram.Declaration(name: attributeName, type: .vector4)
        default: nil
        }
    }
}
