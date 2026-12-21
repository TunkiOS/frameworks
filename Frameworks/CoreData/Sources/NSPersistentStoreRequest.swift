import Foundation

@objc @implementation
extension NSPersistentStoreRequest {
    @nonobjc final private var storedAffectedStores: [NSPersistentStore]?

    /// The stores the request is limited to; nil means every store of the coordinator.
    @objc(affectedStores)
    var affectedStores: [NSPersistentStore]? {
        get { storedAffectedStores }
        set { storedAffectedStores = newValue }
    }

    /// The kind of request; the base class is abstract and has none.
    // QUIRK: asking a plain NSPersistentStoreRequest for its type raises NSInvalidArgumentException
    // naming the class as abstract. Observed on macOS 27 by reading requestType of
    // `NSPersistentStoreRequest()`; pinned by the "requests" block of Tests/main.swift.
    @objc(requestType)
    var requestType: NSPersistentStoreRequestType {
        NSException(name: .invalidArgumentException,
                     reason: "*** -requestType cannot be sent to an abstract object of class NSPersistentStoreRequest: Create a concrete instance!",
                     userInfo: nil).raise()
        fatalError("unreachable")
    }

    @objc(copyWithZone:)
    func copy(with zone: NSZone? = nil) -> Any {
        fatalError("not implemented")
    }
}
