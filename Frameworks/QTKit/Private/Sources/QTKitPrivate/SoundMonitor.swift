import Foundation
import MediaCore
import MediaPlayback

/// Plays sound while it is captured, on the system's default output device or another.
public final class SoundMonitor: @unchecked Sendable {
    /// The most that may wait to be played. What comes after is left out, so that what is heard
    /// doesn't fall behind.
    static let most = MediaTime(value: 1, timescale: 4)

    private let lock = NSLock()
    private let make: (String?) -> (any AudioOutput)?
    private var output: (any AudioOutput)?
    private var format: AudioFormat?
    private var storedDevice: String?
    private var storedVolume = 1.0

    public convenience init() { self.init { SoundQueue.makeOutput(device: $0) } }

    init(_ make: @escaping (String?) -> (any AudioOutput)?) { self.make = make }

    /// Core Audio's identifier of the output device; nil for the default one.
    public var device: String? {
        get { lock.withLock { storedDevice } }
        set {
            lock.withLock {
                guard newValue != storedDevice else { return }
                (storedDevice, output, format) = (newValue, nil, nil)
            }
        }
    }

    /// From 0, which is silent, to 1.
    public var volume: Double {
        get { lock.withLock { storedVolume } }
        set {
            lock.withLock {
                storedVolume = newValue.isFinite ? min(max(newValue, 0), 1) : 0
                output?.gain = storedVolume
            }
        }
    }

    public func play(_ sound: CaptureSound) {
        lock.withLock {
            let layout = ChannelLayout.standard(channelCount: sound.channels)
            let format = AudioFormat.linearPCM(sampleRate: Double(sound.rate), channelLayout: layout, layout: .float32)
            if self.format != format {
                // One that can't be opened isn't tried again until something is different.
                (self.format, output) = (format, make(storedDevice))
                do { try output?.open(format) } catch { output = nil }
                output?.gain = storedVolume
                output?.isPaused = false
            }
            guard let output, output.queuedDuration < Self.most, sound.frames > 0 else { return }
            let bytes = BlockBuffer(count: sound.samples.count * 4) { target in sound.samples.withUnsafeBytes { target.copyMemory(from: $0) } }
            try? output.enqueue(SampleBuffer(
                content: .data(bytes), format: .audio(format), timing: SampleTiming(presentationTime: .zero, duration: sound.duration),
                sampleCount: sound.frames, flags: .sync))
        }
    }
}
