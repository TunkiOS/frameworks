#if os(macOS)
import Foundation
import AppKitPrivate
import CoreGraphics
import ImageIO

// A bitmap is a buffer of samples. Chunky bitmaps keep a pixel's samples side
// by side; planar ones have a plane for each sample. The code here lays the
// buffer out, hands out the bytes, and reads and writes single pixels; it
// knows no file formats.

/// How many color samples a color space has, or nil if the space is not known.
private func colorComponents(of space: String) -> Int? {
    switch space {
    case "NSDeviceRGBColorSpace", "NSCalibratedRGBColorSpace": return 3
    case "NSDeviceWhiteColorSpace", "NSCalibratedWhiteColorSpace", "NSDeviceBlackColorSpace", "NSCalibratedBlackColorSpace": return 1
    case "NSDeviceCMYKColorSpace": return 4
    default: return nil
    }
}

@objc @implementation
extension NSBitmapImageRep {
    private var bitmapFormatValue: NSBitmapImageRep.Format = []
    private var samplesValue = 0
    private var bitsPerPixelValue = 0
    private var bytesPerRowValue = 0
    private var planarValue = false
    private var ownedBuffer: UnsafeMutableRawPointer?
    @nonobjc private var planePointers = [UnsafeMutablePointer<UInt8>?](repeating: nil, count: 5)
    /// The color space the samples are in when it is not the one the color space name stands for; set for bitmaps made from images and for the ones drawn into by windows.
    @nonobjc var spaceOverride: CGColorSpace?

    /// Makes a bitmap, with a buffer of its own unless planes are given, and checks the numbers fit together.
    /// QUIRK: the system keeps a row's length a multiple of 32 bytes when the caller leaves it to the system (a 4 pixel wide RGBA row is 32 bytes, a 9 pixel wide one 64), and answers nil for numbers that do not fit; observed on macOS 27.0.1 with NSBitmapImageRep, pinned by ImageTests.
    @objc(initWithBitmapDataPlanes:pixelsWide:pixelsHigh:bitsPerSample:samplesPerPixel:hasAlpha:isPlanar:colorSpaceName:bitmapFormat:bytesPerRow:bitsPerPixel:)
    init?(bitmapDataPlanes planes: UnsafeMutablePointer<UnsafeMutablePointer<UInt8>?>?, pixelsWide width: Int, pixelsHigh height: Int,
          bitsPerSample bps: Int, samplesPerPixel spp: Int, hasAlpha alpha: Bool, isPlanar: Bool,
          colorSpaceName: NSColorSpaceName, bitmapFormat: NSBitmapImageRep.Format, bytesPerRow rBytes: Int, bitsPerPixel pBits: Int) {
        super.init()
        guard width > 0, height > 0, [1, 2, 4, 8, 16, 32].contains(bps),
              let components = colorComponents(of: colorSpaceName.rawValue),
              spp == components + (alpha ? 1 : 0) else { return nil }
        let bitsPerPixel = pBits != 0 ? pBits : (isPlanar ? bps : bps * spp)
        var rowBytes = rBytes
        if rowBytes == 0 {
            let packed = (width * bitsPerPixel + 7) / 8
            rowBytes = (packed + 31) / 32 * 32
        }
        let planeCount = isPlanar ? spp : 1
        let planeBytes = rowBytes * height
        pixelsWide = width
        pixelsHigh = height
        bitsPerSample = bps
        hasAlpha = alpha
        isOpaque = true
        self.colorSpaceName = colorSpaceName
        size = NSSize(width: width, height: height)
        bitmapFormatValue = bitmapFormat
        samplesValue = spp
        bitsPerPixelValue = bitsPerPixel
        bytesPerRowValue = rowBytes
        planarValue = isPlanar
        if let first = planes?.pointee {
            _ = first
            for index in 0..<planeCount { planePointers[index] = planes?[index] }
        } else if let buffer = calloc(max(1, planeBytes * planeCount), 1) {
            ownedBuffer = buffer
            for index in 0..<planeCount {
                planePointers[index] = (buffer + index * planeBytes).assumingMemoryBound(to: UInt8.self)
            }
        } else {
            return nil
        }
    }

    /// Makes a bitmap in the plain format.
    @objc(initWithBitmapDataPlanes:pixelsWide:pixelsHigh:bitsPerSample:samplesPerPixel:hasAlpha:isPlanar:colorSpaceName:bytesPerRow:bitsPerPixel:)
    convenience init?(bitmapDataPlanes planes: UnsafeMutablePointer<UnsafeMutablePointer<UInt8>?>?, pixelsWide width: Int, pixelsHigh height: Int,
                      bitsPerSample bps: Int, samplesPerPixel spp: Int, hasAlpha alpha: Bool, isPlanar: Bool,
                      colorSpaceName: NSColorSpaceName, bytesPerRow rBytes: Int, bitsPerPixel pBits: Int) {
        self.init(bitmapDataPlanes: planes, pixelsWide: width, pixelsHigh: height, bitsPerSample: bps, samplesPerPixel: spp,
                  hasAlpha: alpha, isPlanar: isPlanar, colorSpaceName: colorSpaceName, bitmapFormat: [],
                  bytesPerRow: rBytes, bitsPerPixel: pBits)
    }

    deinit { free(ownedBuffer) }

    // MARK: Image files

    /// The images of image file data as bitmaps.
    @nonobjc fileprivate static func bitmaps(from data: Data) -> [NSBitmapImageRep] {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else { return [] }
        return (0..<CGImageSourceGetCount(source)).compactMap { index in
            CGImageSourceCreateImageAtIndex(source, index, nil).map { NSBitmapImageRep(cgImage: $0) }
        }
    }

    /// Makes a bitmap of the first image in the data.
    @objc(initWithData:) convenience init?(data: Data) {
        guard let first = Self.bitmaps(from: data).first, let image = first.cgImage else { return nil }
        self.init(cgImage: image)
    }

    /// A bitmap of the first image in the data.
    @objc(imageRepWithData:) class func imageRep(with data: Data) -> Self? { Self(data: data) }

    /// A bitmap of each image in the data.
    @objc(imageRepsWithData:) class func imageReps(with data: Data) -> [NSImageRep] { bitmaps(from: data) }

    /// The bitmap written as an image file. ImageIO writes the file, so the kinds are the ones it can write.
    @objc(representationUsingType:properties:)
    func representation(using storageType: NSBitmapImageRep.FileType, properties: [NSBitmapImageRep.PropertyKey: Any]) -> Data? {
        guard let kind = ImageFileType(rawValue: storageType.rawValue), let image = cgImage else { return nil }
        let data = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(data, kind.identifier as CFString, 1, nil) else { return nil }
        var options: [CFString: Any] = [:]
        if kind.isLossy, let factor = properties[NSBitmapImageRep.PropertyKey(rawValue: "NSImageCompressionFactor")] as? NSNumber {
            options[kCGImageDestinationLossyCompressionQuality] = ImageFileType.clampedQuality(factor.doubleValue)
        }
        CGImageDestinationAddImage(destination, image, options as CFDictionary)
        return CGImageDestinationFinalize(destination) ? data as Data : nil
    }

    /// The bitmap written as a TIFF file.
    @objc(TIFFRepresentation) var tiffRepresentation: Data? { representation(using: .tiff, properties: [:]) }


    /// Makes a bitmap of an image's pixels, drawn into a buffer of eight bit RGBA with the color multiplied by the alpha.
    @objc(initWithCGImage:) convenience init(cgImage: CGImage) {
        let width = max(cgImage.width, 1), height = max(cgImage.height, 1)
        self.init(bitmapDataPlanes: nil, pixelsWide: width, pixelsHigh: height, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true,
                  isPlanar: false, colorSpaceName: NSColorSpaceName(rawValue: "NSCalibratedRGBColorSpace"), bytesPerRow: 0, bitsPerPixel: 0)!
        isOpaque = false
        var space = CGColorSpace(name: CGColorSpace.sRGB)!
        if let own = cgImage.colorSpace, own.model == .rgb { space = own }
        spaceOverride = space
        if drawn(cgImage, in: space) == false {
            spaceOverride = CGColorSpace(name: CGColorSpace.sRGB)
            _ = drawn(cgImage, in: spaceOverride!)
        }
    }

    /// Lays the bitmap out again as eight bit RGBA of the image's size, with
    /// a buffer of its own, and draws the image into it; for a bitmap whose
    /// pixels arrive after it is made.
    @nonobjc final func adopt(_ image: CGImage) {
        let width = max(image.width, 1), height = max(image.height, 1)
        let rowBytes = (width * 4 + 31) / 32 * 32
        guard let buffer = calloc(rowBytes * height, 1) else { return }
        free(ownedBuffer)
        ownedBuffer = buffer
        planePointers = [UnsafeMutablePointer<UInt8>?](repeating: nil, count: 5)
        planePointers[0] = buffer.assumingMemoryBound(to: UInt8.self)
        pixelsWide = width
        pixelsHigh = height
        bitsPerSample = 8
        hasAlpha = true
        isOpaque = false
        colorSpaceName = NSColorSpaceName(rawValue: "NSCalibratedRGBColorSpace")
        size = NSSize(width: width, height: height)
        bitmapFormatValue = []
        samplesValue = 4
        bitsPerPixelValue = 32
        bytesPerRowValue = rowBytes
        planarValue = false
        var space = CGColorSpace(name: CGColorSpace.sRGB)!
        if let own = image.colorSpace, own.model == .rgb { space = own }
        spaceOverride = space
        if !drawn(image, in: space) {
            spaceOverride = CGColorSpace(name: CGColorSpace.sRGB)
            _ = drawn(image, in: spaceOverride!)
        }
    }

    /// Draws the image over the whole buffer; false if there is no bitmap context in that color space.
    @nonobjc private final func drawn(_ image: CGImage, in space: CGColorSpace) -> Bool {
        guard let base = planePointers[0],
              let context = CGContext(data: base, width: pixelsWide, height: pixelsHigh, bitsPerComponent: 8, bytesPerRow: bytesPerRowValue,
                                      space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
        memset(base, 0, bytesPerRowValue * pixelsHigh)
        context.draw(image, in: CGRect(x: 0, y: 0, width: pixelsWide, height: pixelsHigh))
        return true
    }

    /// How CoreGraphics reads the pixels, or nil if it cannot: only chunky eight bit RGB and gray, with the alpha first or last, in the layouts it has contexts or images for. A context also needs the color multiplied by the alpha and four bytes for an RGB pixel.
    @nonobjc final func cgLayout(forContext: Bool) -> (info: CGBitmapInfo, space: CGColorSpace, bitsPerPixel: Int)? {
        guard !planarValue, bitsPerSample == 8, !bitmapFormatValue.contains(.floatingPointSamples), planePointers[0] != nil else { return nil }
        let alpha = hasAlpha, first = bitmapFormatValue.contains(.alphaFirst), plain = bitmapFormatValue.contains(.alphaNonpremultiplied)
        let colors = samplesValue - (alpha ? 1 : 0)
        guard colors == 1 || colors == 3, bitsPerPixelValue == samplesValue * 8 || (colors == 3 && !alpha && bitsPerPixelValue == 32) else { return nil }
        if forContext && alpha && plain { return nil }
        var space: CGColorSpace?
        let name = colorSpaceName.rawValue
        if let spaceOverride { space = spaceOverride } else if colors == 3 {
            space = name == "NSDeviceRGBColorSpace" ? CGColorSpaceCreateDeviceRGB() : (CGColorSpace(name: "kCGColorSpaceGenericRGB" as CFString) ?? CGColorSpace(name: CGColorSpace.sRGB))
        } else {
            space = name == "NSDeviceWhiteColorSpace" ? CGColorSpaceCreateDeviceGray() : CGColorSpace(name: CGColorSpace.genericGrayGamma2_2)
        }
        guard let space, space.numberOfComponents == colors else { return nil }
        var info: CGImageAlphaInfo
        if alpha {
            info = plain ? (first ? .first : .last) : (first ? .premultipliedFirst : .premultipliedLast)
        } else if bitsPerPixelValue == 32 {
            info = first ? .noneSkipFirst : .noneSkipLast
        } else {
            info = .none
        }
        return (CGBitmapInfo(rawValue: info.rawValue), space, bitsPerPixelValue)
    }

    /// A bitmap context drawing into the pixels, or nil if the layout has none. Its user space is in points, as the size says.
    @nonobjc final func makeCGContext() -> CGContext? {
        guard let layout = cgLayout(forContext: true), let base = planePointers[0],
              let context = CGContext(data: base, width: pixelsWide, height: pixelsHigh, bitsPerComponent: 8, bytesPerRow: bytesPerRowValue,
                                      space: layout.space, bitmapInfo: layout.info.rawValue) else { return nil }
        if size.width > 0, size.height > 0, size != NSSize(width: pixelsWide, height: pixelsHigh) {
            context.scaleBy(x: CGFloat(pixelsWide) / size.width, y: CGFloat(pixelsHigh) / size.height)
        }
        return context
    }

    /// The pixels as an image, copied now.
    @objc(CGImage) var cgImage: CGImage? {
        @objc(CGImage) get {
            guard let layout = cgLayout(forContext: false), let base = planePointers[0] else { return nil }
            let data = Data(bytes: base, count: bytesPerRowValue * pixelsHigh)
            guard let provider = CGDataProvider(data: data as CFData) else { return nil }
            return CGImage(width: pixelsWide, height: pixelsHigh, bitsPerComponent: 8, bitsPerPixel: layout.bitsPerPixel, bytesPerRow: bytesPerRowValue,
                           space: layout.space, bitmapInfo: layout.info, provider: provider, decode: nil, shouldInterpolate: true, intent: .defaultIntent)
        }
    }

    /// The image of the pixels.
    @objc(CGImageForProposedRect:context:hints:) public override func cgImage(forProposedRect proposedDestRect: UnsafeMutablePointer<NSRect>?, context referenceContext: NSGraphicsContext?, hints: [NSImageRep.HintKey: Any]?) -> CGImage? { cgImage }

    /// The layout options.
    @objc var bitmapFormat: NSBitmapImageRep.Format { bitmapFormatValue }
    /// The samples in a pixel.
    @objc var samplesPerPixel: Int { samplesValue }
    /// The bits of a pixel.
    @objc var bitsPerPixel: Int { bitsPerPixelValue }
    /// The bytes in a row of a plane.
    @objc var bytesPerRow: Int { bytesPerRowValue }
    /// The bytes in a plane.
    @objc var bytesPerPlane: Int { bytesPerRowValue * pixelsHigh }
    /// One plane, or one for each sample.
    @objc var numberOfPlanes: Int { planarValue ? samplesValue : 1 }
    /// Whether the samples are in planes of their own.
    @objc(planar) var isPlanar: Bool { @objc(isPlanar) get { planarValue } }
    /// The first plane.
    @objc var bitmapData: UnsafeMutablePointer<UInt8>? { planePointers[0] }

    /// Fills the five slots with the planes, the unused ones nil.
    @objc(getBitmapDataPlanes:) func getBitmapDataPlanes(_ data: UnsafeMutablePointer<UnsafeMutablePointer<UInt8>?>) {
        for index in 0..<5 { data[index] = planePointers[index] }
    }

    // MARK: Pixels

    /// Where the pixel's first byte is, if the point is inside and the layout is the chunky 8 or 16 bit one color access supports.
    @nonobjc private final func pixelOffset(x: Int, y: Int) -> Int? {
        guard x >= 0, y >= 0, x < pixelsWide, y < pixelsHigh, !planarValue, bitsPerSample == 8 || bitsPerSample == 16,
              bitsPerPixelValue == bitsPerSample * samplesValue, planePointers[0] != nil else { return nil }
        return y * bytesPerRowValue + x * (bitsPerPixelValue / 8)
    }

    /// One sample as a fraction of its largest value.
    private func readSample(_ base: UnsafeMutablePointer<UInt8>, offset: Int, index: Int) -> CGFloat {
        if bitsPerSample == 8 { return CGFloat(base[offset + index]) / 255 }
        let value = UnsafeRawPointer(base + offset).loadUnaligned(fromByteOffset: index * 2, as: UInt16.self)
        return CGFloat(value) / 65535
    }

    /// Writes a fraction as a sample, cutting off what does not fit.
    private func writeSample(_ base: UnsafeMutablePointer<UInt8>, offset: Int, index: Int, value: CGFloat) {
        let clamped = min(max(value, 0), 1)
        if bitsPerSample == 8 {
            base[offset + index] = UInt8(clamped * 255)
        } else {
            UnsafeMutableRawPointer(base + offset).storeBytes(of: UInt16(clamped * 65535), toByteOffset: index * 2, as: UInt16.self)
        }
    }

    /// The color of a pixel, in the bitmap's own color space.
    /// QUIRK: a sample is set by truncating, not rounding (an alpha of 0.5 is stored as 127), and reading divides the premultiplied color by the alpha again, so a half transparent pixel reads back slightly off (0.496063 for 0.5); observed on macOS 27.0.1 with setColor and colorAt, pinned by ImageTests.
    @objc(colorAtX:y:) func colorAt(x: Int, y: Int) -> NSColor? {
        guard let offset = pixelOffset(x: x, y: y), let base = planePointers[0], let components = colorComponents(of: colorSpaceName.rawValue), components != 4 else { return nil }
        let alphaFirst = bitmapFormatValue.contains(.alphaFirst)
        let first = hasAlpha && alphaFirst ? 1 : 0
        var alpha: CGFloat = 1
        if hasAlpha { alpha = readSample(base, offset: offset, index: alphaFirst ? 0 : components) }
        var color = (0..<components).map { readSample(base, offset: offset, index: first + $0) }
        if hasAlpha, !bitmapFormatValue.contains(.alphaNonpremultiplied) {
            color = color.map { alpha > 0 ? min($0 / alpha, 1) : 0 }
        }
        switch colorSpaceName.rawValue {
        case "NSDeviceRGBColorSpace": return NSColor(deviceRed: color[0], green: color[1], blue: color[2], alpha: alpha)
        case "NSCalibratedRGBColorSpace": return NSColor(calibratedRed: color[0], green: color[1], blue: color[2], alpha: alpha)
        case "NSDeviceWhiteColorSpace", "NSDeviceBlackColorSpace": return NSColor(deviceWhite: color[0], alpha: alpha)
        default: return NSColor(calibratedWhite: color[0], alpha: alpha)
        }
    }

    /// Stores the color; the color must be in the bitmap's space (an RGB color for an RGB bitmap, a gray for a gray one), or its missing components are stored as 0.
    @objc(setColor:atX:y:) func setColor(_ color: NSColor, atX x: Int, y: Int) {
        guard let offset = pixelOffset(x: x, y: y), let base = planePointers[0], let components = colorComponents(of: colorSpaceName.rawValue), components != 4 else { return }
        var values: [CGFloat]
        var alpha: CGFloat = 1
        if components == 3 {
            var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0
            color.getRed(&r, green: &g, blue: &b, alpha: &alpha)
            values = [r, g, b]
        } else {
            var w: CGFloat = 0
            color.getWhite(&w, alpha: &alpha)
            values = [w]
        }
        if hasAlpha, !bitmapFormatValue.contains(.alphaNonpremultiplied) { values = values.map { $0 * alpha } }
        let alphaFirst = bitmapFormatValue.contains(.alphaFirst)
        let first = hasAlpha && alphaFirst ? 1 : 0
        for (index, value) in values.enumerated() { writeSample(base, offset: offset, index: first + index, value: value) }
        if hasAlpha { writeSample(base, offset: offset, index: alphaFirst ? 0 : components, value: alpha) }
    }

    /// Reads the raw samples of a pixel; a pixel outside the bitmap gives zeros.
    @objc(getPixel:atX:y:) func getPixel(_ p: UnsafeMutablePointer<UInt>, atX x: Int, y: Int) {
        guard let offset = pixelOffset(x: x, y: y), let base = planePointers[0] else {
            for index in 0..<samplesValue { p[index] = 0 }
            return
        }
        for index in 0..<samplesValue {
            if bitsPerSample == 8 {
                p[index] = UInt(base[offset + index])
            } else {
                p[index] = UInt(UnsafeRawPointer(base + offset).loadUnaligned(fromByteOffset: index * 2, as: UInt16.self))
            }
        }
    }

    /// Writes the raw samples of a pixel, cutting each to the sample size; nothing happens outside the bitmap.
    @objc(setPixel:atX:y:) func setPixel(_ p: UnsafeMutablePointer<UInt>, atX x: Int, y: Int) {
        guard let offset = pixelOffset(x: x, y: y), let base = planePointers[0] else { return }
        for index in 0..<samplesValue {
            if bitsPerSample == 8 {
                base[offset + index] = UInt8(truncatingIfNeeded: p[index])
            } else {
                UnsafeMutableRawPointer(base + offset).storeBytes(of: UInt16(truncatingIfNeeded: p[index]), toByteOffset: index * 2, as: UInt16.self)
            }
        }
    }
}
#endif
