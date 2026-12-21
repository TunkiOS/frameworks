import Foundation

@objc @implementation
extension NSEntityMigrationPolicy {
    @objc(beginEntityMapping:manager:error:)
    func begin(_ mapping: NSEntityMapping, with manager: NSMigrationManager) throws {
        fatalError("not implemented")
    }

    @objc(createDestinationInstancesForSourceInstance:entityMapping:manager:error:)
    func createDestinationInstances(forSource sInstance: NSManagedObject, in mapping: NSEntityMapping, manager: NSMigrationManager) throws {
        fatalError("not implemented")
    }

    @objc(endInstanceCreationForEntityMapping:manager:error:)
    func endInstanceCreation(forMapping mapping: NSEntityMapping, manager: NSMigrationManager) throws {
        fatalError("not implemented")
    }

    @objc(createRelationshipsForDestinationInstance:entityMapping:manager:error:)
    func createRelationships(forDestination dInstance: NSManagedObject, in mapping: NSEntityMapping, manager: NSMigrationManager) throws {
        fatalError("not implemented")
    }

    @objc(endRelationshipCreationForEntityMapping:manager:error:)
    func endRelationshipCreation(forMapping mapping: NSEntityMapping, manager: NSMigrationManager) throws {
        fatalError("not implemented")
    }

    @objc(performCustomValidationForEntityMapping:manager:error:)
    func performCustomValidation(forMapping mapping: NSEntityMapping, manager: NSMigrationManager) throws {
        fatalError("not implemented")
    }

    @objc(endEntityMapping:manager:error:)
    func end(_ mapping: NSEntityMapping, manager: NSMigrationManager) throws {
        fatalError("not implemented")
    }
}
