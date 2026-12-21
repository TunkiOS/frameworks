#if canImport(CoreGraphics)
import CoreGraphics

/// A symbol image as a picture: its pixels and its size in points.
public struct SymbolPicture {
    /// The pixels.
    public var image: CGImage
    /// The size the symbol is drawn at, in points.
    public var size: CGSize

    /// A picture of a size.
    public init(image: CGImage, size: CGSize) {
        self.image = image
        self.size = size
    }
}

/// Draws symbols by name. The system offers no public way to draw its own
/// symbols apart from AppKit, so the default draws none and symbol images
/// are not found; a host that can draw symbols sets its own.
public protocol SymbolImageProvider: AnyObject {
    /// The system symbol of the name, for a value from 0 to 1 (NaN for none).
    func systemSymbol(named name: String, variableValue: Double) -> SymbolPicture?
    /// The symbol of the name in the catalog in the resources folder.
    func catalogSymbol(named name: String, resources: String, variableValue: Double) -> SymbolPicture?
}

/// The symbol provider AppKit uses.
public enum SymbolImages {
    private final class NoProvider: SymbolImageProvider {
        func systemSymbol(named name: String, variableValue: Double) -> SymbolPicture? { nil }
        func catalogSymbol(named name: String, resources: String, variableValue: Double) -> SymbolPicture? { nil }
    }

    /// The provider in use; by default one that draws none.
    nonisolated(unsafe) public static var provider: SymbolImageProvider = NoProvider()
}

/// The image file types of the older image API, made from the types an
/// image reader can read: each type's filename extensions, lower and upper
/// case, then each type's four-character file type in quotes.
public enum ImageFileTypeLists {
    /// The extensions and quoted file types of the type identifiers, each once, in order.
    public static func fileTypes(extensions: [[String]], fileTypeCodes: [String]) -> [String] {
        var seen = Set<String>()
        var list: [String] = []
        func add(_ entry: String) { if seen.insert(entry).inserted { list.append(entry) } }
        for group in extensions {
            for name in group {
                add(name.lowercased())
                add(name.uppercased())
            }
        }
        for code in fileTypeCodes { add("'" + code + "'") }
        return list
    }

    /// The pasteboard types for the file types: a typed file name type for each,
    /// then the older TIFF, PNG and PDF pasteboard types.
    public static func pasteboardTypes(fileTypes: [String]) -> [String] {
        fileTypes.map { "NSTypedFilenamesPboardType:" + $0 } + ["NeXT TIFF v4.0 pasteboard type", "Apple PNG pasteboard type", "Apple PDF pasteboard type"]
    }
}
#endif
