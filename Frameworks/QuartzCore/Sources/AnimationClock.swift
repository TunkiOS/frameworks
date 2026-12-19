import Foundation
import QuartzCorePrivate

// What keeps time for animations that are running on layers: it holds the
// layers that have any, and on the main queue tells their animations'
// delegates when they begin and end, removing those that are done. It
// sleeps until the next begin or end, so a layer whose animations never
// end costs nothing once they have begun.
enum AnimationClock {
    nonisolated(unsafe) private static var layers: [CALayer] = []
    nonisolated(unsafe) private static var pending: DispatchWorkItem?
    nonisolated(unsafe) private static var queued = false

    /// Starts keeping time for a layer that has just had an animation added.
    /// The first events are handled on the main queue's next turn, not
    /// during the call that added the animation.
    static func track(_ layer: CALayer) {
        if !layers.contains(where: { $0 === layer }) { layers.append(layer) }
        guard !queued else { return }
        queued = true
        DispatchQueue.main.async {
            queued = false
            tick()
        }
    }

    /// Handles every event that is due, then waits for the next one.
    static func tick() {
        pending?.cancel()
        pending = nil
        var next: CFTimeInterval?
        for layer in layers {
            if let time = layer.runAnimationEventsNow(), next.map({ time < $0 }) ?? true { next = time }
        }
        layers.removeAll { !$0.hasAnimations }
        guard let next else { return }
        let work = DispatchWorkItem { tick() }
        pending = work
        DispatchQueue.main.asyncAfter(deadline: .now() + max(next - CACurrentMediaTime(), 0), execute: work)
    }
}
