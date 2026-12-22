import MediaCore
import MediaPlayback

/// What a user has a shown movie do, from a menu, a key or a button.
public enum MovieCommand: CaseIterable, Sendable {
    case play, pause, goToBeginning, goToEnd, goToNextSelectionPoint, goToPreviousSelectionPoint, goToPosterFrame, stepForward, stepBackward
    case cut, copy, paste, delete, add, addScaled, replace, trim, selectAll, selectNone

    /// Whether it changes what is in the movie.
    public var isEdit: Bool {
        switch self {
        case .cut, .paste, .delete, .add, .addScaled, .replace, .trim: true
        default: false
        }
    }

    /// Whether it needs a movie on the pasteboard.
    public var needsClip: Bool {
        switch self {
        case .paste, .add, .addScaled, .replace: true
        default: false
        }
    }
}

extension Movie {
    /// The picture showing now, from when to when it does: what is cut, copied or kept when
    /// nothing is selected. Empty without pictures.
    public var currentFrame: MovieTimeRange {
        let time = currentTime, none = MovieTimeRange(start: time, duration: MovieTime(value: 0, scale: timeScale))
        guard !whole.isEmpty, tracks.contains(where: { $0.isEnabled && $0.isVideo }), let reader = pictureReader()?.reader else { return none }
        func units(_ time: MovieTime) -> MovieTime { time.clamped(from: .zero, to: duration).scaled(to: timeScale) }
        do {
            // At the end the last picture still shows.
            let next = time < duration ? try reader.pictureTime(after: time.mediaTime).map { units(MovieTime($0)) } : nil
            let end = next ?? duration
            let start = try reader.pictureTime(before: end.mediaTime).map { units(MovieTime($0)) } ?? whole.start
            return MovieTimeRange(start: start, duration: end - start)
        } catch {
            return none
        }
    }

    /// What cutting, copying and trimming are about: the selection, or the picture showing.
    public var editedRange: MovieTimeRange { selection.isEmpty ? currentFrame : selection }

    /// Whether a command would do something now. `isEditable` says whether who shows the
    /// movie allows edits too, and `hasClip` whether the pasteboard has a movie, which is
    /// asked only when that matters.
    public func canPerform(_ command: MovieCommand, isEditable allowed: Bool, hasClip: @autoclosure () -> Bool) -> Bool {
        if command.isEdit, !(allowed && isEditable) { return false }
        if command.needsClip { return hasClip() }
        switch command {
        case .play: return !whole.isEmpty && rate == 0
        case .pause: return rate != 0
        case .stepForward, .stepBackward: return !whole.isEmpty && hasVideo
        case .cut, .copy, .delete, .trim: return !editedRange.isEmpty
        case .selectNone: return !selection.isEmpty
        default: return !whole.isEmpty
        }
    }

    /// Does what a command says. Pasting and the like take the movie to put in; cutting,
    /// copying and deleting return what they took.
    @discardableResult
    public func perform(_ command: MovieCommand, clip: Movie? = nil) -> Movie? {
        switch command {
        case .play: if rate == 0 { play() }
        case .pause: stop()
        case .goToBeginning: goToStart()
        case .goToEnd: goToEnd()
        case .goToNextSelectionPoint: goToSelectionPoint(forward: true)
        case .goToPreviousSelectionPoint: goToSelectionPoint(forward: false)
        case .goToPosterFrame: goToPoster()
        case .stepForward: step(forward: true)
        case .stepBackward: step(forward: false)
        case .selectAll: selection = whole
        case .selectNone: selection = MovieTimeRange(start: currentTime, duration: .zero)
        case .copy: return part(editedRange)
        case .cut, .delete:
            let range = editedRange, taken = part(range)
            delete(range)
            if taken != nil { currentTime = range.start }
            return taken
        case .trim: trim(to: editedRange)
        case .paste: put(clip, at: currentTime)
        case .replace:
            guard let clip else { break }
            let range = selection.isEmpty ? whole : selection
            // The clip can be this very movie.
            let copy = clip === self ? clip.copy() : clip
            delete(range)
            put(copy, at: range.start)
        case .add:
            guard let clip else { break }
            add(clip, over: MovieTimeRange(start: currentTime, duration: clip.duration))
        case .addScaled:
            guard let clip else { break }
            // With nothing selected there is nothing to fit, and the clip keeps its length.
            add(clip, over: selection.isEmpty ? MovieTimeRange(start: currentTime, duration: clip.duration) : selection)
        }
        return nil
    }

    private func part(_ range: MovieTimeRange) -> Movie? { range.isEmpty ? nil : movie(of: range) }

    /// Puts all of a movie at a time, and selects it.
    private func put(_ clip: Movie?, at time: MovieTime) {
        guard let clip, !clip.whole.isEmpty else { return }
        insert(clip.whole, of: clip, at: time)
        selection = MovieTimeRange(start: time, duration: clip.duration)
        currentTime = time
    }

    /// Lays all of a movie over a range, and selects that.
    private func add(_ clip: Movie, over range: MovieTimeRange) {
        guard !clip.whole.isEmpty else { return }
        add(clip.whole, of: clip, over: range)
        selection = range
    }

    /// Takes out all but a range, and shows the same picture as before if that is still there.
    private func trim(to range: MovieTimeRange) {
        guard !range.isEmpty else { return }
        let time = currentTime
        delete(MovieTimeRange(start: range.end, duration: duration - range.end))
        delete(MovieTimeRange(start: whole.start, duration: range.start))
        selection = MovieTimeRange(start: whole.start, duration: .zero)
        currentTime = time - range.start
    }

    // MARK: Undo

    /// What an edit changes, to go back to.
    public struct EditState {
        fileprivate let timeline: MediaTimeline
        fileprivate let tracks: [MovieTrack]
        fileprivate let chapters: [Chapter]
        fileprivate let selection: MovieTimeRange
        fileprivate let time: MovieTime
    }

    public var editState: EditState { EditState(timeline: timeline, tracks: tracks, chapters: chapters, selection: selection, time: currentTime) }

    /// Goes back to how the movie was, with the same tracks.
    public func restore(_ state: EditState) {
        edit {
            for track in tracks { track.movie = nil }
            (timeline, tracks, chapters) = (state.timeline, state.tracks, state.chapters)
            for track in tracks { track.movie = self }
        }
        selection = state.selection
        currentTime = state.time
    }
}
