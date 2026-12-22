import Foundation
import Testing
@testable import VideoToolboxPrivate

// MARK: Streams

/// A sequence parameter set of x264's High profile, with an escaped byte.
private let sequenceSet: [UInt8] = [0x67, 0x64, 0x00, 0x0D, 0xAC, 0xD9, 0x41, 0x41, 0xFA, 0x10, 0x00, 0x00, 0x03, 0x00, 0x10]
private let pictureSet: [UInt8] = [0x68, 0xEB, 0xE3, 0xCB]

@Test func byteStreamsSplitAtEitherStartCode() {
    let units = nalUnits(inByteStream: [0, 0, 0, 1] + sequenceSet + [0, 0, 1] + pictureSet + [0, 0, 0, 1, 0x65, 2])
    #expect(units.map(Array.init) == [sequenceSet, pictureSet, [0x65, 2]])
    #expect(nalUnits(inByteStream: [1, 2, 3, 4]).isEmpty)
    #expect(nalUnits(inByteStream: []).isEmpty)
}

@Test func samplesKeepOnlyPicturesEachAfterItsLength() {
    let stream: [UInt8] = [0, 0, 0, 1, 9, 0xF0, 0, 0, 0, 1] + sequenceSet + [0, 0, 1, 0x65, 2, 3]
    #expect(NALSyntax.h264.lengthPrefixed(byteStream: stream) == [0, 0, 0, 3, 0x65, 2, 3])
}

@Test func slicesSayWhetherOthersNeedThem() {
    #expect(NALSyntax.h264.slice(ofByteStream: [0, 0, 1, 0x41, 1])?.isDisposable == false)
    #expect(NALSyntax.h264.slice(ofByteStream: [0, 0, 1, 0x01, 1])?.isDisposable == true)
    // HEVC's types: an even one below 16 is no reference, and 20 starts decoding.
    #expect(NALSyntax.hevc.slice(ofByteStream: [0, 0, 1, 0x00, 1, 1])?.isDisposable == true)
    #expect(NALSyntax.hevc.slice(ofByteStream: [0, 0, 1, 0x02, 1, 1])?.isDisposable == false)
    #expect(NALSyntax.hevc.slice(ofByteStream: [0, 0, 1, 0x28, 1, 1])?.type == 20)
    #expect(NALSyntax.hevc.slice(ofByteStream: [0, 0, 1, 0x28, 1, 1])?.isDisposable == false)
}

@Test func recordsNeedEveryParameterSet() {
    let record = NALSyntax.h264.configurationRecord(byteStream: [0, 0, 0, 1] + sequenceSet + [0, 0, 0, 1] + pictureSet)
    #expect(record?.prefix(6) == [1, 0x64, 0, 0x0D, 0xFF, 0xE1])
    #expect(record?.suffix(4) == [0xFD, 0xF8, 0xF8, 0])
    #expect(NALSyntax.h264.configurationRecord(byteStream: [0, 0, 0, 1] + sequenceSet) == nil)
    #expect(NALSyntax.hevc.configurationRecord(byteStream: [0, 0, 1, 0x42, 1, 1]) == nil)
}

// MARK: Queue and timer

@Test func decodeTimesAreTheEarliestStillWaiting() {
    var queue = EncodingQueue<Int, String>()
    #expect([0, 10, 20, 30].map { queue.add(at: $0, output: "\($0)") } == [0, 1, 2, 3])
    #expect(!queue.holdsPicture(until: -1))
    let taken = [0, 2, 1, 3].map { queue.take($0)! }
    #expect(taken.map(\.entry.time) == [0, 20, 10, 30])
    #expect(taken.map(\.decodeTime) == [0, 10, 20, 30])
    #expect(queue.take(0) == nil && queue.count == 0)
}

@Test func queuesForgetPicturesAndStartAgain() {
    var queue = EncodingQueue<Int, Int>()
    _ = queue.add(at: 5, output: 0)
    let refused = queue.add(at: 3, output: 1)
    queue.cancel(refused)
    #expect(queue.count == 1 && !queue.holdsPicture(until: 4) && queue.holdsPicture(until: 5))
    #expect(queue.removeAll().map(\.output) == [0])
    #expect(queue.add(at: 9, output: 2) == 0)
}

@Test func keyframesComeDueByTime() {
    var timer = KeyframeTimer()
    #expect([0, 0.5, 1, 1.5, 1.8, 2.8].map { timer.isDue(at: $0, maximumDuration: 1, isKeyframe: $0 == 1.8) }
        == [true, false, true, false, true, true])
    var free = KeyframeTimer()
    #expect([0, 100].map { free.isDue(at: $0, maximumDuration: 0, isKeyframe: false) } == [true, false])
}

// MARK: Passes

@Test func passesFollowOneAnother() throws {
    var passes = EncodingPasses<Int>()
    #expect(throws: Status.parameter) { try passes.timeForNextPass() }
    #expect(throws: Status.parameter) { try passes.end() }
    try passes.begin(isFinal: false)
    #expect(throws: Status.parameter) { try passes.begin(isFinal: false) }
    passes.add(from: 3, to: 4)
    passes.add(from: 1, to: 2)
    #expect(throws: Status.parameter) { try passes.timeForNextPass() }
    #expect(try passes.end())
    let next = try #require(try passes.timeForNextPass())
    #expect(next == (1, 4))
    try passes.begin(isFinal: false)
    #expect(passes.current?.number == 1)
    #expect(try !passes.end())
    try passes.begin(isFinal: true)
    #expect(try !passes.end())
    #expect(try passes.timeForNextPass()?.end == 4)
}

@Test func filesBelongToOneObject() throws {
    let path = NSTemporaryDirectory() + "/claim-\(UUID().uuidString)"
    var claim: FileClaim? = try FileClaim(path: path)
    #expect(FileManager.default.fileExists(atPath: path))
    #expect(throws: Status.multiPassStorageInvalid) { try FileClaim(path: path) }
    #expect(claim != nil)
    claim = nil
    #expect(!FileManager.default.fileExists(atPath: path))
    #expect(throws: Status.fileNotCreated) { try FileClaim(path: "/no such directory/file") }
    claim = try FileClaim(path: path, keepsFile: true)
    claim = nil
    #expect(FileManager.default.fileExists(atPath: path))
    unlink(path)
}

@Test func statisticsCloseOnceAndGoFromPassToPass() throws {
    let statistics = PassStatistics(claim: nil)
    var passes = EncodingPasses<Int>()
    try passes.begin(isFinal: false)
    let first = statistics.encoderPass(for: passes.current!)
    #expect(first.isFirst && !first.isFinal)
    try Data([1]).write(to: URL(fileURLWithPath: first.statisticsPath))
    _ = try passes.end()
    try passes.begin(isFinal: true)
    let second = statistics.encoderPass(for: passes.current!)
    #expect(!second.isFirst && second.isFinal)
    #expect(try Data(contentsOf: URL(fileURLWithPath: second.statisticsPath)) == Data([1]))
    try statistics.close()
    #expect(throws: Status.multiPassStorageInvalid) { try statistics.close() }
}

// MARK: Silos

private func moment(_ value: Int64) -> Moment { Moment(value: value, timescale: 30) }
private func span(_ start: Int64, _ end: Int64) -> FrameStore<Int64>.Span { .init(start: moment(start), end: moment(end)) }

@Test func momentsCompareAcrossTimescales() {
    #expect(Moment(value: 1, timescale: 2) == Moment(value: 300, timescale: 600))
    #expect(Moment(value: .max, timescale: 1) > Moment(value: .max, timescale: 2))
    #expect(Moment(value: -1, timescale: 3) < Moment(value: -1, timescale: 4))
}

@Test func silosReplaceTheSamplesOfAPass() throws {
    let store = FrameStore<Int64>(span: span(0, 100))
    func add(_ time: Int64) throws { try store.add(time, presentation: moment(time), decode: nil) }
    #expect(try store.progress() == 0)
    for time in [0, 1, 2, 3, 5] as [Int64] { try add(time) }
    #expect(throws: Status.parameter) { try add(2) }
    #expect(throws: Status.frameSiloInvalidTimeStamp) { try add(100) }
    #expect(throws: Status.frameSiloInvalidTimeStamp) { try store.add(9, presentation: nil, decode: nil) }
    #expect(abs(try store.progress() - 0.05) < 0.001)
    #expect(store.samples(in: span(1, 3)) == [1, 2])
    try store.startPass(over: [span(1, 3)])
    #expect(store.samples(in: nil) == [0, 3, 5])
    #expect(throws: Status.frameSiloInvalidTimeStamp) { try add(0) }
    try add(1)
    try add(2)
    #expect(try store.progress() == 0.5)
    #expect(store.samples(in: nil) == [0, 1, 2, 3, 5])
}

@Test func silosRefuseTimesOutOfOrder() throws {
    let store = FrameStore<Int64>(span: nil)
    #expect(throws: Status.frameSiloInvalidTimeRange) { try store.progress() }
    #expect(throws: Status.frameSiloInvalidTimeRange) { try store.startPass(over: []) }
    #expect(throws: Status.frameSiloInvalidTimeRange) { try store.startPass(over: [span(5, 7), span(1, 3)]) }
    #expect(throws: Status.frameSiloInvalidTimeRange) { try store.startPass(over: [span(1, 4), span(2, 4)]) }
    let empty = FrameStore<Int64>(span: span(0, 0))
    #expect(throws: Status.frameSiloInvalidTimeStamp) { try empty.add(0, presentation: moment(0), decode: nil) }
    #expect(try empty.progress() == 0)
}

// MARK: Properties

@Test func propertiesCheckTheirValues() throws {
    var properties = EncoderProperties(codec: .h264)
    #expect(throws: Status.propertyNotSupported) { try properties.set("Bogus", to: .boolean(true)) }
    #expect(throws: Status.propertyReadOnly) { try properties.set("NumberOfPendingFrames", to: .number(1)) }
    for (key, value) in [
        ("AverageBitRate", .text("x")), ("RealTime", .number(5)), ("ProfileLevel", .text("HEVC_Main_AutoLevel")), ("Quality", .number(7)),
        ("DataRateLimits", .numbers([1000])), ("MaxKeyFrameInterval", .number(-3)), ("PixelAspectRatio", .dictionary([:])),
        ("MultiPassStorage", .text("x")), ("ContentLightLevelInfo", .data(5)),
    ] as [(String, PropertyValue)] {
        #expect(throws: Status.parameter) { try properties.set(key, to: value) }
    }
    try properties.set("AverageBitRate", to: .number(500))
    #expect(properties.value("AverageBitRate") == .number(500))
    try properties.set("AverageBitRate", to: nil)
    #expect(properties.value("AverageBitRate") == .number(0))
    var jpeg = EncoderProperties(codec: .jpeg)
    #expect(throws: Status.propertyNotSupported) { try jpeg.set("AllowFrameReordering", to: .boolean(false)) }
    #expect(throws: Status.propertyNotSupported) { try jpeg.set("MultiPassStorage", to: .multiPassStorage) }
}

@Test func propertiesMakeTheEncodersSettings() throws {
    var properties = EncoderProperties(codec: .h264)
    func settings(_ duration: Double? = nil) -> PictureEncoder.Settings {
        properties.settings(width: 100, height: 100, color: PictureColor(), isTenBit: true, duration: duration)
    }
    #expect(settings().bitRate == nil && settings().framesPerSecond == 30 && settings().allowsReordering && !settings().isTenBit)
    #expect(settings(1 / 25).framesPerSecond == 25)
    try properties.set("ExpectedFrameRate", to: .number(59.94))
    #expect(settings(1 / 25).framesPerSecond == 60)
    try properties.set("Quality", to: .number(0.2))
    let low = try #require(settings().bitRate)
    try properties.set("Quality", to: .number(0.9))
    #expect(try #require(settings().bitRate) > 2 * low)
    try properties.set("AverageBitRate", to: .number(900_000))
    #expect(settings().bitRate == 900_000)
    try properties.set("DataRateLimits", to: .numbers([50_000, 1]))
    #expect(settings().bitRate == 400_000)
    try properties.set("MaxKeyFrameInterval", to: .number(12))
    #expect(settings().keyframeInterval == 12)
    try properties.set("ProfileLevel", to: .text("H264_High_4_1"))
    #expect(settings().profile == "high")
    try properties.set("H264EntropyMode", to: .text("CAVLC"))
    #expect(settings().profile == "baseline" && !settings().allowsReordering)
    try properties.set("AllowTemporalCompression", to: .boolean(false))
    #expect(settings().keyframeInterval == 1)
    #expect(EncoderProperties(codec: .hevc).settings(width: 64, height: 64, color: PictureColor(), isTenBit: true, duration: nil).isTenBit)
}

@Test func encodersRefuseSizesTheyCantHold() {
    #expect(EncoderCodec(fourCharacterCode: 0x6176_6331) == .h264)
    #expect(EncoderCodec(fourCharacterCode: 0x7878_7878) == nil)
    #expect(!EncoderCodec.h264.takes(width: 15, height: 16) && !EncoderCodec.hevc.takes(width: 20000, height: 64))
    #expect(EncoderCodec.jpeg.takes(width: 15, height: 15))
}

// MARK: Encoders

#if os(macOS) || os(Linux)
/// Calls a body with a checkerboard, moving three pixels a picture.
private func withCheckerboard<Result>(_ index: Int, width: Int = 64, height: Int = 48, _ body: (Picture) throws -> Result) rethrows -> Result {
    let bytes = UnsafeMutableRawPointer.allocate(byteCount: width * height * 4, alignment: 16)
    defer { bytes.deallocate() }
    for y in 0..<height {
        for x in 0..<width * 4 {
            bytes.storeBytes(of: ((x / 4 + index * 3) / 8 + y / 8) % 2 == 0 ? 40 : 200, toByteOffset: y * width * 4 + x, as: UInt8.self)
        }
    }
    return try body(Picture(width: width, height: height, format: .bgra8, color: PictureColor(matrix: 1, isFullRange: true),
                            planes: [.init(base: bytes, bytesPerRow: width * 4)]))
}

private func encode(_ settings: PictureEncoder.Settings, count: Int, keyframe: Int? = nil) throws -> (encoder: PictureEncoder, pictures: [EncodedPicture]) {
    let encoder = try PictureEncoder(settings: settings)
    var pictures: [EncodedPicture] = []
    for index in 0..<count {
        pictures += try withCheckerboard(index, width: settings.width, height: settings.height) {
            try encoder.encode($0, number: Int64(index), keyframe: index == keyframe)
        }
    }
    return (encoder, try pictures + encoder.finish())
}

@Test(arguments: EncoderCodec.allCases) func everyCodecHasAnEncoder(codec: EncoderCodec) throws {
    // Both Homebrew's and Debian's libraries have them all.
    #expect(PictureEncoder.isAvailable(codec))
    let (encoder, pictures) = try encode(.init(codec: codec, width: 64, height: 48), count: 12)
    #expect(Set(pictures.map(\.number)) == Set(0..<12))
    #expect(pictures.allSatisfy { !$0.bytes.isEmpty })
    #expect(pictures.first?.isSync == true)
    #expect((encoder.configuration != nil) == codec.isTemporal)
    if !codec.isTemporal { #expect(pictures.allSatisfy { $0.isSync && !$0.isDisposable }) }
    if codec == .jpeg { #expect(pictures.allSatisfy { $0.bytes.prefix(2) == [0xFF, 0xD8] }) }
    if codec.isTemporal {
        #expect(pictures.contains { $0.isDisposable })
        for picture in pictures {
            var offset = 0
            while offset + 4 <= picture.bytes.count {
                offset += 4 + picture.bytes[offset..<offset + 4].reduce(0) { $0 << 8 | Int($1) }
            }
            #expect(offset == picture.bytes.count)
        }
    }
}

@Test func hevcRecordsSayTheDepth() throws {
    for isTenBit in [false, true] {
        var settings = PictureEncoder.Settings(codec: .hevc, width: 64, height: 48)
        settings.isTenBit = isTenBit
        let record = try #require(try PictureEncoder(settings: settings).configuration)
        #expect(record[0] == 1)
        #expect(record[1] & 0x1F == (isTenBit ? 2 : 1))
        #expect(record[16] == 0xFD)
        #expect(record[17] == (isTenBit ? 0xFA : 0xF8) && record[18] == record[17])
        #expect(record[21] & 3 == 3 && record[22] == 3)
    }
}

@Test func h264KeyframesComeWhereForced() throws {
    var settings = PictureEncoder.Settings(codec: .h264, width: 64, height: 48)
    settings.keyframeInterval = 5
    settings.allowsReordering = false
    let (_, pictures) = try encode(settings, count: 12, keyframe: 3)
    #expect(pictures.map(\.number) == Array(0..<12))
    #expect(pictures.filter(\.isSync).map(\.number) == [0, 3, 8])
}

@Test(arguments: [EncoderCodec.h264, .hevc, .jpeg]) func biggerRatesMakeBiggerPictures(codec: EncoderCodec) throws {
    let sizes = try [0.1, 0.5, 0.95].map { quality in
        var properties = EncoderProperties(codec: codec)
        try properties.set("Quality", to: .number(quality))
        let settings = properties.settings(width: 320, height: 240, color: PictureColor(), isTenBit: false, duration: nil)
        return try encode(settings, count: 20).pictures.reduce(0) { $0 + $1.bytes.count }
    }
    #expect(sizes == sizes.sorted() && sizes[0] < sizes[2], "\(sizes)")
}

@Test func aSecondPassReadsWhatTheFirstWrote() throws {
    let statistics = PassStatistics(claim: nil)
    var passes = EncodingPasses<Int>()
    var settings = PictureEncoder.Settings(codec: .h264, width: 320, height: 240)
    settings.bitRate = 200_000
    for isFinal in [false, true] {
        try passes.begin(isFinal: isFinal)
        settings.pass = statistics.encoderPass(for: passes.current!)
        #expect(settings.pass?.isFirst == !isFinal)
        #expect(try encode(settings, count: 10).pictures.count == 10)
        _ = try passes.end()
    }
}

@Test func encodersRefuseWhatTheyCantEncode() throws {
    #expect(throws: Status.couldNotCreateInstance) { try PictureEncoder(settings: .init(codec: .h264, width: 15, height: 15)) }
}
#endif
