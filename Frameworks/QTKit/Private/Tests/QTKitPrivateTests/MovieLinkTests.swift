import Foundation
import MediaCore
import Testing
@testable import QTKitPrivate

extension Sample {
    /// A QuickTime file with one text track, laid out as the file format's specification says:
    /// each text shows for a second.
    static func texts(_ texts: [String], name: String) -> Data {
        func number(_ value: Int, _ count: Int = 4) -> [UInt8] { (0..<count).reversed().map { UInt8(truncatingIfNeeded: value >> ($0 * 8)) } }
        func atom(_ type: String, _ body: [UInt8]...) -> [UInt8] { number(body.joined().count + 8) + Array(type.utf8) + body.joined() }
        func zeros(_ count: Int) -> [UInt8] { [UInt8](repeating: 0, count: count) }
        let matrix = [1 << 16, 0, 0, 0, 1 << 16, 0, 0, 0, 1 << 30].flatMap { number($0) }
        let samples = texts.map { number($0.utf8.count, 2) + Array($0.utf8) }, length = texts.count * 600
        let type = atom("ftyp", Array("qt  ".utf8), number(0), Array("qt  ".utf8))
        let table = atom("stbl",
                         atom("stsd", number(0), number(1), atom("text", zeros(6), number(1, 2), zeros(43))),
                         atom("stts", number(0), number(1), number(texts.count), number(600)),
                         atom("stsc", number(0), number(1), number(1), number(texts.count), number(1)),
                         atom("stsz", number(0), number(0), number(texts.count), samples.flatMap { number($0.count) }),
                         atom("stco", number(0), number(1), number(type.count + 8)))
        let information = atom("minf", atom("gmhd", atom("gmin", zeros(16))), atom("dinf", atom("dref", number(0), number(1), atom("url ", number(1)))), table)
        let media = atom("mdia", atom("mdhd", number(0), zeros(8), number(600), number(length), zeros(4)),
                         atom("hdlr", number(0), Array("mhlrtext".utf8), zeros(13)), information)
        // Not enabled, as such tracks are, so that their text isn't shown.
        let track = atom("trak", atom("tkhd", number(0xE), zeros(8), number(1), zeros(4), number(length), zeros(16), matrix, zeros(8)),
                         atom("udta", atom("name", Array(name.utf8))), media)
        let movie = atom("moov", atom("mvhd", number(0), zeros(8), number(600), number(length), number(1 << 16), number(256, 2), zeros(10), matrix, zeros(24), number(2)), track)
        return Data(type + atom("mdat", samples.flatMap { $0 }) + movie)
    }
}

@Suite struct MovieLinkTests {
    @Test func text() {
        #expect(MovieLink(text: "<a.html>") == MovieLink(address: "a.html"))
        #expect(MovieLink(text: " A<../b.html#c> T<myself>\n") == MovieLink(address: "../b.html#c", isAutomatic: true, target: "myself"))
        for text in ["", "a.html", "<>", "<a.html", "see <a.html>"] { #expect(MovieLink(text: text) == nil, "\(text)") }
    }

    /// What is on this computer and what is on a network don't open each other.
    @Test func destinations() {
        let local = URL(fileURLWithPath: "/movies/a.mov"), remote = URL(string: "http://example.com/movies/a.mov")!
        func destination(_ address: String, _ movie: URL?) -> String? { MovieLink(address: address).destination(from: movie)?.absoluteString }
        #expect(destination("../b.html#c", local) == "file:///b.html#c" && destination("../b.html", remote) == "http://example.com/b.html")
        #expect(destination("http://example.com/", local) == nil && destination("file:///b.html", remote) == nil)
        #expect(destination("https://example.com/", remote) != nil && destination("javascript:x()", remote) == nil)
        #expect(destination("b.html", nil) == nil && destination("file:///b.html", nil) == "file:///b.html" && destination("http://example.com/", nil) == nil)
    }

    @Test func track() throws {
        let movie = try Movie(opening: .data(Sample.texts(["<a.html>", "A<b.html>", "nothing"], name: "HREFTrack"), name: "a.mov"))
        #expect(movie.tracks.count == 1 && !movie.tracks[0].isEnabled && movie.duration == Sample.seconds(3))
        #expect(movie.link(at: .zero)?.address == "a.html" && movie.link(at: Sample.seconds(1.5))?.address == "b.html")
        #expect(movie.link(at: Sample.seconds(2)) == nil)
        // It goes along with an edit, and into another movie.
        movie.delete(Sample.range(0.5, 1))
        #expect(movie.link(at: Sample.seconds(0.4))?.address == "a.html" && movie.link(at: Sample.seconds(0.5))?.address == "b.html")
        let other = try Sample.pictures()
        #expect(other.link(at: .zero) == nil)
        other.insert(Sample.range(0, 1), of: movie, at: Sample.seconds(1))
        #expect(other.link(at: Sample.seconds(0.5)) == nil && other.link(at: Sample.seconds(1.2))?.address == "a.html")
        // Saved, it is an HREF track still.
        let saved = try Sample.reopened(movie)
        #expect(saved.link(at: .zero)?.address == "a.html" && saved.link(at: Sample.seconds(0.7))?.address == "b.html")
        let named = try Movie(opening: .data(Sample.texts(["<a.html>"], name: "Subtitles"), name: "a.mov"))
        #expect(named.link(at: .zero) == nil)
    }

    @Test func opensByItself() throws {
        let links = try Movie(opening: .data(Sample.texts(["<a.html>", "A<b.html>", "<c.html>"], name: "HREFTrack"), name: "a.mov"))
        let movie = try Sample.pictures(), clock = SetClock()
        movie.add(links.whole, of: links, over: movie.whole)
        (movie.clock, movie.makeOutput) = (clock, { nil })
        var reached: [String] = []
        movie.addObserver { if case .reachedLink(let link) = $0 { reached.append(link.address) } }
        movie.currentTime = Sample.seconds(1)
        #expect(reached.isEmpty)
        movie.currentTime = .zero
        movie.play()
        for _ in 0..<50 { clock.advance(1.0 / 30); movie.task() }
        #expect(reached == ["b.html"])
        movie.stop()
        movie.play()
        for _ in 0..<50 { clock.advance(1.0 / 30); movie.task() }
        #expect(reached == ["b.html"])
    }
}
