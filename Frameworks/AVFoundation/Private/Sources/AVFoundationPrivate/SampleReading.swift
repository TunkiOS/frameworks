import MediaCore
import MediaFiles
import MediaPlayback
import PixelBuffers
import VideoCodec

/// Gives samples of a movie or a composition one after another.
public protocol SampleSource: AnyObject {
    /// Nil at the end.
    func next() throws -> SampleBuffer?
}

/// The coded samples of a file's track that a range needs, in the order they are decoded.
public final class CodedSamples: SampleSource {
    private let reader: MediaReader, stream: Int, range: MediaTimeRange
    private var last: MediaTime?

    public init(_ movie: MovieContents, track id: Int, range: MediaTimeRange) throws {
        guard let track = movie.track(id) else { throw MovieFault.damaged }
        quietCodecs()
        reader = try MediaReader(source: movie.source)
        try reader.select(tracks: [track.stream])
        (stream, self.range) = (track.stream, range)
        if range.start > .zero { try reader.seek(to: range.start) }
    }
    public func next() throws -> SampleBuffer? {
        while let (track, sample) = try reader.nextSample() {
            guard track == stream else { continue }
            let start = sample.presentationTime, length = sample.duration.isNumeric ? sample.duration : .zero
            // Pictures may come out of order, so one past the end isn't the last until its decoding is due after the end too.
            if start >= range.end {
                if sample.timing.effectiveDecodeTime >= range.end { return nil }
                continue
            }
            // Sound that ends before the range isn't needed, and pictures may be needed by later ones.
            if case .video? = sample.format {} else if start + length <= range.start, start < range.start { continue }
            return sample
        }
        return nil
    }
}

/// The coded samples of a composition's track: those of each segment, moved to where the segment is.
public final class ComposedSamples: SampleSource {
    private var segments: [(movie: MovieContents, segment: EditSegment)]
    private var current: (samples: CodedSamples, segment: EditSegment)?
    private let range: MediaTimeRange

    public init(_ segments: [(movie: MovieContents, segment: EditSegment)], range: MediaTimeRange) {
        (self.segments, self.range) = (segments.filter { $0.segment.target.start < range.end && $0.segment.target.end > range.start }, range)
    }
    public func next() throws -> SampleBuffer? {
        while true {
            if current == nil {
                guard !segments.isEmpty else { return nil }
                let (movie, segment) = segments.removeFirst()
                guard let media = segment.media else { continue }
                current = (try CodedSamples(movie, track: media.track, range: segment.source), segment)
            }
            guard let (samples, segment) = current, var sample = try samples.next() else {
                current = nil
                continue
            }
            let rate = segment.target.duration.seconds / segment.source.duration.seconds
            func moved(_ time: MediaTime) -> MediaTime {
                guard time.isNumeric else { return time }
                let into = time - segment.source.start
                return segment.target.start + (rate == 1 ? into : MediaTime(seconds: into.seconds * rate, timescale: 1_000_000_000))
            }
            let length = sample.timing.duration
            sample.timing = SampleTiming(presentationTime: moved(sample.timing.presentationTime), decodeTime: moved(sample.timing.decodeTime),
                                         duration: rate == 1 || !length.isNumeric ? length : MediaTime(seconds: length.seconds * rate, timescale: 1_000_000_000))
            return sample
        }
    }
}

/// The pictures of a timeline's track, decoded, in the kind of pixels and the size asked for.
public final class Pictures: SampleSource {
    private let reader: TimelineReader, track: Int?, range: MediaTimeRange, converter: PixelConverter?
    private var time: MediaTime?

    public init(_ timeline: MediaTimeline, track: Int?, range: MediaTimeRange, format: PixelFormat?, size: (width: Int, height: Int)?) throws {
        quietCodecs()
        reader = try TimelineReader(timeline)
        (self.track, self.range) = (track, range)
        converter = try format.map { try PixelConverter(to: $0, width: size?.width, height: size?.height) }
        time = max(range.start, .zero)
    }
    public func next() throws -> SampleBuffer? {
        while let now = time, now < range.end {
            time = try reader.pictureTime(after: now, track: track)
            guard var sample = try reader.picture(at: now, track: track) else { continue }
            if let picture = sample.image as? PixelBuffer, let converter { sample.content = .image(try converter.convert(picture)) }
            // The first one was showing before the range began.
            if sample.presentationTime < now { sample.timing.presentationTime = now }
            return sample
        }
        return nil
    }
}

/// The sound of some tracks of a timeline, mixed, as samples of the kind asked for.
public final class Sounds: SampleSource {
    /// How many frames are given at a time.
    public static let frameCount = 8192
    public let rate: Double, channels: Int, layout: PCMLayout
    private let reader: TimelineReader, tracks: [(id: Int, volume: VolumeRamps)], end: Int64, format: FormatDescription
    private var frame: Int64

    /// The rate and the channels are the first track's where none are asked for.
    public init(_ timeline: MediaTimeline, tracks: [(id: Int, volume: VolumeRamps)], range: MediaTimeRange, rate: Double?, channels: Int?, layout: PCMLayout) throws {
        quietCodecs()
        reader = try TimelineReader(timeline, options: .init(sampleRate: rate, channelLayout: channels.map { .standard(channelCount: $0) }))
        guard let sound = reader.audioFormat else { throw MovieFault.damaged }
        (self.tracks, self.layout) = (tracks, layout)
        self.rate = rate ?? sound.sampleRate
        self.channels = channels ?? sound.channelCount
        format = .audio(.linearPCM(sampleRate: self.rate, channelLayout: .standard(channelCount: self.channels), layout: layout))
        let length = tracks.compactMap { timeline[track: $0.id]?.duration }.max() ?? .zero
        frame = Int64((max(range.start, .zero).seconds * self.rate).rounded())
        end = Int64((min(range.end, length).seconds * self.rate).rounded())
    }
    /// The next samples as floating-point numbers, one channel after another in each frame.
    public func nextFloats() throws -> (frame: Int64, samples: [Float])? {
        let count = Int(min(Int64(Sounds.frameCount), end - frame))
        guard count > 0 else { return nil }
        let start = frame
        frame += Int64(count)
        var mixed = [Float](repeating: 0, count: count * channels)
        let time = MediaTime(value: start, timescale: Int32(rate))
        for (id, ramps) in tracks {
            guard let data = try reader.sound(from: time, frameCount: count, track: id)?.data else { continue }
            data.withUnsafeBytes { bytes in
                let samples = bytes.bindMemory(to: Float.self)
                if ramps.ramps.isEmpty {
                    for index in 0..<min(samples.count, mixed.count) { mixed[index] += samples[index] }
                } else {
                    for index in 0..<min(samples.count, mixed.count) / channels {
                        let volume = ramps.volume(at: MediaTime(value: start + Int64(index), timescale: Int32(rate)))
                        for channel in 0..<channels { mixed[index * channels + channel] += samples[index * channels + channel] * volume }
                    }
                }
            }
        }
        return (start, mixed)
    }
    public func next() throws -> SampleBuffer? {
        guard let (start, samples) = try nextFloats() else { return nil }
        let count = samples.count / channels, scale = Int32(rate)
        return SampleBuffer(content: .data(BlockBuffer(bytes: packed(samples, channels: channels, as: layout))), format: format,
                            timing: SampleTiming(presentationTime: MediaTime(value: start, timescale: scale), duration: MediaTime(value: 1, timescale: scale)),
                            sampleCount: count, sampleSizes: [layout.bytesPerSample * channels], flags: .sync)
    }
}

/// Floating-point samples as the bytes of another kind of sample.
public func packed(_ samples: [Float], channels: Int, as layout: PCMLayout) -> [UInt8] {
    let size = layout.bytesPerSample, frames = channels > 0 ? samples.count / channels : 0
    var bytes = [UInt8](repeating: 0, count: samples.count * size)
    bytes.withUnsafeMutableBytes { bytes in
        for index in samples.indices {
            let place = layout.isInterleaved ? index : (index % channels) * frames + index / channels
            let sample = samples[index]
            var pattern: UInt64
            switch layout.sampleType {
            case .float: pattern = size == 8 ? Double(sample).bitPattern : UInt64(sample.bitPattern)
            case .signedInteger, .unsignedInteger:
                let scale = Double(UInt64(1) << (layout.bitsPerSample - 1))
                let value = Int64(min(max((Double(sample) * scale).rounded(), -scale), scale - 1))
                pattern = UInt64(bitPattern: layout.sampleType == .unsignedInteger ? value + Int64(scale) : value)
            }
            if layout.isBigEndian { pattern = pattern.byteSwapped >> UInt64(64 - size * 8) }
            for byte in 0..<size {
                bytes[place * size + byte] = UInt8(truncatingIfNeeded: pattern)
                pattern >>= 8
            }
        }
    }
    return bytes
}
/// The bytes of samples of any kind as floating-point samples, one channel after another in each frame.
public func unpacked(_ bytes: UnsafeRawBufferPointer, channels: Int, as layout: PCMLayout) -> [Float] {
    let size = layout.bytesPerSample, count = size > 0 ? bytes.count / size : 0
    let frames = channels > 0 ? count / channels : 0
    return (0..<frames * channels).map { index in
        let place = layout.isInterleaved ? index : (index % channels) * frames + index / channels
        var pattern: UInt64 = 0
        for byte in 0..<size {
            pattern |= UInt64(bytes[place * size + byte]) << UInt64(8 * (layout.isBigEndian ? size - 1 - byte : byte))
        }
        switch layout.sampleType {
        case .float: return size == 8 ? Float(Double(bitPattern: pattern)) : Float(bitPattern: UInt32(truncatingIfNeeded: pattern))
        case .signedInteger:
            let shift = UInt64(64 - size * 8)
            return Float(Double(Int64(bitPattern: pattern << shift) >> Int64(shift)) / Double(UInt64(1) << (layout.bitsPerSample - 1)))
        case .unsignedInteger:
            let half = Double(UInt64(1) << (layout.bitsPerSample - 1))
            return Float((Double(pattern) - half) / half)
        }
    }
}
