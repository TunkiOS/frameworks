import Foundation
import CoreGraphics
import UIKitPrivate

@objc @implementation
extension UISpringLoadedInteraction {
    @nonobjc final let interactionRecord = SpringLoadedInteractionRecord()

    /// An interaction with the behavior and effect given, or the system's.
    @objc(initWithInteractionBehavior:interactionEffect:activationHandler:)
    init(interactionBehavior: (any UISpringLoadedInteractionBehavior)?, interactionEffect: (any UISpringLoadedInteractionEffect)?,
         activationHandler handler: @escaping (UISpringLoadedInteraction, any UISpringLoadedInteractionContext) -> Void) {
        interactionRecord.behavior = interactionBehavior ?? SpringLoadedBehavior()
        interactionRecord.effect = interactionEffect ?? SpringLoadedEffect()
        interactionRecord.handler = handler
        super.init()
    }

    /// An interaction with the system's behavior and effect.
    @objc(initWithActivationHandler:)
    convenience init(activationHandler handler: @escaping (UISpringLoadedInteraction, any UISpringLoadedInteractionContext) -> Void) {
        self.init(interactionBehavior: nil, interactionEffect: nil, activationHandler: handler)
    }

    /// Decides whether the interaction may go on.
    @objc var interactionBehavior: any UISpringLoadedInteractionBehavior { interactionRecord.behavior! }
    /// Shows the interaction's state.
    @objc var interactionEffect: any UISpringLoadedInteractionEffect { interactionRecord.effect! }

    /// The view the interaction is in.
    @objc var view: UIView? { interactionRecord.view }

    /// A view losing the interaction ends its hover.
    @objc(willMoveToView:) func willMove(to view: UIView?) {
        if view == nil { _compatDragEnded() }
    }

    /// Remembers the view.
    @objc(didMoveToView:) func didMove(to view: UIView?) {
        interactionRecord.view = view
    }

    /// Follows the drag: the behavior may stop it, the effect hears each
    /// change of state, and the handler runs once on activation.
    @objc(_compatDragAtLocation:time:) func _compatDrag(atLocation location: CGPoint, time: TimeInterval) {
        guard let view = interactionRecord.view else { return }
        let context = interactionRecord.context ?? SpringLoadedContext(view: view)
        interactionRecord.context = context
        context.location = location
        guard interactionBehavior.shouldAllow(self, with: context) else {
            _compatDragEnded()
            return
        }
        let before = interactionRecord.timer.state
        let after = interactionRecord.timer.drag(at: (Double(location.x), Double(location.y)), time: time)
        guard after != before else { return }
        context.state = UISpringLoadedInteractionEffectState(rawValue: after.rawValue) ?? .inactive
        interactionEffect.interaction(self, didChangeWith: context)
        if after == .activated {
            interactionRecord.handler?(self, context)
            interactionBehavior.interactionDidFinish?(self)
        }
    }

    /// Ends the hover, telling the effect and the behavior.
    @objc func _compatDragEnded() {
        guard let context = interactionRecord.context else { return }
        let activated = interactionRecord.timer.state == .activated
        interactionRecord.timer.end()
        interactionRecord.context = nil
        context.state = .inactive
        interactionEffect.interaction(self, didChangeWith: context)
        if !activated { interactionBehavior.interactionDidFinish?(self) }
    }
}

/// A spring-loaded interaction's parts and the hover in progress.
final class SpringLoadedInteractionRecord {
    weak var view: UIView?
    var behavior: (any UISpringLoadedInteractionBehavior)?
    var effect: (any UISpringLoadedInteractionEffect)?
    var handler: ((UISpringLoadedInteraction, any UISpringLoadedInteractionContext) -> Void)?
    var timer = SpringLoadTimer()
    var context: SpringLoadedContext?
}

/// The system's behavior: a spring-loaded view may always go on.
final class SpringLoadedBehavior: NSObject, UISpringLoadedInteractionBehavior {
    func shouldAllow(_ interaction: UISpringLoadedInteraction, with context: any UISpringLoadedInteractionContext) -> Bool { true }
}

/// The system's effect, which draws nothing here.
final class SpringLoadedEffect: NSObject, UISpringLoadedInteractionEffect {
    func interaction(_ interaction: UISpringLoadedInteraction, didChangeWith context: any UISpringLoadedInteractionContext) {}
}

/// The state of a hover and where the drag is.
final class SpringLoadedContext: NSObject, UISpringLoadedInteractionContext {
    weak var view: UIView?
    var state = UISpringLoadedInteractionEffectState.inactive
    var targetView: UIView?
    var targetItem: Any?
    /// Where the drag is, in the interaction's view's coordinates.
    var location = CGPoint.zero

    init(view: UIView) {
        self.view = view
        targetView = view
        super.init()
    }

    func location(in view: UIView?) -> CGPoint {
        guard let own = self.view else { return location }
        return own.convert(location, to: view)
    }
}
