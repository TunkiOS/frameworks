import Foundation

@objc @implementation
extension NSPersistentStoreResult {

}

@objc @implementation
extension NSPersistentStoreAsynchronousResult {
    @objc(managedObjectContext)
    var managedObjectContext: NSManagedObjectContext { fatalError("not implemented") }

    @objc(operationError)
    var operationError: (any Error)? { fatalError("not implemented") }

    @objc(progress)
    var progress: Progress? { fatalError("not implemented") }

    @objc(cancel)
    func cancel() {
        fatalError("not implemented")
    }
}

@objc @implementation
extension NSBatchInsertResult {
    @objc(result)
    var result: Any? { fatalError("not implemented") }

    @objc(resultType)
    var resultType: NSBatchInsertRequestResultType { fatalError("not implemented") }
}

@objc @implementation
extension NSBatchUpdateResult {
    @objc(result)
    var result: Any? { fatalError("not implemented") }

    @objc(resultType)
    var resultType: NSBatchUpdateRequestResultType { fatalError("not implemented") }
}

@objc @implementation
extension NSBatchDeleteResult {
    @objc(result)
    var result: Any? { fatalError("not implemented") }

    @objc(resultType)
    var resultType: NSBatchDeleteRequestResultType { fatalError("not implemented") }
}

@objc @implementation
extension NSPersistentHistoryResult {
    @objc(result)
    var result: Any? { fatalError("not implemented") }

    @objc(resultType)
    var resultType: NSPersistentHistoryResultType { fatalError("not implemented") }
}

@objc @implementation
extension NSPersistentCloudKitContainerEventResult {
    @objc(result)
    var result: Any? { fatalError("not implemented") }

    @objc(resultType)
    var resultType: ResultType { fatalError("not implemented") }
}
