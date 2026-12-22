/// The controller bar at work: what the mouse and the keys do to a movie.
///
/// Points are measured from the bar's top left, as in `ControllerBar`.
public final class MovieController {
    public let movie: Movie
    public var bar: ControllerBar

    /// What the mouse went down on, until it goes up.
    public private(set) var pressed: ControllerPart?
    /// Whether the mouse is still on that.
    public private(set) var isInside = false

    /// The end of the selection that stays while the other is moved.
    private var anchor: MovieTime?
    /// How fast the movie played before its playhead was taken hold of.
    private var heldRate = 0.0

    public init(movie: Movie, bar: ControllerBar) {
        self.movie = movie
        self.bar = bar
    }

    /// Whether a part does something for the movie. Those for QuickTime VR never do, nor does
    /// the custom button, which only told programs that drove the controller itself.
    public func isEnabled(_ part: ControllerPart) -> Bool {
        switch part {
        case .play, .track: !movie.whole.isEmpty
        case .volume: movie.hasAudio
        case .stepBackward, .stepForward: !movie.whole.isEmpty && movie.hasVideo
        case .back, .hotSpot, .translate, .zoomIn, .zoomOut, .custom, .resizeIndicator: false
        }
    }

    public func isHighlighted(_ part: ControllerPart) -> Bool { pressed == part && isInside }

    /// The slider for the volume, while it shows.
    public var volumeSlider: MovieRect? { pressed == .volume ? bar.volumeSlider : nil }

    // MARK: Mouse

    /// The mouse went down. True when that was on something that works.
    ///
    /// On the line it moves the playhead, and holding Shift it selects from there.
    @discardableResult
    public func press(x: Double, y: Double, extending: Bool = false) -> Bool {
        guard pressed == nil, let part = bar.part(atX: x, y: y), isEnabled(part) else { return false }
        (pressed, isInside) = (part, true)
        switch part {
        case .stepForward, .stepBackward: step(forward: part == .stepForward)
        case .track:
            // The movie waits while its playhead is held.
            heldRate = movie.rate
            movie.stop()
            if extending, let time = bar.time(atX: x, in: movie.duration) { anchor = farEnd(from: time) }
            drag(x: x, y: y)
        default: break
        }
        return true
    }

    public func drag(x: Double, y: Double) {
        guard let pressed else { return }
        isInside = bar.part(atX: x, y: y) == pressed
        switch pressed {
        case .track:
            guard let time = bar.time(atX: x, in: movie.duration) else { return }
            movie.currentTime = time
            if let anchor { select(from: anchor, to: time) }
        case .volume:
            // The button itself is below the slider, and changes nothing.
            guard y < 0 else { return }
            setVolume(bar.volume(atY: y))
        default: break
        }
    }

    public func release(x: Double, y: Double) {
        guard let pressed else { return }
        drag(x: x, y: y)
        let wasInside = isInside
        (self.pressed, isInside, anchor) = (nil, false, nil)
        switch pressed {
        case .play: if wasInside { togglePlaying() }
        case .track:
            if heldRate != 0 { movie.rate = heldRate }
            heldRate = 0
        default: break
        }
    }

    /// Whether what is held down goes on doing something.
    public var repeats: Bool { pressed == .stepForward || pressed == .stepBackward }

    /// Does again what is held down, for so many seconds now.
    public func repeatPress(heldFor seconds: Double) {
        guard repeats, isInside else { return }
        step(forward: pressed == .stepForward, count: Self.steps(heldFor: seconds))
    }

    // MARK: Keys

    /// A key that means something to a movie.
    public enum Key: Equatable, Sendable {
        case playOrPause, stepForward, stepBackward, louder, softer, delete

        /// From the character AppKit gives for a key.
        public init?(character: UInt32) {
            switch character {
            case 0x20: self = .playOrPause
            case 0xF703: self = .stepForward
            case 0xF702: self = .stepBackward
            case 0xF700: self = .louder
            case 0xF701: self = .softer
            case 0x7F, 0x08, 0xF728: self = .delete
            default: return nil
            }
        }
    }

    /// Does what a key says. `extending` says that Shift was down, with which steps select,
    /// and `seconds` how long the key has been held. `delete` isn't done here, but returned
    /// as not done, as it is an edit to be undone.
    @discardableResult
    public func press(_ key: Key, extending: Bool = false, heldFor seconds: Double = 0) -> Bool {
        switch key {
        case .playOrPause:
            guard isEnabled(.play) else { return false }
            // One press is one change, however long it is held.
            if seconds == 0 { togglePlaying() }
        case .stepForward, .stepBackward:
            guard isEnabled(.stepForward) else { return false }
            step(forward: key == .stepForward, count: Self.steps(heldFor: seconds), extending: extending)
        case .louder, .softer:
            guard isEnabled(.volume) else { return false }
            setVolume(movie.volume + (key == .louder ? 0.1 : -0.1))
        case .delete: return false
        }
        return true
    }

    /// Steps go faster once a key or button was held for three seconds, as documented for
    /// QuickTime 5.
    static func steps(heldFor seconds: Double) -> Int { seconds > 3 ? 8 : 1 }

    // MARK: What they do

    private func togglePlaying() { movie.rate == 0 ? movie.play() : movie.stop() }

    /// A volume that is chosen is heard.
    private func setVolume(_ volume: Double) {
        movie.volume = volume
        movie.isMuted = false
    }

    private func step(forward: Bool, count: Int = 1, extending: Bool = false) {
        movie.stop()
        let selection = movie.selection, time = movie.currentTime
        for _ in 0..<count { movie.step(forward: forward) }
        guard extending else { return }
        // From an end of the selection that end moves; from elsewhere there is a new one.
        let isAtEnd = !selection.isEmpty && time == selection.end, isAtStart = !selection.isEmpty && time == selection.start
        select(from: isAtEnd ? selection.start : isAtStart ? selection.end : time, to: movie.currentTime)
    }

    /// The end of the selection farther from a time, or the current time without one.
    private func farEnd(from time: MovieTime) -> MovieTime {
        let selection = movie.selection
        guard !selection.isEmpty else { return movie.currentTime }
        return time < selection.start + (selection.end - selection.start).half ? selection.end : selection.start
    }

    private func select(from first: MovieTime, to last: MovieTime) {
        let start = min(first, last)
        movie.selection = MovieTimeRange(start: start, duration: max(first, last) - start)
    }
}

extension MovieTime {
    fileprivate var half: MovieTime { MovieTime(value: value / 2, scale: scale) }
}
