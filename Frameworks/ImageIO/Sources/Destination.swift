import CoreGraphics
import Foundation
import ImageIOPrivate

private let destinationType = makeType("CGImageDestination")

/// What a `CGImageDestinationRef` is.
final class ImageDestination: NSObject {
    /// Where the file goes.
    enum Place { case data(NSMutableData), file(URL), consumer(CGDataConsumer) }

    let type: String
    private let place: Place
    private let limit: Int
    private var images: [ImageOutput] = []
    private var properties: PropertyGroups = [:]
    /// Whether something was added that can't be written.
    private var isSpoiled = false
    private var isFinished = false

    init?(place: Place, type: String, count: Int) {
        guard ImageFormat.writable.contains(type), count <= 1 || ImageFormat.multiple.contains(type) else { return nil }
        (self.place, self.type, limit) = (place, type, count)
        super.init()
        switch place {
        // QUIRK: what the data held is gone at once. Observed on macOS 27.0; the public test pins it.
        case .data(let data): data.length = 0
        case .file(let url):
            guard url.isFileURL, FileManager.default.isWritableFile(atPath: url.deletingLastPathComponent().path) else { return nil }
        case .consumer: break
        }
    }
    @objc(_cfTypeID) func coreFoundationType() -> CFTypeID { destinationType }
    override var description: String { describe(self, "CGImageDestination:") }

    func setProperties(_ dictionary: NSDictionary?) { properties.merge(groups(dictionary)) { $0.merging($1) { $1 } } }

    /// Adds an image with what a program says of it, or notes that it can't be added.
    func add(_ output: ImageOutput?, _ options: NSDictionary?) {
        guard var output, images.count < limit, !isFinished else { isSpoiled = true; return }
        change(&output, options)
        if let quality = options?.number("kCGImageDestinationLossyCompressionQuality") { output.quality = max(0, min(1, quality)) }
        if let color = options?["kCGImageDestinationBackgroundColor"], CFGetTypeID(color as CFTypeRef) == CGColor.typeID {
            let parts = (color as! CGColor).converted(to: CGColorSpace(name: CGColorSpace.sRGB)!, intent: .defaultIntent, options: nil)?.components ?? [1, 1, 1]
            func part(_ index: Int) -> Int { Int((max(0, min(1, parts[min(index, parts.count - 1)])) * 255).rounded()) }
            output.raster = output.raster.flattened(over: (part(0), part(1), part(2)))
        }
        // QUIRK: a smaller image is made bigger too. Observed on macOS 27.0; the public test pins it.
        if let longest = options?.number("kCGImageDestinationImageMaxPixelSize"), longest >= 1 {
            let size = Raster.fitted(output.raster.width, output.raster.height, longest: Int(min(65535, longest)))
            output.raster = output.raster.resized(width: size.width, height: size.height)
        }
        output.excludesPacket = options?.isOn("kCGImageMetadataShouldExcludeXMP") ?? false
        if options?.isOn("kCGImageMetadataShouldExcludeGPS") == true { output.removePlace() }
        images.append(output)
    }

    func add(from source: ImageSource, _ index: Int, _ options: NSDictionary?) {
        guard let frame = source.frame(at: index), let raster = frame.raster else { isSpoiled = true; return }
        add(ImageOutput(raster: raster, of: frame), options)
    }

    private func write(_ bytes: [UInt8]) -> Bool {
        switch place {
        case .data(let data): data.setData(Data(bytes))
        case .file(let url): do { try Data(bytes).write(to: url, options: .atomic) } catch { return false }
        case .consumer(let consumer): guard put(bytes, into: consumer) else { return false }
        }
        isFinished = true
        return true
    }

    func finalize() -> Bool {
        guard !isSpoiled, !isFinished, !images.isEmpty, let bytes = ImageFormat.write(images, type: type, properties: properties) else { return false }
        return write(bytes)
    }

    /// Writes the images of a source as they are, with other metadata.
    func copy(_ source: ImageSource, _ options: NSDictionary?) -> NSError? {
        func failure(_ text: String) -> NSError { NSError(domain: NSOSStatusErrorDomain, code: 1, userInfo: ["NSDescription": text]) }
        guard source.identifier == type else { return failure("image destination UTType does not match image source UTType") }
        guard [ImageFormat.jpeg, ImageFormat.png, ImageFormat.tiff].contains(type), let data = source.wholeData, !isFinished else {
            return failure("image destination does not support copying an image source of this type")
        }
        let given = (options?["kCGImageDestinationMetadata"] as AnyObject?) as? ImageMetadata, isMerged = options?.isOn("kCGImageDestinationMergeMetadata") ?? false
        let orientation = options?.number("kCGImageDestinationOrientation").map { Int($0) }, date = options?["kCGImageDestinationDateTime"]
        if given != nil, orientation != nil || date != nil {
            return NSError(domain: "kCFErrorDomainCGImageMetadata", code: 3, userInfo: ["NSDescription": "metadata can't be given together with an orientation or a date"])
        }
        var outputs: [ImageOutput] = []
        for index in 0..<source.count {
            guard let frame = source.frame(at: index), let raster = frame.raster else { return failure("the image source can't be read") }
            var output = ImageOutput(raster: raster, of: frame)
            if let given {
                var tree = isMerged ? frame.allMetadata : MetadataTree()
                for tag in given.tree.tags { tree.put(tag) }
                output.replaceMetadata(tree)
            }
            if let orientation, (1...8).contains(orientation) { output.setOrientation(orientation) }
            if let date { output.setDate(text(ofDate: date)) }
            output.excludesPacket = options?.isOn("kCGImageMetadataShouldExcludeXMP") ?? false
            if options?.isOn("kCGImageMetadataShouldExcludeGPS") == true { output.removePlace() }
            outputs.append(output)
        }
        let bytes = type == ImageFormat.jpeg ? outputs.first.flatMap { ImageFormat.rewriteJPEG(data, as: $0) }
            : ImageFormat.write(outputs, type: type, properties: source.fileProperties)
        guard let bytes, write(bytes) else { return failure("the image can't be written") }
        return nil
    }

    /// A date as Exif has it; text stays as it is.
    private func text(ofDate date: Any) -> String {
        guard let date = date as? Date else { return "\(date)" }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy:MM:dd HH:mm:ss"
        return formatter.string(from: date)
    }
}

/// Gives bytes to a consumer.
///
/// No header of Core Graphics' has the function that does so, though its library exports it. It takes what the consumer's own callback takes.
/// Observed on macOS 27.0; the public test pins it. A library without it can't be written to.
private func put(_ bytes: [UInt8], into consumer: CGDataConsumer) -> Bool {
    typealias Put = @convention(c) (CGDataConsumer, UnsafeRawPointer, Int) -> Int
    guard let function = dlsym(UnsafeMutableRawPointer(bitPattern: -2), "CGDataConsumerPutBytes") else { return false }
    return bytes.withUnsafeBytes { unsafeBitCast(function, to: Put.self)(consumer, $0.baseAddress!, $0.count) } == bytes.count
}

private func destination(_ object: AnyObject) -> ImageDestination { unsafeDowncast(object, to: ImageDestination.self) }

@_cdecl("CGImageDestinationGetTypeID")
public func destinationTypeID() -> CFTypeID { destinationType }

@_cdecl("CGImageDestinationCopyTypeIdentifiers")
public func destinationTypes() -> Unmanaged<AnyObject>? { owned(ImageFormat.writable as NSArray) }

@_cdecl("CGImageDestinationCreateWithDataConsumer")
public func destinationWithConsumer(_ consumer: CGDataConsumer, _ type: NSString, _ count: Int, _ options: NSDictionary?) -> Unmanaged<AnyObject>? {
    owned(ImageDestination(place: .consumer(consumer), type: type as String, count: count))
}

@_cdecl("CGImageDestinationCreateWithData")
public func destinationWithData(_ data: NSMutableData, _ type: NSString, _ count: Int, _ options: NSDictionary?) -> Unmanaged<AnyObject>? {
    owned(ImageDestination(place: .data(data), type: type as String, count: count))
}

@_cdecl("CGImageDestinationCreateWithURL")
public func destinationWithURL(_ url: NSURL, _ type: NSString, _ count: Int, _ options: NSDictionary?) -> Unmanaged<AnyObject>? {
    owned(ImageDestination(place: .file(url as URL), type: type as String, count: count))
}

@_cdecl("CGImageDestinationSetProperties")
public func setProperties(_ object: AnyObject, _ properties: NSDictionary?) { destination(object).setProperties(properties) }

@_cdecl("CGImageDestinationAddImage")
public func addImage(_ object: AnyObject, _ image: CGImage, _ properties: NSDictionary?) {
    destination(object).add(makeOutput(image, forSharing: properties?.isOn("kCGImageDestinationOptimizeColorForSharing") ?? false), properties)
}

@_cdecl("CGImageDestinationAddImageFromSource")
public func addImageFromSource(_ object: AnyObject, _ from: AnyObject, _ index: Int, _ properties: NSDictionary?) {
    destination(object).add(from: source(from), index, properties)
}

@_cdecl("CGImageDestinationAddImageAndMetadata")
public func addImageAndMetadata(_ object: AnyObject, _ image: CGImage, _ metadata: AnyObject?, _ options: NSDictionary?) {
    var output = makeOutput(image, forSharing: options?.isOn("kCGImageDestinationOptimizeColorForSharing") ?? false)
    output?.metadata = (metadata as? ImageMetadata)?.tree
    destination(object).add(output, options)
}

// None of the kinds of files that are written has room for depths, mattes or gain maps, so there is nothing to keep them for.
@_cdecl("CGImageDestinationAddAuxiliaryDataInfo")
public func addAuxiliaryData(_ object: AnyObject, _ type: NSString, _ info: NSDictionary) {}

@_cdecl("CGImageDestinationFinalize")
public func finalizeDestination(_ object: AnyObject) -> Bool { destination(object).finalize() }

@_cdecl("CGImageDestinationCopyImageSource")
public func copySource(_ object: AnyObject, _ from: AnyObject, _ options: NSDictionary?, _ error: UnsafeMutablePointer<Unmanaged<CFError>?>?) -> Bool {
    let failure = destination(object).copy(source(from), options)
    if let failure { error?.pointee = Unmanaged.passRetained(failure as CFError) }
    return failure == nil
}
