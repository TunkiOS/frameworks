import CoreGraphics
import Foundation
import ImageIOPrivate

private let sourceType = makeType("CGImageSource")

/// The types that the program wants to be read; nil for all.
private let allowed = NSLock()
nonisolated(unsafe) private var allowedTypes: Set<String>?

/// The numbers of `CGImageSourceStatus`.
private enum Status {
    static let unexpectedEnd: Int32 = -5, invalidData: Int32 = -4, unknownType: Int32 = -3, readingHeader: Int32 = -2, incomplete: Int32 = -1, complete: Int32 = 0
}

/// What a `CGImageSourceRef` is.
final class ImageSource: NSObject {
    private let lock = NSRecursiveLock()
    private var data: [UInt8] = []
    private var isFinal: Bool
    private let isIncremental: Bool
    private let types: Set<String>?
    private var file: ImageFile?
    private var type: String?
    /// The images that were made, and whether they are all there.
    private var images: [Int: (image: CGImage?, isComplete: Bool)] = [:]
    /// The images that had all of their pixels when they were last made.
    private var complete: Set<Int> = []
    private var hasData = false

    init(data: Data?, options: NSDictionary?) {
        (isIncremental, isFinal) = (data == nil, data != nil)
        types = (options?["kCGImageSourceAllowableTypes"] as? [String]).map(Set.init)
        super.init()
        if let data { update(data, isFinal: true) }
    }
    @objc(_cfTypeID) func coreFoundationType() -> CFTypeID { sourceType }
    override var description: String { describe(self, "CGImageSource:") }

    func update(_ data: Data, isFinal: Bool) {
        lock.withLock {
            (self.data, self.isFinal, hasData) = ([UInt8](data), isFinal, true)
            (file, images) = (nil, [:])
            type = ImageFormat.type(of: self.data).flatMap { found in
                (types?.contains(found) ?? true) && (allowed.withLock { allowedTypes?.contains(found) } ?? true) ? found : nil
            }
        }
    }

    var identifier: String? { lock.withLock { type } }

    /// What is in the file, read when it is first asked for.
    private var content: ImageFile? {
        if file == nil, let type { file = ImageFormat.read(data, type: type) }
        return file
    }

    var count: Int {
        lock.withLock {
            guard let type else { return 0 }
            // A file of one image has it before its header can be read.
            return max(content?.frames.count ?? 0, [ImageFormat.png, ImageFormat.jpeg, ImageFormat.bmp, ImageFormat.ico, ImageFormat.cur].contains(type) ? 1 : 0)
        }
    }

    var status: Int32 { lock.withLock { type == nil ? Status.invalidData : isFinal ? Status.complete : Status.incomplete } }

    // QUIRK: a file of an unknown type says of an image, by its length, whether it ended too soon; and a file that was cut off is complete
    // when no more is to come. Until then an image is complete once it was made with all of its pixels. Observed on macOS 27.0; the public
    // test pins it.
    func status(at index: Int) -> Int32 {
        lock.withLock {
            guard type != nil else {
                if index != 0 { return Status.invalidData }
                if isIncremental, hasData { return data.count < 5 ? Status.readingHeader : Status.unknownType }
                return data.count < 5 ? Status.unexpectedEnd : Status.unknownType
            }
            if index != 0, !(0..<count).contains(index) { return Status.invalidData }
            if isFinal { return Status.complete }
            return complete.contains(index) ? Status.complete : Status.incomplete
        }
    }

    func frame(at index: Int) -> ImageFrame? {
        lock.withLock { content.flatMap { $0.frames.indices.contains(index) ? $0.frames[index] : nil } }
    }

    /// The bytes of the file, when they are all there.
    var wholeData: [UInt8]? { lock.withLock { isFinal ? data : nil } }

    /// What the file says of all its images.
    var fileProperties: PropertyGroups { lock.withLock { content?.properties ?? [:] } }

    var properties: NSDictionary? {
        lock.withLock {
            guard type != nil else { return nil }
            let result = dictionary(content?.properties ?? [:])
            result["FileSize"] = data.count
            return result
        }
    }

    func properties(at index: Int) -> NSDictionary? {
        lock.withLock {
            guard let type, (0..<count).contains(index) else { return nil }
            guard let frame = frame(at: index), let shape = frame.shape else { return [:] }
            let result = dictionary(frame.properties)
            result["PixelWidth"] = shape.width
            result["PixelHeight"] = shape.height
            result["ColorModel"] = shape.model == .gray ? "Gray" : shape.model == .rgb ? "RGB" : "CMYK"
            if shape.hasAlpha { result["HasAlpha"] = true }
            // Kinds of files that say nothing of their colors have the usual ones by name; bitmaps and gray images of PNG and TIFF don't.
            let isNamed = type == ImageFormat.jpeg || type == ImageFormat.gif || type == ImageFormat.icns || (frame.properties["{PNG}"] != nil && frame.isSRGB)
            let usual = !isNamed || shape.model == .cmyk ? nil : shape.model == .gray ? (type == ImageFormat.jpeg ? "Generic Gray Gamma 2.2 Profile" : nil) : "sRGB IEC61966-2.1"
            if let name = frame.profile.flatMap(profileName) ?? usual { result["ProfileName"] = name }
            return result
        }
    }

    func metadata(at index: Int) -> MetadataTree? {
        guard let tree = frame(at: index)?.allMetadata, !tree.tags.isEmpty else { return nil }
        return tree
    }

    private func image(at index: Int) -> (image: CGImage?, isComplete: Bool) {
        if let made = images[index] { return made }
        guard let type, let frame = frame(at: index) else { return (nil, false) }
        let content = frame.content()
        let image = content.raster.flatMap {
            makeImage($0, colorSpace(profile: frame.profile, model: $0.model), saysOrder: type == ImageFormat.bmp || (type == ImageFormat.icns && frame.properties["{PNG}"] == nil))
        }
        images[index] = (image, content.isComplete)
        if content.isComplete { complete.insert(index) } else { complete.remove(index) }
        return (image, content.isComplete)
    }

    func image(at index: Int, _ options: NSDictionary?) -> CGImage? {
        lock.withLock {
            // QUIRK: the factor is taken down to 2, 4 or 8. Observed on macOS 27.0; the public test pins it.
            let factor = Int(max(1, min(8, options?.number("kCGImageSourceSubsampleFactor") ?? 1)))
            let step = factor >= 8 ? 8 : factor >= 4 ? 4 : factor >= 2 ? 2 : 1
            if step > 1, let frame = frame(at: index), let raster = frame.raster {
                let small = raster.resized(width: max(1, raster.width / step), height: max(1, raster.height / step))
                return makeImage(small, colorSpace(profile: frame.profile, model: raster.model))
            }
            let image = image(at: index).image
            if (options?["kCGImageSourceShouldCache"] as? NSNumber)?.boolValue == false { images[index] = nil }
            return image
        }
    }

    func thumbnail(at index: Int, _ options: NSDictionary?) -> CGImage? {
        let longest = options?.number("kCGImageSourceThumbnailMaxPixelSize").map { Int(max(0, min(65535, $0))) } ?? 0
        // QUIRK: without a size, a thumbnail that is always made is the image itself. Observed on macOS 27.0; the public test pins it.
        if options?.isOn("kCGImageSourceCreateThumbnailFromImageAlways") == true, options?["kCGImageSourceThumbnailMaxPixelSize"] == nil {
            return image(at: index, nil)
        }
        guard let frame = frame(at: index), var raster = frame.raster else { return nil }
        if longest > 0, max(raster.width, raster.height) > longest {
            let size = Raster.fitted(raster.width, raster.height, longest: longest)
            raster = raster.resized(width: size.width, height: size.height)
        }
        if options?.isOn("kCGImageSourceCreateThumbnailWithTransform") == true { raster = raster.upright(from: frame.properties[""]?["Orientation"]?.whole ?? 1) }
        return makeThumbnail(raster, colorSpace(profile: frame.profile, model: raster.model))
    }

    func forget(at index: Int) { lock.withLock { images[index] = nil } }
}

func source(_ object: AnyObject) -> ImageSource { unsafeDowncast(object, to: ImageSource.self) }

@_cdecl("CGImageSourceGetTypeID")
public func sourceTypeID() -> CFTypeID { sourceType }

@_cdecl("CGImageSourceCopyTypeIdentifiers")
public func sourceTypes() -> Unmanaged<AnyObject>? { owned(ImageFormat.readable as NSArray) }

@_cdecl("CGImageSourceCreateWithDataProvider")
public func sourceWithProvider(_ provider: CGDataProvider, _ options: NSDictionary?) -> Unmanaged<AnyObject>? {
    provider.data.flatMap { owned(ImageSource(data: $0 as Data, options: options)) }
}

@_cdecl("CGImageSourceCreateWithData")
public func sourceWithData(_ data: NSData, _ options: NSDictionary?) -> Unmanaged<AnyObject>? { owned(ImageSource(data: data as Data, options: options)) }

@_cdecl("CGImageSourceCreateWithURL")
public func sourceWithURL(_ url: NSURL, _ options: NSDictionary?) -> Unmanaged<AnyObject>? {
    (try? Data(contentsOf: url as URL)).flatMap { owned(ImageSource(data: $0, options: options)) }
}

@_cdecl("CGImageSourceCreateIncremental")
public func incrementalSource(_ options: NSDictionary?) -> Unmanaged<AnyObject>? { owned(ImageSource(data: nil, options: options)) }

@_cdecl("CGImageSourceUpdateData")
public func updateSource(_ object: AnyObject, _ data: NSData, _ isFinal: Bool) { source(object).update(data as Data, isFinal: isFinal) }

@_cdecl("CGImageSourceUpdateDataProvider")
public func updateSourceProvider(_ object: AnyObject, _ provider: CGDataProvider, _ isFinal: Bool) {
    if let data = provider.data { source(object).update(data as Data, isFinal: isFinal) }
}

@_cdecl("CGImageSourceGetType")
public func typeOfSource(_ object: AnyObject) -> Unmanaged<AnyObject>? {
    // The caller doesn't release it, so it is one of those that are kept for good.
    source(object).identifier.flatMap { typeNames[$0] }.map(Unmanaged.passUnretained)
}
nonisolated(unsafe) private let typeNames: [String: AnyObject] = Dictionary(uniqueKeysWithValues: ImageFormat.readable.map { ($0, $0 as NSString) })

@_cdecl("CGImageSourceGetCount")
public func countOfSource(_ object: AnyObject) -> Int { source(object).count }

@_cdecl("CGImageSourceGetPrimaryImageIndex")
public func primaryIndex(_ object: AnyObject) -> Int { 0 }

@_cdecl("CGImageSourceGetStatus")
public func statusOfSource(_ object: AnyObject) -> Int32 { source(object).status }

@_cdecl("CGImageSourceGetStatusAtIndex")
public func statusOfImage(_ object: AnyObject, _ index: Int) -> Int32 { source(object).status(at: index) }

@_cdecl("CGImageSourceCopyProperties")
public func propertiesOfSource(_ object: AnyObject, _ options: NSDictionary?) -> Unmanaged<AnyObject>? { owned(source(object).properties) }

@_cdecl("CGImageSourceCopyPropertiesAtIndex")
public func propertiesOfImage(_ object: AnyObject, _ index: Int, _ options: NSDictionary?) -> Unmanaged<AnyObject>? {
    owned(source(object).properties(at: index))
}

@_cdecl("CGImageSourceCopyMetadataAtIndex")
public func metadataOfImage(_ object: AnyObject, _ index: Int, _ options: NSDictionary?) -> Unmanaged<AnyObject>? {
    owned(source(object).metadata(at: index).map { ImageMetadata($0) })
}

@_cdecl("CGImageSourceCreateImageAtIndex")
public func imageOfSource(_ object: AnyObject, _ index: Int, _ options: NSDictionary?) -> Unmanaged<CGImage>? {
    source(object).image(at: index, options).map(Unmanaged.passRetained)
}

@_cdecl("CGImageSourceCreateThumbnailAtIndex")
public func thumbnailOfSource(_ object: AnyObject, _ index: Int, _ options: NSDictionary?) -> Unmanaged<CGImage>? {
    source(object).thumbnail(at: index, options).map(Unmanaged.passRetained)
}

@_cdecl("CGImageSourceRemoveCacheAtIndex")
public func forgetImage(_ object: AnyObject, _ index: Int) { source(object).forget(at: index) }

// No kind of file that is read has depths, mattes or gain maps.
@_cdecl("CGImageSourceCopyAuxiliaryDataInfoAtIndex")
public func auxiliaryData(_ object: AnyObject, _ index: Int, _ type: NSString) -> Unmanaged<AnyObject>? { nil }

// QUIRK: the types can be chosen once; an empty list, or one without any of the known types, leaves none. Observed on macOS 27.0; the public test pins it.
@_cdecl("CGImageSourceSetAllowableTypes")
public func setAllowableTypes(_ types: NSArray) -> Int32 {
    allowed.withLock {
        guard allowedTypes == nil else { return -50 }
        allowedTypes = Set(types.compactMap { $0 as? String })
        return 0
    }
}
