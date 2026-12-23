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
extension SKShader {
    /// The engine's shader, which draws read from; its uniforms and attributes follow this one's.
    @nonobjc final var engineShader: SpriteGraph.Shader = MainActor.assumeIsolated { SpriteGraph.Shader(source: "") }
    @nonobjc final fileprivate var uniformList: [SKUniform] = []
    @nonobjc final fileprivate var attributeList: [SKAttribute] = []
    /// The file the source was read from, if any.
    @nonobjc final fileprivate var fileName: String? = nil
    /// Whether the source file named could not be found, so that `source` reads as nothing.
    @nonobjc final fileprivate var sourceIsMissing: Bool = false
    @objc(initWithSource:) init(source: String) {
        super.init()
        setSource(source)
    }
    @objc(initWithSource:uniforms:) init(source: String, uniforms: [SKUniform]) {
        super.init()
        setSource(source)
        self.uniforms = uniforms
    }
    @objc(shaderWithFileNamed:) convenience init(fileNamed name: String) {
        self.init()
        configure(fileNamed: name)
    }
    var source: String? {
        get { sourceIsMissing ? nil : currentSource }
        set { sourceIsMissing = false; setSource(newValue ?? "") }
    }
    var uniforms: [SKUniform] {
        get { uniformList }
        set {
            uniformList = []
            for uniform in newValue { addUniform(uniform) }
        }
    }
    @objc(addUniform:) func addUniform(_ uniform: SKUniform) {
        if let index = uniformList.firstIndex(where: { $0.name == uniform.name }) {
            NSLog("Error: Duplicate uniform: %@", uniform.name)
            uniformList[index] = uniform
        } else {
            uniformList.append(uniform)
        }
        syncUniforms()
    }
    @objc(uniformNamed:) func uniformNamed(_ name: String) -> SKUniform? { uniformList.first { $0.name == name } }
    @objc(removeUniformNamed:) func removeUniformNamed(_ name: String) {
        uniformList.removeAll { $0.name == name }
        syncUniforms()
    }
    var attributes: [SKAttribute] {
        get { attributeList }
        set {
            attributeList = newValue
            let declarations = newValue.compactMap { $0.engineDeclaration() }
            MainActor.assumeIsolated { engineShader.attributes = declarations }
        }
    }
    @objc(init) public required override init() { super.init() }
    /// Reads the source, the uniforms and the attributes.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        source = coder.string("_source")
        uniforms = coder.objects(of: SKUniform.self, forKey: "_uniforms")
        attributes = coder.objects(of: SKAttribute.self, forKey: "_attributes")
        fileName = coder.string("_fileName")
    }
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }
    /// Writes the source, the uniforms and the attributes.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(source, forKey: "_source")
        coder.encode(uniformList as NSArray, forKey: "_uniforms")
        coder.encode(attributeList as NSArray, forKey: "_attributes")
        coder.encode(fileName, forKey: "_fileName")
        coder.encode(false, forKey: "_isCapture")
    }
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any {
        let result = SKShader(source: currentSource, uniforms: uniformList.map { $0.copy() as! SKUniform })
        result.attributes = attributeList
        return result
    }
}

extension SKShader {
    /// Reads the source from a fragment shader file in the main bundle.
    @objc(sk_configureWithFileNamed:) final func configure(fileNamed name: String) {
        fileName = name
        let base = (name as NSString).deletingPathExtension
        let kind = (name as NSString).pathExtension
        let path = Bundle.main.path(forResource: base, ofType: kind.isEmpty ? "fsh" : kind)
        if let path, let text = try? String(contentsOfFile: path, encoding: .utf8) {
            setSource(text)
        } else {
            NSLog("SKShader: failed to load file named: '%@'.", name)
            setSource("")
            sourceIsMissing = true
        }
    }

    /// Gives the engine's shader the engine uniforms of this one's uniforms.
    @nonobjc final fileprivate func syncUniforms() {
        let engineUniforms = uniformList.map { $0.engineUniform }
        MainActor.assumeIsolated { engineShader.uniforms = engineUniforms }
    }

    /// The source text the engine's shader holds.
    @nonobjc final fileprivate var currentSource: String { MainActor.assumeIsolated { engineShader.source } }

    @nonobjc final fileprivate func setSource(_ text: String) {
        MainActor.assumeIsolated { engineShader.source = text }
    }
}
