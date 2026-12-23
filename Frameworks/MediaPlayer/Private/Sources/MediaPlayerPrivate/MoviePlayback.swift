/// The course of a movie in a player: what it does, and what the player has to do and to tell.
public struct MoviePlayback: Equatable, Sendable {
    @frozen public enum State: Int, Sendable { case stopped, playing, paused, interrupted, seekingForward, seekingBackward }
    /// Why a movie finished.
    @frozen public enum Reason: Int, Sendable { case ended, error, exited }

    /// What the player has to do or to tell.
    @frozen public enum Action: Equatable, Sendable {
        /// Load the movie, from its beginning.
        case load
        case run, halt, rewind
        case tellState
        case tellFinished(Reason)
    }

    public private(set) var state = State.stopped
    public private(set) var isLoaded = false
    public var repeats = false
    /// Whether the movie plays by itself once it is prepared.
    public var autoplays = true

    public init() {}

    private mutating func move(to state: State) -> [Action] {
        guard self.state != state else { return [] }
        self.state = state
        return [.tellState]
    }

    public mutating func prepare() -> [Action] {
        let load: [Action] = isLoaded ? [] : [.load]
        isLoaded = true
        return load + (autoplays ? play() : [])
    }
    public mutating func play() -> [Action] {
        let load: [Action] = isLoaded ? [] : [.load]
        isLoaded = true
        return load + (state == .playing ? [] : [.run] + move(to: .playing))
    }
    public mutating func pause() -> [Action] { state == .playing ? [.halt] + move(to: .paused) : [] }
    /// A movie that is stopped by the program isn't said to have finished again.
    public mutating func stop() -> [Action] {
        guard isLoaded else { return [] }
        isLoaded = false
        return [.halt] + move(to: .stopped)
    }
    public mutating func reachedEnd() -> [Action] {
        guard isLoaded else { return [] }
        if repeats { return [.rewind, .run] }
        return [.rewind] + move(to: .stopped) + [.tellFinished(.ended)]
    }
    public mutating func failed() -> [Action] {
        guard isLoaded else { return [] }
        isLoaded = false
        return move(to: .stopped) + [.tellFinished(.error)]
    }
}
