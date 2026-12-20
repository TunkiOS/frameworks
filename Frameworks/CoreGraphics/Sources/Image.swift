import CoreFoundation
import CoreGraphicsPrivate
import Foundation
import Silica

final class NativeImage: NSObject {
    let layout: ImagePixelLayout
    let colorSpace: NativeColorSpace?
    let provider: NativeDataProvider
    let decode: [Double]?
    private let decodeStorage: UnsafeMutablePointer<Double>?
    let shouldInterpolate: Bool
    let renderingIntent: Int32
    let metadata: ImageMetadata
    let typeIdentifier: CFString?
    let mask: NativeImage?
    let maskingColors: [Double]?

    @objc(_cfTypeID) func cfTypeID() -> UInt { NativeGraphicsTypeID.image }

    init(layout: ImagePixelLayout, colorSpace: NativeColorSpace?, provider: NativeDataProvider,
         decode: [Double]? = nil, shouldInterpolate: Bool = true, renderingIntent: Int32 = 0,
         metadata: ImageMetadata, typeIdentifier: CFString? = nil, mask: NativeImage? = nil,
         maskingColors: [Double]? = nil) {
        self.layout = layout
        self.colorSpace = colorSpace
        self.provider = provider
        self.decode = decode
        if let decode {
            let storage = UnsafeMutablePointer<Double>.allocate(capacity: decode.count)
            _ = storage.initialize(from: decode, count: decode.count)
            decodeStorage = storage
        } else {
            decodeStorage = nil
        }
        self.shouldInterpolate = shouldInterpolate
        self.renderingIntent = renderingIntent
        self.metadata = metadata
        self.typeIdentifier = typeIdentifier
        self.mask = mask
        self.maskingColors = maskingColors
    }

    deinit {
        if let decodeStorage {
            decodeStorage.deinitialize(count: decode?.count ?? 0)
            decodeStorage.deallocate()
        }
    }

    var decodePointer: UnsafePointer<Double>? { decodeStorage.map { UnsafePointer($0) } }

    func copy(layout: ImagePixelLayout? = nil, colorSpace: NativeColorSpace? = nil,
              provider: NativeDataProvider? = nil, metadata: ImageMetadata? = nil,
              mask: NativeImage? = nil, maskingColors: [Double]? = nil) -> NativeImage {
        NativeImage(layout: layout ?? self.layout, colorSpace: colorSpace ?? self.colorSpace,
                    provider: provider ?? self.provider, decode: decode, shouldInterpolate: shouldInterpolate,
                    renderingIntent: renderingIntent, metadata: metadata ?? self.metadata,
                    typeIdentifier: typeIdentifier, mask: mask ?? self.mask, maskingColors: maskingColors ?? self.maskingColors)
    }

    func rendered() -> Silica.Image? {
        guard let data = provider.storage.data(),
              let pixels = layout.renderedImage(data, space: colorSpace?.descriptor, decode: decode,
                                                indexedTable: colorSpace?.table ?? [], base: colorSpace?.base?.descriptor,
                                                maskingColors: maskingColors) else { return nil }
        guard let mask else { return pixels }
        guard let coverage = mask.rendered() else { return nil }
        var masked = pixels.data
        coverage.data.withUnsafeBytes { (source: UnsafeRawBufferPointer) in
            masked.withUnsafeMutableBytes { (output: UnsafeMutableRawBufferPointer) in
                for y in 0..<layout.height {
                    for x in 0..<layout.width {
                        let sx = min(coverage.width - 1, Int(Double(x) * Double(coverage.width) / Double(layout.width)))
                        let sy = min(coverage.height - 1, Int(Double(y) * Double(coverage.height) / Double(layout.height)))
                        let input = sy * coverage.bytesPerRow + sx * 4
                        let opacity = Int(mask.layout.isMask ? source[input + 3] : source[input])
                        let destination = y * pixels.bytesPerRow + x * 4
                        for component in 0..<4 {
                            output[destination + component] = UInt8((Int(output[destination + component]) * opacity + 127) / 255)
                        }
                    }
                }
            }
        }
        return Silica.Image(width: layout.width, height: layout.height, data: masked)
    }
}

func image(_ value: OpaquePointer?) -> NativeImage? {
    value.map { Unmanaged<NativeImage>.fromOpaque(UnsafeRawPointer($0)).takeUnretainedValue() }
}

func retainedImage(_ value: NativeImage) -> OpaquePointer {
    OpaquePointer(Unmanaged.passRetained(value).toOpaque())
}

private func makeImage(width: Int, height: Int, bitsPerComponent: Int, bitsPerPixel: Int, bytesPerRow: Int,
                       space: NativeColorSpace?, bitmapInfo: UInt32, provider: NativeDataProvider?,
                       decode: UnsafePointer<Double>?, shouldInterpolate: Bool, intent: Int32,
                       isMask: Bool = false, headroom: Float? = nil) -> NativeImage? {
    guard let provider, isMask || space != nil,
          space?.descriptor.model != 6,
          let layout = ImagePixelLayout(width: width, height: height, bitsPerComponent: bitsPerComponent,
                                        bitsPerPixel: bitsPerPixel, bytesPerRow: bytesPerRow,
                                        colorComponents: isMask ? 1 : space?.components ?? 0, bitmapInfo: bitmapInfo,
                                        isMask: isMask),
          let metadata = ImageMetadata(space: space?.descriptor, isMask: isMask, headroom: headroom) else { return nil }
    let ranges = decode.map { Array(UnsafeBufferPointer(start: $0, count: layout.colorComponents * 2)) }
    return NativeImage(layout: layout, colorSpace: space, provider: provider, decode: ranges,
                       shouldInterpolate: shouldInterpolate, renderingIntent: intent, metadata: metadata)
}

/// Creates a bitmap image from caller-supplied data.
@c(CGImageCreate)
public func createImage(_ width: Int, _ height: Int, _ bits: Int, _ pixel: Int, _ row: Int,
                        _ space: OpaquePointer?, _ info: UInt32, _ provider: OpaquePointer?,
                        _ decode: UnsafePointer<Double>?, _ interpolate: Bool, _ intent: Int32) -> OpaquePointer? {
    makeImage(width: width, height: height, bitsPerComponent: bits, bitsPerPixel: pixel, bytesPerRow: row,
              space: colorSpace(space), bitmapInfo: info, provider: dataProvider(provider), decode: decode,
              shouldInterpolate: interpolate, intent: intent).map(retainedImage)
}

/// Creates a bitmap image with explicitly recorded peak brightness.
@c(CGImageCreateWithContentHeadroom)
public func createImageWithHeadroom(_ headroom: Float, _ width: Int, _ height: Int, _ bits: Int, _ pixel: Int, _ row: Int,
                                    _ space: OpaquePointer?, _ info: UInt32, _ provider: OpaquePointer?,
                                    _ decode: UnsafePointer<Double>?, _ interpolate: Bool, _ intent: Int32) -> OpaquePointer? {
    makeImage(width: width, height: height, bitsPerComponent: bits, bitsPerPixel: pixel, bytesPerRow: row,
              space: colorSpace(space), bitmapInfo: info, provider: dataProvider(provider), decode: decode,
              shouldInterpolate: interpolate, intent: intent, headroom: headroom).map(retainedImage)
}

/// Creates an inverse-alpha image mask.
@c(CGImageMaskCreate)
public func createImageMask(_ width: Int, _ height: Int, _ bits: Int, _ pixel: Int, _ row: Int,
                            _ provider: OpaquePointer?, _ decode: UnsafePointer<Double>?, _ interpolate: Bool) -> OpaquePointer? {
    makeImage(width: width, height: height, bitsPerComponent: bits, bitsPerPixel: pixel, bytesPerRow: row,
              space: nil, bitmapInfo: 0, provider: dataProvider(provider), decode: decode,
              shouldInterpolate: interpolate, intent: 0, isMask: true).map(retainedImage)
}

/// Decodes the provider's PNG stream.
@c(CGImageCreateWithPNGDataProvider)
public func createPNGImage(_ value: OpaquePointer?, _ decode: UnsafePointer<Double>?, _ interpolate: Bool,
                           _ intent: Int32) -> OpaquePointer? {
    guard let bytes = dataProvider(value)?.storage.data(), let png = PNGImage(data: bytes),
          let metadata = ImageMetadata(space: png.space, isMask: false) else { return nil }
    let provider = NativeDataProvider(storage: DataProviderStorage(read: { png.data }), info: nil)
    let ranges = decode.map { Array(UnsafeBufferPointer(start: $0, count: png.layout.colorComponents * 2)) }
    return retainedImage(NativeImage(layout: png.layout, colorSpace: NativeColorSpace(png.space), provider: provider,
                                     decode: ranges, shouldInterpolate: interpolate, renderingIntent: intent,
                                     metadata: metadata, typeIdentifier: "public.png" as CFString))
}

@c(CGImageCreateWithJPEGDataProvider)
public func createJPEGImage(_ value: OpaquePointer?, _ decode: UnsafePointer<Double>?, _ interpolate: Bool,
                            _ intent: Int32) -> OpaquePointer? {
    // JPEG decoding requires a portable decoder.
    nil
}

/// Copies the image object, sharing its immutable source references.
@c(CGImageCreateCopy)
public func copyImage(_ value: OpaquePointer?) -> OpaquePointer? { image(value).map { retainedImage($0.copy()) } }

/// Changes the interpretation of samples without converting them.
@c(CGImageCreateCopyWithColorSpace)
public func copyImageColorSpace(_ value: OpaquePointer?, _ space: OpaquePointer?) -> OpaquePointer? {
    guard let image = image(value), !image.layout.isMask, let space = colorSpace(space),
          image.colorSpace?.descriptor.model == space.descriptor.model,
          image.layout.colorComponents == space.components else { return nil }
    return retainedImage(image.copy(colorSpace: space))
}

/// Extracts the pixels in the integral intersection with the specified rectangle.
@c(CGImageCreateWithImageInRect)
public func cropImage(_ value: OpaquePointer?, _ rect: CGRect) -> OpaquePointer? {
    guard let source = image(value),
          let crop = source.layout.cropped(x: rect.origin.x, y: rect.origin.y, width: rect.size.width,
                                           height: rect.size.height) else { return nil }
    let provider = NativeDataProvider(storage: DataProviderStorage(read: {
        guard let bytes = source.provider.storage.data() else { return nil }
        return source.layout.cropData(bytes, layout: crop.layout, x: crop.x, y: crop.y)
    }), info: nil)
    return retainedImage(source.copy(layout: crop.layout, provider: provider))
}

/// Associates the source image with a coverage mask.
@c(CGImageCreateWithMask)
public func maskImage(_ value: OpaquePointer?, _ mask: OpaquePointer?) -> OpaquePointer? {
    guard let source = image(value), !source.layout.isMask, let mask = image(mask),
          mask.layout.isMask || (mask.colorSpace?.descriptor.model == 0 && !mask.layout.hasAlpha) else { return nil }
    return retainedImage(source.copy(mask: mask))
}

/// Masks samples within each supplied component range.
@c(CGImageCreateWithMaskingColors)
public func maskImageColors(_ value: OpaquePointer?, _ components: UnsafePointer<Double>?) -> OpaquePointer? {
    guard let source = image(value), !source.layout.isMask, !source.layout.hasAlpha,
          let components else { return nil }
    let ranges = Array(UnsafeBufferPointer(start: components, count: source.layout.colorComponents * 2))
    return retainedImage(source.copy(maskingColors: ranges))
}

/// Retains the image.
@c(CGImageRetain)
public func retainImage(_ value: OpaquePointer?) -> OpaquePointer? { image(value).map(retainedImage) }

/// Releases the image.
@c(CGImageRelease)
public func releaseImage(_ value: OpaquePointer?) {
    if let value { Unmanaged<NativeImage>.fromOpaque(UnsafeRawPointer(value)).release() }
}

/// Returns the image's Core Foundation identity.
@c(CGImageGetTypeID)
public func imageTypeID() -> UInt { NativeGraphicsTypeID.image }

/// Returns the width in pixels.
@c(CGImageGetWidth)
public func imageWidth(_ value: OpaquePointer?) -> Int { image(value)?.layout.width ?? 0 }

/// Returns the height in pixels.
@c(CGImageGetHeight)
public func imageHeight(_ value: OpaquePointer?) -> Int { image(value)?.layout.height ?? 0 }

/// Returns the component depth.
@c(CGImageGetBitsPerComponent)
public func imageBitsPerComponent(_ value: OpaquePointer?) -> Int { image(value)?.layout.bitsPerComponent ?? 0 }

/// Returns the pixel depth.
@c(CGImageGetBitsPerPixel)
public func imageBitsPerPixel(_ value: OpaquePointer?) -> Int { image(value)?.layout.bitsPerPixel ?? 0 }

/// Returns the original row stride.
@c(CGImageGetBytesPerRow)
public func imageBytesPerRow(_ value: OpaquePointer?) -> Int { image(value)?.layout.bytesPerRow ?? 0 }

/// Returns the image's borrowed color space.
@c(CGImageGetColorSpace)
public func imageColorSpace(_ value: OpaquePointer?) -> OpaquePointer? {
    image(value)?.colorSpace.map { OpaquePointer(Unmanaged.passUnretained($0).toOpaque()) }
}

/// Returns the image alpha layout.
@c(CGImageGetAlphaInfo)
public func imageAlphaInfo(_ value: OpaquePointer?) -> UInt32 { image(value)?.layout.alphaInfo ?? 0 }

/// Returns the bitmap flags.
@c(CGImageGetBitmapInfo)
public func imageBitmapInfo(_ value: OpaquePointer?) -> UInt32 { image(value)?.layout.bitmapInfo ?? 0 }

/// Returns the storage byte-order flags.
@c(CGImageGetByteOrderInfo)
public func imageByteOrder(_ value: OpaquePointer?) -> UInt32 { image(value)?.layout.byteOrder ?? 0 }

/// Returns the packed-pixel organization.
@c(CGImageGetPixelFormatInfo)
public func imagePixelFormat(_ value: OpaquePointer?) -> UInt32 { image(value)?.layout.pixelFormat ?? 0 }

/// Returns whether the bitmap is a mask.
@c(CGImageIsMask)
public func imageIsMask(_ value: OpaquePointer?) -> Bool { image(value)?.layout.isMask ?? false }

/// Returns the retained source provider as a borrowed reference.
@c(CGImageGetDataProvider)
public func imageProvider(_ value: OpaquePointer?) -> OpaquePointer? {
    image(value).map { OpaquePointer(Unmanaged.passUnretained($0.provider).toOpaque()) }
}

/// Returns a stable pointer to the source decode array.
@c(CGImageGetDecode)
public func imageDecode(_ value: OpaquePointer?) -> UnsafePointer<Double>? { image(value)?.decodePointer }

/// Returns the interpolation preference.
@c(CGImageGetShouldInterpolate)
public func imageShouldInterpolate(_ value: OpaquePointer?) -> Bool { image(value)?.shouldInterpolate ?? false }

/// Returns the color rendering intent.
@c(CGImageGetRenderingIntent)
public func imageRenderingIntent(_ value: OpaquePointer?) -> Int32 { image(value)?.renderingIntent ?? 0 }

/// Returns the encoded source type identifier.
@c(CGImageGetUTType)
public func imageUTType(_ value: OpaquePointer?) -> UnsafeRawPointer? {
    image(value)?.typeIdentifier.map { UnsafeRawPointer(Unmanaged.passUnretained($0).toOpaque()) }
}

/// Returns the recorded peak brightness.
@c(CGImageGetContentHeadroom)
public func imageHeadroom(_ value: OpaquePointer?) -> Float { image(value)?.metadata.headroom ?? 0 }

/// Returns whether recorded metadata requests tone mapping.
@c(CGImageShouldToneMap)
public func imageShouldToneMap(_ value: OpaquePointer?) -> Bool { image(value)?.metadata.shouldToneMap ?? false }

/// Raw and PNG creation do not carry image-specific tone mapping metadata.
@c(CGImageContainsImageSpecificToneMappingMetadata)
public func imageContainsToneMappingMetadata(_ value: OpaquePointer?) -> Bool { false }

/// Copies the image with a new peak brightness.
@c(CGImageCreateCopyWithContentHeadroom)
public func imageCopyHeadroom(_ headroom: Float, _ value: OpaquePointer?) -> OpaquePointer? {
    guard let source = image(value),
          let metadata = ImageMetadata(space: source.colorSpace?.descriptor, isMask: source.layout.isMask,
                                       headroom: headroom, averageLightLevel: source.metadata.averageLightLevel) else { return nil }
    return retainedImage(source.copy(metadata: metadata))
}

/// Returns the recorded average brightness.
@c(CGImageGetContentAverageLightLevel)
public func imageAverageLightLevel(_ value: OpaquePointer?) -> Float { image(value)?.metadata.averageLightLevel ?? 0 }

/// Copies the image with updated average brightness.
@c(CGImageCreateCopyWithContentAverageLightLevel)
public func imageCopyAverageLightLevel(_ value: OpaquePointer?, _ level: Float) -> OpaquePointer? {
    guard let source = image(value),
          let metadata = ImageMetadata(space: source.colorSpace?.descriptor, isMask: source.layout.isMask,
                                       headroom: source.metadata.headroom, averageLightLevel: level) else { return nil }
    return retainedImage(source.copy(metadata: metadata))
}

/// Estimates the largest component value for raw extended RGB sources.
@c(CGImageCalculateContentHeadroom)
public func imageCalculateHeadroom(_ value: OpaquePointer?) -> Float {
    guard let source = image(value), let space = source.colorSpace?.descriptor,
          space.usesExtendedRange || space.isHDR, let data = source.provider.storage.data() else { return 0 }
    return data.withUnsafeBytes { raw in
        var peak = 1.0
        for y in 0..<source.layout.height {
            for x in 0..<source.layout.width {
                if let pixel = source.layout.components(raw, x: x, y: y, decode: source.decode),
                   let maximum = pixel.color.max(), maximum.isFinite {
                    peak = max(peak, maximum)
                }
            }
        }
        return Float(peak)
    }
}

/// Estimates mean luminance for extended RGB sources.
@c(CGImageCalculateContentAverageLightLevel)
public func imageCalculateAverageLightLevel(_ value: OpaquePointer?) -> Float {
    guard let source = image(value), let space = source.colorSpace?.descriptor,
          space.model == 1, space.usesExtendedRange || space.isHDR,
          let data = source.provider.storage.data() else { return 0 }
    return data.withUnsafeBytes { raw in
        var sum = 0.0
        var count = 0
        for y in 0..<source.layout.height {
            for x in 0..<source.layout.width {
                if let pixel = source.layout.components(raw, x: x, y: y, decode: source.decode), pixel.color.count == 3 {
                    sum += 0.2126 * pixel.color[0] + 0.7152 * pixel.color[1] + 0.0722 * pixel.color[2]
                    count += 1
                }
            }
        }
        return count == 0 ? 0 : Float(sum / Double(count) * 203).rounded() / 203
    }
}

/// Copies the image with estimated HDR statistics.
@c(CGImageCreateCopyWithCalculatedHDRStats)
public func imageCopyCalculatedStats(_ value: OpaquePointer?) -> OpaquePointer? {
    guard let source = image(value),
          let metadata = ImageMetadata(space: source.colorSpace?.descriptor, isMask: source.layout.isMask,
                                       headroom: max(source.metadata.headroom, imageCalculateHeadroom(value)),
                                       averageLightLevel: imageCalculateAverageLightLevel(value)) else { return nil }
    return retainedImage(source.copy(metadata: metadata))
}
