import Foundation

/// The action a layer in a tree answers with for a change that nothing else handles: it adds a basic animation from the value the layer showed before the change to the layer's new one, lasting as long as the transaction says.
final class ImplicitAction: NSObject, CAAction {
    /// What the layer showed before the change.
    private let from: Any

    init(from: Any) {
        self.from = from
        super.init()
    }

    /// Adds the animation to the layer; the key is the key path.
    func run(forKey event: String, object anObject: Any, arguments dict: [AnyHashable: Any]?) {
        guard let layer = anObject as? CALayer else { return }
        let animation = CABasicAnimation(keyPath: event)
        animation.fromValue = from
        animation.duration = CATransaction.animationDuration()
        layer.add(animation, forKey: event)
    }
}
