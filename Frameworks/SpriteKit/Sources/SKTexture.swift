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
extension SKTexture {
    @objc(textureWithImageNamed:) convenience init(imageNamed name: String) { self.init() }
    @objc(textureWithRect:inTexture:) convenience init(rect: CGRect, in texture: SKTexture) { self.init() }
    @objc(textureVectorNoiseWithSmoothness:size:) convenience init(vectorNoiseWithSmoothness smoothness: CGFloat, size: CGSize) { self.init() }
    @objc(textureNoiseWithSmoothness:size:grayscale:) convenience init(noiseWithSmoothness smoothness: CGFloat, size: CGSize, grayscale: Bool) { self.init() }
    @objc(textureWithCGImage:) convenience init(cgImage image: CGImage) { self.init() }
    @objc(textureWithData:size:) convenience init(data pixelData: Data, size: CGSize) { self.init() }
    @objc(textureWithData:size:flipped:) convenience init(data pixelData: Data, size: CGSize, flipped: Bool) { self.init() }
    @objc(textureWithData:size:rowLength:alignment:) convenience init(data pixelData: Data, size: CGSize, rowLength: UInt32, alignment: UInt32) { self.init() }
    @objc(textureByApplyingCIFilter:) func applying(_ filter: CIFilter) -> Self { self }
    @objc(textureByGeneratingNormalMap) func generatingNormalMap() -> Self { self }
    @objc(textureByGeneratingNormalMapWithSmoothness:contrast:) func generatingNormalMap(withSmoothness smoothness: CGFloat, contrast: CGFloat) -> Self { self }
    @objc(textureRect) func textureRect() -> CGRect { .zero }
    @objc(size) func size() -> CGSize { .zero }
    var filteringMode: SKTextureFilteringMode = SKTextureFilteringMode(rawValue: 0)!
    var usesMipmaps: Bool = false
    @objc(CGImage) func cgImage() -> CGImage { fatalError("not available") }
    @objc(preloadTextures:withCompletionHandler:) class func preload(_ textures: [SKTexture], withCompletionHandler completionHandler: @escaping @Sendable () -> Void) { completionHandler() }
    @objc(preloadWithCompletionHandler:) func preload(completionHandler: @escaping @Sendable () -> Void) { completionHandler() }
    @objc(init) public required override init() { super.init() }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init() }
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {}
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any { self }
#if os(macOS) && !targetEnvironment(macCatalyst)
    @objc(textureWithImage:) convenience init(image: NSImage) { self.init() }
#endif
#if (os(iOS) && !targetEnvironment(macCatalyst)) || (targetEnvironment(macCatalyst))
    @objc(textureWithImage:) convenience init(image: UIImage) { self.init() }
#endif
}
