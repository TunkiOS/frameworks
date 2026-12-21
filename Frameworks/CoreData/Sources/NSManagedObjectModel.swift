import Foundation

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

    @objc(mergedModelFromBundles:)
    class func mergedModel(from bundles: [Bundle]?) -> NSManagedObjectModel? {
        fatalError("not implemented")
    }

    @objc(modelByMergingModels:)
    /*not inherited*/ init?(byMerging models: [NSManagedObjectModel]?) {
        fatalError("not implemented")
    }

    /// Creates an empty model.
    // Required so that copies can be made with `type(of: self).init()`; kept out of the public
    // Swift API by the SPI group, where NSObject's initializer already serves.
    @_spi(CoreDataCopying) @objc(init) public required override init() {
        super.init()
    }

    @objc(initWithContentsOfURL:)
    convenience init?(contentsOf url: URL) {
        fatalError("not implemented")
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

    @objc(fetchRequestFromTemplateWithName:substitutionVariables:)
    func fetchRequestFromTemplate(withName name: String, substitutionVariables variables: [String : Any]) -> NSFetchRequest<any NSFetchRequestResult>? {
        fatalError("not implemented")
    }

    /// Translations of entity and property names, for error messages.
    @objc(localizationDictionary)
    var localizationDictionary: [String : String]? {
        get { storedLocalization }
        set { storedLocalization = newValue }
    }

    @objc(mergedModelFromBundles:forStoreMetadata:)
    class func mergedModel(from bundles: [Bundle]?, forStoreMetadata metadata: [String : Any]) -> NSManagedObjectModel? {
        fatalError("not implemented")
    }

    @objc(modelByMergingModels:forStoreMetadata:)
    /*not inherited*/ init?(byMerging models: [NSManagedObjectModel], forStoreMetadata metadata: [String : Any]) {
        fatalError("not implemented")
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

    @objc(isConfiguration:compatibleWithStoreMetadata:)
    func isConfiguration(withName configuration: String?, compatibleWithStoreMetadata metadata: [String : Any]) -> Bool {
        fatalError("not implemented")
    }

    @objc(entityVersionHashesByName)
    var entityVersionHashesByName: [String : Data] { fatalError("not implemented") }

    @objc(versionChecksum)
    var versionChecksum: String { fatalError("not implemented") }

    @objc(checksumsForVersionedModelAtURL:error:)
    class func __checksumsForVersionedModel(at modelURL: URL) throws -> [String : String] {
        fatalError("not implemented")
    }

    @objc(encodeWithCoder:)
    func encode(with coder: NSCoder) {
        fatalError("not implemented")
    }

    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        fatalError("not implemented")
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
