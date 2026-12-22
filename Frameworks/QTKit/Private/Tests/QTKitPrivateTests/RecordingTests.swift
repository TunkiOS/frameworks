import Foundation
import MediaCore
import MediaFiles
import PixelBuffers
import Testing
@testable import QTKitPrivate

/// Records what a rig gives, and what the recorder tells.
private final class Recorded: CaptureRecorderDelegate, @unchecked Sendable {
    let rig: Rig, output = CaptureOutput([.video, .sound]), recorder: CaptureRecorder, folder: URL
    private let lock = NSLock()
    private var stored: [String] = []
    private var finished: Set<String> = []
    private var stopped: [any Error] = []
    /// What caused the errors.
    var causes: [any Error] { lock.withLock { stopped } }
    var told: [String] { lock.withLock { stored } }
    /// Told of each sample, by the thirtieth it starts at and whether it is a picture.
    var received: ((Int, Bool) -> Void)?
    var answer: Bool?
    var must: (() -> Void)?

    init(_ streams: [CaptureFormat] = [TestDevice.picture, TestDevice.sound], in folder: URL) throws {
        rig = try Rig(streams)
        self.folder = folder
        recorder = CaptureRecorder(output)
        recorder.delegate = self
        try rig.session.add(output)
        rig.session.start()
    }

    func url(_ name: String) -> URL { folder.appendingPathComponent(name + ".mov") }
    func record(_ name: String?, _ buffer: RecordingBuffer = .newFile) { recorder.record(to: name.map(url), buffer: buffer) }

    /// The file, when it is finished.
    func movie(_ name: String) throws -> Movie {
        output.drain()
        for _ in 0..<5000 where !(lock.withLock { finished.contains(name) }) { usleep(2000) }
        return try Movie(opening: .file(url(name).path, offset: 0))
    }

    func wait(for name: String) { for _ in 0..<5000 where !(lock.withLock { finished.contains(name) }) { usleep(2000) } }

    /// The samples of its uncompressed sound.
    func sound(_ name: String) throws -> [Float] {
        _ = try movie(name)
        let reader = try MediaReader(url: url(name).path)
        guard let track = reader.tracks.first(where: { if case .audio = $0.format { true } else { false } })?.id else { return [] }
        var samples: [Float] = []
        while let sample = try reader.nextSample() {
            guard sample.track == track, let data = sample.sample.data else { continue }
            data.withUnsafeBytes { bytes in
                for index in stride(from: 0, to: bytes.count, by: 4) { samples.append(bytes.loadUnaligned(fromByteOffset: index, as: Float.self)) }
            }
        }
        return samples
    }

    private func tell(_ what: String, _ file: URL, _ error: CaptureError?) {
        let name = file.deletingPathExtension().lastPathComponent
        if let cause = error?.cause { lock.withLock { stopped.append(cause) } }
        lock.withLock { stored.append(what + " " + name + (error.map { " \($0.code)" } ?? "")) }
    }

    func recorder(didReceive sample: CaptureSample, from connection: CaptureConnection) {
        received?(Int((sample.time.seconds * 30).rounded()), connection.media == .video)
    }
    func recorder(willStart file: URL, _ connections: [CaptureConnection]) { tell("willStart", file, nil) }
    func recorder(didStart file: URL, _ connections: [CaptureConnection]) { tell("didStart", file, nil) }
    func recorder(shouldChange file: URL, _ connections: [CaptureConnection], because error: CaptureError) -> Bool? {
        tell("should", file, error)
        return answer
    }
    func recorder(mustChange file: URL, _ connections: [CaptureConnection], because error: CaptureError) {
        tell("must", file, error)
        must?()
    }
    func recorder(willFinish file: URL, _ connections: [CaptureConnection], because error: CaptureError?) { tell("willFinish", file, error) }
    func recorder(didFinish file: URL, _ connections: [CaptureConnection], because error: CaptureError?, isWhole: Bool) {
        tell(isWhole ? "didFinish" : "failed", file, error)
        _ = lock.withLock { finished.insert(file.deletingPathExtension().lastPathComponent) }
    }
    func recorder(didPause file: URL, _ connections: [CaptureConnection]) { tell("paused", file, nil) }
    func recorder(didResume file: URL, _ connections: [CaptureConnection]) { tell("resumed", file, nil) }
}

private func isNear(_ movie: Movie, _ colors: [(Int, (UInt8, UInt8, UInt8))]) throws -> Bool {
    try colors.allSatisfy { frame, color in try movie.picture(at: MovieTime(value: Int64(frame) * 2 + 1, scale: 60)).isNear(color) }
}

private func frames(_ movie: Movie) -> Double { (movie.duration.seconds ?? 0) * 30 }

@Suite struct RecordingTests {
    @Test func ranges() {
        func at(_ value: Int64) -> MediaTime { MediaTime(value: value, timescale: 10) }
        var ranges = RecordedRanges(from: nil)
        #expect(ranges.parts(from: at(0), to: at(5)).isEmpty && ranges.isOpen && !ranges.hasStarted)
        ranges.begin(at: at(10))
        ranges.begin(at: at(12))
        ranges.pause(at: at(20))
        ranges.resume(at: at(30))
        #expect(ranges.length(at: at(25)) == at(10) && ranges.length(at: at(35)) == at(15) && ranges.time(ofLength: at(18)) == at(38))
        let parts = ranges.parts(from: at(15), to: at(35))
        #expect(parts.map(\.start) == [at(15), at(30)] && parts.map(\.end) == [at(20), at(35)] && parts.map(\.place) == [at(5), at(10)])
        // A picture isn't cut, but goes where most of it is.
        #expect(ranges.place(ofPictureFrom: at(17), to: at(22)) == at(7) && ranges.place(ofPictureFrom: at(19), to: at(24)) == nil)
        #expect(ranges.place(ofPictureFrom: at(28), to: at(33)) == at(10))
        ranges.pause(at: at(40))
        #expect(ranges.end == at(40) && !ranges.isOpen)
    }

    @Test func sizes() {
        func size(_ preset: String?, _ width: Int, _ height: Int, _ most: MovieSize = .zero) -> [Int] {
            let size = RecordingOptions(preset: preset.flatMap(MovieCompressionPreset.named), maximumSize: most).size(for: width, height)
            return [size.width, size.height]
        }
        #expect(size(nil, 1280, 720) == [1280, 720] && size(nil, 641, 481) == [640, 480])
        #expect(size("QTCompressionOptionsSD480SizeH264Video", 1280, 720) == [720, 404])
        #expect(size("QTCompressionOptionsSD480SizeH264Video", 320, 240) == [320, 240])
        #expect(size(nil, 1280, 720, MovieSize(width: 400, height: 400)) == [400, 224])
        #expect(size(nil, 1280, 720, MovieSize(width: 0, height: 360)) == [640, 360])
    }

    @Test func recording() throws {
        try Sample.inFolder { folder in
            let it = try Recorded(in: folder)
            #expect(it.recorder.file == nil && it.recorder.recordedDuration == .zero)
            it.rig.run(0..<15)
            #expect(it.told.isEmpty)
            // What was there goes.
            try Data("old".utf8).write(to: it.url("a"))
            it.record("a")
            #expect(it.recorder.file == it.url("a"))
            it.rig.run(15..<60)
            #expect(it.recorder.recordedDuration == MovieTime(value: 45, scale: 30) && it.recorder.recordedSize > 0)
            it.record(nil)
            #expect(it.recorder.file == nil)
            let movie = try it.movie("a")
            #expect(it.told == ["willStart a", "didStart a", "willFinish a", "didFinish a"])
            #expect(movie.tracks.map(\.mediaType).sorted() == ["soun", "vide"] && movie.naturalSize == MovieSize(width: 64, height: 48))
            #expect(abs(frames(movie) - 45) < 0.1 && movie.tracks.first { $0.isVideo }?.sampleCount == 45)
            #expect(try isNear(movie, [(0, Sample.green), (14, Sample.green), (15, Sample.blue), (30, Sample.red), (44, Sample.red)]))
            // The tone is all there, unchanged.
            let sound = try it.sound("a")
            guard case .sound(let given) = TestDevice.tone(45 * 1600, at: 15 * 1600).content else { return }
            #expect(sound == given.samples)
            #expect(abs((it.recorder.recordedDuration.seconds ?? 0) - 1.5) < 0.001)
        }
    }

    @Test(arguments: [("QTCompressionOptions240SizeH264Video", "QTCompressionOptionsHighQualityAACAudio", ["avc1", "mp4v"], "mp4a"),
                      ("QTCompressionOptionsJPEGVideo", "QTCompressionOptionsLosslessALACAudio", ["jpeg"], "alac")])
    func compressing(_ video: String, _ audio: String, _ codecs: [String], _ codec: String) throws {
        try Sample.inFolder { folder in
            let it = try Recorded([.pictures(width: 640, height: 480, pixels: "BGRA"), TestDevice.sound], in: folder)
            for (connection, name) in zip(it.output.connections, [video, audio]) {
                it.recorder.setPreset(MovieCompressionPreset.named(name), for: connection)
            }
            it.recorder.maximumPictureSize = MovieSize(width: 200, height: 200)
            it.record("a")
            it.rig.run(0..<45)
            it.record(nil)
            let movie = try it.movie("a"), picture = try #require(movie.tracks.first { $0.isVideo }), sound = try #require(movie.tracks.first { $0.isAudible })
            #expect(codecs.contains(picture.codec) && sound.codec == codec && movie.naturalSize == MovieSize(width: 200, height: 150))
            #expect(sound.sound?.sampleRate == 48000 && sound.sound?.channels == 2 && abs(frames(movie) - 45) < 1)
            #expect(try isNear(movie, [(5, Sample.red), (20, Sample.green), (40, Sample.blue)]))
        }
    }

    /// Animation is what is written, or nothing where the engine can't write it.
    @Test func animation() throws {
        try Sample.inFolder { folder in
            let it = try Recorded([TestDevice.picture], in: folder)
            it.recorder.setPreset(MovieCompressionPreset.named("QTCompressionOptionsLosslessAnimationVideo"), for: it.output.connections[0])
            it.record("a")
            it.rig.run(0..<45)
            it.record(nil)
            it.wait(for: "a")
            if it.told.contains("didFinish a") {
                #expect(try it.movie("a").tracks.map(\.codec) == ["rle "])
            } else {
                #expect(it.told == ["willStart a", "must a unknown", "willFinish a unknown", "failed a unknown"])
                #expect(it.causes.contains { $0 as? MovieError == .noCodec } && it.recorder.file == nil)
            }
        }
    }

    /// Cameras give YUV, with BT.709's matrix when they are large.
    @Test(arguments: [nil, "QTCompressionOptionsJPEGVideo", "QTCompressionOptionsSD480SizeH264Video"]) func yuv(_ preset: String?) throws {
        try Sample.inFolder { folder in
            let it = try Recorded([.pictures(width: 1280, height: 720, pixels: "420v")], in: folder)
            it.recorder.setPreset(preset.flatMap(MovieCompressionPreset.named), for: it.output.connections[0])
            it.recorder.maximumPictureSize = MovieSize(width: 320, height: 180)
            it.record("a")
            for frame in 0..<10 {
                it.rig.driver.give(CaptureSample(CapturePicture(width: 1280, height: 720, pixels: "420v", color: .bt709) {
                    // BT.709's red (230, 20, 20).
                    let buffer = PixelBuffer(width: 1280, height: 720, format: .nv12, color: .bt709)
                    buffer.withMutablePlane(0) { _ = $0.initializeMemory(as: UInt8.self, repeating: 71) }
                    buffer.withMutablePlane(1) { bytes in for index in bytes.indices { bytes[index] = index % 2 == 0 ? 107 : 220 } }
                    return buffer
                }, at: thirtieth(frame)), stream: 0)
            }
            it.rig.session.drain()
            it.record(nil)
            let movie = try it.movie("a")
            #expect(movie.naturalSize == MovieSize(width: 320, height: 180))
            #expect(try isNear(movie, [(5, Sample.red)]))
        }
    }

    @Test func pausing() throws {
        try Sample.inFolder { folder in
            let it = try Recorded(in: folder)
            it.recorder.pause()
            #expect(!it.recorder.isPaused, "there is no file")
            it.record("a")
            it.rig.run(0..<15)
            it.recorder.pause()
            it.recorder.pause()
            #expect(it.recorder.isPaused)
            it.rig.run(15..<30)
            #expect(it.recorder.recordedDuration == MovieTime(value: 15, scale: 30) && it.recorder.file != nil)
            it.recorder.resume()
            it.recorder.resume()
            it.rig.run(30..<45)
            // From the delegate it is exact: the picture it is told of is the last, or the first.
            it.received = { frame, isPicture in
                if isPicture, frame == 50 { it.recorder.pause() }
                if isPicture, frame == 60 { it.recorder.resume() }
            }
            it.rig.run(45..<70)
            it.recorder.pause()
            it.record(nil)
            let movie = try it.movie("a")
            // Red, blue, then six more red and ten green.
            #expect(it.told == ["willStart a", "didStart a", "paused a", "resumed a", "paused a", "resumed a", "paused a", "willFinish a", "didFinish a"])
            #expect(movie.tracks.first { $0.isVideo }?.sampleCount == 46 && abs(frames(movie) - 46) < 0.1)
            #expect(try isNear(movie, [(14, Sample.red), (15, Sample.blue), (29, Sample.blue), (30, Sample.red), (35, Sample.red), (36, Sample.green)]))
            let sound = try it.sound("a")
            guard case .sound(let tone) = TestDevice.tone(70 * 1600, at: 0).content else { return }
            let expected: [Float] = tone.part(0..<15 * 1600).samples + tone.part(30 * 1600..<51 * 1600).samples + tone.part(60 * 1600..<70 * 1600).samples
            #expect(sound == expected)
        }
    }

    /// Between two files nothing is lost, and the delegate says which gets the sample it has.
    @Test(arguments: [RecordingBuffer.newFile, .oldFile]) func switching(_ buffer: RecordingBuffer) throws {
        try Sample.inFolder { folder in
            let it = try Recorded(in: folder)
            it.record("a")
            it.received = { frame, isPicture in if isPicture, frame == 20 { it.record("b", buffer) } }
            it.rig.run(0..<40)
            it.record("c")
            it.rig.run(40..<50)
            it.rig.session.stop()
            let first = try it.movie("a"), second = try it.movie("b"), third = try it.movie("c")
            let most = buffer == .newFile ? 20 : 21
            func count(_ movie: Movie) -> Int? { movie.tracks.first { $0.isVideo }?.sampleCount }
            #expect(count(first) == most && count(second) == 40 - most && count(third) == 10)
            #expect(abs(frames(first) - Double(most)) < 0.1 && abs(frames(second) - Double(40 - most)) < 0.1)
            #expect(try isNear(first, [(14, Sample.red), (19, Sample.green)]) && isNear(second, [(0, Sample.green), (39 - most, Sample.blue)]))
            let all = try it.sound("a") + it.sound("b") + it.sound("c")
            guard case .sound(let given) = TestDevice.tone(50 * 1600, at: 0).content else { return }
            #expect(all == given.samples)
            // Finishing may take longer than going on, so that comes in at any time after.
            #expect(it.told.filter { !$0.hasPrefix("didFinish") } == [
                "willStart a", "didStart a", "willFinish a", "willStart b", "didStart b", "willFinish b", "willStart c", "didStart c", "willFinish c"])
            #expect(it.recorder.file == nil && it.rig.errors.isEmpty)
        }
    }

    @Test func maximumDuration() throws {
        try Sample.inFolder { folder in
            // Without an answer it stops exactly there.
            let it = try Recorded(in: folder)
            it.recorder.maximumDuration = MovieTime(value: 1, scale: 2)
            it.record("a")
            it.rig.run(0..<20)
            #expect(try it.movie("a").tracks.first { $0.isVideo }?.sampleCount == 15 && it.sound("a").count == 48000)
            #expect(it.told == ["willStart a", "didStart a", "should a maximumDuration", "willFinish a maximumDuration", "didFinish a maximumDuration"])
            #expect(it.recorder.file == nil)

            // No means that it goes on, and isn't asked again.
            it.answer = false
            it.record("b")
            it.rig.run(20..<60)
            it.record(nil)
            #expect(try it.movie("b").tracks.first { $0.isVideo }?.sampleCount == 40)
            #expect(it.told.dropFirst(5) == ["willStart b", "didStart b", "should b maximumDuration", "willFinish b", "didFinish b"])

            // Yes means that another file can be given, and else that it stops.
            it.answer = true
            it.must = { if it.recorder.file == it.url("c") { it.record("d") } }
            it.record("c")
            it.rig.run(60..<100)
            #expect(try it.movie("c").tracks.first { $0.isVideo }?.sampleCount == 15 && it.movie("d").tracks.first { $0.isVideo }?.sampleCount == 15)
            #expect(it.told.dropFirst(10).filter { !$0.hasPrefix("didFinish") } == [
                "willStart c", "didStart c", "should c maximumDuration", "must c maximumDuration", "willFinish c maximumDuration",
                "willStart d", "didStart d", "should d maximumDuration", "must d maximumDuration", "willFinish d maximumDuration"])
        }
    }

    @Test func maximumSizeAndFullDisk() throws {
        try Sample.inFolder { folder in
            let it = try Recorded(in: folder)
            it.recorder.maximumSize = 200_000
            it.record("a")
            it.rig.run(0..<60)
            let size = try FileManager.default.attributesOfItem(atPath: { it.wait(for: "a"); return it.url("a").path }())[.size] as? Int ?? 0
            #expect(size > 200_000 && size < 260_000 && it.told.contains("willFinish a maximumFileSize"))
            it.recorder.maximumSize = 0
            it.recorder.room = { _ in 1000 }
            it.record("b")
            it.rig.run(60..<120)
            it.wait(for: "b")
            #expect(it.told.contains("must b diskFull") && it.told.contains("willFinish b diskFull"))
        }
    }

    @Test func interruptions() throws {
        try Sample.inFolder { folder in
            let it = try Recorded(in: folder)
            // Other pictures.
            it.record("a")
            it.rig.run(0..<10)
            it.must = { if it.recorder.file == it.url("a") { it.record("b") } }
            it.rig.driver.give(TestDevice.frame(Sample.red, at: thirtieth(10), width: 32, height: 16), stream: 0)
            it.rig.driver.give(TestDevice.tone(1600, at: 16000), stream: 1)
            it.rig.driver.give(TestDevice.frame(Sample.red, at: thirtieth(11), width: 32, height: 16), stream: 0)
            it.rig.driver.give(TestDevice.tone(1600, at: 17600), stream: 1)
            it.rig.session.drain()
            #expect(try it.movie("a").tracks.first { $0.isVideo }?.sampleCount == 10)
            #expect(it.told.prefix(4) == ["willStart a", "didStart a", "must a mediaChanged", "willFinish a mediaChanged"])
            // Lost pictures end it only if the delegate says so.
            it.rig.driver.give(TestDevice.frame(Sample.red, at: thirtieth(20), width: 32, height: 16, followsLoss: true), stream: 0)
            it.rig.driver.give(TestDevice.tone(1600, at: 32000), stream: 1)
            it.rig.session.drain()
            #expect(it.told.last == "should b mediaDiscontinuity" && it.recorder.file == it.url("b"))
            // Another input.
            let device = CaptureDevice(TestDevice([TestDevice.picture], id: "other"))
            try device.open()
            try it.rig.session.add(CaptureInput(device))
            let second = try it.movie("b")
            #expect(second.naturalSize == MovieSize(width: 32, height: 16) && abs(frames(second) - 11) < 0.1)
            // Where nothing came the sound is silent.
            #expect(try it.sound("b")[3200 * 2..<3200 * 10].allSatisfy { $0 == 0 })
            #expect(it.told.contains("must b sessionChanged") && it.told.contains("willFinish b sessionChanged"))
        }
        try Sample.inFolder { folder in
            let it = try Recorded(in: folder)
            it.record("a")
            it.rig.run(0..<10)
            it.rig.driver.isConnected = false
            it.rig.device.disconnect()
            it.rig.session.drain()
            #expect(try it.movie("a").tracks.first { $0.isVideo }?.sampleCount == 10)
            #expect(it.told == ["willStart a", "didStart a", "must a deviceDisconnected", "willFinish a deviceDisconnected", "didFinish a deviceDisconnected"])
            #expect(it.rig.errors == [.deviceDisconnected])
        }
    }

    @Test func nothingAndNowhere() throws {
        try Sample.inFolder { folder in
            let it = try Recorded(in: folder)
            it.record("a")
            it.record(nil)
            it.wait(for: "a")
            #expect(it.told == ["willFinish a noDataCaptured", "failed a noDataCaptured"])
            it.record("missing/b")
            it.rig.run(0..<40)
            it.wait(for: "b")
            #expect(it.told.dropFirst(2) == ["willStart b", "must b unknown", "willFinish b unknown", "failed b unknown"] && it.recorder.file == nil)
        }
    }

    /// Sound that starts later, or whose clock is a little off, stays in time.
    @Test func timing() throws {
        try Sample.inFolder { folder in
            let it = try Recorded(in: folder)
            it.record("a")
            for frame in 0..<30 {
                it.rig.driver.give(TestDevice.frame(Sample.red, at: thirtieth(frame)), stream: 0)
                if frame >= 6 {
                    guard case .sound(let sound) = TestDevice.tone(1600, at: frame * 1600).content else { return }
                    it.rig.driver.give(CaptureSample(sound, at: MediaTime(value: Int64(frame * 1600 + frame % 3 * 100), timescale: 48000)), stream: 1)
                }
            }
            it.rig.session.drain()
            it.rig.session.stop()
            let sound = try it.sound("a")
            #expect(sound[..<(6 * 3200)].allSatisfy { $0 == 0 } && sound.count == 30 * 3200)
            guard case .sound(let given) = TestDevice.tone(24 * 1600, at: 6 * 1600).content else { return }
            #expect(Array(sound[(6 * 3200)...]) == given.samples)
        }
    }
}
