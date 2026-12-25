import AudioToolbox
import Foundation

/// Where a context's sound goes: an audio queue on the usual output device.
///
/// When none can be started, a clock takes the sound at the pace a device would, so that sources still end.
final class Output: @unchecked Sendable {
    typealias Render = (UnsafeMutableBufferPointer<Float>) -> Void

    static let framesAtOnce = 1024
    private let rate: Double
    private let render: Render
    private let lock = NSLock()
    private var queue: AudioQueueRef?
    private var clock: DispatchSourceTimer?
    private var isStarted = false, isEnded = false

    init(rate: Double, render: @escaping Render) { (self.rate, self.render) = (rate, render) }

    /// Starts taking sound, the first time this is called. The sound is made on another thread.
    func start() {
        lock.lock()
        defer { lock.unlock() }
        guard !isStarted, !isEnded else { return }
        isStarted = true
        if !startQueue() { startClock() }
    }

    private func startQueue() -> Bool {
        var format = AudioStreamBasicDescription(
            mSampleRate: rate, mFormatID: kAudioFormatLinearPCM, mFormatFlags: kAudioFormatFlagsNativeFloatPacked,
            mBytesPerPacket: 8, mFramesPerPacket: 1, mBytesPerFrame: 8, mChannelsPerFrame: 2, mBitsPerChannel: 32, mReserved: 0)
        // The queue holds this object for as long as it may call it, which `end` settles.
        let me = Unmanaged.passUnretained(self).toOpaque()
        var made: AudioQueueRef?
        let fill: AudioQueueOutputCallback = { user, queue, buffer in
            guard let user else { return }
            Unmanaged<Output>.fromOpaque(user).takeUnretainedValue().fill(buffer)
            AudioQueueEnqueueBuffer(queue, buffer, 0, nil)
        }
        guard AudioQueueNewOutput(&format, fill, me, nil, nil, 0, &made) == 0, let made else { return false }
        for _ in 0..<3 {
            var buffer: AudioQueueBufferRef?
            guard AudioQueueAllocateBuffer(made, UInt32(Output.framesAtOnce * 8), &buffer) == 0, let buffer else {
                AudioQueueDispose(made, true)
                return false
            }
            // The first buffers are silent: sound is made once the queue asks for it.
            memset(buffer.pointee.mAudioData, 0, Output.framesAtOnce * 8)
            buffer.pointee.mAudioDataByteSize = UInt32(Output.framesAtOnce * 8)
            AudioQueueEnqueueBuffer(made, buffer, 0, nil)
        }
        guard AudioQueueStart(made, nil) == 0 else {
            AudioQueueDispose(made, true)
            return false
        }
        queue = made
        return true
    }

    private func fill(_ buffer: AudioQueueBufferRef) {
        let count = Int(buffer.pointee.mAudioDataBytesCapacity) / 8 * 2
        render(UnsafeMutableBufferPointer(start: buffer.pointee.mAudioData.assumingMemoryBound(to: Float.self), count: count))
        buffer.pointee.mAudioDataByteSize = UInt32(count * 4)
    }

    private func startClock() {
        let timer = DispatchSource.makeTimerSource(queue: DispatchQueue(label: "OpenAL output"))
        let period = Double(Output.framesAtOnce) / rate
        timer.schedule(deadline: .now() + period, repeating: period)
        timer.setEventHandler { [weak self] in
            guard let self else { return }
            var unheard = [Float](repeating: 0, count: Output.framesAtOnce * 2)
            unheard.withUnsafeMutableBufferPointer { self.render($0) }
        }
        timer.resume()
        clock = timer
    }

    /// Stops for good. This waits for sound that is being made, so nothing that making it needs may be locked.
    func end() {
        lock.lock()
        let (oldQueue, oldClock) = (queue, clock)
        (queue, clock, isEnded) = (nil, nil, true)
        lock.unlock()
        oldClock?.cancel()
        if let oldQueue { AudioQueueDispose(oldQueue, true) }
    }

    deinit { end() }
}
