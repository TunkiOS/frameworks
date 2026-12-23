#if canImport(Darwin)
import Darwin
#else
import Glibc
#endif

/// Plays a sound faster or slower, higher or lower.
struct SpeedChanger {
    private var stretcher: TimeStretcher?, resampler: Resampler, isEnded = false
    /// `speed` is how much of the sound goes by in a second. `pitch` is a ratio of frequencies: when it's nil they change with the speed.
    init(channels: Int, sampleRate: Double, speed: Double, pitch: Double?) {
        if let pitch { stretcher = TimeStretcher(channels: channels, rate: speed / pitch, sampleRate: sampleRate) }
        resampler = Resampler(channels: channels, step: pitch ?? speed)
    }
    /// The next frames, fewer when the source has nothing more. It gives at most what it's asked for.
    mutating func pull(_ frames: Int, _ source: (Int) -> [[Double]]) -> [[Double]] {
        var out = silence(resampler.channels, 0)
        while true {
            let more = resampler.pull(frames - (out.first?.count ?? 0))
            for channel in out.indices { out[channel] += more[channel] }
            let left = frames - (out.first?.count ?? 0)
            guard left > 0, !isEnded else { return out }
            if let piece = stretcher?.pull() {
                resampler.push(piece)
                continue
            }
            let samples = source(stretcher == nil ? max(1, resampler.shortage(for: left)) : 512), isEmpty = samples.first?.isEmpty ?? true
            if stretcher == nil {
                if isEmpty { resampler.end() } else { resampler.push(samples) }
                isEnded = isEmpty
            } else if !isEmpty {
                stretcher!.push(samples)
            } else {
                stretcher!.end()
                while let piece = stretcher!.pull() { resampler.push(piece) }
                resampler.end()
                isEnded = true
            }
        }
    }
    var isFinished: Bool { isEnded && resampler.isFinished }
}

/// Sounds that are played one after the other, with a volume, a side, and a speed.
public final class SoundQueue {
    /// A function that comes between the sounds and what is heard: it gets how many frames are wanted and where to have them from.
    public typealias Tap = (_ frames: Int, _ source: (Int) -> [[Double]]) -> [[Double]]
    private struct Piece {
        let token: Int, samples: [[Double]], start: Int?, changes: [(UInt32, Float)]
        var taken = 0, isBegun = false
        var left: Int { samples[0].count - taken }
    }
    /// What the parameters are called.
    public enum Parameter { public static let volume: UInt32 = 1, speed: UInt32 = 2, pitch: UInt32 = 3, rampTime: UInt32 = 4, pan: UInt32 = 13 }
    /// How a speed changes the sound.
    public enum SpeedMode: Sendable { case off, keepsPitch, changesPitch }
    /// The most frames that a tap is asked for.
    public static let slice = 512

    public let channels: Int, sampleRate: Double
    private var pieces: [Piece] = [], finished: [Int] = [], hasPlayed = false
    /// How many frames went by since the start.
    public private(set) var position = 0
    public private(set) var parameters: [UInt32: Float] = Dictionary(uniqueKeysWithValues: (1...14).map { ($0, [1, 2, 5, 9, 11, 14].contains($0) ? 1 : 0) })
    private var gains: [Double]?, changer: SpeedChanger?, changerKey: [Double] = []
    public var speedMode = SpeedMode.off, earlyTap: Tap?, lateTap: Tap?
    /// What was heard last, before the volume.
    public private(set) var lastSound: [[Double]]

    public init(channels: Int, sampleRate: Double) {
        (self.channels, self.sampleRate) = (channels, sampleRate)
        lastSound = silence(channels, 0)
    }

    public func setParameter(_ id: UInt32, _ value: Float) throws {
        guard parameters[id] != nil else { throw AudioError(-66682) }
        // Without the machinery for it, there is only one speed.
        guard id != Parameter.speed || speedMode != .off else { return }
        parameters[id] = value
    }

    /// Adds a sound and says when it starts: right after the last one, or at some later moment.
    public func add(_ samples: [[Double]], token: Int, start: Int? = nil, changes: [(UInt32, Float)] = []) -> Int {
        let end = pieces.reduce(position) { max($0, $1.isBegun ? 0 : $1.start ?? 0) + $1.left }
        pieces.append(Piece(token: token, samples: samples, start: start, changes: changes))
        return max(end, start ?? end)
    }
    public var isEmpty: Bool { pieces.isEmpty && (changer?.isFinished ?? true) }
    /// How many frames are there to be played, without the pauses between them.
    public var available: Int { pieces.reduce(0) { $0 + $1.left } }

    /// Forgets what wasn't played, and gives the tokens of it.
    public func removeAll(restarts: Bool = false) -> [Int] {
        defer { (pieces, finished, hasPlayed, changer, changerKey) = ([], [], false, nil, []) }
        if restarts { (position, gains) = (0, nil) }
        return finished + pieces.map(\.token)
    }
    /// The tokens of the sounds that were played to their end since this was asked last.
    public func takeFinished() -> [Int] {
        defer { finished = [] }
        return finished
    }

    /// The sounds themselves. It ends early when there are no more.
    private func source(_ frames: Int) -> [[Double]] {
        var out = silence(channels, 0), count = 0
        while count < frames, var piece = pieces.first {
            if !piece.isBegun {
                let gap = max(0, (piece.start ?? 0) - position)
                if gap > 0 {
                    let some = min(gap, frames - count)
                    for channel in 0..<channels { out[channel] += [Double](repeating: 0, count: some) }
                    (count, position) = (count + some, position + some)
                    continue
                }
                for change in piece.changes { try? setParameter(change.0, change.1) }
                piece.isBegun = true
            }
            let some = min(piece.left, frames - count)
            for channel in 0..<channels { out[channel] += piece.samples[channel][piece.taken..<piece.taken + some] }
            piece.taken += some
            (count, position) = (count + some, position + some)
            pieces[0] = piece
            if piece.left == 0 { finished.append(pieces.removeFirst().token) }
        }
        hasPlayed = hasPlayed || count > 0
        return out
    }
    /// How far it is to the next change of a parameter that comes with a sound.
    private var framesToChange: Int {
        var at = position
        for piece in pieces {
            if !piece.isBegun {
                at = max(at, piece.start ?? 0)
                if !piece.changes.isEmpty { return at - position }
            }
            at += piece.left
        }
        return .max
    }
    private func tapped(_ tap: Tap?, _ frames: Int, _ source: (Int) -> [[Double]]) -> [[Double]] {
        guard let tap else { return source(frames) }
        return tap(frames, source)
    }
    private func changed(_ frames: Int) -> [[Double]] {
        let early = { [self] (frames: Int) in tapped(earlyTap, frames, source) }
        let speed = max(1.0 / 32, min(32, Double(parameters[Parameter.speed]!))), pitch = pow(2, Double(parameters[Parameter.pitch]!) / 1200)
        guard speedMode != .off, speed != 1 || (pitch != 1 && speedMode == .keepsPitch) else {
            changer = nil
            return early(frames)
        }
        let key = [speed, pitch, speedMode == .keepsPitch ? 1 : 0]
        if changer == nil || changerKey != key || (changer!.isFinished && !pieces.isEmpty) {
            changer = SpeedChanger(channels: channels, sampleRate: sampleRate, speed: speed, pitch: speedMode == .keepsPitch ? pitch : nil)
            changerKey = key
        }
        return changer!.pull(frames, early)
    }

    /// The next frames. What is missing is silent if the sound goes on by itself, as a loudspeaker does; otherwise there are fewer.
    ///
    /// QUIRK: silence is given in any case as long as nothing was played. Seen in the size of what AudioQueueOfflineRender made, on macOS 27.0.
    /// Pinned by testOfflineQueue.
    public func render(_ frames: Int, isLive: Bool) -> [[Double]] {
        var out = silence(channels, 0), count = 0
        while count < frames, !isEmpty {
            // A change that comes with a sound counts from its first frame.
            let next = framesToChange, wanted = min(Self.slice, frames - count, next > 0 ? next : .max)
            if next == 0 {
                for change in pieces[0].changes { try? setParameter(change.0, change.1) }
                pieces[0].isBegun = true
            }
            let limit = speedMode == .off || changer == nil ? min(wanted, silenceAhead + available) : wanted
            let samples = tapped(lateTap, max(1, limit), changed)
            guard let made = samples.first?.count, made > 0 else { break }
            let loud = shape(samples)
            for channel in 0..<channels { out[channel] += loud[channel] }
            lastSound = samples
            count += made
        }
        guard isLive || !hasPlayed, count < frames else { return out }
        for channel in 0..<channels { out[channel] += [Double](repeating: 0, count: frames - count) }
        position += frames - count
        if count == 0 { lastSound = out }
        return out
    }
    /// The pauses that come before sounds that wait for their moment.
    private var silenceAhead: Int {
        var at = position, sum = 0
        for piece in pieces {
            if !piece.isBegun, let start = piece.start, start > at { (sum, at) = (sum + start - at, start) }
            at += piece.left
        }
        return sum
    }

    /// Applies the volume and the side.
    ///
    /// QUIRK: each channel's gain moves to where it should be by 40 in a second at most, and a side only makes the other one softer. Seen in
    /// what AudioQueueOfflineRender made of a steady sound, on macOS 27.0. Pinned by testOfflineQueue.
    private func shape(_ samples: [[Double]]) -> [[Double]] {
        let volume = Double(parameters[Parameter.volume]!), pan = Double(parameters[Parameter.pan]!), time = Double(parameters[Parameter.rampTime]!)
        let targets = (0..<channels).map { channel in channels == 2 ? volume * max(0, min(1, channel == 0 ? 1 - pan : 1 + pan)) : volume }
        var now = gains ?? targets
        let out = (0..<channels).map { channel in
            let step = min(40, time > 0 ? 1 / time : 40) / sampleRate, target = targets[channel]
            guard now[channel] != target else { return target == 1 ? samples[channel] : samples[channel].map { $0 * target } }
            return samples[channel].map { sample in
                defer { now[channel] = now[channel] < target ? min(target, now[channel] + step) : max(target, now[channel] - step) }
                return sample * now[channel]
            }
        }
        gains = now
        return out
    }
}
