/// What a program says is playing, as media controls show it.
public struct NowPlaying: Equatable, Sendable {
    /// What a program says about whether it plays.
    @frozen public enum State: Int, Sendable { case unknown, playing, paused, stopped, interrupted }

    public var title: String
    public var artist: String
    /// In seconds; 0 if it isn't known.
    public var duration: Double
    /// Where the playback is, in seconds.
    public var position: Double
    public var isPlaying: Bool

    /// A state that a program gives counts more than the rate, which it gives with what is playing and which is 1 if it doesn't.
    public init(title: String?, artist: String?, duration: Double?, elapsed: Double?, rate: Double?, state: State) {
        self.title = title ?? ""
        self.artist = artist ?? ""
        let known = { (value: Double?) in value.map { $0.isFinite ? max($0, 0) : 0 } ?? 0 }
        self.duration = known(duration)
        position = self.duration > 0 ? min(known(elapsed), self.duration) : known(elapsed)
        isPlaying = state == .unknown ? (rate ?? 1) != 0 : state == .playing
    }
}

/// The size to ask an artwork for.
public enum ArtworkSize {
    /// The size that is wanted if it fits into the artwork, and the whole artwork otherwise.
    public static func fitting(width: Double, height: Double, in bounds: (width: Double, height: Double)) -> (width: Double, height: Double) {
        width <= bounds.width && height <= bounds.height ? (width, height) : bounds
    }
}
