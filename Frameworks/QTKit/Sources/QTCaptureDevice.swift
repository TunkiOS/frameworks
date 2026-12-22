import AVFoundation
import Foundation
import QTKitPrivate

/// A camera, a microphone or a tape deck. Each has one object as long as the program runs,
/// connected or not.
@objc @implementation
extension QTCaptureDevice {
    @nonobjc final var model: CaptureDevice?

    /// Not a device: those come from the methods below.
    public override init() { super.init() }

    @nonobjc fileprivate convenience init(_ model: CaptureDevice) {
        self.init()
        self.model = model
        model.object = self
        model.driver.watcher = { [weak self] change, isDone in self?.tell(change, isDone) }
    }

    /// The devices that are connected.
    class func inputDevices() -> [Any] { CaptureDevices.shared.connected }

    /// Those of them with a type of media.
    @objc(inputDevicesWithMediaType:)
    class func inputDevices(withMediaType mediaType: String) -> [Any] { CaptureDevices.shared.connected.filter { $0.hasMediaType(mediaType) } }

    /// The one the user would expect for a type of media, or nil if there is none.
    @objc(defaultInputDeviceWithMediaType:)
    class func defaultInputDevice(withMediaType mediaType: String) -> QTCaptureDevice? { CaptureDevices.shared.usual(for: mediaType) }

    /// The device with an identifier, if it is connected or was since the program started.
    @objc(deviceWithUniqueID:)
    class func device(uniqueID deviceUniqueID: String) -> QTCaptureDevice? { CaptureDevices.shared.device(deviceUniqueID) }

    // MARK: What it is

    /// An identifier that it has each time it is connected to this computer.
    func uniqueID() -> String? { model?.driver.uniqueID }

    /// An identifier that all devices of its model have.
    func modelUniqueID() -> String? { model?.driver.modelID }

    /// Its name, to show in a list.
    func localizedDisplayName() -> String { model?.driver.name ?? "" }

    /// The format of each stream of media it gives.
    func formatDescriptions() -> [Any] { (model?.driver.streams ?? []).compactMap(\.formatDescription).map { QTFormatDescription($0) } }

    /// Whether it gives a type of media. One that has pictures and sound in one stream has the
    /// type `QTMediaTypeMuxed` only.
    @objc(hasMediaType:)
    func hasMediaType(_ mediaType: String) -> Bool { model?.driver.mediaTypes.contains(mediaType) ?? false }

    // MARK: Attributes

    /// All the attributes it has, with their values.
    func deviceAttributes() -> [AnyHashable: Any] { model?.driver.attributes ?? [:] }

    /// Sets several at once. If one of them can't be set, none is, and an exception is raised.
    func setDeviceAttributes(_ deviceAttributes: [AnyHashable: Any]) {
        let values = deviceAttributes.compactMap { key, value in (key as? String).map { ($0, value) } }
        guard canSet(values.map(\.0)) else { return }
        for (key, value) in values { model?.driver.setAttribute(value, for: key) }
    }

    /// Whether an attribute can't be set. One it doesn't have can't be either.
    @objc(attributeIsReadOnly:)
    func attributeIsReadOnly(_ attributeKey: String) -> Bool {
        CaptureAttributes.isReadOnly(attributeKey, editable: model?.driver.editableAttributes ?? [])
    }

    @objc(attributeForKey:)
    func attribute(forKey attributeKey: String) -> Any? { model?.driver.attributes[attributeKey] }

    /// Sets an attribute. An exception is raised for one that is read-only or that it doesn't have.
    @objc(setAttribute:forKey:)
    func setAttribute(_ attribute: Any?, forKey attributeKey: String) {
        if canSet([attributeKey]) { model?.driver.setAttribute(attribute, for: attributeKey) }
    }

    /// Lets key-value coding read the attributes by their keys.
    @objc(valueForUndefinedKey:)
    public override func value(forUndefinedKey key: String) -> Any? {
        Self.attributes.contains(key) ? attribute(forKey: key) : super.value(forUndefinedKey: key)
    }

    /// Observers of attributes are told when one is set, not once more because that was by its key.
    @objc(automaticallyNotifiesObserversForKey:)
    public override class func automaticallyNotifiesObservers(forKey key: String) -> Bool {
        !attributes.contains(key) && super.automaticallyNotifiesObservers(forKey: key)
    }

    @objc(setValue:forUndefinedKey:)
    public override func setValue(_ value: Any?, forUndefinedKey key: String) {
        if Self.attributes.contains(key) { setAttribute(value, forKey: key) } else { super.setValue(value, forUndefinedKey: key) }
    }

    // MARK: Using it

    func isConnected() -> Bool { model?.driver.isConnected ?? false }

    /// Whether another program keeps it to itself.
    func isInUseByAnotherApplication() -> Bool { model?.driver.isInUseByAnother ?? false }

    /// Whether this program has it open.
    func isOpen() -> Bool { model?.isOpen ?? false }

    /// Takes it for this program. Each time must be matched by a `close`. It fails for a device
    /// that is gone or that another program has, and for a camera or a microphone that the user
    /// doesn't let the program use.
    @objc(open:)
    func open() throws {
        guard let model else { throw NSError(CaptureError(.deviceNotConnected, subject: self)) }
        do { try model.open() } catch { throw NSError(error as? CaptureError ?? CaptureError(.unknown, cause: error, subject: self)) }
    }

    /// Ends one `open:`. With the last the device is let go.
    func close() { model?.close() }

    // MARK: Archiving

    /// Only which device it is goes in an archive.
    @objc(encodeWithCoder:)
    func encode(with coder: NSCoder) {
        if coder.allowsKeyedCoding { coder.encode(uniqueID(), forKey: Self.archiveKey) } else { coder.encode(uniqueID()) }
    }

    /// Nil if the device hasn't been connected since the program started.
    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        super.init()
        let name = coder.allowsKeyedCoding ? coder.decodeObject(of: NSString.self, forKey: Self.archiveKey) as String? : coder.decodeObject() as? String
        guard let found = name.flatMap({ CaptureDevices.shared.device($0) }) else { return nil }
        model = found.model
    }

    /// The one object there is for the device.
    @objc(awakeAfterUsingCoder:)
    public override func awakeAfter(using coder: NSCoder) -> Any? { uniqueID().flatMap { CaptureDevices.shared.device($0) } }
}

extension QTCaptureDevice {
    @nonobjc fileprivate static let archiveKey = "uniqueID"
    @nonobjc fileprivate static let attributes: Set<String> = [
        QTCaptureDeviceSuspendedAttribute, QTCaptureDeviceLinkedDevicesAttribute, QTCaptureDeviceAvailableInputSourcesAttribute,
        QTCaptureDeviceInputSourceIdentifierAttribute, QTCaptureDeviceAVCTransportControlsAttribute,
    ]

    @nonobjc fileprivate final func canSet(_ keys: [String]) -> Bool {
        do {
            try CaptureAttributes.check(keys, supported: model?.driver.attributes.keys.map { $0 } ?? [], editable: model?.driver.editableAttributes ?? [])
        } catch {
            refuseArgument(error.text)
            return false
        }
        return true
    }

    /// Says that something changes, or has.
    @nonobjc fileprivate final func tell(_ change: CaptureDeviceChange, _ isDone: Bool) {
        var info: [String: Any]?, note: NSNotification.Name?
        let key: String
        switch change {
        case .attribute(let name):
            (key, info) = (name, [QTCaptureDeviceChangedAttributeKey: name])
            note = isDone ? .QTCaptureDeviceAttributeDidChange : .QTCaptureDeviceAttributeWillChange
        case .streams:
            key = "formatDescriptions"
            note = isDone ? .QTCaptureDeviceFormatDescriptionsDidChange : .QTCaptureDeviceFormatDescriptionsWillChange
        case .useByAnother: key = "inUseByAnotherApplication"
        }
        if isDone { didChangeValue(forKey: key) } else { willChangeValue(forKey: key) }
        if let note { NotificationCenter.default.post(name: note, object: self, userInfo: info) }
    }
}

/// All the devices there are and were.
final class CaptureDevices: @unchecked Sendable {
    static let shared = CaptureDevices()

    private let lock = NSRecursiveLock()
    private var known: [QTCaptureDevice] = []
    /// Finding devices neither opens them nor asks the user for anything.
    private let discovery = AVCaptureDevice.DiscoverySession(
        deviceTypes: [.builtInWideAngleCamera, .external, .continuityCamera, .microphone], mediaType: nil, position: .unspecified)
    private var observers: [any NSObjectProtocol] = []

    private init() {
        let center = NotificationCenter.default
        observers = [
            center.addObserver(forName: AVCaptureDevice.wasConnectedNotification, object: nil, queue: nil) { [weak self] note in
                if let self, let device = note.object as? AVCaptureDevice { self.didConnect(self.object(for: device)) }
            },
            center.addObserver(forName: AVCaptureDevice.wasDisconnectedNotification, object: nil, queue: nil) { [weak self] note in
                if let self, let device = note.object as? AVCaptureDevice { self.didDisconnect(self.object(for: device)) }
            },
        ]
    }

    /// Those that are connected now.
    var connected: [QTCaptureDevice] {
        for device in discovery.devices { _ = object(for: device) }
        return lock.withLock { known }.filter { $0.isConnected() }
    }

    func device(_ uniqueID: String) -> QTCaptureDevice? {
        if let device = lock.withLock({ known.first { $0.uniqueID() == uniqueID } }) { return device }
        return AVCaptureDevice(uniqueID: uniqueID).map { object(for: $0) }
    }

    func usual(for mediaType: String) -> QTCaptureDevice? {
        if let device = AVCaptureDevice.default(for: AVMediaType(mediaType)) { return object(for: device) }
        return connected.first { $0.hasMediaType(mediaType) }
    }

    func object(for device: AVCaptureDevice) -> QTCaptureDevice {
        lock.withLock { known.first { $0.uniqueID() == device.uniqueID } ?? add(CaptureHardware(device)) }
    }

    /// Adds a device that is driven by something else, such as one that a test makes up.
    @discardableResult
    func add(_ driver: any CaptureDriver) -> QTCaptureDevice {
        lock.withLock {
            let device = QTCaptureDevice(CaptureDevice(driver))
            known.append(device)
            return device
        }
    }

    func didConnect(_ device: QTCaptureDevice) { change(device, .QTCaptureDeviceWasConnected) }

    /// Closes the device and ends what is recorded from it, then says that it is gone.
    func didDisconnect(_ device: QTCaptureDevice) {
        device.model?.disconnect()
        change(device, .QTCaptureDeviceWasDisconnected)
    }

    private func change(_ device: QTCaptureDevice, _ note: NSNotification.Name) {
        // Whoever watches is told after the fact, as the device itself has changed already.
        device.willChangeValue(forKey: "connected")
        device.didChangeValue(forKey: "connected")
        NotificationCenter.default.post(name: note, object: device)
    }
}
