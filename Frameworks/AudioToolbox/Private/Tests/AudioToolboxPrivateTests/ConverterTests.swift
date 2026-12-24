import AudioToolboxPrivate
import Foundation
import Testing

private func tone(_ frames: Int, _ channels: Int = 1, rate: Double = 44100, _ frequency: Double = 440) -> [[Double]] {
    (0..<channels).map { channel in (0..<frames).map { 0.5 * sin(2 * .pi * frequency * Double(channel + 1) * Double($0) / rate) } }
}
/// Gives samples in pieces of the size asked for, and then says that there are no more.
private func supply(_ samples: [[Double]]) -> (Int) -> Converter.Input {
    var at = 0
    return { wanted in
        let count = min(wanted, samples[0].count - at)
        guard count > 0 else { return .end }
        defer { at += count }
        return .samples(samples.map { Array($0[at..<at + count]) })
    }
}
private func deliver(_ packets: [[UInt8]]) -> (Int) -> Converter.Input {
    var at = 0
    return { wanted in
        let count = min(wanted, packets.count - at)
        guard count > 0 else { return .end }
        defer { at += count }
        return .packets(Array(packets[at..<at + count]))
    }
}
private func pcm16(_ rate: Double, _ channels: UInt32) -> StreamFormat { StreamFormat(pcm: 16, sampleRate: rate, channels: channels) }
private func samples(_ output: Converter.Output) -> [[Double]] { if case .samples(let samples) = output { samples } else { [] } }
private func packets(_ output: Converter.Output) -> [[UInt8]] { if case .packets(let packets) = output { packets } else { [] } }

@Test func samplesGoIntoEverySizeAndBack() throws {
    let wave = tone(100, 2)
    for bits: UInt32 in [8, 16, 24, 32] {
        for isBig in [false, true] {
            for isSigned in [false, true] {
                let layout = try #require(SampleLayout(StreamFormat(pcm: bits, isSigned: isSigned, isBigEndian: isBig, sampleRate: 1, channels: 2)))
                let back = layout.read(layout.bytes(wave)), step = pow(2, 1 - Double(bits))
                #expect(zip(wave.joined(), back.joined()).allSatisfy { abs($0 - $1) <= step })
            }
        }
    }
    // Halves go away from zero, what is too large is held, and what is no number is silent. The system's converter does the same.
    let layout = try #require(SampleLayout(pcm16(1, 1)))
    let bytes = layout.bytes([[0.5, 1, -1, 1.5, 0.00001526, 0.0000457764, .nan, -0.00001526]])
    #expect(bytes.withUnsafeBytes { Array($0.bindMemory(to: Int16.self)) } == [16384, 32767, -32768, 32767, 1, 2, 0, -1])
}
@Test func samplesCanHaveAPointOrSpareBits() throws {
    let fixed = StreamFormat(1, StreamFormat.linearPCM, flags: 4 | 8 | 24 << 7, bytesPerPacket: 4, framesPerPacket: 1, bytesPerFrame: 4, channels: 1, bits: 32)
    #expect(try #require(SampleLayout(fixed)).bytes([[1, -0.5]]) == [0, 0, 0, 1, 0, 0, 0x80, 0xff])
    let low = StreamFormat(1, StreamFormat.linearPCM, flags: 4, bytesPerPacket: 4, framesPerPacket: 1, bytesPerFrame: 4, channels: 1, bits: 24)
    #expect(try #require(SampleLayout(low)).bytes([[0.5]]) == [0, 0, 0x40, 0])
    var high = low
    high.flags |= StreamFormat.isAlignedHigh
    #expect(try #require(SampleLayout(high)).bytes([[0.5]]) == [0, 0, 0, 0x40])
    #expect(SampleLayout(StreamFormat(1, code("aac "), channels: 1)) == nil)
}
/// The values are those in the tables of ITU-T G.711.
@Test func compandedSamples() throws {
    for (id, silent, loud) in [("ulaw", UInt8(0xff), UInt8(0x80)), ("alaw", 0xd5, 0xaa)] {
        let layout = try #require(SampleLayout(StreamFormat(8000, code(id), bytesPerPacket: 1, framesPerPacket: 1, bytesPerFrame: 1, channels: 1, bits: 8)))
        #expect(layout.bytes([[0, 1]]) == [silent, loud])
        #expect((0...255).allSatisfy { let byte = [UInt8($0)]; let back = layout.bytes(layout.read(byte)); return back == byte || layout.read(back) == layout.read(byte) })
    }
}
@Test func packetsOfIMA4() throws {
    let wave = tone(640, 2), coded = StreamFormat(44100, code("ima4"), bytesPerPacket: 68, framesPerPacket: 64, channels: 2)
    let made = packets(try Converter(from: pcm16(44100, 2), to: coded).fill(100, supply: supply(wave)).output)
    #expect(made.count == 10 && made.allSatisfy { $0.count == 68 })
    let back = samples(try Converter(from: coded, to: pcm16(44100, 2)).fill(10000, supply: deliver(made)).output)
    #expect(back[0].count == 640)
    #expect(zip(wave[1], back[1]).dropFirst(64).allSatisfy { abs($0 - $1) < 0.05 })
}

@Test func channelsGoWhereTheMapSays() throws {
    let converter = try Converter(from: pcm16(44100, 1), to: .standard(44100, channels: 2))
    #expect(converter.channelMap == [0, 0])
    #expect(samples(converter.fill(8, supply: supply([[0.25, 0.5]])).output) == [[0.25, 0.5], [0.25, 0.5]])
    // More can come after the end, as nothing is held back.
    #expect(samples(converter.fill(1, supply: supply([[1]])).output) == [[1], [1]])
    let down = try Converter(from: pcm16(44100, 2), to: pcm16(44100, 1))
    #expect(down.channelMap == [0])
    down.channelMap = [1]
    #expect(samples(down.fill(2, supply: supply([[0, 0], [0.5, 1]])).output) == [[0.5, 1]])
    #expect(try Converter(from: pcm16(44100, 2), to: pcm16(44100, 4)).channelMap == [0, 1, -1, -1])
}
@Test func ratesChange() throws {
    for (from, to, frames, wanted) in [(44100.0, 48000.0, 882, 960), (48000, 24000, 960, 480)] {
        let converter = try Converter(from: pcm16(from, 1), to: pcm16(to, 1))
        let made = samples(converter.fill(2000, supply: supply(tone(frames, rate: from))).output)
        #expect(made[0].count == wanted)
        #expect(zip(made[0], tone(wanted, rate: to)[0]).dropFirst(60).dropLast(60).allSatisfy { abs($0 - $1) < 0.001 })
        // The end stays until the converter is reset.
        #expect(converter.fill(10, supply: supply(tone(10))).output.count == 0)
        try converter.reset()
        #expect(converter.fill(4, supply: supply(tone(100))).output.count == 4)
    }
}
@Test func anErrorEndsAFillAfterWhatWasMade() throws {
    let converter = try Converter(from: pcm16(44100, 1), to: pcm16(44100, 1))
    var asked: [Int] = []
    let result = converter.fill(8) { wanted in
        asked.append(wanted)
        guard asked.count == 1 else { throw AudioError(7) }
        return .samples([[0, 0.5, 1]])
    }
    #expect(result.output == .samples([[0, 0.5, 1]]))
    #expect(result.failure as? AudioError == AudioError(7))
    #expect(asked == [8, 5])
}
@Test func formatsThatCannotBeConverted() {
    #expect(throws: AudioError.format) { try Converter(from: pcm16(44100, 1), to: StreamFormat(44100, code("zzzz"), channels: 1)) }
    #expect(throws: AudioError.format) { try Converter(from: pcm16(44100, 0), to: pcm16(44100, 1)) }
}

@Test(.enabled(if: PacketCoder.isAvailable), arguments: ["aac ", "alac"]) func codedPackets(id: String) throws {
    let coded = try FormatCatalog.completed(StreamFormat(44100, code(id), channels: 2)), wave = tone(20000, 2)
    let encoder = try Converter(from: pcm16(44100, 2), to: coded)
    let made = packets(encoder.fill(1000, supply: supply(wave)).output)
    #expect(made.count >= 20000 / Int(coded.framesPerPacket))
    #expect(encoder.encoderCookie.count == (id == "alac" ? 24 : 39))
    #expect(made.allSatisfy { $0.count <= encoder.maximumPacketSize(coded) })
    let decoder = try Converter(from: coded, to: pcm16(44100, 2))
    try decoder.setCookie(encoder.encoderCookie)
    let back = samples(decoder.fill(100_000, supply: deliver(made)).output), start = encoder.primingFrames
    #expect(back[0].count >= start + 20000)
    if id == "alac" {
        #expect(zip(wave[1], back[1].dropFirst(start)).allSatisfy { abs($0 - $1) < 0.0001 })
    } else {
        // How far single samples stray depends on the encoder's version: one makes a channel's tone too loud by half for
        // some packets. So this is the root of the mean square, which is 0.35 for silence and 0.5 for the other channel's
        // tone. Each frame is also where it belongs, as one earlier or later is further from the tone.
        for channel in 0..<2 {
            let strays = (-1...1).map { strays(wave[channel], back[channel], shift: start + $0) }
            #expect(strays[1] < 0.1, "\(channel) \(strays)")
            #expect(strays[1] < min(strays[0], strays[2]), "\(channel) \(strays)")
        }
    }
}
/// The root of the mean square of the differences between a signal and another whose frames come `shift` later, without the first and last frame.
private func strays(_ signal: [Double], _ other: [Double], shift: Int) -> Double {
    let squares = (1..<signal.count - 1).map { (signal[$0] - other[$0 + shift]) * (signal[$0] - other[$0 + shift]) }
    return (squares.reduce(0, +) / Double(squares.count)).squareRoot()
}
@Test(.enabled(if: PacketCoder.isAvailable)) func packetsWaitForRoom() throws {
    let coded = try FormatCatalog.completed(StreamFormat(44100, code("aac "), channels: 1))
    let converter = try Converter(from: pcm16(44100, 1), to: coded), feed = supply(tone(44100))
    let all = packets(converter.fill(3, supply: feed).output)
    #expect(all.count == 3)
    #expect(converter.fill(3, bytes: 1, supply: feed).output.count == 0)
    #expect(converter.fill(3, supply: feed).output.count == 3)
    #expect(converter.bitRate == 64000)
    try converter.setBitRate(100_000)
    #expect(converter.bitRate == 96000)
}

@Test func settingsOfCodecs() throws {
    // As the system's encoder has them for two channels at 44100 Hz.
    let settings = CodecSettings.aac(sampleRate: 44100, channels: 2)
    #expect(settings == [0x12, 0x10])
    let descriptor = CodecSettings.descriptor(settings, bitRate: 128_000)
    #expect(descriptor.count == 39 && descriptor.starts(with: [3, 0x80, 0x80, 0x80, 0x22, 0, 0, 0, 4, 0x80, 0x80, 0x80, 0x14, 0x40, 0x14, 0, 0x18, 0, 0, 1, 0xf4, 0]))
    #expect(CodecSettings.settings(inDescriptor: descriptor) == settings)
    #expect(CodecSettings.settings(inDescriptor: Array(descriptor.prefix(20))) == nil)
    let odd = try #require(CodecSettings.aac(CodecSettings.aac(sampleRate: 12345, channels: 8)))
    #expect(odd.object == 2 && odd.sampleRate == 12345 && odd.channels == 8)
}
@Test func formatsAreCompleted() throws {
    func completed(_ id: String) throws -> StreamFormat { try FormatCatalog.completed(StreamFormat(44100, code(id), channels: 2)) }
    #expect(try completed("ima4") == StreamFormat(44100, code("ima4"), bytesPerPacket: 68, framesPerPacket: 64, channels: 2))
    #expect(try completed("ulaw") == StreamFormat(44100, code("ulaw"), bytesPerPacket: 2, framesPerPacket: 1, bytesPerFrame: 2, channels: 2, bits: 8))
    #expect(try ["aac ", "alac", ".mp3", "flac", "aach"].map { try completed($0).framesPerPacket } == [1024, 4096, 1152, 4608, 2048])
    #expect(throws: AudioError("!dat")) { try completed("opus") }
    #expect(throws: AudioError.format) { try completed("zzzz") }
    #expect(try FormatCatalog.name(pcm16(44100, 2)) == "Linear PCM, 16 bit little-endian signed integer, 2 channels, 44100 Hz")
    #expect(try FormatCatalog.name(StreamFormat(pcm: 8, sampleRate: 8000, channels: 1)) == "Linear PCM, 8 bit unsigned integer, 1 channels, 8000 Hz")
    #expect(try FormatCatalog.name(StreamFormat(44100, code("aac "), channels: 2)) == "MPEG-4 AAC, 2 channels, 44100 Hz")
}
/// The names and bitmaps are what the system says of the tags.
@Test func layoutsHaveNames() throws {
    let surround = ChannelLayout(tag: 121 << 16 | 6)
    #expect(surround.name(isSimple: false) == "5.1 (L R C LFE Ls Rs)" && surround.name(isSimple: true) == "5.1" && surround.asBitmap == 0x3f)
    #expect(ChannelLayout(tag: 122 << 16 | 6).asBitmap == nil)
    #expect(ChannelLayout(tag: ChannelLayout.mono).asBitmap == 4 && ChannelLayout(tag: ChannelLayout.usesBitmap, bitmap: 4).asTag == ChannelLayout.mono)
    #expect(ChannelLayout(tag: 0, labels: [1, 2]).asTag == ChannelLayout.stereo && ChannelLayout(tag: 0, labels: [2, 1]).asTag == nil)
    #expect(ChannelLayout(tag: 131 << 16 | 3).name(isSimple: false) == "3.0 (L R Cs)" && ChannelLayout(tag: 108 << 16 | 4).name(isSimple: false) == "Quadraphonic")
    #expect(ChannelLayout(tag: 147 << 16 | 3).name(isSimple: true) == "3 Discrete Channels" && ChannelLayout(tag: 147 << 16 | 2).resolved == [65536, 65537])
    #expect(ChannelLabel.name(4) == "LFE Screen" && ChannelLabel.shortName(4) == "LFE" && ChannelLabel.name(19) == nil)
}
