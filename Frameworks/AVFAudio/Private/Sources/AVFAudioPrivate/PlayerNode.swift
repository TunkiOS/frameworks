import Foundation

/// Samples that can be read from any place.
public struct SampleSource {
    public let frames: Int, read: (Int, Int) -> Planes
    public init(frames: Int, read: @escaping (Int, Int) -> Planes) { (self.frames, self.read) = (frames, read) }
    public init(_ samples: Planes) {
        self.init(frames: samples.first?.count ?? 0) { start, count in samples.map { Array($0[start..<start + count]) } }
    }
}

/// When a sound that was scheduled is to be heard, next to the ones that are there already.
public struct ScheduleOptions: OptionSet, Sendable {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
    public static let loops = ScheduleOptions(rawValue: 1), interrupts = ScheduleOptions(rawValue: 2), interruptsAtLoop = ScheduleOptions(rawValue: 4)
}

/// Plays what is scheduled, one after the other.
public final class PlayerNode: GraphNode {
    private struct Item {
        var source: SampleSource, start: Int64?, options: ScheduleOptions, done: (() -> Void)?, at = 0
    }
    private var items: [Item] = []
    public private(set) var isPlaying = false
    /// How many frames went by while it played.
    public private(set) var playedFrames: Int64 = 0
    /// The graph's time to start at.
    private var startTime: Int64?
    /// Where the player's time stood when its last block ended, next to the graph's.
    private var clock: (graph: Int64, player: Int64)?
    /// The rate and channels of what it plays.
    public var shape: BusShape?

    /// Calls what waits for some sounds, after the lock is given back.
    private func finish(_ handlers: [() -> Void]) {
        guard !handlers.isEmpty else { return }
        // The queue is the only one to call them, so handing them over is safe.
        nonisolated(unsafe) let handlers = handlers
        (graph?.queue ?? .global()).async { for handler in handlers { handler() } }
    }
    private func locked<Result>(_ body: () -> Result) -> Result { graph.map { $0.lock.withLock(body) } ?? body() }

    public func schedule(_ source: SampleSource, at start: Int64?, options: ScheduleOptions, done: (() -> Void)?) {
        locked {
            if options.contains(.interrupts) {
                finish(items.compactMap(\.done))
                items = []
            }
            items.append(Item(source: source, start: start, options: options, done: done))
        }
    }
    public func play(at time: Int64? = nil) {
        locked {
            guard !isPlaying else { return }
            (isPlaying, startTime) = (true, time)
        }
    }
    /// Stops for a while: what is scheduled stays.
    public func pause() { locked { isPlaying = false } }
    /// Stops, forgets what is scheduled and starts to count from zero.
    public func stop() {
        locked {
            (isPlaying, playedFrames, startTime, clock) = (false, 0, nil, nil)
            finish(items.compactMap(\.done))
            items = []
        }
    }
    /// The player's time at a time of the graph's, and the other way round. Nil unless it plays.
    public func playerTime(_ time: Int64) -> Int64? { locked { isPlaying ? clock.map { time - $0.graph + $0.player } : nil } }
    public func graphTime(_ time: Int64) -> Int64? { locked { isPlaying ? clock.map { time - $0.player + $0.graph } : nil } }

    public override func render(_ frames: Int, bus: Int, shape: BusShape) -> Planes {
        var out = silence(shape.channels, frames), place = 0, handlers: [() -> Void] = []
        guard isPlaying else { return out }
        let now = graph?.time ?? 0
        if let startTime {
            place = Int(min(max(startTime - now, 0), Int64(frames)))
            guard place < frames else { return out }
            self.startTime = nil
        }
        defer { clock = (now + Int64(frames), playedFrames) }
        while place < frames {
            guard var item = items.first else {
                playedFrames += Int64(frames - place)
                break
            }
            if let start = item.start, item.at == 0, start > playedFrames {
                let wait = Int(min(start - playedFrames, Int64(frames - place)))
                (place, playedFrames) = (place + wait, playedFrames + Int64(wait))
                continue
            }
            let count = min(frames - place, item.source.frames - item.at)
            if count > 0 {
                let samples = fit(item.source.read(item.at, count), shape.channels)
                for channel in out.indices { out[channel].replaceSubrange(place..<place + count, with: samples[channel]) }
                item.at += count
                (place, playedFrames) = (place + count, playedFrames + Int64(count))
            }
            items[0] = item
            guard item.at >= item.source.frames else { continue }
            if item.options.contains(.loops), item.source.frames > 0, !(items.count > 1 && items[1].options.contains(.interruptsAtLoop)) {
                items[0].at = 0
                items[0].start = nil
            } else {
                if let done = item.done { handlers.append(done) }
                items.removeFirst()
            }
        }
        finish(handlers)
        return out
    }
}
