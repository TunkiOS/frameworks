import CoreBluetoothPrivate
import Foundation

@objc @implementation
extension CBPeripheral {
    public override init() { super.init() }

    weak var delegate: (any CBPeripheralDelegate)?

    fileprivate weak var manager: CBCentralManager?
    fileprivate var device = ""
    fileprivate var label: String?
    fileprivate var signal: NSNumber?
    fileprivate var connection = CBPeripheralState.disconnected
    fileprivate var discovered: [CBService]?
    fileprivate var writeLimit = 20

    var name: String? { CBPlatform.shared.locked { label } }
    @objc(RSSI)
    var rssi: NSNumber? { CBPlatform.shared.locked { signal } }
    var state: CBPeripheralState { CBPlatform.shared.locked { connection } }
    var services: [CBService]? { CBPlatform.shared.locked { discovered } }
    var canSendWriteWithoutResponse: Bool { CBPlatform.shared.locked { connection == .connected } }
    var ancsAuthorized: Bool { false }

    func readRSSI() {
        manager?.refuse(self, "reading the signal strength") { delegate, peripheral, error in
            delegate.peripheral?(peripheral, didReadRSSI: NSNumber(value: 0), error: error)
        }
    }

    @objc(discoverServices:)
    func discoverServices(_ serviceUUIDs: [CBUUID]?) {
        manager?.discoverServices(of: self, matching: serviceUUIDs)
    }

    @objc(discoverIncludedServices:forService:)
    func discoverIncludedServices(_ includedServiceUUIDs: [CBUUID]?, for service: CBService) {
        manager?.refuse(self, "discovering included services") { delegate, peripheral, error in
            delegate.peripheral?(peripheral, didDiscoverIncludedServicesFor: service, error: error)
        }
    }

    @objc(discoverCharacteristics:forService:)
    func discoverCharacteristics(_ characteristicUUIDs: [CBUUID]?, for service: CBService) {
        manager?.discoverCharacteristics(of: self, in: service, matching: characteristicUUIDs)
    }

    @objc(readValueForCharacteristic:)
    func readValue(for characteristic: CBCharacteristic) {
        manager?.read(characteristic, of: self)
    }

    @objc(maximumWriteValueLengthForType:)
    func maximumWriteValueLength(for type: CBCharacteristicWriteType) -> UInt {
        UInt(type == .withResponse ? 512 : (manager?.maximumWriteLength(of: self) ?? 20))
    }

    @objc(writeValue:forCharacteristic:type:)
    func writeValue(_ data: Data, for characteristic: CBCharacteristic, type: CBCharacteristicWriteType) {
        manager?.write(data, to: characteristic, of: self, withResponse: type == .withResponse)
    }

    @objc(setNotifyValue:forCharacteristic:)
    func setNotifyValue(_ enabled: Bool, for characteristic: CBCharacteristic) {
        manager?.setNotifications(enabled, for: characteristic, of: self)
    }

    @objc(discoverDescriptorsForCharacteristic:)
    func discoverDescriptors(for characteristic: CBCharacteristic) {
        manager?.refuse(self, "discovering descriptors") { delegate, peripheral, error in
            delegate.peripheral?(peripheral, didDiscoverDescriptorsFor: characteristic, error: error)
        }
    }

    @objc(readValueForDescriptor:)
    func readValue(for descriptor: CBDescriptor) {
        manager?.refuse(self, "reading a descriptor") { delegate, peripheral, error in
            delegate.peripheral?(peripheral, didUpdateValueFor: descriptor, error: error)
        }
    }

    @objc(writeValue:forDescriptor:)
    func writeValue(_ data: Data, for descriptor: CBDescriptor) {
        manager?.refuse(self, "writing a descriptor") { delegate, peripheral, error in
            delegate.peripheral?(peripheral, didWriteValueFor: descriptor, error: error)
        }
    }

    @objc(startChannelSoundingSession:)
    func startChannelSoundingSession(_ configuration: CBChannelSoundingSessionConfiguration) {
        manager?.refuse(self, "channel sounding") { delegate, peripheral, error in
            delegate.peripheral?(peripheral, didCompleteChannelSoundingSession: error)
        }
    }

    func cancelChannelSoundingSession() {}

    @objc(openL2CAPChannel:)
    func openL2CAPChannel(_ PSM: CBL2CAPPSM) {
        manager?.refuse(self, "opening an L2CAP channel") { delegate, peripheral, error in
            delegate.peripheral?(peripheral, didOpen: nil, error: error)
        }
    }
}

extension CBPeripheral {
    /// Makes the object for a device a central manager saw.
    @nonobjc convenience init(device: String, name: String?, manager: CBCentralManager) {
        self.init()
        assignIdentifier(DeviceIdentity.uuid(for: device))
        self.device = device
        label = name
        self.manager = manager
    }

    /// The platform's name for the device.
    @nonobjc var deviceName: String { device }

    @nonobjc func setName(_ name: String?) { label = name }
    @nonobjc func setSignal(_ value: Int) { signal = NSNumber(value: value) }
    @nonobjc func setConnection(_ state: CBPeripheralState) { connection = state }
    @nonobjc var maximumWriteLength: Int { writeLimit }
    @nonobjc func setMaximumWriteLength(_ length: Int) { writeLimit = length }
    @nonobjc func setServices(_ list: [CBService]?) { discovered = list }
}

extension CBPlatform {
    /// Runs `body` holding the shared lock.
    func locked<R>(_ body: () -> R) -> R {
        lock.lock()
        defer { lock.unlock() }
        return body()
    }
}
