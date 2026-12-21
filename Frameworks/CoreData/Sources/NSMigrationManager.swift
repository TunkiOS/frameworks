import Foundation

/// The made-up selectors mapping expressions call on a migration manager.
enum MigrationSelectors {
    /// Gives the fetch request for a source entity's own instances.
    static let sourceFetchRequest = "fetchRequestForSourceEntityNamed:predicateString:"
    /// Gives the destination instances of source objects, taking one object or a collection.
    static let destinationObjects = "destinationInstancesForEntityMappingNamed:sourceObjects:"
}

/// The pairs of instances a migration has associated, by mapping name, and what it is doing.
private final class MigrationState {
    var pairs: [String: [(source: NSManagedObject, destination: NSManagedObject)]] = [:]
    var mappingModel = NSMappingModel()
    var currentMapping: NSEntityMapping?
    var progress: Float = 0
    var cancellation: (any Error)?
}

@objc @implementation
extension NSMigrationManager {
    @nonobjc final private var storedSource = NSManagedObjectModel()
    @nonobjc final private var storedDestination = NSManagedObjectModel()
    @nonobjc final private var storedSourceContext = NSManagedObjectContext(concurrencyType: NSManagedObjectContextConcurrencyType(rawValue: 0)!)
    @nonobjc final private var storedDestinationContext = NSManagedObjectContext(concurrencyType: NSManagedObjectContextConcurrencyType(rawValue: 0)!)
    @nonobjc final private var state = MigrationState()
    @nonobjc final private var storedUserInfo: [AnyHashable: Any]?
    @nonobjc final private var storeSpecific = true

    /// Makes a manager that migrates stores of the source model to the destination model.
    @objc(initWithSourceModel:destinationModel:)
    init(sourceModel: NSManagedObjectModel, destinationModel: NSManagedObjectModel) {
        storedSource = sourceModel
        storedDestination = destinationModel
        super.init()
    }

    /// Migrates the store at the source URL into a new store at the destination URL: each entity
    /// mapping's policy makes the destination instances, then their relationships, then checks
    /// them, and the destination is saved. With no mapping model, one is inferred.
    @objc(migrateStoreFromURL:type:options:withMappingModel:toDestinationURL:destinationType:destinationOptions:error:)
    func migrateStore(from sourceURL: URL, sourceType sStoreType: String, options sOptions: [AnyHashable : Any]? = nil, with mappings: NSMappingModel?, toDestinationURL dURL: URL, destinationType dStoreType: String, destinationOptions dOptions: [AnyHashable : Any]? = nil) throws {
        reset()
        state.mappingModel = try mappings ?? NSMappingModel.inferredMappingModel(forSourceModel: storedSource, destinationModel: storedDestination)
        let sourceCoordinator = NSPersistentStoreCoordinator(managedObjectModel: storedSource)
        let destinationCoordinator = NSPersistentStoreCoordinator(managedObjectModel: storedDestination)
        var sourceOptions = sOptions ?? [:]
        sourceOptions[NSReadOnlyPersistentStoreOption] = NSNumber(value: true)
        let sourceStore = try sourceCoordinator.addPersistentStore(ofType: sStoreType, configurationName: nil, at: sourceURL, options: sourceOptions)
        let destinationStore = try destinationCoordinator.addPersistentStore(ofType: dStoreType, configurationName: nil, at: dURL, options: dOptions)
        storedSourceContext.persistentStoreCoordinator = sourceCoordinator
        storedDestinationContext.persistentStoreCoordinator = destinationCoordinator
        defer {
            try? sourceCoordinator.remove(sourceStore)
            try? destinationCoordinator.remove(destinationStore)
            state.currentMapping = nil
        }
        try runMappings()
    }

    /// Whether a store type may migrate in its own way; kept for programs that set it.
    @objc(usesStoreSpecificMigrationManager)
    var usesStoreSpecificMigrationManager: Bool {
        get { storeSpecific }
        set { storeSpecific = newValue }
    }

    /// Forgets the associations and contexts of an earlier migration.
    @objc(reset)
    func reset() {
        state = MigrationState()
        storedSourceContext = NSManagedObjectContext(concurrencyType: NSManagedObjectContextConcurrencyType(rawValue: 0)!)
        storedDestinationContext = NSManagedObjectContext(concurrencyType: NSManagedObjectContextConcurrencyType(rawValue: 0)!)
    }

    /// The mapping model of the migration that is running or last ran.
    @objc(mappingModel)
    var mappingModel: NSMappingModel { state.mappingModel }

    /// The model instances are migrated from.
    @objc(sourceModel)
    var sourceModel: NSManagedObjectModel { storedSource }

    /// The model instances are migrated to.
    @objc(destinationModel)
    var destinationModel: NSManagedObjectModel { storedDestination }

    /// The context source instances are read in.
    @objc(sourceContext)
    var sourceContext: NSManagedObjectContext { storedSourceContext }

    /// The context destination instances are made in.
    @objc(destinationContext)
    var destinationContext: NSManagedObjectContext { storedDestinationContext }

    /// The source model's entity a mapping migrates from.
    @objc(sourceEntityForEntityMapping:)
    func sourceEntity(for mEntity: NSEntityMapping) -> NSEntityDescription? {
        mEntity.sourceEntityName.flatMap { storedSource.entitiesByName[$0] }
    }

    /// The destination model's entity a mapping migrates to.
    @objc(destinationEntityForEntityMapping:)
    func destinationEntity(for mEntity: NSEntityMapping) -> NSEntityDescription? {
        mEntity.destinationEntityName.flatMap { storedDestination.entitiesByName[$0] }
    }

    /// Records that a destination instance was made from a source instance by a mapping.
    @objc(associateSourceInstance:withDestinationInstance:forEntityMapping:)
    func associate(sourceInstance: NSManagedObject, withDestinationInstance destinationInstance: NSManagedObject, for entityMapping: NSEntityMapping) {
        state.pairs[entityMapping.name, default: []].append((sourceInstance, destinationInstance))
    }

    /// The destination instances a mapping made from the source instances, in their order; every
    /// one it made when the sources are nil.
    @objc(destinationInstancesForEntityMappingNamed:sourceInstances:)
    func destinationInstances(forEntityMappingName mappingName: String, sourceInstances: [NSManagedObject]?) -> [NSManagedObject] {
        let pairs = state.pairs[mappingName] ?? []
        guard let sourceInstances else { return pairs.map(\.destination) }
        return sourceInstances.flatMap { source in pairs.filter { $0.source === source }.map(\.destination) }
    }

    /// The source instances a mapping made the destination instances from, in their order; every
    /// one it read when the destinations are nil.
    @objc(sourceInstancesForEntityMappingNamed:destinationInstances:)
    func sourceInstances(forEntityMappingName mappingName: String, destinationInstances: [NSManagedObject]?) -> [NSManagedObject] {
        let pairs = state.pairs[mappingName] ?? []
        guard let destinationInstances else { return pairs.map(\.source) }
        return destinationInstances.flatMap { destination in pairs.filter { $0.destination === destination }.map(\.source) }
    }

    /// The entity mapping being run.
    @objc(currentEntityMapping)
    var currentEntityMapping: NSEntityMapping { unsafeBitCast(state.currentMapping, to: NSEntityMapping.self) }

    /// How far the migration has come, from 0 to 1; observable with key-value observing.
    @objc(migrationProgress)
    var migrationProgress: Float { state.progress }

    /// Information a program keeps with the manager.
    @objc(userInfo)
    var userInfo: [AnyHashable : Any]? {
        get { storedUserInfo }
        set { storedUserInfo = newValue }
    }

    /// Stops the running migration, which then fails with the error.
    @objc(cancelMigrationWithError:)
    func cancelMigrationWithError(_ error: any Error) {
        state.cancellation = error
    }
}

extension NSMigrationManager {
    /// The fetch request for a source entity's own instances (not its subentities') matching a
    /// predicate; raises when the source model has no such entity.
    @objc(fetchRequestForSourceEntityNamed:predicateString:)
    func fetchRequest(forSourceEntityNamed name: String, predicateString: String) -> NSFetchRequest<any NSFetchRequestResult> {
        guard storedSource.entitiesByName[name] != nil else {
            raiseException(.invalidArgumentException, "Can't find entity named \(name) in source model")
        }
        let request = makeFetchRequest(name as NSString)
        request.predicate = NSPredicate(format: predicateString)
        request.includesSubentities = false
        return request
    }

    /// The destination instances a mapping made from one source object or a collection of them.
    @objc(destinationInstancesForEntityMappingNamed:sourceObjects:)
    func destinationInstances(forEntityMappingName mappingName: String, sourceObjects: Any?) -> [NSManagedObject] {
        let sources = MigrationValues.objects(sourceObjects).compactMap { $0 as? NSManagedObject }
        return destinationInstances(forEntityMappingName: mappingName, sourceInstances: sources)
    }

    /// Runs every mapping's phases in turn, then saves the destination.
    @nonobjc final private func runMappings() throws {
        let mappings = state.mappingModel.entityMappings ?? []
        let policies = mappings.map(NSMigrationManager.policy(for:))
        let steps = Float(max(1, mappings.count * 3))
        var done: Float = 0
        func advance() throws {
            if let cancellation = state.cancellation { throw cancellation }
            done += 1
            willChangeValue(forKey: "migrationProgress")
            state.progress = min(1, done / steps)
            didChangeValue(forKey: "migrationProgress")
        }
        for (mapping, policy) in zip(mappings, policies) {
            state.currentMapping = mapping
            try policy.begin(mapping, with: self)
            for source in try sourceInstances(of: mapping) {
                try policy.createDestinationInstances(forSource: source, in: mapping, manager: self)
            }
            try policy.endInstanceCreation(forMapping: mapping, manager: self)
            try advance()
        }
        for (mapping, policy) in zip(mappings, policies) {
            state.currentMapping = mapping
            for destination in destinationInstances(forEntityMappingName: mapping.name, sourceInstances: nil) {
                try policy.createRelationships(forDestination: destination, in: mapping, manager: self)
            }
            try policy.endRelationshipCreation(forMapping: mapping, manager: self)
            try advance()
        }
        for (mapping, policy) in zip(mappings, policies) {
            state.currentMapping = mapping
            try policy.performCustomValidation(forMapping: mapping, manager: self)
            try advance()
        }
        try storedDestinationContext.save()
        for (mapping, policy) in zip(mappings, policies) {
            state.currentMapping = mapping
            try policy.end(mapping, manager: self)
        }
    }

    /// The instances a mapping migrates: what its source expression gives, or every instance of
    /// its source entity.
    @nonobjc final private func sourceInstances(of mapping: NSEntityMapping) throws -> [NSManagedObject] {
        guard mapping.mappingType != .addEntityMappingType, mapping.mappingType != .removeEntityMappingType else { return [] }
        if let expression = mapping.sourceExpression {
            let variables = NSMutableDictionary()
            variables[NSMigrationManagerKey] = self
            variables[NSMigrationEntityMappingKey] = mapping
            return MigrationValues.objects(expression.expressionValue(with: nil, context: variables)).compactMap { $0 as? NSManagedObject }
        }
        guard let name = mapping.sourceEntityName else { return [] }
        return try storedSourceContext.fetch(fetchRequest(forSourceEntityNamed: name, predicateString: "TRUEPREDICATE"))
            .compactMap { $0 as? NSManagedObject }
    }

    /// The policy object of a mapping's class, the base class when it names none (or no class).
    @nonobjc static func policy(for mapping: NSEntityMapping) -> NSEntityMigrationPolicy {
        if let name = mapping.entityMigrationPolicyClassName, let cls = NSClassFromString(name),
           cls.isSubclass(of: NSEntityMigrationPolicy.self),
           let made = (cls as AnyObject).perform(NSSelectorFromString("new"))?.takeRetainedValue() as? NSEntityMigrationPolicy {
            return made
        }
        return NSEntityMigrationPolicy()
    }
}

@_silgen_name("CDMakeFetchRequest")
func makeFetchRequest(_ entityName: NSString) -> NSFetchRequest<any NSFetchRequestResult>
