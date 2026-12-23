import AudioCodec
import MediaCore
import MediaFiles
import MediaPlayback
import PixelBuffers
import VideoCodec

/// Sound that waits to be heard, at the rate and with the channels of a device that takes it at its own pace.
public final class SoundQueue: AudioOutput, @unchecked Sendable {
    private let lock = MovieLock()
    public let rate: Double, channels: Int
    private var samples: [Float] = [], taken = 0
    private var converter: SampleRateConverter?, given = 0
    private var level = 1.0, pauses = true

    public init(rate: Double, channels: Int) { (self.rate, self.channels) = (rate, channels) }

    public func open(_ format: AudioFormat) throws {
        try lock.hold {
            (samples, taken, given) = ([], 0, format.channelCount)
            converter = format.sampleRate == rate ? nil : try SampleRateConverter(channelCount: channels, inputRate: format.sampleRate, outputRate: rate, startsAtOnce: true)
        }
    }
    public func enqueue(_ pcm: SampleBuffer) throws {
        guard let data = pcm.data, given > 0 else { return }
        try enqueue(data.withUnsafeBytes { Array($0.bindMemory(to: Float.self)) })
    }
    /// Adds samples of the format it was opened with, one channel after another in each frame.
    public func enqueue(_ added: [Float]) throws {
        try lock.hold {
            let fitted = SoundQueue.fitted(added, from: given, to: channels)
            samples += try converter?.convert(fitted) ?? fitted
        }
    }
    /// One channel goes to all of them, and all go to one.
    static func fitted(_ samples: [Float], from given: Int, to channels: Int) -> [Float] {
        guard given != channels, given > 0 else { return samples }
        let frames = samples.count / given
        var made = [Float](repeating: 0, count: frames * channels)
        for frame in 0..<frames {
            for channel in 0..<channels {
                if channels == 1 {
                    made[frame] = (0..<given).reduce(0) { $0 + samples[frame * given + $1] } / Float(given)
                } else if given == 1 || channel < given {
                    made[frame * channels + channel] = samples[frame * given + (given == 1 ? 0 : channel)]
                }
            }
        }
        return made
    }
    public var queuedDuration: MediaTime {
        lock.hold { MediaTime(value: Int64((samples.count - taken) / channels), timescale: Int32(rate)) }
    }
    public var isPaused: Bool {
        get { lock.hold { pauses } }
        set { lock.hold { pauses = newValue } }
    }
    public var gain: Double {
        get { lock.hold { level } }
        set { lock.hold { level = newValue } }
    }
    /// What the gain is multiplied by: the volume of a player and of its audio mix at the time.
    public var volume: Float {
        get { lock.hold { factor } }
        set { lock.hold { factor = newValue } }
    }
    private var factor: Float = 1
    public func flush() {
        lock.hold {
            (samples, taken) = ([], 0)
            try? converter?.reset()
        }
    }
    /// The next frames, one array for each channel. What isn't there is silent.
    public func take(_ frames: Int) -> [[Float]] {
        lock.hold {
            var planes = [[Float]](repeating: [Float](repeating: 0, count: frames), count: channels)
            guard !pauses else { return planes }
            let count = min(frames, (samples.count - taken) / channels), gain = Float(level) * factor
            for channel in 0..<channels {
                for frame in 0..<count { planes[channel][frame] = samples[taken + frame * channels + channel] * gain }
            }
            taken += count * channels
            if taken > 65536 {
                samples.removeFirst(taken)
                taken = 0
            }
            return planes
        }
    }
}

/// Plays a movie or a composition between two times of it. Calls may come from any thread, and take turns.
public final class Playback: @unchecked Sendable {
    /// What playing came to.
    public enum Event: Equatable, Sendable { case none, picture, ended, failed }

    private let lock = MovieLock()
    private let player: Player
    private let queue: SoundQueue?
    private var shown: MediaTime?
    private var hasEnded = false
    /// Where it stops, forward and backward. Invalid for the ends of the movie.
    private var stops: (forward: MediaTime, backward: MediaTime) = (.invalid, .invalid)
    private var ramps = VolumeRamps(), level: Float = 1
    public let duration: MediaTime

    /// Plays all of a movie, with one of its tracks of sound, or none for an empty number.
    public init(_ movie: MovieContents, sound: Int?, to queue: SoundQueue?) throws {
        quietCodecs()
        let stream = sound.flatMap { movie.track($0)?.stream }
        player = try Player(source: movie.source, audioOutput: queue, options: .init(sound: stream.map { .track($0) } ?? .none))
        (self.queue, duration) = (queue, movie.duration)
    }
    public init(_ timeline: MediaTimeline, to queue: SoundQueue?) throws {
        quietCodecs()
        player = try Player(timeline: timeline, audioOutput: queue)
        (self.queue, duration) = (queue, timeline.duration)
    }

    public var currentTime: MediaTime {
        lock.hold {
            let time = player.currentTime
            let end = stops.forward.isNumeric ? min(stops.forward, duration) : duration
            return end.isNumeric ? min(time, max(end, .zero)) : time
        }
    }
    /// The picture that is showing.
    public var picture: PixelBuffer? { lock.hold { player.picture?.image as? PixelBuffer } }
    public var pictureTime: MediaTime? { lock.hold { player.picture?.presentationTime } }

    public func setStops(forward: MediaTime, backward: MediaTime) { lock.hold { stops = (forward, backward) } }
    /// How loud the sound is: the volume of whoever plays it, and that of an audio mix as time goes on.
    public func setVolume(_ volume: Float, ramps: VolumeRamps) {
        lock.hold {
            (level, self.ramps) = (volume, ramps)
            applyVolume()
        }
    }
    private func applyVolume() { queue?.volume = level * (ramps.ramps.isEmpty ? 1 : ramps.volume(at: player.currentTime)) }

    public func setKeepsPitch(_ keeps: Bool) { lock.hold { try? player.setPreservesPitch(keeps) } }

    /// Plays at a rate, or holds for zero. It plays from where it is, and stops at once where there is no more in that direction.
    public func play(rate: Double) {
        lock.hold {
            guard rate != 0 else { return player.pause() }
            hasEnded = false
            try? player.setRate(rate)
            // At its end the engine would begin again, which is for whoever plays it to say.
            if player.state == .ended, !player.hasMoreToPlay { return }
            player.play()
        }
    }
    public func seek(to time: MediaTime, toleranceBefore: MediaTime) {
        lock.hold {
            let isPlaying = player.state == .playing
            player.seek(to: min(max(time, .zero), duration.isNumeric ? duration : time), toleranceBefore: toleranceBefore)
            (hasEnded, shown) = (false, nil)
            if isPlaying { player.play() }
        }
    }
    /// Goes on with the work: reads, decodes and gives sound to the device. It is to be called for every picture that may be drawn.
    public func update() -> Event {
        lock.hold {
            let isPlaying = player.state == .playing || player.state == .ended && !hasEnded
            let picture: SampleBuffer?
            do { picture = try player.update() } catch { return .failed }
            applyVolume()
            let time = player.currentTime
            if isPlaying, !hasEnded {
                let stopped = player.rate >= 0 ? stops.forward.isNumeric && time >= stops.forward : stops.backward.isNumeric && time <= stops.backward
                if stopped || player.state == .ended {
                    if stopped {
                        player.pause()
                        player.seek(to: player.rate >= 0 ? stops.forward : stops.backward)
                    }
                    hasEnded = true
                    return .ended
                }
            }
            guard let start = picture?.presentationTime, start != shown else { return .none }
            shown = start
            return .picture
        }
    }
}

/// The pictures of a movie at any times, for whoever asks for them.
public final class PictureFinder: @unchecked Sendable {
    private let lock = MovieLock()
    private let reader: TimelineReader
    private var converters: [String: PixelConverter] = [:]
    public let duration: MediaTime

    public init(_ timeline: MediaTimeline) throws {
        quietCodecs()
        reader = try TimelineReader(timeline)
        duration = timeline.duration
    }
    public var hasPictures: Bool { reader.timeline.tracks.contains { $0.isEnabled && $0.mediaType == .video } }

    /// The picture at a time, in a kind of pixels and a size, with when it starts and how long it shows.
    public func picture(at time: MediaTime, format: PixelFormat, size: (width: Int, height: Int)? = nil) throws -> (picture: PixelBuffer, start: MediaTime, duration: MediaTime)? {
        try lock.hold {
            guard let sample = try reader.picture(at: time), let picture = sample.image as? PixelBuffer else { return nil }
            let name = "\(format.name) \(size?.width ?? 0) \(size?.height ?? 0)"
            let converter = try converters[name] ?? PixelConverter(to: format, width: size?.width, height: size?.height)
            converters[name] = converter
            return (try converter.convert(picture), sample.presentationTime, sample.duration)
        }
    }
    public func nextTime(after time: MediaTime) -> MediaTime? { lock.hold { try? reader.pictureTime(after: time) } }
    /// The time of the picture some places before or after a time.
    public func time(_ count: Int, picturesFrom time: MediaTime) -> MediaTime {
        lock.hold {
            var time = time
            for _ in 0..<min(abs(count), 10_000) {
                let next = count > 0 ? try? reader.pictureTime(after: time) : try? reader.pictureTime(before: time)
                guard let next = next ?? nil else { return count > 0 ? duration : .zero }
                time = next
            }
            return time
        }
    }
}
