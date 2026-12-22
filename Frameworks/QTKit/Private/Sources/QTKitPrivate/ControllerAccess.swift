/// The controller bar for those who can't see it or use a mouse: what each part has for a
/// value, and what can be done with it.
extension MovieController {
    /// What a part is.
    public enum Kind: Sendable { case button, slider }

    /// The parts there are, from the left, with their places. The corner for resizing does
    /// nothing, and isn't one.
    public static func parts(of bar: ControllerBar) -> [(part: ControllerPart, frame: MovieRect)] {
        bar.frames.filter { $0.key != .resizeIndicator }.sorted { $0.value.x < $1.value.x }.map { ($0.key, $0.value) }
    }

    /// The value of a slider and the most it can be, from 0: seconds of the movie, or the
    /// volume, which is 0 while it is muted.
    public func value(of part: ControllerPart) -> (value: Double, maximum: Double)? {
        switch part {
        case .track: (movie.currentTime.seconds ?? 0, movie.duration.seconds ?? 0)
        case .volume: (movie.isMuted ? 0 : movie.volume, 1)
        default: nil
        }
    }

    /// Moves a slider. Selecting isn't done this way.
    @discardableResult
    public func setValue(_ value: Double, of part: ControllerPart) -> Bool {
        guard isEnabled(part), value.isFinite else { return false }
        switch part {
        case .track: movie.currentTime = MovieTime(seconds: max(value, 0)).scaled(to: movie.timeScale)
        case .volume: setVolume(value)
        default: return false
        }
        return true
    }

    /// Moves a slider by a tenth of the volume, or a twentieth of the movie.
    @discardableResult
    public func adjust(_ part: ControllerPart, up: Bool) -> Bool {
        guard let (value, maximum) = value(of: part) else { return false }
        let step = part == .volume ? 0.1 : maximum / 20
        return setValue(min(max(value + (up ? step : -step), 0), maximum), of: part)
    }

    /// Does what a click on a button does.
    @discardableResult
    public func click(_ part: ControllerPart) -> Bool {
        guard isEnabled(part) else { return false }
        switch part {
        case .play: return press(.playOrPause)
        case .stepForward: return press(.stepForward)
        case .stepBackward: return press(.stepBackward)
        default: return false
        }
    }

    /// What changed about a part.
    public enum Change: Equatable, Sendable { case label, value }

    /// What an event changes, for who told someone of it before.
    public static func change(for event: Movie.Event) -> (part: ControllerPart, change: Change)? {
        switch event {
        case .rateChanged: (.play, .label)
        case .timeChanged, .edited, .loadStateChanged: (.track, .value)
        case .volumeChanged: (.volume, .value)
        default: nil
        }
    }
}

extension ControllerPart {
    public var kind: MovieController.Kind { self == .track || self == .volume ? .slider : .button }
}
