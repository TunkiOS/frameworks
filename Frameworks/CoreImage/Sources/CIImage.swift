import CoreGraphics
import CoreImagePrivate
import CoreVideo
import Foundation
import ImageIO
import Metal

/// What a `CIImage` keeps besides its recipe.
final class ImageData {
    var node = ImageNode.empty
    /// The `CGImage` the image was made from.
    var cgImage: CGImage?
    var properties: [String: Any] = [:]
    var url: URL?
    var colorSpace: CGColorSpace?
    /// The color of an image that is one color, for archiving.
    var color: CIColor?
    var opaque = false
    var headroom: Float = 1
    var averageLightLevel: Float = 0
}

/// Whether a `CGImage` has no alpha at all.
private func isOpaque(_ image: CGImage) -> Bool {
    switch image.alphaInfo {
    case .none, .noneSkipFirst, .noneSkipLast: return true
    default: return false
    }
}

/// The pixel format types of Core Video buffers that are read and written, with their Core Image format numbers.
private func formatCode(of buffer: CVPixelBuffer) -> Int32? {
    switch CVPixelBufferGetPixelFormatType(buffer) {
    case kCVPixelFormatType_32BGRA: return 266
    case kCVPixelFormatType_32ARGB: return 265
    case kCVPixelFormatType_32RGBA: return 264
    default: return nil
    }
}

/// The pixels of a pixel buffer, copied; nil for one of a format that is not read.
func node(of buffer: CVPixelBuffer) -> ImageNode? {
    guard let code = formatCode(of: buffer), let format = BitmapFormat.format(code: code) else { return nil }
    CVPixelBufferLockBaseAddress(buffer, .readOnly)
    defer { CVPixelBufferUnlockBaseAddress(buffer, .readOnly) }
    guard let base = CVPixelBufferGetBaseAddress(buffer) else { return nil }
    let width = CVPixelBufferGetWidth(buffer), height = CVPixelBufferGetHeight(buffer)
    guard width > 0, height > 0, width * height <= Bitmaps.maximumPixels else { return nil }
    return .pixels(format.read(base, rowBytes: CVPixelBufferGetBytesPerRow(buffer), width: width, height: height))
}

@objc @implementation
extension CIImage {
    @nonobjc private let data = ImageData()

    /// Makes an image with nothing in it.
    @objc override init() { super.init() }

    @nonobjc private final func adopt(cgImage image: CGImage, options: [String: Any]?) {
        data.cgImage = image
        data.node = .bitmap(image)
        data.opaque = isOpaque(image)
        data.colorSpace = image.colorSpace
        apply(options: options)
    }

    /// Takes the options that describe an image rather than change how it is read.
    @nonobjc private final func apply(options: [String: Any]?) {
        guard let options else { return }
        if let properties = options[kCIImageProperties] as? [String: Any] { data.properties = properties }
        if options[kCIImageColorSpace] is NSNull {
            data.colorSpace = nil
        } else if let value = options[kCIImageColorSpace], CFGetTypeID(value as CFTypeRef) == CGColorSpace.typeID {
            data.colorSpace = (value as! CGColorSpace)
        }
        if let headroom = (options[kCIImageContentHeadroom] as? NSNumber)?.floatValue { data.headroom = headroom }
        if let average = (options[kCIImageContentAverageLightLevel] as? NSNumber)?.floatValue { data.averageLightLevel = average }
        if (options[kCIImageApplyOrientationProperty] as? NSNumber)?.boolValue == true,
           let orientation = (data.properties[kCGImagePropertyOrientation as String] as? NSNumber)?.int32Value, orientation != 1 {
            data.node = data.node.transformed(ImageNode.orientationTransform(orientation, size: data.node.extent.size))
        }
    }

    /// Decodes the first (or `index`th) picture of an image source.
    @nonobjc private final func adopt(source: CGImageSource, index: Int, options: [String: Any]?) -> Bool {
        guard let image = CGImageSourceCreateImageAtIndex(source, index, nil) else { return false }
        if let properties = CGImageSourceCopyPropertiesAtIndex(source, index, nil) as? [String: Any] { data.properties = properties }
        adopt(cgImage: image, options: options)
        return true
    }

    // MARK: Making images

    /// Makes an image of a `CGImage`, with its lower left corner at the origin.
    @objc(initWithCGImage:) init(cgImage image: CGImage) {
        super.init()
        adopt(cgImage: image, options: nil)
    }

    /// Makes an image of a `CGImage`, with options.
    @objc(initWithCGImage:options:) init(cgImage image: CGImage, options: [String: Any]?) {
        super.init()
        adopt(cgImage: image, options: options)
    }

    /// Makes an image of the picture at an index of an image source.
    @objc(initWithCGImageSource:index:options:) init(cgImageSource source: CGImageSource, index: Int, options: [String: Any]?) {
        super.init()
        _ = adopt(source: source, index: index, options: options)
    }

    /// Makes an image of a layer; layers are not read, so the image is empty.
    @objc(initWithCGLayer:) init(cgLayer layer: CGLayer) { super.init() }

    /// Makes an image of a layer, with options; layers are not read, so the image is empty.
    @objc(initWithCGLayer:options:) init(cgLayer layer: CGLayer, options: [String: Any]?) {
        super.init()
        apply(options: options)
    }

    /// Makes an image from encoded image data; nil when it cannot be decoded.
    @objc(initWithData:) init?(data encoded: Data) {
        super.init()
        guard let source = CGImageSourceCreateWithData(encoded as CFData, nil), adopt(source: source, index: 0, options: nil) else { return nil }
    }

    /// Makes an image from encoded image data, with options; nil when it cannot be decoded.
    @objc(initWithData:options:) init?(data encoded: Data, options: [String: Any]?) {
        super.init()
        guard let source = CGImageSourceCreateWithData(encoded as CFData, nil), adopt(source: source, index: 0, options: options) else { return nil }
    }

    /// Makes an image of bitmap data; the image is empty if the data, size or format cannot be read.
    @objc(initWithBitmapData:bytesPerRow:size:format:colorSpace:)
    init(bitmapData bytes: Data, bytesPerRow: Int, size: CGSize, format: Int32, colorSpace: CGColorSpace?) {
        super.init()
        data.colorSpace = colorSpace
        guard size.width >= 1, size.height >= 1, size.width <= 8192, size.height <= 8192,
              let layout = BitmapFormat.format(code: format) else { return }
        let width = Int(size.width), height = Int(size.height)
        let line = width * layout.pixelBytes
        guard bytesPerRow >= line else { return }
        let (offset, overflow) = bytesPerRow.multipliedReportingOverflow(by: height - 1)
        guard !overflow, bytes.count >= line, offset <= bytes.count - line else { return }
        data.node = bytes.withUnsafeBytes { raw in .pixels(layout.read(raw.baseAddress!, rowBytes: bytesPerRow, width: width, height: height)) }
        data.opaque = !layout.hasAlpha
    }

    /// Makes an image of a Metal texture; textures are not read, so this gives nil.
    @objc(initWithMTLTexture:options:) init?(mtlTexture texture: MTLTexture, options: [String: Any]?) { return nil }

    /// Makes an image from the file at a URL; nil when the file cannot be read as an image.
    @objc(initWithContentsOfURL:) init?(contentsOf url: URL) {
        super.init()
        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil), adopt(source: source, index: 0, options: nil) else { return nil }
        data.url = url
    }

    /// Makes an image from the file at a URL, with options; nil when the file cannot be read as an image.
    @objc(initWithContentsOfURL:options:) init?(contentsOf url: URL, options: [String: Any]?) {
        super.init()
        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil), adopt(source: source, index: 0, options: options) else { return nil }
        data.url = url
    }

    /// Makes an image of a Core Video image buffer; only pixel buffers of 32-bit BGRA, ARGB or RGBA are read.
    @objc(initWithCVImageBuffer:) init(cvImageBuffer buffer: CVImageBuffer) {
        super.init()
        if CFGetTypeID(buffer) == CVPixelBufferGetTypeID(), let made = node(of: buffer) { data.node = made }
    }

    /// Makes an image of a Core Video image buffer, with options.
    @objc(initWithCVImageBuffer:options:) init(cvImageBuffer buffer: CVImageBuffer, options: [String: Any]?) {
        super.init()
        if CFGetTypeID(buffer) == CVPixelBufferGetTypeID(), let made = node(of: buffer) { data.node = made }
        apply(options: options)
    }

    /// Makes an image of a pixel buffer; the image is empty for a format that is not read.
    @objc(initWithCVPixelBuffer:) init(cvPixelBuffer buffer: CVPixelBuffer) {
        super.init()
        if let made = node(of: buffer) { data.node = made }
    }

    /// Makes an image of a pixel buffer, with options.
    @objc(initWithCVPixelBuffer:options:) init(cvPixelBuffer buffer: CVPixelBuffer, options: [String: Any]?) {
        super.init()
        if let made = node(of: buffer) { data.node = made }
        apply(options: options)
    }

    /// Makes an image of one color, without edges.
    @objc(initWithColor:) init(color: CIColor) {
        super.init()
        let c = color.components
        data.node = .color(PixelColor(Float(c[0] * c[3]), Float(c[1] * c[3]), Float(c[2] * c[3]), Float(c[3])))
        data.color = color
        data.opaque = c[3] >= 1
    }

    @objc(imageWithCGImage:) class func image(cgImage: CGImage) -> Self { self.init(cgImage: cgImage) }
    @objc(imageWithCGImage:options:) class func image(cgImage: CGImage, options: [String: Any]?) -> Self { self.init(cgImage: cgImage, options: options) }
    @objc(imageWithCGImageSource:index:options:)
    class func image(cgImageSource source: CGImageSource, index: Int, options: [String: Any]?) -> Self {
        self.init(cgImageSource: source, index: index, options: options)
    }
    @objc(imageWithCGLayer:) class func image(cgLayer: CGLayer) -> Self { self.init(cgLayer: cgLayer) }
    @objc(imageWithCGLayer:options:) class func image(cgLayer: CGLayer, options: [String: Any]?) -> Self { self.init(cgLayer: cgLayer, options: options) }
    @objc(imageWithBitmapData:bytesPerRow:size:format:colorSpace:)
    class func image(bitmapData: Data, bytesPerRow: Int, size: CGSize, format: Int32, colorSpace: CGColorSpace?) -> Self {
        self.init(bitmapData: bitmapData, bytesPerRow: bytesPerRow, size: size, format: format, colorSpace: colorSpace)
    }
    @objc(imageWithMTLTexture:options:) class func image(mtlTexture: MTLTexture, options: [String: Any]?) -> Self? { nil }
    @objc(imageWithContentsOfURL:) class func image(contentsOf url: URL) -> Self? { self.init(contentsOf: url) }
    @objc(imageWithContentsOfURL:options:) class func image(contentsOf url: URL, options: [String: Any]?) -> Self? {
        self.init(contentsOf: url, options: options)
    }
    @objc(imageWithData:) class func image(data: Data) -> Self? { self.init(data: data) }
    @objc(imageWithData:options:) class func image(data: Data, options: [String: Any]?) -> Self? { self.init(data: data, options: options) }
    @objc(imageWithCVImageBuffer:) class func image(cvImageBuffer: CVImageBuffer) -> Self { self.init(cvImageBuffer: cvImageBuffer) }
    @objc(imageWithCVImageBuffer:options:) class func image(cvImageBuffer: CVImageBuffer, options: [String: Any]?) -> Self {
        self.init(cvImageBuffer: cvImageBuffer, options: options)
    }
    @objc(imageWithCVPixelBuffer:) class func image(cvPixelBuffer: CVPixelBuffer) -> Self { self.init(cvPixelBuffer: cvPixelBuffer) }
    @objc(imageWithCVPixelBuffer:options:) class func image(cvPixelBuffer: CVPixelBuffer, options: [String: Any]?) -> Self {
        self.init(cvPixelBuffer: cvPixelBuffer, options: options)
    }
    @objc(imageWithColor:) class func image(color: CIColor) -> Self { self.init(color: color) }
    @objc(emptyImage) class func empty() -> CIImage { CIImage() }

    @objc(blackImage) class var black: CIImage { CIImage(color: .black) }
    @objc(whiteImage) class var white: CIImage { CIImage(color: .white) }
    @objc(grayImage) class var gray: CIImage { CIImage(color: .gray) }
    @objc(redImage) class var red: CIImage { CIImage(color: .red) }
    @objc(greenImage) class var green: CIImage { CIImage(color: .green) }
    @objc(blueImage) class var blue: CIImage { CIImage(color: .blue) }
    @objc(cyanImage) class var cyan: CIImage { CIImage(color: .cyan) }
    @objc(magentaImage) class var magenta: CIImage { CIImage(color: .magenta) }
    @objc(yellowImage) class var yellow: CIImage { CIImage(color: .yellow) }
    @objc(clearImage) class var clear: CIImage { CIImage(color: .clear) }

    // MARK: Recipes

    /// The recipe, for the code of this framework.
    @nonobjc final var node: ImageNode { data.node }

    /// A new image of a recipe that keeps this one's properties; `opaque` for one that stays opaque.
    @nonobjc final func derived(_ node: ImageNode, opaque: Bool = false) -> CIImage {
        let image = CIImage()
        image.data.node = node
        image.data.properties = data.properties
        image.data.opaque = opaque
        image.data.colorSpace = data.colorSpace
        image.data.headroom = data.headroom
        image.data.averageLightLevel = data.averageLightLevel
        return image
    }

    /// The image moved, scaled, turned or skewed by an affine transform.
    @objc(imageByApplyingTransform:) func transformed(by matrix: CGAffineTransform) -> CIImage { derived(data.node.transformed(matrix)) }

    /// The image transformed; the high-quality shrink is not a separate method here.
    @objc(imageByApplyingTransform:highQualityDownsample:) func transformed(by matrix: CGAffineTransform, highQualityDownsample: Bool) -> CIImage {
        derived(data.node.transformed(matrix))
    }

    /// The image turned upright from an EXIF orientation, 1 to 8.
    @objc(imageByApplyingOrientation:) func oriented(forExifOrientation orientation: Int32) -> CIImage {
        derived(data.node.transformed(orientationTransform(forExifOrientation: orientation)))
    }

    /// The transform that turns the image upright from an EXIF orientation, 1 to 8.
    @objc(imageTransformForOrientation:) func orientationTransform(forExifOrientation orientation: Int32) -> CGAffineTransform {
        ImageNode.orientationTransform(orientation, size: data.node.extent.size)
    }

    /// The image turned upright from an orientation.
    @objc(imageByApplyingCGOrientation:) func oriented(_ orientation: CGImagePropertyOrientation) -> CIImage {
        oriented(forExifOrientation: Int32(orientation.rawValue))
    }

    /// The transform that turns the image upright from an orientation.
    @objc(imageTransformForCGOrientation:) func orientationTransform(for orientation: CGImagePropertyOrientation) -> CGAffineTransform {
        orientationTransform(forExifOrientation: Int32(orientation.rawValue))
    }

    /// The image composited over another, by source-over.
    @objc(imageByCompositingOverImage:) func composited(over dest: CIImage) -> CIImage {
        derived(ImageCompositing.node(named: "CISourceOverCompositing", source: data.node, backdrop: dest.node))
    }

    /// The image cut to a rectangle.
    @objc(imageByCroppingToRect:) func cropped(to rect: CGRect) -> CIImage { derived(data.node.cropped(to: rect), opaque: data.opaque) }

    /// The image with its edge pixels repeated out to infinity.
    @objc(imageByClampingToExtent) func clampedToExtent() -> CIImage { derived(data.node.clamped(), opaque: data.opaque) }

    /// The image cut to a rectangle, with the edge pixels of that rectangle repeated out to infinity.
    @objc(imageByClampingToRect:) func clamped(to rect: CGRect) -> CIImage { derived(data.node.cropped(to: rect).clamped(), opaque: data.opaque) }

    /// The image run through the named filter with the given inputs.
    @objc(imageByApplyingFilter:withInputParameters:) func applyingFilter(_ filterName: String, parameters params: [String: Any]?) -> CIImage {
        guard let filter = CIFilter(name: filterName) else { return CIImage() }
        for (key, value) in params ?? [:] { filter.setValue(value, forKey: key) }
        filter.setValue(self, forKey: "inputImage")
        return filter.outputImage ?? CIImage()
    }

    /// The image run through the named filter, with its default inputs.
    @objc(imageByApplyingFilter:) func applyingFilter(_ filterName: String) -> CIImage { applyingFilter(filterName, parameters: nil) }

    /// The image with its colors matched from a color space to the working space; there is no color management.
    @objc(imageByColorMatchingColorSpaceToWorkingSpace:) func matchedToWorkingSpace(from colorSpace: CGColorSpace) -> CIImage? { self }

    /// The image with its colors matched from the working space to a color space; there is no color management.
    @objc(imageByColorMatchingWorkingSpaceToColorSpace:) func matchedFromWorkingSpace(to colorSpace: CGColorSpace) -> CIImage? { self }

    /// The image with its color multiplied by its alpha.
    @objc(imageByPremultiplyingAlpha) func premultiplyingAlpha() -> CIImage {
        derived(data.node.mappedRaw { PixelColor($0.x * $0.w, $0.y * $0.w, $0.z * $0.w, $0.w) }, opaque: data.opaque)
    }

    /// The image with its color divided by its alpha.
    @objc(imageByUnpremultiplyingAlpha) func unpremultiplyingAlpha() -> CIImage {
        derived(data.node.mappedRaw { $0.w > 0 ? PixelColor($0.x / $0.w, $0.y / $0.w, $0.z / $0.w, $0.w) : $0 }, opaque: data.opaque)
    }

    /// The image with alpha set to one inside a rectangle.
    @objc(imageBySettingAlphaOneInExtent:) func settingAlphaOne(in extent: CGRect) -> CIImage {
        derived(data.node.settingAlphaOne(in: extent), opaque: data.opaque)
    }

    /// The image blurred by a Gaussian of a standard deviation, in pixels.
    @objc(imageByApplyingGaussianBlurWithSigma:) func applyingGaussianBlur(sigma: Double) -> CIImage { derived(data.node.blurred(sigma: sigma)) }

    /// The image with a new dictionary of properties.
    @objc(imageBySettingProperties:) func settingProperties(_ properties: [AnyHashable: Any]) -> CIImage {
        let image = derived(data.node, opaque: data.opaque)
        image.data.properties = properties as? [String: Any] ?? [:]
        return image
    }

    /// The image sampled with linear interpolation; the image itself.
    @objc(imageBySamplingLinear) func samplingLinear() -> CIImage { self }
    /// The image sampled by nearest neighbor; the image itself.
    @objc(imageBySamplingNearest) func samplingNearest() -> CIImage { self }
    /// The image with an intermediate result in its pipeline; the image itself.
    @objc(imageByInsertingIntermediate) func insertingIntermediate() -> CIImage { self }
    /// The image with an intermediate result in its pipeline; the image itself.
    @objc(imageByInsertingIntermediate:) func insertingIntermediate(cache: Bool) -> CIImage { self }

    // MARK: Properties

    /// The rectangle the image covers.
    @objc var extent: CGRect { data.node.extent }

    /// Whether every pixel is known to be opaque.
    @objc(opaque) var isOpaque: Bool {
        @objc(isOpaque) get { data.opaque }
    }

    /// The metadata of the image.
    @objc var properties: [String: Any] { data.properties }

    /// The area the image defines, as a shape.
    @objc var definition: CIFilterShape { CIFilterShape(rect: data.node.extent) }

    /// The URL the image was made from, if it was.
    @objc var url: URL? { data.url }

    /// The color space of the image's data, if it has one.
    @objc var colorSpace: CGColorSpace? { data.colorSpace }

    /// The headroom of the image's content.
    @objc var contentHeadroom: Float { data.headroom }

    /// The average light level of the image's content.
    @objc var contentAverageLightLevel: Float { data.averageLightLevel }

    /// The pixel buffer the image was made from; images are not kept as pixel buffers.
    @objc var pixelBuffer: CVPixelBuffer? { nil }

    /// The `CGImage` the image was made from; nil for one that filters or transforms made.
    @objc(CGImage) var cgImage: CGImage? { data.cgImage }

    /// The Metal texture the image was made from; images are not kept as textures.
    @objc var metalTexture: MTLTexture? { nil }

    /// The part of `image` needed to render a rectangle of this one: the rectangle itself.
    @objc(regionOfInterestForImage:inRect:) func regionOfInterest(for image: CIImage, in rect: CGRect) -> CGRect { rect }

    /// The filters that would improve the image; none are made.
    @objc func autoAdjustmentFilters() -> [CIFilter] { [] }

    /// The filters that would improve the image, with options; none are made.
    @objc(autoAdjustmentFiltersWithOptions:) func autoAdjustmentFilters(options: [String: Any]?) -> [CIFilter] { [] }

    /// Images are immutable, so a copy is the image itself.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { self }

    // MARK: Archiving

    /// Archiving is secure.
    @objc class var supportsSecureCoding: Bool { true }

    /// Archives the extent and the pixels (as PNG data), or the color of an image of one color.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        if let color = data.color {
            coder.encode(color, forKey: "CIImageColor")
            return
        }
        let extent = data.node.extent
        guard let image = data.node.makeCGImage(), let output = CFDataCreateMutable(nil, 0),
              let destination = CGImageDestinationCreateWithData(output, "public.png" as CFString, 1, nil) else { return }
        CGImageDestinationAddImage(destination, image, nil)
        guard CGImageDestinationFinalize(destination) else { return }
        coder.encode(output as Data, forKey: "CIImagePNG")
        coder.encode([extent.minX, extent.minY].map { NSNumber(value: Double($0)) } as NSArray, forKey: "CIImageOrigin")
    }

    /// Makes the image from an archive; an empty image for an archive with no pixels.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        if let color = coder.decodeObject(of: CIColor.self, forKey: "CIImageColor") {
            let c = color.components
            data.node = .color(PixelColor(Float(c[0] * c[3]), Float(c[1] * c[3]), Float(c[2] * c[3]), Float(c[3])))
            data.color = color
            data.opaque = c[3] >= 1
        } else if let png = coder.decodeObject(of: NSData.self, forKey: "CIImagePNG") as Data?,
                  let source = CGImageSourceCreateWithData(png as CFData, nil), let image = CGImageSourceCreateImageAtIndex(source, 0, nil) {
            let origin = (coder.decodeObject(of: [NSArray.self, NSNumber.self], forKey: "CIImageOrigin") as? [NSNumber])?.map { CGFloat($0.doubleValue) } ?? [0, 0]
            adopt(cgImage: image, options: nil)
            data.cgImage = nil
            if origin.count == 2, origin != [0, 0] { data.node = data.node.transformed(CGAffineTransform(translationX: origin[0], y: origin[1])) }
        }
    }
}
