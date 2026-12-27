import Foundation
import ObjectiveC

@objc @implementation
extension UIFocusSystem {
    @nonobjc final weak var scene: UIWindowScene?
    @nonobjc final weak var pending: (any UIFocusEnvironment)?

    /// A focus system for the scene.
    @objc(initWithCompatScene:) init(compatScene scene: UIWindowScene) {
        self.scene = scene
        super.init()
    }

    /// Raises: a focus system belongs to a scene.
    @objc override init() {
        refuseInit(Self.self, "Ask a window scene for its focusSystem, or UIFocusSystem.focusSystem(for:).")
    }

    @nonobjc final weak var focused: (any UIFocusItem)?
    /// The item that held focus last in each focus group.
    @nonobjc final var latestInGroup: [String: WeakFocusItem] = [:]

    /// What the focused item was in when it went away, nearest first, until focus moves on.
    @nonobjc final var left: [WeakFocusEnvironment] = []
    /// Whether the focused item went away and nothing was there to take focus.
    @nonobjc final var isWaiting = false

    /// The item that has focus, while it is in one of the scene's windows.
    @objc weak var focusedItem: (any UIFocusItem)? {
        guard let item = focused, FocusTree.windowScene(of: item) === scene else { return nil }
        return item
    }

    /// The last request not yet carried out.
    @objc var _compatPendingRequest: (any UIFocusEnvironment)? { pending }

    /// The focus system of the environment's window scene.
    @objc(focusSystemForEnvironment:) class func __focusSystem(for environment: any UIFocusEnvironment) -> UIFocusSystem? {
        FocusTree.windowScene(of: environment)?.focusSystem
    }

    /// Records the request, which the next turn of the main queue carries out, unless `updateFocusIfNeeded` does
    /// so before; a later request takes the place of one not carried out.
    @objc(requestFocusUpdateToEnvironment:) func requestFocusUpdate(to environment: any UIFocusEnvironment) {
        if pending == nil { DispatchQueue.main.async { [weak self] in self?.updateFocusIfNeeded() } }
        pending = environment
    }

    /// Carries out the pending request: focus moves to the item the environment leads to, if any. Without one, focus
    /// moves on from an item that went away.
    @objc func updateFocusIfNeeded() {
        let around = left
        left = []
        if let environment = pending {
            pending = nil
            if let item = FocusMovement.item(preferredBy: environment), FocusMovement.focus(item, in: self, heading: []) { return }
        }
        if !around.isEmpty { FocusMovement.moveOn(around: around, in: self) }
    }

    /// Whether the other environment is the environment or inside it.
    @objc(environment:containsEnvironment:) class func __environment(_ environment: any UIFocusEnvironment, contains otherEnvironment: any UIFocusEnvironment) -> Bool {
        FocusTree.ancestors(of: otherEnvironment).contains { $0 === environment }
    }

    /// What has focus.
    @objc public override var description: String {
        "<UIFocusSystem: \(Unmanaged.passUnretained(self).toOpaque()); enabled: YES; focusedItem: \(focusedItem.map { UIFocusDebugger.describe($0) } ?? "0x0")>"
    }
}

extension UIFocusSystem {
    /// Moves focus on, at the next turn of the main queue, from an item that went away to one of the environments that
    /// were around it.
    @nonobjc func moveOn(_ around: [WeakFocusEnvironment]) {
        if left.isEmpty { DispatchQueue.main.async { [weak self] in self?.updateFocusIfNeeded() } }
        left = around
    }

    /// Records a request made from an environment by `setNeedsFocusUpdate`, which counts only when the focused
    /// item is in the environment.
    @nonobjc static func updateNeeded(by environment: any UIFocusEnvironment) {
        guard let system = __focusSystem(for: environment), let item = system.focusedItem,
              __environment(environment, contains: item) else { return }
        system.requestFocusUpdate(to: environment)
    }
}

/// A focus item held without keeping it alive.
final class WeakFocusItem {
    weak var item: (any UIFocusItem)?
    init(_ item: any UIFocusItem) { self.item = item }
}

/// A focus environment held without keeping it alive.
final class WeakFocusEnvironment {
    weak var environment: (any UIFocusEnvironment)?
    init(_ environment: any UIFocusEnvironment) { self.environment = environment }
}

@objc(UIFocusSystem) @implementation
extension UIWindowScene {
    /// The scene's focus system, made the first time it is asked for.
    @objc var focusSystem: UIFocusSystem? {
        if let system = objc_getAssociatedObject(self, &focusSystemKey) as? UIFocusSystem { return system }
        let system = UIFocusSystem(compatScene: self)
        objc_setAssociatedObject(self, &focusSystemKey, system, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        return system
    }
}

private nonisolated(unsafe) var focusSystemKey: UInt8 = 0

/// Walks the tree of focus environments.
@MainActor enum FocusTree {
    /// The environment and those it is inside, nearest first.
    static func ancestors(of environment: any UIFocusEnvironment) -> [AnyObject] {
        var chain: [AnyObject] = []
        var current: (any UIFocusEnvironment)? = environment
        while let next = current, !chain.contains(where: { $0 === next }) {
            chain.append(next)
            current = next.parentFocusEnvironment
        }
        return chain
    }

    /// The window scene of the window the environment is in.
    static func windowScene(of environment: any UIFocusEnvironment) -> UIWindowScene? {
        for item in ancestors(of: environment) {
            if let window = item as? UIWindow { return window.windowScene }
            if let view = item as? UIView, let window = view.window { return window.windowScene }
            if let controller = item as? UIViewController, let window = controller.viewIfLoaded?.window { return window.windowScene }
        }
        return nil
    }
}

@objc @implementation
extension UIFocusUpdateContext {
    @nonobjc final weak var previous: (any UIFocusItem)?
    @nonobjc final weak var next: (any UIFocusItem)?
    @nonobjc final var heading = UIFocusHeading()

    /// Raises: only a move of focus has a context.
    @objc override init() {
        refuseInit(Self.self, "UIKit makes the context as focus moves, and hands it to shouldUpdateFocus(in:) and didUpdateFocus(in:with:).")
    }

    /// A context of no move yet.
    @objc(_compatInitContext) private init(unmade: Void) {
        super.init()
    }

    /// A context of the class, for UIKit to fill in.
    @nonobjc final class func blank() -> Self { made(self, by: #selector(UIFocusUpdateContext.init(unmade:))) }

    /// The item that held focus.
    @objc weak var previouslyFocusedItem: (any UIFocusItem)? { previous }
    /// The item that is to hold focus.
    @objc weak var nextFocusedItem: (any UIFocusItem)? { next }
    /// The direction of the move.
    @objc var focusHeading: UIFocusHeading { heading }
}

@objc(UIKitAdditions) @implementation
extension UIFocusUpdateContext {
    /// The item that held focus, when it is a view.
    @objc weak var previouslyFocusedView: UIView? { previous as? UIView }
    /// The item that is to hold focus, when it is a view.
    @objc weak var nextFocusedView: UIView? { next as? UIView }
}

@objc @implementation
extension UIFocusAnimationCoordinator {
    @nonobjc final var animations: [(any UIFocusAnimationContext) -> Void] = []
    @nonobjc final var completions: [() -> Void] = []

    /// Keeps the animations and completion for the move.
    @objc(addCoordinatedAnimations:completion:) func addCoordinatedAnimations(_ animations: (() -> Void)?, completion: (() -> Void)?) {
        if let animations { self.animations.append { _ in animations() } }
        if let completion { completions.append(completion) }
    }

    /// Keeps the animations for the item gaining focus.
    @objc(addCoordinatedFocusingAnimations:completion:) func addCoordinatedFocusingAnimations(_ animations: ((any UIFocusAnimationContext) -> Void)?, completion: (() -> Void)?) {
        if let animations { self.animations.append(animations) }
        if let completion { completions.append(completion) }
    }

    /// Keeps the animations for the item losing focus.
    @objc(addCoordinatedUnfocusingAnimations:completion:) func addCoordinatedUnfocusingAnimations(_ animations: ((any UIFocusAnimationContext) -> Void)?, completion: (() -> Void)?) {
        if let animations { self.animations.append(animations) }
        if let completion { completions.append(completion) }
    }

    /// Runs the kept animations, then the completions, and forgets them.
    @objc(_compatRunAnimationsWithDuration:) func _compatRunAnimations(withDuration duration: TimeInterval) {
        let context = FocusAnimationContext(duration: duration)
        let (animations, completions) = (self.animations, self.completions)
        self.animations = []
        self.completions = []
        animations.forEach { $0(context) }
        completions.forEach { $0() }
    }
}

/// The context focus animations are given.
final class FocusAnimationContext: NSObject, UIFocusAnimationContext {
    let duration: TimeInterval
    init(duration: TimeInterval) { self.duration = duration }
}

@objc @implementation
extension UIFocusMovementHint {
    @nonobjc final var direction = CGVector(dx: 0, dy: 0)

    /// A hint of the direction.
    @objc(initWithCompatMovementDirection:) init(compatMovementDirection direction: CGVector) {
        self.direction = CGVector(dx: min(1, max(-1, direction.dx)), dy: min(1, max(-1, direction.dy)))
        super.init()
    }

    /// A hint of no direction.
    @objc override init() {
        super.init()
    }

    /// The direction and nearness of the move.
    @objc var movementDirection: CGVector { direction }

    /// A slight perspective, so that the tilt shows.
    ///
    /// QUIRK: that of a viewer 900 points away; observed on Mac Catalyst 27.0, pinned by runMadePointerTests.
    @objc var perspectiveTransform: CATransform3D {
        var transform = CATransform3DIdentity
        transform.m34 = -1.0 / 900
        return transform
    }

    /// A tilt toward the move: about the x axis for vertical moves and the y
    /// axis for horizontal ones, up to a tenth of a radian.
    @objc var rotation: CGVector { CGVector(dx: -direction.dy * 0.1, dy: direction.dx * 0.1) }

    /// A shift toward the move, up to 4 points.
    @objc var translation: CGVector { CGVector(dx: direction.dx * 4, dy: direction.dy * 4) }

    /// The perspective, tilt and shift together.
    @objc var interactionTransform: CATransform3D {
        var transform = perspectiveTransform
        transform = CATransform3DRotate(transform, rotation.dx, 1, 0, 0)
        transform = CATransform3DRotate(transform, rotation.dy, 0, 1, 0)
        return CATransform3DTranslate(transform, translation.dx, translation.dy, 0)
    }

    /// QUIRK: a copy is another hint of the same direction, and not equal to this one; observed on Mac Catalyst 27.0,
    /// pinned by runMadePointerTests.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { UIFocusMovementHint(compatMovementDirection: direction) }
}

@objc @implementation
extension UIFocusDebugger {
    /// The list of commands.
    @objc class func help() -> any UIFocusDebuggerOutput {
        FocusDebuggerOutput("""
        UIFocusDebugger commands:
          status - what holds focus
          checkFocusabilityForItem: - whether an item can be focused
          simulateFocusUpdateRequestFromEnvironment: - where a request would go
          focusGroupsForEnvironment: - the focus groups in an environment
          preferredFocusEnvironmentsForEnvironment: - the preferred environments, followed down
        """)
    }

    /// What holds focus in the scene of the key window.
    @objc class func status() -> any UIFocusDebuggerOutput {
        guard let item = UIApplication.shared.keyWindow?.windowScene?.focusSystem?.focusedItem else {
            return FocusDebuggerOutput("In the key window, no item holds focus.")
        }
        return FocusDebuggerOutput("The focused item is \(describe(item)).")
    }

    /// Whether the item can be focused, with the reasons it cannot.
    @objc(checkFocusabilityForItem:) class func checkFocusability(for item: any UIFocusItem) -> any UIFocusDebuggerOutput {
        var problems: [String] = []
        if !item.canBecomeFocused { problems.append("canBecomeFocused is NO") }
        if let view = item as? UIView {
            if view.isHidden { problems.append("the view is hidden") }
            if view.alpha <= 0.01 { problems.append("the view is transparent") }
            if !view.isUserInteractionEnabled { problems.append("user interaction is off") }
            if view.window == nil { problems.append("the view is in no window") }
        }
        guard !problems.isEmpty else { return FocusDebuggerOutput("The item \(describe(item)) can become focused.") }
        return FocusDebuggerOutput("The item \(describe(item)) cannot become focused:\n" + problems.map { "  - \($0)" }.joined(separator: "\n"))
    }

    /// Where a request would go.
    @objc(simulateFocusUpdateRequestFromEnvironment:) class func simulateFocusUpdateRequest(from environment: any UIFocusEnvironment) -> any UIFocusDebuggerOutput {
        guard let item = FocusMovement.item(preferredBy: environment) else {
            return FocusDebuggerOutput("A focus update from \(describe(environment)) would not move focus: it leads to no item that can be focused.")
        }
        return FocusDebuggerOutput("A focus update from \(describe(environment)) would move focus to \(describe(item)).")
    }

    /// The focus groups named in the environment and those inside it.
    @objc(focusGroupsForEnvironment:) class func focusGroups(for environment: any UIFocusEnvironment) -> any UIFocusDebuggerOutput {
        var lines: [String] = []
        func visit(_ environment: any UIFocusEnvironment, depth: Int) {
            if let group = environment.focusGroupIdentifier ?? nil {
                lines.append(String(repeating: "  ", count: depth) + "\(group): \(describe(environment))")
            }
            if let view = environment as? UIView {
                for subview in view.subviews { visit(subview, depth: depth + 1) }
            }
        }
        visit(environment, depth: 0)
        return FocusDebuggerOutput(lines.isEmpty ? "No focus groups." : lines.joined(separator: "\n"))
    }

    /// The preferred environments, followed down to the first that has none.
    @objc(preferredFocusEnvironmentsForEnvironment:) class func preferredFocusEnvironments(for environment: any UIFocusEnvironment) -> any UIFocusDebuggerOutput {
        var lines = [describe(environment)]
        var current = environment
        var seen: [AnyObject] = [environment]
        while let next = current.preferredFocusEnvironments.first, !seen.contains(where: { $0 === next }) {
            lines.append(String(repeating: "  ", count: lines.count) + describe(next))
            seen.append(next)
            current = next
        }
        return FocusDebuggerOutput(lines.joined(separator: "\n"))
    }
}

extension UIFocusDebugger {
    @nonobjc static func describe(_ object: AnyObject) -> String {
        "<\(NSStringFromClass(type(of: object))): \(Unmanaged.passUnretained(object).toOpaque())>"
    }
}

/// The text a focus debugger command gives, which is its description.
final class FocusDebuggerOutput: NSObject, UIFocusDebuggerOutput {
    let text: String
    init(_ text: String) { self.text = text }
    override var description: String { text }
}
