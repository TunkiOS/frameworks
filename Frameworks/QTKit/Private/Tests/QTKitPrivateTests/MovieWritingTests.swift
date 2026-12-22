import Foundation
import MediaCore
import MediaFiles
import Testing
@testable import QTKitPrivate

@Suite struct MovieWritingTests {
    @Test func keepsWhatItSays() throws {
        let movie = try Sample.both()
        let (video, sound) = (movie.tracks[0], movie.tracks[1])
        (movie.preferredRate, movie.preferredVolume) = (1.5, 0.5)
        (movie.posterTime, movie.previewRange, movie.selection) = (Sample.seconds(1.5), Sample.range(1, 0.5), Sample.range(2, 0.25))
        movie.currentTime = Sample.seconds(0.5)
        (movie.displayName, movie.copyright) = ("A name", "\u{A9} nobody")
        movie.creation = Date(timeIntervalSinceReferenceDate: 100_000)
        video.creation = Date(timeIntervalSinceReferenceDate: 200_000)
        video.bounds = MovieRect(x: 8, y: 0, width: 128, height: 96)
        (video.layer, sound.volume, sound.isEnabled) = (-3, 0.25, false)
        video.setUsage(.poster, false)
        let again = try Sample.reopened(movie)
        #expect(again.preferredRate == 1.5 && again.preferredVolume == 0.5 && again.duration == Sample.seconds(3))
        #expect(again.posterTime == movie.posterTime && again.previewRange == movie.previewRange && again.selection == movie.selection)
        #expect(again.currentTime == Sample.seconds(0.5) && again.displayName == "A name" && again.copyright == "\u{A9} nobody")
        #expect(again.creation == movie.creation)
        try #require(again.tracks.count == 2)
        #expect(again.tracks[0].creation == video.creation && again.tracks[0].bounds == video.bounds && again.tracks[0].layer == -3)
        #expect(again.tracks[0].usage == [.movie, .preview] && again.tracks[1].usage == .all)
        #expect(again.tracks[1].volume == 0.25 && !again.tracks[1].isEnabled && again.tracks[0].isEnabled)
        #expect(try again.picture(at: Sample.seconds(1.5)).isNear(Sample.green))
    }

    @Test func savesOverItself() throws {
        try Sample.inFolder { folder in
            let path = folder.appendingPathComponent("a.mov").path
            try Sample.pictures().write(to: path)
            let movie = try Movie(opening: .file(path, offset: 0))
            movie.isEditable = true
            movie.delete(Sample.range(0, 1))
            try movie.write(to: path)
            // It still reads what it was opened from.
            #expect(try movie.picture(at: .zero).isNear(Sample.green))
            let again = try Movie(opening: .file(path, offset: 0))
            #expect(again.duration == Sample.seconds(2))
            #expect(try again.picture(at: .zero).isNear(Sample.green))
            #expect(try FileManager.default.contentsOfDirectory(atPath: folder.path) == ["a.mov"])
        }
    }

    @Test func otherTypes() throws {
        try Sample.inFolder { folder in
            let movie = try Sample.both()
            for (type, name) in [("mpg4", "a.mp4"), ("WAVE", "a.wav"), ("M4A ", "a.m4a"), ("VfW ", "a.avi"), ("AIFC", "a.aifc")] {
                let path = folder.appendingPathComponent(name).path
                let format = try #require(MovieFileFormat(type: type))
                try movie.write(to: path, as: format)
                let again = try Movie(opening: .file(path, offset: 0))
                #expect(again.hasAudio && again.hasVideo == format.hasVideo, "\(name)")
                #expect(abs((again.duration - movie.duration).seconds!) < 0.15, "\(name) \(again.duration)")
            }
            #expect(MovieFileFormat(type: "PICT") == nil)
            // A movie with only pictures can't be a sound file.
            #expect(throws: MovieError.unsupportedType) { try Sample.pictures().write(to: folder.appendingPathComponent("b.wav").path, as: MovieFileFormat(type: "WAVE")!) }
        }
    }

    @Test func progress() throws {
        try Sample.inFolder { folder in
            let movie = try Sample.both(), path = folder.appendingPathComponent("a.mov").path
            var told: [Double] = []
            try movie.write(to: path) { told.append($0); return true }
            #expect(!told.isEmpty && told == told.sorted() && told.allSatisfy { (0...1).contains($0) })
            #expect(throws: MovieError.cancelled) { try movie.write(to: folder.appendingPathComponent("b.mov").path) { _ in false } }
            #expect(throws: MovieError.unwritable) { try movie.write(to: "/nowhere/a.mov") }
            #expect(try FileManager.default.contentsOfDirectory(atPath: folder.path) == ["a.mov"])
        }
    }

    /// Tracks' names go in and out of files, and into the user data that is there.
    @Test func trackNames() throws {
        let movie = try Sample.both()
        (movie.tracks[0].displayName, movie.tracks[1].displayName) = ("Pictures", "S\u{F6}und")
        for again in [try Sample.reopened(movie), try Sample.reopened(Sample.reopened(movie))] {
            #expect(again.tracks.map(\.displayName) == ["Pictures", "S\u{F6}und"] && again.duration == movie.duration)
            #expect(try again.picture(at: Sample.seconds(1.5)).isNear(Sample.green))
        }
        movie.tracks[0].displayName = nil
        try Sample.inFolder { folder in
            for name in ["a.mov", "a.mp4"] {
                let path = folder.appendingPathComponent(name).path
                try movie.write(to: path, as: MovieFileFormat(savingOver: path))
                let again = try Movie(opening: .file(path, offset: 0))
                #expect(again.tracks.map(\.displayName) == [nil, "S\u{F6}und"])
                #expect(try again.picture(at: Sample.seconds(2.5)).isNear(Sample.blue))
            }
        }
        // By hand: a track with user data, and one without.
        func atom(_ type: String, _ body: [UInt8]) -> [UInt8] { [0, 0, 0, UInt8(body.count + 8)] + Array(type.utf8) + body }
        var atoms = MovieAtoms()
        atoms.tracks = ["a", nil, "bc"].map { name in
            var track = MovieAtoms.Track()
            track.name = name
            return track
        }
        var bytes = atom("moov", atom("trak", atom("udta", atom("tagc", [1]) + [0, 0, 0, 0]) + atom("mdia", [])) + atom("trak", []) + atom("trak", atom("mdia", [])))
        atoms.writeNames(into: &bytes)
        #expect(bytes == atom("moov", atom("trak", atom("udta", atom("name", Array("a".utf8)) + atom("tagc", [1]) + [0, 0, 0, 0]) + atom("mdia", []))
                              + atom("trak", []) + atom("trak", atom("mdia", []) + atom("udta", atom("name", Array("bc".utf8))))))
    }

    /// QuickTime files keep artwork, as the MPEG-4 types do.
    @Test func artwork() throws {
        let movie = try Sample.pictures()
        guard case .media(let source, _)? = movie.timeline.tracks[0].segments.first?.content,
              case .data(let block)? = try MediaReader(source: source).nextSample()?.sample.content else { throw MovieError.noPicture }
        movie.artwork = [MediaArtwork(data: block, mimeType: "image/jpeg")]
        let again = try Sample.reopened(movie)
        #expect(again.artwork.map { Data($0.data.bytes) } == [Data(block.bytes)] && again.tracks.count == 1)
        #expect(again.commonMetadata.contains { $0.key == "artwork" })
        #expect(try again.picture(at: Sample.seconds(2.5)).isNear(Sample.blue))
    }

    @Test func metadata() throws {
        let movie = try Sample.pictures()
        movie.displayName = "First"
        movie.displayName = "Second"
        let items = movie.commonMetadata
        #expect(items == [MovieMetadataItem(key: "title", keySpace: "comn", value: .text("Second"))])
        #expect(movie.metadataFormats == ["com.apple.quicktime.udta"])
        #expect(movie.metadata(inFormat: "com.apple.quicktime.udta").map(\.key) == ["@nam"] && movie.metadata(inFormat: "org.id3").isEmpty)
        movie.displayName = nil
        #expect(movie.metadata.isEmpty)
    }

    /// The header's fields at the offsets the specification gives, in a movie atom made by hand.
    @Test func atoms() throws {
        var movie = MovieAtoms.Movie()
        (movie.timeScale, movie.preferredRate, movie.poster, movie.current) = (90, -2, 7, 45)
        movie.creation = Date(timeIntervalSinceReferenceDate: 0)
        let bytes = MovieAtoms.emptyMovie(movie)
        let start = try #require(bytes.indices.first { Array(bytes[$0...].prefix(4)) == Array("mvhd".utf8) }) + 4
        func number(_ offset: Int) -> UInt32 { bytes[start + offset..<start + offset + 4].reduce(0) { $0 << 8 | UInt32($1) } }
        #expect(number(4) == 3_061_152_000 && number(12) == 90 && number(20) == 0xFFFE_0000 && number(80) == 7 && number(92) == 45 && number(96) == 1)
        let read = try #require(MovieAtoms(HeldBytes(Data(bytes))))
        #expect(read.movie == movie && read.tracks.isEmpty)
        #expect(MovieAtoms(HeldBytes(Data(bytes.prefix(30)))) == nil && MovieAtoms(HeldBytes(Data(count: 100))) == nil)
    }
}
