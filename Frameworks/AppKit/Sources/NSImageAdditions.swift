#if os(macOS)
import AppKitPrivate
import Foundation
import ImageIO
import ObjectiveC
import UniformTypeIdentifiers

/// The older flags of an image, kept as they are set.
private final class OlderImageFlags {
    var cacheMode = NSImage.CacheMode.default
    var scalesWhenResized = false
    var dataRetained = false
    var cachedSeparately = false
    var cacheDepthMatchesImageDepth = false
}

nonisolated(unsafe) private var olderFlagsKey: UInt8 = 0

extension NSImage {
    /// The image's older flags, made when first needed.
    @nonobjc fileprivate final var olderFlags: OlderImageFlags {
        if let flags = objc_getAssociatedObject(self, &olderFlagsKey) as? OlderImageFlags { return flags }
        let flags = OlderImageFlags()
        objc_setAssociatedObject(self, &olderFlagsKey, flags, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        return flags
    }

    /// The representation with the most pixels.
    @nonobjc fileprivate final var largestRepresentation: NSImageRep? {
        representations.max { $0.pixelsWide < $1.pixelsWide }
    }

    /// Draws at the point, the image upright whether or not the context is flipped.
    @nonobjc fileprivate final func drawUpright(at point: NSPoint, from rect: NSRect, operation: NSCompositingOperation, fraction: CGFloat) {
        let shown = rect.isEmpty ? NSRect(origin: .zero, size: size) : rect
        let flipped = NSGraphicsContext.current?.isFlipped ?? false
        let target = NSRect(x: point.x, y: flipped ? point.y - shown.height : point.y, width: shown.width, height: shown.height)
        draw(in: target, from: rect, operation: operation, fraction: fraction, respectFlipped: true, hints: nil)
    }
}

@objc(NSImageAdditions) @implementation
extension NSImage {
    /// Reads the file; an empty image when it cannot be read.
    @objc(initByReferencingFile:) convenience init?(byReferencingFile fileName: String) {
        let reps = FileManager.default.contents(atPath: fileName).map { NSBitmapImageRep.imageReps(with: $0) } ?? []
        self.init(size: reps.first?.size ?? .zero)
        for rep in reps { addRepresentation(rep) }
        olderFlags.dataRetained = true
    }

    /// The TIFF file of the image's first bitmap.
    @objc(TIFFRepresentationUsingCompression:factor:)
    func tiffRepresentation(using comp: NSBitmapImageRep.TIFFCompression, factor: Float) -> Data? { tiffRepresentation }

    /// Kept as set.
    @objc var cacheMode: NSImage.CacheMode {
        get { olderFlags.cacheMode }
        set { olderFlags.cacheMode = newValue }
    }

    /// The representation with the most pixels.
    @objc(bestRepresentationForRect:context:hints:)
    func bestRepresentation(for rect: NSRect, context referenceContext: NSGraphicsContext?, hints: [NSImageRep.HintKey: Any]?) -> NSImageRep? {
        largestRepresentation
    }

    /// The whole image, scaled into the rectangle.
    @objc(drawInRect:) func draw(in rect: NSRect) {
        draw(in: rect, from: .zero, operation: .sourceOver, fraction: 1)
    }

    /// A copy of the image that keeps the configuration; symbols are drawn as they come.
    @objc(imageWithSymbolConfiguration:) func withSymbolConfiguration(_ configuration: NSImage.SymbolConfiguration) -> NSImage? {
        guard let copy = copy() as? NSImage else { return nil }
        copy.setSymbolConfiguration(configuration)
        return copy
    }
}

@objc(Deprecated) @implementation
extension NSImage {
    /// The extensions and file types of the types the image reader reads.
    @objc class func imageUnfilteredFileTypes() -> [String] { NSImage.olderFileTypes }

    /// The same as the unfiltered types.
    @objc class func imageFileTypes() -> [String] { NSImage.olderFileTypes }

    /// A typed file name type for each file type, and the older image pasteboard types.
    @objc class func imagePasteboardTypes() -> [NSPasteboard.PasteboardType] {
        ImageFileTypeLists.pasteboardTypes(fileTypes: olderFileTypes).map(NSPasteboard.PasteboardType.init(rawValue:))
    }

    /// The representation with the most pixels.
    @objc(bestRepresentationForDevice:) func bestRepresentation(forDevice deviceDescription: [AnyHashable: Any]!) -> NSImageRep! {
        largestRepresentation
    }

    /// Kept as set.
    @objc(setScalesWhenResized:) func setScalesWhenResized(_ flag: Bool) { olderFlags.scalesWhenResized = flag }
    /// As set; no by default.
    @objc func scalesWhenResized() -> Bool { olderFlags.scalesWhenResized }
    /// Kept as set.
    @objc(setDataRetained:) func setDataRetained(_ flag: Bool) { olderFlags.dataRetained = flag }
    /// As set; no by default.
    @objc func isDataRetained() -> Bool { olderFlags.dataRetained }
    /// Kept as set.
    @objc(setCachedSeparately:) func setCachedSeparately(_ flag: Bool) { olderFlags.cachedSeparately = flag }
    /// As set; no by default.
    @objc func isCachedSeparately() -> Bool { olderFlags.cachedSeparately }
    /// Kept as set.
    @objc(setCacheDepthMatchesImageDepth:) func setCacheDepthMatchesImageDepth(_ flag: Bool) { olderFlags.cacheDepthMatchesImageDepth = flag }
    /// As set; no by default.
    @objc func cacheDepthMatchesImageDepth() -> Bool { olderFlags.cacheDepthMatchesImageDepth }

    /// Draws upright at the point with the opacity.
    @objc(dissolveToPoint:fraction:) func dissolve(to point: NSPoint, fraction: CGFloat) {
        drawUpright(at: point, from: .zero, operation: .sourceOver, fraction: fraction)
    }

    /// Draws part upright at the point with the opacity.
    @objc(dissolveToPoint:fromRect:fraction:) func dissolve(to point: NSPoint, from rect: NSRect, fraction: CGFloat) {
        drawUpright(at: point, from: rect, operation: .sourceOver, fraction: fraction)
    }

    /// Draws upright at the point.
    @objc(compositeToPoint:operation:) func composite(to point: NSPoint, operation: NSCompositingOperation) {
        drawUpright(at: point, from: .zero, operation: operation, fraction: 1)
    }

    /// Draws part upright at the point.
    @objc(compositeToPoint:fromRect:operation:) func composite(to point: NSPoint, from rect: NSRect, operation: NSCompositingOperation) {
        drawUpright(at: point, from: rect, operation: operation, fraction: 1)
    }

    /// Draws upright at the point with the opacity.
    @objc(compositeToPoint:operation:fraction:) func composite(to point: NSPoint, operation: NSCompositingOperation, fraction: CGFloat) {
        drawUpright(at: point, from: .zero, operation: operation, fraction: fraction)
    }

    /// Draws part upright at the point with the opacity.
    @objc(compositeToPoint:fromRect:operation:fraction:) func composite(to point: NSPoint, from rect: NSRect, operation: NSCompositingOperation, fraction: CGFloat) {
        drawUpright(at: point, from: rect, operation: operation, fraction: fraction)
    }
}

extension NSImage {
    /// The image reader's types as extensions and quoted file types.
    @nonobjc fileprivate static var olderFileTypes: [String] {
        let identifiers = (CGImageSourceCopyTypeIdentifiers() as? [String] ?? []).compactMap { UTType($0) }
        let extensions = identifiers.map { $0.tags[.filenameExtension] ?? [] }
        let codes = identifiers.flatMap { $0.tags[UTTagClass(rawValue: "com.apple.ostype")] ?? [] }
        return ImageFileTypeLists.fileTypes(extensions: extensions, fileTypeCodes: codes)
    }

    /// An image of the size drawn by the handler.
    @objc(_appKitImageWithSize:flipped:drawingHandler:)
    class func _appKitImage(size: NSSize, flipped: Bool, drawingHandler: @escaping (NSRect) -> Bool) -> NSImage {
        let image = NSImage(size: size)
        image.addRepresentation(NSCustomImageRep(size: size, flipped: flipped, drawingHandler: drawingHandler))
        return image
    }

    /// The symbol the provider draws, as a template image.
    @objc(_appKitImageWithSymbolName:system:variableValue:accessibilityDescription:)
    class func _appKitImage(symbolName name: String, system: Bool, variableValue: Double, accessibilityDescription: String?) -> NSImage? {
        let provider = SymbolImages.provider
        let picture = system ? provider.systemSymbol(named: name, variableValue: variableValue)
            : Bundle.main.resourcePath.flatMap { provider.catalogSymbol(named: name, resources: $0, variableValue: variableValue) }
        guard let picture else { return nil }
        let image = NSImage(cgImage: picture.image, size: picture.size)
        image.isTemplate = true
        image.extras.isSymbol = true
        image.accessibilityDescription = accessibilityDescription
        return image
    }
}

@objc(NSBundleImageExtension) @implementation
extension Bundle {
    /// The path of an image file among the resources and their Base and
    /// English localizations, by name with or without its extension, the
    /// double-size file first.
    @nonobjc private final func imageResourcePath(_ name: String) -> String? {
        guard !name.isEmpty, let resources = resourcePath else { return nil }
        let hasExtension = !(name as NSString).pathExtension.isEmpty
        let extensions = ["png", "pdf", "tiff", "tif", "jpg", "icns", "gif"]
        var candidates: [String] = hasExtension ? [name] : []
        if !hasExtension {
            for fileExtension in extensions {
                candidates.append(name + "@2x." + fileExtension)
                candidates.append(name + "." + fileExtension)
            }
        }
        for directory in [resources, resources + "/Base.lproj", resources + "/en.lproj"] {
            for candidate in candidates {
                let path = directory + "/" + candidate
                if FileManager.default.isReadableFile(atPath: path) { return path }
            }
        }
        return nil
    }

    /// The image file of the name, read and named after it; a double-size file is shown at half its size.
    @objc(imageForResource:) func image(forResource imageName: NSImage.Name) -> NSImage? {
        guard let path = imageResourcePath(imageName.rawValue), let image = NSImage(contentsOfFile: path) else { return nil }
        if path.contains("@2x.") { image.size = NSSize(width: image.size.width / 2, height: image.size.height / 2) }
        _ = image.setName(imageName)
        return image
    }

    /// The path of the image file of the name.
    @objc(pathForImageResource:) func pathForImageResource(_ name: NSImage.Name) -> String? {
        imageResourcePath(name.rawValue)
    }

    /// The URL of the image file of the name.
    @objc(URLForImageResource:) func urlForImageResource(_ name: NSImage.Name) -> URL? {
        imageResourcePath(name.rawValue).map { URL(fileURLWithPath: $0) }
    }
}
#endif
