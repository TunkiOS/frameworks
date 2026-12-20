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
extension SKTextureAtlas {
    @objc(atlasNamed:) convenience init(named name: String) { self.init() }
    @objc(atlasWithDictionary:) convenience init(dictionary properties: [String : Any]) { self.init() }
    @objc(textureNamed:) func textureNamed(_ name: String) -> SKTexture { SKTexture() }
    @objc(preloadTextureAtlases:withCompletionHandler:) class func preloadTextureAtlases(_ textureAtlases: [SKTextureAtlas], withCompletionHandler completionHandler: @escaping @Sendable () -> Void) { completionHandler() }
    @objc(preloadTextureAtlasesNamed:withCompletionHandler:) class func preloadTextureAtlasesNamed(_ atlasNames: [String], withCompletionHandler completionHandler: @escaping @Sendable ((any Error)?, [SKTextureAtlas]) -> Void) {}
    @objc(preloadWithCompletionHandler:) func preload(completionHandler: @escaping @Sendable () -> Void) { completionHandler() }
    var textureNames: [String] { [] }
    @objc(init) public required override init() { super.init() }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init() }
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {}
}
