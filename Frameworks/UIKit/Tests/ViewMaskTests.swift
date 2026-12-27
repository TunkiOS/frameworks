import Foundation
import QuartzCore
import UIKit

// A view as another view's mask: where it is in the hierarchy, what it hides and what it hears. Recorded from the system's
// UIKit on Mac Catalyst 27.0.

private final class MaskLog: UIView {
    nonisolated(unsafe) static var log: [String] = []
    var name = ""
    convenience init(_ name: String, _ frame: CGRect = CGRect(x: 0, y: 0, width: 40, height: 40)) {
        self.init(frame: frame)
        self.name = name
    }
    static func take() -> [String] { defer { log = [] }; return log }
    override func willMove(toSuperview newSuperview: UIView?) { Self.log.append("\(name).willSuper \((newSuperview as? MaskLog)?.name ?? "nil")") }
    override func didMoveToSuperview() { Self.log.append("\(name).didSuper") }
    override func didAddSubview(_ subview: UIView) { Self.log.append("\(name).added \((subview as? MaskLog)?.name ?? "?")") }
    override func willRemoveSubview(_ subview: UIView) { Self.log.append("\(name).removing \((subview as? MaskLog)?.name ?? "?")") }
    override func willMove(toWindow newWindow: UIWindow?) { Self.log.append("\(name).willWindow") }
    override func didMoveToWindow() { Self.log.append("\(name).didWindow") }
    override func layoutSubviews() { Self.log.append("\(name).layout") }
}

@MainActor private func draw(_ view: UIView) -> UIImage {
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    return UIGraphicsImageRenderer(size: view.bounds.size, format: format).image { _ in
        _ = view.drawHierarchy(in: view.bounds, afterScreenUpdates: true)
    }
}

@MainActor func runViewMaskTests() {
    let host = MaskLog("host"), mask = MaskLog("mask", CGRect(x: 10, y: 10, width: 20, height: 20))
    let inner = MaskLog("inner", CGRect(x: 0, y: 0, width: 40, height: 40))
    host.addSubview(inner)
    check(host.mask == nil && host.layer.mask == nil, "no mask at first")

    // In the hierarchy, but not among the subviews.
    _ = MaskLog.take()
    mask.tag = 7
    host.mask = mask
    check(MaskLog.take() == ["mask.willSuper host", "mask.didSuper", "host.added mask"], "a mask moves in as a subview does")
    check(host.mask === mask && mask.superview === host && mask.next === host && mask.isDescendant(of: host), "the host holds it")
    check(host.layer.mask === mask.layer && mask.layer.superlayer === host.layer, "its layer masks the host's")
    check(host.subviews == [inner] && host.viewWithTag(7) == nil, "but it is no subview")
    host.mask = mask
    check(MaskLog.take().isEmpty, "setting it again does nothing")

    // What is drawn: the mask's alpha decides; hit testing does not follow it.
    host.backgroundColor = .red
    mask.backgroundColor = .black
    let masked = draw(host)
    check(pixel(masked, 20, 20) == [255, 0, 0, 255] && pixel(masked, 5, 5) == [0, 0, 0, 0] && pixel(masked, 35, 20) == [0, 0, 0, 0],
          "only what the mask covers is drawn")
    mask.alpha = 0.5
    check(abs(pixel(draw(host), 20, 20)[3] - 128) <= 1, "a half transparent mask halves it")
    mask.isHidden = true
    check(pixel(draw(host), 20, 20)[3] == 0, "and a hidden one leaves nothing")
    mask.isHidden = false
    mask.alpha = 1
    check(host.hitTest(CGPoint(x: 5, y: 5), with: nil) === inner && host.hitTest(CGPoint(x: 20, y: 20), with: nil) === inner,
          "hit testing goes by the views, not the mask")
    host.frame.size = CGSize(width: 80, height: 80)
    mask.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    host.frame.size = CGSize(width: 100, height: 100)
    check(mask.frame.size == CGSize(width: 20, height: 20), "the host's size does not resize it")

    // It follows the host into a window, after it, and takes its traits and layout there.
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 200, height: 200))
    host.overrideUserInterfaceStyle = .dark
    _ = MaskLog.take()
    window.addSubview(host)
    check(mask.window === window, "the mask is in the host's window")
    check(MaskLog.take().filter { $0.hasSuffix("Window") }
            == ["host.willWindow", "inner.willWindow", "mask.willWindow", "inner.didWindow", "host.didWindow", "mask.didWindow"],
          "and hears of it after the host")
    for view in [host, inner, mask] { view.setNeedsLayout() }
    window.layoutIfNeeded()
    let laidOut = MaskLog.take()
    check(laidOut == ["host.layout", "inner.layout", "mask.layout"], "it is laid out after the host: \(laidOut)")
    check(mask.traitCollection.userInterfaceStyle == .dark, "with the host's traits")

    // Another view, or none, in its place.
    let other = MaskLog("other")
    host.mask = other
    check(mask.superview == nil && mask.window == nil && host.layer.mask === other.layer, "another mask replaces it")
    host.mask = nil
    check(other.superview == nil && host.layer.mask == nil && host.mask == nil, "and nil takes it away")

    // QUIRK: a mask another view takes stops masking and is still the answer.
    host.mask = mask
    let taker = MaskLog("taker")
    taker.addSubview(mask)
    check(host.mask === mask && host.layer.mask == nil && mask.superview === taker && taker.subviews == [mask], "a mask added elsewhere")
    host.mask = mask
    check(host.layer.mask == nil && mask.superview === taker, "setting it again changes nothing")
    host.mask = nil
    check(mask.superview === taker, "nor does taking it away")
    host.mask = mask
    check(taker.subviews.isEmpty && host.layer.mask === mask.layer, "after that it can come back")
    mask.removeFromSuperview()
    check(host.mask === mask && host.layer.mask == nil && mask.superview == nil, "a mask removed from its superview")
    host.mask = nil

    // A subview made the mask leaves the subviews, and can be one again only after it is no longer the mask.
    host.mask = inner
    check(host.subviews.isEmpty && inner.superview === host && host.layer.mask === inner.layer, "a subview can become the mask")
    check(raisesInChild { host.addSubview(inner) }, "the mask can't be added as a subview")
    check(raisesInChild { host.insertSubview(inner, at: 0) }, "nor put in at a place")
    check(raisesInChild { inner.removeFromSuperview(); host.addSubview(inner) }, "nor after it was taken out of the view")
    check(raisesInChild { taker.addSubview(inner); host.addSubview(inner) }, "nor after another view took it")
    host.mask = nil
    host.addSubview(inner)
    check(host.subviews == [inner] && host.layer.mask == nil && inner.layer.superlayer === host.layer, "and a subview again")
    host.mask = window
    check(window.superview == nil && host.window === window, "a view that holds the host does not move into it")
    host.mask = nil

    // A layer the program made the mask after the view stays when the view goes.
    let layer = CALayer()
    for leave in [{ host.mask = nil }, { mask.removeFromSuperview() }, { taker.addSubview(mask) }] as [() -> Void] {
        host.mask = nil
        host.mask = mask
        host.layer.mask = layer
        leave()
        check(host.layer.mask === layer && mask.superview !== host, "the program's own layer still masks")
    }
    host.mask = nil
    host.mask = mask
    host.layer.mask = layer
    host.mask = other
    check(host.layer.mask === other.layer, "until another view is the mask")
    host.mask = nil
    check(host.layer.mask == nil, "which takes its layer with it")
    _ = MaskLog.take()
}
