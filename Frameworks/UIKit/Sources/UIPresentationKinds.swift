import Foundation
import CoreGraphics
import ObjectiveC
import UIKitPrivate

// The kinds of presentation: popovers, sheets and their detents, the
// system's transitions, percent-driven interactive transitions, the old
// popover controller and its segue, and a presentation controller's answers
// as a content container. What sheets and popovers are told is shown by the
// views in PresentationHosting.swift.

@objc @implementation
extension UIPopoverPresentationController {
    @nonobjc final var permitted = UIPopoverArrowDirection.any
    @nonobjc final var source: UIView?
    @nonobjc final var rect = CGRect.null
    @nonobjc final var overlaps = false
    @nonobjc final var item: (any UIPopoverPresentationControllerSourceItem)?
    @nonobjc final var passthrough: [UIView]?
    @nonobjc final var background: UIColor?
    @nonobjc final var margins = UIEdgeInsets.zero
    @nonobjc final var backgroundClass: (any UIPopoverBackgroundViewMethods.Type)?
    /// The popover controller that shows the popover, whose delegate hears of it.
    @nonobjc final weak var owner: UIPopoverController?
    @nonobjc final var adaptiveSheet: UISheetPresentationController?

    /// Raises: a popover presents a controller, which `init` has not got.
    /// QUIRK: the exception is NSGenericException, unlike a plain presentation controller's; observed on Mac Catalyst
    /// 27.0, pinned by runMadeRaiseTests.
    @objc override init() {
        raiseForInit("UIPopoverPresentationController", .genericException, use: "initWithPresentedViewController:presentingViewController:")
        super.init()
    }

    @objc(initWithPresentedViewController:presentingViewController:)
    override init(presentedViewController: UIViewController, presenting presentingViewController: UIViewController?) {
        super.init(presentedViewController: presentedViewController, presenting: presentingViewController)
    }

    @objc var permittedArrowDirections: UIPopoverArrowDirection {
        get { permitted }
        set { permitted = newValue; hostChanged() }
    }
    @objc var sourceView: UIView? {
        get { source }
        set { source = newValue; hostChanged() }
    }
    @objc var sourceRect: CGRect {
        get { rect }
        set { rect = newValue; hostChanged() }
    }
    @objc var canOverlapSourceViewRect: Bool {
        get { overlaps }
        set { overlaps = newValue; hostChanged() }
    }
    /// What the popover points at, before a source view.
    ///
    /// QUIRK: this and `barButtonItem` are one value: a bar button item set as either is both, a view set here leaves no
    /// bar button item, and nil for either empties both, while `sourceView` is kept apart; observed on Mac Catalyst 27.0,
    /// pinned by runPopoverSourceTests.
    @objc var sourceItem: (any UIPopoverPresentationControllerSourceItem)? {
        get { item }
        set { item = newValue; hostChanged() }
    }
    @objc var barButtonItem: UIBarButtonItem? {
        get { item as? UIBarButtonItem }
        set { item = newValue; hostChanged() }
    }
    /// Where the arrow points while the popover is up; unknown otherwise, or when it has no arrow.
    @objc var arrowDirection: UIPopoverArrowDirection { shownArrow }
    @objc var passthroughViews: [UIView]? {
        get { passthrough }
        set { passthrough = newValue }
    }
    @objc var backgroundColor: UIColor? {
        get { background }
        set { background = newValue?.copy() as? UIColor; hostChanged() }
    }
    @objc var popoverLayoutMargins: UIEdgeInsets {
        get { margins }
        set { margins = newValue; hostChanged() }
    }
    @objc var popoverBackgroundViewClass: (any UIPopoverBackgroundViewMethods.Type)? {
        get { backgroundClass }
        set { backgroundClass = newValue; hostChanged() }
    }

    /// QUIRK: the sheet a popover adapts to is a form sheet, made the first time it is asked for; observed on
    /// Mac Catalyst 27.0, pinned by testPresentationKinds.
    @objc var adaptiveSheetPresentationController: UISheetPresentationController {
        if let adaptiveSheet { return adaptiveSheet }
        let sheet = UISheetPresentationController(presentedViewController: presentedViewController, presenting: nil)
        sheet.loosen()
        adaptiveSheet = sheet
        return sheet
    }
}

extension UIPopoverPresentationController {
    /// The style a popover adapts to when space is short, unless its delegate has another: a form sheet.
    @objc public override var adaptivePresentationStyle: UIModalPresentationStyle { .formSheet }
}

/// What a detent is: medium, large, or worked out by a block.
enum DetentKind {
    case medium
    case large
    case custom((any UISheetPresentationControllerDetentResolutionContext) -> CGFloat)
}

@objc @implementation
extension UISheetPresentationController.Detent {
    @nonobjc final var kind = DetentKind.large
    @nonobjc final var name = UISheetPresentationController.Detent.Identifier.large
    /// The effect behind a sheet at the detent.
    @nonobjc final var drawnEffect: UIVisualEffect?

    /// QUIRK: nil by default, and the same effect as was set; observed through key-value coding on Mac Catalyst 27.0, pinned
    /// by runSheetTests.
    @available(iOS 26.1, *)
    @objc var backgroundEffect: UIVisualEffect? {
        get { drawnEffect }
        set { drawnEffect = newValue }
    }

    @objc(mediumDetent) class func medium() -> Self {
        let detent = (self as NSObject.Type).init() as! Self
        detent.kind = .medium
        detent.name = .medium
        return detent
    }

    @objc(largeDetent) class func large() -> Self {
        let detent = (self as NSObject.Type).init() as! Self
        detent.kind = .large
        detent.name = .large
        return detent
    }

    /// QUIRK: with no identifier, the detent is named `com.apple.UIKit.dynamic.` and a new UUID; observed on Mac
    /// Catalyst 27.0, pinned by testPresentationKinds.
    @objc(customDetentWithIdentifier:resolver:)
    class func __customDetent(withIdentifier identifier: UISheetPresentationController.Detent.Identifier?,
                        resolver: @escaping (any UISheetPresentationControllerDetentResolutionContext) -> CGFloat) -> Self {
        let detent = (self as NSObject.Type).init() as! Self
        detent.kind = .custom(resolver)
        detent.name = identifier ?? .init(rawValue: "com.apple.UIKit.dynamic." + UUID().uuidString)
        return detent
    }

    @objc var identifier: UISheetPresentationController.Detent.Identifier { name }

    /// Large is the most a detent can be, and a custom detent what its block says.
    ///
    /// QUIRK: medium is 0.56 of the most, though it is documented as about half; it is inactive in a compact height. Observed
    /// on Mac Catalyst 27.0, pinned by runSheetTests.
    @objc(resolvedValueInContext:)
    func __resolvedValue(in context: any UISheetPresentationControllerDetentResolutionContext) -> CGFloat {
        switch kind {
        case .medium:
            return context.containerTraitCollection.verticalSizeClass == .compact ? .greatestFiniteMagnitude : context.maximumDetentValue * SheetGeometry.medium
        case .large: return context.maximumDetentValue
        case .custom(let resolver): return resolver(context)
        }
    }

    public override var description: String {
        let type: String
        switch kind {
        case .medium: type = "medium"
        case .large: type = "large"
        case .custom: type = "custom"
        }
        return "<UISheetPresentationControllerDetent: \(Unmanaged.passUnretained(self).toOpaque()): _type=\(type), _identifier=\(name.rawValue)>"
    }
}

@objc @implementation
extension UISheetPresentationController {
    @nonobjc final var source: UIView?
    @nonobjc final var placement = 0
    /// Whether the sheet has a page's size, where the program says so.
    @nonobjc final var pageSizing: Bool?
    @nonobjc final var edgeAttached = false
    @nonobjc final var widthFollows = false
    @nonobjc final var grabber = false
    @nonobjc final var cornerRadius = CGFloat.greatestFiniteMagnitude
    @nonobjc final var detentList: [UISheetPresentationController.Detent] = [.large()]
    @nonobjc final var selected: UISheetPresentationController.Detent.Identifier?
    @nonobjc final var undimmed: UISheetPresentationController.Detent.Identifier?
    @nonobjc final var scrollingExpands = true

    /// Raises, as the superclass's does.
    @objc override init() { super.init() }

    @objc(initWithPresentedViewController:presentingViewController:)
    override init(presentedViewController: UIViewController, presenting presentingViewController: UIViewController?) {
        super.init(presentedViewController: presentedViewController, presenting: presentingViewController)
    }

    @objc var sourceView: UIView? {
        get { source }
        set { source = newValue; hostChanged() }
    }
    @available(iOS 27.0, macCatalyst 27.0, tvOS 27.0, visionOS 27.0, *)
    @objc var preferredPlacement: UISheetPresentationController.Placement {
        get { UISheetPresentationController.Placement(rawValue: placement) ?? .automatic }
        set { placement = newValue.rawValue; hostChanged() }
    }
    /// Whether the sheet has the size of a page, and not that of a form or the one its content prefers.
    ///
    /// QUIRK: it alone decides the size, and is yes for a controller presented as a page sheet and no for any other until it
    /// is set; observed on Mac Catalyst 27.0, pinned by runSheetSizingTests.
    @objc var prefersPageSizing: Bool {
        get { pageSizing ?? (presentationStyle == .pageSheet) }
        set { pageSizing = newValue; hostChanged() }
    }
    @objc var prefersEdgeAttachedInCompactHeight: Bool {
        get { edgeAttached }
        set { edgeAttached = newValue; hostChanged() }
    }
    @objc var widthFollowsPreferredContentSizeWhenEdgeAttached: Bool {
        get { widthFollows }
        set { widthFollows = newValue; hostChanged() }
    }
    @objc var prefersGrabberVisible: Bool {
        get { grabber }
        set { grabber = newValue; hostChanged() }
    }
    /// QUIRK: the system's radius is the largest double until one is set; observed on Mac Catalyst 27.0, pinned
    /// by testPresentationKinds.
    @objc(preferredCornerRadius) var __preferredCornerRadius: CGFloat {
        get { cornerRadius }
        set { cornerRadius = newValue; hostChanged() }
    }

    /// An empty list is refused, as the system refuses it.
    @objc var detents: [UISheetPresentationController.Detent] {
        get { detentList }
        set {
            guard !newValue.isEmpty else {
                NSException(name: .invalidArgumentException, reason: "The detents of a sheet presentation controller must not be empty", userInfo: nil).raise()
                return
            }
            detentList = newValue
            hostChanged()
        }
    }

    /// Asks the custom detents for their heights again.
    @objc func invalidateDetents() { hostChanged() }

    @objc var selectedDetentIdentifier: UISheetPresentationController.Detent.Identifier? {
        get { selected }
        set { selected = newValue; hostChanged() }
    }
    @objc var largestUndimmedDetentIdentifier: UISheetPresentationController.Detent.Identifier? {
        get { undimmed }
        set { undimmed = newValue; hostChanged() }
    }
    @objc var prefersScrollingExpandsWhenScrolledToEdge: Bool {
        get { scrollingExpands }
        set { scrollingExpands = newValue }
    }

    @objc(animateChanges:) func animateChanges(_ changes: () -> Void) {
        guard container is PresentationHost else { return changes() }
        UIView.animate(withDuration: UIView.slideDuration) { changes() }
    }
}

/// What a system transition is.
enum SystemTransitionKind {
    case style(UIModalTransitionStyle)
    case zoom
}

@objc @implementation
extension UIViewController.Transition {
    @nonobjc final var kind = SystemTransitionKind.style(.coverVertical)
    @nonobjc final var zoomOptions: UIViewController.Transition.ZoomOptions?

    @nonobjc private final class func make(_ kind: SystemTransitionKind) -> Self {
        let transition = (self as NSObject.Type).init() as! Self
        transition.kind = kind
        return transition
    }

    /// A zoom; the source view is not asked for, as transitions here are not animated.
    @objc(zoomWithOptions:sourceViewProvider:)
    class func __zoom(with options: UIViewController.Transition.ZoomOptions?,
                      sourceViewProvider: @escaping (UIViewController.Transition.ZoomSourceViewProviderContext) -> UIView?) -> Self {
        let transition = make(.zoom)
        transition.zoomOptions = options
        return transition
    }

    @objc(zoomWithOptions:sourceBarButtonItemProvider:)
    class func __zoom(with options: UIViewController.Transition.ZoomOptions?,
                      sourceBarButtonItemProvider: @escaping (UIViewController.Transition.ZoomSourceViewProviderContext) -> UIBarButtonItem?) -> Self {
        let transition = make(.zoom)
        transition.zoomOptions = options
        return transition
    }

    @objc(coverVerticalTransition) class func __coverVertical() -> Self { make(.style(.coverVertical)) }
    @objc(flipHorizontalTransition) class func __flipHorizontal() -> Self { make(.style(.flipHorizontal)) }
    @objc(crossDissolveTransition) class func __crossDissolve() -> Self { make(.style(.crossDissolve)) }
    @objc(partialCurlTransition) class func __partialCurl() -> Self { make(.style(.partialCurl)) }
}

@objc @implementation
extension UIPercentDrivenInteractiveTransition {
    @nonobjc final var context: (any UIViewControllerContextTransitioning)?
    @nonobjc final var animatorDuration: CGFloat = 0
    @nonobjc final var fraction: CGFloat = 0
    @nonobjc final var speed: CGFloat = 1
    @nonobjc final var curve = UIView.AnimationCurve(rawValue: 7) ?? .easeInOut
    @nonobjc final var timing: (any UITimingCurveProvider)?
    @nonobjc final var interactiveStart = true
    /// Whether a change that was asked for, and has not started yet, is to be driven, and how that ended meanwhile.
    @nonobjc final var awaited = false
    @nonobjc final var early: Bool?

    @objc override init() { super.init() }

    /// Takes note that a change which is going to start has this interaction controller, if it is one of this class.
    @nonobjc static func awaitStart(_ interaction: (any UIViewControllerInteractiveTransitioning)?) {
        guard let driven = interaction as? UIPercentDrivenInteractiveTransition else { return }
        (driven.awaited, driven.early) = (true, nil)
    }

    @objc var duration: CGFloat { animatorDuration }
    @objc var percentComplete: CGFloat { fraction }

    @objc var completionSpeed: CGFloat {
        get { speed }
        set { speed = newValue }
    }

    /// QUIRK: the curve starts at 7, a value no named curve has; observed on Mac Catalyst 27.0, pinned by
    /// testPresentationKinds.
    @objc var completionCurve: UIView.AnimationCurve {
        get { curve }
        set { curve = newValue }
    }

    @objc var timingCurve: (any UITimingCurveProvider)? {
        get { timing }
        set { timing = newValue }
    }

    @objc var wantsInteractiveStart: Bool {
        get { interactiveStart }
        set { interactiveStart = newValue }
    }

    /// Starts driving the transition: the animator runs its animations, which are then moved by percentage, and go on, or
    /// back, once the interaction is finished or cancelled.
    ///
    /// QUIRK: one finished or cancelled between the call that asks for the change and its start has the change go on, or
    /// back, as soon as it starts; a percentage given by then is lost. Observed on Mac Catalyst 27.0, pinned by
    /// runInteractiveEndTests.
    @objc(startInteractiveTransition:)
    func startInteractiveTransition(_ transitionContext: any UIViewControllerContextTransitioning) {
        context = transitionContext
        fraction = 0
        let ends = early
        (awaited, early) = (false, nil)
        defer { if let ends { ends ? finish() : cancel() } }
        guard let animator = (transitionContext as? TransitionContext)?.animator else { return }
        animatorDuration = CGFloat(animator.transitionDuration(using: transitionContext))
        (transitionContext as? TransitionContext)?.hold { animator.animateTransition(using: transitionContext) }
    }

    @objc(pauseInteractiveTransition) func pause() { context?.pauseInteractiveTransition() }

    @objc(updateInteractiveTransition:) func update(_ percentComplete: CGFloat) {
        guard let context else { return }
        fraction = min(max(percentComplete, 0), 1)
        context.updateInteractiveTransition(fraction)
    }

    @objc(cancelInteractiveTransition) func cancel() {
        guard let context else { return early = awaited ? false : nil }
        fraction = 0
        (context as? TransitionContext)?.restSpeed = speed
        (context as? TransitionContext)?.restCurve = (0...3).contains(curve.rawValue) ? TimingCurve.named(curve.rawValue) : nil
        context.cancelInteractiveTransition()
        self.context = nil
    }

    @objc(finishInteractiveTransition) func finish() {
        guard let context else { return early = awaited ? true : nil }
        fraction = 1
        (context as? TransitionContext)?.restSpeed = speed
        (context as? TransitionContext)?.restCurve = (0...3).contains(curve.rawValue) ? TimingCurve.named(curve.rawValue) : nil
        context.finishInteractiveTransition()
        self.context = nil
    }
}

/// The exception a popover background view raises for a member its subclass must write.
private func popoverBackgroundRequires(_ selector: String) {
    NSException(name: .internalInconsistencyException,
                reason: "-[UIPopoverBackgroundView \(selector)] must be implemented by subclassers.", userInfo: nil).raise()
}

/// QUIRK: every arrow member raises NSInternalInconsistencyException until a subclass overrides it; observed on
/// Mac Catalyst 27.0, pinned by testPresentationKinds.
@objc @implementation
extension UIPopoverBackgroundView {
    @objc(initWithFrame:) override init(frame: CGRect) {
        super.init(frame: frame)
    }

    /// Reads the view's own values.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
    }

    @objc class func arrowBase() -> CGFloat {
        popoverBackgroundRequires("arrowBase")
        return 0
    }

    @objc class func contentViewInsets() -> UIEdgeInsets {
        popoverBackgroundRequires("contentViewInsets")
        return .zero
    }

    @objc class func arrowHeight() -> CGFloat {
        popoverBackgroundRequires("arrowHeight")
        return 0
    }

    @objc var arrowOffset: CGFloat {
        get {
            popoverBackgroundRequires("arrowOffset")
            return 0
        }
        set { popoverBackgroundRequires("setArrowOffset:") }
    }

    @objc var arrowDirection: UIPopoverArrowDirection {
        get {
            popoverBackgroundRequires("arrowDirection")
            return .unknown
        }
        set { popoverBackgroundRequires("setArrowDirection:") }
    }

    @objc class var wantsDefaultContentAppearance: Bool { true }
}

@objc @implementation
extension UIPopoverController {
    @nonobjc final var content: UIViewController
    @nonobjc final var sizeOfContent = CGSize.zero
    @nonobjc final var passthrough: [UIView]?
    @nonobjc final var background: UIColor?
    @nonobjc final var margins = UIEdgeInsets.zero
    @nonobjc final var backgroundClass: AnyClass?

    /// Raises: a popover shows a controller, which `init` has not got.
    @objc override init() {
        raiseForInit("UIPopoverController", .genericException, use: "initWithContentViewController:")
        content = UIViewController()
        super.init()
    }

    @objc(initWithContentViewController:) init(contentViewController viewController: UIViewController) {
        content = viewController
        super.init()
    }

    @objc weak var delegate: (any UIPopoverControllerDelegate)?

    @objc var contentViewController: UIViewController {
        get { content }
        set { setContentView(newValue, animated: false) }
    }

    /// Changes the controller shown; one already up is presented in its place.
    @objc(setContentViewController:animated:) func setContentView(_ viewController: UIViewController, animated: Bool) {
        let presenter = content.presentingViewController
        guard viewController !== content else { return }
        if let presenter {
            presenter.dismiss(animated: false, completion: nil)
            content = viewController
            showContent(from: presenter, animated: animated)
        } else {
            content = viewController
        }
    }

    @objc(popoverContentSize) var contentSize: CGSize {
        get { sizeOfContent }
        set { setContentSize(newValue, animated: false) }
    }

    @objc(setPopoverContentSize:animated:) func setContentSize(_ size: CGSize, animated: Bool) {
        sizeOfContent = size
        content.preferredContentSize = size
    }

    @objc(popoverVisible) var isVisible: Bool {
        @objc(isPopoverVisible) get { content.presentingViewController != nil }
    }

    @objc(popoverArrowDirection) var arrowDirection: UIPopoverArrowDirection { content.popoverPresentationController?.arrowDirection ?? .unknown }

    @objc var passthroughViews: [UIView]? {
        get { passthrough }
        set { passthrough = newValue }
    }

    @objc(presentPopoverFromRect:inView:permittedArrowDirections:animated:)
    func present(from rect: CGRect, in view: UIView, permittedArrowDirections arrowDirections: UIPopoverArrowDirection, animated: Bool) {
        guard let presenter = presenter(near: view) else { return }
        let popover = configure()
        popover?.sourceItem = nil
        popover?.sourceView = view
        popover?.sourceRect = rect
        popover?.permittedArrowDirections = arrowDirections
        showContent(from: presenter, animated: animated)
    }

    @objc(presentPopoverFromBarButtonItem:permittedArrowDirections:animated:)
    func present(from item: UIBarButtonItem, permittedArrowDirections arrowDirections: UIPopoverArrowDirection, animated: Bool) {
        guard let presenter = UIApplication.shared.keyWindowForPresenting?.rootViewController else { return }
        let popover = configure()
        popover?.barButtonItem = item
        popover?.permittedArrowDirections = arrowDirections
        showContent(from: presenter, animated: animated)
    }

    @objc(dismissPopoverAnimated:) func dismiss(animated: Bool) {
        guard let presenter = content.presentingViewController else { return }
        presenter.dismiss(animated: animated, completion: nil)
    }

    @objc var backgroundColor: UIColor? {
        get { background }
        set { background = newValue?.copy() as? UIColor }
    }

    @objc(popoverLayoutMargins) var layoutMargins: UIEdgeInsets {
        get { margins }
        set { margins = newValue }
    }

    @objc(popoverBackgroundViewClass) var backgroundViewClass: AnyClass? {
        get { backgroundClass }
        set { backgroundClass = newValue }
    }
}

extension UIPopoverController {
    /// Makes the content a popover presentation, with this popover's look.
    @nonobjc final func configure() -> UIPopoverPresentationController? {
        content.modalPresentationStyle = .popover
        if sizeOfContent != .zero { content.preferredContentSize = sizeOfContent }
        let popover = content.popoverPresentationController
        popover?.owner = self
        popover?.passthroughViews = passthrough
        popover?.backgroundColor = background
        popover?.popoverLayoutMargins = margins
        popover?.popoverBackgroundViewClass = backgroundClass as? any UIPopoverBackgroundViewMethods.Type
        return popover
    }

    @nonobjc final func showContent(from presenter: UIViewController, animated: Bool) {
        var top = presenter
        while let presented = top.presentedViewController, !presented.isBeingDismissed { top = presented }
        top.present(content, animated: animated, completion: nil)
    }

    /// The controller that presents the popover: the one whose view holds the view, else the window's root.
    @nonobjc final func presenter(near view: UIView) -> UIViewController? {
        var current: UIView? = view
        while let each = current {
            if let controller = each.next as? UIViewController, controller.viewIfLoaded === each { return controller }
            current = each.superview
        }
        return view.window?.rootViewController
    }
}

extension UIApplication {
    /// The key window, or the first window, that a popover with no view of its own is presented from.
    @nonobjc var keyWindowForPresenting: UIWindow? {
        let windows = connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap(\.windows)
        return windows.first(where: \.isKeyWindow) ?? windows.first
    }
}

@objc @implementation
extension UIStoryboardPopoverSegue {
    @nonobjc final var popover: UIPopoverController?

    @objc(initWithIdentifier:source:destination:)
    override init(identifier: String?, source: UIViewController, destination: UIViewController) {
        super.init(identifier: identifier, source: source, destination: destination)
    }

    /// The popover the destination is shown in, made the first time it is asked for.
    @objc var popoverController: UIPopoverController {
        if let popover { return popover }
        let made = UIPopoverController(contentViewController: destination)
        popover = made
        return made
    }
}

@objc(UIPresentationBackground) @implementation
extension UIPresentationController {
    /// The effect behind the presented view, unless the detent a sheet rests at has its own.
    @available(iOS 26.1, *)
    @objc var backgroundEffect: UIVisualEffect? {
        get { drawnEffect }
        set { drawnEffect = newValue; hostChanged() }
    }
}
