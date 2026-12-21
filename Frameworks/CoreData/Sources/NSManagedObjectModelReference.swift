import Foundation
import CoreDataPrivate

/// Where a model reference finds its model, boxed: an implementation's stored properties must
/// have a fixed size.
private final class ModelSource {
    enum Place {
        case model(NSManagedObjectModel)
        case file(URL)
        case name(String, Bundle?)
        case versionHashes([String: Data], Bundle?)
    }

    let place: Place

    init(_ place: Place) { self.place = place }
}

@objc @implementation
extension NSManagedObjectModelReference {
    @nonobjc final private var source = ModelSource(.name("", nil))
    @nonobjc final private var loadedModel: NSManagedObjectModel?
    @nonobjc final private var storedChecksum: String = ""

    // QUIRK: a reference whose model cannot be found does not fail when it is made; its resolved
    // model is an empty model. Observed on macOS 27 by making references to a missing model name
    // and a missing file and reading resolvedModel; pinned by Tests/References.swift.
    /// The model the reference names, found the first time it is asked for: the model given, the
    /// model at the file URL, the model of that name in the bundle, or the model in the bundle whose
    /// entities have the version hashes. An empty model when none is found.
    @objc(resolvedModel)
    var resolvedModel: NSManagedObjectModel {
        if let loadedModel { return loadedModel }
        let model = findModel() ?? NSManagedObjectModel()
        loadedModel = model
        return model
    }

    /// The checksum the referenced model version is expected to have.
    @objc(versionChecksum)
    var versionChecksum: String { storedChecksum }

    /// Makes a reference to a model already in memory, expected to have the checksum.
    @objc(initWithModel:versionChecksum:)
    init(model: NSManagedObjectModel, versionChecksum: String) {
        source = ModelSource(.model(model))
        storedChecksum = versionChecksum
        super.init()
    }

    /// Makes a reference to the compiled model at a file URL (.mom, or a .momd's current version).
    @objc(initWithFileURL:versionChecksum:)
    init(fileURL: URL, versionChecksum: String) {
        source = ModelSource(.file(fileURL))
        storedChecksum = versionChecksum
        super.init()
    }

    /// Makes a reference to the model in a bundle (the main bundle when nil) whose entities have the
    /// version hashes, keyed by entity name.
    @objc(initWithEntityVersionHashes:inBundle:versionChecksum:)
    init(entityVersionHashes versionHash: [AnyHashable : Any], in bundle: Bundle?, versionChecksum: String) {
        var hashes: [String: Data] = [:]
        for (name, hash) in versionHash {
            if let name = name as? String, let hash = hash as? Data { hashes[name] = hash }
        }
        source = ModelSource(.versionHashes(hashes, bundle))
        storedChecksum = versionChecksum
        super.init()
    }

    /// Makes a reference to the model of a name (a .mom or .momd resource) in a bundle, the main
    /// bundle when nil.
    @objc(initWithName:inBundle:versionChecksum:)
    init(name modelName: String, in bundle: Bundle?, versionChecksum: String) {
        source = ModelSource(.name(modelName, bundle))
        storedChecksum = versionChecksum
        super.init()
    }
}

extension NSManagedObjectModelReference {
    /// Loads the model the reference's source names.
    @nonobjc final private func findModel() -> NSManagedObjectModel? {
        switch source.place {
        case .model(let model):
            return model
        case .file(let url):
            return NSManagedObjectModel(contentsOf: url)
        case .name(let name, let bundle):
            let bundle = bundle ?? .main
            guard let url = bundle.url(forResource: name, withExtension: "momd") ?? bundle.url(forResource: name, withExtension: "mom") else { return nil }
            return NSManagedObjectModel(contentsOf: url)
        case .versionHashes(let hashes, let bundle):
            guard let resources = (bundle ?? .main).resourcePath else { return nil }
            for path in ModelFiles.allVersions(inDirectory: resources) {
                guard let model = NSManagedObjectModel(contentsOf: URL(fileURLWithPath: path)) else { continue }
                if model.entityVersionHashesByName == hashes { return model }
            }
            return nil
        }
    }
}
