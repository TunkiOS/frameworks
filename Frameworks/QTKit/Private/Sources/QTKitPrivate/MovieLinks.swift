import Foundation
import MediaCore
import MediaFiles

/// An address a movie has for a part of it, from its HREF track.
///
/// QuickTime's guide to interactive movies describes the track: one of text, named
/// `HREFTrack`, whose samples are `<address>`, an `A` before it for one that opens by itself,
/// and `T<frame>` after it to say where.
public struct MovieLink: Equatable, Sendable {
    /// As it is written, which may be relative to the movie.
    public let address: String
    /// Whether it opens when the movie plays, and not only when it is clicked.
    public let isAutomatic: Bool
    /// The frame it is for, or `myself` for the program that shows the movie.
    public let target: String?

    public init(address: String, isAutomatic: Bool = false, target: String? = nil) {
        (self.address, self.isAutomatic, self.target) = (address, isAutomatic, target)
    }

    /// The link in a sample's text, or nil when there is none.
    public init?(text: String) {
        let text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let open = text.firstIndex(of: "<"), let close = text[open...].firstIndex(of: ">") else { return nil }
        let before = text[..<open].trimmingCharacters(in: .whitespaces), address = text[text.index(after: open)..<close].trimmingCharacters(in: .whitespaces)
        guard before.isEmpty || before.uppercased() == "A", !address.isEmpty else { return nil }
        let rest = text[text.index(after: close)...]
        var target: String?
        if let start = rest.range(of: "T<", options: .caseInsensitive), let end = rest[start.upperBound...].firstIndex(of: ">") {
            target = String(rest[start.upperBound..<end])
        }
        self.init(address: address, isAutomatic: !before.isEmpty, target: target)
    }

    /// Where it goes from a movie at an address, or nil when it may not.
    ///
    /// Since QuickTime 7.1.5 a movie on this computer opens only what is on it, and one from
    /// a network only what is on a network. A movie in memory counts as on this computer.
    public func destination(from movie: URL?) -> URL? {
        guard let url = URL(string: address, relativeTo: movie)?.absoluteURL, let scheme = url.scheme?.lowercased() else { return nil }
        let isLocal = movie?.isFileURL ?? true
        return (isLocal ? ["file"] : ["http", "https", "rtsp"]).contains(scheme) ? url : nil
    }
}

extension Movie {
    /// The link for a time, whether the movie plays or not: the last to start by then.
    public func link(at time: MovieTime) -> MovieLink? { links.last { $0.start <= time }?.link }

    /// The first HREF track's links, with when each starts. A sample with something else in it
    /// ends the one before.
    var links: [(start: MovieTime, link: MovieLink?)] {
        if let storedLinks { return storedLinks }
        let read = tracks.first { $0.isLinkTrack }.map(readLinks) ?? []
        storedLinks = read
        return read
    }

    private func readLinks(of track: MovieTrack) -> [(start: MovieTime, link: MovieLink?)] {
        var found: [(start: MovieTime, link: MovieLink?)] = []
        for segment in timeline[track: track.key]?.segments ?? [] {
            guard case .media(let source, let id) = segment.content, let reader = try? MediaReader(source: source) else { continue }
            try? reader.select(tracks: [id])
            let part = segment.sourceRange
            // The sample showing where the segment starts may start before it.
            while let (_, sample) = try? reader.nextSample(), sample.presentationTime < part.end {
                let start = segment.targetTime(ofSource: max(sample.presentationTime, part.start)) ?? segment.targetRange.start
                let link = sample.text.flatMap(MovieLink.init(text:)), time = MovieTime(start)
                if found.last?.start == time { found.removeLast() }
                found.append((time, link))
            }
        }
        return found
    }

    /// Tells of a link that opens by itself, once, when playing gets to it.
    func noteLink() {
        guard let index = links.lastIndex(where: { $0.start <= currentTime }), index != currentLink else { return }
        currentLink = index
        if let link = links[index].link, link.isAutomatic { post(.reachedLink(link)) }
    }
}

extension MovieTrack {
    /// The name is in the track's user data, which tells what some tracks are for.
    fileprivate var isLinkTrack: Bool {
        mediaType == "text" && !isChapterTrack && (displayName == "HREFTrack" || tags.contains { $0.key == "name" && $0.text == "HREFTrack" })
    }
}

extension SampleBuffer {
    /// The text of a text sample: its length in two bytes, and then its characters.
    fileprivate var text: String? {
        guard case .data(let block) = content else { return nil }
        let bytes = block.bytes
        guard bytes.count >= 2 else { return nil }
        let characters = Data(bytes.dropFirst(2).prefix(Int(bytes[0]) << 8 | Int(bytes[1])))
        return String(data: characters, encoding: .utf8) ?? String(data: characters, encoding: .macOSRoman)
    }
}
