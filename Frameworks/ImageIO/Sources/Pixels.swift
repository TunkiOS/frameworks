import CoreGraphics
import Foundation
import ImageIOPrivate

// Pixels on their way from and to Core Graphics, over its public interface.

private let sRGB = CGColorSpace(name: CGColorSpace.sRGB)!

/// The colors of an image that was read: those of its profile, when that fits, or the usual ones for its kind.
func colorSpace(profile: [UInt8]?, model: PixelModel) -> CGColorSpace {
    let kind: CGColorSpaceModel = model == .gray ? .monochrome : model == .rgb ? .rgb : .cmyk
    if let profile, let space = CGColorSpace(iccData: Data(profile) as CFData), space.model == kind { return space }
    switch model {
    case .gray: return CGColorSpace(name: CGColorSpace.genericGrayGamma2_2) ?? CGColorSpaceCreateDeviceGray()
    case .rgb: return sRGB
    case .cmyk: return CGColorSpace(name: CGColorSpace.genericCMYK) ?? CGColorSpaceCreateDeviceCMYK()
    }
}

/// An image of Core Graphics' with the pixels of a raster.
func makeImage(_ raster: Raster, _ space: CGColorSpace, saysOrder: Bool = false) -> CGImage? {
    var pixels = Data(raster.pixels)
    var info: UInt32 = saysOrder ? CGBitmapInfo.byteOrder32Big.rawValue : 0
    if raster.depth == 16 {
        pixels.withUnsafeMutableBytes { bytes in for at in stride(from: 0, to: bytes.count - 1, by: 2) { bytes.swapAt(at, at + 1) } }
        info = CGBitmapInfo.byteOrder16Little.rawValue
    }
    let alpha: CGImageAlphaInfo = raster.hasAlpha ? (raster.isPremultiplied ? .premultipliedLast : .last) : raster.model == .rgb ? .noneSkipLast : .none
    guard let provider = CGDataProvider(data: pixels as CFData) else { return nil }
    return CGImage(width: raster.width, height: raster.height, bitsPerComponent: raster.depth, bitsPerPixel: raster.pixelBytes * 8,
                   bytesPerRow: raster.rowBytes, space: space, bitmapInfo: CGBitmapInfo(rawValue: info | alpha.rawValue), provider: provider,
                   decode: nil, shouldInterpolate: true, intent: .perceptual)
}

/// A small image as thumbnails are.
///
/// QUIRK: alpha comes first and is multiplied, a row's length is a multiple of 16, of 32 for gray, and the intent is the default one. Observed on macOS
/// 27.0; the public test pins it.
func makeThumbnail(_ raster: Raster, _ space: CGColorSpace) -> CGImage? {
    let isGray = raster.model == .gray && !raster.hasAlpha
    let source = isGray ? raster.eightBit : raster.straight
    let unit = isGray ? 32 : 16, row = (source.rowBytes + unit - 1) / unit * unit
    var pixels = Data(count: row * source.height)
    pixels.withUnsafeMutableBytes { output in
        for y in 0..<source.height {
            for x in 0..<source.width {
                let from = (y * source.width + x) * source.channels, to = y * row + x * source.channels
                if isGray { output[to] = source.pixels[from]; continue }
                let alpha = Int(source.pixels[from + 3])
                output[to] = UInt8(alpha)
                for channel in 0..<3 { output[to + 1 + channel] = UInt8((Int(source.pixels[from + channel]) * alpha + 127) / 255) }
            }
        }
    }
    let alpha: CGImageAlphaInfo = isGray ? .none : source.hasAlpha ? .premultipliedFirst : .noneSkipFirst
    guard let provider = CGDataProvider(data: pixels as CFData) else { return nil }
    return CGImage(width: source.width, height: source.height, bitsPerComponent: 8, bitsPerPixel: source.channels * 8, bytesPerRow: row,
                   space: isGray == (space.model == .monochrome) && space.model != .cmyk ? space : colorSpace(profile: nil, model: isGray ? .gray : .rgb),
                   bitmapInfo: CGBitmapInfo(rawValue: alpha.rawValue), provider: provider, decode: nil, shouldInterpolate: true, intent: .defaultIntent)
}

/// An image that is to be written, with the pixels and the colors of one of Core Graphics'.
func makeOutput(_ image: CGImage, forSharing: Bool = false) -> ImageOutput? {
    if !forSharing, let space = image.colorSpace, let raster = read(image, space.model) {
        var output = ImageOutput(raster: raster)
        let name = space.name as String?
        if name == CGColorSpace.sRGB as String {
            (output.isSRGB, output.saysColorSpace, output.profile) = (true, true, (space.copyICCData() as Data?).map { [UInt8]($0) })
        } else if name == nil || name!.hasPrefix("kCGColorSpaceDevice") {
            // Colors of no device in particular are taken for sRGB, but the file doesn't say it was so.
            output.isSRGB = space.model == .rgb
            if let profile = name == nil ? space.copyICCData() as Data? : nil { (output.isSRGB, output.profile) = (false, [UInt8](profile)) }
        } else if let profile = space.copyICCData() as Data? { output.profile = [UInt8](profile) }
        return output
    }
    // Any other layout is drawn into one that is known.
    guard let context = CGContext(data: nil, width: image.width, height: image.height, bitsPerComponent: 8, bytesPerRow: image.width * 4, space: sRGB,
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
    context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
    guard let data = context.data else { return nil }
    var pixels: [UInt8] = []
    for y in 0..<image.height { pixels += UnsafeRawBufferPointer(start: data + y * context.bytesPerRow, count: image.width * 4) }
    let isOpaque = !image.isMask && [CGImageAlphaInfo.none, .noneSkipFirst, .noneSkipLast].contains(image.alphaInfo)
    guard var raster = Raster(width: image.width, height: image.height, model: .rgb, hasAlpha: !isOpaque, pixels: pixels) else { return nil }
    raster.isPremultiplied = !isOpaque
    var output = ImageOutput(raster: raster)
    (output.isSRGB, output.saysColorSpace) = (true, true)
    return output
}

/// The pixels of an image whose layout is one of the plain ones, whatever its order.
private func read(_ image: CGImage, _ model: CGColorSpaceModel) -> Raster? {
    let depth = image.bitsPerComponent, info = image.bitmapInfo, alpha = image.alphaInfo
    guard !image.isMask, image.decode == nil, depth == 8 || depth == 16, !info.contains(.floatComponents), let data = image.dataProvider?.data as Data? else { return nil }
    let colors: Int, kind: PixelModel
    switch model {
    case .monochrome: (colors, kind) = (1, .gray)
    case .rgb: (colors, kind) = (3, .rgb)
    case .cmyk: (colors, kind) = (4, .cmyk)
    default: return nil
    }
    let bytes = depth / 8, stored = image.bitsPerPixel / depth
    guard image.bitsPerPixel % depth == 0, stored == colors + (alpha == .none ? 0 : 1), kind != .cmyk || alpha == .none,
          alpha != .alphaOnly, data.count >= image.bytesPerRow * (image.height - 1) + image.width * stored * bytes else { return nil }
    let order = info.intersection(.byteOrderMask), isFirst = alpha == .first || alpha == .premultipliedFirst || alpha == .noneSkipFirst
    // The order says in which units the bytes go the other way: numbers, or whole pixels of 32 bits.
    let isBackwards: Bool
    switch order {
    case []: isBackwards = false
    case .byteOrder32Big, .byteOrder16Big: isBackwards = false
    case .byteOrder32Little where depth == 8 && stored == 4: isBackwards = true
    case .byteOrder16Little where depth == 16: isBackwards = false
    default: return nil
    }
    let isSwapped = depth == 16 && order == .byteOrder16Little
    let hasAlpha = [CGImageAlphaInfo.first, .last, .premultipliedFirst, .premultipliedLast].contains(alpha)
    let channels = kind == .gray ? (hasAlpha ? 2 : 1) : 4
    var pixels = [UInt8](repeating: 255, count: image.width * image.height * channels * bytes)
    data.withUnsafeBytes { input in
        for y in 0..<image.height {
            for x in 0..<image.width {
                let from = y * image.bytesPerRow + x * stored * bytes, to = (y * image.width + x) * channels * bytes
                for channel in 0..<(hasAlpha ? colors + 1 : colors) {
                    let place = channel == colors ? (isFirst ? 0 : colors) : channel + (isFirst ? 1 : 0)
                    let at = from + (isBackwards ? stored - 1 - place : place) * bytes
                    for byte in 0..<bytes { pixels[to + channel * bytes + byte] = input[at + (isSwapped ? bytes - 1 - byte : byte)] }
                }
            }
        }
    }
    var raster = Raster(width: image.width, height: image.height, model: kind, hasAlpha: hasAlpha, depth: depth, pixels: pixels)
    raster?.isPremultiplied = alpha == .premultipliedFirst || alpha == .premultipliedLast
    return raster
}
