import Foundation

/// How the playing of an alert ended. The numbers are those that programs get.
public enum AlertEnding: Int, Sendable { case playedToEnd, reachedMaximumDuration, stopped, userInterruption, systemInterruption, failed }

/// Something that makes a sound heard.
public protocol TonePlayer: AnyObject {
    /// Starts, and says once when the sound is over by itself. False if it can't be played.
    func start(repeats: Bool, volume: Float, ended: @escaping @Sendable () -> Void) -> Bool
    func stop()
}

/// Plays an alert, and tells once for each time how that ended.
public final class AlertPlayback: @unchecked Sendable {
    public typealias Handler = (AlertEnding) -> Void
    private struct Run { var number: Int, player: (any TonePlayer)?, handler: Handler? }

    private let lock = NSLock()
    private let queue: DispatchQueue
    private var run: Run?, count = 0

    public init(queue: DispatchQueue = DispatchQueue(label: "tonelibrary.alert")) { self.queue = queue }
    deinit { if run != nil { end(count, .systemInterruption) } }

    /// Without a player there is nothing to hear, and it is over at once. Playing again stops what was playing.
    public func play(_ player: (any TonePlayer)?, repeats: Bool, volume: Float, maximumDuration: Double, handler: Handler?) {
        stop()
        let number = lock.withLock {
            count += 1
            run = Run(number: count, player: player, handler: handler)
            return count
        }
        guard let player else { return end(number, .playedToEnd) }
        guard player.start(repeats: repeats, volume: volume, ended: { [weak self] in self?.end(number, .playedToEnd) }) else { return end(number, .failed) }
        if maximumDuration > 0 {
            queue.asyncAfter(deadline: .now() + maximumDuration) { [weak self] in self?.end(number, .reachedMaximumDuration) }
        }
    }
    public func stop() { end(lock.withLock { count }, .stopped) }

    private func end(_ number: Int, _ ending: AlertEnding) {
        let ended: Run? = lock.withLock {
            guard let run, run.number == number else { return nil }
            self.run = nil
            return run
        }
        guard let ended else { return }
        ended.player?.stop()
        guard let handler = ended.handler else { return }
        // Only the queue calls it, once.
        nonisolated(unsafe) let call = handler
        queue.async { call(ending) }
    }
}
