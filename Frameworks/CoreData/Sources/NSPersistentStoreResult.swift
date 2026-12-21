import Foundation

@objc @implementation
extension NSPersistentStoreResult {

}

@objc @implementation
extension NSPersistentStoreAsynchronousResult {
    @nonobjc final var storedContext: NSManagedObjectContext?
    @nonobjc final var storedError: (any Error)?
    @nonobjc final var storedProgress: Progress?

    /// The context the request ran in.
    @objc(managedObjectContext)
    var managedObjectContext: NSManagedObjectContext {
        guard let storedContext else { raiseException(.internalInconsistencyException, "The result has no context.") }
        return storedContext
    }

    /// Why the request failed, if it did.
    @objc(operationError)
    var operationError: (any Error)? { storedError }

    /// The request's progress, when it reports one.
    @objc(progress)
    var progress: Progress? { storedProgress }

    /// Asks the request to stop; requests here finish before their result is given, so there is
    /// nothing left to stop.
    @objc(cancel)
    func cancel() {
        storedProgress?.cancel()
    }
}

@objc @implementation
extension NSBatchInsertResult {
    @nonobjc final var storedResult: Any?
    @nonobjc final var storedResultType: NSBatchInsertRequestResultType = NSBatchInsertRequestResultType(rawValue: 0)!

    /// What the insert reports: a status, the new objects' IDs, or their number.
    @objc(result)
    var result: Any? { storedResult }

    /// Which of those the result holds.
    @objc(resultType)
    var resultType: NSBatchInsertRequestResultType { storedResultType }
}

@objc @implementation
extension NSBatchUpdateResult {
    @nonobjc final var storedResult: Any?
    @nonobjc final var storedResultType: NSBatchUpdateRequestResultType = NSBatchUpdateRequestResultType(rawValue: 0)!

    /// What the update reports: a status, the changed objects' IDs, or their number.
    @objc(result)
    var result: Any? { storedResult }

    /// Which of those the result holds.
    @objc(resultType)
    var resultType: NSBatchUpdateRequestResultType { storedResultType }
}

@objc @implementation
extension NSBatchDeleteResult {
    @nonobjc final var storedResult: Any?
    @nonobjc final var storedResultType: NSBatchDeleteRequestResultType = NSBatchDeleteRequestResultType(rawValue: 0)!

    /// What the delete reports: a status, the deleted objects' IDs, or their number.
    @objc(result)
    var result: Any? { storedResult }

    /// Which of those the result holds.
    @objc(resultType)
    var resultType: NSBatchDeleteRequestResultType { storedResultType }
}

@objc @implementation
extension NSPersistentHistoryResult {
    @nonobjc final var storedResult: Any?
    @nonobjc final var storedResultType: NSPersistentHistoryResultType = .statusOnly

    /// What the history request returned: a status, a count, object IDs, transactions or changes.
    @objc(result)
    var result: Any? { storedResult }

    /// Which of those the result holds.
    @objc(resultType)
    var resultType: NSPersistentHistoryResultType { storedResultType }
}

@objc @implementation
extension NSPersistentCloudKitContainerEventResult {
    @nonobjc final var storedResult: Any?
    @nonobjc final var storedResultType: ResultType = ResultType(rawValue: 0)!

    /// What the event request returned.
    @objc(result)
    var result: Any? { storedResult }

    /// Which kind of value the result holds.
    @objc(resultType)
    var resultType: ResultType { storedResultType }
}
