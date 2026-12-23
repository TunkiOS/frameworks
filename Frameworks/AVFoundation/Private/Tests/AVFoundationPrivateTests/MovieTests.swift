import Foundation
import MediaCore
import MediaFiles
import MediaPlayback
import PixelBuffers
import Testing
import VideoCodec
@testable import AVFoundationPrivate

/// A folder of its own for each test, which goes with it.
final class Folder {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    init() throws { try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true) }
    deinit { try? FileManager.default.removeItem(at: url) }
    func path(_ name: String) -> String { url.appendingPathComponent(name).path }
}
/// A picture of one shade of grey.
func gray(_ shade: UInt8, width: Int = 64, height: Int = 48) throws -> PixelBuffer {
    let picture = try PixelBuffer(width: width, height: height, format: .bgra8)
    picture.withMutablePlane(0) { bytes in for index in 0..<bytes.count { bytes[index] = index % 4 == 3 ? 255 : shade } }
    return picture
}
func shade(_ picture: PixelBuffer) throws -> Int {
    let picture = try PixelConverter(to: .bgra8, width: nil, height: nil).convert(picture)
    return picture.withPlane(0) { bytes in Int(bytes[0]) }
}
/// Two seconds of ten pictures a second, each a little lighter, with a tone.
func makeMovie(_ path: String, container: String = "mov", hasSound: Bool = true, metadata: [MetadataEntry] = []) throws {
    let maker = try MovieMaker(path: path, container: container, metadata: metadata)
    var plan = TrackPlan(.pictures(codec: .h264, width: 64, height: 48, bitRate: nil, keyframeInterval: 10, frameRate: 10, profile: nil))
    plan.language = "eng"
    let pictures = maker.add(plan)
    let sound = hasSound ? maker.add(TrackPlan(.sound(codec: .aac, rate: 44100, channels: 2, bitRate: nil, layout: .int16))) : nil
    maker.begin(at: .zero)
    for index in 0..<20 {
        try maker.append(picture: gray(UInt8(20 + index * 10)), at: MediaTime(value: Int64(index), timescale: 10), to: pictures)
        guard let sound else { continue }
        let tone = (0..<4410).flatMap { frame -> [Float] in
            let value = Float(sin(Double(index * 4410 + frame) * 440 * 2 * .pi / 44100)) * 0.5
            return [value, value]
        }
        try maker.append(sound: tone, rate: 44100, channels: 2, at: MediaTime(value: Int64(index * 4410), timescale: 44100), to: sound)
    }
    try maker.finish()
}
private func all(_ source: any SampleSource) throws -> [SampleBuffer] {
    var samples: [SampleBuffer] = []
    while let sample = try source.next() { samples.append(sample) }
    return samples
}
private let everything = MediaTimeRange(start: .zero, duration: .positiveInfinity)
private func time(_ seconds: Double) -> MediaTime { MediaTime(seconds: seconds, timescale: 600) }

@Suite struct MovieTests {
    @Test func aMovieTellsWhatItHolds() throws {
        let folder = try Folder(), path = folder.path("a.mov")
        try makeMovie(path, metadata: [MetadataEntry(name: MetadataName("mdta/com.apple.quicktime.title")!, value: .text("Grey"))])
        let movie = try MovieContents(.url(path))
        #expect(movie.tracks.map(\.type) == ["vide", "soun"] && movie.tracks.map(\.id) == [1, 2])
        #expect(abs(movie.duration.seconds - 2) < 0.06)
        #expect(movie.tracks[0].size == (64, 48))
        #expect(abs(movie.tracks[0].pictureDuration.seconds - 0.1) < 0.001)
        #expect(Languages.tag(movie.tracks[0].info.language) == "en")
        #expect(movie.metadata.contains { $0.name.common == "title" && $0.value == .text("Grey") })
        #expect(movie.sampleTime(track: 1, at: time(0.55)).seconds == 0.5)
        #expect(movie.track(9) == nil)
    }
    @Test func whatIsNoMovieIsRefused() throws {
        let folder = try Folder()
        #expect(throws: MovieFault.missing) { try MovieContents(.url(folder.path("none.mov"))) }
        try Data("not a movie at all".utf8).write(to: folder.url.appendingPathComponent("bad.mov"))
        #expect(throws: MovieFault.damaged) { try MovieContents(.url(folder.path("bad.mov"))) }
    }
    @Test func codedSamplesComeAsTheyAre() throws {
        let folder = try Folder(), path = folder.path("a.mov")
        try makeMovie(path)
        let movie = try MovieContents(.url(path))
        let pictures = try all(CodedSamples(movie, track: 1, range: everything))
        #expect(pictures.count == 20 && pictures[0].flags.contains(.sync) && pictures[0].data != nil)
        let some = try all(CodedSamples(movie, track: 1, range: MediaTimeRange(start: time(1), duration: time(0.5))))
        #expect(some.last.map { $0.presentationTime.seconds < 1.5 } == true && some.contains { $0.presentationTime.seconds == 1 })
    }
    @Test func picturesAreDecodedInRange() throws {
        let folder = try Folder(), path = folder.path("a.mov")
        try makeMovie(path)
        let (timeline, numbers) = try MovieContents(.url(path)).timeline(tracks: [1])
        let pictures = try all(Pictures(timeline, track: numbers[1], range: MediaTimeRange(start: time(0.55), duration: time(0.5)), format: .bgra8, size: (32, 24)))
        #expect(pictures.first?.presentationTime.seconds == 0.55 && pictures.count == 6)
        let first = try #require(pictures.first?.image as? PixelBuffer)
        #expect(first.width == 32 && first.height == 24)
        #expect(abs(try shade(first) - 70) < 8)
    }
    @Test func soundIsMixedWithItsVolumes() throws {
        let folder = try Folder(), path = folder.path("a.mov")
        try makeMovie(path)
        let (timeline, numbers) = try MovieContents(.url(path)).timeline(tracks: [2])
        var ramps = VolumeRamps()
        let isRamped = ramps.ramp(from: 1, to: 0, over: MediaTimeRange(start: .zero, duration: time(1)))
        #expect(isRamped)
        let id = try #require(numbers[2])
        func loudness(_ sounds: Sounds) throws -> [Float] {
            var all: [Float] = []
            while let part = try sounds.nextFloats() { all += part.samples }
            return stride(from: 0, to: 160000, by: 16000).map { start in all[start..<min(start + 16000, all.count)].map(abs).max() ?? 0 }
        }
        let plain = try loudness(Sounds(timeline, tracks: [(id, VolumeRamps())], range: everything, rate: nil, channels: 2, layout: .float32))
        let faded = try loudness(Sounds(timeline, tracks: [(id, ramps)], range: everything, rate: nil, channels: 2, layout: .float32))
        #expect(plain[3] > 0.4 && plain[9] > 0.4)
        #expect(faded[3] < plain[3] * 0.8 && faded[9] < 0.01)
        let bytes = try #require(try Sounds(timeline, tracks: [(id, VolumeRamps())], range: everything, rate: 22050, channels: 1, layout: .int16).next())
        #expect(bytes.sampleCount == 8192 && bytes.data?.count == 16384)
    }
    @Test func sessionsTrimWhatIsWritten() throws {
        let folder = try Folder(), path = folder.path("t.mov")
        let maker = try MovieMaker(path: path, container: "mov", metadata: [])
        let track = maker.add(TrackPlan(.pictures(codec: .h264, width: 64, height: 48, bitRate: nil, keyframeInterval: nil, frameRate: 10, profile: nil)))
        maker.begin(at: time(5))
        maker.end(at: time(6))
        for index in 45..<65 { try maker.append(picture: gray(100), at: MediaTime(value: Int64(index), timescale: 10), to: track) }
        try maker.finish()
        let movie = try MovieContents(.url(path))
        #expect(abs(movie.duration.seconds - 1) < 0.11)
    }
    @Test func samplesCanBeCopied() throws {
        let folder = try Folder(), path = folder.path("a.mov"), copy = folder.path("b.mp4")
        try makeMovie(path)
        let movie = try MovieContents(.url(path)), maker = try MovieMaker(path: copy, container: "mp4", metadata: [])
        let tracks = movie.tracks.map { _ in maker.add(TrackPlan(.asGiven)) }
        maker.begin(at: .zero)
        for (index, track) in movie.tracks.enumerated() {
            for sample in try all(CodedSamples(movie, track: track.id, range: everything)) { try maker.append(coded: sample, to: tracks[index]) }
            try maker.finish(tracks[index])
        }
        try maker.finish()
        let made = try MovieContents(.url(copy))
        #expect(made.tracks.count == 2 && abs(made.duration.seconds - movie.duration.seconds) < 0.1)
    }
    @Test func aMovieIsPlayedToItsEnd() throws {
        let folder = try Folder(), path = folder.path("a.mov")
        try makeMovie(path)
        let queue = SoundQueue(rate: 48000, channels: 2), playback = try Playback(MovieContents(.url(path)), sound: 2, to: queue)
        playback.setStops(forward: time(0.5), backward: .invalid)
        playback.play(rate: 1)
        var pictures = 0, hasEnded = false, peak: Float = 0
        let limit = Date().addingTimeInterval(10)
        while !hasEnded, Date() < limit {
            switch playback.update() {
            case .picture: pictures += 1
            case .ended: hasEnded = true
            default: break
            }
            // A device takes sound at its own pace.
            peak = max(peak, queue.take(480)[0].map(abs).max() ?? 0)
            Thread.sleep(forTimeInterval: 0.01)
        }
        #expect(hasEnded && pictures >= 3 && peak > 0.3)
        #expect(playback.currentTime.seconds == 0.5)
        playback.seek(to: time(1.55), toleranceBefore: .zero)
        while playback.picture == nil || playback.pictureTime.map({ $0.seconds < 1.4 }) == true, Date() < limit { _ = playback.update() }
        #expect(playback.pictureTime?.seconds == 1.5)
    }
    @Test func picturesAreFoundAroundTimes() throws {
        let folder = try Folder(), path = folder.path("a.mov")
        try makeMovie(path, hasSound: false)
        let finder = try PictureFinder(MovieContents(.url(path)).timeline(tracks: [1]).timeline)
        let found = try #require(try finder.picture(at: time(0.55), format: .bgra8))
        #expect(finder.hasPictures && found.start.seconds == 0.5 && found.picture.width == 64)
        #expect(finder.time(2, picturesFrom: time(0.5)).seconds == 0.7 && finder.time(-1, picturesFrom: time(0.5)).seconds == 0.4)
        #expect(finder.time(99, picturesFrom: time(0.5)) == finder.duration && finder.time(-99, picturesFrom: time(0.5)).seconds == 0)
    }
    @Test func compositionsAreExported() throws {
        let folder = try Folder(), path = folder.path("a.mov")
        try makeMovie(path)
        let movie = try MovieContents(.url(path))
        func segment(_ track: Int, _ start: Double, _ target: Double) -> EditSegment {
            EditSegment(media: .init(movie: 1, track: track), source: MediaTimeRange(start: time(start), duration: time(0.5)),
                        target: MediaTimeRange(start: time(target), duration: time(0.5)))
        }
        let tracks = [ComposedTrack(id: 1, type: "vide", segments: [segment(1, 1, 0), segment(1, 0, 0.5)], movies: [1: movie]),
                      ComposedTrack(id: 2, type: "soun", segments: [segment(2, 1, 0), segment(2, 0, 0.5)], movies: [1: movie])]
        let (timeline, numbers) = ComposedTrack.timeline(tracks)
        #expect(timeline.duration.seconds == 1)
        let moved = try all(tracks[0].samples(in: everything))
        #expect(moved.contains { $0.presentationTime.seconds == 0.5 })
        var ramps = VolumeRamps()
        let isSet = ramps.set(0.1, at: .zero)
        #expect(isSet)
        for volumes in [[:], [numbers[2]!: ramps]] {
            let made = folder.path("\(volumes.count).mp4"), export = Export()
            let isDone = try export.run(timeline, range: MediaTimeRange(start: .zero, duration: time(0.8)), plan: ExportPlan(preset: "AVAssetExportPreset640x480")!,
                                        metadata: [], volumes: volumes, to: made, container: "mp4")
            let result = try MovieContents(.url(made))
            #expect(isDone && export.progress == 1 && result.tracks.count == 2 && abs(result.duration.seconds - 0.8) < 0.11)
        }
        let stopped = Export()
        stopped.cancel()
        let isDone = try stopped.run(timeline, range: everything, plan: ExportPlan(preset: "AVAssetExportPresetPassthrough")!, metadata: [], volumes: [:],
                                     to: folder.path("c.mov"), container: "mov")
        #expect(!isDone)
    }
    @Test func soundKeepsItsKindOfNumbers() {
        let samples: [Float] = [0, 0.5, -0.5, 0.25]
        for layout in [PCMLayout.int16, .float32, PCMLayout(sampleType: .signedInteger, bitsPerSample: 24, isInterleaved: false, isBigEndian: true),
                       PCMLayout(sampleType: .unsignedInteger, bitsPerSample: 8)] {
            let bytes = packed(samples, channels: 2, as: layout)
            #expect(bytes.withUnsafeBytes { unpacked($0, channels: 2, as: layout) } == samples)
        }
    }
}
