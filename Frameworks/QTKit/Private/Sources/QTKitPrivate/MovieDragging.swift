/// Dragging movies out of what shows them, and into it.
extension Movie {
    /// What is dragged out: the selection, or all of the movie when nothing is selected. Nil
    /// when there is nothing, or not all of it is there yet.
    ///
    /// It is a movie of its own, so what happens to this one later doesn't change it.
    public func draggedPart() -> Movie? {
        guard loadState == .complete, !whole.isEmpty else { return nil }
        return selection.isEmpty ? copy() : movie(of: selection)
    }
}

/// What a movie does that is dropped on a view.
public enum MovieDrop: Equatable, Sendable {
    /// It is shown in place of the one there.
    case show
    /// It is put into the one there at a time.
    case insert(MovieTime)
}

extension MovieController {
    /// What a drop does at a point, measured as those of the mouse. On the line of the bar it
    /// puts the movie in where it is let go, if the movie can be edited. Anywhere else, or
    /// with nothing to put it in, the dropped movie is shown.
    public func drop(x: Double, y: Double, onBar: Bool) -> MovieDrop? {
        guard onBar else { return .show }
        guard bar.part(atX: x, y: y) == .track, movie.isEditable, movie.loadState == .complete else { return nil }
        return bar.time(atX: x, in: movie.duration).map { .insert($0) }
    }
}

extension Movie {
    /// Puts a dropped movie in at a time, as pasting there does: it is selected after, and what
    /// was there from that time on comes later. False when there is nothing in it.
    public func insertDropped(_ clip: Movie, at time: MovieTime) -> Bool {
        guard clip.loadState == .complete, !clip.whole.isEmpty else { return false }
        currentTime = time
        perform(.paste, clip: clip)
        return true
    }
}
