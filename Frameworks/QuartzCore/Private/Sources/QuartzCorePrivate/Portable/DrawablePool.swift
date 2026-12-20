#if canImport(FoundationEssentials)
import FoundationEssentials
import class Foundation.NSCondition
#else
import Foundation
#endif
import Dispatch

/// The drawables a Metal layer has out, and the textures of those it has
/// back. At most as many drawables as a limit are out at once; asking for
/// one beyond that waits, up to a timeout, for another to come back. A
/// presented drawable comes free when the display would let go of it, one
/// display interval after the one presented before it, so a program that
/// draws without waiting is paced by the display and one that draws slower
/// than the display never waits. Textures given back are reused, while their
/// size, format and usage are the ones wanted.
public final class DrawablePool<Texture: AnyObject>: @unchecked Sendable {
    /// A texture's width, height, pixel format and usage.
    public struct Key: Equatable {
        public var width: UInt, height: UInt, format: UInt, usage: UInt
        /// Makes a key.
        public init(width: UInt, height: UInt, format: UInt, usage: UInt) {
            self.width = width; self.height = height; self.format = format; self.usage = usage
        }
    }

    private struct Shown { let key: Key; let texture: Texture?; let limit: Int; let free: UInt64 }

    private let condition = NSCondition()
    private var count = 0
    private var textures: [(key: Key, texture: Texture)] = []
    private var shown: [Shown] = []
    private var lastFree: UInt64 = 0

    /// Makes an empty pool.
    public init() {}

    /// How many drawables are out, counting those presented and not yet free.
    public var out: Int { condition.withLock { collect(now()); return count } }

    /// The time, in nanoseconds on the monotonic clock.
    private func now() -> UInt64 { DispatchTime.now().uptimeNanoseconds }

    /// Gives back the presented drawables whose time has come. With the lock held.
    private func collect(_ time: UInt64) {
        guard !shown.isEmpty else { return }
        for entry in shown where entry.free <= time {
            if let texture = entry.texture, textures.count < entry.limit { textures.append((entry.key, texture)) }
            count = max(0, count - 1)
        }
        shown.removeAll { $0.free <= time }
    }

    /// Takes one, waiting up to `timeout` seconds (for ever when nil) while `limit` are out. False when time ran out.
    public func take(limit: Int, timeout: Double?) -> Bool {
        let deadline = timeout.map { Date(timeIntervalSinceNow: $0) }
        condition.lock()
        defer { condition.unlock() }
        while true {
            collect(now())
            if count < limit { break }
            // Until a presented drawable comes free, one is given back, or the time is up.
            var wake = deadline ?? .distantFuture
            if let soonest = shown.map(\.free).min() {
                let free = Date(timeIntervalSinceNow: Double(soonest &- min(soonest, now())) / 1e9)
                if free < wake { wake = free }
            }
            if !condition.wait(until: wake), let deadline, Date() >= deadline {
                collect(now())
                if count < limit { break }
                return false
            }
        }
        count += 1
        return true
    }

    /// A texture given back with the key, or nil; textures of other keys are let go, as the size or format changed.
    public func reuse(_ key: Key) -> Texture? {
        condition.withLock {
            textures.removeAll { $0.key != key }
            return textures.popLast()?.texture
        }
    }

    /// Gives back a drawable that was not presented, with its texture.
    public func give(_ texture: Texture?, key: Key, limit: Int) {
        condition.lock()
        if let texture, textures.count < limit { textures.append((key, texture)) }
        count = max(0, count - 1)
        condition.signal()
        condition.unlock()
    }

    /// Gives back a presented drawable, which stays out for `interval` nanoseconds after the one before it comes free.
    public func givePresented(_ texture: Texture?, key: Key, limit: Int, interval: UInt64) {
        condition.lock()
        let free = max(now(), lastFree &+ interval)
        lastFree = free
        shown.append(Shown(key: key, texture: texture, limit: limit, free: free))
        condition.signal()
        condition.unlock()
    }
}
