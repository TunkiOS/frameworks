import Foundation
import UIKit
import QuartzCore

// UIView as the documentation describes it: geometry held by a layer, the
// subview tree and its hooks, hit testing, conversion, autoresizing, layout
// and display marks.

final class Probe: UIView {
    override init(frame: CGRect) { super.init(frame: frame) }
    required init?(coder: NSCoder) { fatalError("archives are not read") }
    var log: [String] = []
    var laidOut = 0
    var drawn: [CGRect] = []
    override func didAddSubview(_ subview: UIView) { log.append("didAdd \(subview.tag)") }
    override func willRemoveSubview(_ subview: UIView) { log.append("willRemove \(subview.tag)") }
    override func willMove(toSuperview newSuperview: UIView?) { log.append("willMoveToSuperview \(newSuperview == nil ? "nil" : "view")") }
    override func didMoveToSuperview() { log.append("didMoveToSuperview") }
    override func willMove(toWindow newWindow: UIWindow?) { log.append("willMoveToWindow \(newWindow == nil ? "nil" : "window")") }
    override func didMoveToWindow() { log.append("didMoveToWindow") }
    override func layoutSubviews() { laidOut += 1 }
    override func draw(_ rect: CGRect) { drawn.append(rect) }
}

final class CustomLayerView: UIView {
    override init(frame: CGRect) { super.init(frame: frame) }
    required init?(coder: NSCoder) { fatalError("archives are not read") }
    override class var layerClass: AnyClass { CAGradientLayer.self }
}

func view(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, tag: Int = 0) -> UIView {
    let made = UIView(frame: CGRect(x: x, y: y, width: w, height: h))
    made.tag = tag
    return made
}

func runViewTests() {
    // Geometry lives in the layer.
    let a = view(10, 20, 100, 50)
    check(a.frame == CGRect(x: 10, y: 20, width: 100, height: 50), "a view keeps its frame")
    check(a.bounds == CGRect(x: 0, y: 0, width: 100, height: 50), "bounds start at the origin")
    check(a.center == CGPoint(x: 60, y: 45), "the center is the middle of the frame")
    check(a.layer.frame == a.frame && a.layer.bounds == a.bounds && a.layer.position == a.center, "the layer holds the geometry")
    check(a.layer.delegate === a, "the view is its layer's delegate")
    a.center = CGPoint(x: 200, y: 100)
    check(a.frame.origin == CGPoint(x: 150, y: 75), "moving the center moves the frame")
    a.bounds = CGRect(x: 0, y: 0, width: 40, height: 40)
    check(a.frame == CGRect(x: 180, y: 80, width: 40, height: 40), "a new bounds size resizes around the center")
    a.transform = CGAffineTransform(scaleX: 2, y: 2)
    check(a.frame == CGRect(x: 160, y: 60, width: 80, height: 80) && a.bounds.size.width == 40, "the transform widens the frame, not the bounds")
    check(a.transform == CGAffineTransform(scaleX: 2, y: 2), "the transform reads back")
    check(UIView().frame == .zero && type(of: UIView().layer) == CALayer.self, "init makes an empty view with a layer")
    check(type(of: CustomLayerView().layer) == CAGradientLayer.self, "layerClass chooses the layer's class")

    // Appearance goes to the layer.
    let b = UIView()
    check(!b.isHidden && b.alpha == 1 && b.isOpaque && b.isUserInteractionEnabled && !b.clipsToBounds && b.tag == 0, "defaults")
    b.isHidden = true; b.alpha = 0.5; b.isOpaque = false; b.clipsToBounds = true; b.isUserInteractionEnabled = false
    check(b.layer.isHidden && b.layer.opacity == 0.5 && !b.layer.isOpaque && b.layer.masksToBounds, "visibility, opacity and clipping are the layer's")
    check(b.isHidden && b.alpha == 0.5 && !b.isOpaque && b.clipsToBounds && !b.isUserInteractionEnabled, "they read back")
    check(b.backgroundColor == nil && b.layer.backgroundColor == nil, "no background by default")
    let red = UIColor(red: 1, green: 0, blue: 0, alpha: 1)
    b.backgroundColor = red
    check(b.backgroundColor == red && b.layer.backgroundColor != nil, "the background color reaches the layer")
    b.backgroundColor = nil
    check(b.layer.backgroundColor == nil, "clearing the background clears the layer")

    // Hierarchy and hooks.
    let root = Probe(frame: CGRect(x: 0, y: 0, width: 200, height: 200))
    let one = view(0, 0, 50, 50, tag: 1), two = view(0, 0, 50, 50, tag: 2), three = view(0, 0, 50, 50, tag: 3)
    root.addSubview(one); root.addSubview(two); root.addSubview(three)
    check(root.subviews == [one, two, three] && one.superview === root, "subviews are back to front")
    check(root.layer.sublayers == [one.layer, two.layer, three.layer], "the layers follow the views")
    check(root.log == ["didAdd 1", "didAdd 2", "didAdd 3"], "didAddSubview follows each add")
    let four = view(0, 0, 10, 10, tag: 4)
    root.insertSubview(four, at: 1)
    check(root.subviews == [one, four, two, three] && root.layer.sublayers == root.subviews.map(\.layer), "insert at an index")
    root.insertSubview(four, belowSubview: one)
    check(root.subviews == [four, one, two, three] && root.layer.sublayers == root.subviews.map(\.layer), "insert below a sibling")
    root.insertSubview(four, aboveSubview: two)
    check(root.subviews == [one, two, four, three], "insert above a sibling")
    root.bringSubview(toFront: one)
    check(root.subviews == [two, four, three, one] && root.layer.sublayers?.last === one.layer, "bring to front")
    root.sendSubview(toBack: one)
    check(root.subviews == [one, two, four, three] && root.layer.sublayers?.first === one.layer, "send to back")
    root.exchangeSubview(at: 0, withSubviewAt: 3)
    check(root.subviews == [three, two, four, one] && root.layer.sublayers == root.subviews.map(\.layer), "exchange swaps two subviews")
    root.exchangeSubview(at: 0, withSubviewAt: 9)
    check(root.subviews == [three, two, four, one], "an index out of range changes nothing")
    root.addSubview(three)
    check(root.subviews == [two, four, one, three], "adding a subview again moves it to the front")
    check(root.subviews.count == 4 && root.layer.sublayers?.count == 4, "no duplicate")
    root.log = []
    two.removeFromSuperview()
    check(root.log == ["willRemove 2"] && two.superview == nil && two.layer.superlayer == nil, "removal tells the superview first")
    check(!root.subviews.contains(two) && root.layer.sublayers == root.subviews.map(\.layer), "removal updates views and layers")
    two.removeFromSuperview()
    check(root.log == ["willRemove 2"], "removing a view with no superview does nothing")

    // Moving between superviews: the old superview's removal, the view's moves, the new superview's add.
    let mover = Probe(frame: .zero)
    mover.tag = 9
    let from = Probe(frame: .zero), to = Probe(frame: .zero)
    from.addSubview(mover)
    from.log = []; mover.log = []
    to.addSubview(mover)
    check(from.log == ["willRemove 9"] && to.log == ["didAdd 9"] && from.subviews.isEmpty, "a move leaves one superview for the other")
    check(mover.log == ["willMoveToSuperview view", "didMoveToSuperview"], "no window, no window hooks")

    // Window hooks run down the subtree when the window changes, and the view is in the window.
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
    let branch = Probe(frame: .zero), leaf = Probe(frame: .zero)
    branch.addSubview(leaf)
    branch.log = []; leaf.log = []
    window.addSubview(branch)
    check(branch.window === window && leaf.window === window && window.window === window, "the window is found up the chain")
    check(branch.log == ["willMoveToSuperview view", "willMoveToWindow window", "didMoveToWindow", "didMoveToSuperview"], "window hooks of the added view")
    check(leaf.log == ["willMoveToWindow window", "didMoveToWindow"], "window hooks of its subview")
    branch.log = []; leaf.log = []
    branch.removeFromSuperview()
    check(branch.window == nil && leaf.window == nil, "removal leaves the window")
    check(branch.log == ["willMoveToSuperview nil", "willMoveToWindow nil", "didMoveToWindow", "didMoveToSuperview"], "removal's hooks")
    check(leaf.log == ["willMoveToWindow nil", "didMoveToWindow"], "the subview hears of it too")

    // Descendants, tags and cycles.
    check(leaf.isDescendant(of: branch) && leaf.isDescendant(of: leaf) && !branch.isDescendant(of: leaf), "isDescendantOfView")
    branch.addSubview(root)
    root.addSubview(branch)
    check(branch.superview == nil || branch.superview !== root, "a view can't be put below itself")
    let tree = view(0, 0, 10, 10, tag: 100)
    let child = view(0, 0, 10, 10, tag: 101), grandchild = view(0, 0, 10, 10, tag: 102)
    tree.addSubview(child); child.addSubview(grandchild)
    check(tree.viewWithTag(100) === tree && tree.viewWithTag(102) === grandchild && tree.viewWithTag(7) == nil, "viewWithTag searches the view and below")

    // Hit testing.
    let host = view(0, 0, 100, 100, tag: 1)
    let back = view(0, 0, 60, 60, tag: 2), front = view(30, 30, 60, 60, tag: 3)
    host.addSubview(back); host.addSubview(front)
    check(host.hitTest(CGPoint(x: 40, y: 40), with: nil) === front, "the front view wins where views overlap")
    check(host.hitTest(CGPoint(x: 10, y: 10), with: nil) === back, "the view under the point is found")
    check(host.hitTest(CGPoint(x: 95, y: 5), with: nil) === host, "the view itself when no subview is hit")
    check(host.hitTest(CGPoint(x: 150, y: 5), with: nil) == nil, "a point outside finds nothing")
    check(host.point(inside: CGPoint(x: 99, y: 99), with: nil) && !host.point(inside: CGPoint(x: 100, y: 100), with: nil), "pointInside covers the bounds, half open")
    front.isHidden = true
    check(host.hitTest(CGPoint(x: 40, y: 40), with: nil) === back, "hidden views are skipped")
    front.isHidden = false; front.isUserInteractionEnabled = false
    check(host.hitTest(CGPoint(x: 70, y: 70), with: nil) === host, "views that refuse interaction are skipped")
    front.isUserInteractionEnabled = true; front.alpha = 0.005
    check(host.hitTest(CGPoint(x: 70, y: 70), with: nil) === host, "nearly transparent views are skipped")
    // 0.01 itself is too faint, as the system has it; observed on Mac Catalyst 27.0.
    front.alpha = 0.01
    check(host.hitTest(CGPoint(x: 70, y: 70), with: nil) === host, "alpha of 0.01 is nearly transparent too")
    front.alpha = 0.011
    check(host.hitTest(CGPoint(x: 70, y: 70), with: nil) === front, "a little more counts")
    let outside = view(80, 80, 60, 60, tag: 4)
    host.addSubview(outside)
    check(host.hitTest(CGPoint(x: 120, y: 120), with: nil) == nil, "a subview outside the superview's bounds can't be hit, clipped or not")
    outside.removeFromSuperview()
    // A scaled subview is hit where it is drawn.
    let scaled = view(0, 0, 20, 20, tag: 5)
    scaled.center = CGPoint(x: 50, y: 50)
    scaled.transform = CGAffineTransform(scaleX: 2, y: 2)
    host.addSubview(scaled)
    check(host.hitTest(CGPoint(x: 68, y: 50), with: nil) === scaled, "a transformed subview is hit where it appears")
    scaled.removeFromSuperview()

    // Conversion.
    let outer = view(100, 200, 300, 300), inner = view(10, 20, 50, 50)
    outer.addSubview(inner)
    check(inner.convert(CGPoint(x: 1, y: 2), to: outer) == CGPoint(x: 11, y: 22), "to the superview")
    check(inner.convert(CGPoint(x: 11, y: 22), from: outer) == CGPoint(x: 1, y: 2), "from the superview")
    check(inner.convert(CGRect(x: 0, y: 0, width: 5, height: 6), to: outer) == CGRect(x: 10, y: 20, width: 5, height: 6), "a rect to the superview")
    check(outer.convert(CGRect(x: 10, y: 20, width: 5, height: 6), to: inner) == CGRect(x: 0, y: 0, width: 5, height: 6), "a rect to a subview")
    let cousin = view(5, 5, 20, 20)
    outer.addSubview(cousin)
    check(inner.convert(CGPoint(x: 0, y: 0), to: cousin) == CGPoint(x: 5, y: 15), "between siblings")
    check(inner.convert(CGPoint(x: 1, y: 2), to: nil) == CGPoint(x: 11, y: 22), "nil is the topmost view's own space without a window")
    let apart = view(5, 5, 10, 10), elsewhere = view(100, 100, 50, 50)
    apart.bounds.origin = CGPoint(x: 2, y: 3)
    check(apart.convert(apart.bounds, to: elsewhere) == CGRect(x: -95, y: -95, width: 10, height: 10), "separate trees meet where their top views sit")
    check(apart.convert(CGPoint(x: 2, y: 3), to: elsewhere) == CGPoint(x: -95, y: -95) && elsewhere.convert(CGPoint(x: -95, y: -95), to: apart) == CGPoint(x: 2, y: 3), "and points go both ways")
    let tilted = view(0, 0, 10, 10)
    tilted.transform = CGAffineTransform(scaleX: 2, y: 3)
    check(tilted.convert(CGPoint(x: 0, y: 0), to: elsewhere) == CGPoint(x: -105, y: -110), "a top view's transform counts")
    outer.bounds = CGRect(x: 7, y: 9, width: 300, height: 300)
    check(inner.convert(CGPoint(x: 0, y: 0), to: outer) == CGPoint(x: 10, y: 20), "a subview's frame is in the superview's bounds space")
    let holder = view(1000, 2000, 400, 400)
    holder.addSubview(outer)
    check(outer.convert(CGPoint(x: 7, y: 9), to: holder) == CGPoint(x: 100, y: 200), "the bounds origin is where the frame origin is")
    let rotated = view(0, 0, 100, 100)
    let pad = view(0, 0, 10, 10)
    rotated.addSubview(pad)
    rotated.transform = CGAffineTransform(scaleX: 2, y: 2)
    check(pad.convert(CGPoint(x: 5, y: 5), to: nil) == CGPoint(x: 5, y: 5), "a view's own transform is in the space above it, not its own")
    let spun = view(0, 0, 100, 100)
    let held = view(10, 0, 10, 10)
    spun.addSubview(held)
    let zoom = view(0, 0, 100, 100)
    zoom.addSubview(spun)
    spun.transform = CGAffineTransform(scaleX: 2, y: 2)
    check(held.convert(CGPoint(x: 0, y: 0), to: zoom) == CGPoint(x: -30, y: -50), "a superview's transform counts")

    // Autoresizing.
    check(UIView.AutoresizingMask.flexibleLeftMargin.rawValue == 1 && UIView.AutoresizingMask.flexibleWidth.rawValue == 2
        && UIView.AutoresizingMask.flexibleRightMargin.rawValue == 4 && UIView.AutoresizingMask.flexibleTopMargin.rawValue == 8
        && UIView.AutoresizingMask.flexibleHeight.rawValue == 16 && UIView.AutoresizingMask.flexibleBottomMargin.rawValue == 32, "mask bits keep the SDK's values")
    let container = view(0, 0, 100, 100)
    let fill = view(10, 10, 80, 80); fill.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    let pinned = view(10, 10, 20, 20)
    let right = view(70, 10, 20, 20); right.autoresizingMask = [.flexibleLeftMargin]
    let bottom = view(10, 70, 20, 20); bottom.autoresizingMask = [.flexibleTopMargin]
    let centered = view(40, 40, 20, 20); centered.autoresizingMask = [.flexibleLeftMargin, .flexibleRightMargin, .flexibleTopMargin, .flexibleBottomMargin]
    let both = view(10, 10, 30, 30); both.autoresizingMask = [.flexibleWidth, .flexibleRightMargin]
    [fill, pinned, right, bottom, centered, both].forEach(container.addSubview)
    container.frame = CGRect(x: 0, y: 0, width: 200, height: 160)
    check(fill.frame == CGRect(x: 10, y: 10, width: 180, height: 140), "flexible width and height take the whole change")
    check(pinned.frame == CGRect(x: 10, y: 10, width: 20, height: 20), "a view with no mask stays")
    check(right.frame == CGRect(x: 170, y: 10, width: 20, height: 20), "a flexible left margin follows the right edge")
    check(bottom.frame == CGRect(x: 10, y: 130, width: 20, height: 20), "a flexible top margin follows the bottom edge")
    check(centered.frame == CGRect(x: 90, y: 70, width: 20, height: 20), "flexible margins on both sides keep a view centered")
    // width 30, right margin 60: the 100 points are shared 30:60, one third to the width, whose end goes back to a whole pixel.
    let pixels = UIScreen.main.scale
    check(both.frame == CGRect(x: 10, y: 10, width: ((40 + 100.0 * 30 / 90) * pixels).rounded(.down) / pixels - 10, height: 30), "the change is shared in proportion to the flexible sizes")
    container.bounds = CGRect(x: 0, y: 0, width: 100, height: 100)
    check(fill.frame == CGRect(x: 10, y: 10, width: 80, height: 80), "shrinking reverses it")
    container.autoresizesSubviews = false
    container.frame = CGRect(x: 0, y: 0, width: 300, height: 300)
    check(fill.frame == CGRect(x: 10, y: 10, width: 80, height: 80), "autoresizesSubviews off leaves the subviews alone")
    container.autoresizesSubviews = true
    let zero = view(0, 0, 100, 100)
    let empties = view(100, 0, 0, 0); empties.autoresizingMask = [.flexibleWidth, .flexibleRightMargin]
    zero.addSubview(empties)
    zero.frame = CGRect(x: 0, y: 0, width: 200, height: 100)
    check(empties.frame == CGRect(x: 100, y: 0, width: 50, height: 0), "empty flexible parts share equally")
    let nested = view(0, 0, 100, 100)
    let mid = view(0, 0, 100, 100); mid.autoresizingMask = [.flexibleWidth]
    let deep = view(0, 0, 100, 100); deep.autoresizingMask = [.flexibleWidth]
    nested.addSubview(mid); mid.addSubview(deep)
    nested.frame = CGRect(x: 0, y: 0, width: 150, height: 100)
    check(mid.frame.width == 150 && deep.frame.width == 150, "resizing cascades down the tree")

    // Layout.
    let laid = Probe(frame: CGRect(x: 0, y: 0, width: 10, height: 10))
    check(laid._compatNeedsLayout, "a new view needs layout")
    laid.layoutIfNeeded()
    check(laid.laidOut == 1 && !laid._compatNeedsLayout, "layoutIfNeeded lays out a marked view")
    laid.layoutIfNeeded()
    check(laid.laidOut == 1, "and only a marked one")
    laid.setNeedsLayout()
    laid.layoutIfNeeded()
    check(laid.laidOut == 2, "setNeedsLayout marks it again")
    laid.frame = CGRect(x: 50, y: 50, width: 10, height: 10)
    check(!laid._compatNeedsLayout, "moving a view lays nothing out")
    laid.frame = CGRect(x: 50, y: 50, width: 20, height: 10)
    check(laid._compatNeedsLayout, "a new size does")
    laid.layoutIfNeeded()
    laid.addSubview(UIView())
    check(laid._compatNeedsLayout, "adding a subview does")
    let parentLaid = Probe(frame: CGRect(x: 0, y: 0, width: 10, height: 10)), childLaid = Probe(frame: .zero)
    parentLaid.addSubview(childLaid)
    parentLaid.layoutIfNeeded()
    check(parentLaid.laidOut == 1 && childLaid.laidOut == 1, "layoutIfNeeded goes on to the subviews")
    let reentrant = ReentrantView(frame: .zero)
    reentrant.layoutIfNeeded()
    check(reentrant.laidOut == 1, "layout from inside layout does not recurse")
    laid.sizeToFit()
    check(laid.bounds.size == CGSize(width: 20, height: 10), "sizeToFit keeps the size of a view with no content")
    check(laid.sizeThatFits(CGSize(width: 5, height: 5)) == CGSize(width: 20, height: 10), "sizeThatFits answers the current size")

    // Display.
    let paint = Probe(frame: CGRect(x: 0, y: 0, width: 40, height: 40))
    check(!paint._compatNeedsDisplay, "a new view is not marked for display")
    paint._compatDisplayIfNeeded()
    check(paint.drawn.isEmpty, "nothing marked, nothing drawn")
    paint.setNeedsDisplay()
    check(paint._compatNeedsDisplay && paint.layer.needsDisplay() && paint._compatDirtyRect == paint.bounds, "setNeedsDisplay marks the view and its layer")
    paint._compatDisplayIfNeeded()
    check(paint.drawn == [paint.bounds] && !paint._compatNeedsDisplay, "drawRect gets the marked rect once")
    paint.setNeedsDisplay(CGRect(x: 0, y: 0, width: 10, height: 10))
    paint.setNeedsDisplay(CGRect(x: 20, y: 20, width: 10, height: 10))
    check(paint._compatDirtyRect == CGRect(x: 0, y: 0, width: 30, height: 30), "marked rects join")
    paint._compatDisplayIfNeeded()
    check(paint.drawn.last == CGRect(x: 0, y: 0, width: 30, height: 30), "drawRect gets the joined rect")

    // Responder chain.
    let top = view(0, 0, 10, 10), middle = view(0, 0, 10, 10), bottomView = view(0, 0, 10, 10)
    top.addSubview(middle); middle.addSubview(bottomView)
    check(bottomView.next === middle && middle.next === top && top.next == nil, "the next responder is the superview")
    let owner = UIResponder()
    middle._compatSetOwning(owner)
    check(middle.next === owner && middle._compatOwningResponder() === owner, "an owning responder comes before the superview")
    check(!UIView().becomeFirstResponder(), "a view can't become first responder")
}

final class ReentrantView: UIView {
    override init(frame: CGRect) { super.init(frame: frame) }
    required init?(coder: NSCoder) { fatalError("archives are not read") }
    var laidOut = 0
    override func layoutSubviews() {
        laidOut += 1
        setNeedsLayout()
        layoutIfNeeded()
    }
}
