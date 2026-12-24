import AudioToolboxPrivate
import Testing

private func file(_ kind: String, _ format: StreamFormat, _ packets: [[UInt8]], change: (SoundFile) throws -> Void = { _ in }) throws -> MemoryStore {
    let store = MemoryStore(), file = try SoundFile(creating: store, kind: code(kind), format: format)
    try file.write(packets, from: 0)
    try change(file)
    try file.close()
    return store
}
/// Everything that a stream gives for some bytes in pieces.
private func parse(_ bytes: [UInt8], step: Int, _ stream: FileStream = FileStream()) throws -> (packets: [[UInt8]], calls: [Bool]) {
    var packets: [[UInt8]] = [], calls: [Bool] = []
    for start in stride(from: 0, to: bytes.count, by: step) {
        try stream.parse(Array(bytes[start..<min(bytes.count, start + step)]), isDiscontinuous: false, found: { calls.append($0) }, packets: { reading in
            let size = Int(stream.format.bytesPerPacket)
            packets += reading.packets.isEmpty ? (0..<reading.count).map { Array(reading.bytes[$0 * size..<($0 + 1) * size]) }
                : reading.packets.map { Array(reading.bytes[Int($0.offset)..<Int($0.offset) + Int($0.size)]) }
        })
    }
    return (packets, calls)
}
private let aac = StreamFormat(44100, code("aac "), framesPerPacket: 1024, channels: 2)

@Test(arguments: [1, 7, 1000, 100_000]) func streamsInPieces(step: Int) throws {
    let samples = (0..<500).map { [UInt8(truncatingIfNeeded: $0), 1, 2, UInt8(truncatingIfNeeded: $0 >> 8)] }, packets = (1..<40).map { [UInt8](repeating: UInt8($0), count: $0 * 9) }
    for kind in ["WAVE", "AIFF", "AIFC", "caff", "NeXT"] {
        let isBig = kind != "WAVE" && kind != "caff"
        let store = try file(kind, StreamFormat(pcm: 16, isBigEndian: isBig, sampleRate: 44100, channels: 2), samples), stream = FileStream()
        let (found, calls) = try parse(store.bytes, step: step, stream)
        #expect(found.count == 500 && found == samples && calls == [false, true] && stream.kind == code(kind) && stream.packetCount == 500, "\(kind) \(calls)")
    }
    for kind in ["m4af", "caff", "adts"] {
        let stream = FileStream(), (found, calls) = try parse(file(kind, aac, packets).bytes, step: step, stream)
        #expect(found == packets && calls == [false, true] && stream.format == aac && (stream.dataSize == nil) == (kind == "adts"))
    }
}
@Test func streamsThatCannotBeRead() throws {
    // A file with its table after the audio, which a stream can't wait for: the audio is just made to come first.
    let movie: [UInt8] = [0, 0, 0, 16] + Array("ftypM4A ".utf8) + [0, 0, 0, 0, 0, 0, 0, 24] + Array("mdat".utf8) + [UInt8](repeating: 0, count: 16)
    #expect(throws: AudioError("optm")) { try parse(movie, step: 100) }
    #expect(throws: AudioError("typ?")) { try parse([UInt8](repeating: 120, count: 20000), step: 20000) }
}
@Test func aStreamGoesOnElsewhere() throws {
    let samples = (0..<300).map { [UInt8(truncatingIfNeeded: $0), 1] }, store = try file("WAVE", StreamFormat(pcm: 16, sampleRate: 44100, channels: 1), samples), stream = FileStream()
    _ = try parse(Array(store.bytes.prefix(5000)), step: 5000, stream)
    let place = try stream.seek(to: 200)
    #expect(place == (400, false))
    #expect(try parse(Array(store.bytes[(4096 + 400)...]), step: 33, stream).packets == Array(samples[200...]))
    #expect(throws: AudioError("dsc!")) { try stream.parse([1, 2, 3], isDiscontinuous: true, found: { _ in }, packets: { _ in }) }

    // Packets with a head each are found again wherever the bytes start.
    let packets = (1..<20).map { [UInt8](repeating: UInt8($0), count: 50 + $0) }, bytes = try file("adts", aac, packets).bytes, other = FileStream()
    _ = try parse(Array(bytes.prefix(400)), step: 400, other)
    #expect(try other.seek(to: 10).isEstimated)
    var found = 0
    try other.parse(Array(bytes[600...]), isDiscontinuous: true, found: { _ in }, packets: { found += $0.count })
    #expect(found > 5 && found < 13)
}

private func tone(_ frames: Int, _ channels: Int, rate: Double = 44100) -> [[Double]] {
    (0..<channels).map { channel in (0..<frames).map { 0.4 * __sin(Double($0) * 2 * .pi * 440 * Double(channel + 1) / rate) } }
}
#if canImport(Darwin)
import Darwin
private func __sin(_ value: Double) -> Double { sin(value) }
#else
import Glibc
private func __sin(_ value: Double) -> Double { sin(value) }
#endif

@Test(arguments: [("WAVE", "lpcm", 0.001), ("caff", "ima4", 0.05), ("m4af", "aac ", 0.05), ("m4af", "alac", 0.001)]) func audioGoesThroughAFile(kind: String, id: String, tolerance: Double) throws {
    let format = id == "lpcm" ? StreamFormat(pcm: 16, sampleRate: 44100, channels: 2) : try FormatCatalog.completed(StreamFormat(44100, code(id), channels: 2))
    let client = StreamFormat(pcm: 32, isFloat: true, isInterleaved: false, sampleRate: 44100, channels: 2), store = MemoryStore()
    guard (try? Converter(from: client, to: format)) != nil else { return }
    let written = ConvertedFile(try SoundFile(creating: store, kind: code(kind), format: format), isWriting: true), sound = tone(10000, 2)
    try written.setClient(client)
    for start in stride(from: 0, to: 10000, by: 777) { try written.write(sound.map { Array($0[start..<min(10000, start + 777)]) }) }
    #expect(throws: AudioError(-66568)) { try written.seek(to: 0) }
    try written.finish()
    try written.file.close()

    let read = ConvertedFile(try SoundFile(opening: store), isWriting: false)
    #expect(read.file.frameCount == 10000)
    try read.setClient(client)
    var back: [[Double]] = [[], []]
    while case .samples(let more) = try read.read(900, bytes: .max), !more[0].isEmpty { for channel in 0..<2 { back[channel] += more[channel] } }
    #expect(back[0].count == 10000 && read.position == 10000)
    func difference(_ a: [Double], _ b: ArraySlice<Double>) -> Double { zip(a, b).map { abs($0 - $1) }.max() ?? 1 }
    // The steps of IMA 4:1 start small, and take a while to be large enough.
    if id == "aac " {
        // How far single samples stray depends on the encoder's version, so this is the root of the mean square, which is
        // 0.28 for silence and 0.4 for the other channel's tone. Each frame is also where it belongs, as one earlier or
        // later is further from the tone.
        let strays = (-1...1).map { shift in
            ((1..<9999).map { (back[1][$0] - sound[1][$0 + shift]) * (back[1][$0] - sound[1][$0 + shift]) }.reduce(0, +) / 9998).squareRoot()
        }
        #expect(strays[1] < 0.08, "\(strays)")
        #expect(strays[1] < min(strays[0], strays[2]), "\(strays)")
    } else {
        let worst = difference(Array(back[1].dropFirst(300)), sound[1][300...])
        #expect(worst < tolerance, "\(worst)")
    }
    try read.seek(to: 5000)
    guard case .samples(let part) = try read.read(100, bytes: .max) else { return }
    #expect(difference(part[0], sound[0][5000..<5100]) < tolerance && read.position == 5100)

    // At half the rate there are half as many, which are told in the file's frames.
    try read.setClient(StreamFormat(pcm: 16, sampleRate: 22050, channels: 1))
    try read.seek(to: 0)
    #expect(try read.read(500, bytes: .max).count == 500 && read.position == 1000)
    #expect(try read.read(9000, bytes: .max).count == 4500)
    #expect(try read.read(9000, bytes: .max).count == 0)
}
@Test func ruleOfConvertedFiles() throws {
    let format = StreamFormat(pcm: 16, sampleRate: 8000, channels: 1), file = ConvertedFile(try SoundFile(creating: MemoryStore(), kind: code("WAVE"), format: format), isWriting: true)
    try file.write(raw: [1, 0, 2, 0])
    #expect(file.position == 2)
    #expect(throws: AudioError(-66565)) { try file.setClient(format) }
    #expect(throws: AudioError(-66565)) { try file.read(1, bytes: 10) }
    let reader = ConvertedFile(file.file, isWriting: false)
    #expect(throws: AudioError(-66563)) { try reader.setClient(aac) }
    #expect(throws: AudioError(-66568)) { try reader.seek(to: -1) }
    #expect(try reader.read(10, bytes: 100).count == 2)
}
