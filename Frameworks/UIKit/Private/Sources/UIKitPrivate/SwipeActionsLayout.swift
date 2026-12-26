import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

/// The buttons a swipe across a list row uncovers at one of its edges, and what letting go of it does.
///
/// Only the order and the full swipe are documented: the first action is nearest the edge, and swiping all the
/// way carries it out when the configuration allows it. The distances are this library's own.
public struct SwipeActionsLayout: Equatable, Sendable {
    /// The edge of the row the buttons are at.
    public enum Edge: Sendable {
        case leading, trailing
    }

    /// What a swipe that was let go comes to.
    public enum Outcome: Equatable, Sendable {
        /// The row closes over the buttons.
        case close
        /// The row stays open.
        case open
        /// The first action is carried out.
        case performFirst
    }

    /// The least width of a button, and the space either side of what it shows.
    public static let minimumButtonWidth: CGFloat = 74
    public static let buttonPadding: CGFloat = 15
    /// The part of the row's width a full swipe uncovers, and the least it goes past the buttons.
    public static let fullSwipeFraction: CGFloat = 0.6
    public static let fullSwipePast: CGFloat = 24
    /// How fast, in points a second, a flick opens or closes the row whatever the distance.
    public static let flickSpeed: CGFloat = 300

    public var edge: Edge
    /// The buttons' widths, the first action's first.
    public var widths: [CGFloat]
    public var rowWidth: CGFloat
    public var allowsFullSwipe: Bool

    /// Buttons wide enough for contents of the given widths.
    public init(edge: Edge, contentWidths: [CGFloat], rowWidth: CGFloat, allowsFullSwipe: Bool) {
        self.edge = edge
        widths = contentWidths.map { max(Self.minimumButtonWidth, $0 + 2 * Self.buttonPadding) }
        self.rowWidth = rowWidth
        self.allowsFullSwipe = allowsFullSwipe
    }

    /// What the row uncovers when it is left open.
    public var openWidth: CGFloat { min(widths.reduce(0, +), rowWidth) }

    /// How much is uncovered with the finger moved by `translation` along the row from where it uncovered
    /// `start`. A row that can't be swiped in full gives way less and less past its buttons.
    public func uncovered(from start: CGFloat, translation: CGFloat) -> CGFloat {
        let wanted = start + (edge == .trailing ? -translation : translation)
        guard wanted > openWidth else { return max(0, wanted) }
        if allowsFullSwipe { return min(wanted, rowWidth) }
        let past = wanted - openWidth
        return openWidth + past * 0.55 / (past / rowWidth * 0.55 + 1)
    }

    /// Whether that much uncovered is a full swipe.
    public func isFullSwipe(_ uncovered: CGFloat) -> Bool {
        allowsFullSwipe && !widths.isEmpty && uncovered >= max(rowWidth * Self.fullSwipeFraction, openWidth + Self.fullSwipePast)
    }

    /// What letting go does, with the finger moving at `velocity` points a second along the row.
    public func outcome(uncovered: CGFloat, velocity: CGFloat) -> Outcome {
        if isFullSwipe(uncovered) { return .performFirst }
        let opening = edge == .trailing ? -velocity : velocity
        if abs(opening) >= Self.flickSpeed { return opening > 0 ? .open : .close }
        return uncovered > openWidth / 2 ? .open : .close
    }

    /// The buttons' frames in the uncovered strip, whose height is the row's. They share its width as they share
    /// the open row's; the first takes what is over, and all of it in a full swipe.
    public func buttonFrames(uncovered: CGFloat, height: CGFloat) -> [CGRect] {
        guard !widths.isEmpty else { return [] }
        let total = widths.reduce(0, +)
        let scale = min(1, uncovered / total)
        var shown = widths.map { $0 * scale }
        if isFullSwipe(uncovered) {
            shown = shown.indices.map { $0 == 0 ? uncovered : 0 }
        } else {
            shown[0] += max(0, uncovered - total)
        }
        var fromEdge: CGFloat = 0
        return shown.map { width in
            defer { fromEdge += width }
            let x = edge == .trailing ? uncovered - fromEdge - width : fromEdge
            return CGRect(x: x, y: 0, width: width, height: height)
        }
    }
}
