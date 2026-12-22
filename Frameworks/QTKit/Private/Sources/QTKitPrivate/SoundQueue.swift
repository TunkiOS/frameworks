import Foundation
import MediaCore
import MediaPlayback

#if canImport(AudioToolbox)
import AudioToolbox
import Synchronization

/// Plays sound through an audio queue, on the system's default device or another.
final class SoundQueue: AudioOutput {
    static func makeOutput() -> (any AudioOutput)? { SoundQueue() }

    static func makeOutput(device: String?) -> (any AudioOutput)? {
        let queue = SoundQueue()
        queue.device = device
        return queue
    }

    /// Core Audio's identifier of the device; nil for the default one.
    private var device: String?

    enum Failure: Error {
        case unsupportedFormat
        case system(OSStatus)
    }

    /// The bytes given to the queue that it hasn't done with. Its own thread counts them down.
    private final class Pending: Sendable {
        let bytes = Mutex(0)
    }

    private var queue: AudioQueueRef?
    private var pending = Pending()
    private var bytesPerFrame = 0
    private var sampleRate: Int32 = 0
    /// Where in the queue's time what was queued last without a gap starts, and how much that was.
    private var base = 0.0
    private var framesSinceBase: Int64 = 0
    /// When a queue that couldn't start was told to. A movie goes on without its sound where
    /// there is nothing to play it, as the queue counts as played what would have been.
    private var silentSince: ContinuousClock.Instant?

    func open(_ format: AudioFormat) throws {
        guard format.codec == .linearPCM, let pcm = format.pcm, pcm == .float32, let bytesPerFrame = format.bytesPerFrame, bytesPerFrame > 0,
              let rate = Int32(exactly: format.sampleRate.rounded()), rate > 0 else { throw Failure.unsupportedFormat }
        close()
        var description = AudioStreamBasicDescription(
            mSampleRate: Double(rate), mFormatID: kAudioFormatLinearPCM, mFormatFlags: kAudioFormatFlagIsFloat | kAudioFormatFlagIsPacked,
            mBytesPerPacket: UInt32(bytesPerFrame), mFramesPerPacket: 1, mBytesPerFrame: UInt32(bytesPerFrame),
            mChannelsPerFrame: UInt32(format.channelCount), mBitsPerChannel: 32, mReserved: 0
        )
        let pending = Pending()
        var made: AudioQueueRef?
        let status = AudioQueueNewOutput(&description, { context, queue, buffer in
            Unmanaged<Pending>.fromOpaque(context!).takeUnretainedValue().bytes.withLock { $0 -= Int(buffer.pointee.mAudioDataByteSize) }
            AudioQueueFreeBuffer(queue, buffer)
        }, Unmanaged.passUnretained(pending).toOpaque(), nil, nil, 0, &made)
        guard status == noErr, let made else { throw Failure.system(status) }
        if let device {
            let status = withUnsafePointer(to: Unmanaged.passUnretained(device as CFString)) { name in
                AudioQueueSetProperty(made, kAudioQueueProperty_CurrentDevice, name, UInt32(MemoryLayout<CFString>.size))
            }
            guard status == noErr else {
                AudioQueueDispose(made, true)
                throw Failure.system(status)
            }
        }
        (queue, self.pending, self.bytesPerFrame, sampleRate) = (made, pending, bytesPerFrame, rate)
        (base, framesSinceBase, silentSince, isPaused) = (0, 0, nil, true)
    }

    deinit { close() }

    /// Stops the queue at once. Its callback isn't called after.
    private func close() {
        if let queue { AudioQueueDispose(queue, true) }
        queue = nil
    }

    func enqueue(_ pcm: SampleBuffer) throws {
        guard let queue, let data = pcm.data, !data.isEmpty else { return }
        if silentSince != nil {
            if queuedDuration == .zero { (silentSince, framesSinceBase) = (.now, 0) }
            framesSinceBase += Int64(data.count / bytesPerFrame)
            return
        }
        var buffer: AudioQueueBufferRef?
        let status = AudioQueueAllocateBuffer(queue, UInt32(data.count), &buffer)
        guard status == noErr, let buffer else { throw Failure.system(status) }
        data.withUnsafeBytes { buffer.pointee.mAudioData.copyMemory(from: $0.baseAddress!, byteCount: $0.count) }
        buffer.pointee.mAudioDataByteSize = UInt32(data.count)
        let wasEmpty = pending.bytes.withLock { bytes in
            defer { bytes += data.count }
            return bytes == 0
        }
        if wasEmpty { (base, framesSinceBase) = (playedFrames, 0) }
        let queued = AudioQueueEnqueueBuffer(queue, buffer, 0, nil)
        guard queued == noErr else {
            pending.bytes.withLock { $0 -= data.count }
            AudioQueueFreeBuffer(queue, buffer)
            throw Failure.system(queued)
        }
        framesSinceBase += Int64(data.count / bytesPerFrame)
    }

    /// The queue's own time, which goes on while it has nothing to play.
    private var playedFrames: Double {
        guard let queue else { return 0 }
        var time = AudioTimeStamp()
        guard AudioQueueGetCurrentTime(queue, nil, &time, nil) == noErr, time.mFlags.contains(.sampleTimeValid) else { return base }
        return max(time.mSampleTime, 0)
    }

    var queuedDuration: MediaTime {
        guard queue != nil, sampleRate > 0 else { return .zero }
        if let silentSince {
            let passed = Int64((silentSince.duration(to: .now) / .seconds(1)) * Double(sampleRate))
            return MediaTime(value: max(framesSinceBase - (isPaused ? 0 : passed), 0), timescale: sampleRate)
        }
        let held = Int64(pending.bytes.withLock { $0 } / bytesPerFrame)
        guard held > 0 else { return .zero }
        let left = framesSinceBase - Int64(max(playedFrames - base, 0))
        return MediaTime(value: min(max(left, 0), framesSinceBase), timescale: sampleRate)
    }

    var isPaused = true {
        didSet {
            guard let queue, isPaused != oldValue else { return }
            if silentSince != nil {
                // What was counted as played stays so.
                let left = framesSinceBase - (isPaused ? Int64((silentSince!.duration(to: .now) / .seconds(1)) * Double(sampleRate)) : 0)
                (framesSinceBase, silentSince) = (max(left, 0), .now)
            } else if isPaused {
                AudioQueuePause(queue)
            } else if AudioQueueStart(queue, nil) != noErr {
                AudioQueueReset(queue)
                silentSince = .now
            }
        }
    }

    var gain = 1.0 {
        didSet { if let queue { AudioQueueSetParameter(queue, kAudioQueueParam_Volume, Float(min(max(gain, 0), 1))) } }
    }

    func flush() {
        guard let queue else { return }
        AudioQueueReset(queue)
        framesSinceBase = 0
    }
}
#else
/// Sound isn't played where there is no Core Audio.
enum SoundQueue {
    static func makeOutput() -> (any AudioOutput)? { nil }
    static func makeOutput(device: String?) -> (any AudioOutput)? { nil }
}
#endif
