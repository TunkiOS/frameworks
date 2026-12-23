/// A channel to a device, from before it is open until it is closed.
public final class Channel: @unchecked Sendable {
    @frozen public enum Event: Equatable, Sendable {
        /// It is open, or couldn't be opened.
        case opened(Result)
        case data([UInt8])
        case closed
    }
    private enum Phase {
        case new, opening
        case open(ChannelStream)
        case closed
    }
    private struct State {
        var phase = Phase.new
        var incomingMTU: UInt16 = 0, outgoingMTU: UInt16 = 0
        /// What came from a device, before `accept`.
        var link: ChannelLink?
    }

    public let address: DeviceAddress, proto: ChannelProtocol, number: UInt16, isIncoming: Bool
    private let radio: (any ClassicRadio)?, state: Guarded<State>
    private let tell: @Sendable (Event) -> Void

    /// One to open.
    public init(radio: any ClassicRadio, address: DeviceAddress, proto: ChannelProtocol, number: UInt16, tell: @escaping @Sendable (Event) -> Void) {
        (self.radio, self.address, self.proto, self.number, isIncoming) = (radio, address, proto, number, false)
        (self.tell, state) = (tell, Guarded(State()))
    }

    /// One that a device opened. Nothing is read before `accept`.
    public init(link: ChannelLink, tell: @escaping @Sendable (Event) -> Void) {
        (radio, address, proto, number, isIncoming) = (nil, link.address, link.proto, link.number, true)
        (self.tell, state) = (tell, Guarded(State(link: link)))
    }

    deinit {
        state { state in
            if case .open(let stream) = state.phase { stream.close() }
            if let link = state.link { discard(link) }
        }
    }

    public var isOpen: Bool { state { if case .open = $0.phase { true } else { false } } }
    public var incomingMTU: UInt16 { mtu(\.incomingMTU) }
    public var outgoingMTU: UInt16 { mtu(\.outgoingMTU) }
    private func mtu(_ side: KeyPath<State, UInt16>) -> UInt16 {
        state { state in
            guard case .open = state.phase else { return 0 }
            return state[keyPath: side] == 0 ? proto.usualMTU : state[keyPath: side]
        }
    }

    /// Opens it. The end is told, and given to `done` too.
    public func open(_ done: @escaping @Sendable (Result) -> Void) {
        let isNew = state { state in
            guard case .new = state.phase, state.link == nil else { return false }
            state.phase = .opening
            return true
        }
        guard isNew, let radio else { return done(.badArgument) }
        radio.openChannel(address, proto, number) { [self] result, link in
            let result = finish(result, link)
            done(result)
        }
    }

    public func accept() {
        let link = state { state in
            defer { state.link = nil }
            if state.link != nil { state.phase = .opening }
            return state.link
        }
        if let link { _ = finish(.success, link) }
    }

    private func finish(_ result: Result, _ link: ChannelLink?) -> Result {
        guard let link, result == .success else {
            state { $0.phase = .closed }
            let failure = result == .success ? Result.error : result
            tell(.opened(failure))
            return failure
        }
        // A packet is read whole, whatever its size.
        let size = proto == .l2cap ? 0x1_0000 : max(Int(link.incomingMTU), 0x1000)
        let stream = ChannelStream(descriptor: link.descriptor, readSize: size) { [weak self] event in
            switch event {
            case .data(let bytes): self?.tell(.data(bytes))
            case .closed: self?.finishClosing()
            }
        }
        let isWanted = state { state in
            guard case .opening = state.phase else { return false }
            (state.phase, state.incomingMTU, state.outgoingMTU) = (.open(stream), link.incomingMTU, link.outgoingMTU)
            return true
        }
        guard isWanted else {
            // It was closed before it was open.
            stream.close()
            tell(.opened(.aborted))
            return .aborted
        }
        tell(.opened(.success))
        stream.start()
        return .success
    }

    private func finishClosing() {
        let wasOpen = state { state in
            defer { state.phase = .closed }
            if case .open = state.phase { return true } else { return false }
        }
        if wasOpen { tell(.closed) }
    }

    private var stream: ChannelStream? { state { if case .open(let stream) = $0.phase { stream } else { nil } } }

    /// Sends bytes after those given before. They may be no more than the other side takes in one packet, and none are sent if
    /// this gives a failure; else `done` is called when the system has them.
    public func write(_ bytes: [UInt8], _ done: @escaping @Sendable (Result) -> Void) -> Result {
        guard let stream else { return .notOpen }
        let most = state { $0.outgoingMTU }
        guard most == 0 || bytes.count <= Int(most) else { return .badArgument }
        stream.write(bytes, done)
        return .success
    }

    /// Says that somebody took bytes that were told of.
    public func take(_ count: Int) { stream?.take(count) }

    /// Closes it, which is told if it was open.
    public func close() -> Result {
        let (stream, link, wasOpening) = state { state -> (ChannelStream?, ChannelLink?, Bool) in
            defer { state.link = nil }
            switch state.phase {
            case .open(let stream): return (stream, nil, false)
            case .opening: state.phase = .closed; return (nil, nil, true)
            case .new, .closed: state.phase = .closed; return (nil, state.link, false)
            }
        }
        if let link { discard(link) }
        guard let stream else { return wasOpening || link != nil ? .success : .notOpen }
        stream.close()
        return .success
    }
}
