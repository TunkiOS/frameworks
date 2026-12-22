import Foundation
import MediaCore
import MediaPlayback
import PixelBuffers
import Testing
@testable import QTKitPrivate

/// A device without hardware. It gives pictures of one color and a tone when it is told to.
final class TestDevice: CaptureDriver, @unchecked Sendable {
    let uniqueID: String, modelID = "test", name = "Test device"
    var mediaTypes: [String] { streams.map(\.media.rawValue) }
    var isConnected = true, isInUseByAnother = false
    var streams: [CaptureFormat]
    var attributes: [String: Any] = [:]
    var editableAttributes: Set<String> = []
    var refusal: (any Error)?, startRefusal: (any Error)?
    private(set) var opened = 0, closed = 0
    private(set) var isRunning = false
    private var tell: (@Sendable (CaptureEvent) -> Void)?

    static let picture = CaptureFormat.pictures(width: 64, height: 48, pixels: "BGRA"), sound = CaptureFormat.sound(rate: 48000, channels: 2)

    init(_ streams: [CaptureFormat] = [picture, sound], id: String = "test") { (self.streams, uniqueID) = (streams, id) }

    var watcher: ((CaptureDeviceChange, Bool) -> Void)?
    func setAttribute(_ value: Any?, for key: String) { attributes[key] = value }
    func open() throws {
        if let refusal { throw refusal }
        opened += 1
    }
    func close() { closed += 1 }
    func start(_ tell: @escaping @Sendable (CaptureEvent) -> Void) throws {
        if let startRefusal { throw startRefusal }
        (self.tell, isRunning) = (tell, true)
    }
    func stop() { (tell, isRunning) = (nil, false) }

    func give(_ sample: CaptureSample, stream: Int) { tell?(.sample(sample, stream: stream)) }
    func fail(_ error: CaptureError) { tell?(.failure(error)) }

    /// A picture of one color for a thirtieth of a second.
    static func frame(_ color: (UInt8, UInt8, UInt8), at time: MediaTime, width: Int = 64, height: Int = 48, followsLoss: Bool = false) -> CaptureSample {
        CaptureSample(CapturePicture(width: width, height: height, pixels: "BGRA") {
            let buffer = PixelBuffer(width: width, height: height, format: .bgra8, color: .sRGB)
            buffer.withMutablePlane(0) { bytes in
                for index in stride(from: 0, to: bytes.count, by: 4) {
                    (bytes[index], bytes[index + 1], bytes[index + 2], bytes[index + 3]) = (color.2, color.1, color.0, 255)
                }
            }
            return buffer
        }, at: time, for: MediaTime(value: 1, timescale: 30), followsLoss: followsLoss)
    }

    /// A tone, a different one in each channel, that goes on from one piece to the next.
    static func tone(_ frames: Int, at frame: Int, rate: Int = 48000, channels: Int = 2, level: Float = 0.5) -> CaptureSample {
        let samples = (0..<frames * channels).map { index in
            level * Float(sin(Double(frame + index / channels) * 2 * .pi * 440 * Double(index % channels + 1) / Double(rate)))
        }
        return CaptureSample(CaptureSound(rate: rate, channels: channels, samples: samples), at: MediaTime(value: Int64(frame), timescale: Int32(rate)))
    }
}

/// Seconds as thirtieths, which pictures come at.
func thirtieth(_ frame: Int) -> MediaTime { MediaTime(value: Int64(frame), timescale: 30) }

/// A session with one test device, and what its outputs got.
final class Rig {
    let driver: TestDevice, device: CaptureDevice, input: CaptureInput, session = CaptureSession()
    var errors: [CaptureError.Code] = []

    init(_ streams: [CaptureFormat] = [TestDevice.picture, TestDevice.sound]) throws {
        driver = TestDevice(streams)
        device = CaptureDevice(driver)
        try device.open()
        input = CaptureInput(device)
        try session.add(input)
        session.didFail = { [weak self] in self?.errors.append($0.code) }
    }

    static let colors = [Sample.red, Sample.green, Sample.blue]

    /// Gives half-seconds of red, green, blue and red again: from one thirtieth of a second to
    /// another, with sound along with the pictures.
    func run(_ frames: Range<Int>, color: ((Int) -> (UInt8, UInt8, UInt8))? = nil, each: (Int) -> Void = { _ in }) {
        for frame in frames {
            each(frame)
            for (stream, format) in driver.streams.enumerated() {
                switch format {
                case .pictures(let width, let height, _):
                    driver.give(TestDevice.frame(color?(frame) ?? Self.colors[frame / 15 % 3], at: thirtieth(frame), width: width, height: height), stream: stream)
                case .sound(let rate, let channels):
                    driver.give(TestDevice.tone(rate / 30, at: frame * rate / 30, rate: rate, channels: channels), stream: stream)
                }
            }
            session.drain()
        }
    }
}

final class Heard: @unchecked Sendable {
    private let lock = NSLock()
    private var stored: [CaptureSample] = []
    var samples: [CaptureSample] { lock.withLock { stored } }
    func add(_ sample: CaptureSample) { lock.withLock { stored.append(sample) } }
    var sound: [Float] { samples.flatMap { sample -> [Float] in if case .sound(let sound) = sample.content { sound.samples } else { [] } } }
}

@Suite struct CaptureTests {
    @Test func devices() throws {
        let driver = TestDevice(), device = CaptureDevice(driver)
        #expect(!device.isOpen)
        try device.open()
        try device.open()
        device.close()
        #expect(device.isOpen && driver.opened == 1 && driver.closed == 0)
        device.close()
        device.close()
        #expect(!device.isOpen && driver.closed == 1)

        func code(_ change: () -> Void) -> CaptureError? {
            change()
            defer { (driver.isConnected, driver.isInUseByAnother, driver.refusal) = (true, false, nil) }
            do { try device.open() } catch { return error as? CaptureError }
            return nil
        }
        #expect(code { driver.isConnected = false }?.code == .deviceNotConnected)
        #expect(code { driver.isInUseByAnother = true }?.code == .deviceInUse)
        let refused = code { driver.refusal = MovieError.cancelled }
        #expect(refused?.code == .unknown && refused?.cause as? MovieError == .cancelled && !device.isOpen)

        #expect(CaptureAttributes.isReadOnly("a", editable: ["b"]) && !CaptureAttributes.isReadOnly("b", editable: ["b"]))
        #expect(throws: CaptureAttributes.Refusal.unsupported("c")) { try CaptureAttributes.check(["b", "c"], supported: ["a", "b"], editable: ["b"]) }
        #expect(throws: CaptureAttributes.Refusal.readOnly("a")) { try CaptureAttributes.check(["b", "a"], supported: ["a", "b"], editable: ["b"]) }
        #expect(throws: Never.self) { try CaptureAttributes.check(["b"], supported: ["a", "b"], editable: ["b"]) }
    }

    @Test func connecting() throws {
        let session = CaptureSession(), camera = CaptureDevice(TestDevice([TestDevice.picture])), both = CaptureDevice(TestDevice())
        func refusal(_ body: () throws -> Void) -> CaptureError.Code? {
            do { try body() } catch { return (error as? CaptureError)?.code }
            return nil
        }
        let input = CaptureInput(camera), second = CaptureInput(both)
        #expect(refusal { try session.add(input) } == .incompatibleInput, "a device that isn't open")
        try camera.open()
        try both.open()
        let movie = CaptureOutput([.video, .sound]), sound = CaptureOutput([.sound])
        try session.add(movie)
        try session.add(sound)
        #expect(movie.connections.isEmpty)
        try session.add(input)
        #expect(movie.connections.map(\.media) == [.video] && sound.connections.isEmpty)
        let first = movie.connections[0]
        try session.add(second)
        // One for each stream of pictures, and one for all sound.
        #expect(movie.connections.map(\.media) == [.video, .video, .sound] && movie.connections[0] === first)
        #expect(sound.connections.map(\.format) == [TestDevice.sound])

        #expect(refusal { try session.add(input) } == .incompatibleInput)
        #expect(refusal { try session.add(CaptureInput(camera)) } == .incompatibleInput)
        #expect(refusal { try CaptureSession().add(CaptureInput(camera)) } == .deviceUsedByAnotherSession)
        #expect(refusal { try session.add(movie) } == .incompatibleOutput)
        #expect(refusal { try CaptureSession().add(movie) } == .incompatibleOutput)
        #expect(refusal { try session.add(CaptureOutput([])) } == .incompatibleOutput)

        session.remove(input)
        #expect(movie.connections.map(\.media) == [.video, .sound] && session.inputs.count == 1)
        try CaptureSession().add(CaptureInput(camera))
        session.remove(movie)
        #expect(movie.connections.isEmpty && session.outputs.count == 1)
    }

    @Test func running() throws {
        let rig = try Rig(), output = CaptureOutput([.video, .sound]), heard = Heard()
        output.deliver = { sample, _ in heard.add(sample) }
        try rig.session.add(output)
        rig.run(0..<2)
        #expect(heard.samples.isEmpty && !rig.driver.isRunning)
        rig.session.start()
        #expect(rig.session.isRunning && rig.driver.isRunning)
        rig.run(2..<4)
        #expect(heard.samples.map(\.time) == [thirtieth(2), thirtieth(2), thirtieth(3), thirtieth(3)])
        #expect(heard.samples.map(\.format.media) == [.video, .sound, .video, .sound])

        // A disabled connection lets nothing through, on either side.
        output.connections[0].isEnabled = false
        rig.run(4..<5)
        output.connections[0].isEnabled = true
        rig.input.connections[1].isEnabled = false
        rig.run(5..<6)
        #expect(heard.samples.suffix(2).map(\.format.media) == [.sound, .video])
        rig.session.stop()
        rig.run(6..<8)
        #expect(!rig.session.isRunning && !rig.driver.isRunning && heard.samples.count == 6)

        // An input that is added while it runs starts, and one that is removed stops.
        rig.session.start()
        let other = TestDevice([TestDevice.sound], id: "other"), device = CaptureDevice(other)
        try device.open()
        let input = CaptureInput(device)
        try rig.session.add(input)
        #expect(other.isRunning)
        rig.session.remove(input)
        #expect(!other.isRunning && rig.driver.isRunning && rig.errors.isEmpty)
    }

    @Test func failures() throws {
        let rig = try Rig()
        rig.driver.startRefusal = MovieError.cancelled
        rig.session.start()
        #expect(!rig.session.isRunning && rig.errors == [.unknown])
        rig.driver.startRefusal = nil
        rig.session.start()
        rig.driver.isConnected = false
        rig.device.disconnect()
        #expect(rig.errors == [.unknown, .deviceDisconnected] && !rig.device.isOpen && !rig.driver.isRunning)

        let failing = try Rig()
        failing.session.start()
        failing.driver.fail(CaptureError(.unknown, cause: MovieError.invalid))
        failing.session.drain()
        #expect(failing.errors == [.unknown] && !failing.driver.isRunning)
    }

    @Test func droppingPictures() throws {
        let rig = try Rig([TestDevice.picture]), slow = CaptureOutput([.video]), heard = Heard(), dropped = Heard()
        let gate = DispatchSemaphore(value: 0)
        slow.latePictures = .drop
        slow.deliver = { sample, _ in heard.add(sample); gate.wait() }
        slow.didDrop = { sample, _ in dropped.add(sample) }
        try rig.session.add(slow)
        rig.session.start()
        for frame in 0..<4 { rig.driver.give(TestDevice.frame(Sample.red, at: thirtieth(frame)), stream: 0) }
        while dropped.samples.count < 3 { usleep(1000) }
        #expect(dropped.samples.map(\.time) == [thirtieth(1), thirtieth(2), thirtieth(3)])
        gate.signal()
        rig.session.drain()
        #expect(heard.samples.count == 1)

        // Without dropping all of them wait, and with a longer interval some are left out.
        slow.latePictures = .wait
        for frame in 4..<8 { rig.driver.give(TestDevice.frame(Sample.red, at: thirtieth(frame)), stream: 0) }
        for _ in 0..<4 { gate.signal() }
        rig.session.drain()
        #expect(heard.samples.count == 5 && dropped.samples.count == 3)
        slow.minimumInterval = 0.1
        for _ in 0..<12 { gate.signal() }
        rig.run(10..<22)
        #expect(heard.samples.dropFirst(5).map(\.time) == [10, 13, 16, 19].map(thirtieth))
        slow.minimumInterval = -1
        #expect(slow.minimumInterval == 0)

        // Past so many waiting, those dropped show in the next.
        slow.latePictures = .dropPast(2)
        while gate.wait(timeout: .now()) == .success {}
        for frame in 30..<34 { rig.driver.give(TestDevice.frame(Sample.red, at: thirtieth(frame)), stream: 0) }
        // All have to have come before the first is let through, or fewer are waiting.
        rig.session.queue.sync {}
        for _ in 0..<4 { gate.signal() }
        rig.session.drain()
        rig.run(40..<41)
        #expect(heard.samples.suffix(3).map(\.followsLoss) == [false, false, true] && dropped.samples.count == 3)
    }

    @Test func formatChanges() throws {
        let rig = try Rig([TestDevice.picture]), connection = rig.input.connections[0]
        var told: [String] = []
        connection.announce = { change, make in
            told.append("\(change) \(connection.format == TestDevice.picture)")
            make()
            told.append("\(connection.format == TestDevice.picture)")
        }
        rig.session.start()
        rig.run(0..<2)
        #expect(told.isEmpty)
        rig.driver.give(TestDevice.frame(Sample.red, at: thirtieth(3), width: 32, height: 16), stream: 0)
        rig.driver.give(TestDevice.frame(Sample.red, at: thirtieth(4), width: 32, height: 16), stream: 0)
        rig.session.drain()
        #expect(told == ["format true", "false"] && connection.format == .pictures(width: 32, height: 16, pixels: "BGRA"))
    }

    @Test func soundThroughConnections() throws {
        let rig = try Rig([TestDevice.sound]), output = CaptureOutput([.sound]), heard = Heard()
        output.deliver = { sample, _ in heard.add(sample) }
        try rig.session.add(output)
        let connection = output.connections[0], level = Double(Float(0.5))
        #expect(connection.levels.average == [-160, -160] && connection.mix.volumes == [1, 1] && connection.mix.enabled == [0, 1])
        rig.session.start()
        rig.run(0..<3)
        #expect(connection.levels.average.allSatisfy { abs($0 - 20 * log10(level / 2.0.squareRoot())) < 0.1 })
        #expect(connection.levels.peak.allSatisfy { abs($0 + 6.02) < 0.05 })

        connection.mix.masterVolume = 0.5
        connection.mix.volumes = [1, 0.5]
        rig.run(3..<4)
        #expect(abs(connection.levels.average[0] - connection.levels.average[1] - 6.02) < 0.1 && abs(connection.levels.average[0] + 15.05) < 0.1)
        // A peak is held for a second.
        #expect(abs(connection.levels.peak[0] + 6.02) < 0.05)
        rig.run(4..<40)
        #expect(abs(connection.levels.peak[0] + 12.04) < 0.05)

        connection.mix.enabled = [1]
        let before = heard.samples.count
        rig.run(40..<41)
        let last = CaptureSound(rate: 48000, channels: 2, samples: Array(heard.sound.suffix(3200)))
        #expect(heard.samples.count == before + 1 && connection.levels.average[0] == -160 && connection.levels.average[1] > -30)
        #expect(stride(from: 0, to: 3200, by: 2).allSatisfy { last.samples[$0] == 0 } && last.samples.contains { $0 > 0.1 })
        #expect(rig.input.connections[0].levels.average[0] > -10)
        connection.isEnabled = false
        #expect(connection.levels.average == [-160, -160])
    }

    /// Two devices with other rates and channels: what is heard is one stream like the first's.
    @Test func mixing() throws {
        let rig = try Rig([.sound(rate: 48000, channels: 2)]), output = CaptureOutput([.sound]), heard = Heard()
        output.deliver = { sample, _ in heard.add(sample) }
        try rig.session.add(output)
        let other = TestDevice([.sound(rate: 24000, channels: 1)], id: "other"), device = CaptureDevice(other)
        try device.open()
        let input = CaptureInput(device)
        try rig.session.add(input)
        #expect(output.connections.count == 1)
        rig.session.start()
        for frame in 0..<30 {
            let silent = CaptureSound(rate: 48000, channels: 2, samples: Array(repeating: 0.25, count: 3200))
            rig.driver.give(CaptureSample(silent, at: thirtieth(frame)), stream: 0)
            let steady = CaptureSound(rate: 24000, channels: 1, samples: Array(repeating: 0.5, count: 800))
            other.give(CaptureSample(steady, at: thirtieth(frame)), stream: 0)
        }
        rig.session.drain()
        #expect(heard.samples.allSatisfy { $0.format == .sound(rate: 48000, channels: 2) })
        let sound = heard.sound
        #expect(sound.count > 2 * 46000 && sound[20000..<80000].allSatisfy { abs($0 - 0.75) < 0.01 })
        #expect(zip(heard.samples, heard.samples.dropFirst()).allSatisfy { $0.end == $1.time })

        // One that gives nothing holds the other up for half a second at most.
        for frame in 30..<60 { rig.driver.give(TestDevice.tone(1600, at: frame * 1600), stream: 0) }
        rig.session.drain()
        #expect(abs(heard.samples.last!.end.seconds - 1.5) < 0.05)
        input.connections[0].isEnabled = false
        rig.driver.give(TestDevice.tone(1600, at: 60 * 1600), stream: 0)
        rig.session.drain()
        #expect(heard.samples.last!.time == thirtieth(60))
    }

    @Test func monitoring() {
        final class Speaker: AudioOutput {
            var opened: [AudioFormat] = [], frames = 0, refuses = false
            func open(_ format: AudioFormat) throws {
                if refuses { throw MovieError.invalid }
                opened.append(format)
            }
            func enqueue(_ pcm: SampleBuffer) throws { frames += pcm.sampleCount }
            var queuedDuration: MediaTime { MediaTime(value: Int64(frames), timescale: 48000) }
            var isPaused = true, gain = 1.0
            func flush() {}
        }
        var speakers: [Speaker] = [], devices: [String?] = []
        let monitor = SoundMonitor { devices.append($0); speakers.append(Speaker()); return speakers.last }
        #expect(monitor.volume == 1 && monitor.device == nil)
        monitor.volume = 0.5
        let sound = CaptureSound(rate: 48000, channels: 1, samples: Array(repeating: 0, count: 4800))
        for _ in 0..<5 { monitor.play(sound) }
        // No more than a quarter of a second waits, and the rest is left out.
        #expect(speakers.count == 1 && speakers[0].gain == 0.5 && !speakers[0].isPaused && speakers[0].frames == 14400)
        monitor.volume = 7
        #expect(speakers[0].gain == 1 && monitor.volume == 1)
        monitor.device = "other"
        monitor.play(sound)
        monitor.play(CaptureSound(rate: 44100, channels: 2, samples: [0, 0]))
        #expect(devices == [nil, "other", "other"] && speakers[2].opened[0].sampleRate == 44100)
    }
}
