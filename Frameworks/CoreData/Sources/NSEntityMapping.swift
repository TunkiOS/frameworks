import Foundation

@objc @implementation
extension NSEntityMapping {
    @objc(name)
    var name: String! {
        get { fatalError("not implemented") }
        set { fatalError("not implemented") }
    }

    @objc(mappingType)
    var mappingType: NSEntityMappingType {
        get { fatalError("not implemented") }
        set { fatalError("not implemented") }
    }

    @objc(sourceEntityName)
    var sourceEntityName: String? {
        get { fatalError("not implemented") }
        set { fatalError("not implemented") }
    }

    @objc(sourceEntityVersionHash)
    var sourceEntityVersionHash: Data? {
        get { fatalError("not implemented") }
        set { fatalError("not implemented") }
    }

    @objc(destinationEntityName)
    var destinationEntityName: String? {
        get { fatalError("not implemented") }
        set { fatalError("not implemented") }
    }

    @objc(destinationEntityVersionHash)
    var destinationEntityVersionHash: Data? {
        get { fatalError("not implemented") }
        set { fatalError("not implemented") }
    }

    @objc(attributeMappings)
    var attributeMappings: [NSPropertyMapping]? {
        get { fatalError("not implemented") }
        set { fatalError("not implemented") }
    }

    @objc(relationshipMappings)
    var relationshipMappings: [NSPropertyMapping]? {
        get { fatalError("not implemented") }
        set { fatalError("not implemented") }
    }

    @objc(sourceExpression)
    var sourceExpression: NSExpression? {
        get { fatalError("not implemented") }
        set { fatalError("not implemented") }
    }

    @objc(userInfo)
    var userInfo: [AnyHashable : Any]? {
        get { fatalError("not implemented") }
        set { fatalError("not implemented") }
    }

    @objc(entityMigrationPolicyClassName)
    var entityMigrationPolicyClassName: String? {
        get { fatalError("not implemented") }
        set { fatalError("not implemented") }
    }
}
