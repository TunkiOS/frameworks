import MediaCore
import Testing
@testable import AVFoundationPrivate

/// Sound and pictures that a clock says when to give.
@Suite struct TimedMediaTests {
    /// A second of a steady level at 1000 Hz, with one channel.
    private func sound(_ level: Float, at start: Double) -> SampleBuffer {
        let layout = PCMLayout.float32, format = AudioFormat.linearPCM(sampleRate: 1000, channelLayout: .standard(channelCount: 1), layout: layout)
        let bytes = [Float](repeating: level, count: 1000).withUnsafeBytes { Array($0) }
        return SampleBuffer(content: .data(BlockBuffer(bytes: bytes)), format: .audio(format),
                            timing: SampleTiming(presentationTime: MediaTime(value: Int64(start * 1000), timescale: 1000)), sampleCount: 1000, sampleSizes: [], flags: .sync)
    }
    private func time(_ seconds: Double) -> MediaTime { MediaTime(value: Int64((seconds * 1000).rounded()), timescale: 1000) }

    @Test func soundIsHeardAtItsTime() throws {
        let queue = TimedSound(rate: 1000, channels: 2)
        try queue.enqueue(sound(0.25, at: 1))
        try queue.enqueue(sound(0.5, at: 2))
        #expect(queue.length(after: time(1)) == 2)
        #expect(queue.take(4, at: time(0), speed: 1) == [[0, 0, 0, 0], [0, 0, 0, 0]])
        #expect(queue.take(4, at: time(0.998), speed: 1) == [[0, 0, 0.25, 0.25], [0, 0, 0.25, 0.25]])
        #expect(queue.take(4, at: time(1.998), speed: 1)[0] == [0.25, 0.25, 0.5, 0.5])
        #expect(queue.take(4, at: time(1.996), speed: 2)[0] == [0.25, 0.25, 0.5, 0.5])
        #expect(queue.take(2, at: time(2.5), speed: 0)[0] == [0, 0])
        queue.volume = 0.5
        #expect(queue.take(1, at: time(2.5), speed: 1)[0] == [0.25])
    }
    @Test func soundIsDroppedFromATime() throws {
        let queue = TimedSound(rate: 1000, channels: 1)
        try queue.enqueue(sound(0.25, at: 0))
        queue.flush(from: time(0.5))
        #expect(queue.length(after: .zero) == 0.5)
        #expect(queue.take(2, at: time(0.499), speed: 1)[0] == [0.25, 0])
        queue.flush()
        #expect(queue.length(after: .zero) == 0)
    }
    /// A second at 1000 Hz where each sample is the number of its frame.
    private func ramp() -> SampleBuffer {
        let format = AudioFormat.linearPCM(sampleRate: 1000, channelLayout: .standard(channelCount: 1), layout: .float32)
        return SampleBuffer(content: .data(BlockBuffer(bytes: (0..<1000).map(Float.init).withUnsafeBytes { Array($0) })), format: .audio(format),
                            timing: SampleTiming(presentationTime: .zero), sampleCount: 1000, sampleSizes: [], flags: .sync)
    }
    @Test func aDeviceThatAsksLateHearsEveryFrameOnce() throws {
        let queue = TimedSound(rate: 1000, channels: 1)
        try queue.enqueue(ramp())
        // Held up for 30 ms, and then asking for what it missed at once
        var frames: [Float] = []
        for moment in [0.1, 0.14, 0.14, 0.14, 0.14, 0.15] { frames += queue.take(10, at: time(moment), speed: 1)[0] }
        #expect(frames == (100..<160).map(Float.init))
    }
    @Test func soundJumpsToAClockThatIsFar() throws {
        let queue = TimedSound(rate: 1000, channels: 1)
        try queue.enqueue(ramp())
        #expect(queue.take(2, at: time(0.1), speed: 1)[0] == [100, 101])
        #expect(queue.take(2, at: time(0.5), speed: 1)[0] == [500, 501])
        #expect(queue.take(2, at: time(0.2), speed: 1)[0] == [200, 201])
        // Another rate, a pause and a flush begin at the clock too
        #expect(queue.take(2, at: time(0.21), speed: 2)[0] == [210, 212])
        #expect(queue.take(2, at: time(0.22), speed: 2)[0] == [214, 216])
        _ = queue.take(2, at: time(0.22), speed: 0)
        #expect(queue.take(2, at: time(0.23), speed: 2)[0] == [230, 232])
        queue.flush()
        try queue.enqueue(ramp())
        #expect(queue.take(2, at: time(0.24), speed: 2)[0] == [240, 242])
    }
    @Test func soundIsConverted() throws {
        let queue = TimedSound(rate: 2000, channels: 1)
        try queue.enqueue(sound(0.25, at: 0))
        #expect(abs(queue.length(after: .zero) - 1) < 0.1)
        #expect(abs(queue.take(1, at: time(0.5), speed: 1)[0][0] - 0.25) < 0.01)
    }
}
