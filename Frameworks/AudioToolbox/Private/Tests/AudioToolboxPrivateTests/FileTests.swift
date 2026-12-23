import AudioToolboxPrivate
import Testing

private func packets(_ count: Int, _ size: Int) -> [[UInt8]] { (0..<count).map { index in (0..<size).map { UInt8(truncatingIfNeeded: index * 7 + $0) } } }

@Test(arguments: FileKind.all.filter { !$0.samples.isEmpty }.map(\.id)) func samplesInEveryKindOfFile(kind: UInt32) throws {
    for sample in try #require(FileKind.named(kind)).samples {
        let format = StreamFormat(44100, StreamFormat.linearPCM, flags: sample.flags, bytesPerPacket: sample.bits / 4, framesPerPacket: 1, bytesPerFrame: sample.bits / 4, channels: 2, bits: sample.bits)
        let store = MemoryStore(), file = try SoundFile(creating: store, kind: kind, format: format), audio = packets(333, Int(sample.bits / 4))
        try file.write(Array(audio.prefix(300)), from: 0)
        try file.write(Array(audio.suffix(33)), from: 300)
        try file.close()
        let back = try SoundFile(opening: store)
        #expect(back.kind == kind && back.packetCount == 333 && back.isOptimized)
        #expect(back.format == format || sample.bits == 8 && back.format.bits == 8 && back.format.flags & ~2 == format.flags & ~2)
        #expect(try back.read(from: 0, count: 1000).bytes == Array(audio.joined()))
        #expect(try back.read(from: 330, count: 1000).count == 3)
        #expect(try back.read(from: 0, count: 10, capacity: Int(sample.bits)).count == 4)
        #expect(abs(back.duration - 333.0 / 44100) < 1e-9)
    }
}
@Test(arguments: ["ima4", "ulaw", "alaw"]) func codedSamplesInFiles(id: String) throws {
    let format = try FormatCatalog.completed(StreamFormat(8000, code(id), channels: 1)), audio = packets(21, Int(format.bytesPerPacket))
    for kind in FileKind.all where kind.formats.contains(format.formatID) {
        let store = MemoryStore(), file = try SoundFile(creating: store, kind: kind.id, format: format)
        try file.write(audio, from: 0)
        try file.close()
        let back = try SoundFile(opening: store)
        #expect(back.format == format && back.packetCount == 21, "\(kind.name)")
        #expect(try back.read(from: 20, count: 5).bytes == audio[20])
    }
}
@Test(arguments: ["m4af", "mp4f", "caff", "adts"]) func packetsOfAAC(kind: String) throws {
    let format = try FormatCatalog.completed(StreamFormat(44100, code("aac "), channels: 2)), audio = (0..<50).map { packets(1, 20 + $0 * 11)[0] }
    let cookie = CodecSettings.descriptor(CodecSettings.aac(sampleRate: 44100, channels: 2), bitRate: 128_000)
    let store = MemoryStore(), file = try SoundFile(creating: store, kind: code(kind), format: format)
    try file.write(audio, from: 0)
    #expect(throws: AudioError("pck?")) { try file.write(audio, from: 10) }
    try file.set(cookie: cookie)
    if kind != "adts" { try file.set(primingFrames: 1024, remainderFrames: 100) }
    if kind == "m4af" { try file.set(info: ["title": "A title", "artist": "Someone"]) }
    try file.close()
    let back = try SoundFile(opening: store)
    #expect(back.kind == code(kind) && back.format == format && back.packetCount == 50 && back.largestPacket == 559)
    let read = try back.read(from: 3, count: 2)
    #expect(read.bytes == audio[3] + audio[4] && read.packets.map(\.size) == [53, 64] && read.packets[1].offset == 53)
    #expect(CodecSettings.settings(inDescriptor: back.cookie) == [0x12, 0x10])
    if kind == "adts" {
        #expect(back.packetTable == nil && back.byte(ofPacket: 1) == 34)
    } else {
        let table = try #require(back.packetTable)
        #expect(table == (50 * 1024 - 1124, 1024, 100))
    }
    if kind == "m4af" { #expect(back.info == ["title": "A title", "artist": "Someone"]) }
}
@Test func placesInAFile() throws {
    let format = try FormatCatalog.completed(StreamFormat(8000, code("ima4"), channels: 1)), store = MemoryStore()
    let file = try SoundFile(creating: store, kind: code("caff"), format: format)
    try file.write(packets(4, 34), from: 0)
    #expect(file.packet(ofFrame: 130)! == (2, 2) && file.frame(ofPacket: 3) == 192 && file.byte(ofPacket: 2) == 68 && file.packet(ofByte: 70)! == (2, 2))
    #expect(try file.readBytes(from: 134, count: 100).count == 2)
    #expect(throws: AudioError(-39)) { try file.readBytes(from: 136, count: 1) }
}
@Test(arguments: ["WAVE", "AIFF", "AIFC", "caff"]) func partsOfAProgramsOwn(kind: String) throws {
    let format = StreamFormat(pcm: 16, isBigEndian: kind.hasPrefix("AIF"), sampleRate: 44100, channels: 1), store = MemoryStore()
    let file = try SoundFile(creating: store, kind: code(kind), format: format)
    try file.write(packets(5, 2), from: 0)
    try file.setUserData(code("mine"), 0, [1, 2, 3])
    try file.setUserData(code("mine"), 1, [4])
    #expect(throws: AudioError("chk?")) { try file.setUserData(code("mine"), 3, []) }
    try file.set(info: ["title": "Name"])
    try file.close()
    // It's changed once more, after it was read.
    let again = try SoundFile(opening: store)
    #expect(try again.userData(code("mine")) == [[1, 2, 3], [4]] && again.info == ["title": "Name"])
    #expect(try #require(again.chunkIDs).contains(code("mine")))
    try again.removeUserData(code("mine"), 0)
    try again.write(packets(3, 2), from: 4)
    // More than there is room for before the audio, in the kind that has it there.
    try again.set(info: ["title": String(repeating: "long ", count: 2000)])
    try again.close()
    let last = try SoundFile(opening: store)
    #expect(try last.userData(code("mine")) == [[4]] && last.info["title"]?.count == 10000 && last.packetCount == 7)
    #expect(try last.read(from: 0, count: 7).bytes == Array((packets(4, 2) + packets(3, 2)).joined()))
}
@Test func manyChannels() throws {
    for (kind, tag) in [("WAVE", UInt32(121 << 16 | 6)), ("caff", 124 << 16 | 6)] {
        let store = MemoryStore(), file = try SoundFile(creating: store, kind: code(kind), format: StreamFormat(pcm: 16, sampleRate: 48000, channels: 6))
        try file.set(layout: ChannelLayout(tag: tag))
        #expect(throws: AudioError("wht?")) { try file.set(layout: ChannelLayout(tag: ChannelLayout.stereo)) }
        try file.close()
        #expect(try SoundFile(opening: store).layout?.tag == tag)
    }
}
@Test func framesOfMPEGAudio() throws {
    // Three frames of 128 kbit/s at 44100 Hz, the second with a byte more, behind a tag with a title.
    let title: [UInt8] = Array("TIT2".utf8) + [0, 0, 0, 5, 0, 0, 3] + Array("Song".utf8)
    let tag: [UInt8] = Array("ID3".utf8) + [4, 0, 0, 0, 0, 0, UInt8(title.count)] + title
    let frames: [[UInt8]] = [417, 418, 417].map { [0xff, 0xfb, $0 == 418 ? 0x92 : 0x90, 0x00] + [UInt8](repeating: 0, count: $0 - 4) }
    let file = try SoundFile(opening: MemoryStore(tag + frames.joined()))
    #expect(file.kind == code("MPG3") && file.packetCount == 3 && file.info["title"] == "Song" && file.dataOffset == Int64(tag.count))
    #expect(file.format == StreamFormat(44100, code(".mp3"), framesPerPacket: 1152, channels: 2))
    #expect(try file.read(from: 1, count: 5).packets.map(\.size) == [418, 417])
}
@Test func filesThatAreNone() {
    #expect(throws: AudioError("typ?")) { try SoundFile(opening: MemoryStore(Array("nothing much here, just text".utf8))) }
    #expect(throws: AudioError("wht?")) { try SoundFile(opening: MemoryStore()) }
    #expect(throws: AudioError("dta?")) { try SoundFile(opening: MemoryStore(Array("RIFF\0\0\0\0WAVE".utf8))) }
    #expect(throws: AudioError.format) { try SoundFile(creating: MemoryStore(), kind: code("AIFF"), format: StreamFormat(pcm: 16, sampleRate: 44100, channels: 2)) }
    #expect(throws: AudioError("typ?")) { try SoundFile(creating: MemoryStore(), kind: code("zzzz"), format: StreamFormat(pcm: 16, sampleRate: 44100, channels: 2)) }
}
/// A file that was cut off or has nonsense in it ends in an error or in less audio, and nothing worse.
@Test func damagedFiles() throws {
    for kind in ["WAVE", "caff", "m4af"] {
        let isCoded = kind == "m4af", store = MemoryStore()
        let format = isCoded ? StreamFormat(44100, code("aac "), channels: 2) : StreamFormat(pcm: 16, sampleRate: 44100, channels: 2)
        let file = try SoundFile(creating: store, kind: code(kind), format: format)
        try file.write(packets(9, 4), from: 0)
        try file.close()
        for length in stride(from: 1, to: store.bytes.count, by: 37) { _ = try? SoundFile(opening: MemoryStore(Array(store.bytes.prefix(length)))).read(from: 0, count: 100) }
        var random = UInt64(7)
        for _ in 0..<3000 {
            var bytes = store.bytes
            for _ in 0..<4 {
                random = random &* 6364136223846793005 &+ 1442695040888963407
                let place = Int(random >> 33) % (bytes.count < 5000 ? bytes.count : 5000)
                bytes[place > 200 && place < 4000 ? place % 200 : place % bytes.count] = UInt8(truncatingIfNeeded: random >> 20)
            }
            _ = try? SoundFile(opening: MemoryStore(bytes)).read(from: 0, count: 100)
        }
    }
}
