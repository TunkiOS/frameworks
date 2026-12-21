import Foundation

@objc @implementation
extension NSMigrationManager {
    @objc(initWithSourceModel:destinationModel:)
    init(sourceModel: NSManagedObjectModel, destinationModel: NSManagedObjectModel) {
        fatalError("not implemented")
    }

    @objc(migrateStoreFromURL:type:options:withMappingModel:toDestinationURL:destinationType:destinationOptions:error:)
    func migrateStore(from sourceURL: URL, sourceType sStoreType: String, options sOptions: [AnyHashable : Any]? = nil, with mappings: NSMappingModel?, toDestinationURL dURL: URL, destinationType dStoreType: String, destinationOptions dOptions: [AnyHashable : Any]? = nil) throws {
        fatalError("not implemented")
    }

    @objc(usesStoreSpecificMigrationManager)
    var usesStoreSpecificMigrationManager: Bool {
        get { fatalError("not implemented") }
        set { fatalError("not implemented") }
    }

    @objc(reset)
    func reset() {
        fatalError("not implemented")
    }

    @objc(mappingModel)
    var mappingModel: NSMappingModel { fatalError("not implemented") }

    @objc(sourceModel)
    var sourceModel: NSManagedObjectModel { fatalError("not implemented") }

    @objc(destinationModel)
    var destinationModel: NSManagedObjectModel { fatalError("not implemented") }

    @objc(sourceContext)
    var sourceContext: NSManagedObjectContext { fatalError("not implemented") }

    @objc(destinationContext)
    var destinationContext: NSManagedObjectContext { fatalError("not implemented") }

    @objc(sourceEntityForEntityMapping:)
    func sourceEntity(for mEntity: NSEntityMapping) -> NSEntityDescription? {
        fatalError("not implemented")
    }

    @objc(destinationEntityForEntityMapping:)
    func destinationEntity(for mEntity: NSEntityMapping) -> NSEntityDescription? {
        fatalError("not implemented")
    }

    @objc(associateSourceInstance:withDestinationInstance:forEntityMapping:)
    func associate(sourceInstance: NSManagedObject, withDestinationInstance destinationInstance: NSManagedObject, for entityMapping: NSEntityMapping) {
        fatalError("not implemented")
    }

    @objc(destinationInstancesForEntityMappingNamed:sourceInstances:)
    func destinationInstances(forEntityMappingName mappingName: String, sourceInstances: [NSManagedObject]?) -> [NSManagedObject] {
        fatalError("not implemented")
    }

    @objc(sourceInstancesForEntityMappingNamed:destinationInstances:)
    func sourceInstances(forEntityMappingName mappingName: String, destinationInstances: [NSManagedObject]?) -> [NSManagedObject] {
        fatalError("not implemented")
    }

    @objc(currentEntityMapping)
    var currentEntityMapping: NSEntityMapping { fatalError("not implemented") }

    @objc(migrationProgress)
    var migrationProgress: Float { fatalError("not implemented") }

    @objc(userInfo)
    var userInfo: [AnyHashable : Any]? {
        get { fatalError("not implemented") }
        set { fatalError("not implemented") }
    }

    @objc(cancelMigrationWithError:)
    func cancelMigrationWithError(_ error: any Error) {
        fatalError("not implemented")
    }
}
