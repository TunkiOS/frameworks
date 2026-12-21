import Foundation

@objc @implementation
extension NSPersistentCloudKitContainerOptions {
    @nonobjc final private var storedIdentifier: String = ""
    @nonobjc final private var storedScope: Int = 2

    /// The identifier of the CloudKit container to mirror to.
    @objc(containerIdentifier)
    var containerIdentifier: String { storedIdentifier }

    /// The CloudKit database the store mirrors to; the private database by default.
    @objc(databaseScope)
    var __databaseScope: Int {
        get { storedScope }
        set { storedScope = newValue }
    }

    @objc(initWithContainerIdentifier:)
    /// Makes options for the CloudKit container with the identifier.
    init(containerIdentifier: String) {
        storedIdentifier = containerIdentifier
        super.init()
    }
}
