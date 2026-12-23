/// A search for the devices in reach. Its owner calls `poll` each second while it runs.
public final class Inquiry {
    @frozen public enum Event: Equatable, Sendable {
        case started
        case found(DeviceAddress)
        case completed(isAborted: Bool)
    }

    /// The seconds a search takes when it is asked for none.
    public static let usualLength = 10

    public var length = 0
    /// What the devices looked for are, or ClassOfDevice.any.
    public var services = ClassOfDevice.any, major = ClassOfDevice.any, minor = ClassOfDevice.any
    public private(set) var found: [DeviceAddress] = []
    public private(set) var isRunning = false

    private let radio: any ClassicRadio
    private let tell: (Event) -> Void
    private var remaining = 0

    public init(radio: any ClassicRadio, tell: @escaping (Event) -> Void) { (self.radio, self.tell) = (radio, tell) }

    /// Begins the search. The owner then tells of it with `begin`, after this has returned to the program.
    public func start() -> Result {
        guard !isRunning else { return .success }
        guard let controller = radio.controller() else { return .noDevice }
        guard controller.isPowered else { return .notReady }
        guard radio.startDiscovery() else { return .error }
        isRunning = true
        remaining = length > 0 ? length : Inquiry.usualLength
        return .success
    }

    public func begin() { if isRunning { tell(.started) } }

    /// Tells of the devices seen since, each once, and ends the search when its time is over.
    public func poll() {
        guard isRunning else { return }
        for device in radio.devices() where device.signalStrength != nil && isWanted(device.classOfDevice) && !found.contains(device.address) {
            found.append(device.address)
            tell(.found(device.address))
            guard isRunning else { return }
        }
        remaining -= 1
        if remaining <= 0 { finish(isAborted: false) }
    }

    public func stop() { if isRunning { finish(isAborted: true) } }
    public func clear() { found = [] }

    private func finish(isAborted: Bool) {
        radio.stopDiscovery()
        isRunning = false
        tell(.completed(isAborted: isAborted))
    }

    private func isWanted(_ device: ClassOfDevice) -> Bool {
        (services == ClassOfDevice.any || device.services & services != 0) && (major == ClassOfDevice.any || device.major == major)
            && (minor == ClassOfDevice.any || device.minor == minor)
    }
}
