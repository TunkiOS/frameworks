import Foundation

// Events describe the work of syncing a store with CloudKit. Stores here do not sync, so no event
// is ever made; the class still answers for what an event holds.

@objc @implementation
extension NSPersistentCloudKitContainer.Event {
    @nonobjc final var storedIdentifier = NSUUID()
    @nonobjc final var storedStoreIdentifier = ""
    @nonobjc final var storedType: NSPersistentCloudKitContainer.EventType = .setup
    @nonobjc final var storedStartDate = NSDate()
    @nonobjc final var storedEndDate: NSDate?
    @nonobjc final var storedSucceeded = false
    @nonobjc final var storedError: (any Error)?

    /// The event's unique identifier.
    @objc(identifier)
    var identifier: UUID { storedIdentifier as UUID }

    /// The identifier of the store the event is about.
    @objc(storeIdentifier)
    var storeIdentifier: String { storedStoreIdentifier }

    /// Whether the event set the store up, imported changes or exported them.
    @objc(type)
    var type: NSPersistentCloudKitContainer.EventType { storedType }

    /// When the work started.
    @objc(startDate)
    var startDate: Date { storedStartDate as Date }

    /// When the work finished; nil while it runs.
    @objc(endDate)
    var endDate: Date? { storedEndDate as Date? }

    /// Whether the work finished without an error.
    @objc(succeeded)
    var succeeded: Bool { storedSucceeded }

    /// Why the work failed, if it did.
    @objc(error)
    var error: (any Error)? { storedError }

    /// Events do not change, so a copy is the event itself.
    @objc(copyWithZone:)
    func copy(with zone: NSZone? = nil) -> Any {
        self
    }
}
