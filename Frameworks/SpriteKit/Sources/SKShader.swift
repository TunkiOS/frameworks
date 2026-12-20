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
extension SKShader {
    @objc(initWithSource:) init(source: String) { super.init() }
    @objc(initWithSource:uniforms:) init(source: String, uniforms: [SKUniform]) { super.init() }
    @objc(shaderWithFileNamed:) convenience init(fileNamed name: String) { self.init() }
    var source: String? = nil
    var uniforms: [SKUniform] = []
    @objc(addUniform:) func addUniform(_ uniform: SKUniform) {}
    @objc(uniformNamed:) func uniformNamed(_ name: String) -> SKUniform? { nil }
    @objc(removeUniformNamed:) func removeUniformNamed(_ name: String) {}
    var attributes: [SKAttribute] = []
    @objc(init) public required override init() { super.init() }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init() }
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {}
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any { self }
}
