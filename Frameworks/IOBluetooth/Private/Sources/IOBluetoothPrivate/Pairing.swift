/// Makes a key with one device.
public final class Pairing: @unchecked Sendable {
    @frozen public enum Event: Equatable, Sendable {
        case started, connecting, connected
        /// The device's code is needed, or the number it shows: `reply(code:)`.
        case codeNeeded
        /// It has to be said whether the device shows this number too: `reply(isSame:)`.
        case confirmationNeeded(UInt32)
        /// This number is to be typed on the device.
        case typing(UInt32)
        /// It has ended. `isSimple` tells whether numbers were used, and not a code.
        case finished(Result, isSimple: Bool)
    }
    private struct State {
        var isRunning = false, wasConnected = false, isSimple = false
        var request: PairingRequest?
    }

    public let address: DeviceAddress
    private let radio: any ClassicRadio, state = Guarded(State())
    private let tell: @Sendable (Event) -> Void

    public init(radio: any ClassicRadio, address: DeviceAddress, tell: @escaping @Sendable (Event) -> Void) {
        (self.radio, self.address, self.tell) = (radio, address, tell)
    }

    public func start(at desk: PairingDesk) -> Result {
        guard radio.controller() != nil else { return radio is NoRadio ? .unsupported : .noDevice }
        let isConnected = radio.device(address)?.isConnected == true
        let isNew = state { state in
            defer { if !state.isRunning { state = State(isRunning: true, wasConnected: isConnected) } }
            return !state.isRunning
        }
        guard isNew else { return .success }
        desk.add(self)
        tell(.started)
        tell(isConnected ? .connected : .connecting)
        radio.pair(address) { [self] result in
            desk.remove(self)
            let isSimple = state { state -> Bool? in
                defer { (state.isRunning, state.request) = (false, nil) }
                return state.isRunning ? state.isSimple : nil
            }
            if let isSimple { tell(.finished(result, isSimple: isSimple)) }
        }
        return .success
    }

    /// Ends it, and the connection if there was none before. Nothing more is told.
    public func stop() {
        let old = state { state in
            defer { state = State() }
            return state
        }
        guard old.isRunning else { return }
        if let request = old.request { radio.reply(to: request.identifier, .refused) }
        radio.cancelPairing(address)
        if !old.wasConnected { _ = radio.disconnect(address) }
    }

    /// Takes a request of the device. The program began this, so a device that has nothing to compare is accepted.
    func receive(_ request: PairingRequest) {
        let isRunning = state { state in
            guard state.isRunning else { return false }
            if request.need != .pin { state.isSimple = true }
            switch request.need {
            case .pin, .passkey, .confirmation: state.request = request
            case .authorization, .typing: break
            }
            return true
        }
        guard isRunning else { return radio.reply(to: request.identifier, .refused) }
        switch request.need {
        case .pin, .passkey: tell(.codeNeeded)
        case .confirmation(let number): tell(.confirmationNeeded(number))
        case .authorization: radio.reply(to: request.identifier, .accepted)
        case .typing(let number): tell(.typing(number))
        }
    }

    func end(_ request: UInt64) { state { if $0.request?.identifier == request { $0.request = nil } } }
    func deviceConnected() { if state({ $0.isRunning && !$0.wasConnected }) { tell(.connected) } }

    private func answer(_ make: (PairingRequest.Need) -> PairingAnswer?) {
        let request = state { state -> PairingRequest? in
            guard let request = state.request, make(request.need) != nil else { return nil }
            state.request = nil
            return request
        }
        if let request, let answer = make(request.need) { radio.reply(to: request.identifier, answer) }
    }

    /// Gives the code of 1 to 16 bytes, or none to refuse.
    public func reply(code: [UInt8]) {
        let text = String(decoding: code, as: UTF8.self)
        answer { need in
            switch need {
            case .pin: (1...16).contains(code.count) ? .pin(text) : .refused
            case .passkey: UInt32(text).map { $0 < 1_000_000 ? .passkey($0) : .refused } ?? .refused
            default: nil
            }
        }
    }

    public func reply(isSame: Bool) {
        answer { if case .confirmation = $0 { isSame ? .accepted : .refused } else { nil } }
    }
}

/// Gives devices' requests to the pairings that go on here. It refuses any others: nobody asked for them.
public final class PairingDesk: @unchecked Sendable {
    private let pairings = Guarded<[Pairing]>([])
    public init() {}

    func add(_ pairing: Pairing) { pairings { $0.append(pairing) } }
    func remove(_ pairing: Pairing) { pairings { $0.removeAll { $0 === pairing } } }

    public func receive(_ event: RadioEvent, radio: any ClassicRadio) {
        let all = pairings { $0 }
        switch event {
        case .pairingRequested(let request):
            guard let pairing = all.last(where: { $0.address == request.address }) else { return radio.reply(to: request.identifier, .refused) }
            pairing.receive(request)
        case .pairingEnded(let request): for pairing in all { pairing.end(request) }
        case .connected(let address): for pairing in all where pairing.address == address { pairing.deviceConnected() }
        case .power, .disconnected, .channelOpened: break
        }
    }
}
