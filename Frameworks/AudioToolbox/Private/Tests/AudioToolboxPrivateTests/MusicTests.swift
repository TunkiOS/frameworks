import AudioToolboxPrivate
import Testing

private func track(_ beats: [Double], length: Float = 0.5) throws -> EventTrack {
    let track = EventTrack()
    for (index, beat) in beats.enumerated() { try track.add(.note(beat, channel: 0, key: UInt8(60 + index), velocity: 100, duration: length)) }
    return track
}
private func keys(_ heard: [(beat: Double, event: TrackEvent)]) -> [String] { heard.map { "\($0.beat):\($0.event.bytes[1])" } }

@Test func partsAreRepeated() throws {
    let track = try track([0, 1, 2, 3])
    track.length = 4
    #expect(keys(track.heard(from: 0, to: 9)) == ["0.0:60", "1.0:61", "2.0:62", "3.0:63"])
    #expect(track.end == 4)
    // The last two beats are heard three times in all.
    track.loop = (2, 3)
    #expect(keys(track.heard(from: 0, to: 20)) == ["0.0:60", "1.0:61", "2.0:62", "3.0:63", "4.0:62", "5.0:63", "6.0:62", "7.0:63"])
    #expect(keys(track.heard(from: 4.5, to: 6.5)) == ["5.0:63", "6.0:62"])
    #expect(track.end == 8)
    track.offset = 10
    #expect(keys(track.heard(from: 14, to: 15)) == ["14.0:62"])
    track.loop = (2, 0)
    #expect(track.end == nil)
    #expect(keys(track.heard(from: 1010, to: 1012)) == ["1010.0:62", "1011.0:63"])
}

@Test func slicesHearEverythingOnce() throws {
    let track = try track([0, 0.1, 0.5, 1.25, 1.5]), whole = keys(track.heard(from: 0, to: 40))
    track.loop = (0.7, 7)
    let looped = keys(track.heard(from: 0, to: 40))
    var pieces: [String] = [], at = 0.0
    while at < 40 {
        pieces += keys(track.heard(from: at, to: at + 0.013))
        at += 0.013
    }
    #expect(pieces == looped)
    #expect(whole.count == 5 && looped.count > 5)
}

@Test func silencedTracks() throws {
    let piece = Composition(), first = piece.addTrack(), second = piece.addTrack()
    try first.add(.note(0, channel: 0, key: 1, velocity: 1, duration: 1))
    try second.add(.note(0, channel: 0, key: 2, velocity: 1, duration: 1))
    func heard() -> [UInt8] { piece.heard(from: 0, to: 1).map { $0.event.bytes[1] } }
    #expect(heard() == [1, 2])
    first.isMuted = true
    #expect(heard() == [2])
    first.isMuted = false
    first.isSoloed = true
    #expect(heard() == [1])
}

@Test func tempoChanges() {
    let map = TempoMap([(0, 120), (4, 60), (6, 240)])
    #expect(map.seconds(4) == 2 && map.seconds(6) == 4 && map.seconds(10) == 5)
    for beat in stride(from: -2.0, to: 12, by: 0.25) { #expect(abs(map.beats(map.seconds(beat)) - beat) < 1e-9) }
    #expect(map.tempo(at: 5) == 60 && TempoMap([(0, 0), (1, -.infinity)]) == TempoMap())
}

@Test func bars() {
    let map = MeterMap([(0, 4, 4), (8, 6, 8), (14, 3, 4)])
    #expect(map.place(8) == (3, 1, 0) && map.place(11.25) == (4, 1, 0.25) && map.place(14) == (5, 1, 0))
    for beat in stride(from: -5.0, to: 30, by: 0.25) {
        let place = map.place(beat)
        #expect(abs(map.beats(bar: place.bar, beat: place.beat, rest: place.rest) - beat) < 1e-9)
    }
}

@Test func filesComeBack() throws {
    let piece = Composition(), one = piece.addTrack()
    try piece.tempoTrack.add(.tempo(0, 100))
    try piece.tempoTrack.add(.meta(0, 0x58, [3, 2, 24, 8]))
    try one.add(.note(0, channel: 2, key: 60, velocity: 90, release: 10, duration: 1.5))
    try one.add(.channel(0.5, 0xb2, 7, 100))
    try one.add(.channel(1, 0xc3, 5))
    try one.add(.raw(2, [0xf0, 1, 2, 0xf7]))
    try one.add(.meta(3, 3, Array("Name".utf8)))
    one.length = 200
    let bytes = try MIDIFile.write(piece, resolution: 960), back = Composition()
    try MIDIFile.read(bytes, into: back)
    #expect(back.resolution == 960 && back.tracks.count == 1 && back.tracks[0].length == 200)
    #expect(back.tracks[0].entries.map(\.bytes) == one.entries.map(\.bytes) && back.tracks[0].entries.map(\.beat) == one.entries.map(\.beat))
    #expect(back.meter.changes[0].count == 3 && abs(back.information.tempo - 100) < 1e-3)
    #expect(back.information.texts.contains { $0 == ("title", "Name") })
    let sorted = Composition()
    try MIDIFile.read(bytes, into: sorted, sortsChannels: true)
    #expect(sorted.tracks.map { $0.entries.count } == [2, 1, 2])
}

@Test func brokenFiles() throws {
    let piece = Composition()
    try piece.addTrack().add(.note(0, channel: 0, key: 60, velocity: 90, duration: 1))
    let bytes = try MIDIFile.write(piece)
    // A file that ends anywhere gives what it has, or says that it is none.
    for count in 0..<bytes.count { try? MIDIFile.read(Array(bytes[..<count]), into: Composition()) }
    for index in bytes.indices {
        var changed = bytes
        changed[index] ^= 0xff
        try? MIDIFile.read(changed, into: Composition())
    }
    #expect(throws: MIDIFile.notAFile) { try MIDIFile.read(Array(bytes[..<12]), into: Composition()) }
    // Notes that share a status and end with a velocity of nothing.
    let short: [UInt8] = Array("MThd".utf8) + [0, 0, 0, 6, 0, 0, 0, 1, 0, 96] + Array("MTrk".utf8) + [0, 0, 0, 17, 0, 0x90, 60, 80, 0, 64, 80, 96, 60, 0, 96, 64, 0, 0, 0xff, 0x2f, 0], back = Composition()
    try MIDIFile.read(short, into: back)
    #expect(back.tracks[0].entries.map(\.duration) == [1, 2])
}

@Test(arguments: UInt32(0)..<8) func filmTimes(format: UInt32) {
    for count in [0, 1, 1799, 1800, 17981, 17982, 107892, 2_000_000] {
        let rate = Double(FilmTime.rate(format)!.frames), time = Double(count) / rate, film = FilmTime(time, format: format, parts: 80)
        #expect(abs(film.time(format: format, parts: 80) - time) < 1e-6)
        #expect(film.seconds < 60 && film.minutes < 60 && film.frames < Int(rate))
        // The first two numbers of most minutes are never used where some are left out.
        if FilmTime.rate(format)!.drops { #expect(film.seconds > 0 || film.frames > 1 || film.minutes % 10 == 0) }
    }
    #expect(FilmTime.rate(8) == nil)
}

@Test func clocks() throws {
    var clock = SyncClock()
    try clock.set(5)
    clock.begin(host: 100)
    #expect(clock.seconds(host: 101) == 6 && clock.host(8, now: 101) == 103)
    try clock.setRate(2, host: 101)
    #expect(clock.seconds(host: 102) == 8 && clock.start == 5)
    #expect(throws: SyncClock.Failure.time) { try clock.set(1) }
    // Another tempo goes on from the beat that was reached.
    try clock.setTempo(60, host: 102)
    #expect(clock.beats(8) == 16 && clock.beats(9) == 17 && clock.seconds(beats: 18) == 10)
    #expect(clock.tempo(host: 103).tempo == 60)
    clock.end(host: 103)
    #expect(clock.seconds(host: 500) == 10 && clock.beats(10) == 20)
}

@Test func soundBanks() throws {
    func word(_ value: Int) -> [UInt8] { (0..<4).map { UInt8(truncatingIfNeeded: value >> (8 * $0)) } }
    func chunk(_ name: String, _ bytes: [UInt8]) -> [UInt8] { Array(name.utf8) + word(bytes.count) + bytes + (bytes.count % 2 == 1 ? [0] : []) }
    func list(_ kind: String, _ parts: [[UInt8]]) -> [UInt8] { chunk("LIST", Array(kind.utf8) + parts.flatMap { $0 }) }
    func info(_ name: String) -> [UInt8] { list("INFO", [chunk("INAM", Array(name.utf8) + [0])]) }
    func instrument(_ name: String, _ bank: Int, _ number: Int) -> [UInt8] { list("ins ", [chunk("insh", word(1) + word(bank) + word(number)), info(name)]) }
    let bank = try SoundBankFile(chunk("RIFF", Array("DLS ".utf8) + list("lins", [instrument("Piano", 0x100, 3), instrument("Drums", 0x8000_0000, 8)]) + info("Bank")))
    #expect(bank.name == "Bank")
    #expect(bank.programs == [.init(name: "Piano", bankHigh: 121, bankLow: 1, number: 3), .init(name: "Drums", bankHigh: 120, bankLow: 0, number: 8)])
    func preset(_ name: String, _ number: UInt8, _ bank: UInt8) -> [UInt8] { Array(name.utf8) + [UInt8](repeating: 0, count: 20 - name.utf8.count) + [number, 0, bank, 0] + [UInt8](repeating: 0, count: 14) }
    let other = try SoundBankFile(chunk("RIFF", Array("sfbk".utf8) + info("Other") + list("pdta", [chunk("phdr", preset("Flute", 73, 0) + preset("Kit", 0, 128) + preset("EOP", 0, 0))])))
    #expect(other.name == "Other" && other.programs.map(\.name) == ["Flute", "Kit"] && other.programs[1].bankHigh == 120)
    #expect(throws: AudioError(-43)) { try SoundBankFile(Array("RIFFxxxxWAVE".utf8)) }
}

@Test func sessions() throws {
    var state = SessionState()
    let devices = SessionState.Devices(sampleRate: 48000, outputs: 2, inputs: 0, buffer: 0.01)
    try state.initialize()
    #expect(throws: SessionState.Failure.isInitialized) { try state.initialize() }
    #expect(try state.value(code("chsr"), devices).count == 8)
    let playback = withUnsafeBytes(of: code("medi")) { Array($0) }
    let isNew = try state.set(code("acat"), playback, devices), isAgain = try state.set(code("acat"), playback, devices)
    #expect(isNew && !isAgain)
    #expect(try state.value(code("acat"), devices) == playback)
    #expect(throws: SessionState.Failure.category) { try state.set(code("acat"), [1, 2, 3, 4], devices) }
    #expect(throws: SessionState.Failure.size) { try state.set(code("acat"), [1], devices) }
    #expect(throws: SessionState.Failure.property) { try state.set(code("chsr"), playback, devices) }
}
