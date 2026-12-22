#if os(macOS)
import CoreGraphics
import CoreImage
import Foundation
import ImageIO
import ObjectiveC

/// What a bitmap keeps besides its pixels: how it is compressed, the
/// properties it is written with, and the file it is being loaded from.
private final class BitmapExtras {
    var compression = NSBitmapImageRep.TIFFCompression.none
    var factor: Float = 0
    var properties: [NSBitmapImageRep.PropertyKey: Any] = [:]
    var loadSource: CGImageSource?
    var loadFailed = false
}

nonisolated(unsafe) private var bitmapExtrasKey: UInt8 = 0

/// The TIFF compressions bitmaps are written with, in the order they are offered.
nonisolated(unsafe) private let tiffCompressionTypes: UnsafeMutablePointer<NSBitmapImageRep.TIFFCompression> = {
    let kinds: [UInt] = [1, 5, 6, 32773, 3, 4]
    let list = UnsafeMutablePointer<NSBitmapImageRep.TIFFCompression>.allocate(capacity: kinds.count)
    for (index, kind) in kinds.enumerated() { list[index] = NSBitmapImageRep.TIFFCompression(rawValue: kind)! }
    return list
}()

/// One TIFF or other image file of the images, with the options for each.
private func imageFile(of images: [CGImage], type: String, options: [CFString: Any]) -> Data? {
    guard !images.isEmpty else { return nil }
    let data = NSMutableData()
    guard let destination = CGImageDestinationCreateWithData(data, type as CFString, images.count, nil) else { return nil }
    for image in images { CGImageDestinationAddImage(destination, image, options as CFDictionary) }
    return CGImageDestinationFinalize(destination) ? data as Data : nil
}

/// The options that make ImageIO write a TIFF file with the compression.
private func tiffOptions(_ compression: NSBitmapImageRep.TIFFCompression) -> [CFString: Any] {
    [kCGImagePropertyTIFFDictionary: [kCGImagePropertyTIFFCompression: compression.rawValue]]
}

/// The pictures of the representations, as Core Graphics images.
private func pictures(of reps: [NSImageRep]) -> [CGImage] {
    reps.compactMap { $0.cgImage(forProposedRect: nil, context: nil, hints: nil) }
}

/// Mixes two colors' red, green, blue and alpha, `t` of the way from the first to the second.
private func mix(_ a: [CGFloat], _ b: [CGFloat], _ t: CGFloat) -> [CGFloat] {
    zip(a, b).map { $0 + ($1 - $0) * t }
}

/// The red, green, blue and alpha of the color, or the fallback gray when there is no color.
private func components(_ color: NSColor?, gray: CGFloat) -> [CGFloat] {
    guard let rgb = color?.usingColorSpace(.genericRGB) ?? color?.usingColorSpace(.deviceRGB) else { return [gray, gray, gray, 1] }
    return [rgb.redComponent, rgb.greenComponent, rgb.blueComponent, rgb.alphaComponent]
}

@objc(NSBitmapImageRepServices) @implementation
extension NSBitmapImageRep {
    /// The bitmap's extras, made when first needed.
    @nonobjc private final var extras: BitmapExtras {
        if let extras = objc_getAssociatedObject(self, &bitmapExtrasKey) as? BitmapExtras { return extras }
        let extras = BitmapExtras()
        objc_setAssociatedObject(self, &bitmapExtrasKey, extras, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        return extras
    }

    /// Bitmaps can be read from archives that check classes.
    @objc class var supportsSecureCoding: Bool { true }

    /// Renders the Core Image image's extent; an image with no finite extent gives one clear pixel.
    @objc(initWithCIImage:) convenience init(ciImage: CIImage) {
        let extent = ciImage.extent
        let finite = !extent.isInfinite && !extent.isEmpty
        let rendered = finite ? CIContext().createCGImage(ciImage, from: extent) : nil
        if let rendered {
            self.init(cgImage: rendered)
        } else {
            self.init(bitmapDataPlanes: nil, pixelsWide: 1, pixelsHigh: 1, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                      colorSpaceName: NSColorSpaceName(rawValue: "NSCalibratedRGBColorSpace"), bytesPerRow: 0, bitsPerPixel: 0)!
        }
    }

    /// The compression set, none until then, and a factor of 0.
    /// QUIRK: setting the compression property does not change what this answers, nor does setting the compression change the property; nor is the factor given with a compression reported back; observed on macOS 27.0.1, pinned by ImageServicesTests.
    @objc(getCompression:factor:) func getCompression(_ compression: UnsafeMutablePointer<NSBitmapImageRep.TIFFCompression>?, factor: UnsafeMutablePointer<Float>?) {
        compression?.pointee = extras.compression
        factor?.pointee = 0
    }

    /// Keeps the compression; the factor is kept for copies but not reported.
    @objc(setCompression:factor:) func setCompression(_ compression: NSBitmapImageRep.TIFFCompression, factor: Float) {
        extras.compression = compression
        extras.factor = factor
    }

    /// The pixels as a TIFF file with the compression.
    @objc(TIFFRepresentationUsingCompression:factor:)
    func tiffRepresentation(using comp: NSBitmapImageRep.TIFFCompression, factor: Float) -> Data? {
        guard let image = cgImage else { return nil }
        return imageFile(of: [image], type: "public.tiff", options: tiffOptions(comp))
    }

    /// A TIFF file with an image of each representation, uncompressed.
    @objc(TIFFRepresentationOfImageRepsInArray:) class func tiffRepresentationOfImageReps(in array: [NSImageRep]) -> Data? {
        imageFile(of: pictures(of: array), type: "public.tiff", options: [:])
    }

    /// A TIFF file with an image of each representation, compressed.
    @objc(TIFFRepresentationOfImageRepsInArray:usingCompression:factor:)
    class func tiffRepresentationOfImageReps(in array: [NSImageRep], using comp: NSBitmapImageRep.TIFFCompression, factor: Float) -> Data? {
        imageFile(of: pictures(of: array), type: "public.tiff", options: tiffOptions(comp))
    }

    /// The compressions offered: none, LZW, JPEG, PackBits and the two fax ones.
    /// QUIRK: the list is these six in this order; observed on macOS 27.0.1, pinned by ImageServicesTests.
    @objc(getTIFFCompressionTypes:count:)
    class func getTIFFCompressionTypes(_ list: UnsafeMutablePointer<UnsafePointer<NSBitmapImageRep.TIFFCompression>?>, count numTypes: UnsafeMutablePointer<Int>) {
        list.pointee = UnsafePointer(tiffCompressionTypes)
        numTypes.pointee = 6
    }

    /// The compression's name, as the system names it.
    @objc(localizedNameForTIFFCompressionType:) class func localizedName(forTIFFCompressionType compression: NSBitmapImageRep.TIFFCompression) -> String? {
        switch compression.rawValue {
        case 1: return "None"
        case 3: return "CCITT Group 3"
        case 4: return "CCITT Group 4"
        case 5: return "Lempel-Ziv & Welch"
        case 6: return "JPEG"
        case 32766: return "Obsolete NeXT 2bit"
        case 32773: return "PackBits"
        case 32865: return "Obsolete JPEG"
        default: return nil
        }
    }

    /// Whether the compression can be used: the fax ones only for one bit gray, the obsolete ones never.
    /// QUIRK: JPEG is answered as usable though it is not written any more; observed on macOS 27.0.1, pinned by ImageServicesTests.
    @objc(canBeCompressedUsing:) func canBeCompressed(using compression: NSBitmapImageRep.TIFFCompression) -> Bool {
        switch compression.rawValue {
        case 1, 5, 6, 32773: return true
        case 3, 4: return bitsPerSample == 1 && samplesPerPixel == 1
        default: return false
        }
    }

    /// Replaces each pixel's color by one mixed from the three colors by its gray level, keeping its alpha.
    @objc(colorizeByMappingGray:toColor:blackMapping:whiteMapping:)
    func colorize(byMappingGray midPoint: CGFloat, to midPointColor: NSColor?, blackMapping shadowColor: NSColor?, whiteMapping lightColor: NSColor?) {
        guard !isPlanar, bitsPerSample == 8 || bitsPerSample == 16, samplesPerPixel - (hasAlpha ? 1 : 0) == 3 else { return }
        let mid = min(max(midPoint, 0.0001), 0.9999)
        let dark = components(shadowColor, gray: 0), middle = components(midPointColor, gray: mid), light = components(lightColor, gray: 1)
        let device = colorSpaceName.rawValue == "NSDeviceRGBColorSpace"
        for y in 0..<pixelsHigh {
            for x in 0..<pixelsWide {
                guard let color = colorAt(x: x, y: y) else { continue }
                var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
                color.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
                let gray = 0.299 * red + 0.587 * green + 0.114 * blue
                let mapped = gray <= mid ? mix(dark, middle, gray / mid) : mix(middle, light, (gray - mid) / (1 - mid))
                let result = device ? NSColor(deviceRed: mapped[0], green: mapped[1], blue: mapped[2], alpha: alpha)
                    : NSColor(calibratedRed: mapped[0], green: mapped[1], blue: mapped[2], alpha: alpha)
                setColor(result, atX: x, y: y)
            }
        }
    }

    /// An empty bitmap, with no pixels until data is loaded into it.
    @objc(initForIncrementalLoad) convenience init(forIncrementalLoad: ()) {
        self.init(bitmapDataPlanes: nil, pixelsWide: 1, pixelsHigh: 1, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                  colorSpaceName: NSColorSpaceName(rawValue: "NSCalibratedRGBColorSpace"), bytesPerRow: 0, bitsPerPixel: 0)!
        pixelsWide = 0
        pixelsHigh = 0
        size = .zero
        extras.loadSource = CGImageSourceCreateIncremental(nil)
    }

    /// Reads the data that has arrived, all of it from the start each time.
    /// QUIRK: before the file is complete the answer is the number of rows ready, all of them once the image can be read, and once complete it is the completed status; data that is not an image answers invalid data from then on; observed on macOS 27.0.1, pinned by ImageServicesTests.
    @objc(incrementalLoadFromData:complete:) func incrementalLoad(from data: Data, complete: Bool) -> Int {
        let extras = extras
        guard !extras.loadFailed else { return NSBitmapImageRep.LoadStatus.invalidData.rawValue }
        let source = extras.loadSource ?? CGImageSourceCreateIncremental(nil)
        extras.loadSource = source
        CGImageSourceUpdateData(source, data as CFData, complete)
        let status = CGImageSourceGetStatus(source)
        let image = CGImageSourceGetCount(source) > 0 ? CGImageSourceCreateImageAtIndex(source, 0, nil) : nil
        switch status {
        case .statusComplete where image != nil:
            adopt(image!)
            if complete {
                extras.loadSource = nil
                return NSBitmapImageRep.LoadStatus.completed.rawValue
            }
            return pixelsHigh
        case .statusIncomplete where image != nil && !complete:
            adopt(image!)
            return pixelsHigh
        case .statusUnknownType where !complete:
            return data.count < 8 ? NSBitmapImageRep.LoadStatus.unknownType.rawValue : NSBitmapImageRep.LoadStatus.readingHeader.rawValue
        case .statusReadingHeader where !complete, .statusIncomplete where !complete:
            return NSBitmapImageRep.LoadStatus.readingHeader.rawValue
        case .statusReadingHeader, .statusIncomplete:
            return NSBitmapImageRep.LoadStatus.unexpectedEOF.rawValue
        default:
            extras.loadFailed = true
            return NSBitmapImageRep.LoadStatus.invalidData.rawValue
        }
    }

    /// Draws the pixels into a new bitmap of the color space: RGB with alpha, or gray without.
    @objc(bitmapImageRepByConvertingToColorSpace:renderingIntent:)
    func converting(to targetSpace: NSColorSpace, renderingIntent: NSColorRenderingIntent) -> NSBitmapImageRep? {
        guard let space = targetSpace.cgColorSpace, let image = cgImage else { return nil }
        let rgb = space.model == .rgb
        guard rgb || space.model == .monochrome,
              let converted = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: pixelsWide, pixelsHigh: pixelsHigh, bitsPerSample: 8,
                                               samplesPerPixel: rgb ? 4 : 1, hasAlpha: rgb, isPlanar: false,
                                               colorSpaceName: NSColorSpaceName(rawValue: rgb ? "NSCalibratedRGBColorSpace" : "NSCalibratedWhiteColorSpace"),
                                               bytesPerRow: 0, bitsPerPixel: 0),
              let base = converted.bitmapData,
              let context = CGContext(data: base, width: pixelsWide, height: pixelsHigh, bitsPerComponent: 8, bytesPerRow: converted.bytesPerRow,
                                      space: space, bitmapInfo: (rgb ? CGImageAlphaInfo.premultipliedLast : CGImageAlphaInfo.none).rawValue) else { return nil }
        let intents: [CGColorRenderingIntent] = [.defaultIntent, .absoluteColorimetric, .relativeColorimetric, .perceptual, .saturation]
        context.setRenderingIntent(intents.indices.contains(renderingIntent.rawValue) ? intents[renderingIntent.rawValue] : .defaultIntent)
        context.draw(image, in: CGRect(x: 0, y: 0, width: pixelsWide, height: pixelsHigh))
        converted.spaceOverride = space
        converted.isOpaque = !rgb || isOpaque
        converted.size = size
        return converted
    }

    /// A copy whose samples are read in the color space.
    @objc(bitmapImageRepByRetaggingWithColorSpace:) func retagging(with newSpace: NSColorSpace) -> NSBitmapImageRep? {
        guard let space = newSpace.cgColorSpace, space.numberOfComponents == samplesPerPixel - (hasAlpha ? 1 : 0),
              let copy = copy() as? NSBitmapImageRep else { return nil }
        copy.spaceOverride = space
        return copy
    }

    /// One file of the representations for the kinds that hold several images, else the first one's file.
    @objc(representationOfImageRepsInArray:usingType:properties:)
    class func representationOfImageReps(in imageReps: [NSImageRep], using storageType: NSBitmapImageRep.FileType, properties: [NSBitmapImageRep.PropertyKey: Any]) -> Data? {
        switch storageType {
        case .tiff: return imageFile(of: pictures(of: imageReps), type: "public.tiff", options: [:])
        case .gif: return imageFile(of: pictures(of: imageReps), type: "com.compuserve.gif", options: [:])
        default:
            guard let first = imageReps.first else { return nil }
            let bitmap = first as? NSBitmapImageRep ?? first.cgImage(forProposedRect: nil, context: nil, hints: nil).map(NSBitmapImageRep.init(cgImage:))
            return bitmap?.representation(using: storageType, properties: properties)
        }
    }

    /// Keeps the property, or takes it away for nil.
    @objc(setProperty:withValue:) func setProperty(_ property: NSBitmapImageRep.PropertyKey, withValue value: Any?) {
        extras.properties[property] = value
    }

    /// The property kept.
    @objc(valueForProperty:) func value(forProperty property: NSBitmapImageRep.PropertyKey) -> Any? {
        extras.properties[property]
    }

    /// A bitmap of the same layout with a copy of each plane.
    @objc(copyWithZone:) public override func copy(with zone: NSZone? = nil) -> Any {
        guard pixelsWide > 0, pixelsHigh > 0,
              let copy = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: pixelsWide, pixelsHigh: pixelsHigh, bitsPerSample: bitsPerSample,
                                          samplesPerPixel: samplesPerPixel, hasAlpha: hasAlpha, isPlanar: isPlanar, colorSpaceName: colorSpaceName,
                                          bitmapFormat: bitmapFormat, bytesPerRow: bytesPerRow, bitsPerPixel: bitsPerPixel) else {
            return NSBitmapImageRep(forIncrementalLoad: ())
        }
        var from = [UnsafeMutablePointer<UInt8>?](repeating: nil, count: 5), to = from
        getBitmapDataPlanes(&from)
        copy.getBitmapDataPlanes(&to)
        for plane in 0..<numberOfPlanes {
            if let source = from[plane], let target = to[plane] { memcpy(target, source, bytesPerPlane) }
        }
        copy.size = size
        copy.isOpaque = isOpaque
        copy.spaceOverride = spaceOverride
        copy.layoutDirection = layoutDirection
        copy.extras.compression = extras.compression
        copy.extras.factor = extras.factor
        copy.extras.properties = extras.properties
        return copy
    }

    /// Writes "NSTIFFRepresentation", a TIFF file whose resolution keeps the size, and the layout direction.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        if let image = cgImage {
            var options: [CFString: Any] = [:]
            if size.width > 0, size.height > 0 {
                options[kCGImagePropertyDPIWidth] = 72 * CGFloat(pixelsWide) / size.width
                options[kCGImagePropertyDPIHeight] = 72 * CGFloat(pixelsHigh) / size.height
            }
            if let file = imageFile(of: [image], type: "public.tiff", options: options) { coder.encode(file, forKey: "NSTIFFRepresentation") }
        }
        coder.encode(layoutDirection.rawValue + 1, forKey: "NSInternalLayoutDirection")
    }
}
#endif
