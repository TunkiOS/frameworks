import Foundation
import SpriteCore
internal import SpriteFormats

/// Finds the files SpriteKit's named lookups find, in a program's resource folders.
///
/// What is found, observed on macOS 27 with `SKTexture(imageNamed:)`, `SKTextureAtlas(named:)` and
/// `SKTileSet(named:)` on a display of scale 2: a name with or without its extension; a path below a
/// resource folder but not a bare name in a subfolder; letter case as written; the variant of the
/// display's scale first among `name.png`, `name@2x.png` and `name@3x.png`.
public struct ResourceFinder: Sendable {
    private let locator: ResourceLocator

    /// A finder that looks in the folders, in order, preferring image variants of the scale.
    public init(directories: [URL], scale: Int) {
        locator = ResourceLocator(directories: directories, scale: scale)
    }

    /// The display scale whose image variants are preferred.
    public var scale: Int { locator.scale }

    /// The image file for a name and the scale its name declares, or nil.
    public func image(named name: String) -> (url: URL, scale: Int)? {
        locator.image(named: name).map { ($0.url, $0.scale) }
    }

    /// The file or folder with the name and extension (which the name may already have), or nil.
    public func resource(named name: String, extension ext: String) -> URL? {
        locator.resource(named: name, extension: ext)
    }

    /// Every resource directly in the folders with the extension, sorted by name.
    public func resources(withExtension ext: String) -> [URL] {
        locator.resources(withExtension: ext)
    }

    /// The scale a file name's `@2x`-style suffix gives, after any extension, or 1.
    public static func scale(ofFileName name: String) -> Int {
        ResourceLocator.scaleSuffix(of: (name as NSString).deletingPathExtension).scale ?? 1
    }
}

/// Pixels read when first needed, then kept: the image behind a texture made from a name.
public struct DeferredImage: Sendable {
    fileprivate let image: LazyImage

    /// An image `load` reads when its pixels are first asked for.
    public init(_ load: @escaping @Sendable () -> PixelBuffer?) {
        image = LazyImage(load)
    }

    fileprivate init(image: LazyImage) {
        self.image = image
    }

    /// Whether the pixels have been read, or the read was tried.
    public var isLoaded: Bool { image.isLoaded }

    /// The pixels, read now if they have not been yet.
    public var pixels: PixelBuffer? { image.pixels }
}

/// Images made from files, shared by file, so a file is read once and every texture of it shows
/// the same pixels.
///
/// QUIRK: two textures of one name share the image the first one read, even after the file changes;
/// observed on macOS 27 by replacing the file between `SKTexture(imageNamed:)` calls, pinned by
/// `sharesImagesByFile` in ContentResourceTests.swift.
public enum SharedImages {
    private static let cache = ImageCache()

    /// The image kept for the key, or a new one that `load` reads when first needed.
    public static func image(forKey key: String, load: @escaping @Sendable () -> PixelBuffer?) -> DeferredImage {
        DeferredImage(image: cache.image(forKey: key, load: load))
    }

    /// Forgets every image, so files are read again.
    public static func removeAll() { cache.removeAll() }
}

extension TextureStore {
    /// The texture of a deferred image, reading and storing its pixels the first time; textures of
    /// one image share its identifier. Nil when the pixels cannot be read.
    public func texture(of image: DeferredImage) -> Texture? {
        deferredTexture(for: ObjectIdentifier(image.image), keeping: image.image) { image.pixels }
    }
}

/// A compiled texture atlas (an `.atlasc` folder): its sheets and where each image sits on them.
public final class CompiledAtlas: Sendable {
    /// One image of the atlas.
    public struct Entry: Sendable {
        /// The name the atlas lists, with any extension and scale suffix (`"hero@2x.png"`).
        public let fileName: String
        /// The name without extension or scale suffix (`"hero"`).
        public let name: String
        /// The scale its name declares, 1 without a suffix.
        public let scale: Int
        /// The sheet's image file.
        public let page: URL
        /// Where the image sits on the sheet, in pixels from the top left.
        public let frame: Rect
        /// Whether the image was turned or trimmed to fit, so it is not a plain part of the sheet.
        public let isTransformed: Bool
        fileprivate let region: AtlasRegion
    }

    /// The atlas folder.
    public let folder: URL
    /// Every image, in the atlas's order.
    public let entries: [Entry]

    /// Reads the property list of a compiled atlas folder; nil when it has none or it cannot be read.
    public init?(folder: URL) {
        guard let files = try? FileManager.default.contentsOfDirectory(atPath: folder.path),
              let list = files.sorted().first(where: { $0.hasSuffix(".plist") }),
              let data = try? Data(contentsOf: folder.appendingPathComponent(list)),
              let document = try? SpriteKitAtlas.parse(propertyList: data) else { return nil }
        self.folder = folder
        entries = document.pages.flatMap { page in
            page.regions.map { region in
                Entry(fileName: region.fileName, name: region.name, scale: ResourceFinder.scale(ofFileName: region.fileName),
                      page: folder.appendingPathComponent(page.imageName), frame: region.frame,
                      isTransformed: !region.isUntransformed, region: region)
            }
        }
    }

    /// The names the atlas lists, sorted.
    public var textureNames: [String] { entries.map(\.fileName).sorted() }

    /// The entry a name finds, as ``TextureNames/match(_:in:scale:exact:)`` chooses among the listed names.
    ///
    /// QUIRK: `textureNamed("hero.png")` gives the image listed as `hero.png` even when `hero@2x.png`
    /// is there, while `textureNamed("hero")` gives the display scale's; observed on macOS 27 with an
    /// atlas compiled by Xcode's TextureAtlas tool, pinned by `findsAtlasEntries` in ContentResourceTests.swift.
    public func entry(named query: String, scale displayScale: Int, exact: Bool = true) -> Entry? {
        guard let name = TextureNames.match(query, in: entries.map(\.fileName), scale: displayScale, exact: exact) else { return nil }
        return entries.first { $0.fileName == name }
    }

    /// An entry's image cut out of its sheet's pixels, turned upright and with trimmed edges restored.
    public func pixels(of entry: Entry, inPage page: PixelBuffer) -> PixelBuffer? {
        try? entry.region.extract(from: page)
    }
}

/// How a texture name given to an atlas finds one of the names it lists.
public enum TextureNames {
    /// The listed name a query finds: the same name when `exact` and it is listed; else one that is the
    /// same apart from an image extension and a scale suffix, the display scale's first, then the plain
    /// one, then the largest. A query with a scale suffix asks for that scale.
    public static func match(_ query: String, in names: [String], scale displayScale: Int, exact: Bool = true) -> String? {
        if exact, names.contains(query) { return query }
        let wanted = parts(of: query)
        let candidates = names.map { (name: $0, scale: parts(of: $0).scale ?? 1, base: parts(of: $0).name) }
            .filter { $0.base == wanted.name }
        if let declared = wanted.scale { return candidates.first { $0.scale == declared }?.name }
        return (candidates.first { $0.scale == displayScale }
            ?? candidates.first { $0.scale == 1 }
            ?? candidates.max { $0.scale < $1.scale })?.name
    }

    /// A name without an image extension and scale suffix, and the scale the suffix gives (nil without one).
    static func parts(of fileName: String) -> (name: String, scale: Int?) {
        var base = fileName
        let ext = (fileName as NSString).pathExtension
        if !ext.isEmpty, ResourceLocator.imageExtensions.contains(ext.lowercased()) { base = (fileName as NSString).deletingPathExtension }
        let (name, scale) = ResourceLocator.scaleSuffix(of: base)
        return (name, scale)
    }
}
