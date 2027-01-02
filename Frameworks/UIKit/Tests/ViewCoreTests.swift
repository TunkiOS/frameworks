import Foundation
import UIKit
import QuartzCore

// Constraint layout, stack views, animation, timing parameters, tint, interactions and presentation,
// as the documentation describes them and as recorded on Mac Catalyst.

func runViewCoreTests() {
    testConstraintLayout()
    testVisualFormat()
    testStackView()
    testMarginsAndSafeArea()
    testFittingSize()
    testViewTintInheritance()
    testContentMode()
    testBlockAnimations()
    testTimingParameters()
    testPropertyAnimatorDefaults()
    testInteractions()
    testPresentationControllerDefaults()
    testShowViewController()
}

func testConstraintLayout() {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 300, height: 200))
    let child = UIView()
    child.translatesAutoresizingMaskIntoConstraints = false
    root.addSubview(child)
    let constraints = [
        child.leadingAnchor.constraint(equalTo: root.leadingAnchor, constant: 10),
        child.topAnchor.constraint(equalTo: root.topAnchor, constant: 20),
        child.widthAnchor.constraint(equalTo: root.widthAnchor, multiplier: 0.5),
        child.heightAnchor.constraint(equalToConstant: 40),
    ]
    check(constraints.allSatisfy { !$0.isActive }, "anchors make inactive constraints")
    NSLayoutConstraint.activate(constraints)
    check(constraints.allSatisfy { $0.isActive }, "activation activates them")
    check(root.constraints.count == 3 && child.constraints.count == 1, "they are installed on the closest common ancestor; a constant on its own item")
    check(constraints[0].firstItem === child && constraints[0].secondItem === root, "the items")
    check(constraints[0].firstAttribute == .leading && constraints[0].relation == .equal, "the attribute and relation")
    check(constraints[3].secondItem == nil && constraints[3].secondAttribute == .notAnAttribute, "a constant has no second item")
    check(constraints[0].priority == .required, "required by default")
    root.layoutIfNeeded()
    check(child.frame == CGRect(x: 10, y: 20, width: 150, height: 40), "layout places the child")
    constraints[0].constant = 30
    root.layoutIfNeeded()
    check(child.frame.origin.x == 30, "a new constant moves it")
    root.bounds.size.width = 400
    root.layoutIfNeeded()
    check(child.frame.width == 200, "a proportional width follows the superview")
    NSLayoutConstraint.deactivate([constraints[0]])
    check(!constraints[0].isActive && root.constraints.count == 2, "deactivation uninstalls")

    let factory = NSLayoutConstraint(item: child, attribute: .centerX, relatedBy: .greaterThanOrEqual,
                                     toItem: root, attribute: .centerX, multiplier: 1, constant: 5)
    check(factory.firstAttribute == .centerX && factory.relation == .greaterThanOrEqual && factory.constant == 5, "the item factory")

    // Lower priorities give way.
    let weak = child.widthAnchor.constraint(equalToConstant: 10)
    weak.priority = .defaultLow
    weak.isActive = true
    root.layoutIfNeeded()
    check(child.frame.width == 200, "a low priority constraint gives way to a required one")

    // Intrinsic sizes, hugging and compression.
    check(UIView().intrinsicContentSize == CGSize(width: UIView.noIntrinsicMetric, height: UIView.noIntrinsicMetric), "no intrinsic size by default")
    check(UIView().contentHuggingPriority(for: .horizontal) == .defaultLow, "default hugging")
    check(UIView().contentCompressionResistancePriority(for: .vertical) == .defaultHigh, "default compression resistance")
    let guide = UILayoutGuide()
    root.addLayoutGuide(guide)
    check(guide.owningView === root && root.layoutGuides.count == 1, "a guide belongs to its view")
    NSLayoutConstraint.activate([
        guide.leadingAnchor.constraint(equalTo: root.leadingAnchor, constant: 5),
        guide.trailingAnchor.constraint(equalTo: root.trailingAnchor, constant: -5),
        guide.topAnchor.constraint(equalTo: root.topAnchor),
        guide.heightAnchor.constraint(equalToConstant: 7),
    ])
    root.layoutIfNeeded()
    check(guide.layoutFrame == CGRect(x: 5, y: 0, width: 390, height: 7), "a guide's frame is solved")
}

func testVisualFormat() {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 200, height: 100))
    let a = UIView(), b = UIView()
    for v in [a, b] { v.translatesAutoresizingMaskIntoConstraints = false; root.addSubview(v) }
    let views = ["a": a, "b": b]
    let horizontal = NSLayoutConstraint.constraints(withVisualFormat: "H:|-10-[a(50)]-[b]-10-|", options: [], metrics: nil, views: views)
    let vertical = NSLayoutConstraint.constraints(withVisualFormat: "V:|[a(20)]", options: [], metrics: nil, views: views)
    let vertical2 = NSLayoutConstraint.constraints(withVisualFormat: "V:|[b(==a)]", options: [], metrics: nil, views: views)
    check(horizontal.count == 4, "one constraint per relation in the format")
    NSLayoutConstraint.activate(horizontal + vertical + vertical2)
    root.layoutIfNeeded()
    check(a.frame == CGRect(x: 10, y: 0, width: 50, height: 20), "the first view")
    check(b.frame == CGRect(x: 68, y: 0, width: 122, height: 20), "the standard spacing is 8")
}

func testStackView() {
    let stack = UIStackView(frame: CGRect(x: 0, y: 0, width: 300, height: 50))
    check(stack.axis == .horizontal && stack.distribution == .fill && stack.alignment == .fill && stack.spacing == 0, "defaults")
    let views = (0..<3).map { _ in UIView() }
    for v in views { stack.addArrangedSubview(v) }
    check(stack.arrangedSubviews == views && stack.subviews == views, "arranged views are subviews")
    check(!views[0].translatesAutoresizingMaskIntoConstraints, "arranging turns off autoresizing constraints")
    stack.distribution = .fillEqually
    stack.spacing = 15
    stack.layoutIfNeeded()
    check(views.map(\.frame) == [CGRect(x: 0, y: 0, width: 90, height: 50), CGRect(x: 105, y: 0, width: 90, height: 50),
                                 CGRect(x: 210, y: 0, width: 90, height: 50)], "fill equally with spacing")
    views[1].isHidden = true
    stack.layoutIfNeeded()
    // Frames snap to the main screen's pixel grid: half points at scale 2, thirds at scale 3.
    let scale = UIScreen.main.scale
    func on(_ value: CGFloat, _ expected: CGFloat) -> Bool { abs(value - (expected * scale).rounded() / scale) < 1e-9 }
    check(on(views[0].frame.width, 142.5) && on(views[2].frame.width, 142.5) && on(views[2].frame.minX, 157.5)
          && views[1].frame.width == 0, "a hidden view takes no room")
    stack.removeArrangedSubview(views[2])
    check(stack.arrangedSubviews.count == 2 && views[2].superview === stack, "removing from the arrangement keeps the subview")
    views[0].removeFromSuperview()
    check(stack.arrangedSubviews == [views[1]], "removing the subview removes it from the arrangement")
    stack.setCustomSpacing(4, after: views[1])
    check(stack.customSpacing(after: views[1]) == 4, "custom spacing")
    check(stack.customSpacing(after: views[2]) == UIStackView.spacingUseDefault, "no custom spacing by default")
}

func testMarginsAndSafeArea() {
    let view = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    check(UIEdgeInsetsEqualToEdgeInsets(view.layoutMargins, UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8)), "margins of 8 by default")
    check(UIEdgeInsetsEqualToEdgeInsets(view.safeAreaInsets, .zero), "no safe area insets alone")
    view.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 1, leading: 2, bottom: 3, trailing: 4)
    check(UIEdgeInsetsEqualToEdgeInsets(view.layoutMargins, UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4)), "directional margins left to right")
    view.layoutIfNeeded()
    check(view.layoutMarginsGuide.layoutFrame == CGRect(x: 2, y: 1, width: 94, height: 96), "the margins guide")
    check(view.safeAreaLayoutGuide.layoutFrame == view.bounds, "the safe area guide")

    let controller = UIViewController()
    controller.view.frame = CGRect(x: 0, y: 0, width: 100, height: 100)
    let inner = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 50))
    controller.view.addSubview(inner)
    controller.additionalSafeAreaInsets = UIEdgeInsets(top: 20, left: 0, bottom: 10, right: 0)
    check(controller.view.safeAreaInsets.top == 20 && controller.view.safeAreaInsets.bottom == 10, "a controller's additional insets")
    check(inner.safeAreaInsets.top == 20 && inner.safeAreaInsets.bottom == 0, "subviews inherit only where they overlap")
}

func testFittingSize() {
    let view = UIView()
    check(view.systemLayoutSizeFitting(UIView.layoutFittingCompressedSize) == .zero, "a view without constraints fits in its size")
    let box = UIView()
    let child = UIView()
    child.translatesAutoresizingMaskIntoConstraints = false
    box.addSubview(child)
    NSLayoutConstraint.activate([
        child.leadingAnchor.constraint(equalTo: box.leadingAnchor, constant: 3),
        child.trailingAnchor.constraint(equalTo: box.trailingAnchor, constant: -3),
        child.topAnchor.constraint(equalTo: box.topAnchor, constant: 2),
        child.bottomAnchor.constraint(equalTo: box.bottomAnchor, constant: -2),
        child.widthAnchor.constraint(equalToConstant: 30),
        child.heightAnchor.constraint(equalToConstant: 10),
    ])
    check(box.systemLayoutSizeFitting(UIView.layoutFittingCompressedSize) == CGSize(width: 36, height: 14), "the compressed fitting size")
    let sized = UIView(frame: CGRect(x: 0, y: 0, width: 12, height: 9))
    check(sized.sizeThatFits(CGSize(width: 5, height: 5)) == CGSize(width: 12, height: 9), "a plain view fits in its own size")
}

func testViewTintInheritance() {
    let parent = UIView(), child = UIView()
    parent.addSubview(child)
    var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
    child.tintColor.getRed(&r, green: &g, blue: &b, alpha: &a)
    check(r == 0 && abs(g - 0x88 / 255.0) < 1e-6 && b == 1 && a == 1, "the system blue by default")
    parent.tintColor = .red
    check(child.tintColor == .red, "a tint is inherited")
    check(child.tintAdjustmentMode == .normal, "normal adjustment when none is set")
    parent.tintAdjustmentMode = .dimmed
    check(child.tintAdjustmentMode == .dimmed && child.tintColor != .red, "a dimmed tint is a desaturated color")
    child.tintColor = nil
    parent.tintColor = nil
    parent.tintAdjustmentMode = .automatic
    child.tintColor.getRed(&r, green: &g, blue: &b, alpha: &a)
    check(b == 1, "setting nil goes back to inheriting")
}

func testContentMode() {
    let view = UIView()
    check(view.contentMode == .scaleToFill, "scale to fill by default")
    view.contentMode = .redraw
    check(view.layer.needsDisplayOnBoundsChange, "redraw marks the layer for display on resize")
    view.contentMode = .topLeft
    check(view.layer.contentsGravity == .bottomLeft || view.layer.contentsGravity == .topLeft, "a gravity for the corner")
    check(!view.isMultipleTouchEnabled && !view.isExclusiveTouch, "single touch, not exclusive, by default")
}

func testBlockAnimations() {
    let view = UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 10))
    check(UIView.areAnimationsEnabled, "animations enabled by default")
    UIView.animate(withDuration: 0.5, delay: 0.25, options: [.curveEaseIn]) {
        view.alpha = 0.5
        view.center = CGPoint(x: 100, y: 100)
        check(UIView.inheritedAnimationDuration == 0.5, "the duration inside the block")
    }
    check(view.alpha == 0.5 && view.center == CGPoint(x: 100, y: 100), "the model changes at once")
    let keys = Set(view.layer.animationKeys() ?? [])
    check(keys.contains("opacity") && keys.contains("position"), "each change adds an animation")
    if let animation = view.layer.animation(forKey: "opacity") as? CABasicAnimation {
        check(animation.duration == 0.5, "the animation's duration")
        check(animation.fillMode == .both, "a delayed animation fills both ways")
        check((animation.fromValue as? NSNumber)?.doubleValue == 1, "it starts from the old value")
    } else {
        check(false, "a basic animation for opacity")
    }
    check(UIView.inheritedAnimationDuration == 0, "no duration outside an animation")

    let still = UIView()
    UIView.performWithoutAnimation {
        UIView.animate(withDuration: 1) { still.alpha = 0.2 }
    }
    check(still.layer.animationKeys() == nil, "performWithoutAnimation suppresses animations")

    let sprung = UIView()
    UIView.animate(withDuration: 1, delay: 0, usingSpringWithDamping: 0.5, initialSpringVelocity: 0, options: []) {
        sprung.alpha = 0
    }
    check(sprung.layer.animation(forKey: "opacity") is CASpringAnimation, "a spring animation")

    let keyed = UIView()
    UIView.animateKeyframes(withDuration: 2, delay: 0, options: []) {
        UIView.addKeyframe(withRelativeStartTime: 0, relativeDuration: 0.5) { keyed.alpha = 0.5 }
        UIView.addKeyframe(withRelativeStartTime: 0.5, relativeDuration: 0.5) { keyed.alpha = 0 }
    }
    check(keyed.alpha == 0, "keyframes leave the last value")
    check(keyed.layer.animation(forKey: "opacity") is CAKeyframeAnimation, "a keyframe animation")

    var finished: Bool?
    UIView.animate(withDuration: 0.01, animations: { view.alpha = 1 }) { finished = $0 }
    RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.2))
    check(finished == false, "the completion of a view outside a window reports not finished")
}

func testTimingParameters() {
    let standard = UICubicTimingParameters()
    check(standard.timingCurveType == .builtin, "built-in parameters by default")
    check(standard.animationCurve.rawValue == 5, "init reports curve 5")
    let custom = UICubicTimingParameters(controlPoint1: CGPoint(x: 0.1, y: 0.2), controlPoint2: CGPoint(x: 0.3, y: 0.4))
    check(custom.animationCurve.rawValue == 6 && custom.timingCurveType == .cubic, "control points report curve 6 and a cubic type")
    check(custom.controlPoint1 == CGPoint(x: 0.1, y: 0.2) && custom.controlPoint2 == CGPoint(x: 0.3, y: 0.4), "the control points")
    let easeIn = UICubicTimingParameters(animationCurve: .easeIn)
    check(easeIn.animationCurve == .easeIn && easeIn.controlPoint1 == CGPoint(x: 0.42, y: 0), "a named curve's points")
    let spring = UISpringTimingParameters(dampingRatio: 0.5)
    check(spring.timingCurveType == .spring && spring.initialVelocity == .zero, "spring parameters")
    let copy = custom.copy() as? UICubicTimingParameters
    check(copy?.controlPoint2 == custom.controlPoint2, "a copy keeps the curve")
}

func testPropertyAnimatorDefaults() {
    let view = UIView()
    let animator = UIViewPropertyAnimator(duration: 0, curve: .linear) { view.alpha = 0 }
    check(animator.duration == 0.2, "a zero duration becomes 0.2")
    check(animator.state == .inactive && !animator.isRunning && animator.fractionComplete == 0, "inactive at first")
    check(animator.isInterruptible && animator.isUserInteractionEnabled && !animator.isReversed, "flags")
    check(view.alpha == 1, "animations wait for start")
    animator.fractionComplete = 0.5
    check(animator.state == .active && abs((view.layer.presentation() ?? view.layer).opacity - 0.5) < 1e-6, "scrubbing shows the fraction")
    var position: UIViewAnimatingPosition?
    animator.addCompletion { position = $0 }
    animator.stopAnimation(false)
    check(animator.state == .stopped, "stopping without finishing")
    animator.finishAnimation(at: .end)
    check(position == .end && view.alpha == 0 && animator.state == .inactive, "finishing at the end")

    let sprung = UIViewPropertyAnimator(duration: 3, timingParameters: UISpringTimingParameters(mass: 1, stiffness: 100, damping: 10, initialVelocity: .zero))
    check(sprung.duration != 3 && sprung.duration > 0, "a spring with its own constants runs for its settling time")
}

final class RecordingInteraction: NSObject, UIInteraction {
    weak var view: UIView?
    var log: [String] = []
    func willMove(to view: UIView?) { log.append("will \(view == nil ? "nil" : "view")") }
    func didMove(to view: UIView?) { self.view = view; log.append("did \(view == nil ? "nil" : "view")") }
}

func testInteractions() {
    let a = UIView(), b = UIView()
    let interaction = RecordingInteraction()
    check(a.interactions.isEmpty, "no interactions at first")
    a.addInteraction(interaction)
    check(a.interactions.count == 1 && interaction.view === a, "adding attaches")
    b.addInteraction(interaction)
    check(a.interactions.isEmpty && b.interactions.count == 1, "adding to another view moves it")
    b.removeInteraction(interaction)
    check(interaction.view == nil, "removing detaches")
    check(interaction.log == ["will view", "did view", "will nil", "did nil", "will view", "did view", "will nil", "did nil"],
          "the move callbacks")
}

func testPresentationControllerDefaults() {
    let controller = UIViewController()
    let presentation = controller.presentationController
    check(presentation != nil && presentation === controller.presentationController, "made once, when asked")
    check(presentation?.presentedViewController === controller, "it presents the controller")
    check(presentation?.presentationStyle == .formSheet, "automatic resolves to a form sheet")
    check(controller.activePresentationController == nil, "not active before a presentation")
    check(presentation?.shouldPresentInFullscreen == true && presentation?.shouldRemovePresentersView == false, "defaults")
    check(controller.modalTransitionStyle == .coverVertical, "cover vertical by default")
    check(controller.preferredContentSize == .zero, "no preferred size")
    check(controller.shouldAutomaticallyForwardAppearanceMethods, "appearance is forwarded")
}

final class ShowingParent: UIViewController {
    var shown: [UIViewController] = []
    override init(nibName: String?, bundle: Bundle?) { super.init(nibName: nibName, bundle: bundle) }
    required init?(coder: NSCoder) { fatalError("archives are not read") }
    override func show(_ vc: UIViewController, sender: Any?) { shown.append(vc) }
}

func testShowViewController() {
    let parent = ShowingParent()
    let child = UIViewController()
    parent.addChild(child)
    child.didMove(toParent: parent)
    let action = #selector(UIViewController.show(_:sender:))
    check(child.targetViewController(forAction: action, sender: nil) === parent, "the target is the first ancestor that overrides the action")
    check(parent.targetViewController(forAction: action, sender: nil) === parent, "an overriding controller is its own target")
    let next = UIViewController()
    child.show(next, sender: nil)
    check(parent.shown.count == 1 && parent.shown[0] === next, "show goes to the target")
    let alone = UIViewController()
    check(alone.targetViewController(forAction: action, sender: nil) == nil, "no target without an override")
    check(alone.targetViewController(forAction: #selector(UIViewController.showDetailViewController(_:sender:)), sender: nil) == nil,
          "no detail target either")
}
