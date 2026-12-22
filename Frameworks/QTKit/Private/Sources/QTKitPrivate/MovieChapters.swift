import Foundation
import MediaCore
import MediaFiles

/// A named part of a movie, which lasts until the next one, or the movie's end.
public struct Chapter: Equatable, Sendable {
    public var title: String
    public var start: MovieTime

    public init(title: String, start: MovieTime) {
        self.title = title
        self.start = start
    }
}

extension Movie {
    /// The track that names chapters, when the movie has one of its own.
    public var chapterTrack: MovieTrack? { tracks.first(where: \.isChapterTrack) }

    /// Adds chapters among those there are. One at the time of another takes its place.
    /// Those outside the movie aren't added.
    ///
    /// The movie gets a text track for their names. The engine says which track they are
    /// for as it writes them, which leaves nothing to choose here.
    public func add(_ added: [Chapter]) {
        guard insertChapters(added), chapterTrack == nil else { return }
        let track = MovieTrack(key: timeline.addTrack(.text), id: unusedID(), mediaType: "text", mediaScale: timeScale, isChapterTrack: true)
        (track.creation, track.modification) = (Date(), Date())
        timeline[track: track.key]?.isEnabled = false
        adopt(track)
    }

    @discardableResult
    func insertChapters(_ added: [Chapter]) -> Bool {
        var merged = chapters
        for chapter in added where chapter.start.isNumeric && chapter.start >= .zero && chapter.start < duration {
            let chapter = Chapter(title: chapter.title, start: chapter.start.scaled(to: timeScale))
            merged.removeAll { $0.start == chapter.start }
            merged.append(chapter)
        }
        guard merged != chapters else { return false }
        chapters = merged.sorted { $0.start < $1.start }
        post(.chapterListChanged)
        currentChapter = chapterIndex(at: currentTime)
        return true
    }

    public func removeChapters() {
        guard !chapters.isEmpty || chapterTrack != nil else { return }
        for track in tracks where track.isChapterTrack {
            timeline.removeTrack(track.key)
            track.movie = nil
        }
        tracks.removeAll(where: \.isChapterTrack)
        chapters = []
        currentChapter = nil
        post(.chapterListChanged)
    }

    /// The number, from 0, of the chapter at a time: the last to start by then, or the first
    /// when none has. Nil without chapters.
    public func chapterIndex(at time: MovieTime) -> Int? {
        chapters.isEmpty ? nil : max(chapters.lastIndex { $0.start <= time } ?? 0, 0)
    }

    /// The chapters with something in a range. The first of them may start before it.
    func chapters(in range: MovieTimeRange) -> [Chapter] {
        chapters.indices.compactMap { index in
            let end = index + 1 < chapters.count ? chapters[index + 1].start : duration
            guard chapters[index].start < range.end, end > range.start else { return nil }
            return Chapter(title: chapters[index].title, start: max(chapters[index].start, range.start))
        }
    }

    /// Moves the chapters as an edit moved what they name. Those of which nothing is left go.
    func moveChapters(_ shift: Shift) {
        guard !chapters.isEmpty else { return }
        var moved: [Chapter] = []
        for chapter in chapters {
            var start = shift.move(chapter.start).scaled(to: timeScale)
            // What is inserted at the movie's start belongs to its first chapter.
            if case .insert(let at, _) = shift, at == .zero, chapter.start == .zero { start = chapter.start }
            if moved.last?.start == start { moved.removeLast() }
            if start < duration { moved.append(Chapter(title: chapter.title, start: start)) }
        }
        chapters = moved
        currentChapter = chapterIndex(at: storedTime)
    }

    func noteChapter() {
        let chapter = chapterIndex(at: currentTime)
        guard chapter != currentChapter else { return }
        currentChapter = chapter
        post(.chapterChanged)
    }
}
