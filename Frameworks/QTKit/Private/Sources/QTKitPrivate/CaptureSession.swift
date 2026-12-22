import Dispatch
import Foundation

/// What brings the streams of an open device into a session.
public final class CaptureInput: @unchecked Sendable {
    public let device: CaptureDevice
    /// One for each of the device's streams.
    public let connections: [CaptureConnection]
    public internal(set) weak var session: CaptureSession?
    /// The framework's object for it, for errors.
    public weak var object: AnyObject?

    public init(_ device: CaptureDevice) {
        self.device = device
        connections = device.driver.streams.map { CaptureConnection($0.media, format: $0) }
    }
}

/// Sends what its inputs give to its outputs while it runs.
///
/// Each output gets a connection for every stream of pictures and, since all sound is mixed
/// into one stream, one for sound. Everything here can be called from any thread.
public final class CaptureSession: @unchecked Sendable {
    private let lock = NSRecursiveLock()
    /// Where what devices give is passed on, in the order it comes.
    let queue = DispatchQueue(label: "QTKit.capture", qos: .userInteractive)
    private var storedInputs: [CaptureInput] = []
    private var storedOutputs: [CaptureOutput] = []
    /// The inputs whose devices were started.
    private var started: Set<ObjectIdentifier> = []
    private var storedRunning = false
    private var mixer: CaptureMixer?
    /// Told what goes wrong while it runs, on any thread.
    public var didFail: ((CaptureError) -> Void)?

    public init() {}

    deinit { for input in storedInputs where started.contains(ObjectIdentifier(input)) { input.device.driver.stop() } }

    public var inputs: [CaptureInput] { lock.withLock { storedInputs } }
    public var outputs: [CaptureOutput] { lock.withLock { storedOutputs } }
    public var isRunning: Bool { lock.withLock { storedRunning } }

    // MARK: What is connected

    /// Adds an input, whose device must be open and in no session yet.
    public func add(_ input: CaptureInput) throws {
        let problem: CaptureError? = try lock.withLock {
            guard input.session == nil, input.device.isOpen, !input.connections.isEmpty else { throw CaptureError(.incompatibleInput, subject: input.object) }
            if let other = input.device.input, let session = other.session {
                if session === self { throw CaptureError(.incompatibleInput, subject: input.object) }
                throw CaptureError(.deviceUsedByAnotherSession, subject: input.device.object)
            }
            storedInputs.append(input)
            (input.session, input.device.input) = (self, input)
            reconnect()
            return storedRunning ? start(input) : nil
        }
        if let problem { didFail?(problem) }
    }

    /// Takes an input out. One that isn't in the session is left alone.
    public func remove(_ input: CaptureInput) {
        lock.withLock {
            guard let index = storedInputs.firstIndex(where: { $0 === input }) else { return }
            halt(input)
            storedInputs.remove(at: index)
            (input.session, input.device.input) = (nil, nil)
            reconnect()
        }
    }

    public func add(_ output: CaptureOutput) throws {
        try lock.withLock {
            guard output.session == nil, !output.media.isEmpty else { throw CaptureError(.incompatibleOutput, subject: output.object) }
            storedOutputs.append(output)
            output.session = self
            output.connect(to: storedInputs)
        }
    }

    /// Takes an output out, whose connections go. One that isn't in the session is left alone.
    public func remove(_ output: CaptureOutput) {
        lock.withLock {
            guard let index = storedOutputs.firstIndex(where: { $0 === output }) else { return }
            storedOutputs.remove(at: index)
            output.session = nil
            output.connect(to: [])
        }
    }

    private func reconnect() {
        mixer = nil
        for output in storedOutputs { output.connect(to: storedInputs) }
    }

    // MARK: Running

    /// Starts the devices of its inputs. What can't be started is told to `didFail`, and the
    /// session then doesn't run.
    public func start() {
        let problem: CaptureError? = lock.withLock {
            guard !storedRunning else { return nil }
            storedRunning = true
            for input in storedInputs {
                guard let problem = start(input) else { continue }
                stop()
                return problem
            }
            return nil
        }
        if let problem { didFail?(problem) }
    }

    /// Stops the devices, and ends what is being recorded.
    public func stop() {
        lock.withLock {
            guard storedRunning else { return }
            storedRunning = false
            for input in storedInputs { halt(input) }
            mixer = nil
            for output in storedOutputs { output.sessionStopped() }
        }
    }

    private func start(_ input: CaptureInput) -> CaptureError? {
        do {
            guard input.device.isOpen else { throw CaptureError(.deviceNotConnected, subject: input.device.object) }
            try input.device.driver.start { [weak self, weak input] event in
                guard let self, let input else { return }
                queue.async { self.receive(event, from: input) }
            }
            started.insert(ObjectIdentifier(input))
            return nil
        } catch {
            return error as? CaptureError ?? CaptureError(.unknown, cause: error, subject: input.device.object)
        }
    }

    private func halt(_ input: CaptureInput) {
        if started.remove(ObjectIdentifier(input)) != nil { input.device.driver.stop() }
    }

    /// Its device was unplugged or turned off. The input stays, and gives nothing more.
    func inputWasLost(_ input: CaptureInput) {
        let wasRunning = lock.withLock {
            defer { halt(input) }
            return started.contains(ObjectIdentifier(input))
        }
        guard wasRunning else { return }
        fail(CaptureError(.deviceDisconnected, subject: input.device.object))
    }

    private func fail(_ error: CaptureError) {
        queue.async { [self] in for output in outputs { output.interrupt(error) } }
        didFail?(error)
    }

    // MARK: What devices give

    private func receive(_ event: CaptureEvent, from input: CaptureInput) {
        guard lock.withLock({ started.contains(ObjectIdentifier(input)) }) else { return }
        switch event {
        case .failure(let error):
            lock.withLock { halt(input) }
            fail(error)
        case .sample(let sample, let stream):
            guard input.connections.indices.contains(stream) else { return }
            let connection = input.connections[stream]
            guard connection.media == sample.format.media, let passed = connection.pass(sample) else { return }
            switch connection.media {
            case .video: for output in outputs { output.receive(passed, from: connection) }
            case .sound: for part in mix(passed, from: connection) { for output in outputs { output.receive(part, from: nil) } }
            }
        }
    }

    /// The sound outputs hear, with that of the other devices.
    private func mix(_ sample: CaptureSample, from connection: CaptureConnection) -> [CaptureSample] {
        let heard = inputs.flatMap(\.connections).filter { $0.media == .sound && $0.isEnabled }
        guard heard.count > 1, case .sound(let rate, let channels)? = heard[0].format else {
            lock.withLock { mixer = nil }
            return [sample]
        }
        let mixer = lock.withLock { () -> CaptureMixer in
            if let mixer, mixer.rate == rate, mixer.channels == channels { return mixer }
            let made = CaptureMixer(rate: rate, channels: channels)
            self.mixer = made
            return made
        }
        return ((try? mixer.add(sample, from: ObjectIdentifier(connection), of: heard.map(ObjectIdentifier.init))) ?? nil).map { [$0] } ?? []
    }

    /// Waits until the outputs have dealt with all that devices have given.
    public func drain() {
        queue.sync {}
        for output in outputs { output.drain() }
    }
}
