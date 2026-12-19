import Foundation
import CoreGraphics

@objc @implementation
extension UIScreenEdgePanGestureRecognizer {
    @nonobjc private let edge = EdgePanRecord()

    /// Makes a recognizer with no target; it takes one finger at most.
    @objc override init() {
        super.init()
        maximumNumberOfTouches = 1
    }

    /// Makes a recognizer that sends the action to the target; it takes one finger at most.
    @objc(initWithTarget:action:) override init(target: Any?, action: Selector?) {
        super.init(target: target, action: action)
        maximumNumberOfTouches = 1
    }

    /// The edges a pan may start at.
    @objc var edges: UIRectEdge {
        get { edge.edges }
        set { edge.edges = newValue }
    }

    /// A pan that starts away from every chosen edge fails; one that starts at an edge goes on as a pan.
    @objc(touchesBegan:withEvent:) public override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
        guard state == .possible else { return }
        if record.touches.count == touches.count {
            edge.accepted = startsAtEdge(touches)
        }
        guard edge.accepted else { state = .failed; return }
        super.touchesBegan(touches, with: event)
    }

    /// Moves are the pan's, once the start was at an edge.
    @objc(touchesMoved:withEvent:) public override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent) {
        guard edge.accepted else { return }
        super.touchesMoved(touches, with: event)
    }

    /// Forgets the edge decision.
    @objc public override func reset() {
        edge.accepted = false
        super.reset()
    }
}

extension UIScreenEdgePanGestureRecognizer {
    /// Whether the first touch began within a few points of one of the chosen edges of its window.
    @nonobjc fileprivate func startsAtEdge(_ touches: Set<UITouch>) -> Bool {
        guard let touch = touches.first, let bounds = record.view?.window?.bounds else { return false }
        let point = touch.windowLocation
        let reach = EdgePanRecord.reach
        let wanted = edge.edges
        return (wanted.contains(.left) && point.x - bounds.minX <= reach)
            || (wanted.contains(.right) && bounds.maxX - point.x <= reach)
            || (wanted.contains(.top) && point.y - bounds.minY <= reach)
            || (wanted.contains(.bottom) && bounds.maxY - point.y <= reach)
    }
}

/// An edge pan recognizer's values, in an object of their own.
final class EdgePanRecord {
    /// How close to an edge, in points, a touch has to begin.
    static let reach: CGFloat = 20

    var edges: UIRectEdge = []
    var accepted = false
}
