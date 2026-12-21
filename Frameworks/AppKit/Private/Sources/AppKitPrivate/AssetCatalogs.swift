/// A data set in a compiled asset catalog: its bytes and their type.
public struct CatalogData: Equatable, Sendable {
    /// The bytes.
    public var bytes: [UInt8]
    /// The uniform type identifier the catalog gives them, if any.
    public var typeIdentifier: String?

    /// Data of a type.
    public init(bytes: [UInt8], typeIdentifier: String?) {
        self.bytes = bytes
        self.typeIdentifier = typeIdentifier
    }
}

/// A named color in a compiled asset catalog, as sRGB components.
public struct CatalogColor: Equatable, Sendable {
    /// Red, green, blue and alpha, each 0 to 1.
    public var red, green, blue, alpha: Double

    /// A color of these components.
    public init(red: Double, green: Double, blue: Double, alpha: Double) {
        (self.red, self.green, self.blue, self.alpha) = (red, green, blue, alpha)
    }
}

/// Reads the compiled asset catalog ("Assets.car") of a bundle's resources.
/// The system has no public reader for the format, so the default finds
/// nothing; a host that can read catalogs sets its own.
public protocol AssetCatalogReader: AnyObject {
    /// The data set of the name in the catalog in the resources folder.
    func data(named name: String, resources: String) -> CatalogData?
    /// The color of the name, for a dark or light appearance.
    func color(named name: String, resources: String, dark: Bool) -> CatalogColor?
}

/// The asset catalog reader AppKit uses.
public enum AssetCatalogs {
    private final class NoReader: AssetCatalogReader {
        func data(named name: String, resources: String) -> CatalogData? { nil }
        func color(named name: String, resources: String, dark: Bool) -> CatalogColor? { nil }
    }

    /// The reader in use; by default one that finds nothing.
    nonisolated(unsafe) public static var reader: AssetCatalogReader = NoReader()
}
