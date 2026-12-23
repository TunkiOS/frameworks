import Foundation
import Testing
import AVFAudioPrivate

private func tone(_ frequency: Double, rate: Double, frames: Int, size: Double = 1) -> [Double] {
    (0..<frames).map { size * sin(2 * .pi * frequency * Double($0) / rate) }
}
private func power(_ samples: some Collection<Float>) -> Float { (samples.reduce(0) { $0 + $1 * $1 } / Float(max(1, samples.count))).squareRoot() }
private func near(_ a: Float, _ b: Float, _ by: Float = 0.001) -> Bool { abs(a - b) <= by }
private func file(_ name: String) -> URL { FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString)-\(name)") }
private let stereo = BusShape(rate: 44100, channels: 2)

/// A graph whose last node hears a mixer.
private struct Bench {
    let graph = Graph(output: OutputNode()), mixer = MixerNode()
    init() {
        graph.attach(mixer)
        graph.connect(mixer, bus: 0, to: [(graph.output, 0)], shape: stereo)
    }
    func constant(_ values: [Float], bus: Int = 0) -> SourceNode {
        let shape = BusShape(rate: 44100, channels: values.count)
        let node = SourceNode(shape: shape) { frames, _, _ in values.map { [Float](repeating: $0, count: frames) } }
        graph.attach(node)
        graph.connect(node, bus: 0, to: [(mixer, bus)], shape: shape)
        return node
    }
}

@Suite struct FormatTests {
    @Test func commonFormats() {
        let float = StreamFormat(.float32, sampleRate: 44100, channels: 2, isInterleaved: false)
        #expect(float.flags == 41 && float.bytesPerFrame == 4 && float.isStandard && float.blocks == 2 && float.stride == 1)
        let short = StreamFormat(.int16, sampleRate: 48000, channels: 2, isInterleaved: true)
        #expect(short.flags == 12 && short.bytesPerFrame == 4 && short.common == .int16 && short.stride == 2)
        let none = StreamFormat(.other, sampleRate: 44100, channels: 2, isInterleaved: false)
        #expect(none.channels == 0 && none.sampleRate == 0 && none.isInterleaved)
    }
    @Test func settings() {
        var settings = FormatSettings()
        let plain = settings.format
        #expect(plain.sampleRate == 8000 && plain.channels == 1 && plain.bits == 16 && plain.common == .int16)
        (settings.bits, settings.isBigEndian, settings.channels) = (24, true, 2)
        #expect(settings.format.flags == 14 && settings.format.bytesPerFrame == 6)
        (settings.bits, settings.isBigEndian) = (8, false)
        #expect(settings.format.flags == 8)
    }
    @Test func layouts() {
        #expect(ChannelLayoutTag.channels(ChannelLayoutTag.stereo) == 2)
        #expect(ChannelLayoutTag.channels(tag: ChannelLayoutTag.usesBitmap, bitmap: 3, descriptions: 0) == 2)
        #expect(ChannelLayoutTag.canonical(tag: ChannelLayoutTag.usesBitmap, bitmap: 3) == ChannelLayoutTag.stereo)
    }
    @Test func wholeNumbers() throws {
        let layout = try #require(SampleLayout(StreamFormat(.int16, sampleRate: 44100, channels: 1, isInterleaved: true)))
        let bytes = layout.bytes([[1, -1, 0.5 / 32768, -1.5 / 32768, 0.25, 3]])
        let values = bytes.withUnsafeBytes { Array($0.bindMemory(to: Int16.self)) }
        #expect(values == [32767, -32768, 1, -2, 8192, 32767])
    }
    @Test(arguments: [8, 16, 24, 32] as [UInt32], [false, true]) func roundTrips(bits: UInt32, isBig: Bool) throws {
        let layout = try #require(SampleLayout(StreamFormat(pcm: bits, isFloat: false, isBigEndian: isBig, isInterleaved: true, sampleRate: 1, channels: 2)))
        let samples = [[0, 0.5, -0.5, -1], [0.25, -0.25, 0.75, 0]]
        #expect(layout.read(layout.bytes(samples)) == samples)
    }
}

@Suite struct ResamplerTests {
    @Test func sameRateIsUntouched() {
        let samples = [tone(1000, rate: 44100, frames: 500)]
        #expect(Resampler.convert(samples, step: 1) == samples)
    }
    @Test(arguments: [0.5, 2.0, 44100.0 / 48000]) func keepsTones(step: Double) {
        let rate = 44100.0, out = Resampler.convert([tone(1000, rate: rate, frames: 8820)], step: step)[0], wanted = tone(1000, rate: rate / step, frames: out.count)
        #expect(out.count == Int((8820 / step).rounded(.up)))
        let middle = 200..<(out.count - 200)
        #expect(middle.allSatisfy { abs(out[$0] - wanted[$0]) < 0.001 })
    }
    @Test func piecesMakeTheSameWhole() {
        let samples = tone(700, rate: 44100, frames: 6000), whole = Resampler.convert([samples], step: 1.5)[0]
        var resampler = Resampler(channels: 1, step: 1.5), out: [Double] = []
        for start in stride(from: 0, to: 6000, by: 250) {
            resampler.push([Array(samples[start..<start + 250])])
            out += resampler.pull(1000)[0]
        }
        resampler.end()
        out += resampler.pull(10000)[0]
        #expect(out == whole && resampler.isFinished)
    }
    @Test func shortageIsEnough() {
        var resampler = Resampler(channels: 1, step: 1.3)
        for _ in 0..<20 {
            resampler.push([[Double](repeating: 0, count: resampler.shortage(for: 333))])
            #expect(resampler.pull(333)[0].count == 333)
        }
    }
    @Test func stretchingKeepsThePitch() {
        var stretcher = TimeStretcher(channels: 1, rate: 2, sampleRate: 44100), out: [Float] = []
        stretcher.push([tone(441, rate: 44100, frames: 44100).map { Float($0) }])
        stretcher.end()
        while let piece = stretcher.pull() { out += piece[0] }
        #expect(abs(out.count - 22050) < 900)
        let middle = out[4000..<18000], crossings = zip(middle, middle.dropFirst()).filter { $0 <= 0 && $1 > 0 }.count
        #expect(abs(crossings - 140) <= 2)
        #expect(near(power(middle), 0.707, 0.03))
    }
}

@Suite struct FileTests {
    @Test(arguments: ["a.wav", "a.aiff", "a.caf", "a"], [16, 24, 32] as [UInt32]) func linearPCM(name: String, bits: UInt32) throws {
        let url = file(name)
        defer { try? FileManager.default.removeItem(at: url) }
        let samples = [(0..<1001).map { Double($0 % 64) / 64 }, (0..<1001).map { -Double($0 % 32) / 32 }]
        let writer = try SoundFileWriter(url, format: StreamFormat(pcm: bits, isFloat: false, isInterleaved: true, sampleRate: 22050, channels: 2))
        try writer.write(samples)
        try writer.write(samples)
        #expect(writer.length == 2002)
        writer.close()
        let reader = try SoundFileReader(url)
        #expect(reader.length == 2002 && reader.format.sampleRate == 22050 && reader.format.bits == bits && reader.kind == writer.kind)
        #expect(try reader.read(from: 1001, frames: 5000) == samples)
        #expect(try reader.read(from: 5000, frames: 10) == [[], []])
    }
    @Test func bytesOfAWave() throws {
        let url = file("a.wav")
        defer { try? FileManager.default.removeItem(at: url) }
        let writer = try SoundFileWriter(url, format: StreamFormat(.int16, sampleRate: 8000, channels: 1, isInterleaved: true))
        try writer.write([[0, 0.5]])
        writer.close()
        let bytes = [UInt8](try Data(contentsOf: url))
        #expect(bytes == Array("RIFF".utf8) + [40, 0, 0, 0] + Array("WAVEfmt ".utf8) + [16, 0, 0, 0, 1, 0, 1, 0, 0x40, 0x1f, 0, 0, 0x80, 0x3e, 0, 0, 2, 0, 16, 0] + Array("data".utf8) + [4, 0, 0, 0, 0, 0, 0, 0x40])
    }
    @Test func aiffIsBigEndian() throws {
        let url = file("a.aif")
        defer { try? FileManager.default.removeItem(at: url) }
        let writer = try SoundFileWriter(url, format: StreamFormat(.int16, sampleRate: 44100, channels: 1, isInterleaved: true))
        #expect(writer.kind == .aifc && writer.format.flags == 14)
    }
    @Test func errors() {
        #expect(throws: SoundFileError.notFound) { try SoundFileReader(file("missing.wav")) }
        #expect(throws: SoundFileError.unknownKind) { try SoundFileReader(Data("no sound at all here".utf8)) }
        #expect(throws: SoundFileError.endOfFile) { try SoundFileReader(Data()) }
        let aac = StreamFormat(sampleRate: 44100, formatID: fourCharacters("aac "), flags: 0, bytesPerPacket: 0, framesPerPacket: 0, bytesPerFrame: 0, channels: 1, bits: 0)
        #expect(throws: SoundFileError.unsupportedFormat) { try SoundFileWriter(file("a.wav"), format: aac) }
        #expect(throws: SoundFileError.notFound) { try SoundFileWriter(URL(fileURLWithPath: "/no/such/folder/a.wav"), format: StreamFormat(.int16, sampleRate: 44100, channels: 1, isInterleaved: true)) }
    }
    #if os(macOS) || os(Linux)
    @Test(arguments: ["alac", "aac "]) func coded(codec: String) throws {
        let url = file("a.m4a")
        defer { try? FileManager.default.removeItem(at: url) }
        let format = StreamFormat(sampleRate: 44100, formatID: fourCharacters(codec), flags: 0, bytesPerPacket: 0, framesPerPacket: 0, bytesPerFrame: 0, channels: 1, bits: 0)
        let samples = tone(440, rate: 44100, frames: 20000, size: 0.5)
        let writer = try SoundFileWriter(url, format: format)
        try writer.write([samples])
        writer.close()
        let reader = try SoundFileReader(url)
        #expect(reader.kind == .mpeg4 && reader.format.formatID == format.formatID && !reader.cookie.isEmpty)
        #expect(abs(reader.length - 20000) <= 1024)
        let whole = try reader.read(from: 0, frames: 20000)[0], part = try reader.read(from: 9000, frames: 500)[0]
        try #require(whole.count >= 15000 && part.count == 500)
        let wholeErrors = (5000..<15000).map { abs(whole[$0] - samples[$0]) }, partErrors = (0..<500).map { abs(part[$0] - samples[9000 + $0]) }
        if codec == "alac" {
            let worst = max(wholeErrors.max()!, partErrors.max()!)
            #expect(worst < 0.0001)
        } else {
            // How far single samples stray depends on the encoder's version, so this is the root of the mean square.
            // Sound that is late by one sample already has 0.022.
            func strays(_ errors: [Double]) -> Double { (errors.reduce(0) { $0 + $1 * $1 } / Double(errors.count)).squareRoot() }
            let wholeStrays = strays(wholeErrors), partStrays = strays(partErrors)
            #expect(wholeStrays < 0.02)
            #expect(partStrays < 0.02)
        }
    }
    @Test func packets() throws {
        let pcm = StreamFormat(.float32, sampleRate: 44100, channels: 1, isInterleaved: false)
        let aac = StreamFormat(sampleRate: 44100, formatID: fourCharacters("aac "), flags: 0, bytesPerPacket: 0, framesPerPacket: 1024, bytesPerFrame: 0, channels: 1, bits: 0)
        let coder = try #require(PacketCoder(from: pcm, to: aac))
        var packets = try coder.encode([tone(440, rate: 44100, frames: 10240, size: 0.5).map { Float($0) }])
        packets += try coder.encode(nil)
        #expect(packets.count >= 10 && coder.framesPerPacket == 1024 && !coder.cookie.isEmpty)
        let back = try #require(PacketCoder(from: aac, to: pcm, cookie: coder.cookie))
        var samples: [Float] = []
        for packet in packets { samples += try back.decode(packet)[0] }
        samples += try back.decode(nil).first ?? []
        #expect(samples.count >= 10240 && near(power(samples[4000..<8000]), 0.3535, 0.01))
        #expect(PacketCoder(from: pcm, to: pcm) == nil)
    }
    #endif
}

@Suite struct EffectTests {
    @Test func newBands() {
        let bands = FilterBand.bands(3)
        #expect(near(bands[0].frequency, 40, 0.1) && near(bands[1].frequency, 57.8, 0.1) && near(bands[2].frequency, 83.5, 0.1))
        #expect(bands[0].isBypassed && bands[0].bandwidth == 0.5 && bands[0].kind == .parametric)
    }
    @Test func responses() {
        func band(_ kind: FilterKind, gain: Float = 6) -> FilterBand {
            var band = FilterBand(frequency: 1000)
            (band.kind, band.gain, band.bandwidth, band.isBypassed) = (kind, gain, 1, false)
            return band
        }
        func at(_ kind: FilterKind, _ frequency: Double) -> Double { band(kind).response(at: frequency, rate: 44100) }
        #expect(abs(at(.parametric, 1000) - 6) < 0.01 && abs(at(.parametric, 50)) < 0.05)
        #expect(abs(at(.lowPass, 1000) + 3.01) < 0.01 && at(.lowPass, 10000) < -35)
        #expect(abs(at(.highPass, 1000) + 3.01) < 0.01 && at(.highPass, 100) < -35)
        #expect(abs(at(.bandPass, 1000)) < 0.01 && at(.bandStop, 1000) < -60)
        #expect(abs(at(.lowShelf, 1000) - 3) < 0.01 && abs(at(.lowShelf, 20) - 6) < 0.05 && abs(at(.highShelf, 20000) - 6) < 0.05)
    }
    @Test func filterMatchesItsResponse() {
        let equalizer = Equalizer(bands: 1)
        (equalizer.bands[0].kind, equalizer.bands[0].frequency, equalizer.bands[0].isBypassed) = (.lowPass, 1000, false)
        var samples = [tone(2000, rate: 44100, frames: 44100).map { Float($0) }]
        equalizer.process(&samples, rate: 44100)
        #expect(near(20 * log10(power(samples[0][20000...]) / 0.7071), Float(equalizer.bands[0].response(at: 2000, rate: 44100)), 0.05))
    }
    @Test func echoes() {
        let echo = Echo()
        (echo.time, echo.cutoff) = (0.01, 22000)
        var samples = silence(1, 2000)
        samples[0][0] = 1
        echo.process(&samples, rate: 44100)
        #expect(near(samples[0][0], 0.7071) && samples[0][1..<440].allSatisfy { $0 == 0 })
        let first = samples[0][441..<800].reduce(0, +), second = samples[0][882..<1200].reduce(0, +)
        #expect(near(first, 0.7071, 0.01) && near(second, 0.3535, 0.01))
    }
    @Test(arguments: 0...12) func roomsDieAway(preset: Int) {
        let reverb = Reverb()
        reverb.preset = preset
        var samples = silence(2, 44100 * 8)
        samples[0][0] = 1
        samples[1][0] = 1
        reverb.process(&samples, rate: 44100)
        let start = power(samples[0][0..<10000]), end = power(samples[0][330_000...])
        #expect(start > 0.001 && end < start / 100)
    }
    @Test(arguments: 0..<22) func distortionsStayInBounds(preset: Int) {
        let distortion = Distortion()
        (distortion.preset, distortion.mix, distortion.preGain) = (preset, 100, 10)
        var samples = [tone(300, rate: 44100, frames: 9000).map { Float($0) }]
        distortion.process(&samples, rate: 44100)
        #expect(samples[0].allSatisfy { abs($0) < 2 } && power(samples[0]) > 0.05)
    }
}

@Suite struct GraphTests {
    @Test func pans() {
        var settings = MixSettings()
        settings.pan = 0.5
        #expect(settings.gains(from: 2, to: 2) == [0.5, 0, 0, 1])
        let mono = settings.gains(from: 1, to: 2)
        #expect(near(mono[0], 0.38268) && near(mono[1], 0.92388))
        settings = MixSettings()
        #expect(settings.gains(from: 1, to: 2).allSatisfy { near($0, 0.70711) } && settings.gains(from: 2, to: 1).allSatisfy { near($0, 0.70711) })
        settings.volume = -1
        #expect(settings.gains(from: 1, to: 1) == [0])
    }
    @Test func mixes() {
        let bench = Bench()
        _ = bench.constant([0.25])
        _ = bench.constant([0.1, 0.2], bus: 4)
        let out = bench.graph.render(100, shape: stereo)
        #expect(near(out[0][50], 0.17678 + 0.1) && near(out[1][50], 0.17678 + 0.2) && bench.graph.time == 100)
    }
    @Test func volumeChangesSlide() {
        let bench = Bench(), node = bench.constant([1, 1])
        #expect(bench.graph.render(10, shape: stereo)[0].allSatisfy { $0 == 1 })
        node.settings.volume = 0
        let out = bench.graph.render(2000, shape: stereo)[0]
        #expect(near(out[441], 0.6, 0.002) && near(out[882], 0.2, 0.002) && out[1200] == 0)
    }
    @Test func fansOut() {
        let graph = Graph(output: OutputNode()), mixer = MixerNode(), other = MixerNode()
        for node in [mixer, other] { graph.attach(node) }
        graph.connect(mixer, bus: 0, to: [(graph.output, 0)], shape: stereo)
        var count: Float = 0
        let source = SourceNode(shape: stereo) { frames, _, _ in
            let block = (0..<frames).map { _ in count += 1; return count }
            return [block, block]
        }
        graph.attach(source)
        graph.attach(other)
        graph.connect(other, bus: 0, to: [(mixer, 1)], shape: stereo)
        graph.connect(source, bus: 0, to: [(mixer, 0), (other, 0)], shape: stereo)
        #expect(graph.render(3, shape: stereo)[0] == [2, 4, 6] && graph.render(2, shape: stereo)[1] == [8, 10])
        graph.detach(other)
        #expect(source.outputs[0]?.count == 1 && graph.render(1, shape: stereo)[0] == [6])
    }
    @Test func taps() async {
        let bench = Bench()
        _ = bench.constant([0.5, 0.5])
        let heard: [(Int, Int64)] = await withCheckedContinuation { continuation in
            var blocks: [(Int, Int64)] = []
            bench.mixer.taps[0] = GraphTap(frames: 300) { samples, time in
                blocks.append((samples[0].count, time))
                if blocks.count == 2 { continuation.resume(returning: blocks) }
            }
            for _ in 0..<7 { _ = bench.graph.render(100, shape: stereo) }
        }
        #expect(heard[0] == (300, 0) && heard[1] == (300, 300))
    }
    @Test func speeds() {
        let bench = Bench(), tape = TimeNode(isTape: true)
        let source = SourceNode(shape: stereo) { frames, time, _ in Planes(repeating: [Float](repeating: 0.5, count: frames), count: 2) }
        bench.graph.attach(source)
        bench.graph.attach(tape)
        bench.graph.connect(source, bus: 0, to: [(tape, 0)], shape: stereo)
        bench.graph.connect(tape, bus: 0, to: [(bench.mixer, 0)], shape: stereo)
        #expect(bench.graph.render(100, shape: stereo)[0].allSatisfy { $0 == 0.5 })
        tape.rate = 2
        _ = bench.graph.render(500, shape: stereo)
        #expect(bench.graph.render(500, shape: stereo)[0].allSatisfy { near($0, 0.5) })
    }
    @Test func ratesMeet() {
        let bench = Bench(), slow = BusShape(rate: 22050, channels: 1)
        var place = 0
        let source = SourceNode(shape: slow) { frames, _, _ in
            defer { place += frames }
            return [(0..<frames).map { Float(sin(2 * .pi * 441 * Double(place + $0) / 22050)) }]
        }
        bench.graph.attach(source)
        bench.graph.connect(source, bus: 0, to: [(bench.mixer, 0)], shape: slow)
        let out = bench.graph.render(4000, shape: stereo)[0]
        #expect((500..<3500).allSatisfy { near(out[$0], Float(0.70711 * sin(2 * .pi * 441 * Double($0) / 44100)), 0.002) })
    }
}

@Suite struct SpaceTests {
    @Test func distances() {
        var model = DistanceModel()
        #expect(near(model.gain(4), 0.25) && model.gain(0.2) == 1)
        (model.model, model.rolloff) = (1, 2)
        #expect(near(model.gain(4), 0.0625))
        (model.model, model.rolloff, model.maximum) = (3, 1, 11)
        #expect(near(model.gain(6), 0.5) && model.gain(50) == 0)
    }
    @Test func spatialPanning() {
        let listener = Listener()
        let ahead = listener.pan(Vector(0, 0, -2)), right = listener.pan(Vector(3, 0, 0)), behind = listener.pan(Vector(0, 0, 2))
        #expect(near(ahead.left, 0.70711) && near(ahead.right, 0.70711) && ahead.distance == 2)
        #expect(near(right.left, 0) && near(right.right, 1) && near(behind.left, 0.70711))
        let part = listener.pan(Vector(sin(.pi / 9), 0, -cos(.pi / 9)))
        #expect(near(part.left, cos(65 * .pi / 180)) && near(part.right, sin(65 * .pi / 180)))
    }
    @Test func facing() {
        let turned = Facing(yaw: 90, pitch: 0, roll: 0)
        #expect(near(turned.forward.x, 1) && near(turned.forward.z, 0) && near(turned.up.y, 1))
        let angles = Facing(yaw: 30, pitch: 20, roll: 10).angles
        #expect(near(angles.yaw, 30, 0.01) && near(angles.pitch, 20, 0.01) && near(angles.roll, 10, 0.01))
    }
    @Test func muffling() {
        func level(_ frequency: Double, _ decibels: Float) -> Float {
            let graph = Graph(output: OutputNode()), environment = EnvironmentNode(), shape = BusShape(rate: 44100, channels: 1)
            var place = 0
            let source = SourceNode(shape: shape) { frames, _, _ in
                defer { place += frames }
                return [(0..<frames).map { Float(sin(2 * .pi * frequency * Double(place + $0) / 44100)) }]
            }
            source.settings.obstruction = decibels
            graph.attach(environment)
            graph.attach(source)
            graph.connect(source, bus: 0, to: [(environment, 0)], shape: shape)
            graph.connect(environment, bus: 0, to: [(graph.output, 0)], shape: stereo)
            return 20 * log10(power(graph.render(20000, shape: stereo)[0][10000...]) / 0.5)
        }
        #expect(near(level(100, 0), 0, 0.05) && near(level(100, -40), -5, 0.15) && near(level(2280, -40), -11, 0.4))
    }
}

@Suite struct PlayerTests {
    private func numbers(_ range: Range<Int>) -> SampleSource { SampleSource(Planes(repeating: range.map { Float($0) }, count: 2)) }
    private func player(_ bench: Bench) -> PlayerNode {
        let player = PlayerNode()
        bench.graph.attach(player)
        bench.graph.connect(player, bus: 0, to: [(bench.mixer, 0)], shape: stereo)
        return player
    }
    @Test func timeline() {
        let bench = Bench(), player = player(bench)
        player.schedule(numbers(1..<4), at: nil, options: [], done: nil)
        player.schedule(numbers(10..<12), at: 5, options: [], done: nil)
        #expect(bench.graph.render(2, shape: stereo)[0] == [0, 0] && player.playerTime(2) == nil)
        player.play()
        #expect(bench.graph.render(8, shape: stereo)[0] == [1, 2, 3, 0, 0, 10, 11, 0])
        #expect(player.playerTime(10) == 8 && player.graphTime(8) == 10)
        player.pause()
        #expect(bench.graph.render(2, shape: stereo)[0] == [0, 0] && player.playedFrames == 8)
        player.play()
        _ = bench.graph.render(1, shape: stereo)
        #expect(player.playedFrames == 9)
        player.stop()
        #expect(player.playedFrames == 0 && player.playerTime(0) == nil)
    }
    @Test func loops() {
        let bench = Bench(), player = player(bench)
        player.schedule(numbers(1..<4), at: nil, options: .loops, done: nil)
        player.play()
        #expect(bench.graph.render(5, shape: stereo)[0] == [1, 2, 3, 1, 2])
        player.schedule(numbers(7..<9), at: nil, options: .interruptsAtLoop, done: nil)
        #expect(bench.graph.render(4, shape: stereo)[0] == [3, 7, 8, 0])
        player.schedule(numbers(1..<4), at: nil, options: .loops, done: nil)
        #expect(bench.graph.render(2, shape: stereo)[0] == [1, 2])
        player.schedule(numbers(7..<9), at: nil, options: .interrupts, done: nil)
        #expect(bench.graph.render(3, shape: stereo)[0] == [7, 8, 0])
    }
    @Test func startsLater() {
        let bench = Bench(), player = player(bench)
        player.schedule(numbers(1..<4), at: nil, options: [], done: nil)
        player.play(at: 3)
        #expect(bench.graph.render(2, shape: stereo)[0] == [0, 0] && bench.graph.render(3, shape: stereo)[0] == [0, 1, 2])
    }
    @Test func tellsWhenDone() async {
        let bench = Bench(), player = player(bench)
        await withCheckedContinuation { continuation in
            player.schedule(numbers(1..<4), at: nil, options: []) { continuation.resume() }
            player.play()
            _ = bench.graph.render(4, shape: stereo)
        }
        await withCheckedContinuation { continuation in
            player.schedule(numbers(1..<4), at: nil, options: []) { continuation.resume() }
            player.stop()
        }
    }
    @Test func soundPlayer() throws {
        let url = file("a.wav")
        defer { try? FileManager.default.removeItem(at: url) }
        let writer = try SoundFileWriter(url, format: StreamFormat(.float32, sampleRate: 44100, channels: 2, isInterleaved: true))
        try writer.write([[Double](repeating: 0.5, count: 100), [Double](repeating: 0.25, count: 100)])
        writer.close()
        let player = SoundPlayer(try SoundFileReader(url))
        var ends = 0
        player.finished = { _ in ends += 1 }
        player.loops = 1
        #expect(player.render(10, shape: stereo)[0] == [Float](repeating: 0, count: 10))
        player.play(rate: 44100)
        let out = player.render(150, shape: stereo)
        #expect(out[0].allSatisfy { $0 == 0.5 } && out[1][149] == 0.25 && near(Float(player.time), 50.0 / 44100, 1e-6))
        #expect(near(player.levels[0].peak, -6.0206) && near(player.levels[1].average, -12.0412))
        let end = player.render(100, shape: stereo)[0]
        #expect(end[49] == 0.5 && end[50] == 0 && ends == 1 && !player.isPlaying && player.time == 0)
        player.time = 99
        #expect(player.time == player.duration)
    }
}

@Suite struct InstrumentTests {
    @Test func plainTone() {
        let bench = Bench(), node = InstrumentNode()
        bench.graph.attach(node)
        bench.graph.connect(node, bus: 0, to: [(bench.mixer, 0)], shape: stereo)
        node.send(.noteOn(note: 69, velocity: 100, channel: 0))
        let out = bench.graph.render(22050, shape: stereo)[0][2205...]
        let crossings = zip(out, out.dropFirst()).filter { $0 <= 0 && $1 > 0 }.count
        #expect(abs(crossings - 198) <= 1 && near(out.max()!, 0.2676, 0.002))
        node.send(.noteOff(note: 69, channel: 0))
        _ = bench.graph.render(8820, shape: stereo)
        #expect(bench.graph.render(100, shape: stereo)[0].allSatisfy { $0 == 0 })
    }
    @Test func messages() {
        #expect(InstrumentMessage(status: 0x93, 60, 100) == .noteOn(note: 60, velocity: 100, channel: 3))
        #expect(InstrumentMessage(status: 0x90, 60, 0) == .noteOff(note: 60, channel: 0))
        #expect(InstrumentMessage(status: 0xe0, 0, 64) == .pitchBend(8192, channel: 0) && InstrumentMessage(status: 0xf8, 0, 0) == nil)
        #expect(InstrumentSample.note(named: "Piano C3") == 60 && InstrumentSample.note(named: "Bass-F#1") == 42 && InstrumentSample.note(named: "kick") == 60)
    }
}

@Suite struct SequenceTests {
    private func note(_ key: UInt32, _ duration: Double = 1) -> MusicEvent { .note(channel: 0, key: key, velocity: 100, release: 64, duration: duration) }

    @Test func editing() {
        let track = MusicTrack()
        for beat in 0..<4 { track.add(note(60 + UInt32(beat)), at: Double(beat)) }
        #expect(track.length == 4 && !track.add(.tempo(90), at: 0) && track.loopRange == BeatRange(start: 0, length: 0))
        track.length = 1
        #expect(track.length == 4)
        track.cut(BeatRange(start: 1, length: 1))
        #expect(track.entries.map(\.beat) == [0, 1, 2])
        track.clear(BeatRange(start: 0, length: 1))
        #expect(track.entries.map(\.beat) == [1, 2])
        track.move(BeatRange(start: 1, length: 1), by: 4)
        #expect(track.entries.map(\.beat) == [2, 5])
        let other = MusicTrack()
        other.add(note(40), at: 0)
        track.copy(BeatRange(start: 0, length: 3), from: other, to: 2, isInserted: true)
        #expect(track.entries.map(\.beat) == [2, 5, 8])
        track.copy(BeatRange(start: 0, length: 3), from: other, to: 0, isInserted: false)
        #expect(track.entries.map(\.beat) == [0, 2, 5, 8])
        track.visit(BeatRange(start: 0, length: 3)) { $0.beat == 0 ? nil : .init(beat: 7, event: $0.event) }
        #expect(track.entries.map(\.beat) == [5, 7, 8])
    }
    @Test func tempo() {
        let sequence = MusicSequence()
        #expect(sequence.tempo.seconds(2) == 1)
        sequence.tempoTrack.add(.tempo(60), at: 2)
        #expect(sequence.tempo.seconds(3) == 2 && sequence.tempo.beats(2) == 3)
    }
    @Test func midiFiles() {
        let sequence = MusicSequence(), track = sequence.addTrack()
        sequence.tempoTrack.add(.tempo(90), at: 0)
        track.add(.meta(type: 3, data: Array("Song".utf8)), at: 0)
        track.add(.program(channel: 1, number: 5), at: 0)
        track.add(note(60, 0.5), at: 1)
        track.add(.pitchBend(channel: 0, value: 8192), at: 1.5)
        track.add(.systemExclusive([0xf0, 1, 2, 0xf7]), at: 2)
        let data = sequence.file(), read = MusicSequence()
        #expect([UInt8](data.prefix(14)) == Array("MThd".utf8) + [0, 0, 0, 6, 0, 1, 0, 2, 1, 0xe0])
        #expect(read.load(data) && read.tracks.count == 1 && read.tracks[0].entries == track.entries && read.resolution == 480)
        #expect(abs(read.tempo.firstTempo - 90) < 0.001 && read.information.contains { $0.key == "title" && $0.value as? String == "Song" })
        #expect(!read.load(Data("nothing".utf8)) && read.tracks.count == 1)
        #expect(read.load(data, channelsToTracks: true) && read.tracks.count == 3)
    }
    @Test func playing() {
        let sequence = MusicSequence(), track = sequence.addTrack(), player = SequencePlayer(sequence)
        track.add(note(60, 1), at: 0)
        track.add(note(62, 1), at: 1)
        (track.isLooping, track.loops, track.loopRange) = (true, 2, BeatRange(start: 0, length: 2))
        player.start()
        var starts: [Double] = [], ends: [Double] = []
        for block in 0..<20 { player.advance(0.25) { _, _, delay, _ in starts.append(Double(block) * 0.25 + delay) } end: { _, _, delay in ends.append(Double(block) * 0.25 + delay) } }
        #expect(starts == [0, 0.5, 1, 1.5] && ends == [0.5, 1, 1.5, 2] && player.position == 10)
        track.isMuted = true
        player.position = 0
        player.advance(1) { _, _, _, _ in Issue.record("muted") } end: { _, _, _ in }
    }
}

@Suite struct SpeechTests {
    @Test func markup() {
        #expect(SpeechMarkup.text("<speak>Hi <break time=\"1s\"/> you</speak>") == "Hi   you")
        #expect(SpeechMarkup.text("<speak><s>Hi</s><p>a<sub alias=\"q\">w</sub>b</p></speak>") == "Hi a w b ")
        #expect(SpeechMarkup.text("<speak>Hi") == nil && SpeechMarkup.text("plain") == nil)
    }
    @Test func words() {
        #expect(SpeechText.words("Hi  you 👋🏽!") == [0..<2, 4..<7, 8..<13])
        let languages = ["en-GB", "en-US", "fr-FR"]
        #expect(SpeechText.match("EN_us", among: languages) == 1 && SpeechText.match("fr", among: languages) == 2 && SpeechText.match("en-AU", among: languages) == nil)
    }
}

@Suite struct ConverterTests {
    private func pcm(_ channels: UInt32, _ rate: Double = 44100) -> StreamFormat { StreamFormat(.float32, sampleRate: rate, channels: channels, isInterleaved: false) }

    @Test func channels() throws {
        let toMono = try #require(StreamConverter(from: pcm(2), to: pcm(1)))
        #expect(toMono.channelMap == [0] && toMono.mapped([[0.5], [0.25]]) == [[0.5]])
        toMono.isDownmixing = true
        #expect(toMono.mapped([[0.5], [0.25]]) == [[0.375]])
        let toStereo = try #require(StreamConverter(from: pcm(1), to: pcm(2)))
        #expect(toStereo.channelMap == [0, 0])
        toStereo.channelMap = [-1, 0]
        #expect(toStereo.mapped([[0.5]]) == [[0], [0.5]])
    }
    @Test func rates() throws {
        let converter = try #require(StreamConverter(from: pcm(1), to: pcm(1, 22050)))
        converter.push([[Double](repeating: 0.5, count: 1000)])
        #expect(converter.shortage(for: 300) == 0 && converter.pull(300)[0].count == 300 && converter.shortage(for: 300) > 0)
        converter.end()
        #expect(converter.pull(300)[0].count == 200 && converter.pull(300)[0].isEmpty)
        #expect(StreamConverter(from: StreamFormat(.other, sampleRate: 0, channels: 0, isInterleaved: true), to: pcm(1)) == nil)
    }
    #if os(macOS) || os(Linux)
    @Test func packets() throws {
        let aac = StreamFormat(sampleRate: 44100, formatID: fourCharacters("aac "), flags: 0, bytesPerPacket: 0, framesPerPacket: 0, bytesPerFrame: 0, channels: 2, bits: 0)
        let converter = try #require(StreamConverter(from: pcm(2), to: aac))
        #expect(converter.bitRate == 128_000 && converter.maximumPacketSize == 1536)
        converter.push([tone(440, rate: 44100, frames: 8192), tone(660, rate: 44100, frames: 8192)])
        converter.end()
        let packets = converter.pull(packets: 100, bytes: .max)
        #expect(packets.count >= 8 && packets.allSatisfy { !$0.isEmpty && $0.count <= 1536 })
        let back = try #require(StreamConverter(from: aac, to: pcm(2, 22050), cookie: converter.cookie))
        for packet in packets { back.push(packet: packet) }
        back.end()
        #expect(back.pull(100_000)[0].count >= 4096)
    }
    #endif
    @Test func sourcesAtAnotherRate() {
        let samples = tone(500, rate: 22050, frames: 2205), source = SampleSource([samples].planes).converted(from: 22050, to: 44100, channels: 1)
        let whole = source.read(0, 4410)[0], wanted = tone(500, rate: 44100, frames: 4410)
        #expect(source.frames == 4410 && (200..<4200).allSatisfy { abs(Double(whole[$0]) - wanted[$0]) < 0.001 })
        #expect(source.read(1000, 50)[0] == Array(whole[1000..<1050]) && source.read(1050, 50)[0] == Array(whole[1050..<1100]))
    }
}
