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
#if canImport(AppKit) && !targetEnvironment(macCatalyst)
import AppKit
#else
import UIKit
#endif

@objc @implementation
extension SKTexture {
    /// The engine texture once known; a texture made from a name has none until its image is read.
    @nonobjc final var storedTexture: SpriteCore.Texture = .none
    /// The image a texture made from a name reads when first needed.
    @nonobjc final var deferredSource: SKDeferredTextureSource? = nil
    /// Pixels to a point: 2 for an image named `@2x`.
    @nonobjc final var pointScale: Float = 1
    /// The engine texture this texture draws from; reading it reads a deferred image.
    @nonobjc final var engineTexture: SpriteCore.Texture {
        get { resolveDeferred(); return storedTexture }
        set { deferredSource = nil; storedTexture = newValue }
    }
    /// The name the texture was made from, if any.
    @nonobjc final var imageName: String? = nil
    /// The atlas and the name in it of a texture from an atlas read by name.
    @nonobjc final var atlasPlace: (atlas: String, name: String)? = nil
    /// The part of the named image this texture shows, in unit coordinates.
    @nonobjc final var imagePart: CGRect = CGRect(x: 0, y: 0, width: 1, height: 1)
    @nonobjc final var filtering: Int = 1
    @nonobjc final var mipmaps: Bool = false
    @objc(textureWithImageNamed:) convenience init(imageNamed name: String) { self.init(); configure(imageNamed: name) }
    @objc(textureWithRect:inTexture:) convenience init(rect: CGRect, in texture: SKTexture) { self.init(); configure(rect: rect, in: texture) }
    /// Makes a texture of random directions, smoother as the value nears 1.
    @objc(textureVectorNoiseWithSmoothness:size:) convenience init(vectorNoiseWithSmoothness smoothness: CGFloat, size: CGSize) { self.init(); configure(noiseSmoothness: smoothness, size: size, kind: 2) }
    /// Makes a texture of random noise, in gray or in color, smoother as the value nears 1.
    @objc(textureNoiseWithSmoothness:size:grayscale:) convenience init(noiseWithSmoothness smoothness: CGFloat, size: CGSize, grayscale: Bool) { self.init(); configure(noiseSmoothness: smoothness, size: size, kind: grayscale ? 0 : 1) }
    @objc(textureWithCGImage:) convenience init(cgImage image: CGImage) { self.init(); configure(cgImage: image) }
    @objc(textureWithData:size:) convenience init(data pixelData: Data, size: CGSize) { self.init(); configure(data: pixelData, size: size, flipped: false) }
    @objc(textureWithData:size:flipped:) convenience init(data pixelData: Data, size: CGSize, flipped: Bool) { self.init(); configure(data: pixelData, size: size, flipped: flipped) }
    @objc(textureWithData:size:rowLength:alignment:) convenience init(data pixelData: Data, size: CGSize, rowLength: UInt32, alignment: UInt32) { self.init(); configure(data: pixelData, size: size, rowLength: rowLength) }
    /// Returns a new texture holding this texture run through a Core Image filter.
    @objc(textureByApplyingCIFilter:) func applying(_ filter: CIFilter) -> Self { derived(pixels: filtered(by: filter)) }
    /// Returns a normal map made from this texture's brightness, for lighting.
    @objc(textureByGeneratingNormalMap) func generatingNormalMap() -> Self { derived(pixels: TextureStore.shared.pixels(of: engineTexture)?.generatingNormalMap()) }
    /// Returns a normal map made from this texture's brightness, with the chosen smoothing and contrast.
    @objc(textureByGeneratingNormalMapWithSmoothness:contrast:) func generatingNormalMap(withSmoothness smoothness: CGFloat, contrast: CGFloat) -> Self {
        derived(pixels: TextureStore.shared.pixels(of: engineTexture)?.generatingNormalMap(smoothness: Float(smoothness), contrast: Float(contrast)))
    }
    @objc(textureRect) func textureRect() -> CGRect {
        // A whole image's rectangle is known without reading it.
        if let source = deferredSource, source.region == nil { return CGRect(x: 0, y: 0, width: 1, height: 1) }
        let whole = engineTexture.textureSize
        guard whole.x > 0, whole.y > 0 else { return CGRect(x: 0, y: 0, width: 1, height: 1) }
        let region = engineTexture.region
        return CGRect(x: CGFloat(region.origin.x / whole.x), y: CGFloat(1 - (region.origin.y + region.size.y) / whole.y), width: CGFloat(region.size.x / whole.x), height: CGFloat(region.size.y / whole.y))
    }
    /// The size in points: the pixels divided by the scale the image's name declares; zero for an empty texture.
    @objc(size) func size() -> CGSize {
        let texture = engineTexture
        guard texture.id != .none else { return .zero }
        return CGSize(texture.size / pointScale)
    }
    /// How the texture is sampled when it is drawn larger or smaller than its pixels. Textures cut from the same image share the choice.
    var filteringMode: SKTextureFilteringMode {
        get { SKTextureFilteringMode(rawValue: filtering)! }
        set {
            filtering = newValue.rawValue
            // A deferred image takes the choice when it is read.
            guard deferredSource == nil else { return }
            TextureStore.shared.setFiltering(newValue == .nearest ? .nearest : .linear, for: storedTexture)
        }
    }
    /// Whether the texture asks for mipmaps. The value is kept and changes nothing drawn.
    ///
    /// QUIRK: the system draws a texture shrunk eightfold the same with and without mipmaps, for
    /// data, image and file textures, both filtering modes and with a custom shader; observed
    /// through `SKView.texture(from:)` and `SKRenderer` on macOS 27.0.1, pinned by the
    /// `usesMipmaps` check in `Frameworks/SpriteKit/Tests/main.swift`.
    var usesMipmaps: Bool { get { mipmaps } set { mipmaps = newValue } }
    @objc(CGImage) func cgImage() -> CGImage {
        let pixels = TextureStore.shared.pixels(of: engineTexture) ?? PixelBuffer(width: 1, height: 1)
        let provider = CGDataProvider(data: Data(pixels.pixels) as CFData)!
        return CGImage(width: pixels.width, height: pixels.height, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: pixels.pitch, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue), provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent)!
    }
    /// Reads the textures' images now, then calls the handler.
    @objc(preloadTextures:withCompletionHandler:) class func preload(_ textures: [SKTexture], withCompletionHandler completionHandler: @escaping @Sendable () -> Void) {
        for texture in textures { texture.resolveDeferred() }
        completionHandler()
    }
    /// Reads the texture's image now, then calls the handler.
    @objc(preloadWithCompletionHandler:) func preload(completionHandler: @escaping @Sendable () -> Void) {
        resolveDeferred()
        completionHandler()
    }
    @objc(init) public required override init() { super.init() }
    /// Draws the image into premultiplied RGBA pixels and registers them.
    @nonobjc static func register(_ image: CGImage) -> SpriteCore.Texture { TextureStore.shared.register(pixelBuffer(of: image)) }
    /// Draws the image into premultiplied RGBA pixels.
    @nonobjc static func pixelBuffer(of image: CGImage) -> PixelBuffer {
        let width = image.width, height = image.height
        var bytes = [UInt8](repeating: 0, count: width * height * 4)
        bytes.withUnsafeMutableBytes { buffer in
            if let context = CGContext(data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) {
                context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
            }
        }
        return PixelBuffer(width: width, height: height, pixels: bytes)
    }
    /// Reads a texture from an archive: the image of its name, or its own pixels, the part shown and the filtering.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        readArchive(coder)
    }
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }
    /// Writes the image's name, or its pixels when it has none, with the part shown and the filtering.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) { writeArchive(coder) }
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any { self }
#if os(macOS) && !targetEnvironment(macCatalyst)
    @objc(textureWithImage:) convenience init(image: NSImage) { self.init(); configure(image: image) }
#endif
#if (os(iOS) && !targetEnvironment(macCatalyst)) || (targetEnvironment(macCatalyst))
    @objc(textureWithImage:) convenience init(image: UIImage) { self.init(); configure(image: image) }
#endif
}

extension SKTexture {
    /// A new texture of this class and filtering mode that holds the pixels; this texture again if there are none.
    @nonobjc final func derived(pixels: PixelBuffer?) -> Self {
        guard let pixels else { return self }
        let result = Self()
        result.engineTexture = TextureStore.shared.register(pixels)
        result.filtering = filtering
        TextureStore.shared.setFiltering(TextureStore.shared.filtering(of: engineTexture), for: result.engineTexture)
        result.mipmaps = mipmaps
        result.pointScale = pointScale
        return result
    }
    /// The texture's pixels after the Core Image filter has run on them, or nil if the filter makes no image.
    @nonobjc final func filtered(by filter: CIFilter) -> PixelBuffer? {
        guard let source = TextureStore.shared.pixels(of: engineTexture), source.width > 0, source.height > 0,
              let copy = filter.copy() as? CIFilter else { return nil }
        let input = CIImage(cgImage: cgImage())
        copy.setValue(input, forKey: kCIInputImageKey)
        guard var output = copy.outputImage else { return nil }
        // Filters can produce an unbounded image; the result keeps the size of the input.
        output = output.cropped(to: input.extent)
        guard let image = CIContext(options: nil).createCGImage(output, from: input.extent) else { return nil }
        return SKTexture.pixelBuffer(of: image)
    }
    /// Fills the texture with generated noise: kind 0 is grayscale, 1 colored, 2 vector.
    @objc(sk_configureWithNoiseSmoothness:size:kind:) final func configure(noiseSmoothness smoothness: CGFloat, size: CGSize, kind: Int) {
        let width = Int(size.width.rounded()), height = Int(size.height.rounded())
        guard width > 0, height > 0, width * height <= 1 << 26 else { return }
        let style: NoiseTexture.Kind = kind == 0 ? .grayscale : kind == 1 ? .color : .vector
        let pixels = NoiseTexture.make(width: width, height: height, smoothness: Float(smoothness), kind: style, seed: UInt64.random(in: .min ... .max))
        engineTexture = TextureStore.shared.register(pixels)
    }
    /// Finds the named image in the app's resources, a compiled atlas or an asset catalog; it is read
    /// when first needed. A name nothing has gives the placeholder image.
    @objc(sk_configureWithImageNamed:) final func configure(imageNamed name: String) {
        imageName = name
        if let found = SKContentResources.deferredImage(named: name) {
            deferredSource = found.source
            storedTexture = .none
            pointScale = found.scale
            return
        }
        if SKContentResources.hasAssetCatalog {
            #if canImport(AppKit) && !targetEnvironment(macCatalyst)
            if let image = NSImage(named: name), let cg = image.cgImage(forProposedRect: nil, context: nil, hints: nil) {
                engineTexture = SKTexture.register(cg)
                pointScale = Float(cg.width) / Float(max(image.size.width, 1))
                return
            }
            #else
            if let image = UIImage(named: name), let cg = image.cgImage {
                engineTexture = SKTexture.register(cg)
                pointScale = Float(image.scale)
                return
            }
            #endif
        }
        engineTexture = SKContentResources.missingTexture
    }
    /// Reads a deferred image and takes its texture; the placeholder image when it cannot be read.
    @nonobjc final func resolveDeferred() {
        guard let source = deferredSource else { return }
        deferredSource = nil
        var texture = TextureStore.shared.texture(of: source.image) ?? SKContentResources.missingTexture
        if let region = source.region { texture = texture.subtexture(in: region) }
        storedTexture = texture
        if filtering == 0 { TextureStore.shared.setFiltering(.nearest, for: texture) }
    }
    /// Makes this texture a region of another, with the rectangle in unit coordinates.
    @objc(sk_configureWithRect:inTexture:) final func configure(rect: CGRect, in texture: SKTexture) {
        let whole = texture.engineTexture
        let size = whole.size
        let pixelRect = Rect(x: Float(rect.minX) * size.x, y: (1 - Float(rect.maxY)) * size.y, width: Float(rect.width) * size.x, height: Float(rect.height) * size.y)
        engineTexture = whole.subtexture(in: pixelRect)
        filtering = texture.filtering
        pointScale = texture.pointScale
        imageName = texture.imageName
        atlasPlace = texture.atlasPlace
        let part = texture.imagePart
        imagePart = CGRect(x: part.minX + rect.minX * part.width, y: part.minY + rect.minY * part.height, width: rect.width * part.width, height: rect.height * part.height)
    }
    /// Takes the pixels of an image.
    @objc(sk_configureWithCGImage:) final func configure(cgImage image: CGImage) { engineTexture = SKTexture.register(image) }
    /// Takes tightly packed RGBA pixel data, bottom row first unless flipped.
    @objc(sk_configureWithData:size:flipped:) final func configure(data pixelData: Data, size: CGSize, flipped: Bool) {
        let width = Int(size.width), height = Int(size.height)
        guard width > 0, height > 0, pixelData.count >= width * height * 4 else { return }
        var bytes = [UInt8](pixelData.prefix(width * height * 4))
        if !flipped {
            var rows = [UInt8](repeating: 0, count: bytes.count)
            for row in 0..<height { rows.replaceSubrange(row * width * 4 ..< (row + 1) * width * 4, with: bytes[(height - 1 - row) * width * 4 ..< (height - row) * width * 4]) }
            bytes = rows
        }
        engineTexture = TextureStore.shared.register(PixelBuffer(width: width, height: height, pixels: bytes))
    }
    /// Takes pixel data whose rows are `rowLength` pixels long.
    @objc(sk_configureWithData:size:rowLength:) final func configure(data pixelData: Data, size: CGSize, rowLength: UInt32) {
        let width = Int(size.width), height = Int(size.height)
        let stride = max(Int(rowLength), width) * 4
        var packed = Data(capacity: width * height * 4)
        for row in 0..<height where row * stride + width * 4 <= pixelData.count {
            packed.append(pixelData[pixelData.startIndex + row * stride ..< pixelData.startIndex + row * stride + width * 4])
        }
        configure(data: packed, size: size, flipped: false)
    }
    #if canImport(AppKit) && !targetEnvironment(macCatalyst)
    /// Takes the pixels of an image.
    @objc(sk_configureWithImage:) final func configure(image: NSImage) {
        if let cg = image.cgImage(forProposedRect: nil, context: nil, hints: nil) { engineTexture = SKTexture.register(cg) }
    }
    #else
    /// Takes the pixels of an image.
    @objc(sk_configureWithImage:) final func configure(image: UIImage) {
        if let cg = image.cgImage { engineTexture = SKTexture.register(cg) }
    }
    #endif
}
