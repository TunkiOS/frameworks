import Foundation
import MediaCore
import MediaPlayback
import PixelBuffers
import Testing
import VideoCodec
@testable import QTKitPrivate

/// Movies made with the engine's own encoders.
enum Sample {
    /// A picture of one color.
    static func image(_ color: (red: UInt8, green: UInt8, blue: UInt8), width: Int = 64, height: Int = 48) -> MovieImage {
        let pixel = [color.blue, color.green, color.red, 255]
        return MovieImage(width: width, height: height, bytesPerRow: width * 4, bytes: Data((0..<width * height).flatMap { _ in pixel }))
    }

    static let red: (UInt8, UInt8, UInt8) = (230, 20, 20), green: (UInt8, UInt8, UInt8) = (20, 200, 20), blue: (UInt8, UInt8, UInt8) = (20, 20, 230)

    /// Red, green and blue for a second each.
    static func pictures(codec: String = "jpeg") throws -> Movie {
        let movie = Movie()
        for color in [red, green, blue] { try movie.add(image(color), for: MovieTime(value: 600, scale: 600), codec: codec) }
        return movie
    }

    /// A WAV file of so many seconds of 16-bit sound at 8 kHz.
    static func sound(seconds: Int) -> Data {
        let samples = (0..<8000 * seconds).map { Int16(12000 * sin(Double($0) * 2 * .pi * 440 / 8000)) }
        func little<T: FixedWidthInteger>(_ value: T) -> [UInt8] { withUnsafeBytes(of: value.littleEndian, Array.init) }
        let format = little(UInt16(1)) + little(UInt16(1)) + little(UInt32(8000)) + little(UInt32(16000)) + little(UInt16(2)) + little(UInt16(16))
        let body = samples.flatMap(little)
        let chunks = Array("WAVEfmt ".utf8) + little(UInt32(16)) + format + Array("data".utf8) + little(UInt32(body.count)) + body
        return Data(Array("RIFF".utf8) + little(UInt32(chunks.count)) + chunks)
    }

    /// The pictures with sound under them.
    static func both() throws -> Movie {
        let movie = try pictures(), sound = try Movie(opening: .data(sound(seconds: 3), name: "a.wav"))
        movie.add(sound.whole, of: sound, over: movie.whole)
        return movie
    }

    static func reopened(_ movie: Movie) throws -> Movie { try Movie(opening: .data(movie.fileContents(), name: "a.mov")) }

    static func seconds(_ value: Double) -> MovieTime { MovieTime(value: Int64((value * 600).rounded()), scale: 600) }
    static func range(_ start: Double, _ duration: Double) -> MovieTimeRange { MovieTimeRange(start: seconds(start), duration: seconds(duration)) }

    /// A folder of its own, removed after.
    static func inFolder(_ body: (URL) throws -> Void) throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        try body(folder)
    }
}

extension MoviePicture {
    /// The color at a point, from 0 to 1 across and down.
    func color(_ x: Double = 0.5, _ y: Double = 0.5) -> (red: Int, green: Int, blue: Int, alpha: Int) {
        withUnsafeBytes { bytes in
            let first = Int(y * Double(height)) * bytesPerRow + Int(x * Double(width)) * 4
            return (Int(bytes[first + 2]), Int(bytes[first + 1]), Int(bytes[first]), Int(bytes[first + 3]))
        }
    }

    /// Whether the color at a point is near another, as lossy codecs leave it.
    func isNear(_ other: (UInt8, UInt8, UInt8), _ x: Double = 0.5, _ y: Double = 0.5) -> Bool {
        let mine = color(x, y)
        return abs(mine.red - Int(other.0)) < 24 && abs(mine.green - Int(other.1)) < 24 && abs(mine.blue - Int(other.2)) < 24 && mine.alpha == 255
    }
}

/// Which of the sample colors a picture is.
private func name(_ picture: MoviePicture) -> String {
    picture.isNear(Sample.red) ? "red" : picture.isNear(Sample.green) ? "green" : picture.isNear(Sample.blue) ? "blue" : "\(picture.color())"
}

@Suite struct MovieContentsTests {
    @Test func empty() throws {
        let movie = Movie()
        #expect(movie.duration == .zero && movie.duration.scale == 600 && movie.naturalSize == .zero && movie.isEditable)
        #expect(!movie.hasVideo && !movie.hasAudio && movie.loadState == .complete)
        let again = try Sample.reopened(movie)
        #expect(again.tracks.isEmpty && again.timeScale == 600 && again.hasMovieAtom && !again.isEditable)
        #expect(throws: MovieError.noPicture) { try movie.picture(at: .zero) }
    }

    @Test func stills() throws {
        let movie = try Sample.pictures()
        #expect(movie.tracks.count == 1 && movie.duration == Sample.seconds(3))
        let track = try #require(movie.tracks.first)
        #expect(track.mediaType == "vide" && track.codec == "jpeg")
        #expect(track.sampleCount == 3)
        #expect(track.mediaScale == 600)
        #expect(movie.naturalSize == MovieSize(width: 64, height: 48) && track.dimensions == movie.naturalSize)
        #expect(try name(movie.picture(at: .zero)) == "red")
        #expect(try name(movie.picture(at: Sample.seconds(1.5))) == "green")
        // The end shows the last picture.
        #expect(try name(movie.picture(at: Sample.seconds(3))) == "blue")
        let large = try movie.picture(at: .zero, size: MovieSize(width: 100, height: 200))
        #expect(large.width == 100 && large.height == 200 && name(large) == "red")
    }

    /// One the engine has no encoder for becomes JPEG.
    @Test(arguments: ["jpeg", "mp4v", "8BPS"]) func codecs(_ codec: String) throws {
        let movie = Movie()
        try movie.add(Sample.image(Sample.green, width: 63, height: 49), for: Sample.seconds(1), codec: codec, quality: 0x3FF)
        #expect(movie.naturalSize == MovieSize(width: 63, height: 49))
        #expect(movie.tracks[0].codec == (codec == "mp4v" ? "mp4v" : "jpeg"))
        #expect(try name(movie.picture(at: .zero)) == "green")
    }

    @Test(arguments: ["avc1", "hvc1"]) func colorsAndLengths(_ codec: String) throws {
        let movie = Movie()
        for _ in 0..<3 { try movie.add(Sample.image(Sample.red), for: MovieTime(value: 20, scale: 600), codec: codec, quality: 0x3FF) }
        let color = try movie.picture(at: .zero).color()
        #expect(abs(color.red - 230) < 4 && abs(color.green - 20) < 4 && abs(color.blue - 20) < 4, "\(color)")
        // One right after the other, with nothing between.
        #expect(movie.tracks[0].sampleCount == 3 && movie.duration == MovieTime(value: 60, scale: 600))
        #expect(movie.timeline.tracks[0].segments.count == 3)
    }

    @Test func badImages() {
        let movie = Movie()
        #expect(throws: MovieError.noPicture) { try movie.add(MovieImage(width: 4, height: 4, bytesPerRow: 16, bytes: Data(count: 10)), for: Sample.seconds(1)) }
        #expect(throws: MovieError.noPicture) { try movie.add(MovieImage(width: 0, height: 4, bytesPerRow: 16, bytes: Data(count: 64)), for: Sample.seconds(1)) }
        #expect(movie.tracks.isEmpty)
    }

    @Test func sound() throws {
        let movie = try Movie(opening: .data(Sample.sound(seconds: 2), name: "a.wav"))
        #expect(movie.hasAudio && !movie.hasVideo && movie.duration == Sample.seconds(2) && !movie.hasMovieAtom)
        let track = movie.tracks[0]
        #expect(track.mediaType == "soun" && track.sound?.sampleRate == 8000 && track.sound?.channels == 1 && track.sound?.bitsPerSample == 16)
        #expect(track.has(characteristic: "ears") && !track.has(characteristic: "eyes"))
        #expect(track.volume == 1 && track.mediaDuration == Sample.seconds(2))
    }

    @Test func failures() throws {
        #expect(throws: MovieError.unreadable) { try Movie(opening: .file("/nowhere/a.mov", offset: 0)) }
        #expect(throws: MovieError.notAMovie) { try Movie(opening: .data(Data("not a movie at all".utf8), name: "")) }
        #expect(throws: MovieError.notAMovie) { try Movie(opening: .data(Data(), name: "a.mov")) }
        #expect(!OpenedMovie.canOpen(.file("/", offset: 0)))
        // A movie cut short, with no movie atom left.
        let whole = try Sample.pictures().fileContents()
        #expect(throws: MovieError.notAMovie) { try Movie(opening: .data(whole.prefix(200), name: "a.mov")) }
    }

    @Test func offset() throws {
        try Sample.inFolder { folder in
            let path = folder.appendingPathComponent("a.bin").path
            try (Data(count: 1000) + Sample.pictures().fileContents()).write(to: URL(fileURLWithPath: path))
            #expect(try Movie(opening: .file(path, offset: 1000)).duration == Sample.seconds(3))
            #expect(throws: MovieError.self) { try Movie(opening: .file(path, offset: 1 << 40)) }
        }
    }

    @Test func loading() throws {
        let movie = Movie.loading()
        var events: [Movie.Event] = []
        movie.addObserver { events.append($0) }
        movie.play()
        #expect(movie.loadState == .loading && movie.rate == 0)
        movie.finishLoading(.success(try OpenedMovie(.data(Sample.pictures().fileContents(), name: ""))))
        #expect(movie.loadState == .complete && movie.tracks.count == 1 && events.first == .loadStateChanged && events.contains(.naturalSizeChanged))
        let failed = Movie.loading()
        failed.finishLoading(.failure(.unreadable))
        #expect(failed.loadState == .failed && failed.loadError == .unreadable)
    }

    /// A still image's file is a movie of one picture, which can be edited and saved.
    @Test(arguments: [("jpeg", CodecType.jpeg, "yuvj420p"), ("png ", .png, "rgb24"), ("tiff", .tiff, "rgb24"), ("bmp ", .bmp, "bgr24")])
    func stillImages(_ codec: String, _ type: CodecType, _ pixels: String) throws {
        let format = try #require(PixelFormat(ffmpegName: pixels) ?? .i420)
        let picture = PixelBuffer(width: 64, height: 48, format: format, color: type == .jpeg ? ColorInfo(matrix: .smpte170M, range: .full) : .sRGB)
        try PixelConverter(to: format).convert(Sample.pictures().picture(at: Sample.seconds(1.5)).buffer, into: picture)
        let encoder = try VideoEncoder(settings: .init(codec: type, width: 64, height: 48, pixelFormat: format, timescale: 1, color: picture.color))
        let sample = try #require(try (encoder.encode(picture, presentationTime: .zero) + encoder.finish()).first)
        guard case .data(let block) = sample.content else { throw MovieError.noPicture }
        let movie = try Movie(opening: .data(Data(block.bytes), name: ""))
        #expect(movie.tracks.map(\.codec) == [codec] && movie.duration == Sample.seconds(1) && !movie.hasMovieAtom)
        #expect(movie.naturalSize == MovieSize(width: 64, height: 48))
        #expect(try movie.picture(at: .zero).isNear(Sample.green) && movie.picture(at: Sample.seconds(0.9)).isNear(Sample.green))
        let again = try Sample.reopened(movie)
        // A QuickTime file has no code for BMP, which is encoded anew.
        #expect(again.tracks.map(\.codec) == [codec == "bmp " ? "avc1" : codec] && again.duration == movie.duration)
        #expect(try again.picture(at: Sample.seconds(0.5)).isNear(Sample.green))
        // Among other pictures.
        let colors = try Sample.pictures()
        colors.insert(movie.whole, of: movie, at: Sample.seconds(1))
        #expect(colors.duration == Sample.seconds(4))
        #expect(try colors.picture(at: Sample.seconds(0.5)).isNear(Sample.red) && colors.picture(at: Sample.seconds(1.5)).isNear(Sample.green))
    }

    /// Images are added in the codec asked for.
    @Test(arguments: ["jpeg", "png ", "tiff", "rle ", "apco", "apcs", "apcn", "apch", "ap4h"]) func imageCodecs(_ codec: String) throws {
        let movie = Movie()
        try movie.add(Sample.image(Sample.blue, width: 63, height: 47), for: Sample.seconds(1), codec: codec)
        #expect(movie.tracks.map(\.codec) == [codec] && movie.naturalSize == MovieSize(width: 63, height: 47))
        #expect(try movie.picture(at: .zero).isNear(Sample.blue))
        #expect(try Sample.reopened(movie).tracks.map(\.codec) == [codec])
    }

    @Test func fileTypes() {
        let common = MovieFileTypes.extensions([])
        #expect(common.contains("mov") && common.contains("mqv") && common.contains("mp3") && !common.contains("png") && !common.contains("mkv"))
        #expect(MovieFileTypes.extensions(.stillImages) == common + ["jpg", "jpeg", "png", "tif", "tiff", "bmp", "gif"] && MovieFileTypes.extensions(.translatable).contains("mkv"))
        #expect(MovieFileTypes.extensions(Options(rawValue: 0xFFFF)).contains("mkv"))
        #expect(MovieFileTypes.uniformTypes([]).first == "com.apple.quicktime-movie")
    }

    typealias Options = MovieFileTypes.Options
}

@Suite struct MovieEditingTests {
    private func colors(_ movie: Movie, _ times: Double...) throws -> [String] {
        try times.map { time in
            do { return name(try movie.picture(at: Sample.seconds(time))) } catch MovieError.noPicture { return "none" }
        }
    }

    @Test func insertAndDelete() throws {
        let movie = try Sample.pictures(), other = Movie()
        try other.add(Sample.image(Sample.blue), for: Sample.seconds(2))
        movie.insert(Sample.range(0, 1), of: other, at: Sample.seconds(1))
        #expect(movie.duration == Sample.seconds(4) && movie.tracks.count == 1)
        #expect(try colors(movie, 0.5, 1.5, 2.5, 3.5) == ["red", "blue", "green", "blue"])
        movie.delete(Sample.range(0.5, 1.5))
        #expect(movie.duration == Sample.seconds(2.5))
        #expect(try colors(movie, 0.25, 0.75, 2) == ["red", "green", "blue"])
        movie.insertEmpty(Sample.range(0, 1))
        #expect(movie.duration == Sample.seconds(3.5) && movie.tracks[0].range == Sample.range(1, 2.5))
        #expect(try colors(movie, 0.5, 1.25) == ["none", "red"])
    }

    @Test func ownContents() throws {
        let movie = try Sample.pictures()
        movie.insert(Sample.range(1, 1), of: movie, at: .zero)
        #expect(movie.tracks.count == 1)
        #expect(try colors(movie, 0.5, 1.5, 2.5, 3.5) == ["green", "red", "green", "blue"])
    }

    @Test func scaling() throws {
        let movie = try Sample.both()
        movie.scale(Sample.range(0, 1), to: Sample.seconds(4))
        #expect(movie.duration == Sample.seconds(6) && movie.tracks.allSatisfy { $0.range == Sample.range(0, 6) })
        #expect(try colors(movie, 3.5, 4.5) == ["red", "green"])
        movie.scale(Sample.range(0, 4), to: .zero)
        #expect(movie.duration == Sample.seconds(2))
    }

    /// A picture of another size makes a new track, as does something laid over what is there.
    @Test func tracks() throws {
        let movie = try Sample.pictures()
        try movie.add(Sample.image(Sample.red, width: 32, height: 32), for: Sample.seconds(1))
        #expect(movie.tracks.count == 2 && movie.tracks[1].range == Sample.range(3, 1) && Set(movie.tracks.map(\.id)).count == 2)
        let other = try Sample.pictures()
        movie.add(Sample.range(0, 2), of: other, over: Sample.range(1, 1))
        #expect(movie.tracks.count == 3 && movie.duration == Sample.seconds(4) && movie.tracks[2].range == Sample.range(1, 1))
        // Lower layers are in front.
        #expect(try colors(movie, 1.25, 1.75) == ["green", "green"])
        movie.tracks[2].layer = -1
        #expect(try colors(movie, 1.25, 1.75) == ["red", "green"])
        movie.tracks[2].isEnabled = false
        #expect(try colors(movie, 1.25) == ["green"])
        let removed = movie.tracks[2]
        movie.remove(removed)
        #expect(movie.tracks.count == 2 && removed.movie == nil)
    }

    @Test func trackEditing() throws {
        let movie = try Sample.both(), sound = movie.tracks[1], video = movie.tracks[0]
        sound.delete(Sample.range(0, 1))
        #expect(sound.range == Sample.range(0, 2) && video.range == Sample.range(0, 3))
        sound.insertEmpty(Sample.range(0, 0.5))
        #expect(sound.range == Sample.range(0.5, 2))
        sound.scale(Sample.range(0.5, 1), to: Sample.seconds(2))
        #expect(sound.range == Sample.range(0.5, 3) && movie.duration == Sample.seconds(3.5))
        let other = try Sample.pictures()
        video.insert(Sample.range(2, 1), of: other.tracks[0], over: Sample.range(0, 2))
        #expect(video.range == Sample.range(0, 5))
        #expect(try colors(movie, 1.9, 2.1) == ["blue", "red"])
        let added = try #require(movie.addTrack(with: Sample.range(0, 1), of: other.tracks[0], at: Sample.seconds(5)))
        #expect(added.range == Sample.range(5, 1) && added.movie === movie && added !== video)
        try video.add(Sample.image(Sample.green), for: Sample.seconds(1))
        #expect(video.range == Sample.range(0, 6))
    }

    @Test func selectionFollowsEdits() throws {
        let movie = try Sample.pictures(), other = try Sample.pictures()
        movie.selection = Sample.range(1, 1)
        movie.insert(Sample.range(0, 1), of: other, at: .zero)
        #expect(movie.selection == Sample.range(2, 1))
        movie.insert(Sample.range(0, 1), of: other, at: Sample.seconds(3))
        #expect(movie.selection == Sample.range(2, 1))
        movie.delete(Sample.range(0, 2.5))
        #expect(movie.selection == Sample.range(0, 0.5))
        movie.selection = Sample.range(2, 100)
        #expect(movie.selection == Sample.range(2, 0.5))
        // Replacing puts all of a movie with no selection, and selects it.
        movie.selection = Sample.range(0.5, 1)
        other.selection = Sample.range(1, 2)
        movie.replaceSelection(with: other)
        #expect(movie.duration == Sample.seconds(3.5) && movie.selection == Sample.range(0.5, 2))
        other.selection = Sample.range(0, 0)
        movie.appendSelection(of: other)
        #expect(movie.duration == Sample.seconds(6.5) && movie.selection == Sample.range(0.5, 2))
    }

    @Test func partsAndCopies() throws {
        let movie = try Sample.both()
        movie.add([Chapter(title: "a", start: .zero), Chapter(title: "b", start: Sample.seconds(2))])
        movie.displayName = "Name"
        let part = movie.movie(of: Sample.range(1, 1.5))
        #expect(part.duration == Sample.seconds(1.5) && part.isEditable && part.tracks.filter { !$0.isChapterTrack }.count == 2 && part.displayName == "Name")
        #expect(part.chapters == [Chapter(title: "a", start: .zero), Chapter(title: "b", start: Sample.seconds(1))])
        #expect(try colors(part, 0.5, 1.25) == ["green", "blue"])
        let copy = movie.copy()
        copy.delete(Sample.range(0, 1))
        #expect(copy.duration == Sample.seconds(2) && movie.duration == Sample.seconds(3))
        #expect(copy.tracks.map(\.id) == movie.tracks.map(\.id))
    }

    @Test func changes() throws {
        let movie = try Sample.pictures()
        var events: [Movie.Event] = []
        let token = movie.addObserver { events.append($0) }
        movie.currentTime = Sample.seconds(3)
        #expect(events.contains(.timeChanged))
        events = []
        movie.delete(Sample.range(0, 1))
        #expect(events.contains(.edited) && events.contains(.timeChanged) && movie.currentTime == Sample.seconds(2))
        movie.removeObserver(token)
        events = []
        movie.delete(Sample.range(0, 1))
        #expect(events.isEmpty)
    }

    @Test func timeScale() throws {
        let movie = try Sample.pictures()
        movie.setTimeScale(300)
        #expect(movie.timeScale == 600)
        movie.setTimeScale(1200)
        #expect(movie.timeScale == 1200 && movie.duration.value == 3600)
    }

    @Test func geometry() throws {
        let movie = try Sample.pictures(), track = movie.tracks[0]
        track.dimensions = MovieSize(width: 128, height: 48)
        #expect(movie.naturalSize == MovieSize(width: 128, height: 48))
        track.bounds = MovieRect(x: 10, y: 20, width: 64, height: 96)
        #expect(track.bounds == MovieRect(x: 10, y: 20, width: 64, height: 96) && movie.naturalSize == MovieSize(width: 64, height: 96))
        movie.naturalSize = MovieSize(width: 32, height: 48)
        #expect(movie.naturalSize == MovieSize(width: 32, height: 48) && movie.currentSize == movie.naturalSize)
        movie.currentSize = MovieSize(width: 5, height: 5)
        #expect(movie.currentSize.width == 5 && movie.naturalSize.width == 32)
    }

    /// Two tracks side by side, the second in the right half.
    @Test func compositing() throws {
        let movie = Movie(), other = Movie()
        try movie.add(Sample.image(Sample.red), for: Sample.seconds(1))
        try other.add(Sample.image(Sample.blue), for: Sample.seconds(1))
        let track = try #require(movie.addTrack(with: other.whole, of: other.tracks[0], at: .zero))
        track.bounds = MovieRect(x: 64, y: 0, width: 64, height: 48)
        let picture = try movie.picture(at: .zero)
        #expect(picture.width == 128 && picture.isNear(Sample.red, 0.25) && picture.isNear(Sample.blue, 0.75))
        track.bounds = MovieRect(x: 64, y: 48, width: 64, height: 48)
        // Where no track has a picture there is nothing.
        #expect(try movie.picture(at: .zero).color(0.75, 0.25).alpha == 0)
    }

    @Test func rotation() throws {
        // A quarter turn clockwise: what is at the left goes to the top.
        let movie = Movie()
        var image = Sample.image(Sample.red)
        for row in 0..<48 { for x in 32..<64 { image.bytes.replaceSubrange(row * 256 + x * 4..<row * 256 + x * 4 + 3, with: [230, 20, 20]) } }
        try movie.add(image, for: Sample.seconds(1), quality: 0x3FF)
        movie.tracks[0].matrix = MovieMatrix(a: 0, b: 1, c: -1, d: 0, x: 48, y: 0)
        #expect(movie.naturalSize == MovieSize(width: 48, height: 64))
        let picture = try movie.picture(at: .zero)
        #expect(picture.isNear(Sample.red, 0.5, 0.25) && picture.isNear(Sample.blue, 0.5, 0.75))
    }

    @Test func apertures() throws {
        let movie = try Sample.pictures(), track = movie.tracks[0]
        #expect(!movie.hasApertureDimensions)
        track.pixelAspect = 2
        track.clean = MovieSize(width: 32, height: 24)
        track.generateApertureDimensions()
        #expect(movie.hasApertureDimensions && track.dimensions(for: .production) == MovieSize(width: 128, height: 48))
        movie.apertureMode = .clean
        #expect(movie.naturalSize == MovieSize(width: 64, height: 24))
        #expect(try name(movie.picture(at: .zero)) == "red")
        // Dimensions of one's own bring classic mode back.
        track.dimensions = MovieSize(width: 10, height: 10)
        #expect(movie.apertureMode == .classic && movie.naturalSize.width == 10)
        track.removeApertureDimensions()
        #expect(!movie.hasApertureDimensions)
    }
}

@Suite struct ChapterTests {
    private func movie() throws -> Movie {
        let movie = try Sample.pictures()
        movie.add([Chapter(title: "three", start: Sample.seconds(2)), Chapter(title: "one", start: .zero), Chapter(title: "two", start: Sample.seconds(1))])
        return movie
    }

    @Test func order() throws {
        let movie = try movie()
        #expect(movie.chapters.map(\.title) == ["one", "two", "three"])
        #expect(movie.tracks.count == 2 && movie.chapterTrack?.mediaType == "text" && movie.chapterTrack?.sampleCount == 3)
        #expect([0, 0.99, 1, 2.5, 9].map { movie.chapterIndex(at: Sample.seconds($0)) } == [0, 0, 1, 2, 2])
        movie.add([Chapter(title: "outside", start: Sample.seconds(4)), Chapter(title: "2", start: Sample.seconds(1))])
        #expect(movie.chapters.map(\.title) == ["one", "2", "three"])
        movie.removeChapters()
        #expect(movie.chapters.isEmpty && movie.tracks.count == 1 && movie.chapterIndex(at: .zero) == nil)
    }

    @Test func followEdits() throws {
        let movie = try movie()
        movie.delete(Sample.range(0.5, 1))
        #expect(movie.chapters == [Chapter(title: "one", start: .zero), Chapter(title: "two", start: Sample.seconds(0.5)), Chapter(title: "three", start: Sample.seconds(1))])
        movie.delete(Sample.range(0, 0.5))
        #expect(movie.chapters.map(\.title) == ["two", "three"])
        movie.scale(Sample.range(0, 0.5), to: Sample.seconds(1))
        #expect(movie.chapters.last?.start == Sample.seconds(1))
        movie.insertEmpty(Sample.range(0, 1))
        #expect(movie.chapters.map(\.start) == [.zero, Sample.seconds(2)])
    }

    @Test func written() throws {
        let again = try Sample.reopened(movie())
        #expect(again.chapters.map(\.title) == ["one", "two", "three"] && again.chapters.map(\.start) == [0, 1, 2].map { Sample.seconds($0) })
        #expect(again.chapterTrack != nil && again.tracks.filter { !$0.isChapterTrack }.count == 1)
    }
}
