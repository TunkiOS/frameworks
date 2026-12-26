import Foundation
import CoreGraphics
import UIKitPrivate

/// Shows the tip of the tool tip interaction under the pointer once the pointer has been still for a while, until it
/// leaves what the tip is for or anything else happens. Time comes from events and `_compatAdvanceTimeTo:`.
@MainActor
enum ToolTips {
    /// How long the pointer is still before the tip shows.
    static let wait: TimeInterval = 1
    private static let widest: CGFloat = 260

    /// The tip the pointer is over: its text, where it applies in the window, since when, and the pointer.
    private struct Found {
        var text: String
        var area: CGRect
        weak var interaction: UIToolTipInteraction?
        weak var window: UIWindow?
        var since: TimeInterval
        var point: CGPoint
    }

    private static var found: Found?
    private static var shown: UIView?

    /// The pointer moved to a point of a window, over `hit`, or left it when that is nil.
    static func deliver(_ pointer: UITouch, at time: TimeInterval, over hit: UIView?, in window: UIWindow) {
        let point = pointer.windowLocation
        let next = tip(at: point, over: hit, in: window, time: time)
        // A tip that shows stays while the pointer is over what it is for, and nothing in front has one of its own.
        if shown != nil, let found, let next, found.window === window, found.interaction === next.interaction,
           found.text == next.text, found.area == next.area, found.area.contains(point) { return }
        end()
        found = next
    }

    /// The tip at a point of a window: that of the nearest view, from `hit` up, that gives one there.
    private static func tip(at point: CGPoint, over hit: UIView?, in window: UIWindow, time: TimeInterval) -> Found? {
        var view = hit
        while let here = view {
            for case let interaction as UIToolTipInteraction in here.interactions {
                guard let tip = interaction._compatConfiguration(at: here.convert(point, from: nil)), !tip.toolTip.isEmpty else { continue }
                let area = tip.__sourceRect.isNull ? here.bounds : tip.__sourceRect
                return Found(text: tip.toolTip, area: here.convert(area, to: nil), interaction: interaction, window: window, since: time, point: point)
            }
            view = here.superview
        }
        return nil
    }

    /// Shows the tip when the pointer has been still long enough.
    static func advance(to time: TimeInterval) {
        guard shown == nil, let found, time - found.since >= wait else { return }
        guard let window = found.window, found.interaction?.view?.window === window else { return self.found = nil }
        let label = UILabel()
        label.text = found.text
        label.font = UIFont.systemFont(ofSize: 12)
        label.numberOfLines = 0
        let room = window.bounds.insetBy(dx: 4, dy: 4)
        let size = label.sizeThatFits(CGSize(width: min(widest, room.width) - 12, height: .greatestFiniteMagnitude))
        let plate = ToolTipView(frame: CGRect(x: 0, y: 0, width: size.width + 12, height: size.height + 8))
        plate.isUserInteractionEnabled = false
        plate.backgroundColor = .secondarySystemBackground
        plate.layer.borderWidth = 0.5
        plate.layer.borderColor = UIColor.separator.cgColor
        plate.layer.cornerRadius = 4
        label.frame = plate.bounds.insetBy(dx: 6, dy: 4)
        plate.addSubview(label)
        // Under the pointer, or over it when there is no room.
        var origin = CGPoint(x: min(found.point.x, room.maxX - plate.bounds.width), y: found.point.y + 20)
        if origin.y + plate.bounds.height > room.maxY { origin.y = found.point.y - 8 - plate.bounds.height }
        plate.frame.origin = CGPoint(x: max(origin.x, room.minX), y: max(origin.y, room.minY))
        window.addSubview(plate)
        shown = plate
    }

    /// Takes the tip away, and waits for none.
    static func end() {
        shown?.removeFromSuperview()
        shown = nil
        found = nil
    }

    /// Ends the tip of an interaction that no longer applies.
    static func end(_ interaction: UIToolTipInteraction) {
        if found?.interaction === interaction { end() }
    }
}

/// The plate a tip is written on.
private final class ToolTipView: UIView, MadeBySuperview {}
