import AudioCodec
import MediaCore
import MediaFiles
import PixelBuffers
import VideoCodec

/// Sound that is heard by a clock: samples of any kind with their times, at the rate and with the channels of a device.
public final class TimedSound: @unchecked Sendable {
    private let lock = MovieLock()
    public let rate: Double, channels: Int
    /// Where a stretch of sound starts, in frames of the device, and its samples, one channel after another in each frame.
    private var stretches: [(start: Double, samples: [Float])] = []
    private var decoder: AudioDecoder?, converter: SampleRateConverter?, given: AudioFormat?
    private var loudness: Float = 1
    /// Where the frames that were taken last end, and how fast they went. Nil when nothing was heard before.
    private var heard: (end: Double, speed: Double)?
    /// How far, in seconds, a device that asks early or late may be from the clock before the sound jumps to it.
    private static let slack = 0.05

    public init(rate: Double, channels: Int) { (self.rate, self.channels) = (rate, channels) }

    public var volume: Float {
        get { lock.hold { loudness } }
        set { lock.hold { loudness = newValue } }
    }
    /// Adds samples, which are decoded if they need to be.
    public func enqueue(_ sample: SampleBuffer) throws {
        guard case .audio(let format)? = sample.format else { throw MediaFilesError.unsupportedFormat("sound") }
        try lock.hold {
            if given != format {
                decoder = format.pcm == nil ? try AudioDecoder(format: format) : nil
                converter = format.sampleRate == rate ? nil : try SampleRateConverter(channelCount: channels, inputRate: format.sampleRate, outputRate: rate, startsAtOnce: true)
                given = format
            }
            for plain in try decoder?.decode(sample) ?? [sample] {
                guard case .audio(let format)? = plain.format, let layout = format.pcm, let data = plain.data else { continue }
                let samples = data.withUnsafeBytes { unpacked($0, channels: format.channelCount, as: layout) }
                let fitted = SoundQueue.fitted(samples, from: format.channelCount, to: channels)
                var start = plain.presentationTime.seconds * rate
                // What follows without a gap goes on exactly where the one before ended, whatever the times were rounded to.
                if let last = stretches.last {
                    let end = last.start + Double(last.samples.count / channels)
                    if abs(end - start) < rate / 200 { start = end }
                }
                stretches.append((start, try converter?.convert(fitted) ?? fitted))
            }
        }
    }
    public func flush() {
        lock.hold {
            stretches = []
            heard = nil
            decoder?.reset()
            try? converter?.reset()
        }
    }
    /// Drops what comes at a time and after it.
    public func flush(from time: MediaTime) {
        lock.hold {
            let place = time.seconds * rate
            stretches = stretches.compactMap { start, samples in
                guard start < place else { return nil }
                return (start, Array(samples.prefix(Int((place - start).rounded(.up)) * channels)))
            }
        }
    }
    /// How long the sound after a time is.
    public func length(after time: MediaTime) -> Double {
        lock.hold {
            guard let last = stretches.last else { return 0 }
            return max(0, (last.start + Double(last.samples.count / channels)) / rate - max(time.seconds, 0))
        }
    }
    /// The next frames from a time on, one array for each channel. At another rate the pitch goes with it. What isn't there is silent, and what is over is dropped.
    /// A device doesn't ask at exact times: frames go on where the ones before ended, so that none are left out or heard twice, as long as that is near the time.
    public func take(_ frames: Int, at time: MediaTime, speed: Double) -> [[Float]] {
        lock.hold {
            var planes = [[Float]](repeating: [Float](repeating: 0, count: frames), count: channels)
            guard speed != 0, time.isNumeric else {
                heard = nil
                return planes
            }
            var start = time.seconds * rate
            if let heard, heard.speed == speed, abs(heard.end - start) < Self.slack * rate * abs(speed) { start = heard.end }
            heard = (start + Double(frames) * speed, speed)
            if speed > 0 { stretches.removeAll { $0.start + Double($0.samples.count / channels) < start - rate } }
            for (first, samples) in stretches {
                let count = samples.count / channels
                for frame in 0..<frames {
                    let place = start + Double(frame) * speed - first
                    guard place > -0.5, place < Double(count) - 0.5 else { continue }
                    let before = max(0, Int(place.rounded(.down))), after = min(before + 1, count - 1), part = Float(max(0, place - Double(before)))
                    for channel in 0..<channels {
                        let one = samples[before * channels + channel]
                        planes[channel][frame] = (one + (samples[after * channels + channel] - one) * part) * loudness
                    }
                }
            }
            return planes
        }
    }
}

/// Pictures that are shown by a clock: samples of any kind with their times.
public final class TimedPictures: @unchecked Sendable {
    private let lock = MovieLock()
    private var waiting: [(time: MediaTime, picture: PixelBuffer)] = []
    private var decoder: VideoDecoder?, given: VideoFormat?
    private var total = 0, late = 0

    public init() {}

    /// Adds a sample: coded, or a picture. One that is to be shown at once takes the place of all that wait.
    public func enqueue(_ sample: SampleBuffer, atOnce: Bool = false) throws {
        try lock.hold {
            var made: [(MediaTime, PixelBuffer)] = []
            if let picture = sample.image as? PixelBuffer { made = [(sample.presentationTime, picture)] } else {
                guard case .video(let format)? = sample.format else { throw MediaFilesError.unsupportedFormat("pictures") }
                if decoder == nil || given != format { (decoder, given) = (try VideoDecoder(format: format), format) }
                for picture in try decoder!.decode(sample) where !sample.flags.contains(.doNotDisplay) {
                    if let image = picture.image as? PixelBuffer { made.append((picture.presentationTime, image)) }
                }
                if atOnce, made.isEmpty { made = try decoder!.finish().compactMap { found in (found.image as? PixelBuffer).map { (found.presentationTime, $0) } } }
            }
            total += made.count
            if atOnce, let last = made.last {
                waiting = [(.invalid, last.1)]
                return
            }
            waiting += made
            waiting.sort { $0.time.isNumeric && $1.time.isNumeric && $0.time < $1.time }
        }
    }
    public var count: Int { lock.hold { waiting.count } }
    public func flush() {
        lock.hold {
            waiting = []
            decoder?.reset()
        }
    }
    /// The picture to show from a time on, if there is a new one. Those before it are late, and dropped.
    public func picture(at time: MediaTime) -> PixelBuffer? {
        lock.hold {
            guard let index = waiting.lastIndex(where: { !$0.time.isNumeric || time.isNumeric && $0.time <= time }) else { return nil }
            let picture = waiting[index].picture
            late += index
            waiting.removeFirst(index + 1)
            return picture
        }
    }
    /// How many pictures there were, and how many were too late to be shown.
    public var numbers: (total: Int, late: Int) { lock.hold { (total, late) } }
}
