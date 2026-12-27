import Foundation

// Data assets. Compiled asset catalogs are not read here; a data asset is
// found among the data a program registered for a bundle.

/// The registered data, by bundle path and name.
private enum DataAssets {
    static let lock = NSLock()
    nonisolated(unsafe) static var entries: [String: (data: Data, type: String)] = [:]

    static func key(_ name: String, _ bundle: Bundle) -> String { bundle.bundlePath + "\u{0}" + name }
}

@objc @implementation
extension NSDataAsset {
    @nonobjc final let assetName: String
    @nonobjc final let bytes: Data
    @nonobjc final let type: String

    /// QUIRK: an asset is found by its name, and making one with nothing raises an invalid argument exception; observed
    /// on Mac Catalyst 27.0, pinned by runClassCreationTests.
    @objc override init() {
        (assetName, bytes, type) = ("", Data(), "")
        super.init()
        NSException(name: .invalidArgumentException, reason: "A data asset needs a name: make it with initWithName: or initWithName:bundle:.").raise()
    }

    @objc(initWithName:) convenience init?(name: NSDataAssetName) { self.init(name: name, bundle: .main) }

    @objc(initWithName:bundle:) init?(name: NSDataAssetName, bundle: Bundle) {
        DataAssets.lock.lock()
        let found = DataAssets.entries[DataAssets.key(name, bundle)]
        DataAssets.lock.unlock()
        guard let found else { return nil }
        assetName = name
        bytes = found.data
        type = found.type
        super.init()
    }

    @objc var name: NSDataAssetName { assetName }

    @objc var data: Data { bytes }

    @objc var typeIdentifier: String { type }

    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { self }

    @objc(_compatRegisterData:typeIdentifier:named:bundle:)
    class func _compatRegister(_ data: Data?, typeIdentifier: String, named name: NSDataAssetName, bundle: Bundle) {
        DataAssets.lock.lock(); defer { DataAssets.lock.unlock() }
        DataAssets.entries[DataAssets.key(name, bundle)] = data.map { ($0, typeIdentifier) }
    }
}
