import Foundation

@objc @implementation
extension CAPackage {
    @nonobjc private let root = CALayer()

    /// A package with an empty root layer: the archive formats are not read here.
    @nonobjc private final class func empty() -> CAPackage { CAPackage() }

    /// Loads the package at a URL.
    @objc(packageWithContentsOfURL:type:options:error:)
    class func package(contentsOf url: URL, type: CAPackageType, options: [AnyHashable: Any]?) throws -> CAPackage { empty() }

    /// Loads a package from data.
    @objc(packageWithData:type:options:error:)
    class func package(data: Data, type: CAPackageType, options: [AnyHashable: Any]?) throws -> CAPackage { empty() }

    /// The root layer, which has no sublayers.
    @objc var rootLayer: CALayer? { root }

    /// Whether the geometry is flipped.
    @objc(geometryFlipped) var isGeometryFlipped: Bool { @objc(isGeometryFlipped) get { false } }

    /// An object the package published by name; none is.
    @objc(publishedObjectWithName:) func publishedObject(withName name: String) -> Any? { nil }
}
