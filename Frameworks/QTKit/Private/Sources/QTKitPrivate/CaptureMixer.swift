import AudioCodec
import Foundation
import MediaCore

/// Mixes the sound of several devices into one stream, at the rate and with the channels of
/// the first.
///
/// What each gives is placed by its time. A stretch is ready once all the devices are past it,
/// or once one is so far behind that waiting for it would hold up the others.
final class CaptureMixer {
    /// How long one device is waited for.
    static let patience = 0.5
    /// How far a time may be from where its sound was expected without being a gap.
    static let tolerance = 0.02

    private final class Source {
        var converter: SampleRateConverter?
        var format = (rate: 0, channels: 0)
        /// The frame its next sound goes to.
        var next: Int64?
    }

    let rate: Int, channels: Int
    private var sources: [ObjectIdentifier: Source] = [:]
    /// What isn't ready yet, from the frame `start`, which counts from time zero.
    private var mixed: [Float] = []
    private var start: Int64?

    init(rate: Int, channels: Int) { (self.rate, self.channels) = (rate, channels) }

    /// Adds sound from one of the devices that are heard, and gives what is ready.
    func add(_ sample: CaptureSample, from source: ObjectIdentifier, of all: [ObjectIdentifier]) throws -> CaptureSample? {
        guard case .sound(let sound) = sample.content, sound.frames > 0 else { return nil }
        sources = sources.filter { all.contains($0.key) }
        for key in all where sources[key] == nil { sources[key] = Source() }
        guard let state = sources[source] else { return nil }
        if state.format != (sound.rate, sound.channels) {
            (state.format, state.next) = ((sound.rate, sound.channels), nil)
            state.converter = sound.rate == rate ? nil
                : try SampleRateConverter(channelCount: sound.channels, inputRate: Double(sound.rate), outputRate: Double(rate), startsAtOnce: true)
        }
        let samples = try state.converter?.convert(sound.samples) ?? sound.samples
        var frame = Int64((sample.time.seconds * Double(rate)).rounded())
        if let next = state.next, abs(frame - next) <= Int64(Self.tolerance * Double(rate)) { frame = next }
        let count = Int64(samples.count / sound.channels)
        state.next = frame + count
        let start = self.start ?? frame
        self.start = start
        add(samples, channels: sound.channels, at: frame - start)
        return ready()
    }

    private func add(_ samples: [Float], channels given: Int, at offset: Int64) {
        let count = samples.count / given
        // What comes too late for what is already out is lost.
        let first = Int(max(-offset, 0))
        guard first < count else { return }
        let end = Int(offset) + count
        if mixed.count < end * channels { mixed.append(contentsOf: repeatElement(0, count: end * channels - mixed.count)) }
        for frame in first..<count {
            for channel in 0..<channels {
                // One channel is heard in all. Those there is no place for are left out.
                let from = given == 1 ? 0 : channel
                if from < given { mixed[(Int(offset) + frame) * channels + channel] += samples[frame * given + from] }
            }
        }
    }

    private func ready() -> CaptureSample? {
        guard let start else { return nil }
        let ends = sources.values.map { $0.next ?? start }
        guard let last = ends.max(), let first = ends.min() else { return nil }
        let end = max(first, last - Int64(Self.patience * Double(rate)))
        let count = min(Int(end - start), mixed.count / channels)
        guard count > 0 else { return nil }
        let sound = CaptureSound(rate: rate, channels: channels, samples: Array(mixed[..<(count * channels)]))
        mixed.removeFirst(count * channels)
        self.start = start + Int64(count)
        return CaptureSample(sound, at: MediaTime(value: start, timescale: Int32(rate)))
    }
}
