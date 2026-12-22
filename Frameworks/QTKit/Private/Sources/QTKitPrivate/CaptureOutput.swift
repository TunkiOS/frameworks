import Dispatch
import Foundation
import MediaCore

/// Where a session's media goes: a thread of its own, which can take its time with it.
public final class CaptureOutput: @unchecked Sendable {
    /// What happens to pictures that come while earlier ones are still being dealt with.
    /// Sound always waits.
    public enum LatePictures: Sendable, Equatable {
        case wait
        /// They are dropped, and `didDrop` is told of each.
        case drop
        /// They are dropped once so many are waiting. The next one says that some were.
        case dropPast(Int)
    }

    /// What it takes. One that takes nothing can't be in a session.
    public let media: Set<CaptureMedia>
    public internal(set) weak var session: CaptureSession?
    /// The framework's object for it, for errors.
    public weak var object: AnyObject?

    private let queue: DispatchQueue
    private static let key = DispatchSpecificKey<ObjectIdentifier>()
    private let lock = NSLock()
    /// The connections with the input connections they get pictures from. The one for sound has none.
    private var connected: [(connection: CaptureConnection, source: CaptureConnection?)] = []
    private var storedLatePictures = LatePictures.wait
    private var storedInterval = 0.0
    private var waiting = 0
    private var hasLost = false
    /// When the last picture that was let through was taken.
    private var lastPicture: [ObjectIdentifier: Double] = [:]
    /// Counts the stops of the session. What was waiting when it stopped isn't delivered.
    private var run = 0

    /// Gets each sample, on the output's thread.
    public var deliver: ((CaptureSample, CaptureConnection) -> Void)?
    /// Told of each picture that is dropped, on the session's thread.
    public var didDrop: ((CaptureSample, CaptureConnection) -> Void)?
    /// Told when the connections are others.
    public var didConnect: (() -> Void)?
    /// Told, on the output's thread, that what is recorded can't go on, and why. Nil when the
    /// session was stopped.
    var didInterrupt: ((CaptureError?) -> Void)?

    public init(_ media: Set<CaptureMedia>, name: String = "output") {
        self.media = media
        queue = DispatchQueue(label: "QTKit.capture.\(name)", qos: .userInitiated)
        queue.setSpecific(key: Self.key, value: ObjectIdentifier(self))
    }

    public var connections: [CaptureConnection] { lock.withLock { connected.map(\.connection) } }

    public var latePictures: LatePictures {
        get { lock.withLock { storedLatePictures } }
        set { lock.withLock { storedLatePictures = newValue } }
    }

    /// The least time between two pictures, in seconds. 0 lets all through.
    public var minimumInterval: Double {
        get { lock.withLock { storedInterval } }
        set { lock.withLock { storedInterval = newValue.isFinite ? max(newValue, 0) : 0 } }
    }

    // MARK: Connecting

    /// Makes connections for the streams of these inputs. Those there were for a stream that is
    /// still there stay as they are.
    func connect(to inputs: [CaptureInput]) {
        let streams = inputs.flatMap(\.connections)
        var sources: [CaptureConnection?] = media.contains(.video) ? streams.filter { $0.media == .video } : []
        let sound = streams.first { $0.media == .sound }
        if media.contains(.sound), sound != nil { sources.append(nil) }
        let hasChanged = lock.withLock {
            let made = sources.map { source in
                connected.first { $0.source === source }
                    ?? (CaptureConnection(source == nil ? .sound : .video, format: (source ?? sound)?.format), source)
            }
            defer { connected = made }
            return made.count != connected.count || zip(made, connected).contains { $0.connection !== $1.connection }
        }
        guard hasChanged else { return }
        interrupt(CaptureError(.sessionChanged))
        didConnect?()
    }

    // MARK: Passing media on

    /// Takes a picture from an input's connection, or sound, which comes from none.
    func receive(_ sample: CaptureSample, from source: CaptureConnection?) {
        guard let connection = lock.withLock({ connected.first { $0.source === source && $0.connection.media == sample.format.media }?.connection }),
              var passed = connection.pass(sample) else { return }
        enum Fate { case delivered(Int), skipped, dropped }
        let fate: Fate = lock.withLock {
            if connection.media == .video {
                let key = ObjectIdentifier(connection), time = sample.time.seconds
                // Clocks that count thousandths of a second may be one short.
                if let last = lastPicture[key], storedInterval > 0, time >= last, time - last < storedInterval - 0.001 { return .skipped }
                switch storedLatePictures {
                case .drop where waiting > 0:
                    return .dropped
                case .dropPast(let most) where waiting >= most:
                    hasLost = true
                    return .skipped
                default: break
                }
                lastPicture[key] = time
                if hasLost { (passed.followsLoss, hasLost) = (true, false) }
            }
            waiting += 1
            return .delivered(run)
        }
        switch fate {
        case .skipped: break
        case .dropped: didDrop?(passed, connection)
        case .delivered(let run):
            queue.async { [self] in
                // A recording goes on to the last sample there was.
                if didInterrupt != nil || lock.withLock({ self.run == run }) { deliver?(passed, connection) }
                lock.withLock { waiting -= 1 }
            }
        }
    }

    /// Forgets what is waiting, or ends the recording after it.
    func sessionStopped() {
        lock.withLock {
            run += 1
            lastPicture = [:]
        }
        interrupt(nil)
    }

    func interrupt(_ error: CaptureError?) {
        guard let didInterrupt else { return }
        perform { didInterrupt(error) }
    }

    // MARK: The output's thread

    var isCurrent: Bool { DispatchQueue.getSpecific(key: Self.key) == ObjectIdentifier(self) }

    /// Does something on the output's thread: at once if this is it, or else soon.
    func perform(_ body: @escaping () -> Void) {
        if isCurrent { body() } else { queue.async(execute: body) }
    }

    /// Waits until all it was given is dealt with.
    func drain() { if !isCurrent { queue.sync {} } }
}
