import Foundation

@objc @implementation
extension NSPersistentCloudKitContainer.Event {
    @objc(identifier)
    var identifier: UUID { fatalError("not implemented") }

    @objc(storeIdentifier)
    var storeIdentifier: String { fatalError("not implemented") }

    @objc(type)
    var type: NSPersistentCloudKitContainer.EventType { fatalError("not implemented") }

    @objc(startDate)
    var startDate: Date { fatalError("not implemented") }

    @objc(endDate)
    var endDate: Date? { fatalError("not implemented") }

    @objc(succeeded)
    var succeeded: Bool { fatalError("not implemented") }

    @objc(error)
    var error: (any Error)? { fatalError("not implemented") }

    @objc(copyWithZone:)
    func copy(with zone: NSZone? = nil) -> Any {
        fatalError("not implemented")
    }
}
