import Foundation

@objc @implementation
extension NSManagedObjectModelReference {
    @nonobjc final private var storedModel: NSManagedObjectModel?
    @nonobjc final private var storedChecksum: String = ""

    @objc(resolvedModel)
    var resolvedModel: NSManagedObjectModel {
        guard let model = storedModel else { fatalError("not implemented") }
        return model
    }

    /// The checksum the referenced model version is expected to have.
    @objc(versionChecksum)
    var versionChecksum: String { storedChecksum }

    /// Makes a reference to a model already in memory, expected to have the checksum.
    @objc(initWithModel:versionChecksum:)
    init(model: NSManagedObjectModel, versionChecksum: String) {
        storedModel = model
        storedChecksum = versionChecksum
        super.init()
    }

    @objc(initWithFileURL:versionChecksum:)
    init(fileURL: URL, versionChecksum: String) {
        fatalError("not implemented")
    }

    @objc(initWithEntityVersionHashes:inBundle:versionChecksum:)
    init(entityVersionHashes versionHash: [AnyHashable : Any], in bundle: Bundle?, versionChecksum: String) {
        fatalError("not implemented")
    }

    @objc(initWithName:inBundle:versionChecksum:)
    init(name modelName: String, in bundle: Bundle?, versionChecksum: String) {
        fatalError("not implemented")
    }
}
