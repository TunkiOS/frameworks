import Foundation
import QuartzCore
import UIKitPrivate

// What sheets and popovers have around the presented view: a container over the window, which dims what is under it and
// takes the taps that dismiss the presentation, and in it the sheet or popover itself, with its corners, background,
// grabber and arrow. SheetGeometry and PopoverPlacement have the places.

/// A presentation that shows its content in a part of its container.
protocol HostedPresentation: UIPresentationController {
    /// Whether what is behind is dimmed, and not touched.
    var dims: Bool { get }
    /// The views behind that are touched all the same.
    var reachable: [UIView] { get }
    /// Dresses the panel for a place, and returns the frame of the content in it.
    func dress(_ panel: PresentedPanel) -> CGRect
    /// Whether the panel is moved by a finger.
    var isDragged: Bool { get }
}

/// The view a presentation happens in, over the window: a presentation controller hears of its layout, for the views it
/// puts there itself.
///
/// QUIRK: a presentation controller of the program's own gets a container of its own too, as large as the window, that
/// takes the touches beside the presented view; observed on Mac Catalyst 27.0, pinned by runSheetTests.
class PresentationContainer: UIView {
    fileprivate weak var hearing: UIPresentationController?

    init(for presentation: UIPresentationController, over window: UIView) {
        hearing = presentation
        super.init(frame: window.bounds)
        autoresizingMask = [.flexibleWidth, .flexibleHeight]
    }

    required init?(coder: NSCoder) { nil }

    /// Takes the presented view in, at the place the presentation gives it.
    func show(_ content: UIView) {
        addSubview(content)
        content.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        if let hearing { content.frame = hearing.frameOfPresentedViewInContainerView }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        hearing?.containerViewWillLayoutSubviews()
        place()
        hearing?.containerViewDidLayoutSubviews()
    }

    fileprivate func place() {}
}

/// The view a sheet or a popover is in, over the window it is presented in.
///
/// QUIRK: the container is a view of its own over the window, and the presented view is in another inside it, not in the
/// window; observed through `containerView` on Mac Catalyst 27.0, pinned by runSheetTests.
final class PresentationHost: PresentationContainer {
    private var presentation: (any HostedPresentation)? { hearing as? any HostedPresentation }
    let shade = UIView()
    let panel = PresentedPanel(frame: .zero)
    private lazy var drag = SheetDrag(self)

    init(hosting presentation: any HostedPresentation, over window: UIView) {
        super.init(for: presentation, over: window)
        shade.frame = bounds
        shade.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        shade.backgroundColor = UIColor(white: 0, alpha: 0.2)
        shade.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(tappedOutside)))
        addSubview(shade)
        addSubview(panel)
    }

    required init?(coder: NSCoder) { nil }

    var sheet: UISheetPresentationController? { presentation as? UISheetPresentationController }

    /// Takes the presented view in.
    override func show(_ content: UIView) {
        panel.content = content
        content.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        content.translatesAutoresizingMaskIntoConstraints = true
        panel.clip.addSubview(content)
        if presentation?.isDragged == true { panel.addGestureRecognizer(drag.pan) }
        place()
    }

    /// Leaves the presented view to an animator of the program, which finds it in the container and may put it anywhere.
    func giveToAnimator() {
        guard let content = panel.content, let presentation else { return }
        panel.isHidden = true
        addSubview(content)
        content.frame = presentation.frameOfPresentedViewInContainerView
    }

    /// Takes the presented view back from an animator that is done, unless it went elsewhere meanwhile.
    ///
    /// QUIRK: after a program's animator the presented view follows the presentation, a new detent for example, as one
    /// that came without an animator does; observed on Mac Catalyst 27.0, pinned by runSheetAnimatorTests.
    func takeFromAnimator() {
        guard let content = panel.content, panel.isHidden, content.isDescendant(of: self) else { return }
        panel.clip.addSubview(content)
        panel.isHidden = false
        place()
    }

    /// Slides the sheet in from the bottom, or fades the popover in, with the shade.
    func enter() {
        guard UIView.areAnimationsEnabled, window != nil, !panel.isHidden else { return }
        let dims = shade.alpha
        UIView.performWithoutAnimation {
            shade.alpha = 0
            if sheet == nil { panel.alpha = 0 }
        }
        if sheet != nil { panel.slideIn(from: CGPoint(x: 0, y: bounds.maxY - panel.frame.minY)) }
        UIView.animate(withDuration: UIView.slideDuration, delay: 0, options: .allowUserInteraction, animations: { [self] in
            shade.alpha = dims
            panel.alpha = 1
        }, completion: nil)
    }

    /// Shows a picture of the sheet or popover going, while it is gone already.
    func leave() {
        guard UIView.areAnimationsEnabled, let window, !panel.isHidden, let picture = panel.snapshotView(afterScreenUpdates: false) else { return }
        let holder = UIView(frame: bounds), shadow = UIView(frame: bounds), slides = sheet != nil, distance = bounds.maxY - panel.frame.minY
        UIView.performWithoutAnimation {
            holder.isUserInteractionEnabled = false
            shadow.backgroundColor = shade.backgroundColor
            shadow.alpha = shade.alpha
            picture.frame = panel.frame
            holder.addSubview(shadow)
            holder.addSubview(picture)
            window.insertSubview(holder, aboveSubview: self)
        }
        UIView.animate(withDuration: UIView.slideDuration) {
            shadow.alpha = 0
            if slides { picture.frame.origin.y += distance } else { picture.alpha = 0 }
        } completion: { _ in holder.removeFromSuperview() }
    }

    override func safeAreaInsetsDidChange() {
        super.safeAreaInsetsDidChange()
        setNeedsLayout()
    }

    /// Puts the panel where the presentation says, and the content in it.
    override func place() {
        guard let presentation, !drag.isMoving else { return }
        let frame = presentation.frameOfPresentedViewInContainerView
        if panel.frame != frame { panel.frame = frame }
        shade.isHidden = false
        shade.alpha = presentation.dims ? 1 : 0
        let inside = presentation.dress(panel)
        if let content = panel.content, content.superview === panel.clip, content.frame != inside { content.frame = inside }
    }

    /// What is not dimmed is touched as if nothing were over it.
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        guard let hit = super.hitTest(point, with: event) else { return nil }
        guard hit === self || hit === shade else { return hit }
        guard let presentation, presentation.dims else {
            // A popover hears the touch that dismisses it all the same.
            if let presentation = presentation as? UIPopoverPresentationController {
                return presentation.reachable.contains { $0.window === window && $0.point(inside: convert(point, to: $0), with: event) } ? nil : shade
            }
            return nil
        }
        return shade
    }

    @objc private func tappedOutside() { presentation?.askToDismiss() }
}

extension UIPresentationController {
    /// Dismisses the presentation as the user asked, unless the program does not want it: the delegate hears of it as
    /// Apple documents.
    @nonobjc func askToDismiss() {
        guard container is PresentationHost, !presentedViewController.isBeingDismissed else { return }
        let popover = self as? UIPopoverPresentationController
        guard !presentedViewController.isModalInPresentation, delegate?.presentationControllerShouldDismiss?(self) ?? true,
              popover?.mayGo ?? true else {
            delegate?.presentationControllerDidAttempt?(toDismiss: self)
            return
        }
        delegate?.presentationControllerWillDismiss?(self)
        presentingViewController.dismiss(animated: true, completion: nil)
        delegate?.presentationControllerDidDismiss?(self)
        popover?.didGo()
    }

    /// Shows a change of the presentation, when it is on screen: with the changes around it when they are animated.
    @nonobjc func hostChanged() {
        guard let host = container as? PresentationHost else { return }
        host.setNeedsLayout()
        if UIView.inheritedAnimationDuration > 0 { host.layoutIfNeeded() }
    }

    /// Makes the view the presentation happens in, in a window: a sheet's or popover's, one for a controller of the
    /// program's own, or the window itself.
    @nonobjc func makeContainer(in window: UIView) -> UIView {
        let made: UIView
        if let hosted = self as? any HostedPresentation {
            made = PresentationHost(hosting: hosted, over: window)
        } else if type(of: self) != UIPresentationController.self {
            made = PresentationContainer(for: self, over: window)
        } else {
            return window
        }
        window.addSubview(made)
        return made
    }

    /// Puts the presented view in the container.
    @nonobjc func showContent(_ content: UIView) {
        if let made = container as? PresentationContainer { return made.show(content) }
        content.frame = frameOfPresentedViewInContainerView
        content.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        container?.addSubview(content)
    }
}

/// A sheet or popover: its background, corners and shadow, with the content clipped to the corners.
final class PresentedPanel: UIView {
    /// The presented view, which is another's again after the presentation.
    weak var content: UIView?
    let clip = UIView()
    private let effect = UIVisualEffectView(effect: nil)
    private let grabber = UIView()
    private let arrow = CAShapeLayer()

    /// The size of a grabber and how far it is from the top; this implementation's.
    static let grabberSize = CGSize(width: 36, height: 5), grabberTop: CGFloat = 5

    override init(frame: CGRect) {
        super.init(frame: frame)
        clip.clipsToBounds = true
        addSubview(clip)
        clip.addSubview(effect)
        grabber.backgroundColor = .tertiaryLabel
        grabber.layer.cornerRadius = Self.grabberSize.height / 2
        grabber.isUserInteractionEnabled = false
        layer.shadowColor = CGColor(gray: 0, alpha: 1)
        layer.shadowOpacity = 0.15
        layer.shadowRadius = 20
        layer.shadowOffset = CGSize(width: 0, height: 4)
    }

    required init?(coder: NSCoder) { nil }

    /// Sets the background's effect and color, the corners' radius and which of them are round, and the grabber.
    func dress(body: CGRect, effect given: UIVisualEffect?, color: UIColor?, radius: CGFloat, corners: CACornerMask, grabber shows: Bool) {
        clip.frame = body
        clip.backgroundColor = color
        clip.layer.cornerRadius = radius
        clip.layer.maskedCorners = corners
        effect.frame = clip.bounds
        if effect.effect !== given { effect.effect = given }
        effect.isHidden = given == nil
        clip.sendSubview(toBack: effect)
        layer.shadowPath = CGPath(roundedRect: body, cornerWidth: min(radius, body.width / 2, body.height / 2), cornerHeight: min(radius, body.width / 2, body.height / 2), transform: nil)
        if shows {
            grabber.frame = CGRect(x: body.midX - Self.grabberSize.width / 2, y: body.minY + Self.grabberTop, width: Self.grabberSize.width, height: Self.grabberSize.height)
            addSubview(grabber)
        } else {
            grabber.removeFromSuperview()
        }
        arrow.removeFromSuperlayer()
    }

    /// Draws an arrow from a side of the body to its tip.
    func point(_ direction: PopoverPlacement.Arrow, to tip: CGPoint, color: UIColor) {
        let half = PopoverPlacement.arrowHalfWidth, length = PopoverPlacement.arrowLength, path = CGMutablePath()
        path.move(to: tip)
        switch direction {
        case .up, .down:
            let y = tip.y + (direction == .up ? length : -length)
            path.addLine(to: CGPoint(x: tip.x - half, y: y))
            path.addLine(to: CGPoint(x: tip.x + half, y: y))
        case .left, .right:
            let x = tip.x + (direction == .left ? length : -length)
            path.addLine(to: CGPoint(x: x, y: tip.y - half))
            path.addLine(to: CGPoint(x: x, y: tip.y + half))
        }
        path.closeSubpath()
        arrow.path = path
        arrow.fillColor = color.resolvedColor(with: traitCollection).cgColor
        layer.insertSublayer(arrow, at: 0)
    }
}

/// Moves a sheet with a finger between the heights it rests at, or away.
final class SheetDrag: NSObject, UIGestureRecognizerDelegate {
    private weak var host: PresentationHost?
    private var start: CGFloat = 0
    private(set) var isMoving = false
    private(set) lazy var pan: UIPanGestureRecognizer = {
        let pan = UIPanGestureRecognizer(target: self, action: #selector(moved(_:)))
        pan.delegate = self
        return pan
    }()

    init(_ host: PresentationHost) { self.host = host }

    @objc func moved(_ pan: UIPanGestureRecognizer) {
        guard let host, let sheet = host.sheet else { return }
        let geometry = sheet.geometry, active = sheet.activeDetents(geometry), heights = active.map(\.height)
        switch pan.state {
        case .began:
            guard !heights.isEmpty, !geometry.coversAll else { return }
            isMoving = true
            start = host.panel.frame.height
            follow(pan, geometry, heights)
        case .changed where isMoving: follow(pan, geometry, heights)
        case .ended where isMoving, .cancelled where isMoving:
            isMoving = false
            let speed = pan.state == .ended ? pan.velocity(in: host).y : 0
            let height = start - (pan.state == .ended ? pan.translation(in: host).y : 0)
            if let index = SheetGeometry.resting(at: height, speed: speed, among: heights) {
                let chosen = active[index].detent.identifier, changed = chosen != sheet.current(geometry).detent?.identifier
                if changed { sheet.selected = chosen }
                UIView.animate(withDuration: UIView.slideDuration) { host.place() }
                if changed { sheet.sheetDelegate?.sheetPresentationControllerDidChangeSelectedDetentIdentifier?(sheet) }
            } else {
                sheet.askToDismiss()
                // It was not to be dismissed.
                if host.superview != nil { UIView.animate(withDuration: UIView.slideDuration) { host.place() } }
            }
        default: break
        }
    }

    /// The sheet grows with the finger up to its largest height; below its least one it goes down as it is.
    private func follow(_ pan: UIPanGestureRecognizer, _ geometry: SheetGeometry, _ heights: [CGFloat]) {
        guard let host, let sheet = host.sheet else { return }
        let height = start - pan.translation(in: host).y, least = heights.min() ?? 0, most = heights.max() ?? 0
        var frame = sheet.frame(geometry, height: min(max(height, least), most))
        frame.origin.y += max(0, least - height)
        host.panel.frame = frame
        host.panel.content?.frame = sheet.dress(host.panel)
    }

    /// A finger on something that scrolls or is used itself does that.
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        var view = touch.view
        while let current = view, current !== gestureRecognizer.view {
            if current is UIScrollView || current is UIControl { return false }
            view = current.superview
        }
        return true
    }

    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        let moved = pan.translation(in: host)
        return abs(moved.y) >= abs(moved.x)
    }
}

// MARK: Sheets

/// What a custom detent's block is told.
final class DetentContext: NSObject, UISheetPresentationControllerDetentResolutionContext {
    let maximumDetentValue: CGFloat
    let containerTraitCollection: UITraitCollection

    init(maximum: CGFloat, traits: UITraitCollection) { (maximumDetentValue, containerTraitCollection) = (maximum, traits) }
}

extension UISheetPresentationController: HostedPresentation {
    /// Where the sheet goes in its container; nothing before it has one.
    @objc public override var frameOfPresentedViewInContainerView: CGRect {
        guard container != nil else { return .zero }
        let geometry = geometry
        return frame(geometry, height: current(geometry).height)
    }

    @nonobjc var sheetDelegate: (any UISheetPresentationControllerDelegate)? { delegate as? any UISheetPresentationControllerDelegate }

    @nonobjc var geometry: SheetGeometry {
        let size = container?.bounds.size ?? .zero, around = container?.safeAreaInsets ?? .zero
        return SheetGeometry(container: size, top: around.top, bottom: around.bottom, preferred: presentedViewController.preferredContentSize,
                             isPage: presentationStyle == .pageSheet, compactWidth: BarSizes.isCompactWidth(size.width),
                             compactHeight: container?.traitCollection.verticalSizeClass == .compact, attachedInCompactHeight: edgeAttached,
                             widthFollows: widthFollows, hasSeveralHeights: detentList.count > 1)
    }

    /// The detents that count: one a block, or a compact height, makes inactive does not.
    @nonobjc func activeDetents(_ geometry: SheetGeometry) -> [(detent: UISheetPresentationController.Detent, height: CGFloat)] {
        let context = DetentContext(maximum: geometry.maximumHeight, traits: container?.traitCollection ?? presentedViewController.traitCollection)
        return detentList.compactMap {
            let height = $0.__resolvedValue(in: context)
            // What the program works out leaves out the safe area below, which the sheet covers.
            return height == .greatestFiniteMagnitude ? nil : ($0, min(height, geometry.maximumHeight) + geometry.largest.height - geometry.maximumHeight)
        }
    }

    /// The detent the sheet rests at and its height: the selected one, or the first; as large as can be with none.
    @nonobjc func current(_ geometry: SheetGeometry) -> (detent: UISheetPresentationController.Detent?, height: CGFloat) {
        let active = activeDetents(geometry)
        guard let now = active.first(where: { $0.detent.identifier == selected }) ?? active.first else { return (nil, geometry.largest.height) }
        return (now.detent, now.height)
    }

    @nonobjc func frame(_ geometry: SheetGeometry, height: CGFloat) -> CGRect {
        let rightToLeft = container?.effectiveUserInterfaceLayoutDirection == .rightToLeft
        return geometry.frame(height: height, side: SheetGeometry.Side(rawValue: placement) ?? .center, rightToLeft: rightToLeft)
    }

    /// Whether the sheet is higher than the largest one that leaves what is behind it alone.
    @nonobjc var dims: Bool {
        let geometry = geometry
        guard let undimmed, let last = activeDetents(geometry).first(where: { $0.detent.identifier == undimmed }) else { return true }
        return current(geometry).height > last.height
    }

    @nonobjc var reachable: [UIView] { [] }
    @nonobjc var isDragged: Bool { true }

    /// The radius of the corners unless one is given; this implementation's.
    @nonobjc private static var usualRadius: CGFloat { 13 }

    @nonobjc func dress(_ panel: PresentedPanel) -> CGRect {
        let geometry = geometry, body = panel.bounds
        let corners: CACornerMask = geometry.isAttached ? [.layerMinXMinYCorner, .layerMaxXMinYCorner]
            : [.layerMinXMinYCorner, .layerMaxXMinYCorner, .layerMinXMaxYCorner, .layerMaxXMaxYCorner]
        let radius = geometry.coversAll ? 0 : cornerRadius == .greatestFiniteMagnitude ? Self.usualRadius : max(0, cornerRadius)
        let effect = current(geometry).detent?.drawnEffect ?? drawnEffect
        panel.dress(body: body, effect: effect, color: nil, radius: radius, corners: corners, grabber: grabber && !geometry.coversAll)
        return CGRect(origin: .zero, size: body.size)
    }
}

// MARK: Popovers

extension UIPopoverPresentationController: HostedPresentation {
    /// Where the popover goes in its container, its arrow included.
    @objc public override var frameOfPresentedViewInContainerView: CGRect {
        guard container != nil else { return .zero }
        let place = place
        guard let arrow = place.arrow else { return place.frame }
        let length = PopoverPlacement.arrowLength
        switch arrow {
        case .up: return CGRect(x: place.frame.minX, y: place.frame.minY - length, width: place.frame.width, height: place.frame.height + length)
        case .down: return CGRect(x: place.frame.minX, y: place.frame.minY, width: place.frame.width, height: place.frame.height + length)
        case .left: return CGRect(x: place.frame.minX - length, y: place.frame.minY, width: place.frame.width + length, height: place.frame.height)
        case .right: return CGRect(x: place.frame.minX, y: place.frame.minY, width: place.frame.width + length, height: place.frame.height)
        }
    }

    /// What the popover points at, in its container; nil when the program gave nothing with a place.
    @nonobjc private var pointedAt: CGRect? {
        guard let container else { return nil }
        // An item comes before a view and its rectangle, whichever was set last.
        guard let item else { return source.map { container.convert(rect.isNull ? $0.bounds : rect, from: $0) } }
        guard #available(iOS 17.0, macCatalyst 17.0, *) else { return (item as? UIView).map { container.convert($0.bounds, from: $0) } }
        let frame = item.__frame(in: container)
        return frame.isNull || frame == .zero ? nil : frame
    }

    /// Where the popover is placed. One that points at nothing is in the middle.
    @nonobjc fileprivate var place: PopoverPlacement {
        guard let container else { return PopoverPlacement(frame: .zero, arrow: nil, tip: .zero) }
        let around = container.safeAreaInsets, least: CGFloat = 10
        let bounds = container.bounds.inside(UIEdgeInsets(top: max(around.top, margins.top, least), left: max(around.left, margins.left, least),
                                                          bottom: max(around.bottom, margins.bottom, least), right: max(around.right, margins.right, least)))
        var size = presentedViewController.preferredContentSize
        if size.width <= 0 { size.width = PopoverPlacement.standard.width }
        if size.height <= 0 { size.height = PopoverPlacement.standard.height }
        guard let source = pointedAt else {
            return PopoverPlacement.beside(CGRect(x: bounds.midX, y: bounds.midY, width: 0, height: 0), size: size, permitted: 0, in: bounds, overlaps: true)
        }
        return PopoverPlacement.beside(source, size: size, permitted: permitted.rawValue, in: bounds, overlaps: overlaps)
    }

    /// Which way the arrow points on screen.
    @nonobjc var shownArrow: UIPopoverArrowDirection {
        guard container is PresentationHost, let arrow = place.arrow else { return .unknown }
        return UIPopoverArrowDirection(rawValue: arrow.rawValue)
    }

    @nonobjc var dims: Bool { false }
    @nonobjc var reachable: [UIView] { passthrough ?? [] }
    @nonobjc var isDragged: Bool { false }

    @nonobjc func dress(_ panel: PresentedPanel) -> CGRect {
        let place = place, origin = panel.frame.origin, body = place.frame.offsetBy(dx: -origin.x, dy: -origin.y)
        let color = background ?? presentedViewController.viewIfLoaded?.backgroundColor ?? .systemBackground
        panel.dress(body: body, effect: drawnEffect, color: color, radius: PopoverPlacement.cornerRadius,
                    corners: [.layerMinXMinYCorner, .layerMaxXMinYCorner, .layerMinXMaxYCorner, .layerMaxXMaxYCorner], grabber: false)
        if let arrow = place.arrow { panel.point(arrow, to: CGPoint(x: place.tip.x - origin.x, y: place.tip.y - origin.y), color: color) }
        return CGRect(origin: .zero, size: body.size)
    }
}

extension UIPopoverPresentationController {
    @nonobjc private var popoverDelegate: (any UIPopoverPresentationControllerDelegate)? { delegate as? any UIPopoverPresentationControllerDelegate }

    /// Tells the delegate that the popover is about to be shown.
    @nonobjc func aboutToShow() { popoverDelegate?.prepareForPopoverPresentation?(self) }

    /// Whether the delegate, or the popover controller's, lets the user dismiss the popover.
    @nonobjc fileprivate var mayGo: Bool {
        if let owner { return owner.delegate?.popoverControllerShouldDismissPopover?(owner) ?? true }
        return popoverDelegate?.popoverPresentationControllerShouldDismissPopover?(self) ?? true
    }

    @nonobjc fileprivate func didGo() {
        if let owner { owner.delegate?.popoverControllerDidDismissPopover?(owner) }
        popoverDelegate?.popoverPresentationControllerDidDismissPopover?(self)
    }
}
