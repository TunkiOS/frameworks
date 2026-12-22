import MediaCore
import MediaPlayback

/// A clock that waits at a time until it is told to go on, and then goes on from there.
///
/// A movie that has to show every picture plays by it. It waits for each picture, so the
/// movie falls behind rather than leaving one out.
final class EveryPictureClock: HostClock {
    private let clock: any HostClock
    /// How much later the other clock is, for all the waiting.
    private var behind = MediaTime.zero
    /// Where it waits; nil to go on.
    private(set) var stop: MediaTime?

    init(_ clock: any HostClock) { self.clock = clock }

    var now: MediaTime {
        let now = clock.now - behind
        guard let stop, now > stop else { return now }
        behind += now - stop
        return stop
    }

    var isWaiting: Bool { stop.map { now >= $0 } ?? true }

    /// Goes on for so long at most.
    func goOn(for time: MediaTime?) {
        let now = now
        stop = time.map { now + $0 }
    }
}
