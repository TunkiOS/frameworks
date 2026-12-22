import Foundation

/// How loud some samples are, in decibels below the loudest there can be. Silence is at -160.
public struct SoundLevel: Equatable, Sendable {
    public var average: Float = -160, peak: Float = -160
    public init() {}
    public init(_ samples: some Collection<Float>) {
        guard !samples.isEmpty else { return }
        var sum = 0.0, top: Float = 0
        for sample in samples {
            sum += Double(sample) * Double(sample)
            top = max(top, abs(sample))
        }
        average = Self.decibels((sum / Double(samples.count)).squareRoot())
        peak = Self.decibels(Double(top))
    }
    static func decibels(_ value: Double) -> Float { value > 1e-8 ? Float(20 * log10(value)) : -160 }
}

/// Plays one file: from any place, more than once, louder, softer, to a side, faster or slower.
public final class SoundPlayer {
    public let file: SoundFileReader
    private let lock = NSLock()
    private var position = 0, playing = false, loopsLeft = 0, startsIn = 0, stretcher: TimeStretcher?, resampler: Resampler?, heard: Planes = []
    private var settings = MixSettings(), ramp = GainRamp(), fade: (from: Float, to: Float, frames: Int, done: Int)?
    private var speed = 1.0, consumed = 0.0
    /// Called on the thread that renders, when the last pass is over: whether all of it could be read.
    public var finished: ((Bool) -> Void)?
    /// How often it starts again after the first time. Below zero there is no end.
    public var loops = 0 { didSet { lock.withLock { loopsLeft = loops } } }

    public init(_ file: SoundFileReader) { self.file = file }

    public var duration: Double { file.format.sampleRate > 0 ? Double(file.length) / file.format.sampleRate : 0 }
    public var isPlaying: Bool { lock.withLock { playing } }
    public var volume: Float {
        get { lock.withLock { settings.volume } }
        set { lock.withLock { (settings.volume, fade) = (newValue, nil) } }
    }
    public var pan: Float {
        get { lock.withLock { settings.pan } }
        set { lock.withLock { settings.pan = newValue } }
    }
    /// How fast it goes by, at the same pitch.
    public var rate: Double {
        get { lock.withLock { speed } }
        set { lock.withLock { speed = min(max(newValue, 0.5), 2) } }
    }
    /// Seconds from the start of the file, held to what there is of it.
    public var time: Double {
        get { lock.withLock { min(duration, (Double(position) - max(0, waiting)) / max(1, file.format.sampleRate)) } }
        set {
            lock.withLock {
                position = Int((min(max(newValue, 0), duration) * file.format.sampleRate).rounded())
                clear()
            }
        }
    }
    /// Frames that were read and not heard yet.
    private var waiting: Double { stretcher == nil ? 0 : Double(position) - consumed }
    private func clear() { (stretcher, resampler, consumed) = (nil, nil, Double(position)) }

    /// Goes on from where it is, or from the start after the end. It may wait for some seconds first.
    public func play(after delay: Double = 0, rate: Double) {
        lock.withLock {
            if position >= file.length { (position, loopsLeft) = (0, loops); clear() }
            (playing, startsIn) = (true, max(0, Int(delay * rate)))
        }
    }
    public func pause() { lock.withLock { playing = false } }
    /// Goes to another volume in some seconds.
    public func fade(to volume: Float, seconds: Double, rate: Double) {
        lock.withLock {
            guard seconds > 0 else { return (settings.volume, fade) = (volume, nil) }
            fade = (settings.volume, volume, max(1, Int(seconds * rate)), 0)
        }
    }

    /// The next frames of the file, over its end if it starts again.
    private func next(_ frames: Int) -> Planes {
        var out = silence(Int(file.format.channels), 0)
        while out[0].count < frames {
            if position >= file.length {
                guard loopsLeft != 0, file.length > 0 else { break }
                if loopsLeft > 0 { loopsLeft -= 1 }
                position = 0
            }
            guard let read = try? file.read(from: position, frames: frames - out[0].count).planes, let count = read.first?.count, count > 0 else {
                position = file.length
                break
            }
            for channel in out.indices { out[channel] += read[channel] }
            position += count
        }
        return out
    }

    public func render(_ frames: Int, shape: BusShape) -> Planes {
        lock.lock()
        var out = silence(shape.channels, frames)
        guard playing else {
            heard = []
            lock.unlock()
            return out
        }
        let wait = min(startsIn, frames), wanted = frames - wait, step = file.format.sampleRate / shape.rate
        startsIn -= wait
        var samples: Planes
        if speed == 1, step == 1, stretcher == nil, resampler == nil {
            samples = next(wanted)
        } else {
            if resampler == nil { resampler = Resampler(channels: Int(file.format.channels), step: step) }
            if speed != 1 || stretcher != nil {
                if stretcher == nil { stretcher = TimeStretcher(channels: Int(file.format.channels), rate: speed, sampleRate: file.format.sampleRate) }
                stretcher!.rate = speed
            }
            while resampler!.shortage(for: wanted) > 0 {
                let missing = resampler!.shortage(for: wanted)
                if stretcher == nil {
                    let read = next(missing)
                    if read[0].isEmpty { resampler!.end() } else { resampler!.push(read.precise) }
                } else if let piece = stretcher!.pull() {
                    resampler!.push(piece.precise)
                    consumed += Double(piece[0].count) * speed
                } else {
                    let read = next(512)
                    if read[0].isEmpty {
                        stretcher!.end()
                        if let piece = stretcher!.pull() { resampler!.push(piece.precise) } else { resampler!.end() }
                    } else {
                        stretcher!.push(read)
                    }
                }
            }
            samples = resampler!.pull(wanted).planes
        }
        let count = samples.first?.count ?? 0
        heard = samples
        if wait > 0 { samples = samples.map { [Float](repeating: 0, count: wait) + $0 } }
        if var fade {
            fade.done += frames
            settings.volume = fade.done >= fade.frames ? fade.to : fade.from + (fade.to - fade.from) * Float(fade.done) / Float(fade.frames)
            self.fade = fade.done >= fade.frames ? nil : fade
        }
        ramp.mix(samples, into: &out, gains: settings.gains(from: samples.count, to: shape.channels), rate: shape.rate)
        var end: ((Bool) -> Void)?
        if count < wanted {
            playing = false
            (position, loopsLeft) = (0, loops)
            clear()
            end = finished
        }
        lock.unlock()
        end?(true)
        return out
    }

    /// How loud each channel of the last block was.
    public var levels: [SoundLevel] {
        lock.withLock { (0..<Int(file.format.channels)).map { $0 < heard.count ? SoundLevel(heard[$0]) : SoundLevel() } }
    }
}

/// Renders in time with the clock on the wall, for a machine with nothing to hear it with.
public final class SilentOutput: @unchecked Sendable {
    private let timer: any DispatchSourceTimer
    private var done = 0
    private let started = DispatchTime.now()

    public init(rate: Double, frames: Int = 512, render: @escaping (Int) -> Void) {
        timer = DispatchSource.makeTimerSource(queue: DispatchQueue(label: "avfaudio.silence", qos: .userInteractive))
        let period = Double(frames) / rate
        timer.schedule(deadline: .now(), repeating: period, leeway: .milliseconds(1))
        timer.setEventHandler { [weak self] in
            guard let self else { return }
            let due = Int(Double(DispatchTime.now().uptimeNanoseconds - started.uptimeNanoseconds) / 1e9 * rate) / frames + 1
            // After a pause of the whole machine it doesn't make up for all of it.
            if due - done > 32 { done = due - 1 }
            while done < due {
                render(frames)
                done += 1
            }
        }
        timer.resume()
    }
    public func stop() { timer.cancel() }
    deinit { timer.cancel() }
}
