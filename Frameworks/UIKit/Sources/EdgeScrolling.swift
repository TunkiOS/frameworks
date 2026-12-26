import Foundation
import CoreGraphics
import UIKitPrivate

// Scrolling while something is held at a view's edge. A finger that is still sends no events, so all of this goes by the
// time steps the application is given.

/// Something held on the screen that has work to do as time goes by, moved or not.
@MainActor
protocol HeldByTouch: AnyObject {
    func advance(to time: TimeInterval)
}

/// The drags and moves under way, which time goes by for.
@MainActor
enum DragClock {
    private static var held: [any HeldByTouch] = []
    private(set) static var sessions: [DragSessionObject] = []

    static func add(_ session: DragSessionObject) { sessions.append(session) }
    static func remove(_ session: DragSessionObject) { sessions.removeAll { $0 === session } }

    static func advance(to time: TimeInterval) {
        for session in sessions { session.advance(to: time) }
        for thing in held { thing.advance(to: time) }
    }

    static func hold(_ thing: any HeldByTouch) { held.append(thing) }
    static func release(_ thing: any HeldByTouch) { held.removeAll { $0 === thing } }
}

/// Scrolls the views under one held thing.
@MainActor
final class EdgeScroller {
    private var last: TimeInterval?

    nonisolated init() {}

    /// Scrolls the nearest scroll view above a view whose edge a place in a window is at. Returns whether it moved.
    func advance(to time: TimeInterval, under view: UIView?, at point: CGPoint, in window: UIWindow) -> Bool {
        var current = view
        while let view = current {
            if let scrollView = view as? UIScrollView, scrollView.isScrollEnabled, let speed = speed(of: scrollView, at: window.convert(point, to: scrollView)) {
                return scroll(scrollView, speed, to: time)
            }
            current = view.superview
        }
        last = nil
        return false
    }

    /// Scrolls one scroll view for a point in its coordinates. Returns how far it moved.
    func advance(to time: TimeInterval, _ scrollView: UIScrollView, at point: CGPoint) -> CGVector {
        let before = scrollView.contentOffset
        guard let speed = speed(of: scrollView, at: point) else {
            last = nil
            return .zero
        }
        _ = scroll(scrollView, speed, to: time)
        return CGVector(dx: scrollView.contentOffset.x - before.x, dy: scrollView.contentOffset.y - before.y)
    }

    /// The speed at a point near an edge that there is more content past; nil elsewhere.
    private func speed(of scrollView: UIScrollView, at point: CGPoint) -> CGVector? {
        let visible = visiblePart(of: scrollView), limits = limits(of: scrollView), offset = scrollView.contentOffset
        var speed = CGVector(dx: EdgeScroll.speed(at: point.x, from: visible.minX, to: visible.maxX),
                             dy: EdgeScroll.speed(at: point.y, from: visible.minY, to: visible.maxY))
        if (speed.dx < 0 && offset.x <= limits.minX) || (speed.dx > 0 && offset.x >= limits.maxX) { speed.dx = 0 }
        if (speed.dy < 0 && offset.y <= limits.minY) || (speed.dy > 0 && offset.y >= limits.maxY) { speed.dy = 0 }
        return speed == .zero ? nil : speed
    }

    /// The part of a scroll view that nothing covers.
    private func visiblePart(of scrollView: UIScrollView) -> CGRect {
        let inset = scrollView.adjustedContentInset, bounds = scrollView.bounds
        return CGRect(x: bounds.minX + inset.left, y: bounds.minY + inset.top, width: max(bounds.width - inset.left - inset.right, 0),
                      height: max(bounds.height - inset.top - inset.bottom, 0))
    }

    /// The offsets that show the content's start and end.
    private func limits(of scrollView: UIScrollView) -> CGRect {
        let inset = scrollView.adjustedContentInset, size = scrollView.contentSize, bounds = scrollView.bounds.size
        return CGRect(x: -inset.left, y: -inset.top, width: max(size.width + inset.right + inset.left - bounds.width, 0),
                      height: max(size.height + inset.bottom + inset.top - bounds.height, 0))
    }

    private func scroll(_ scrollView: UIScrollView, _ speed: CGVector, to time: TimeInterval) -> Bool {
        defer { last = time }
        // The first step at an edge only starts the clock.
        guard let last, time > last else { return false }
        let limits = limits(of: scrollView), before = scrollView.contentOffset
        let offset = CGPoint(x: EdgeScroll.offset(before.x, speed: speed.dx, for: time - last, from: limits.minX, to: limits.maxX),
                             y: EdgeScroll.offset(before.y, speed: speed.dy, for: time - last, from: limits.minY, to: limits.maxY))
        guard offset != before else { return false }
        scrollView.setContentOffset(offset, animated: false)
        scrollView.layoutIfNeeded()
        return true
    }
}
