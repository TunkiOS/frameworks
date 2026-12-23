internal import CTKP
import Foundation
import IOBluetoothPrivate

/// The classic part of the platform library's Bluetooth extension. The library is called, and lets its events out, on one
/// queue; what it tells goes on from there to `tell`.
final class PlatformRadio: ClassicRadio, @unchecked Sendable {
    /// The most seconds a request takes. A device that is paired may wait for its user.
    private static let patience = 45.0, pairingPatience = 120.0
    /// How often the library is asked for events, in milliseconds: while something goes on, and otherwise.
    private static let often = 5, seldom = 100
    /// The one there is, for the library's handlers, which can be given no more than an address.
    nonisolated(unsafe) private static weak var current: PlatformRadio?

    private enum Request {
        case plain(@Sendable (Result) -> Void)
        case records(@Sendable (Result, [ServiceRecord]) -> Void)
        case publication(@Sendable (Result, UInt64) -> Void)
        case listening(@Sendable (Result, UInt16) -> Void)
        case channel(@Sendable (Result, ChannelLink?) -> Void)

        func fail(_ result: Result) {
            switch self {
            case .plain(let done): done(result)
            case .records(let done): done(result, [])
            case .publication(let done): done(result, 0)
            case .listening(let done): done(result, 0)
            case .channel(let done): done(result, nil)
            }
        }
    }

    private let queue = DispatchQueue(label: "org.tunki.IOBluetooth.platform"), onQueue = DispatchSpecificKey<Bool>()
    private let core: UnsafePointer<TKPInterface>, classic: UnsafePointer<TKPBluetoothClassicInterface>
    private let tell: @Sendable (RadioEvent) -> Void
    // What follows is used on the queue only.
    private var requests: [UInt64: (request: Request, deadline: Double)] = [:], nextRequest: UInt64 = 1
    private var tracker = ChangeTracker(isPowered: false, devices: [])
    private var searches = 0, seen: [DeviceAddress: RemoteDevice] = [:]
    private var timer: (any DispatchSourceTimer)?, interval = 0, busyUntil = 0.0

    // MARK: The library

    /// Opens the platform library: the one TKP_PLATFORM_LIBRARY names, or the default. nil without one, or if it has no
    /// classic Bluetooth, which older ones don't tell of.
    init?(tell: @escaping @Sendable (RadioEvent) -> Void) {
        let path = ProcessInfo.processInfo.environment["TKP_PLATFORM_LIBRARY"] ?? "libTunkiPlatform.dylib"
        guard let library = dlopen(path, RTLD_NOW | RTLD_LOCAL), let symbol = dlsym(library, "TKPGetInterface"),
              let core = unsafeBitCast(symbol, to: TKPGetInterfaceFunction.self)(UInt32(kTKPVersion)) else { return nil }
        let host = kept(TKPHost(size: UInt32(MemoryLayout<TKPHost>.size), context: nil, deliverEvent: { _, _ in }))
        guard core.pointee.initialize(host) == .success,
              let extended = core.pointee.extension?(kTKPBluetoothExtension, UInt32(kTKPBluetoothVersion)) else { return nil }
        let bluetooth = extended.assumingMemoryBound(to: TKPBluetoothInterface.self)
        guard Int(bluetooth.pointee.size) >= MemoryLayout<TKPBluetoothInterface>.offset(of: \.classic)! + MemoryLayout<UnsafeRawPointer>.size,
              let classic = bluetooth.pointee.classic, Int(classic.pointee.size) >= MemoryLayout<TKPBluetoothClassicInterface>.size,
              classic.pointee.setHandler != nil else { return nil }
        (self.core, self.classic, self.tell) = (core, classic, tell)
        queue.setSpecific(key: onQueue, value: true)
        PlatformRadio.current = self
        synchronized {
            setHandler()
            tracker = ChangeTracker(isPowered: readController()?.isPowered == true, devices: readDevices())
            pump(every: PlatformRadio.seldom)
        }
    }

    private func synchronized<Answer>(_ body: () -> Answer) -> Answer {
        DispatchQueue.getSpecific(key: onQueue) == true ? body() : queue.sync(execute: body)
    }

    private func pump(every milliseconds: Int) {
        guard interval != milliseconds else { return }
        interval = milliseconds
        timer?.cancel()
        let timer = DispatchSource.makeTimerSource(queue: queue)
        timer.schedule(deadline: .now(), repeating: .milliseconds(milliseconds), leeway: .milliseconds(milliseconds / 4))
        timer.setEventHandler { [weak self] in self?.update() }
        self.timer = timer
        timer.resume()
    }

    private func update() {
        _ = core.pointee.pumpEvents(0)
        let now = ProcessInfo.processInfo.systemUptime
        for (token, entry) in requests where entry.deadline < now {
            requests[token] = nil
            entry.request.fail(.timeout)
        }
        // After something has happened, more may follow, such as another step of pairing.
        if !requests.isEmpty || searches > 0 { busyUntil = now + 2 }
        pump(every: now < busyUntil ? PlatformRadio.often : PlatformRadio.seldom)
    }

    /// Begins something that calls back with a number of its own. What can't begin fails at once.
    private func begin(_ request: Request, patience: Double = PlatformRadio.patience, _ call: @escaping (UInt64) -> TKPStatus?) {
        synchronized {
            let token = nextRequest
            nextRequest += 1
            requests[token] = (request, ProcessInfo.processInfo.systemUptime + patience)
            let status = call(token) ?? .unsupported
            if status != .success { take(token)?.fail(Result(status)) }
            pump(every: PlatformRadio.often)
        }
    }
    private func take(_ token: UInt64) -> Request? { requests.removeValue(forKey: token)?.request }

    // MARK: What the library tells

    private func setHandler() {
        var handler = TKPBluetoothClassicHandler()
        handler.size = UInt32(MemoryLayout<TKPBluetoothClassicHandler>.size)
        handler.controllerChanged = { _ in
            guard let radio = PlatformRadio.current else { return }
            radio.report(radio.tracker.update(isPowered: radio.readController()?.isPowered == true))
        }
        handler.deviceChanged = { _, device in
            guard let radio = PlatformRadio.current, let device = device.flatMap({ RemoteDevice($0.pointee) }) else { return }
            if radio.searches > 0, radio.seen[device.address] != nil { radio.see(device) }
            radio.report(radio.tracker.update(device))
        }
        handler.deviceRemoved = { _, device in
            guard let radio = PlatformRadio.current, let address = address(device) else { return }
            radio.report(radio.tracker.remove(address))
        }
        handler.deviceFound = { _, device in
            guard let radio = PlatformRadio.current, radio.searches > 0, let device = device.flatMap({ RemoteDevice($0.pointee) }) else { return }
            radio.see(device)
        }
        handler.inquiryFinished = { _, status in
            // The platform's searches have a length of their own.
            guard let radio = PlatformRadio.current, radio.searches > 0, status == .success else { return }
            _ = radio.classic.pointee.startInquiry?()
        }
        handler.connected = { _, token, _, status in
            if case .plain(let done)? = PlatformRadio.current?.take(token) { done(Result(status)) }
        }
        handler.paired = { _, token, _, status in
            if case .plain(let done)? = PlatformRadio.current?.take(token) { done(Result(status)) }
        }
        handler.pairingRequested = { _, pairing, device, kind, passkey, pin in
            guard let radio = PlatformRadio.current, let address = address(device) else { return }
            let need: PairingRequest.Need? = switch kind {
            case .PIN: .pin
            case .passkey: .passkey
            case .confirm: .confirmation(passkey)
            case .authorize: .authorization
            case .displayPasskey: .typing(passkey)
            case .displayPIN: pin.flatMap { UInt32(String(cString: $0)) }.map { .typing($0) }
            default: nil
            }
            guard let need else { return radio.reply(to: pairing, .refused) }
            radio.report(.pairingRequested(PairingRequest(identifier: pairing, address: address, need: need)))
        }
        handler.pairingEnded = { _, pairing in PlatformRadio.current?.report(.pairingEnded(pairing)) }
        handler.recordsFound = { _, token, _, records, count, status in
            guard case .records(let done)? = PlatformRadio.current?.take(token) else { return }
            let found = UnsafeBufferPointer(start: records, count: records == nil ? 0 : count).compactMap { record in
                ServiceRecord(encoded: Array(UnsafeBufferPointer(start: record.bytes, count: record.length)))
            }
            done(Result(status), status == .success ? found : [])
        }
        // What comes after its time has passed is undone.
        handler.recordPublished = { _, token, record, status in
            guard let radio = PlatformRadio.current else { return }
            if case .publication(let done)? = radio.take(token) {
                done(Result(status), record)
            } else if status == .success {
                _ = radio.unpublish(record)
            }
        }
        handler.listening = { _, token, proto, number, status in
            guard let radio = PlatformRadio.current else { return }
            if case .listening(let done)? = radio.take(token) {
                done(Result(status), number)
            } else if status == .success {
                _ = radio.classic.pointee.stopListening?(proto, number)
            }
        }
        handler.channelOpened = { _, channel in
            guard let channel = channel?.pointee else { return }
            let link = channel.status == .success ? ChannelLink(channel) : nil
            let radio = PlatformRadio.current
            if channel.request != 0, case .channel(let done)? = radio?.take(channel.request) {
                done(channel.status == .success && link == nil ? .error : Result(channel.status), link)
            } else if let link {
                if channel.request == 0, let radio { radio.report(.channelOpened(link)) } else { discard(link) }
            }
        }
        classic.pointee.setHandler(kept(handler))
    }

    private func report(_ event: RadioEvent?) {
        guard let event else { return }
        busyUntil = ProcessInfo.processInfo.systemUptime + 2
        tell(event)
    }

    /// Notes a device that answered a search. One whose signal isn't told has 127, which is no reading.
    private func see(_ device: RemoteDevice) {
        var device = device
        device.signalStrength = device.signalStrength ?? seen[device.address]?.signalStrength ?? 127
        device.name = device.name ?? seen[device.address]?.name
        seen[device.address] = device
    }

    // MARK: ClassicRadio

    func controller() -> Controller? { synchronized { readController() } }
    private func readController() -> Controller? {
        var controller: Controller?
        withUnsafeMutablePointer(to: &controller) { result in
            _ = classic.pointee.controller?({ context, given in
                guard let given = given?.pointee else { return }
                context!.assumingMemoryBound(to: Controller?.self).pointee = Controller(
                    address: address(given.address), name: given.name.map { String(cString: $0) } ?? "", classOfDevice: ClassOfDevice(rawValue: given.deviceClass), isPowered: given.powered)
            }, result)
        }
        return controller
    }

    func devices() -> [RemoteDevice] {
        synchronized {
            let known = readDevices()
            return known + seen.values.filter { device in !known.contains { $0.address == device.address } }
        }
    }
    private func readDevices() -> [RemoteDevice] {
        var devices: [RemoteDevice] = []
        withUnsafeMutablePointer(to: &devices) { result in
            _ = classic.pointee.devices?({ context, given in
                guard let device = given.flatMap({ RemoteDevice($0.pointee) }) else { return }
                context!.assumingMemoryBound(to: [RemoteDevice].self).pointee.append(device)
            }, result)
        }
        return devices
    }
    func found() -> [RemoteDevice] { synchronized { seen.values.sorted { $0.address.text() < $1.address.text() } } }

    func setPowered(_ isPowered: Bool) -> Bool { synchronized { classic.pointee.setPowered?(isPowered) == .success } }

    func startDiscovery() -> Bool {
        synchronized {
            if searches == 0 {
                seen = [:]
                searches = 1
                guard classic.pointee.startInquiry?() == .success else {
                    searches = 0
                    return false
                }
            } else {
                searches += 1
            }
            pump(every: PlatformRadio.often)
            return true
        }
    }
    func stopDiscovery() {
        synchronized {
            guard searches > 0 else { return }
            searches -= 1
            if searches == 0 { classic.pointee.stopInquiry?() }
        }
    }

    func connect(_ address: DeviceAddress, _ done: @escaping @Sendable (Result) -> Void) {
        begin(.plain(done)) { [classic] in classic.pointee.connect?($0, address.text(separator: ":")) }
    }
    func disconnect(_ address: DeviceAddress) -> Result { synchronized { result(classic.pointee.disconnect?(address.text(separator: ":"))) } }

    func pair(_ address: DeviceAddress, _ done: @escaping @Sendable (Result) -> Void) {
        begin(.plain(done), patience: PlatformRadio.pairingPatience) { [classic] in classic.pointee.pair?($0, address.text(separator: ":")) }
    }
    func cancelPairing(_ address: DeviceAddress) { synchronized { _ = classic.pointee.cancelPairing?(address.text(separator: ":")) } }
    func reply(to request: UInt64, _ answer: PairingAnswer) {
        synchronized {
            switch answer {
            case .refused: _ = classic.pointee.replyPairing?(request, false, nil, 0)
            case .accepted: _ = classic.pointee.replyPairing?(request, true, nil, 0)
            case .pin(let pin): _ = classic.pointee.replyPairing?(request, true, pin, 0)
            case .passkey(let number): _ = classic.pointee.replyPairing?(request, true, nil, number)
            }
        }
    }

    func findRecords(_ address: DeviceAddress, service: ServiceUUID?, _ done: @escaping @Sendable (Result, [ServiceRecord]) -> Void) {
        begin(.records(done)) { [classic] token in
            guard let find = classic.pointee.findRecords else { return nil }
            guard let service else { return find(token, address.text(separator: ":"), nil) }
            return find(token, address.text(separator: ":"), service.text)
        }
    }
    func publish(_ record: [UInt8], _ done: @escaping @Sendable (Result, UInt64) -> Void) {
        begin(.publication(done)) { [classic] token in
            record.withUnsafeBufferPointer { bytes in
                var record = TKPBluetoothServiceRecord(bytes: bytes.baseAddress, length: bytes.count)
                return classic.pointee.publishRecord?(token, &record)
            }
        }
    }
    func unpublish(_ record: UInt64) -> Result { synchronized { result(classic.pointee.unpublishRecord?(record)) } }

    func openChannel(_ address: DeviceAddress, _ proto: ChannelProtocol, _ number: UInt16, _ done: @escaping @Sendable (Result, ChannelLink?) -> Void) {
        begin(.channel(done)) { [classic] in classic.pointee.openChannel?($0, address.text(separator: ":"), TKPBluetoothProtocol(proto), number, nil, false) }
    }
    func listen(_ proto: ChannelProtocol, _ number: UInt16, _ done: @escaping @Sendable (Result, UInt16) -> Void) {
        begin(.listening(done)) { [classic] in classic.pointee.listen?($0, TKPBluetoothProtocol(proto), number, false) }
    }
    func stopListening(_ proto: ChannelProtocol, _ number: UInt16) {
        synchronized { _ = classic.pointee.stopListening?(TKPBluetoothProtocol(proto), number) }
    }
}

// MARK: The library's types

/// Stores a value for as long as the program runs, as the platform keeps the tables it is given.
private func kept<Value>(_ value: Value) -> UnsafePointer<Value> {
    let pointer = UnsafeMutablePointer<Value>.allocate(capacity: 1)
    pointer.initialize(to: value)
    return UnsafePointer(pointer)
}

private func address(_ text: UnsafePointer<CChar>?) -> DeviceAddress? { text.flatMap { DeviceAddress(String(cString: $0)) } }
private func result(_ status: TKPStatus?) -> Result { status.map { Result($0) } ?? .unsupported }

private extension Result {
    init(_ status: TKPStatus) {
        self = switch status {
        case .success: .success
        case .unsupported: .unsupported
        case .invalid: .badArgument
        case .noMemory: .noMemory
        case .permissionDenied: .notPermitted
        case .canceled: .aborted
        default: .error
        }
    }
}

private extension RemoteDevice {
    init?(_ given: TKPBluetoothDevice) {
        guard let address = IOBluetooth.address(given.address) else { return nil }
        self.init(address: address, name: given.name.map { String(cString: $0) })
        (classOfDevice, isPaired, isConnected) = (ClassOfDevice(rawValue: given.deviceClass), given.paired, given.connected)
        signalStrength = given.rssiKnown ? Int8(clamping: given.rssi) : nil
        services = UnsafeBufferPointer(start: given.services, count: given.services == nil ? 0 : given.serviceCount)
            .compactMap { $0.flatMap { ServiceUUID(text: String(cString: $0)) } }
    }
}

private extension TKPBluetoothProtocol {
    init(_ proto: ChannelProtocol) { self = proto == .rfcomm ? .RFCOMM : .L2CAP }
}

private extension ChannelLink {
    init?(_ channel: TKPBluetoothChannel) {
        guard let address = IOBluetooth.address(channel.device), channel.fd >= 0 else { return nil }
        self.init(address: address, proto: channel.protocol == .RFCOMM ? .rfcomm : .l2cap, number: channel.number,
                  incomingMTU: channel.incomingMTU, outgoingMTU: channel.outgoingMTU, descriptor: channel.fd)
    }
}
