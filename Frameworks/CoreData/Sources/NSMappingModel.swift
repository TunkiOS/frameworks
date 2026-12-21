import Foundation

@objc @implementation
extension NSMappingModel {
    @objc(mappingModelFromBundles:forSourceModel:destinationModel:)
    /*not inherited*/ init?(from bundles: [Bundle]?, forSourceModel sourceModel: NSManagedObjectModel?, destinationModel: NSManagedObjectModel?) {
        fatalError("not implemented")
    }

    @objc(inferredMappingModelForSourceModel:destinationModel:error:)
    class func inferredMappingModel(forSourceModel sourceModel: NSManagedObjectModel, destinationModel: NSManagedObjectModel) throws -> NSMappingModel {
        fatalError("not implemented")
    }

    @objc(initWithContentsOfURL:)
    init?(contentsOf url: URL?) {
        fatalError("not implemented")
    }

    @objc(entityMappings)
    var entityMappings: [NSEntityMapping]! {
        get { fatalError("not implemented") }
        set { fatalError("not implemented") }
    }

    @objc(entityMappingsByName)
    var entityMappingsByName: [String : NSEntityMapping] { fatalError("not implemented") }
}
