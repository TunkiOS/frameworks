import Foundation

/// The passes a session makes over the same pictures.
public struct EncodingPasses<Time: Comparable> {
    public struct Pass {
        public var isFinal: Bool
        /// How many passes ended before it.
        public var number: Int
        /// The streams it started, each with its own statistics.
        public var streamCount = 0
        fileprivate var start: Time?
        fileprivate var end: Time?
    }

    public private(set) var current: Pass?
    private var endedCount = 0
    private var next: (start: Time, end: Time)?

    public init() {}

    public mutating func begin(isFinal: Bool) throws(Status) {
        guard current == nil else { throw .parameter }
        current = Pass(isFinal: isFinal, number: endedCount)
    }

    /// Counts a stream the pass starts.
    public mutating func startStream() { current?.streamCount += 1 }

    /// Notes when a picture of the pass is shown.
    public mutating func add(from start: Time, to end: Time) {
        guard let pass = current else { return }
        current!.start = min(pass.start ?? start, start)
        current!.end = max(pass.end ?? end, end)
    }

    /// Ends the pass, and gives whether another would help, which is after the first alone.
    // QUIRK: a later pass asks for no more, even begun as one that isn't final. Observed with the
    // software H.264 encoder on macOS 27.0.1; the pass tests pin it.
    public mutating func end() throws(Status) -> Bool {
        guard let pass = current else { throw .parameter }
        current = nil
        endedCount += 1
        if !pass.isFinal, let start = pass.start, let end = pass.end { next = (start, end) }
        return !pass.isFinal && pass.number == 0
    }

    /// The time the next pass goes over: all that the last one before the final did.
    // QUIRK: still given after the final pass, but an error in the first and before it. Observed
    // by asking at each step on macOS 27.0.1; the pass tests pin it.
    public func timeForNextPass() throws(Status) -> (start: Time, end: Time)? {
        guard current == nil, endedCount > 0 else { throw .parameter }
        return next
    }
}

/// A file that belongs to one object, by a name nothing had before.
public final class FileClaim: Sendable {
    private let path: String
    private let keepsFile: Bool

    public init(path: String, keepsFile: Bool = false) throws(Status) {
        let descriptor = open(path, O_CREAT | O_EXCL | O_WRONLY, 0o600)
        guard descriptor >= 0 else { throw errno == EEXIST ? .multiPassStorageInvalid : .fileNotCreated }
        close(descriptor)
        self.path = path
        self.keepsFile = keepsFile
    }

    deinit {
        if !keepsFile { unlink(path) }
    }
}

/// Where an encoder keeps what a pass learns for the next.
public final class PassStatistics {
    private let directory: String
    private var claim: FileClaim?
    private var isClosed = false

    public init(claim: FileClaim?) {
        self.claim = claim
        directory = NSTemporaryDirectory() + "/VideoToolbox-\(UUID().uuidString)"
    }

    deinit { try? FileManager.default.removeItem(atPath: directory) }

    /// Ends its use, and removes its file. It can't be closed twice.
    public func close() throws(Status) {
        guard !isClosed else { throw .multiPassStorageInvalid }
        isClosed = true
        claim = nil
    }

    /// The pass to set an encoder up for: with a copy of what the pass before it learnt of the
    /// same stream, if it learnt anything.
    public func encoderPass<Time>(for pass: EncodingPasses<Time>.Pass) -> PictureEncoder.Pass {
        let files = FileManager.default
        try? files.createDirectory(atPath: directory, withIntermediateDirectories: true)
        func path(_ number: Int) -> String { "\(directory)/\(number)-\(pass.streamCount)" }
        let before = path(pass.number - 1), now = path(pass.number)
        let hasBefore = files.fileExists(atPath: before)
        // x264 keeps a second file beside the one it's given.
        for suffix in ["", ".mbtree"] where hasBefore && files.fileExists(atPath: before + suffix) {
            try? files.removeItem(atPath: now + suffix)
            try? files.copyItem(atPath: before + suffix, toPath: now + suffix)
        }
        return PictureEncoder.Pass(isFirst: !hasBefore, isFinal: pass.isFinal, statisticsPath: now)
    }
}
