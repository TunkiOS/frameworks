import Foundation

@objc @implementation
extension CLLocationSourceInformation {
    let isSimulatedBySoftware: Bool
    let isProducedByAccessory: Bool

    @objc(initWithSoftwareSimulationState:andExternalAccessoryState:)
    public init(softwareSimulationState isSoftware: Bool, andExternalAccessoryState isAccessory: Bool) {
        isSimulatedBySoftware = isSoftware
        isProducedByAccessory = isAccessory
        super.init()
    }

    public override convenience init() { self.init(softwareSimulationState: false, andExternalAccessoryState: false) }

    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        isSimulatedBySoftware = coder.decodeBool(forKey: Key.software)
        isProducedByAccessory = coder.decodeBool(forKey: Key.accessory)
        super.init()
    }

    @objc(encodeWithCoder:) public func encode(with coder: NSCoder) {
        coder.encode(isSimulatedBySoftware, forKey: Key.software)
        coder.encode(isProducedByAccessory, forKey: Key.accessory)
    }

    @objc(copyWithZone:) public func copy(with zone: NSZone? = nil) -> Any {
        CLLocationSourceInformation(softwareSimulationState: isSimulatedBySoftware, andExternalAccessoryState: isProducedByAccessory)
    }

    public class var supportsSecureCoding: Bool { true }
}

private enum Key {
    static let software = "kCLLocationCodingKeyFromSoftwareSimulator"
    static let accessory = "kCLLocationCodingKeyFromExternalAccessory"
}
