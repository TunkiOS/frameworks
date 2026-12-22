import Dispatch
import Foundation
import MediaCore

/// Which file gets the sample that is being dealt with when the file is changed.
public enum RecordingBuffer: Sendable {
    case newFile, oldFile
}

/// Who a recorder tells what it does, in this order for each file: it will start, it started,
/// it will finish, it finished. Nothing here is called on the main thread.
public protocol CaptureRecorderDelegate: AnyObject {
    /// Told of every sample, recorded or not. The file can be changed here at exactly this one.
    func recorder(didReceive sample: CaptureSample, from connection: CaptureConnection)
    func recorder(willStart file: URL, _ connections: [CaptureConnection])
    func recorder(didStart file: URL, _ connections: [CaptureConnection])
    /// Asked whether the file should end for a reason that doesn't force it to. Nil from one
    /// that has no answer.
    func recorder(shouldChange file: URL, _ connections: [CaptureConnection], because error: CaptureError) -> Bool?
    /// Told that the file has to end. Another can be started here without losing anything.
    func recorder(mustChange file: URL, _ connections: [CaptureConnection], because error: CaptureError)
    func recorder(willFinish file: URL, _ connections: [CaptureConnection], because error: CaptureError?)
    /// Told when the file can be opened, and whether it is whole when an error ended it.
    func recorder(didFinish file: URL, _ connections: [CaptureConnection], because error: CaptureError?, isWhole: Bool)
    func recorder(didPause file: URL, _ connections: [CaptureConnection])
    func recorder(didResume file: URL, _ connections: [CaptureConnection])
}

/// Records what an output gets to one file after another.
///
/// All of it happens on the output's thread. What is asked for from another is done there
/// soon, and shows at once in `file` and `isPaused`.
public final class CaptureRecorder: @unchecked Sendable {
    /// What programs see from any thread.
    private struct Visible {
        var file: URL?
        var isPaused = false
        var duration = MediaTime.zero
        var size: UInt64 = 0
        var options: [ObjectIdentifier: MovieCompressionPreset] = [:]
        var maximumPicture = MovieSize.zero
        var maximumDuration: MediaTime?
        var maximumSize: UInt64 = 0
    }

    /// One file, from when it is asked for until it is finished.
    private final class Recording {
        let url: URL
        var ranges: RecordedRanges
        var connections: [CaptureConnection] = []
        var file: RecordedFile?
        var hasBegun = false
        /// The limits that were reached, and that the delegate said to go past.
        var passed: Set<Int> = []
        var error: CaptureError?
        /// What came, but can still be cut off by an end that is earlier than its own.
        var held: [(sample: CaptureSample, connection: CaptureConnection)] = []

        init(_ url: URL, from start: MediaTime?) { (self.url, ranges) = (url, RecordedRanges(from: start)) }
    }

    /// How long a stream that brings nothing is waited for, in seconds.
    static let patience = MediaTime(value: 1, timescale: 1)
    /// The disk must have this much room left, so that nobody else runs out of it.
    static let roomToLeave: Int64 = 100 << 20

    private let output: CaptureOutput
    private let lock = NSLock()
    private var visible = Visible()
    public weak var delegate: (any CaptureRecorderDelegate)?
    /// The bytes free on the disk a file is on. Tests have their own.
    var room: (URL) -> Int64? = CaptureRecorder.roomOnDisk

    // On the output's thread:
    private var current: Recording?
    /// Those that end at a time some streams haven't come to yet.
    private var ending: [Recording] = []
    /// How far each stream has come, and what it looks like.
    private var reached: [ObjectIdentifier: MediaTime] = [:]
    private var formats: [ObjectIdentifier: CaptureFormat] = [:]
    private var colors: [ObjectIdentifier: ColorInfo] = [:]
    /// The sample being dealt with, until it is written.
    private var inFlight: (sample: CaptureSample, connection: CaptureConnection)?
    /// Whether the old file has it already.
    private var hasGivenAway = false
    /// While the delegate is told of a limit or an error: where the file ends, and why.
    private var boundary: (time: MediaTime, error: CaptureError)?
    private var lastRoomCheck = MediaTime.negativeInfinity

    public init(_ output: CaptureOutput) {
        self.output = output
        // More than a second of pictures waiting means that they can't be compressed fast enough.
        output.latePictures = .dropPast(30)
        output.deliver = { [weak self] in self?.receive($0, $1) }
        output.didInterrupt = { [weak self] in self?.interrupt($0) }
    }

    private func see<Result>(_ body: (inout Visible) -> Result) -> Result { lock.withLock { body(&visible) } }

    // MARK: What can be asked and set

    /// The file that is recorded to, or that will be with the next sample.
    public var file: URL? { see { $0.file } }
    public var isPaused: Bool { see { $0.isPaused } }
    /// Of this recording, or of the last when there is none now.
    public var recordedDuration: MovieTime { MovieTime(see { $0.duration }) }
    public var recordedSize: UInt64 { see { $0.size } }

    /// How a connection's media is compressed, in the files started from now on.
    public func preset(for connection: CaptureConnection) -> MovieCompressionPreset? { see { $0.options[ObjectIdentifier(connection)] } }
    public func setPreset(_ preset: MovieCompressionPreset?, for connection: CaptureConnection) {
        see { $0.options[ObjectIdentifier(connection)] = preset }
    }

    /// The largest pictures, in the files started from now on. Zero is for any size.
    public var maximumPictureSize: MovieSize {
        get { see { $0.maximumPicture } }
        set { see { $0.maximumPicture = newValue } }
    }

    /// The longest a file gets unless the delegate lets it go on; nil for no limit.
    public var maximumDuration: MovieTime? {
        get { see { $0.maximumDuration }.map { MovieTime($0) } }
        set { see { $0.maximumDuration = newValue.flatMap { $0.isNumeric && $0 > .zero ? $0.mediaTime : nil } } }
    }

    /// The same in bytes. 0 is for no limit.
    public var maximumSize: UInt64 {
        get { see { $0.maximumSize } }
        set { see { $0.maximumSize = newValue } }
    }

    // MARK: Changing files

    /// Records to another file, or to none. Nothing is lost between two: the old one ends at
    /// the moment the new one starts.
    ///
    /// From the delegate, that is the start of the sample it was told of, or its end when the
    /// old file is to get it. When it was told of a limit or an error, it is where the file
    /// has to end.
    public func record(to file: URL?, buffer: RecordingBuffer = .newFile) {
        see { ($0.file, $0.isPaused) = (file, false) }
        output.perform { [self] in replace(with: file, buffer: buffer) }
    }

    private func replace(with file: URL?, buffer: RecordingBuffer) {
        let time = boundary?.time ?? inFlight.map { buffer == .newFile ? $0.sample.time : $0.sample.end } ?? reached.values.max()
        let old = current, held = old?.held ?? []
        if let old {
            if boundary == nil, buffer == .oldFile, let inFlight {
                old.held.append(inFlight)
                hasGivenAway = true
            }
            end(at: time, boundary?.error)
        }
        guard let file else { return }
        // The first file starts with whatever comes next.
        let recording = Recording(file, from: old == nil && inFlight == nil ? nil : time)
        if let time { recording.held = held.filter { $0.sample.end > time } }
        current = recording
        see { ($0.duration, $0.size) = (.zero, 0) }
    }

    /// Ends the current file at a time. It is finished once every stream has come there.
    private func end(at time: MediaTime?, _ error: CaptureError?) {
        guard let recording = current else { return }
        current = nil
        recording.ranges.pause(at: time ?? .zero)
        // Where it ends is known now, so nothing has to wait any more.
        write(recording, until: .positiveInfinity)
        recording.error = recording.error ?? error ?? (recording.hasBegun ? nil : CaptureError(.noDataCaptured))
        delegate?.recorder(willFinish: recording.url, recording.connections, because: recording.error)
        ending.append(recording)
        advance()
    }

    /// Ends the current file because of what happened rather than what was asked for.
    private func stop(at time: MediaTime?, _ error: CaptureError?) {
        guard let recording = current else { return }
        see { visible in
            // Unless another was asked for meanwhile.
            if visible.file == recording.url { (visible.file, visible.isPaused) = (nil, false) }
        }
        end(at: time, error)
    }

    // MARK: Pausing

    /// Leaves out what comes from now on, or after the sample the delegate was told of.
    public func pause() {
        let isNew = see { visible in
            guard visible.file != nil, !visible.isPaused else { return false }
            visible.isPaused = true
            return true
        }
        guard isNew else { return }
        output.perform { [self] in
            guard let current else { return }
            current.ranges.pause(at: inFlight?.sample.end ?? reached.values.max() ?? .zero)
            delegate?.recorder(didPause: current.url, current.connections)
        }
    }

    /// Goes on in the same file, with the sample the delegate was told of or the next one.
    public func resume() {
        let isNew = see { visible in
            defer { visible.isPaused = false }
            return visible.isPaused
        }
        guard isNew else { return }
        output.perform { [self] in
            guard let current else { return }
            current.ranges.resume(at: inFlight?.sample.time ?? reached.values.max())
            delegate?.recorder(didResume: current.url, current.connections)
        }
    }

    // MARK: What comes in

    private func receive(_ sample: CaptureSample, _ connection: CaptureConnection) {
        let key = ObjectIdentifier(connection), known = formats[key]
        formats[key] = sample.format
        if case .picture(let picture) = sample.content { colors[key] = picture.color }
        current?.ranges.begin(at: sample.time)
        (inFlight, hasGivenAway) = ((sample, connection), false)
        defer { inFlight = nil }
        delegate?.recorder(didReceive: sample, from: connection)
        if let current {
            if let known, known != sample.format, current.hasBegun {
                mustChange(at: sample.time, CaptureError(.mediaChanged))
            } else if sample.followsLoss, current.hasBegun {
                shouldChange(at: sample.time, CaptureError(.mediaDiscontinuity))
            }
        }
        checkLimits(sample)
        if !hasGivenAway { for recording in ending { recording.held.append((sample, connection)) } }
        current?.held.append((sample, connection))
        reached[key] = max(reached[key] ?? sample.end, sample.end)
        advance()
        if let current {
            let length = current.ranges.length(at: reached.values.max() ?? sample.end), size = current.file?.size ?? 0
            see { if $0.file == current.url { ($0.duration, $0.size) = (length, size) } }
        }
    }

    private func checkLimits(_ sample: CaptureSample) {
        let (most, largest) = see { ($0.maximumDuration, $0.maximumSize) }
        if let current, let most, current.ranges.isOpen, !current.passed.contains(CaptureError.Code.maximumDuration.rawValue),
           current.ranges.length(at: sample.end) > most, let end = current.ranges.time(ofLength: most) {
            shouldChange(at: end, CaptureError(.maximumDuration))
        }
        if let current, largest > 0, let file = current.file, file.size >= largest, !current.passed.contains(CaptureError.Code.maximumFileSize.rawValue) {
            shouldChange(at: settled, CaptureError(.maximumFileSize))
        }
        if let current, sample.time >= lastRoomCheck + Self.patience {
            lastRoomCheck = sample.time
            if let room = room(current.url), room < Self.roomToLeave { mustChange(at: settled, CaptureError(.diskFull)) }
        }
    }

    /// Asks the delegate whether to end the file. Without an answer, only a limit ends it.
    private func shouldChange(at time: MediaTime, _ error: CaptureError) {
        guard let recording = current else { return }
        if error.isLimit { recording.passed.insert(error.code.rawValue) }
        let before = boundary
        boundary = (time, error)
        let answer = delegate?.recorder(shouldChange: recording.url, recording.connections, because: error) ?? nil
        boundary = before
        guard current === recording else { return }
        switch answer {
        case true?: mustChange(at: time, error)
        case false?: break
        case nil: if error.isLimit { stop(at: time, error) }
        }
    }

    /// Lets the delegate start another file, and otherwise stops.
    private func mustChange(at time: MediaTime, _ error: CaptureError) {
        guard let recording = current else { return }
        let before = boundary
        boundary = (time, error)
        delegate?.recorder(mustChange: recording.url, recording.connections, because: error)
        boundary = before
        if current === recording { stop(at: time, error) }
    }

    /// The connections changed, a device was lost, or with nil the session was stopped.
    private func interrupt(_ error: CaptureError?) {
        if let error {
            // One that waits for its first sample can go on waiting.
            if let current, current.hasBegun || !current.held.isEmpty { mustChange(at: reached.values.max() ?? .zero, error) }
        } else {
            stop(at: reached.values.max(), nil)
        }
        // Nothing more comes for what is ending.
        for recording in ending { finish(recording) }
        ending = []
        (reached, formats, lastRoomCheck) = ([:], [:], .negativeInfinity)
        // What the delegate just started goes on with whatever comes next.
        if let current {
            current.held = []
            if current.ranges.isOpen { current.ranges = RecordedRanges(from: nil) }
        }
    }

    // MARK: Writing

    private var enabled: [CaptureConnection] { output.connections.filter(\.isEnabled) }

    /// The time all streams have come to. Nothing before it can be cut off any more.
    private var settled: MediaTime {
        guard let last = reached.values.max() else { return .zero }
        let times = enabled.map { reached[ObjectIdentifier($0)] ?? .negativeInfinity }
        return max(times.min() ?? last, last - Self.patience)
    }

    /// Writes what is settled, and finishes the files whose end is.
    private func advance() {
        let settled = settled
        for recording in ending { write(recording, until: .positiveInfinity) }
        for recording in ending where recording.ranges.end.map({ $0 <= settled }) ?? true { finish(recording) }
        ending.removeAll { $0.ranges.end.map { $0 <= settled } ?? true }
        if let current { write(current, until: settled) }
    }

    private func write(_ recording: Recording, until time: MediaTime) {
        let ready = recording.held.filter { $0.sample.end <= time }
        guard !ready.isEmpty else { return }
        recording.held.removeAll { $0.sample.end <= time }
        for (sample, connection) in ready {
            do { try write(sample, connection, to: recording) } catch { return fail(recording, error) }
        }
    }

    private func write(_ sample: CaptureSample, _ connection: CaptureConnection, to recording: Recording) throws {
        let key = ObjectIdentifier(connection)
        switch sample.content {
        case .picture(let picture):
            guard let place = recording.ranges.place(ofPictureFrom: sample.time, to: sample.end) else { return }
            try begin(recording)
            try recording.file?.add(picture, from: key, at: place)
        case .sound(let sound):
            func frame(_ time: MediaTime) -> Int { min(max(Int(((time - sample.time).seconds * Double(sound.rate)).rounded()), 0), sound.frames) }
            for part in recording.ranges.parts(from: sample.time, to: sample.end) {
                let frames = frame(part.start)..<max(frame(part.end), frame(part.start))
                guard !frames.isEmpty else { continue }
                try begin(recording)
                try recording.file?.add(frames.count == sound.frames ? sound : sound.part(frames), from: key, at: part.place)
            }
        }
    }

    /// Makes the file, once there is something to put in it.
    private func begin(_ recording: Recording) throws {
        guard !recording.hasBegun else { return }
        recording.hasBegun = true
        recording.connections = enabled.filter { formats[ObjectIdentifier($0)] != nil }
        delegate?.recorder(willStart: recording.url, recording.connections)
        let (presets, size) = see { ($0.options, $0.maximumPicture) }
        recording.file = try RecordedFile(recording.url, streams: recording.connections.map {
            let key = ObjectIdentifier($0)
            return (key, formats[key]!, colors[key] ?? .sRGB, RecordingOptions(preset: presets[key], maximumSize: size))
        })
        delegate?.recorder(didStart: recording.url, recording.connections)
    }

    private func fail(_ recording: Recording, _ error: any Error) {
        let isFull = room(recording.url).map { $0 < Self.roomToLeave } ?? false
        let failure = isFull ? CaptureError(.diskFull, cause: error) : error as? CaptureError ?? CaptureError(.unknown, cause: error)
        (recording.held, recording.file, recording.error) = ([], nil, failure)
        if current === recording { mustChange(at: settled, failure) }
    }

    /// Completes a file on another thread, as an encoder may have much to catch up with.
    private func finish(_ recording: Recording) {
        let end = recording.ranges.length(at: reached.values.max() ?? .zero)
        let (url, connections, file) = (recording.url, recording.connections, recording.file)
        var error = recording.error
        DispatchQueue.global(qos: .userInitiated).async { [self, delegate] in
            var isWhole = false
            if let file {
                do {
                    try file.finish(at: end)
                    isWhole = true
                } catch let failure { error = CaptureError(.unknown, cause: failure) }
                see { if $0.file == nil { ($0.duration, $0.size) = (end, file.size) } }
            } else if error == nil {
                error = CaptureError(.noDataCaptured)
            }
            delegate?.recorder(didFinish: url, connections, because: error, isWhole: isWhole)
        }
    }

    static func roomOnDisk(_ url: URL) -> Int64? {
        let folder = url.deletingLastPathComponent().path
        return (try? FileManager.default.attributesOfFileSystem(forPath: folder)[.systemFreeSize] as? NSNumber)?.int64Value
    }
}
