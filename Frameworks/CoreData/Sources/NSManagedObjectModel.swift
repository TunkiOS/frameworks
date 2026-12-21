import Foundation
import CoreDataPrivate

@objc @implementation
extension NSManagedObjectModel {
    @nonobjc final private var storedEntities: [NSEntityDescription] = []
    /// Configuration names in the order they were first set, with their entities.
    @nonobjc final private var configurationNames: [String] = []
    @nonobjc final private var configurationEntities: [String: [NSEntityDescription]] = [:]
    @nonobjc final private var templates: [String: NSFetchRequest<any NSFetchRequestResult>] = [:]
    @nonobjc final private var storedLocalization: [String: String]?
    @nonobjc final private var storedVersionIdentifiers: Set<AnyHashable> = []
    /// The entities as handed out to fast enumeration, kept alive while it runs.
    @nonobjc final private var enumeratedEntities: NSArray = []

    /// The models compiled into the bundles' resources (the main bundle's when nil) merged into
    /// one; nil when there are none.
    @objc(mergedModelFromBundles:)
    class func mergedModel(from bundles: [Bundle]?) -> NSManagedObjectModel? {
        let models = (bundles ?? [Bundle.main]).flatMap { bundle -> [ManagedModel] in
            guard let resources = bundle.resourcePath else { return [] }
            return ModelFiles.models(inDirectory: resources).compactMap { try? ManagedModel(contentsOf: URL(fileURLWithPath: $0)) }
        }
        guard !models.isEmpty else { return nil }
        return described(models.reduce(ManagedModel()) { $0.merged(with: $1) })
    }

    /// A model holding the entities of every model given.
    @objc(modelByMergingModels:)
    /*not inherited*/ init?(byMerging models: [NSManagedObjectModel]?) {
        guard let models else { return nil }
        let merged = NSManagedObjectModel.described(models.reduce(ManagedModel()) { $0.merged(with: $1.engineModel) })
        super.init()
        entities = merged.entities
    }

    /// Creates an empty model.
    // Required so that copies can be made with `type(of: self).init()`; kept out of the public
    // Swift API by the SPI group, where NSObject's initializer already serves.
    @_spi(CoreDataCopying) @objc(init) public required override init() {
        super.init()
    }

    /// Reads a compiled model: a .mom file, or the current version in a .momd directory.
    @objc(initWithContentsOfURL:)
    convenience init?(contentsOf url: URL) {
        guard let model = try? ManagedModel(contentsOf: url) else { return nil }
        self.init()
        entities = NSManagedObjectModel.described(model).entities
    }

    /// The model's entities keyed by name.
    @objc(entitiesByName)
    var entitiesByName: [String : NSEntityDescription] {
        NSEntityDescription.keyedByName(storedEntities) { $0.name }
    }

    /// The model's entities. Setting them makes this model their owner.
    @objc(entities)
    var entities: [NSEntityDescription] {
        get { storedEntities }
        set {
            for entity in storedEntities where entity.ownerModel === self { entity.ownerModel = nil }
            storedEntities = newValue
            for entity in newValue { entity.ownerModel = self }
        }
    }

    /// The names of the model's configurations.
    @objc(configurations)
    var configurations: [String] { configurationNames }

    /// The entities of a configuration, every entity when the name is nil, or nil for an unknown
    /// configuration.
    @objc(entitiesForConfiguration:)
    func entities(forConfigurationName configuration: String?) -> [NSEntityDescription]? {
        guard let configuration else { return storedEntities }
        return configurationEntities[configuration]
    }

    /// Makes a configuration of the given entities, replacing one of the same name.
    @objc(setEntities:forConfiguration:)
    func setEntities(_ entities: [NSEntityDescription], forConfigurationName configuration: String) {
        if configurationEntities[configuration] == nil { configurationNames.append(configuration) }
        configurationEntities[configuration] = entities
    }

    /// Keeps a fetch request under a name, or removes the one kept there when it is nil.
    @objc(setFetchRequestTemplate:forName:)
    func setFetchRequestTemplate(_ fetchRequestTemplate: NSFetchRequest<any NSFetchRequestResult>?, forName name: String) {
        templates[name] = fetchRequestTemplate
    }

    /// The fetch request kept under a name.
    @objc(fetchRequestTemplateForName:)
    func fetchRequestTemplate(forName name: String) -> NSFetchRequest<any NSFetchRequestResult>? {
        templates[name]
    }

    /// A copy of the fetch request kept under a name, with the variables of its predicate replaced.
    @objc(fetchRequestFromTemplateWithName:substitutionVariables:)
    func fetchRequestFromTemplate(withName name: String, substitutionVariables variables: [String : Any]) -> NSFetchRequest<any NSFetchRequestResult>? {
        guard let template = templates[name] else { return nil }
        let request = unsafeBitCast(template.copy() as AnyObject, to: NSFetchRequest<any NSFetchRequestResult>.self)
        request.predicate = template.predicate?.withSubstitutionVariables(variables)
        return request
    }

    /// Translations of entity and property names, for error messages.
    @objc(localizationDictionary)
    var localizationDictionary: [String : String]? {
        get { storedLocalization }
        set { storedLocalization = newValue }
    }

    /// The merged model of the bundles, if a store with the metadata can use it.
    @objc(mergedModelFromBundles:forStoreMetadata:)
    class func mergedModel(from bundles: [Bundle]?, forStoreMetadata metadata: [String : Any]) -> NSManagedObjectModel? {
        guard let model = mergedModel(from: bundles), model.isConfiguration(withName: nil, compatibleWithStoreMetadata: metadata) else { return nil }
        return model
    }

    /// The merge of the models, if a store with the metadata can use it.
    @objc(modelByMergingModels:forStoreMetadata:)
    /*not inherited*/ init?(byMerging models: [NSManagedObjectModel], forStoreMetadata metadata: [String : Any]) {
        let merged = NSManagedObjectModel.described(models.reduce(ManagedModel()) { $0.merged(with: $1.engineModel) })
        super.init()
        entities = merged.entities
        guard isConfiguration(withName: nil, compatibleWithStoreMetadata: metadata) else { return nil }
    }

    /// The kept fetch requests keyed by name.
    @objc(fetchRequestTemplatesByName)
    var fetchRequestTemplatesByName: [String : NSFetchRequest<any NSFetchRequestResult>] { templates }

    /// The developer's identifiers for this version of the model.
    @objc(versionIdentifiers)
    var versionIdentifiers: Set<AnyHashable> {
        get { storedVersionIdentifiers }
        set { storedVersionIdentifiers = newValue }
    }

    /// Whether the entities of a configuration (all when nil) hash as the metadata's version
    /// hashes record; metadata without hashes accepts any model.
    @objc(isConfiguration:compatibleWithStoreMetadata:)
    func isConfiguration(withName configuration: String?, compatibleWithStoreMetadata metadata: [String : Any]) -> Bool {
        guard let recorded = metadata[NSStoreModelVersionHashesKey] as? [String: Data] else { return true }
        let entities = self.entities(forConfigurationName: configuration) ?? []
        guard Set(entities.compactMap(\.name)) == Set(recorded.keys) else { return false }
        return entities.allSatisfy { recorded[$0.name ?? ""] == VersionHashes.entity($0) }
    }

    /// Each entity's version hash, by name.
    @objc(entityVersionHashesByName)
    var entityVersionHashesByName: [String : Data] {
        var hashes: [String: Data] = [:]
        for entity in storedEntities { hashes[entity.name ?? ""] = VersionHashes.entity(entity) }
        return hashes
    }

    /// A digest of every entity's version hash, in Base64.
    @objc(versionChecksum)
    var versionChecksum: String {
        let joined = entityVersionHashesByName.sorted { $0.key < $1.key }.map { $0.key + "=" + $0.value.base64EncodedString() }
        return VersionHashes.digest(joined.joined(separator: "\u{1}")).base64EncodedString()
    }

    /// The checksum of each version in a .momd directory, by version name.
    @objc(checksumsForVersionedModelAtURL:error:)
    class func __checksumsForVersionedModel(at modelURL: URL) throws -> [String : String] {
        let names = (try? FileManager.default.contentsOfDirectory(atPath: modelURL.path)) ?? []
        var checksums: [String: String] = [:]
        for name in names where name.hasSuffix(".mom") {
            guard let model = NSManagedObjectModel(contentsOf: modelURL.appendingPathComponent(name)) else { continue }
            checksums[String(name.dropLast(4))] = model.versionChecksum
        }
        guard !checksums.isEmpty else {
            throw NSError(domain: NSCocoaErrorDomain, code: NSFileReadCorruptFileError,
                          userInfo: [NSFilePathErrorKey: modelURL.path])
        }
        return checksums
    }

    /// Archives the model under the keys and in the shapes the model compiler writes: its entities
    /// and fetch request templates keyed by name, its configurations as sets of entities, and its
    /// version identifiers.
    @objc(encodeWithCoder:)
    func encode(with coder: NSCoder) {
        coder.encodeObject(NSDictionary(dictionary: entitiesByName), forKey: .entities)
        var configurations: [String: NSSet] = [:]
        for name in configurationNames { configurations[name] = NSSet(array: configurationEntities[name] ?? []) }
        coder.encodeObject(configurations as NSDictionary, forKey: .configurations)
        coder.encodeObject(templates as NSDictionary, forKey: .fetchRequestTemplates)
        coder.encodeObject(NSSet(set: storedVersionIdentifiers), forKey: .versionIdentifiers)
        coder.encodeObject(storedLocalization.map { $0 as NSDictionary }, forKey: .localizationDictionary)
    }

    // QUIRK: the system framework's archive of a model has no localization dictionary, so a model it
    // archived comes back without one; this framework keeps it under a key of its own. Observed on
    // macOS 27 by archiving a model with a localization dictionary and reading it back; pinned by
    // the "archiving" tests.
    /// Reads a model archived by -encodeWithCoder: or compiled by the model compiler. Entities come
    /// back in name order.
    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        super.init()
        let byName = coder.decodeDescriptionDictionary(.entities, of: NSEntityDescription.self) ?? [:]
        entities = byName.sorted { $0.key < $1.key }.map(\.value)
        let configurations = coder.decodeDescriptionDictionary(.configurations, of: NSSet.self) ?? [:]
        for (name, members) in configurations.sorted(by: { $0.key < $1.key }) {
            let chosen = members.compactMap { $0 as? NSEntityDescription }
            setEntities(storedEntities.filter { entity in chosen.contains { $0 === entity } }, forConfigurationName: name)
        }
        templates = coder.decodeFetchRequestDictionary(.fetchRequestTemplates) ?? [:]
        storedVersionIdentifiers = (coder.decodePropertyList(.versionIdentifiers) as? NSSet).map { Set($0.compactMap { $0 as? AnyHashable }) } ?? []
        storedLocalization = coder.decodePropertyList(.localizationDictionary) as? [String: String]
    }

    /// A model with copies of the entities, the same configurations (naming the copies), fetch
    /// requests, translations and version identifiers.
    @objc(copyWithZone:)
    func copy(with zone: NSZone? = nil) -> Any {
        let copy = type(of: self).init()
        var copies: [ObjectIdentifier: NSEntityDescription] = [:]
        copy.entities = storedEntities.map { entity in
            let entityCopy = entity.copy() as! NSEntityDescription
            copies[ObjectIdentifier(entity)] = entityCopy
            return entityCopy
        }
        copy.configurationNames = configurationNames
        copy.configurationEntities = configurationEntities.mapValues { $0.map { copies[ObjectIdentifier($0)] ?? $0 } }
        copy.templates = templates
        copy.storedLocalization = storedLocalization
        copy.storedVersionIdentifiers = storedVersionIdentifiers
        return copy
    }

    /// Enumerates the model's entities.
    @objc(countByEnumeratingWithState:objects:count:)
    func countByEnumerating(with state: UnsafeMutablePointer<NSFastEnumerationState>, objects buffer: AutoreleasingUnsafeMutablePointer<AnyObject?>, count len: UInt) -> UInt {
        if state.pointee.state == 0 { enumeratedEntities = storedEntities as NSArray }
        return UInt(enumeratedEntities.countByEnumerating(with: state, objects: buffer, count: Int(len)))
    }
}

// The headers declare these as class factory methods; the initializers above give the instance
// side, and these the class methods compiled callers send.
extension NSManagedObjectModel {
    /// A model holding the entities of every model given; nil for nil.
    @objc(modelByMergingModels:)
    class func merging(_ models: [NSManagedObjectModel]?) -> NSManagedObjectModel? {
        guard let models else { return nil }
        let model = NSManagedObjectModel()
        model.entities = described(models.reduce(ManagedModel()) { $0.merged(with: $1.engineModel) }).entities
        return model
    }

    /// The merge of the models, if a store with the metadata can use it.
    @objc(modelByMergingModels:forStoreMetadata:)
    class func merging(_ models: [NSManagedObjectModel], forStoreMetadata metadata: [String: Any]) -> NSManagedObjectModel? {
        guard let model = merging(models), model.isConfiguration(withName: nil, compatibleWithStoreMetadata: metadata) else { return nil }
        return model
    }
}
