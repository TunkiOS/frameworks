import Foundation
import IOBluetooth

// Devices, without a controller.
final class Target: NSObject {
    var log: [String] = []
    @objc func connectionComplete(_ device: IOBluetoothDevice, status: IOReturn) { log.append("connection \(status == noDevice)") }
    @objc func remoteNameRequestComplete(_ device: IOBluetoothDevice, status: IOReturn) { log.append("name \(status == noDevice)") }
    @objc func sdpQueryComplete(_ device: IOBluetoothDevice, status: IOReturn) { log.append("services \(status == noDevice)") }
}

func testNoController() {
    // A platform that has classic Bluetooth, but no controller now, says that; without it, channels and pairing are unsupported.
    let noChannel = mode == "hidden" ? noDevice : unsupported
    precondition(IOBluetoothHostController.default() == nil && IOBluetoothDevice.pairedDevices().isEmpty && IOBluetoothDevice.favoriteDevices().isEmpty)
    let device = IOBluetoothDevice(addressString: "00:1B:AB:03:04:FF")!
    precondition(device.addressString == "00-1b-ab-03-04-ff" && device.getAddress().pointee.data.5 == 255 && device.nameOrAddress == "00-1b-ab-03-04-ff")
    precondition(device === IOBluetoothDevice(address: &address) && device === copied(device) && IOBluetoothDevice(addressString: "x") == nil)
    precondition(device.name == nil && !device.isPaired() && !device.isConnected() && device.rssi() == 127 && device.classOfDevice == 0 && device.services == nil)
    precondition(device.openConnection() == noDevice && device.closeConnection() == noDevice && !device.isHandsFreeDevice)
    var opened: IOBluetoothRFCOMMChannel?
    precondition(device.openRFCOMMChannelSync(&opened, withChannelID: 1, delegate: nil) == noChannel && opened == nil)

    let target = Target()
    precondition(device.performSDPQuery(target) == 0 && device.remoteNameRequest(target) == 0 && target.log.isEmpty)
    settle()
    precondition(target.log == ["services true", "name true"])
    precondition(device.openConnection(target) == 0)
    settle()
    precondition(target.log.last == "connection true")

    let inquiry = IOBluetoothDeviceInquiry(delegate: target)!
    precondition(inquiry.inquiryLength == 10 && inquiry.updateNewDeviceNames && inquiry.delegate as AnyObject === target)
    precondition(inquiry.start() == noDevice && inquiry.stop() == 0 && inquiry.foundDevices().isEmpty)
    let pair = IOBluetoothDevicePair(device: device)!
    precondition(pair.device() === device && pair.start() == noChannel)
}
