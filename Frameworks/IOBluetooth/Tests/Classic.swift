import Foundation
import IOBluetooth

// The framework over a platform library with classic Bluetooth, which MockPlatform.c scripts.

private let mock = dlopen(ProcessInfo.processInfo.environment["TKP_PLATFORM_LIBRARY"]!, RTLD_NOW)!
private func function<Function>(_ name: String, _ type: Function.Type) -> Function { unsafeBitCast(dlsym(mock, name)!, to: type) }
private func asked() -> [String] {
    String(cString: function("mockAsked", (@convention(c) () -> UnsafePointer<CChar>).self)()).split(separator: ";").map(String.init)
}
private let ask = function("mockAsk", (@convention(c) (Int32, Int32) -> Void).self), endPairing = function("mockEndPairing", (@convention(c) (Int32) -> Void).self)
private let openFromDevice = function("mockOpen", (@convention(c) (Int32, Int32) -> Void).self), peer = function("mockPeer", (@convention(c) () -> Int32).self)
private let setPowered = function("mockSetPowered", (@convention(c) (Bool) -> Void).self), setConnected = function("mockSetConnected", (@convention(c) (Bool) -> Void).self)

/// Runs the main run loop until something is so.
private func wait(line: Int = #line, _ isSo: () -> Bool) {
    let end = Date(timeIntervalSinceNow: 5)
    while !isSo() {
        guard Date() < end else { fatalError("line \(line) took too long") }
        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.005))
    }
}
private func read(_ count: Int = 1000) -> [UInt8] {
    var bytes = [UInt8](repeating: 0, count: count)
    let length = recv(peer(), &bytes, count, 0)
    return Array(bytes.prefix(max(0, length)))
}
private func send(_ bytes: [UInt8]) { precondition(Darwin.send(peer(), bytes, bytes.count, 0) == bytes.count) }

/// Notes everything it is told.
private final class Listener: NSObject, IOBluetoothRFCOMMChannelDelegate, IOBluetoothL2CAPChannelDelegate, IOBluetoothDeviceInquiryDelegate, IOBluetoothDevicePairDelegate {
    var log: [String] = [], channel: NSObject?, answer = true
    func rfcommChannelOpenComplete(_ channel: IOBluetoothRFCOMMChannel!, status: IOReturn) { log.append("open \(status == 0)") }
    func rfcommChannelData(_ channel: IOBluetoothRFCOMMChannel!, data: UnsafeMutableRawPointer!, length: Int) {
        log.append("data \(Array(UnsafeRawBufferPointer(start: data, count: length)))")
    }
    func rfcommChannelClosed(_ channel: IOBluetoothRFCOMMChannel!) { log.append("closed") }
    func rfcommChannelWriteComplete(_ channel: IOBluetoothRFCOMMChannel!, refcon: UnsafeMutableRawPointer!, status: IOReturn) {
        log.append("wrote \(Int(bitPattern: refcon)) \(status == 0)")
    }
    func l2capChannelOpenComplete(_ channel: IOBluetoothL2CAPChannel!, status: IOReturn) { log.append("open \(status == 0)") }
    func l2capChannelData(_ channel: IOBluetoothL2CAPChannel!, data: UnsafeMutableRawPointer!, length: Int) {
        log.append("data \(Array(UnsafeRawBufferPointer(start: data, count: length)))")
    }
    func l2capChannelClosed(_ channel: IOBluetoothL2CAPChannel!) { log.append("closed") }
    @objc func opened(_ notification: IOBluetoothUserNotification, channel: NSObject) {
        log.append("opened")
        self.channel = channel
        _ = (channel as? IOBluetoothRFCOMMChannel)?.setDelegate(self)
        _ = (channel as? IOBluetoothL2CAPChannel)?.setDelegate(self)
    }
    @objc func gone(_ notification: IOBluetoothUserNotification, object: NSObject) { log.append("gone") }
    @objc func came(_ notification: IOBluetoothUserNotification, device: IOBluetoothDevice) { log.append("came \(device.addressString!)") }
    @objc func connectionComplete(_ device: IOBluetoothDevice, status: IOReturn) { log.append("connection \(status)") }
    @objc func sdpQueryComplete(_ device: IOBluetoothDevice, status: IOReturn) { log.append("services \(status)") }
    func deviceInquiryStarted(_ sender: IOBluetoothDeviceInquiry!) { log.append("started") }
    func deviceInquiryDeviceFound(_ sender: IOBluetoothDeviceInquiry!, device: IOBluetoothDevice!) { log.append("found \(device.name ?? "-") \(device.rssi())") }
    func deviceInquiryComplete(_ sender: IOBluetoothDeviceInquiry!, error: IOReturn, aborted: Bool) { log.append("complete \(error) \(aborted)") }
    func devicePairingStarted(_ sender: Any!) { log.append("started") }
    func devicePairingConnecting(_ sender: Any!) { log.append("connecting") }
    func devicePairingPINCodeRequest(_ sender: Any!) {
        log.append("code")
        var code = BluetoothPINCode()
        (code.data.0, code.data.1, code.data.2, code.data.3) = (0x31, 0x32, 0x33, 0x34)
        (sender as! IOBluetoothDevicePair).replyPINCode(4, pinCode: &code)
    }
    func devicePairingUserConfirmationRequest(_ sender: Any!, numericValue: BluetoothNumericValue) {
        log.append("confirm \(numericValue)")
        (sender as! IOBluetoothDevicePair).replyUserConfirmation(answer)
    }
    func devicePairingUserPasskeyNotification(_ sender: Any!, passkey: BluetoothPasskey) { log.append("type \(passkey)") }
    func devicePairingFinished(_ sender: Any!, error: IOReturn) { log.append("finished \(error)") }
    func deviceSimplePairingComplete(_ sender: Any!, status: BluetoothHCIEventStatus) { log.append("simple \(status)") }
}

func testClassic() {
    testController()
    testConnections()
    testServices()
    testRFCOMM()
    testL2CAP()
    testIncoming()
    testPairing()
}

private func testController() {
    let controller = IOBluetoothHostController.default()!
    precondition(controller.addressAsString() == "aa-bb-cc-dd-ee-ff" && controller.nameAsString() == "Computer" && controller.classOfDevice() == 0x10C)
    precondition(controller.powerState == kBluetoothHCIPowerStateON && IOBluetoothDevice.pairedDevices().isEmpty)
    var log: [String] = []
    let center = NotificationCenter.default
    let tokens = [Notification.Name.IOBluetoothHostControllerPoweredOff, .IOBluetoothHostControllerPoweredOn].map { name in
        center.addObserver(forName: name, object: controller, queue: nil) { log.append($0.name == .IOBluetoothHostControllerPoweredOn ? "on" : "off") }
    }
    setPowered(false)
    wait { log == ["off"] }
    precondition(controller.powerState == kBluetoothHCIPowerStateOFF)
    setPowered(true)
    wait { log == ["off", "on"] }
    tokens.forEach(center.removeObserver)

    let listener = Listener(), inquiry = IOBluetoothDeviceInquiry(delegate: listener)!
    inquiry.inquiryLength = 1
    precondition(inquiry.start() == 0)
    wait { listener.log.count == 3 }
    precondition(listener.log == ["started", "found Mock -40", "complete 0 false"] && inquiry.foundDevices().count == 1)
}

private func testConnections() {
    let device = IOBluetoothDevice(addressString: "11:22:33:44:55:66")!, nobody = IOBluetoothDevice(addressString: "11:22:33:44:55:67")!, listener = Listener()
    let came = IOBluetoothDevice.register(forConnectNotifications: listener, selector: #selector(Listener.came))!
    let gone = device.register(forDisconnectNotification: listener, selector: #selector(Listener.gone))!
    precondition(device.requestAuthentication() == number(0xE000_02CD))
    precondition(device.openConnection() == 0 && device.isConnected() && device.name == "Mock" && device.deviceClassMajor == 4)
    // Apple documents that a connection that is there isn't a success.
    precondition(device.openConnection() == 11 && nobody.openConnection() == number(0xE000_02BC))
    wait { listener.log == ["came 11-22-33-44-55-66"] }
    precondition(device.closeConnection() == 0 && !device.isConnected())
    wait { listener.log.last == "gone" }
    came.unregister()
    precondition(device.openConnection(listener) == 0)
    wait { listener.log.last == "connection 0" }
    // The device goes by itself, and nobody asked to hear of its coming.
    setConnected(false)
    wait { listener.log.last == "gone" }
    precondition(listener.log.count == 4)
    gone.unregister()
    precondition(asked().filter { $0.hasPrefix("connect") } == ["connect 11:22:33:44:55:66 0", "connect 11:22:33:44:55:67 0", "connect 11:22:33:44:55:66 0"])
}

private func testServices() {
    let device = IOBluetoothDevice(addressString: "11:22:33:44:55:66")!, listener = Listener()
    precondition(device.getLastServicesUpdate() == nil && device.performSDPQuery(listener) == 0)
    wait { listener.log == ["services 0"] }
    let serial = device.getServiceRecord(for: IOBluetoothSDPUUID(uuid16: 0x1101))!
    var channel: BluetoothRFCOMMChannelID = 0, handle: BluetoothSDPServiceRecordHandle = 0
    precondition(device.services.count == 2 && serial.getServiceName() == "Serial" && serial.getRFCOMMChannelID(&channel) == 0 && channel == 7)
    precondition(serial.device === device && serial.getHandle(&handle) == 0 && handle == 0x10005 && device.getLastServicesUpdate() != nil)
    precondition(serial.getAttributeDataElement(4).description == "{ { uuid16(01 00) }, { uuid16(00 03), uint8(7) } }")
    // A question about one service leaves the others.
    precondition(device.performSDPQuery(listener, uuids: [IOBluetoothSDPUUID(uuid16: 0x1101)!]) == 0)
    wait { listener.log.count == 2 }
    precondition(device.services.count == 2 && asked() == ["find - 0", "find 00001101-0000-1000-8000-00805f9b34fb 0"])

    // A service of this computer, as programs keep them in property lists.
    func dictionary(_ channel: Int) -> [String: Any] {
        ["0001 - ServiceClassIDList": [Data([0x11, 1])], "0100 - ServiceName*": "Test", "LocalAttributes": ["Persistent": false],
         "0004 - ProtocolDescriptorList": [[Data([1, 0])], [Data([0, 3]), ["DataElementType": 1, "DataElementSize": 1, "DataElementValue": channel]]]]
    }
    let record = IOBluetoothSDPServiceRecord.publishedServiceRecord(with: dictionary(4))!
    precondition(record.getRFCOMMChannelID(&channel) == 0 && channel == 4 && record.getServiceName() == "Test" && record.attributes.count == 3)
    // 5 is another program's.
    let other = IOBluetoothSDPServiceRecord.publishedServiceRecord(with: dictionary(5))!
    precondition(other.getRFCOMMChannelID(&channel) == 0 && channel == 21)
    precondition(record.remove() == 0 && record.remove() == notFound && other.remove() == 0)
    precondition(asked() == ["listen rfcomm 4", "publish - 36", "listen rfcomm 5", "listen rfcomm 0", "publish - 36", "stop - 4", "unpublish - 33", "stop - 21", "unpublish - 33"])
    precondition(IOBluetoothSDPServiceRecord.publishedServiceRecord(with: ["0001": Date()]) == nil && IOBluetoothSDPServiceRecord.publishedServiceRecord(with: [:]) == nil)
}

private func testRFCOMM() {
    let device = IOBluetoothDevice(addressString: "11:22:33:44:55:66")!, listener = Listener()
    var channel: IOBluetoothRFCOMMChannel?
    precondition(device.openRFCOMMChannelSync(&channel, withChannelID: 7, delegate: listener) == 0)
    let first = channel!
    precondition(first.isOpen() && !first.isIncoming() && first.getMTU() == 100 && first.getID() == 7 && first.getDevice() === device && first.delegate() as AnyObject === listener)
    precondition(IOBluetoothRFCOMMChannel.withObjectID(first.getObjectID()) === first && IOBluetoothRFCOMMChannel.withObjectID(0) == nil)
    // The one there is.
    precondition(device.openRFCOMMChannelSync(&channel, withChannelID: 7, delegate: nil) == 0 && channel === first && first.delegate() != nil)
    var bytes: [UInt8] = Array(0..<101)
    precondition(first.writeSync(&bytes, length: 100) == 0 && read() == Array(0..<100))
    // What is longer than a packet isn't sent.
    precondition(first.writeSync(&bytes, length: 101) == badArgument && first.writeAsync(&bytes, length: 101, refcon: nil) == badArgument)
    precondition(first.writeAsync(&bytes, length: 2, refcon: UnsafeMutableRawPointer(bitPattern: 1)) == 0 && first.writeAsync(&bytes, length: 3, refcon: UnsafeMutableRawPointer(bitPattern: 2)) == 0)
    wait { listener.log == ["wrote 1 true", "wrote 2 true"] }
    precondition(read() == [0, 1, 0, 1, 2])
    send([9, 8])
    wait { listener.log.last == "data [9, 8]" }
    let close = first.register(forChannelCloseNotification: listener, selector: #selector(Listener.gone))!
    Darwin.shutdown(peer(), SHUT_RDWR)
    wait { listener.log.suffix(2) == ["closed", "gone"] }
    precondition(!first.isOpen() && first.getMTU() == 0 && first.writeSync(&bytes, length: 1) == number(0xE000_02CD) && first.close() == number(0xE000_02CD))
    close.unregister()

    // One that is opened while the program goes on, and closed here.
    let second = Listener()
    precondition(device.openRFCOMMChannelAsync(&channel, withChannelID: 8, delegate: second) == 0 && channel != nil && channel !== first && second.log.isEmpty)
    wait { second.log == ["open true"] }
    precondition(channel!.close() == 0)
    wait { second.log == ["open true", "closed"] }
    precondition(read().isEmpty)

    // The device has nothing there.
    second.log = []
    precondition(device.openRFCOMMChannelSync(&channel, withChannelID: 13, delegate: second) == number(0xE000_02BC) && channel == nil)
    precondition(device.openRFCOMMChannelAsync(&channel, withChannelID: 13, delegate: second) == 0)
    wait { second.log == ["open false"] }
    _ = asked()
}

private func testL2CAP() {
    let device = IOBluetoothDevice(addressString: "11:22:33:44:55:66")!, listener = Listener()
    var channel: IOBluetoothL2CAPChannel?, published = 0
    let token = NotificationCenter.default.addObserver(forName: .IOBluetoothL2CAPChannelPublished, object: nil, queue: nil) { _ in published += 1 }
    precondition(device.openL2CAPChannelSync(&channel, withPSM: 0x1001, delegate: nil) == 0)
    let packets = channel!
    precondition(packets.psm == 0x1001 && packets.outgoingMTU == 100 && packets.incomingMTU == 200 && packets.device === device && !packets.isIncoming())
    // What comes before there is a delegate waits for it, and packets stay apart.
    send([1, 2])
    send([3])
    settle(0.05)
    precondition(packets.setDelegate(listener) == 0)
    wait { listener.log == ["data [1, 2]", "data [3]"] }
    var bytes: [UInt8] = [5, 6, 7]
    precondition(packets.writeSync(&bytes, length: 3) == 0 && packets.writeSync(&bytes, length: 1) == 0 && read() == [5, 6, 7] && read() == [5])
    precondition(packets.writeSync(&bytes, length: 101) == badArgument && packets.requestRemoteMTU(500) == unsupported && published == 1)
    var context = 0
    let reference = unsafeBitCast(packets, to: IOBluetoothL2CAPChannelRef.self)
    let notification = IOBluetoothL2CAPChannelRegisterForChannelCloseNotification(reference, { context, _, _ in context!.assumingMemoryBound(to: Int.self).pointee += 1 }, &context)
    precondition(notification != nil && packets.close() == 0)
    wait { context == 1 && listener.log.last == "closed" }
    IOBluetoothUserNotificationUnregister(notification!.takeUnretainedValue())
    NotificationCenter.default.removeObserver(token)
    _ = asked()
}

private func testIncoming() {
    let listener = Listener()
    let notification = IOBluetoothRFCOMMChannel.register(forChannelOpenNotifications: listener, selector: #selector(Listener.opened), withChannelID: 3,
                                                         direction: kIOBluetoothUserNotificationChannelDirectionIncoming)!
    precondition(asked() == ["listen rfcomm 3"])
    openFromDevice(1, 3)
    wait { listener.log == ["opened"] }
    let channel = listener.channel as! IOBluetoothRFCOMMChannel
    precondition(channel.isIncoming() && channel.isOpen() && channel.getID() == 3 && channel.getDevice().addressString == "11-22-33-44-55-66")
    send([4])
    wait { listener.log == ["opened", "data [4]"] }
    // One that nobody registered for is closed.
    let old = peer()
    openFromDevice(1, 6)
    wait { peer() != old }
    var byte: UInt8 = 0
    wait { recv(peer(), &byte, 1, MSG_DONTWAIT) == 0 }
    precondition(listener.log.count == 2)
    notification.unregister()
    notification.unregister()
    precondition(asked() == ["stop - 3"])
    precondition(channel.close() == 0)
    wait { listener.log.last == "closed" }
}

private func testPairing() {
    setConnected(false)
    settle(0.2)
    let device = IOBluetoothDevice(addressString: "11:22:33:44:55:66")!, listener = Listener(), pair = IOBluetoothDevicePair(device: device)!
    _ = asked()
    pair.delegate = listener
    precondition(pair.start() == 0 && listener.log.isEmpty)
    ask(1, 0)
    wait { listener.log == ["started", "connecting", "code"] }
    endPairing(0)
    wait { listener.log.last == "finished 0" }
    precondition(asked() == ["pair 11:22:33:44:55:66 0", "accept 1234 0"] && device.isPaired() && IOBluetoothDevice.pairedDevices().count == 1)

    listener.log = []
    listener.answer = false
    precondition(pair.start() == 0)
    ask(3, 123_456)
    ask(5, 42)
    wait { listener.log == ["started", "connecting", "confirm 123456", "type 42"] }
    endPairing(5)
    wait { listener.log.count == 6 }
    precondition(listener.log.suffix(2) == ["simple 5", "finished \(number(0xE000_02E2))"] && asked().last == "refuse - 0" && !device.isPaired())

    // Without a delegate there is nobody to ask.
    listener.log = []
    pair.delegate = nil
    precondition(pair.start() == 0)
    ask(3, 1)
    var all: [String] = []
    wait { all += asked(); return all.last == "refuse - 0" }
    pair.stop()
    precondition(asked() == ["cancel 11:22:33:44:55:66 0", "disconnect 11:22:33:44:55:66 0"] && listener.log.isEmpty)
    // A device that this program didn't ask to pair with is refused.
    settle(0.2)
    ask(4, 0)
    wait { asked() == ["refuse - 0"] }
}
