import Foundation

// Services, characteristics and descriptors, remote and published. The
// mutable classes of a family override the readonly properties of the
// remote one, and share its storage, so the pair is kept in one file.

@objc @implementation
extension CBAttribute {
    fileprivate var attributeUUID: CBUUID = CBUUID(bytes: [0, 0])
    @nonobjc var platformInstance: UInt64 = 0

    @objc(UUID)
    var uuid: CBUUID { attributeUUID }
}

extension CBAttribute {
    @nonobjc func assignUUID(_ uuid: CBUUID) { attributeUUID = uuid }
}

// MARK: Service

@objc @implementation
extension CBService {
    public override init() { super.init() }

    fileprivate weak var owner: CBPeripheral?
    fileprivate var primary = true
    fileprivate var included: [CBService]?
    fileprivate var found: [CBCharacteristic]?

    var peripheral: CBPeripheral? { owner }
    var isPrimary: Bool { primary }
    var includedServices: [CBService]? { included }
    var characteristics: [CBCharacteristic]? { found }
}

extension CBService {
    /// Makes a service a peripheral found.
    @nonobjc convenience init(uuid: CBUUID, primary: Bool, peripheral: CBPeripheral?) {
        self.init()
        assignUUID(uuid)
        self.primary = primary
        owner = peripheral
    }

    @nonobjc func setCharacteristics(_ list: [CBCharacteristic]?) { found = list }
    @nonobjc func setIncludedServices(_ list: [CBService]?) { included = list }
    @nonobjc var hasPeripheral: Bool { owner != nil }
}

@objc @implementation
extension CBMutableService {
    @objc(initWithType:primary:)
    init(type UUID: CBUUID, primary isPrimary: Bool) {
        super.init()
        assignUUID(UUID)
        setPrimary(isPrimary)
    }

    public override var includedServices: [CBService]? {
        get { super.includedServices }
        set { setIncludedServices(newValue) }
    }

    public override var characteristics: [CBCharacteristic]? {
        get { super.characteristics }
        set {
            setCharacteristics(newValue)
            for case let characteristic as CBMutableCharacteristic in newValue ?? [] { characteristic.setOwner(self) }
        }
    }
}

extension CBService {
    @nonobjc fileprivate func setPrimary(_ value: Bool) { primary = value }
}

// MARK: Characteristic

@objc @implementation
extension CBCharacteristic {
    public override init() { super.init() }

    fileprivate weak var parent: CBService?
    fileprivate var propertyBits: UInt = 0
    fileprivate var current: NSData?
    fileprivate var found: [CBDescriptor]?
    fileprivate var broadcast = false
    fileprivate var notifying = false

    var service: CBService? { parent }
    var properties: CBCharacteristicProperties { CBCharacteristicProperties(rawValue: propertyBits) }
    var value: Data? { current as Data? }
    var descriptors: [CBDescriptor]? { found }
    var isBroadcasted: Bool { broadcast }
    var isNotifying: Bool { notifying }
}

extension CBCharacteristic {
    /// Makes a characteristic a peripheral found.
    @nonobjc convenience init(uuid: CBUUID, properties: UInt, service: CBService) {
        self.init()
        assignUUID(uuid)
        propertyBits = properties
        parent = service
        broadcast = properties & 0x01 != 0
    }

    @nonobjc func setValue(_ data: Data?) { current = data as NSData? }
    @nonobjc func setNotifying(_ flag: Bool) { notifying = flag }
    @nonobjc func setDescriptors(_ list: [CBDescriptor]?) { found = list }
    @nonobjc fileprivate func setParent(_ service: CBService?) { parent = service }
}

@objc @implementation
extension CBMutableCharacteristic {
    fileprivate var permissionBits: UInt = 0
    fileprivate var subscribers: [CBCentral] = []

    @objc(initWithType:properties:value:permissions:)
    init(type UUID: CBUUID, properties: CBCharacteristicProperties, value: Data?, permissions: CBAttributePermissions) {
        super.init()
        assignUUID(UUID)
        setProperties(properties.rawValue)
        setValue(value)
        permissionBits = permissions.rawValue
    }

    public override var service: CBService? {
        get { super.service }
        set { setParent(newValue) }
    }

    public override var properties: CBCharacteristicProperties {
        get { super.properties }
        set { setProperties(newValue.rawValue) }
    }

    public override var value: Data? {
        get { super.value }
        set { setValue(newValue) }
    }

    public override var descriptors: [CBDescriptor]? {
        get { super.descriptors }
        set {
            setDescriptors(newValue)
            for case let descriptor as CBMutableDescriptor in newValue ?? [] { descriptor.setOwner(self) }
        }
    }

    var permissions: CBAttributePermissions {
        get { CBAttributePermissions(rawValue: permissionBits) }
        set { permissionBits = newValue.rawValue }
    }

    var subscribedCentrals: [CBCentral]? { subscribers }
}

extension CBCharacteristic {
    @nonobjc fileprivate func setProperties(_ bits: UInt) { propertyBits = bits; broadcast = bits & 0x01 != 0 }
}

extension CBMutableCharacteristic {
    @nonobjc func setOwner(_ service: CBMutableService) { setParent(service) }
    @nonobjc func setSubscribers(_ list: [CBCentral]) { subscribers = list }
    @nonobjc var subscribed: [CBCentral] { subscribers }
}

// MARK: Descriptor

@objc @implementation
extension CBDescriptor {
    public override init() { super.init() }

    fileprivate weak var parent: CBCharacteristic?
    fileprivate var content: Any?

    var characteristic: CBCharacteristic? { parent }
    var value: Any? { content }
}

extension CBDescriptor {
    @nonobjc convenience init(uuid: CBUUID, characteristic: CBCharacteristic) {
        self.init()
        assignUUID(uuid)
        parent = characteristic
    }

    @nonobjc func setContent(_ value: Any?) { content = value }
    @nonobjc fileprivate func setParent(_ characteristic: CBCharacteristic?) { parent = characteristic }
}

@objc @implementation
extension CBMutableDescriptor {
    @objc(initWithType:value:)
    init(type UUID: CBUUID, value: Any?) {
        super.init()
        assignUUID(UUID)
        setContent(value)
    }
}

extension CBMutableDescriptor {
    @nonobjc func setOwner(_ characteristic: CBMutableCharacteristic) { setParent(characteristic) }
}
