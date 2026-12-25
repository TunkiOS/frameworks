/// What a program sets on a source.
public struct SourceSettings: Equatable, Sendable {
    public var gain: Float = 1, minGain: Float = 0, maxGain: Float = 1, pitch: Float = 1
    public var referenceDistance: Float = 1, maxDistance: Float = 1000, rolloff: Float = 1
    public var innerAngle: Float = 360, outerAngle: Float = 360, outerGain: Float = 0
    public var position = Vector.zero, velocity = Vector.zero, direction = Vector.zero
    /// Whether the position is measured from the listener.
    public var isRelative = false

    public init() {}
}

@frozen public enum SourceState: Int32, Sendable { case initial = 0x1011, playing, paused, stopped }

@frozen public enum SourceKind: Int32, Sendable { case single = 0x1028, queue = 0x1029, undetermined = 0x1030 }

/// Something that plays buffers.
public final class Source {
    public typealias Entry = (name: UInt32, sound: Sound)

    public var settings = SourceSettings()
    public private(set) var state = SourceState.initial
    public private(set) var kind = SourceKind.undetermined
    public private(set) var queue: [Entry] = []
    public var isLooping = false
    /// The entry of the queue that plays, and the frame in it.
    private var current = 0
    private var frame = 0.0
    /// The loudness that the last stretch of sound ended with.
    private var lastGains: (left: Float, right: Float)?
    /// How often something happened that a program can ask to be told of.
    public private(set) var stateChanges = 0, finishedBuffers = 0, loops = 0

    public init() {}

    private func change(to new: SourceState) {
        if state != new { stateChanges += 1 }
        state = new
    }

    /// How many buffers at the start of the queue have been played.
    public var processed: Int { state == .stopped ? queue.count : isLooping ? 0 : current }

    // MARK: Buffers

    /// Plays one buffer from now on, or none.
    public func setBuffer(_ entry: Entry?) throws(SoundError) {
        guard state != .playing, state != .paused else { throw .invalidOperation }
        queue = entry.map { [$0] } ?? []
        kind = entry == nil ? .undetermined : .single
        (current, frame) = (0, 0)
    }

    /// Adds buffers to play after the others. On a stopped source they count as played, as the others do.
    public func enqueue(_ entries: [Entry]) throws(SoundError) {
        guard kind != .single else { throw .invalidOperation }
        guard !entries.isEmpty else { return }
        queue += entries
        kind = .queue
    }

    /// Takes played buffers off the start of the queue, and gives their names.
    ///
    /// QUIRK: a source that has not been started gives up buffers that were never played. Observed on macOS 27.0 with
    /// alSourceUnqueueBuffers; pinned by "an unstarted source gives its buffers up".
    public func dequeue(_ count: Int) throws(SoundError) -> [UInt32] {
        guard count >= 0, count <= (state == .initial ? queue.count : processed) else { throw .invalidValue }
        guard kind != .single || count == 0 else { throw .invalidOperation }
        let names = queue.prefix(count).map(\.name)
        queue.removeFirst(count)
        current = max(0, current - count)
        if queue.isEmpty { (current, frame) = (0, 0) }
        return names
    }

    // MARK: Playing

    /// Starts from the beginning, or goes on after a pause. An offset set before the start is where it starts.
    /// Without buffers nothing happens.
    public func play() {
        guard !queue.isEmpty else { return }
        if state == .playing || state == .stopped { (current, frame) = (0, 0) }
        if state != .paused { lastGains = nil }
        change(to: .playing)
    }

    public func pause() {
        if state == .playing { change(to: .paused) }
    }

    /// Ends playing. A source that was never started stays that way.
    public func stop() {
        if state != .initial { change(to: .stopped) }
    }

    /// Goes back to before the start.
    public func rewind() {
        change(to: .initial)
        (current, frame) = (0, 0)
    }

    // MARK: Offsets

    /// What an offset into the queue is counted in.
    @frozen public enum OffsetUnit: Sendable { case seconds, frames, bytes }

    private func length(_ sound: Sound, _ unit: OffsetUnit) -> Double {
        switch unit {
        case .seconds: sound.rate > 0 ? Double(sound.frameCount) / Double(sound.rate) : 0
        case .frames: Double(sound.frameCount)
        case .bytes: Double(sound.frameCount * sound.format.frameSize)
        }
    }

    /// How far into the queue the source is.
    public func offset(in unit: OffsetUnit) -> Double {
        let before = queue.prefix(current).reduce(0) { $0 + length($1.sound, unit) }
        guard current < queue.count else { return before }
        let sound = queue[current].sound
        let whole = unit == .seconds ? frame : frame.rounded(.down)
        return sound.frameCount == 0 ? before : before + length(sound, unit) * whole / Double(sound.frameCount)
    }

    /// Goes to a place in the queue. A stopped source is then as before its start, and starts there.
    public func setOffset(_ offset: Double, in unit: OffsetUnit) throws(SoundError) {
        guard offset >= 0 else { throw .invalidValue }
        var rest = offset
        for (index, entry) in queue.enumerated() {
            let length = length(entry.sound, unit)
            if rest < length {
                let place = rest / length * Double(entry.sound.frameCount)
                (current, frame) = (index, unit == .seconds ? place : (place + 1e-9).rounded(.down))
                if state == .stopped { change(to: .initial) }
                return
            }
            rest -= length
        }
        throw .invalidValue
    }

    // MARK: Mixing

    /// Goes on to the next buffer, and says whether there is one.
    private func advance() -> Bool {
        finishedBuffers += 1
        current += 1
        frame = 0
        if current < queue.count { return true }
        guard isLooping, queue.contains(where: { $0.sound.frameCount > 0 && $0.sound.rate > 0 }) else {
            change(to: .stopped)
            return false
        }
        loops += 1
        current = 0
        return true
    }

    /// The first sample of what plays after the current buffer.
    private func following(_ channel: Int) -> Float {
        let next = current + 1 < queue.count ? queue[current + 1] : isLooping ? queue[0] : nil
        guard let sound = next?.sound, sound.frameCount > 0 else { return 0 }
        return sound.samples[min(channel, sound.format.channels - 1)]
    }

    /// Adds the source's next stretch of sound to frames of a left and a right sample.
    func mix(into output: UnsafeMutableBufferPointer<Float>, rate: Double, space: Space) {
        guard state == .playing else { return }
        let placed = space.gains(settings), shift = Double(space.dopplerShift(settings) * settings.pitch)
        let plain = min(max(settings.gain, settings.minGain), settings.maxGain) * space.listener.gain
        let count = output.count / 2
        var gains = lastGains
        var index = 0
        while index < count, current < queue.count {
            let sound = queue[current].sound
            guard frame < Double(sound.frameCount), sound.rate > 0 else {
                let excess = max(0, frame - Double(sound.frameCount))
                if !advance() { break }
                frame = excess
                continue
            }
            // Sound of two channels has its place in it already: only its loudness is set.
            let isStereo = sound.format.channels == 2
            let target = isStereo ? (left: plain, right: plain) : placed
            var level = gains ?? target
            let step = (left: (target.left - level.left) / Float(count), right: (target.right - level.right) / Float(count))
            let increment = Double(sound.rate) * shift / rate
            while index < count, frame < Double(sound.frameCount) {
                let whole = Int(frame), part = Float(frame - Double(whole))
                func sample(_ channel: Int) -> Float {
                    let here = sound.samples[whole * sound.format.channels + channel]
                    let next = whole + 1 < sound.frameCount
                        ? sound.samples[(whole + 1) * sound.format.channels + channel] : following(channel)
                    return here + (next - here) * part
                }
                level.left += step.left
                level.right += step.right
                let left = sample(0)
                output[index * 2] += left * level.left
                output[index * 2 + 1] += (isStereo ? sample(1) : left) * level.right
                frame += increment
                index += 1
            }
            gains = level
        }
        // A buffer that ended exactly here is finished now, not when more sound is asked for.
        if state == .playing, current < queue.count, frame >= Double(queue[current].sound.frameCount) {
            let excess = frame - Double(queue[current].sound.frameCount)
            if advance() { frame = excess }
        }
        lastGains = gains
    }
}
