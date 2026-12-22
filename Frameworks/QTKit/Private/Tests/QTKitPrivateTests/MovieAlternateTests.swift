import Foundation
import Testing
@testable import QTKitPrivate

@Suite struct AlternateTests {
    /// Three tracks of sound in one group, all enabled.
    private func movie(_ languages: [String?]) throws -> Movie {
        let movie = Movie()
        for language in languages {
            let sound = try Movie(opening: .data(Sample.sound(seconds: 1), name: "a.wav"))
            movie.add(sound.whole, of: sound, over: Sample.range(0, 1))
            movie.timeline[track: movie.tracks.last!.key]?.language = language
            movie.tracks.last!.alternateGroup = 1
        }
        return movie
    }

    private func enabled(_ movie: Movie) -> [Bool] { movie.tracks.map(\.isEnabled) }

    @Test func byLanguage() throws {
        let movie = try movie(["eng", "fra", "deu"]), date = movie.modification
        movie.chooseAlternates(for: ["es-ES", "fr-CA", "de"])
        #expect(enabled(movie) == [false, true, false] && movie.modification == date)
        movie.chooseAlternates(for: ["de-AT"])
        #expect(enabled(movie) == [false, false, true])
        // None of the languages: it stays.
        movie.chooseAlternates(for: ["ja"])
        #expect(enabled(movie) == [false, false, true])
        // A group that isn't used stays so.
        for track in movie.tracks { track.isEnabled = false }
        movie.chooseAlternates(for: ["en"])
        #expect(enabled(movie) == [false, false, false])
    }

    @Test func byQuality() throws {
        let movie = try movie(["eng", "eng", nil])
        movie.tracks[1].quality = 0x9F
        movie.tracks[0].quality = 0x5F
        movie.chooseAlternates(for: ["en"])
        #expect(enabled(movie) == [false, true, false])
        let unknown = try self.movie([nil, "und"])
        unknown.chooseAlternates(for: ["en"])
        #expect(enabled(unknown) == [true, false])
    }

    @Test func leftAlone() throws {
        let movie = try movie(["eng", "fra"])
        movie.choosesAlternates = false
        movie.chooseAlternates(for: ["fr"])
        #expect(enabled(movie) == [true, true])
        movie.choosesAlternates = true
        #expect(enabled(movie).count { $0 } == 1)
        // Without a group, tracks are heard together.
        let together = try self.movie(["eng", "fra"])
        for track in together.tracks { track.alternateGroup = 0 }
        together.chooseAlternates(for: ["fr"])
        #expect(enabled(together) == [true, true])
    }
}
