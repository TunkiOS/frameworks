import AppKit
import CoreGraphics
import Foundation
import ImageIO
import Metal
import MetalKitPrivate
import ModelIO

// What a texture is made from: its texels, wherever they were read.

/// An error of the domain that texture loading has.
func textureError(_ message: String) -> NSError {
    NSError(domain: MTKTextureLoader.Error.domain.rawValue, code: 0,
            userInfo: [NSLocalizedDescriptionKey: message, MTKTextureLoader.Error.key.rawValue: message])
}

/// Everything a texture has before the options are followed.
struct TextureSource {
    /// The levels there are, from the largest on.
    var levels: [Texels]
    var layers = 1
    var isCube = false
    /// Whether the texels are in the sRGB color space, or nil when their format says so already.
    var isSRGB: Bool?
    var label: String?

    init(levels: [Texels]) { self.levels = levels }

    /// A picture in a file's bytes.
    init(file data: Data) throws {
        let bytes = [UInt8](data)
        if PVRFile.matches(bytes) {
            do {
                let file = try PVRFile(bytes)
                levels = file.levels
                layers = file.layers
                isCube = file.isCube
            } catch PVRFile.Failure.format {
                throw textureError("The PVR file has a pixel format that isn't read")
            } catch {
                throw textureError("The PVR file is damaged")
            }
            return
        }
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let image = CGImageSourceCreateImageAtIndex(source, 0, nil),
              let layout = PictureLayout(image), let texels = image.dataProvider?.data.flatMap({ layout.texels([UInt8]($0 as Data)) }) else {
            throw textureError("The picture can't be decoded")
        }
        levels = [texels]
        isSRGB = image.colorSpace?.isSRGB ?? false
    }

    // QUIRK: a picture in memory is copied as it is, and MTKTextureLoaderOptionSRGB and MTKTextureLoaderOptionCubeLayout have no
    // effect on it. One whose bytes aren't those of a pixel format isn't loaded. Seen through the public methods on macOS 27.0;
    // testPicturesInMemory pins it.
    init(image: CGImage) throws {
        guard let texels = PictureLayout(image)?.texelsAsTheyAre(image.dataProvider?.data.map { [UInt8]($0 as Data) } ?? []) else {
            throw textureError("The image has bytes that no pixel format has")
        }
        levels = [texels]
    }

    // QUIRK: MTKTextureLoaderOptionSRGB has no effect on a Model I/O texture either. testModelIOTextures pins it.
    init(texture: MDLTexture) throws {
        let kinds: [MDLTextureChannelEncoding: (bits: Int, isFloat: Bool)] = [
            .uInt8: (8, false), .uInt16: (16, false), .float16: (16, true), .float32: (32, true)]
        guard [1, 2, 4].contains(texture.channelCount) else { throw textureError("A texture has 1, 2 or 4 channels, and not \(texture.channelCount)") }
        guard let kind = kinds[texture.channelEncoding],
              let format = TextureFormat.texels(channels: Int(texture.channelCount), bits: kind.bits, isFloat: kind.isFloat) else {
            throw textureError("A texture has no channels of the encoding \(texture.channelEncoding.rawValue)")
        }
        let width = Int(texture.dimensions.x), height = Int(texture.dimensions.y)
        guard width > 0, height > 0, let data = texture.texelDataWithTopLeftOrigin(), data.count >= texture.rowStride * height else {
            throw textureError("The texture \(texture.name) has no texels")
        }
        var texels = Texels(format: format, width: width, height: height, bytesPerRow: texture.rowStride, bytes: [UInt8](data))
        if texture.isCube, let cube = texels.cube() {
            texels = cube
            isCube = true
        }
        levels = [texels]
    }
}

extension CGColorSpace {
    /// Whether this is sRGB, by name or as the profile that pictures carry.
    var isSRGB: Bool { name == CGColorSpace.sRGB }
}

extension PictureLayout {
    /// The layout of an image, or nil for one that isn't gray or red, green and blue with whole numbers.
    init?(_ image: CGImage) {
        guard let space = image.colorSpace, !image.bitmapInfo.contains(.floatComponents),
              space.model == .rgb || space.model == .monochrome else { return nil }
        let order: Order
        switch image.byteOrderInfo {
        case .orderDefault, .order16Big, .order32Big: order = .big
        case .order16Little: order = .little16
        case .order32Little: order = .little32
        default: return nil
        }
        let alpha: Alpha
        switch image.alphaInfo {
        case .none: alpha = .none
        case .first, .premultipliedFirst: alpha = .first
        case .last, .premultipliedLast: alpha = .last
        case .noneSkipFirst: alpha = .ignoredFirst
        case .noneSkipLast: alpha = .ignoredLast
        default: return nil
        }
        self.init(width: image.width, height: image.height, bitsPerChannel: image.bitsPerComponent, bitsPerPixel: image.bitsPerPixel,
                  bytesPerRow: image.bytesPerRow, colors: space.model == .rgb ? 3 : 1, alpha: alpha,
                  isPremultiplied: [.premultipliedFirst, .premultipliedLast].contains(image.alphaInfo), order: order)
    }
}
