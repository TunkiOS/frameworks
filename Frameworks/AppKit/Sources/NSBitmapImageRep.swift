#if os(macOS)
import Foundation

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
