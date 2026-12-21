#if os(macOS)
import AppKitPrivate
import Foundation

@objc @implementation
extension NSDataAsset {
    @nonobjc private let assetName: String
    @nonobjc private let bytes: Data
    @nonobjc private let type: String

    /// Looks in the main bundle.
    @objc(initWithName:) convenience init?(name: NSDataAsset.Name) {
        self.init(name: name, bundle: .main)
    }

    /// Reads the data set from the bundle's catalog through the catalog reader.
    @objc(initWithName:bundle:) init?(name: NSDataAsset.Name, bundle: Bundle) {
        guard let resources = bundle.resourcePath, let found = AssetCatalogs.reader.data(named: name, resources: resources) else { return nil }
        assetName = name
        bytes = Data(found.bytes)
        type = found.typeIdentifier ?? "public.data"
        super.init()
    }

    /// The name given.
    @objc var name: NSDataAsset.Name { assetName }
    /// The bytes found.
    @objc var data: Data { bytes }
    /// The type found.
    @objc var typeIdentifier: String { type }

    /// The asset itself: it does not change.
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any { self }
}
#endif
