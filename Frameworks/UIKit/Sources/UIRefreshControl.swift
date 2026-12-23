import UIKitPrivate
import Foundation
import CoreGraphics

@objc @implementation
extension UIRefreshControl {
    @nonobjc final let refreshRecord = RefreshRecord()

    /// Reads the RefreshControl's values from an archive, on top of the view's own.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        decodeRefreshControl(from: coder)
    }

    /// Writes the RefreshControl's values after the view's own.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        encodeRefreshControl(to: coder)
    }

    /// Makes a control of the default size.
    /// QUIRK: a new refresh control is 320 by 60 points; observed on Mac Catalyst 27.0, pinned by
    /// runRefreshControlTests.
    @objc override init() {
        super.init(frame: CGRect(origin: .zero, size: RefreshRecord.defaultSize))
    }

    /// Makes a control with a frame.
    @objc(initWithFrame:) override init(frame: CGRect) {
        super.init(frame: frame)
    }

    /// Whether a refresh is going on.
    @objc(isRefreshing) final func refreshingGetter() -> Bool { refreshRecord.refreshing }
    @objc(refreshing) var isRefreshing: Bool { refreshRecord.refreshing }

    /// The spinner's color.
    /// QUIRK: reads nil until a color is set, though the property is declared null_resettable;
    /// observed on Mac Catalyst 27.0, pinned by runRefreshControlTests.
    @objc public override var tintColor: UIColor! {
        get { refreshRecord.tint }
        set { refreshRecord.tint = newValue; setNeedsDisplay() }
    }

    /// The text under the spinner; kept, not drawn, but a scroll view leaves room for it.
    @objc var attributedTitle: NSAttributedString? {
        get { refreshRecord.title }
        set {
            refreshRecord.title = newValue
            scrollView?.setNeedsLayout()
        }
    }

    /// Starts refreshing; the scroll view keeps the control in sight until it ends.
    /// QUIRK: a control that is not in a window does not begin refreshing; observed on Mac Catalyst
    /// 27.0, pinned by runRefreshControlTests.
    @objc func beginRefreshing() {
        guard window != nil, !refreshRecord.refreshing else { return }
        refreshRecord.refreshing = true
        scrollView?.refreshStateChanged()
    }

    /// Stops refreshing; content held below the control returns to its edge.
    @objc func endRefreshing() {
        guard refreshRecord.refreshing else { return }
        refreshRecord.refreshing = false
        scrollView?.refreshStateChanged()
    }

    /// A spinner of twelve spokes in the middle, while refreshing or pulled.
    @objc(drawRect:) public override func draw(_ rect: CGRect) {
        guard let ctx = UIGraphicsGetCurrentContext() else { return }
        let color = refreshRecord.tint ?? ControlDrawing.secondary
        let center = CGPoint(x: bounds.midX, y: bounds.midY)
        for spoke in 0..<12 {
            let angle = CGFloat(spoke) * .pi / 6
            let inner = CGPoint(x: center.x + 5 * cos(angle), y: center.y + 5 * sin(angle))
            let outer = CGPoint(x: center.x + 10 * cos(angle), y: center.y + 10 * sin(angle))
            ctx.setStrokeColor(color.withAlphaComponent(CGFloat(spoke + 1) / 12).cgColor)
            ctx.setLineWidth(2)
            ctx.setLineCap(.round)
            ctx.move(to: inner)
            ctx.addLine(to: outer)
            ctx.strokePath()
        }
    }
}

extension UIRefreshControl {
    /// The scroll view the control belongs to.
    @nonobjc var scrollView: UIScrollView? {
        guard let scroll = superview as? UIScrollView, scroll.refreshControl === self else { return nil }
        return scroll
    }
}

/// A refresh control's values, in an object of their own.
final class RefreshRecord {
    static let defaultSize = CGSize(width: 320, height: 60)

    var refreshing = false
    var tint: UIColor?
    var title: NSAttributedString?

    /// How tall a scroll view makes the control: room for the spinner, and for the title if there is one.
    var heightInScrollView: CGFloat { (title?.length ?? 0) > 0 ? 82 : 60 }
}
