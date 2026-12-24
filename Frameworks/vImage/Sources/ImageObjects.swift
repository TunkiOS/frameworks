import CoreGraphics
import CoreVideo
import ObjectiveC
import vImagePrivate

// The bridges to Core Graphics and Core Video: converters between formats described by vImage_CGImageFormat and by
// vImageCVImageFormat, images made from buffers and buffers from images, and the buffers of pixel buffers. The
// formats and the conversions themselves are the private module's; what is here holds the other frameworks' objects.
//
// A converter and a video image format are objects, as the system's are: Swift keeps and lets go of them as objects.

/// What a vImageCVImageFormat is.
final class VideoFormatObject: NSObject {
    let model: VideoImageFormat
    var chromaSiting: CFString?
    var colorSpace: CGColorSpace?

    init(_ model: VideoImageFormat, chromaSiting: CFString?, colorSpace: CGColorSpace?) {
        self.model = model
        self.chromaSiting = chromaSiting
        self.colorSpace = colorSpace
    }

    var side: (ConversionSide, Int) {
        model.side(colors: colorSpace?.numberOfComponents, hasChromaSiting: chromaSiting != nil)
    }
}

/// What a vImageConverter is.
final class ConverterObject: NSObject {
    let converter: PixelConverter
    init(_ converter: PixelConverter) { self.converter = converter }
}

/// The object behind a reference a program holds, if it is one of ours.
@inline(__always) func videoFormat<Reference: AnyObject>(_ reference: Reference?) -> VideoFormatObject? {
    reference.flatMap { $0 as AnyObject as? VideoFormatObject }
}

@inline(__always) func converterObject<Reference: AnyObject>(_ reference: Reference?) -> ConverterObject? {
    reference.flatMap { $0 as AnyObject as? ConverterObject }
}

/// An object of ours as the reference a program holds, which it lets go of.
@inline(__always) func reference<Reference: AnyObject>(_ object: NSObject?) -> Unmanaged<Reference>? {
    object.map { Unmanaged<Reference>.fromOpaque(Unmanaged.passRetained($0).toOpaque()) }
}

// MARK: Video image formats

func makeVideoFormat(_ code: UInt32, matrix: UnsafeRawPointer?, chromaSiting: CFString?, colorSpace: CGColorSpace?,
                     alphaIsOne: Int32) -> VideoFormatObject? {
    guard let format = VideoFormat.named(code) else { return nil }
    let chunky = !format.isYCbCr
    // A color space must have the format's colors.
    if let colorSpace, chunky, colorSpace.numberOfComponents != format.colors { return nil }
    // A matrix and the place of chroma are Y'CbCr's alone.
    return VideoFormatObject(VideoImageFormat(format, matrix: matrix, alphaIsOne: alphaIsOne),
                             chromaSiting: chunky ? nil : chromaSiting, colorSpace: colorSpace)
}

/// The format of a pixel buffer, from what is attached to it. Where a Y'CbCr buffer says nothing, Rec. 601 and
/// chroma in the middle are taken.
func makeVideoFormat(of buffer: CVPixelBuffer?) -> VideoFormatObject? {
    guard let buffer, let format = VideoFormat.named(CVPixelBufferGetPixelFormatType(buffer)) else { return nil }
    var matrix: UnsafeRawPointer?, chromaSiting: CFString?
    if format.isYCbCr {
        matrix = UnsafeRawPointer(kvImage_ARGBToYpCbCrMatrix_ITU_R_601_4)
        if let value = CVBufferCopyAttachment(buffer, kCVImageBufferYCbCrMatrixKey, nil), CFEqual(value, kCVImageBufferYCbCrMatrix_ITU_R_709_2) {
            matrix = UnsafeRawPointer(kvImage_ARGBToYpCbCrMatrix_ITU_R_709_2)
        }
        if let value = CVBufferCopyAttachment(buffer, kCVImageBufferChromaLocationTopFieldKey, nil), CFGetTypeID(value) == CFStringGetTypeID() {
            chromaSiting = unsafeDowncast(value, to: CFString.self)
        }
        chromaSiting = chromaSiting ?? kCVImageBufferChromaLocation_Center
    }
    let colorSpace = CVImageBufferGetColorSpace(buffer)?.takeUnretainedValue() ?? (format.colors == 3 ? CGColorSpaceCreateDeviceRGB() : nil)
    return makeVideoFormat(format.code, matrix: matrix, chromaSiting: chromaSiting, colorSpace: colorSpace, alphaIsOne: 0)
}

// MARK: Converters

/// How many colors a format's color space has. With no color space, three.
func colors(_ format: vImage_CGImageFormat) -> Int {
    format.colorSpace?.takeUnretainedValue().numberOfComponents ?? 3
}

/// A format described by its bits as one side of a conversion.
func side(_ format: UnsafePointer<vImage_CGImageFormat>?) -> (ConversionSide, Int) {
    guard let format = format?.pointee else { return (ConversionSide(), Failure.nullPointerArgument) }
    if format.decode != nil { return (ConversionSide(), Failure.invalidParameter) }
    return ConversionSide.chunky(bitsPerComponent: format.bitsPerComponent, bitsPerPixel: format.bitsPerPixel, colors: colors(format),
                                 bitmapInfo: format.bitmapInfo.rawValue)
}

/// A converter between two sides, or the first failure of either.
func makeConverter(_ source: (ConversionSide, Int), _ destination: @autoclosure () -> (ConversionSide, Int),
                   background: UnsafePointer<CGFloat>?) -> (ConverterObject?, Int) {
    if source.1 != 0 { return (nil, source.1) }
    let destination = destination()
    if destination.1 != 0 { return (nil, destination.1) }
    let color = background.map { (Double($0[0]), Double($0[1]), Double($0[2])) }
    return (ConverterObject(PixelConverter(from: source.0, to: destination.0, background: color)), Failure.none)
}

/// Gives a program its converter, and the failure where it asked for one.
func hand(_ made: (ConverterObject?, Int), _ error: UnsafeMutablePointer<vImage_Error>?) -> Unmanaged<vImageConverter>? {
    error?.pointee = made.1
    return reference(made.0)
}

@inline(__always) func plane(_ buffers: UnsafePointer<vImage_Buffer>, at index: Int) -> Plane {
    Plane(data: buffers[index].data, height: Int(bitPattern: buffers[index].height), width: Int(bitPattern: buffers[index].width),
          rowBytes: buffers[index].rowBytes)
}

func convert(_ converter: ConverterObject?, _ sources: UnsafePointer<vImage_Buffer>?, _ destinations: UnsafePointer<vImage_Buffer>?,
             flags: vImage_Flags) -> vImage_Error {
    if flags & Flag.getTempBufferSize != 0 { return 0 }
    guard let converter, let sources, let destinations else { return Failure.nullPointerArgument }
    return converter.converter.convert({ plane(sources, at: $0) }, into: { plane(destinations, at: $0) })
}

// MARK: Images

/// Gives a buffer memory for so many pixels, each row a multiple of 16 bytes.
func allocate(_ buffer: UnsafeMutablePointer<vImage_Buffer>, width: Int, height: Int, bitsPerPixel: UInt32) -> Int {
    let rowBytes = ((width * Int(bitsPerPixel) + 7) / 8 + 15) / 16 * 16
    buffer.pointee.width = vImagePixelCount(width)
    buffer.pointee.height = vImagePixelCount(height)
    buffer.pointee.rowBytes = rowBytes
    buffer.pointee.data = malloc(max(rowBytes * height, 1))
    return buffer.pointee.data != nil ? Failure.none : Failure.memoryAllocation
}

func initialize(_ buffer: UnsafeMutablePointer<vImage_Buffer>?, _ format: UnsafeMutablePointer<vImage_CGImageFormat>?,
                background: UnsafePointer<CGFloat>?, image: CGImage?, flags: vImage_Flags) -> vImage_Error {
    guard let buffer, let format, let image else { return Failure.nullPointerArgument }
    if format.pointee.decode != nil { return Failure.invalidParameter }
    var source = vImage_CGImageFormat(bitsPerComponent: UInt32(image.bitsPerComponent), bitsPerPixel: UInt32(image.bitsPerPixel),
                                      colorSpace: image.colorSpace.map { Unmanaged.passUnretained($0) }, bitmapInfo: image.bitmapInfo,
                                      version: 0, decode: nil, renderingIntent: image.renderingIntent)
    if format.pointee.bitsPerComponent == 0 {
        // The image's own format, whose color space the program lets go of.
        format.pointee = source
        _ = format.pointee.colorSpace?.retain()
    }
    let allocates = flags & Flag.noAllocate == 0
    let (made, failure) = makeConverter(side(&source), side(format), background: background)
    guard let made else {
        if allocates { buffer.pointee.data = nil }
        return failure
    }
    guard let data = image.dataProvider?.data else { return Failure.invalidImageObject }
    let width = image.width, height = image.height
    if !allocates {
        if buffer.pointee.width < width || buffer.pointee.height < height { return Failure.bufferSizeMismatch }
    } else {
        let failure = allocate(buffer, width: width, height: height, bitsPerPixel: format.pointee.bitsPerPixel)
        if failure != 0 { return failure }
    }
    if flags & Flag.getTempBufferSize != 0 { return 0 }
    let from = Plane(data: UnsafeMutableRawPointer(mutating: CFDataGetBytePtr(data)), height: height, width: width, rowBytes: image.bytesPerRow)
    let to = Plane(data: buffer.pointee.data, height: height, width: width, rowBytes: buffer.pointee.rowBytes)
    let result = made.converter.convert({ _ in from }, into: { _ in to })
    if result != 0 && allocates {
        free(buffer.pointee.data)
        buffer.pointee.data = nil
    }
    return result
}

/// The memory an image made from a buffer shows, and how it is given back when the image is done with it.
final class ImageBytes {
    var callback: (@convention(c) (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> Void)?
    var userData: UnsafeMutableRawPointer?
    var data: UnsafeMutableRawPointer?

    func giveBack() {
        if let callback { callback(userData, data) } else { free(data) }
    }
}

func makeImage(_ buffer: UnsafePointer<vImage_Buffer>?, _ format: UnsafePointer<vImage_CGImageFormat>?,
               callback: (@convention(c) (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> Void)?, userData: UnsafeMutableRawPointer?,
               flags: vImage_Flags, error: UnsafeMutablePointer<vImage_Error>?) -> Unmanaged<CGImage>? {
    guard let buffer = buffer?.pointee, let format = format?.pointee, let data = buffer.data else {
        error?.pointee = Failure.nullPointerArgument
        return nil
    }
    let failure = PixelLayout.describe(bitsPerComponent: format.bitsPerComponent, bitsPerPixel: format.bitsPerPixel, colors: colors(format),
                                       bitmapInfo: format.bitmapInfo.rawValue).1
    if failure != 0 {
        error?.pointee = failure
        return nil
    }
    let width = Int(bitPattern: buffer.width), height = Int(bitPattern: buffer.height)
    let bytes = ImageBytes()
    var rowBytes = buffer.rowBytes
    if flags & Flag.noAllocate != 0 {
        // The image takes the buffer's memory, and the callback, or free, gives it back.
        (bytes.callback, bytes.userData, bytes.data) = (callback, userData, data)
    } else {
        rowBytes = (width * Int(format.bitsPerPixel) + 7) / 8
        guard let copy = malloc(max(rowBytes * height, 1)) else {
            error?.pointee = Failure.memoryAllocation
            return nil
        }
        for y in 0..<height { (copy + y * rowBytes).copyMemory(from: data + y * buffer.rowBytes, byteCount: rowBytes) }
        bytes.data = copy
    }
    let info = Unmanaged.passRetained(bytes)
    guard let provider = CGDataProvider(dataInfo: info.toOpaque(), data: bytes.data.unsafelyUnwrapped, size: rowBytes * height,
                                        releaseData: { info, _, _ in
                                            info.map { Unmanaged<ImageBytes>.fromOpaque($0).takeRetainedValue().giveBack() }
                                        }) else {
        info.takeRetainedValue().giveBack()
        error?.pointee = Failure.memoryAllocation
        return nil
    }
    let image = CGImage(width: width, height: height, bitsPerComponent: Int(format.bitsPerComponent), bitsPerPixel: Int(format.bitsPerPixel),
                        bytesPerRow: rowBytes, space: format.colorSpace?.takeUnretainedValue() ?? CGColorSpaceCreateDeviceRGB(),
                        bitmapInfo: format.bitmapInfo, provider: provider, decode: nil, shouldInterpolate: false,
                        intent: format.renderingIntent)
    error?.pointee = image != nil ? Failure.none : Failure.invalidImageFormat
    return image.map { Unmanaged.passRetained($0) }
}

// MARK: Pixel buffers

/// Points buffers at a locked pixel buffer's planes, in a side's order.
func describe(_ pixelBuffer: CVPixelBuffer, for side: ConversionSide, in buffers: UnsafeMutablePointer<vImage_Buffer>) -> Int {
    let width = vImagePixelCount(CVPixelBufferGetWidth(pixelBuffer)), height = vImagePixelCount(CVPixelBufferGetHeight(pixelBuffer))
    if side.isBiplanar {
        for plane in 0..<2 {
            // Both at the picture's size.
            buffers[plane] = vImage_Buffer(data: CVPixelBufferGetBaseAddressOfPlane(pixelBuffer, plane), height: height, width: width,
                                           rowBytes: CVPixelBufferGetBytesPerRowOfPlane(pixelBuffer, plane))
            if buffers[plane].data == nil { return Failure.invalidImageObject }
        }
        return Failure.none
    }
    buffers[0] = vImage_Buffer(data: CVPixelBufferGetBaseAddress(pixelBuffer), height: height, width: width,
                               rowBytes: CVPixelBufferGetBytesPerRow(pixelBuffer))
    return buffers[0].data != nil ? Failure.none : Failure.invalidImageObject
}

/// Describes a pixel buffer's planes for a copy by a converter, one of whose sides it is.
func initializeForCopy(_ buffers: UnsafeMutablePointer<vImage_Buffer>?, _ converter: ConverterObject?, source: Bool,
                       _ pixelBuffer: CVPixelBuffer?, flags: vImage_Flags) -> vImage_Error {
    guard let converter else { return Failure.nullPointerArgument }
    guard let buffers else { return Failure.nullPointerArgument }
    guard let pixelBuffer else { return Failure.none }
    let side = source ? converter.converter.source : converter.converter.destination
    if flags & Flag.noAllocate == 0 || !side.isVideo { return Failure.invalidParameter }
    return describe(pixelBuffer, for: side, in: buffers)
}

func initialize(_ buffer: UnsafeMutablePointer<vImage_Buffer>?, _ wanted: UnsafeMutablePointer<vImage_CGImageFormat>?,
                pixelBuffer: CVPixelBuffer?, format: VideoFormatObject?, background: UnsafePointer<CGFloat>?,
                flags: vImage_Flags) -> vImage_Error {
    guard let buffer else { return Failure.invalidParameter }
    guard let pixelBuffer else { return Failure.invalidImageObject }
    guard let wanted else { return Failure.invalidImageFormat }
    guard let format = format ?? makeVideoFormat(of: pixelBuffer) else { return Failure.invalidCVImageFormat }
    let (made, failure) = makeConverter(format.side, side(wanted), background: background)
    guard let made else { return failure }
    if CVPixelBufferLockBaseAddress(pixelBuffer, .readOnly) != 0 { return Failure.invalidImageObject }
    defer { CVPixelBufferUnlockBaseAddress(pixelBuffer, .readOnly) }
    let allocates = flags & Flag.noAllocate == 0
    return withUnsafeTemporaryAllocation(of: vImage_Buffer.self, capacity: 2) { planes in
        let planes = planes.baseAddress.unsafelyUnwrapped
        var result = describe(pixelBuffer, for: made.converter.source, in: planes)
        if result != 0 { return result }
        if !allocates {
            if buffer.pointee.width != planes[0].width || buffer.pointee.height != planes[0].height { return Failure.bufferSizeMismatch }
        } else {
            result = allocate(buffer, width: Int(planes[0].width), height: Int(planes[0].height), bitsPerPixel: wanted.pointee.bitsPerPixel)
            if result != 0 { return result }
        }
        result = convert(made, planes, buffer, flags: flags)
        if result != 0 && allocates {
            free(buffer.pointee.data)
            buffer.pointee.data = nil
        }
        return result
    }
}

func copy(_ buffer: UnsafePointer<vImage_Buffer>?, _ bufferFormat: UnsafePointer<vImage_CGImageFormat>?, to pixelBuffer: CVPixelBuffer?,
          format: VideoFormatObject?, background: UnsafePointer<CGFloat>?, flags: vImage_Flags) -> vImage_Error {
    guard let buffer else { return Failure.nullPointerArgument }
    guard let pixelBuffer else { return Failure.invalidImageObject }
    guard let bufferFormat else { return Failure.invalidImageFormat }
    guard let format = format ?? makeVideoFormat(of: pixelBuffer) else { return Failure.invalidCVImageFormat }
    if bufferFormat.pointee.colorSpace == nil {
        return Failure.invalidImageFormat
    }
    let (made, failure) = makeConverter(side(bufferFormat), format.side, background: background)
    guard let made else { return failure }
    if CVPixelBufferLockBaseAddress(pixelBuffer, []) != 0 { return Failure.invalidImageObject }
    defer { CVPixelBufferUnlockBaseAddress(pixelBuffer, []) }
    return withUnsafeTemporaryAllocation(of: vImage_Buffer.self, capacity: 2) { planes in
        let planes = planes.baseAddress.unsafelyUnwrapped
        let result = describe(pixelBuffer, for: made.converter.destination, in: planes)
        if result != 0 { return result }
        if buffer.pointee.width != planes[0].width || buffer.pointee.height != planes[0].height { return Failure.bufferSizeMismatch }
        return convert(made, buffer, planes, flags: flags)
    }
}
