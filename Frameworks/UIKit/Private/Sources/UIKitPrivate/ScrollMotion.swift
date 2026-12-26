import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif
import CacaoScrollPhysics

/// What may move while the content is dragged.
public struct DragOptions: Equatable, Sendable {
    /// Whether the content follows the finger along each axis.
    public var scrollsHorizontally: Bool
    public var scrollsVertically: Bool
    /// Whether the content can be pulled past its edges along each axis.
    public var bouncesHorizontally: Bool
    public var bouncesVertically: Bool
    /// Whether a drag that starts mostly along one axis keeps to it.
    public var directionalLock: Bool

    public init(scrollsHorizontally: Bool = true, scrollsVertically: Bool = true,
                bouncesHorizontally: Bool = true, bouncesVertically: Bool = true, directionalLock: Bool = false) {
        self.scrollsHorizontally = scrollsHorizontally
        self.scrollsVertically = scrollsVertically
        self.bouncesHorizontally = bouncesHorizontally
        self.bouncesVertically = bouncesVertically
        self.directionalLock = directionalLock
    }
}

/// A scroll view's content in motion: following a drag, then coasting, springing
/// back inside its edges, settling on a page, or animating to an offset.
///
/// Times are in seconds, velocities in points a second of the content's offset.
public struct ScrollMotion: Sendable {
    /// Above this speed a paging scroll view's drag turns the page.
    public static let pagingFlickSpeed: CGFloat = 250

    /// How long an animated change of offset takes.
    public static let animationDuration: Double = 0.3

    /// The normal and fast deceleration rates: the share of the speed kept each millisecond.
    public static let normalDecelerationRate = CGFloat(ScrollPhysics.normalDecelerationRate)
    public static let fastDecelerationRate = CGFloat(ScrollPhysics.fastDecelerationRate)

    /// The rate a scroll view keeps: the nearer of the normal and fast rates, the normal
    /// one when halfway.
    ///
    /// QUIRK: any other value set is replaced by the nearer of the two; observed by setting
    /// rates from 0 to 1 on Mac Catalyst 27.0, pinned by `decelerationRateSnaps`.
    public static func decelerationRate(nearest rate: CGFloat) -> CGFloat {
        abs(rate - fastDecelerationRate) < abs(rate - normalDecelerationRate) ? fastDecelerationRate : normalDecelerationRate
    }

    /// The moving the content does once no finger holds it.
    public enum Animation: Equatable, Sendable {
        /// Coasting from a flick: slowing exponentially at a rate, reaching `to` at `start + duration`.
        case glide(from: CGPoint, to: CGPoint, start: Double, duration: Double, decay: Double)
        /// Going back inside the edges on a spring.
        case spring(from: CGPoint, to: CGPoint, start: Double)
        /// Easing from one offset to another, for an animated change of offset.
        case eased(from: CGPoint, to: CGPoint, start: Double, duration: Double)

        /// Where the content ends.
        public var target: CGPoint {
            switch self {
            case let .glide(_, to, _, _, _), let .spring(_, to, _), let .eased(_, to, _, _): return to
            }
        }
    }

    private struct Drag: Sendable {
        var start: CGPoint
        var tracker = VelocityTracker()
        /// The axis a directional lock keeps to, once the finger has gone far enough to tell.
        var lock: Lock?

        enum Lock { case horizontal, vertical, none }
    }

    private var drag: Drag?

    /// The motion under way after a drag, or for an animated offset; nil at rest.
    public private(set) var animation: Animation?

    public init() {}

    /// Whether a finger is dragging the content.
    public var isDragging: Bool { drag != nil }

    // MARK: Dragging

    /// Starts following a finger, from the content at `offset`. Any motion stops.
    public mutating func beginDrag(at offset: CGPoint, time: Double) {
        animation = nil
        drag = Drag(start: offset)
        drag?.tracker.reset(x: 0, y: 0, time: time)
    }

    /// Where the content goes with the finger `translation` away from where it started: the
    /// opposite way, along the axes that scroll, rubber-banded past the edges where it
    /// bounces and held at them where it does not.
    public mutating func dragOffset(translation: CGPoint, time: Double, geometry: ScrollGeometry, options: DragOptions) -> CGPoint {
        guard var drag else { return geometry.clamp(.zero) }
        drag.tracker.add(x: Double(translation.x), y: Double(translation.y), time: time)
        var moveX = options.scrollsHorizontally, moveY = options.scrollsVertically
        if options.directionalLock, moveX, moveY {
            if drag.lock == nil, hypot(translation.x, translation.y) >= CGFloat(ScrollPhysics.panThreshold) {
                let x = abs(translation.x), y = abs(translation.y)
                drag.lock = x > y * 2 ? .horizontal : y > x * 2 ? .vertical : Drag.Lock.none
            }
            if drag.lock == .horizontal { moveY = false }
            if drag.lock == .vertical { moveX = false }
        }
        self.drag = drag
        let low = geometry.minimumOffset, high = geometry.maximumOffset
        func axis(_ start: CGFloat, _ moved: CGFloat, _ moves: Bool, _ bounces: Bool, _ low: CGFloat, _ high: CGFloat,
                  _ length: CGFloat) -> CGFloat {
            guard moves else { return start }
            let raw = start - moved
            guard bounces else { return min(max(raw, low), high) }
            return CGFloat(rubberBand(Double(raw), low: Double(low), high: Double(high), dimension: Double(length)))
        }
        return CGPoint(x: axis(drag.start.x, translation.x, moveX, options.bouncesHorizontally, low.x, high.x, geometry.viewSize.width),
                       y: axis(drag.start.y, translation.y, moveY, options.bouncesVertically, low.y, high.y, geometry.viewSize.height))
    }

    /// Lets the finger go: the content's velocity over the drag's last moments, and the
    /// offset coasting would take it to from `offset`, inside the content. A paging
    /// scroll view's target is a page.
    public mutating func endDrag(at offset: CGPoint, geometry: ScrollGeometry, options: DragOptions,
                                 decelerationRate: CGFloat, paging: Bool) -> (velocity: CGPoint, target: CGPoint) {
        let start = drag?.start ?? offset
        let finger: (x: Double, y: Double) = drag?.tracker.velocity ?? (0, 0)
        drag = nil
        var velocity = CGPoint(x: options.scrollsHorizontally ? -CGFloat(finger.x) : 0,
                               y: options.scrollsVertically ? -CGFloat(finger.y) : 0)
        if !geometry.contains(offset) {
            // Let go past an edge, the content only springs back along that axis.
            let inside = geometry.clamp(offset)
            if inside.x != offset.x { velocity.x = 0 }
            if inside.y != offset.y { velocity.y = 0 }
        }
        if paging {
            return (velocity, geometry.pageOffset(for: offset, velocity: velocity, from: start))
        }
        func coast(_ value: CGFloat, _ speed: CGFloat) -> CGFloat {
            guard let glide = Deceleration.glide(velocity: Double(speed), rate: Double(decelerationRate)) else { return value }
            return value + CGFloat(glide.distance)
        }
        let target = geometry.clamp(CGPoint(x: coast(offset.x, velocity.x), y: coast(offset.y, velocity.y)))
        return (velocity, target)
    }

    /// Sets the content moving from `offset` to `target` after a drag: coasting when it
    /// is inside the edges, a spring when it is past one or the scroll view pages.
    /// Returns false when there is nothing to move.
    public mutating func settle(from offset: CGPoint, to target: CGPoint, velocity: CGPoint, time: Double,
                                decelerationRate: CGFloat, paging: Bool, geometry: ScrollGeometry) -> Bool {
        animation = nil
        guard offset != target else { return false }
        if paging || !geometry.contains(offset) {
            animation = .spring(from: offset, to: target, start: time)
            return true
        }
        let rate = Double(min(max(decelerationRate, 0.5), 0.9999))
        let decay = -1000 * log(rate)
        let speed = Double(hypot(velocity.x, velocity.y))
        // The time a flick of this speed takes to come to rest; a target the delegate
        // moved the content to without a flick takes a moment.
        let duration = max(speed > Deceleration.stopSpeed ? log(speed / Deceleration.stopSpeed) / decay : 0, 0.25)
        animation = .glide(from: offset, to: target, start: time, duration: duration, decay: decay)
        return true
    }

    /// Moves the content to `target` over `duration` seconds, easing out.
    public mutating func animate(from offset: CGPoint, to target: CGPoint, time: Double, duration: Double = ScrollMotion.animationDuration) {
        drag = nil
        animation = offset == target ? nil : .eased(from: offset, to: target, start: time, duration: duration)
    }

    /// Moves the drag or motion under way along with content that moved by `amount`, so that it goes on
    /// from the same place in the content.
    public mutating func shift(by amount: CGPoint) {
        func moved(_ point: CGPoint) -> CGPoint { CGPoint(x: point.x + amount.x, y: point.y + amount.y) }
        if let start = drag?.start { drag?.start = moved(start) }
        switch animation {
        case let .glide(from, to, start, duration, decay):
            animation = .glide(from: moved(from), to: moved(to), start: start, duration: duration, decay: decay)
        case let .spring(from, to, start): animation = .spring(from: moved(from), to: moved(to), start: start)
        case let .eased(from, to, start, duration):
            animation = .eased(from: moved(from), to: moved(to), start: start, duration: duration)
        case nil: break
        }
    }

    /// Stops any motion where it is.
    public mutating func stop() {
        animation = nil
    }

    // MARK: Time

    /// The content's offset at `time`, and whether the motion is over; nil at rest.
    /// Once over, the motion is cleared.
    public mutating func step(at time: Double) -> (offset: CGPoint, finished: Bool)? {
        guard let animation else { return nil }
        let result: (CGPoint, Bool)
        switch animation {
        case let .glide(from, to, start, duration, decay):
            let t = time - start
            if t >= duration {
                result = (to, true)
            } else {
                let progress = CGFloat((1 - exp(-decay * max(t, 0))) / (1 - exp(-decay * duration)))
                result = (CGPoint(x: from.x + (to.x - from.x) * progress, y: from.y + (to.y - from.y) * progress), false)
            }
        case let .spring(from, to, start):
            var x = SpringBack(from: Double(from.x), to: Double(to.x), time: start)
            var y = SpringBack(from: Double(from.y), to: Double(to.y), time: start)
            let point = CGPoint(x: x.step(at: time), y: y.step(at: time))
            let done = (x.isFinished || from.x == to.x) && (y.isFinished || from.y == to.y)
            result = (done ? to : point, done)
        case let .eased(from, to, start, duration):
            let t = duration > 0 ? min(max((time - start) / duration, 0), 1) : 1
            let eased = CGFloat(1 - pow(1 - t, 3))
            result = (CGPoint(x: from.x + (to.x - from.x) * eased, y: from.y + (to.y - from.y) * eased), t >= 1)
        }
        if result.1 { self.animation = nil }
        return result
    }
}
