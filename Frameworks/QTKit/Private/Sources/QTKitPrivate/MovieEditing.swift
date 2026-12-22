import Foundation
import MediaCore

/// Editing. Every change goes through `edit`, which keeps playback, the selection and the
/// chapters in step.
extension Movie {
    /// What an edit does to the times after it.
    enum Shift {
        case none
        case insert(at: MovieTime, duration: MovieTime)
        case delete(MovieTimeRange)
        case scale(MovieTimeRange, to: MovieTime)

        /// Where a moment is after the edit. One at an insertion goes after what is inserted.
        func move(_ time: MovieTime) -> MovieTime {
            switch self {
            case .none: return time
            case .insert(let at, let duration): return time < at ? time : time + duration
            case .delete(let range):
                return time < range.start ? time : time < range.end ? range.start.scaled(to: time.scale) : time - range.duration
            case .scale(let range, let duration):
                guard time > range.start, let old = range.duration.seconds, let new = duration.seconds, old > 0 else { return time }
                guard time < range.end else { return time + duration - range.duration }
                let into = ((time - range.start).seconds ?? 0) * new / old
                return range.start.scaled(to: time.scale) + MovieTime(seconds: into)
            }
        }

        /// Where a selection is after the edit. What is inserted at either of its ends stays
        /// out of it, and a selection with no length stays where it is.
        func move(_ range: MovieTimeRange) -> MovieTimeRange {
            if case .insert(let at, _) = self, range.isEmpty ? range.start <= at : range.end <= at { return range }
            let start = move(range.start)
            return MovieTimeRange(start: start, duration: move(range.end) - start)
        }
    }

    func edit(_ shift: Shift = .none, _ body: () -> Void) {
        let (oldSize, oldSelection, oldTime, oldChapters) = (naturalSize, storedSelection, currentTime, chapters)
        let resume = suspend()
        body()
        moveChapters(shift)
        storedSelection = shift.move(storedSelection).clamped(to: duration, scale: timeScale)
        storedTime = storedTime.clamped(from: .zero, to: duration).scaled(to: timeScale)
        modification = Date()
        resume()
        post(.edited)
        if storedSelection != oldSelection { post(.selectionChanged) }
        if chapters != oldChapters { post(.chapterListChanged) }
        if naturalSize != oldSize { sizeChanged() }
        if currentTime != oldTime { post(.timeChanged) }
        post(.pictureChanged)
    }

    /// A range of this movie's, cut to it.
    private func cut(_ range: MovieTimeRange) -> MovieTimeRange { range.clamped(to: duration, scale: timeScale) }

    private func scaled(_ time: MovieTime) -> MovieTime { max(.zero, time.scaled(to: timeScale)) }

    // MARK: Whole movies

    /// Puts a range of another movie, or this one, at a time, and moves what is there later.
    ///
    /// Each track goes to one here that is alike, or to a new one.
    public func insert(_ range: MovieTimeRange, of other: Movie, at time: MovieTime) {
        let range = other.cut(range), time = min(scaled(time), duration)
        guard !range.isEmpty else { return }
        let added = range.duration.scaled(to: timeScale)
        let source = other.timeline, sourceChapters = other.chapters(in: range)
        let pairs = other.tracks.filter { $0.has(range) }.map { ($0, $0.movie === other ? source[track: $0.key] : nil) }
        edit(.insert(at: time, duration: added)) {
            let reached = Set(tracks.filter { track in timeline[track: track.key].map { MovieTime($0.duration) > time } ?? false }.map(\.key))
            var used: Set<Int> = []
            for (track, entry) in pairs {
                guard let entry else { continue }
                let target = tracks.first { !used.contains($0.key) && $0.isLike(track) } ?? addTrack(like: track)
                used.insert(target.key)
                target.receive(track)
                timeline[track: target.key]?.insert(range.mediaRange, of: entry, at: time.mediaTime)
                // One that ends inside the range leaves the rest of it empty.
                let given = min(MovieTime(entry.duration), range.end) - range.start
                if reached.contains(target.key), given < range.duration {
                    timeline[track: target.key]?.insertEmpty(at: (time + given).mediaTime, duration: (range.duration - given).mediaTime)
                }
            }
            for key in reached.subtracting(used) {
                timeline[track: key]?.insertEmpty(at: time.mediaTime, duration: range.duration.mediaTime)
            }
        }
        insertChapters(sourceChapters.map { Chapter(title: $0.title, start: $0.start - range.start + time) })
    }

    /// Lays a range of another movie over `target`, faster or slower to fill it, beside what
    /// is there, which stays where it is.
    ///
    /// A track goes to one here that is alike and has nothing there, or to a new one.
    public func add(_ range: MovieTimeRange, of other: Movie, over target: MovieTimeRange) {
        let range = other.cut(range), start = scaled(target.start), length = scaled(target.duration)
        guard !range.isEmpty, length > .zero else { return }
        let pairs = other.tracks.filter { $0.has(range) }.map { ($0, other.timeline[track: $0.key]) }
        edit {
            var used: Set<Int> = []
            for (track, entry) in pairs {
                guard let entry else { continue }
                let free = tracks.first {
                    !used.contains($0.key) && $0.isLike(track) && MovieTime(timeline[track: $0.key]?.duration ?? .zero).scaled(to: timeScale) <= start
                }
                let destination = free ?? addTrack(like: track)
                used.insert(destination.key)
                destination.receive(track)
                place(range, of: entry, in: destination, at: start, lasting: length)
            }
        }
    }

    /// Puts all or part of a movie after this one's end.
    public func append(_ range: MovieTimeRange, of other: Movie) { insert(range, of: other, at: duration) }

    /// Puts time with nothing in it in every track.
    public func insertEmpty(_ range: MovieTimeRange) {
        let start = scaled(range.start), length = scaled(range.duration)
        guard length > .zero else { return }
        // Time added at or past the end lengthens the longest track, which needs a track.
        edit(.insert(at: start, duration: length)) { timeline.insertEmpty(at: start.mediaTime, duration: length.mediaTime) }
    }

    /// Takes a range out, and moves what is after it earlier. Tracks left empty stay.
    public func delete(_ range: MovieTimeRange) {
        let range = cut(range)
        guard !range.isEmpty else { return }
        edit(.delete(range)) { timeline.delete(range.mediaRange) }
    }

    /// Makes a range last another time, faster or slower.
    public func scale(_ range: MovieTimeRange, to length: MovieTime) {
        let range = cut(range), length = scaled(length)
        guard !range.isEmpty, length.isNumeric else { return }
        edit(length > .zero ? .scale(range, to: length) : .delete(range)) { timeline.scale(range.mediaRange, to: length.mediaTime) }
    }

    /// Puts another movie's selection, or all of it when nothing is selected, in place of
    /// this one's selection, and selects what was put there.
    public func replaceSelection(with other: Movie) {
        let place = storedSelection
        let range = other.storedSelection.isEmpty ? other.whole : other.storedSelection
        let copy = other === self ? other.copy() : other
        delete(place)
        insert(range, of: copy, at: place.start)
        if !range.isEmpty { selection = MovieTimeRange(start: place.start, duration: range.duration) }
    }

    /// Puts another movie's selection, or all of it when nothing is selected, at the end.
    public func appendSelection(of other: Movie) {
        append(other.storedSelection.isEmpty ? other.whole : other.storedSelection, of: other)
    }

    /// All of the movie.
    public var whole: MovieTimeRange { MovieTimeRange(start: MovieTime(value: 0, scale: timeScale), duration: duration) }

    // MARK: Tracks

    /// Adds a track with a range of another movie's in it, from a time on.
    public func addTrack(with range: MovieTimeRange, of track: MovieTrack, at time: MovieTime) -> MovieTrack? {
        addTrack(with: range, of: track, over: MovieTimeRange(start: time, duration: range.duration))
    }

    /// The same, faster or slower to fill `target`.
    public func addTrack(with range: MovieTimeRange, of track: MovieTrack, over target: MovieTimeRange) -> MovieTrack? {
        guard let source = track.movie, let entry = source.timeline[track: track.key] else { return nil }
        let clipped = range.clamped(to: MovieTime(entry.duration), scale: source.timeScale)
        let start = scaled(target.start)
        guard !clipped.isEmpty, scaled(target.duration) > .zero else { return nil }
        var added: MovieTrack?
        edit {
            let new = addTrack(like: track)
            place(clipped, of: entry, in: new, at: start, lasting: Self.length(of: clipped, cutFrom: range, lasting: target.duration))
            added = new
        }
        return added
    }

    public func remove(_ track: MovieTrack) {
        guard track.movie === self else { return }
        if track.isChapterTrack { removeChapters(); return }
        edit {
            timeline.removeTrack(track.key)
            tracks.removeAll { $0 === track }
            track.movie = nil
        }
    }

    /// Edits one track, whose movie is told.
    func edit(_ track: MovieTrack, _ body: (inout MediaTimeline.Track) -> Void) {
        guard track.movie === self, !track.isChapterTrack else { return }
        edit {
            if var entry = timeline[track: track.key] {
                body(&entry)
                timeline[track: track.key] = entry
            }
            track.modification = Date()
        }
    }

    /// Puts a range of a track in another, from `start`, lasting `length`.
    fileprivate func place(_ range: MovieTimeRange, of entry: MediaTimeline.Track, in track: MovieTrack, at start: MovieTime, lasting length: MovieTime) {
        guard var target = timeline[track: track.key] else { return }
        target.insert(range.mediaRange, of: entry, at: start.mediaTime)
        if length != range.duration {
            target.scale(MediaTimeRange(start: start.mediaTime, duration: range.duration.mediaTime), to: length.mediaTime)
        }
        timeline[track: track.key] = target
    }

    /// How long the part of a range that is in the track lasts, stretched as all of it is.
    fileprivate static func length(of part: MovieTimeRange, cutFrom range: MovieTimeRange, lasting length: MovieTime) -> MovieTime {
        guard part.duration != range.duration, let all = range.duration.seconds, all > 0, let some = part.duration.seconds, let new = length.seconds else {
            return length
        }
        return MovieTime(seconds: new * some / all)
    }

    // MARK: Copies

    /// Another movie with the same tracks, settings and chapters.
    public func copy() -> Movie {
        let copy = Movie()
        copy.timeline = timeline
        for track in tracks {
            let copied = track.copy(key: track.key, id: track.id)
            copy.adopt(copied)
        }
        copy.copySettings(of: self)
        copy.chapters = chapters
        (copy.storedActive, copy.storedPlaysEveryPicture, copy.storedChoosesAlternates) = (storedActive, storedPlaysEveryPicture, storedChoosesAlternates)
        copy.storedPreservesPitch = storedPreservesPitch
        return copy
    }

    /// A movie of a range of this one, that can be edited.
    public func movie(of range: MovieTimeRange) -> Movie {
        let movie = Movie()
        movie.copySettings(of: self)
        (movie.storedSelection, movie.storedTime) = (
            MovieTimeRange(start: MovieTime(value: 0, scale: timeScale), duration: .zero), MovieTime(value: 0, scale: timeScale)
        )
        movie.posterTime = movie.storedTime
        movie.previewRange = movie.storedSelection
        movie.insert(range, of: self, at: .zero)
        return movie
    }

    private func copySettings(of other: Movie) {
        (timeScale, creation, modification, tags, artwork) = (other.timeScale, other.creation, other.modification, other.tags, other.artwork)
        (preferredRate, preferredVolume, preferredMuted) = (other.preferredRate, other.preferredVolume, other.preferredMuted)
        (posterTime, previewRange, storedSelection, storedTime) = (other.posterTime, other.previewRange, other.storedSelection, other.currentTime)
        (storedSize, storedMode, loopMode, storedPlaysSelection) = (other.storedSize, other.storedMode, other.loopMode, other.storedPlaysSelection)
        (storedVolume, storedMuted, dataSize) = (other.storedVolume, other.storedMuted, other.dataSize)
        (makeOutput, clock) = (other.makeOutput, other.clock)
    }
}

extension MovieTrack {
    /// Whether anything in a range of its movie is the track's.
    fileprivate func has(_ range: MovieTimeRange) -> Bool {
        guard !isChapterTrack, let entry = movie?.timeline[track: key] else { return false }
        return entry.segments.contains { segment in
            segment.content != .empty && MovieTime(segment.targetRange.start) < range.end && MovieTime(segment.targetRange.end) > range.start
        }
    }

    /// Whether what one track has can go in the other, by what QuickTime's documentation
    /// says is compared: the type, the size and place, the group of alternates, the media's
    /// time scale and its language.
    fileprivate func isLike(_ other: MovieTrack) -> Bool {
        guard !isChapterTrack, mediaType == other.mediaType else { return false }
        if self === other { return true }
        return size == other.size && matrix == other.matrix && alternateGroup == other.alternateGroup && mediaScale == other.mediaScale
            && movie?.timeline[track: key]?.language == other.movie?.timeline[track: other.key]?.language
    }

    /// Counts the samples of what is put in from another.
    fileprivate func receive(_ other: MovieTrack) {
        guard self !== other else { return }
        if format == nil { format = other.format }
        // Of two sources, the segments are counted.
        if !isEmpty { sampleCountInSource = sampleCountInSource.flatMap { mine in other.sampleCountInSource.map { mine + $0 } } }
    }

    // MARK: Editing

    /// Puts a range of a track at a time, and moves what is there later, in this track only.
    public func insert(_ range: MovieTimeRange, of other: MovieTrack, at time: MovieTime) {
        insert(range, of: other, over: MovieTimeRange(start: time, duration: range.duration))
    }

    /// The same, faster or slower to fill `target`.
    public func insert(_ range: MovieTimeRange, of other: MovieTrack, over target: MovieTimeRange) {
        guard let movie, let source = other.movie, let entry = source.timeline[track: other.key] else { return }
        let clipped = range.clamped(to: MovieTime(entry.duration), scale: source.timeScale)
        guard !clipped.isEmpty, target.start.isNumeric, target.duration > .zero, !isChapterTrack else { return }
        movie.edit {
            receive(other)
            movie.place(clipped, of: entry, in: self, at: max(.zero, target.start), lasting: Movie.length(of: clipped, cutFrom: range, lasting: target.duration))
            modification = Date()
        }
    }

    public func insertEmpty(_ range: MovieTimeRange) {
        guard !range.isEmpty, range.start.isNumeric else { return }
        movie?.edit(self) { $0.insertEmpty(at: range.start.mediaTime, duration: range.duration.mediaTime) }
    }

    public func delete(_ range: MovieTimeRange) {
        guard !range.isEmpty else { return }
        movie?.edit(self) { $0.delete(range.mediaRange) }
    }

    public func scale(_ range: MovieTimeRange, to length: MovieTime) {
        guard !range.isEmpty, length.isNumeric else { return }
        movie?.edit(self) { $0.scale(range.mediaRange, to: length.mediaTime) }
    }
}
