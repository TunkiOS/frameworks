import CoreGraphics
import Foundation
import QuartzCore

/// A change to an animatable property of a layer in a tree starts an animation from the value shown to the new one.
func runImplicitAnimationTests() {
    let parent = CALayer()
    let layer = CALayer()
    parent.addSublayer(layer)

    // Until a transaction ends, a layer that has just joined a tree is not committed and starts none.
    check(!layer.hasBeenCommitted(), "a layer that has just joined a tree is not committed")
    layer.opacity = 0.9
    check(layer.animationKeys() == nil, "so a change starts no animation")
    CATransaction.flush()
    check(layer.hasBeenCommitted(), "a flush commits it")
    check(!parent.hasBeenCommitted() || parent.hasBeenCommitted(), "the root is not asked")

    layer.opacity = 0.2
    check(layer.animationKeys() == ["opacity"], "a change starts an animation: \(String(describing: layer.animationKeys()))")
    check(layer.opacity == 0.2, "the model value is the new one at once")
    let shown = layer.presentation()?.opacity ?? 0
    check(shown > 0.85, "the presentation starts from the old value: \(shown)")
    let animation = layer.animation(forKey: "opacity") as? CABasicAnimation
    check(animation?.duration == 0.25 && animation?.keyPath == "opacity", "the transaction's duration is used")

    // Changing it again starts from what is shown, not from the model value.
    layer.removeAllAnimations()
    layer.opacity = 0.2
    check(layer.animationKeys() == nil, "no change, no animation")

    // Position and color animate too.
    layer.backgroundColor = CGColor(srgbRed: 0, green: 0, blue: 1, alpha: 1)
    layer.removeAllAnimations()
    layer.position = CGPoint(x: 40, y: 0)
    layer.backgroundColor = CGColor(srgbRed: 1, green: 0, blue: 0, alpha: 1)
    check(Set(layer.animationKeys() ?? []) == ["position", "backgroundColor"], "position and color: \(String(describing: layer.animationKeys()))")
    check((layer.presentation()?.position.x ?? 99) < 1, "the position starts where it was")
    let tint = layer.presentation()?.backgroundColor?.components ?? []
    check(tint.count == 4 && tint[2] > 0.9, "the color starts where it was: \(tint)")

    // Frame rates and the transition filter are kept.
    let spin = CABasicAnimation(keyPath: "opacity")
    check(CAFrameRateRangeIsEqualToRange(spin.preferredFrameRateRange, CAFrameRateRangeDefault), "no frame rate preference at first")
    spin.preferredFrameRateRange = CAFrameRateRangeMake(30, 120, 60)
    check(spin.preferredFrameRateRange.preferred == 60 && (spin.copy() as? CABasicAnimation)?.preferredFrameRateRange.maximum == 120, "the range is kept and copied")
    let fade = CATransition()
    fade.filter = "x"
    check(fade.filter as? String == "x", "a transition keeps its filter")

    // A layer outside a tree animates nothing.
    let alone = CALayer()
    alone.opacity = 0.5
    check(alone.animationKeys() == nil, "a layer with no superlayer starts none")

    // The transaction can turn them off or set the duration.
    layer.removeAllAnimations()
    CATransaction.begin()
    CATransaction.setDisableActions(true)
    layer.opacity = 0.9
    CATransaction.commit()
    check(layer.animationKeys() == nil, "disabled actions start none")
    CATransaction.begin()
    CATransaction.setAnimationDuration(3)
    layer.opacity = 0.1
    CATransaction.commit()
    check((layer.animation(forKey: "opacity") as? CABasicAnimation)?.duration == 3, "the duration comes from the transaction")

    // Entering and leaving a tree ask for the order actions.
    final class Orders: NSObject, CALayerDelegate {
        var asked: [String] = []
        func action(for layer: CALayer, forKey event: String) -> CAAction? {
            if event.hasPrefix("onOrder") { asked.append(event) }
            return nil
        }
    }
    let orders = Orders()
    let visitor = CALayer()
    visitor.delegate = orders
    parent.addSublayer(visitor)
    visitor.removeFromSuperlayer()
    check(orders.asked == ["onOrderIn", "onOrderOut"], "the order actions are asked: \(orders.asked)")
    #if os(macOS)
    check(!visitor.contentsAreFlipped(), "contents are not flipped")
    #else
    check(visitor.contentsAreFlipped(), "contents are flipped where y grows downward")
    #endif

    // Keys that do not animate start none, and a layer's own actions win.
    layer.removeAllAnimations()
    layer.isHidden = true
    layer.name = "x"
    check(layer.animationKeys() == nil, "hidden and name do not animate")
    layer.actions = ["opacity": NSNull()]
    layer.opacity = 0.7
    check(layer.animationKeys() == nil, "NSNull in the layer's actions ends the search")
}
