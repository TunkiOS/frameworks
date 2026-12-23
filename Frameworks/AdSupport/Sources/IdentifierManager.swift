import Foundation

@objc @implementation
extension ASIdentifierManager {
    @nonobjc private static let theManager = ASIdentifierManager()

    @objc(sharedManager)
    class func shared() -> ASIdentifierManager { theManager }

    var advertisingIdentifier: UUID { UUID(uuid: (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0)) }

    @objc(advertisingTrackingEnabled)
    var isAdvertisingTrackingEnabled: Bool { @objc(isAdvertisingTrackingEnabled) get { false } }
}
