import Foundation
import MediaCore
import MediaFiles
import MediaPlayback
import PixelBuffers
import Testing
import VideoCodec
@testable import QTKitPrivate

extension Sample {
    /// Runs an export to a file, and opens what it made.
    static func exported(_ movie: Movie, _ name: String, in folder: URL) throws -> Movie {
        let preset = try #require(MovieExportPreset.named("QTExportOptions" + name)), path = folder.appendingPathComponent(UUID().uuidString)
        let session = try MovieExportSession(movie, preset, to: path)
        session.task.start()
        try #require(session.task.wait() == .succeeded)
        return try Movie(opening: .file(path.path, offset: 0))
    }

    /// A file of the sample movie in a container the engine writes, with each kind of track
    /// encoded as asked for, or left out.
    static func file(_ container: String, video: CodecType? = nil, audio: CodecType? = nil, at path: String) throws {
        let movie = try both(), writer = try MediaWriter(url: path, container: container)
        var sound: TimelineExporter?
        if let audio {
            var heard = MediaTimeline()
            _ = heard.addTrack(copying: movie.timeline[track: movie.tracks[1].key]!)
            sound = TimelineExporter(heard, options: .init(passthrough: .never, audioCodec: audio))
            try sound?.addTracks(to: writer)
        }
        if let video {
            // Encoded at a rate MPEG-1 has.
            let encoder = try VideoEncoder(settings: .init(codec: video, width: 64, height: 48, timescale: 25, color: .init(matrix: .smpte170M, range: video == .jpeg ? .full : .video)))
            let track = try writer.addTrack(.video(encoder.format), timescale: 25), converter = try PixelConverter(to: .i420)
            for frame in 0..<75 {
                let picture = PixelBuffer(width: 64, height: 48, format: .i420, color: encoder.settings.color)
                try converter.convert(movie.picture(at: MovieTime(value: Int64(frame), scale: 25)).buffer, into: picture)
                for sample in try encoder.encode(picture, presentationTime: MediaTime(value: Int64(frame), timescale: 25)) { try writer.write(sample, to: track) }
            }
            for sample in try encoder.finish() { try writer.write(sample, to: track) }
        }
        while try sound?.writeNext() ?? false {}
        try writer.finish()
    }

    static func files(in folder: URL) throws -> [String] { try FileManager.default.contentsOfDirectory(atPath: folder.path).sorted() }
}

@Suite struct MovieExportTests {
    /// AV Foundation's presets of the same names make these sizes and rates on macOS 27.
    @Test(arguments: [
        ("AppleM4VCellular", 400, 224, 245_000, 16000.0, 32000), ("AppleM4V480pSD", 640, 360, 2_073_600, 48000, 128_000),
        ("AppleM4ViPod", 640, 360, 1_200_000, 48000, 128_000), ("AppleM4VAppleTV", 960, 540, 4_665_600, 48000, 256_000),
        ("AppleM4VWiFi", 480, 272, 560_000, 48000, 128_000), ("AppleM4V720pHD", 1280, 720, 8_000_000, 48000, 128_000),
        ("QuickTimeMovie480p", 640, 360, 2_073_600, 48000, 256_000), ("QuickTimeMovie720p", 1280, 720, 8_000_000, 48000, 256_000),
        ("QuickTimeMovie1080p", 1920, 1080, 18_662_400, 48000, 256_000),
    ]) func plans(_ name: String, _ width: Int, _ height: Int, _ rate: Int, _ sampleRate: Double, _ soundRate: Int) throws {
        let movie = try Sample.both()
        movie.naturalSize = MovieSize(width: 1920, height: 1080)
        var format = try #require(movie.tracks[1].format)
        if case .audio(var audio) = format { audio.sampleRate = 48000; audio.channelLayout = .standard(channelCount: 2); format = .audio(audio) }
        movie.tracks[1].format = format
        let preset = try #require(MovieExportPreset.named("QTExportOptions" + name)), plan = MovieExportPlan(preset, for: movie)
        #expect(plan.picture == .init(width: width, height: height, bitRate: rate))
        #expect(plan.sound == .init(sampleRate: sampleRate, channels: 2, bitRate: soundRate))
    }

    @Test(arguments: MovieExportPreset.all) func presets(_ preset: MovieExportPreset) throws {
        try Sample.inFolder { folder in
            let movie = try Sample.both()
            movie.naturalSize = MovieSize(width: 512, height: 384)
            movie.displayName = "A name"
            movie.add([Chapter(title: "One", start: .zero), Chapter(title: "Two", start: Sample.seconds(2))])
            #expect(preset.fits(movie) && !preset.name.isEmpty && preset.summary.contains("AAC"))
            let made = try Sample.exported(movie, String(preset.identifier.dropFirst("QTExportOptions".count)), in: folder)
            #expect(made.tracks.filter { $0.mediaType == "soun" }.map(\.codec) == ["mp4a"] && made.hasMovieAtom)
            let sound = try #require(made.tracks.first(where: \.isAudible)?.sound)
            #expect(sound.sampleRate == 8000 && sound.channels == 1)
            #expect(abs((made.duration - movie.duration).seconds!) < 0.15 && made.displayName == "A name" && made.chapters.map(\.title) == ["One", "Two"])
            #expect(made.hasVideo == (preset.video != nil))
            guard let video = preset.video else { return }
            let width = min(video.width, 512) / 4 * 4
            let small = video.height < 384 ? MovieSize(width: Double(video.height * 4 / 3), height: Double(video.height)) : MovieSize(width: 512, height: 384)
            #expect(made.naturalSize == small && Int(small.width) <= width && made.tracks[0].codedSize == small && made.tracks[0].codec == "avc1")
            for (time, color) in [(0.5, Sample.red), (1.5, Sample.green), (2.5, Sample.blue)] { #expect(try made.picture(at: Sample.seconds(time)).isNear(color)) }
            #expect(try Sample.files(in: folder).count == 1)
        }
    }

    /// Two tracks side by side, one hidden, and a gap: the file has what is seen.
    @Test func drawsTracksTogether() throws {
        try Sample.inFolder { folder in
            let movie = try Sample.pictures(), other = Movie()
            try other.add(Sample.image(Sample.blue), for: Sample.seconds(1))
            movie.add(other.whole, of: other, over: Sample.range(0, 1))
            movie.tracks[1].bounds = MovieRect(x: 64, y: 0, width: 64, height: 48)
            let made = try Sample.exported(movie, "QuickTimeMovie480p", in: folder)
            #expect(made.tracks.count == 1 && made.naturalSize == MovieSize(width: 128, height: 48))
            let first = try made.picture(at: Sample.seconds(0.5)), second = try made.picture(at: Sample.seconds(1.5))
            #expect(first.isNear(Sample.red, 0.25) && first.isNear(Sample.blue, 0.75) && second.isNear(Sample.green, 0.25) && second.isNear((0, 0, 0), 0.75))
        }
    }

    @Test func leavesPicturesOut() throws {
        try Sample.inFolder { folder in
            let movie = Movie()
            for index in 0..<30 { try movie.add(Sample.image(index < 15 ? Sample.red : Sample.blue), for: MovieTime(value: 20, scale: 600)) }
            let made = try Sample.exported(movie, "AppleM4VCellular", in: folder)
            #expect(made.tracks[0].sampleCount == 10)
            #expect(made.duration == Sample.seconds(1))
            #expect(try made.picture(at: Sample.seconds(0.95)).isNear(Sample.blue))
            #expect(try Sample.exported(movie, "QuickTimeMovie480p", in: folder).tracks[0].sampleCount == 30)
        }
    }

    @Test func whatFits() throws {
        let pictures = try Sample.pictures(), sound = try Movie(opening: .data(Sample.sound(seconds: 1), name: "a.wav"))
        let fits = { (movie: Movie) in MovieExportPreset.all.filter { $0.fits(movie) }.count }
        #expect(fits(pictures) == 9 && fits(sound) == 10 && fits(Movie()) == 0)
        pictures.tracks[0].isEnabled = false
        #expect(fits(pictures) == 0 && MovieExportPreset.named("nothing") == nil)
        try Sample.inFolder { folder in
            let made = try Sample.exported(sound, "AppleM4VWiFi", in: folder)
            #expect(made.tracks.map(\.codec) == ["mp4a"])
        }
    }

    @Test func refusals() throws {
        try Sample.inFolder { folder in
            let movie = try Sample.pictures(), video = MovieExportPreset.all[1], sound = try #require(MovieExportPreset.all.last)
            let place = folder.appendingPathComponent("a.m4v")
            #expect(throws: MovieError.unsupportedType) { try MovieExportSession(movie, sound, to: place) }
            #expect(throws: MovieError.unsupportedType) { try MovieExportSession(Movie(), video, to: place) }
            #expect(throws: MovieError.invalid) { try MovieExportSession(.loading(), video, to: place) }
            #expect(throws: MovieError.unwritable) { try MovieExportSession(movie, video, to: URL(string: "http://example.com/a.m4v")!) }
            #expect(throws: MovieError.unwritable) { try MovieExportSession(movie, video, to: URL(fileURLWithPath: "/nowhere/a.m4v")) }
            let session = try MovieExportSession(movie, video, to: place)
            // One that comes there meanwhile stays.
            try Data("mine".utf8).write(to: place)
            #expect(throws: MovieError.exists) { try MovieExportSession(movie, video, to: place) }
            session.task.start()
            #expect(session.task.wait() == .failed(.exists))
            #expect(try Data(contentsOf: place) == Data("mine".utf8))
            #expect(try Sample.files(in: folder) == ["a.m4v"])
        }
    }

    /// The movie is edited while a copy of it is exported.
    @Test func leavesTheMovieAlone() throws {
        try Sample.inFolder { folder in
            let movie = try Sample.both(), place = folder.appendingPathComponent("a.m4v")
            let session = try MovieExportSession(movie, MovieExportPreset.all[1], to: place)
            session.task.start()
            movie.delete(Sample.range(0, 2))
            #expect(session.task.wait() == .succeeded && movie.duration == Sample.seconds(1) && movie.tracks.count == 2)
            let made = try Movie(opening: .file(place.path, offset: 0))
            #expect(abs(made.duration.seconds! - 3) < 0.15)
            #expect(try made.picture(at: .zero).isNear(Sample.red))
            #expect(try movie.picture(at: .zero).isNear(Sample.blue))
        }
    }

    @Test func progressAndCancelling() throws {
        try Sample.inFolder { folder in
            let movie = try Sample.both(), preset = MovieExportPreset.all[1]
            let whole = try MovieExportSession(movie, preset, to: folder.appendingPathComponent("a.m4v")).task
            let told = Told()
            whole.whenProgressing { told.progress.append($0) }
            whole.whenOver { told.ends.append($0) }
            #expect(whole.wait() == .ready && !whole.isRunning && whole.progress == 0)
            whole.start()
            #expect(whole.wait() == .succeeded && whole.isOver && whole.progress == 1)
            whole.cancel()
            #expect(whole.state == .succeeded)
            // Those who are told may be so just after those who wait go on.
            for _ in 0..<200 where told.ends.isEmpty { usleep(10000) }
            #expect(told.progress.count > 3 && told.progress == told.progress.sorted() && told.progress.last == 1 && told.ends == [.succeeded])

            let stopped = try MovieExportSession(movie, preset, to: folder.appendingPathComponent("b.m4v")).task
            stopped.whenProgressing { [unowned stopped] _ in stopped.cancel() }
            stopped.start()
            #expect(stopped.wait() == .cancelled && stopped.progress < 1 && stopped.isOver)

            let never = try MovieExportSession(movie, preset, to: folder.appendingPathComponent("c.m4v")).task
            never.whenOver { told.ends.append($0) }
            never.cancel()
            never.start()
            #expect(never.wait() == .cancelled && told.ends == [.succeeded, .cancelled] && !never.isRunning)
            #expect(try Sample.files(in: folder) == ["a.m4v"])
        }
    }

    @Test func compressionPresets() throws {
        #expect(MovieCompressionPreset.identifiers(for: "vide").count == 5 && MovieCompressionPreset.identifiers(for: "soun").count == 3)
        #expect(MovieCompressionPreset.identifiers(for: "text").isEmpty && MovieCompressionPreset.named("QTCompressionOptions240SizeMPEG4Video") == nil)
        let preset = try #require(MovieCompressionPreset.named("QTCompressionOptionsSD480SizeH264Video"))
        #expect(preset.mediaType == "vide" && preset.summary == "H.264, up to 720 \u{D7} 480")
        #expect(MovieCompressionPreset.named("QTCompressionOptionsHighQualityAACAudio")?.summary == "AAC, 64 kbit/s per channel")
        #expect(MovieExportPreset.all[2].summary == "H.264, up to 640 \u{D7} 480, 1.2 Mbit/s; AAC, stereo, 128 kbit/s")
    }

    private final class Told: @unchecked Sendable {
        var progress: [Double] = []
        var ends: [MovieTask.State] = []
    }
}

@Suite struct MovieModernizerTests {
    private func modernized(_ source: URL, _ destination: URL, _ format: MovieModernizer.Format? = .h264) -> MovieTask.State {
        let task = MovieModernizer.task(from: source, to: destination) { format }
        task.start()
        return task.wait()
    }

    /// MPEG-1 is one of the codecs AV Foundation doesn't play that the engine reads and writes.
    @Test(arguments: [(MovieModernizer.Format.h264, "avc1"), (.proRes422, "apcn"), (.proRes4444, "ap4h")]) func converts(_ format: MovieModernizer.Format, _ codec: String) throws {
        try Sample.inFolder { folder in
            let source = folder.appendingPathComponent("a.mov"), place = folder.appendingPathComponent("b.mov")
            try Sample.file("mov", video: .jpeg, audio: .linearPCM, at: source.path)
            #expect(try !MovieModernizer.isNeeded(for: source))
            #expect(modernized(source, place, format) == .notRequired)
            try FileManager.default.removeItem(at: source)
            try Sample.file("mov", video: .mpeg1Video, audio: .aac, at: source.path)
            #expect(try MovieModernizer.isNeeded(for: source))
            let before = try Data(contentsOf: source)
            #expect(modernized(source, place, format) == .succeeded)
            let made = try Movie(opening: .file(place.path, offset: 0))
            // The sound plays as it is, so it is kept.
            #expect(made.tracks.map(\.codec) == ["mp4a", codec] && made.naturalSize == MovieSize(width: 64, height: 48))
            #expect(abs(made.duration.seconds! - 3) < 0.15 && made.hasMovieAtom)
            for (time, color) in [(0.5, Sample.red), (1.5, Sample.green), (2.5, Sample.blue)] { #expect(try made.picture(at: Sample.seconds(time)).isNear(color)) }
            #expect(try !MovieModernizer.isNeeded(for: place))
            #expect(try Data(contentsOf: source) == before)
            #expect(modernized(source, place, format) == .failed(.exists))
            // Saved again, it is still the same kind of ProRes.
            #expect(try Sample.reopened(made).tracks[1].codec == codec)
            #expect(try Sample.files(in: folder) == ["a.mov", "b.mov"])
        }
    }

    /// Old codecs, which AV Foundation doesn't play or QuickTime alone did.
    @Test(arguments: ["cvid", "rle ", "rpza", "SVQ1", "png "]) func oldCodecs(_ codec: String) throws {
        try Sample.inFolder { folder in
            let source = folder.appendingPathComponent("a.mov"), place = folder.appendingPathComponent("b.mov")
            let type = CodecType(rawValue: MediaCore.FourCharacterCode(stringLiteral: codec))
            let format = try #require(VideoEncoder.pixelFormats(for: type).first)
            let encoder = try VideoEncoder(settings: .init(codec: type, width: 64, height: 48, pixelFormat: format, timescale: 1, frameRate: 1))
            let writer = try MediaWriter(url: source.path), track = try writer.addTrack(.video(encoder.format), timescale: 600), movie = try Sample.pictures()
            for second in 0..<3 {
                let picture = PixelBuffer(width: 64, height: 48, format: format, color: encoder.settings.color)
                try PixelConverter(to: format).convert(movie.picture(at: Sample.seconds(Double(second))).buffer, into: picture)
                for var sample in try encoder.encode(picture, presentationTime: MediaTime(value: Int64(second), timescale: 1)) {
                    sample.timing.duration = MediaTime(value: 1, timescale: 1)
                    try writer.write(sample, to: track)
                }
            }
            for var sample in try encoder.finish() {
                sample.timing.duration = MediaTime(value: 1, timescale: 1)
                try writer.write(sample, to: track)
            }
            try writer.finish()
            #expect(try Movie(opening: .file(source.path, offset: 0)).tracks.map(\.codec) == [codec])
            #expect(modernized(source, place) == .succeeded)
            let made = try Movie(opening: .file(place.path, offset: 0))
            #expect(made.tracks.map(\.codec) == ["avc1"])
            for (time, color) in [(0.5, Sample.red), (1.5, Sample.green), (2.5, Sample.blue)] { #expect(try made.picture(at: Sample.seconds(time)).isNear(color)) }
        }
    }

    /// A container that isn't opened, with codecs that are: those go in the new file as they are.
    @Test func containers() throws {
        try Sample.inFolder { folder in
            let source = folder.appendingPathComponent("a.mkv"), place = folder.appendingPathComponent("b.mov")
            try Sample.file("matroska", video: .mpeg4Video, audio: .alac, at: source.path)
            #expect(try MovieModernizer.isNeeded(for: source))
            #expect(modernized(source, place, .proRes4444) == .succeeded)
            #expect(try Movie(opening: .file(place.path, offset: 0)).tracks.map(\.codec) == ["alac", "mp4v"])
            for (video, isNeeded) in [(CodecType.jpeg, false), (.mpeg4Video, true)] {
                let avi = folder.appendingPathComponent("\(video).avi")
                try Sample.file("avi", video: video, at: avi.path)
                #expect(try MovieModernizer.isNeeded(for: avi) == isNeeded)
            }
            #expect(MovieModernizer.Container(Array("FLV".utf8)) == .unreadable && MovieModernizer.Container([]) == .other)
        }
    }

    @Test func failures() throws {
        try Sample.inFolder { folder in
            let source = folder.appendingPathComponent("a.mov"), place = folder.appendingPathComponent("b.mov")
            #expect(throws: MovieError.unreadable) { try MovieModernizer.isNeeded(for: source) }
            #expect(modernized(source, place) == .failed(.unreadable))
            try Sample.file("mov", video: .mpeg1Video, at: source.path)
            #expect(modernized(source, place, nil) == .failed(.unsupportedType))
            #expect(modernized(source, URL(fileURLWithPath: "/nowhere/b.mov")) == .failed(.unwritable))
            let task = MovieModernizer.task(from: source, to: place) { .h264 }
            task.whenProgressing { [unowned task] _ in task.cancel() }
            task.start()
            #expect(task.wait() == .cancelled)
            #expect(try Sample.files(in: folder) == ["a.mov"])
        }
    }
}
