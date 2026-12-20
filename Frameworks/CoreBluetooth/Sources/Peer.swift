import CoreBluetoothPrivate
import Foundation

@objc @implementation
extension CBPeer {
    fileprivate var peerIdentifier: NSUUID = NSUUID()

    var identifier: UUID { peerIdentifier as UUID }

    @objc(copyWithZone:)
    func copy(with zone: NSZone?) -> Any { self }

    public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? CBPeer else { return false }
        return other === self || other.peerIdentifier.isEqual(peerIdentifier)
    }

    public override var hash: Int { peerIdentifier.hash }
}

extension CBPeer {
    /// Sets the identifier a peer made by the framework carries.
    @nonobjc func assignIdentifier(_ uuid: UUID) { peerIdentifier = uuid as NSUUID }
}

@objc @implementation
extension CBCentral {
    public override init() { super.init() }

    fileprivate var updateLength: UInt = 20

    var maximumUpdateValueLength: UInt { CBPlatform.shared.locked { updateLength } }
}

extension CBCentral {
    @nonobjc func setMaximumUpdateValueLength(_ length: Int) { updateLength = UInt(max(20, length)) }

    /// Makes a central for a device name the platform gave.
    @nonobjc convenience init(deviceName: String, maximumUpdateValueLength: Int = 20) {
        self.init()
        assignIdentifier(DeviceIdentity.uuid(for: deviceName))
        updateLength = UInt(maximumUpdateValueLength)
    }
}
