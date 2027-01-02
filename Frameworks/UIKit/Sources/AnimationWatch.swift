import Foundation
import QuartzCore

/// Waits for the animations of one block to stop.
///
/// QUIRK: the completion hears whether the last of them to stop ran to its end, so one that is taken off while another runs on
/// does not count; one that is replaced under its key stops there. A block that made none is done in the next turn of the main
/// queue, finished. Observed on Mac Catalyst 27.0, pinned by runAnimationEndTests.
final class AnimationWatch {
    private var running = 0
    private var finished = true
    private var completion: ((Bool) -> Void)?

    /// The delegate of one more animation.
    func expect() -> AnimationEnd {
        running += 1
        return AnimationEnd(self)
    }

    /// Calls the completion from the main queue, once all are done.
    func whenDone(_ completion: @escaping (Bool) -> Void) {
        self.completion = completion
        if running == 0 { finish() }
    }

    fileprivate func stopped(_ finished: Bool) {
        running -= 1
        self.finished = finished
        if running == 0 { finish() }
    }

    private func finish() {
        guard let completion else { return }
        self.completion = nil
        let finished = finished
        DispatchQueue.main.async { completion(finished) }
    }
}

/// The delegate of one animation. An animation that is taken off before it has begun tells no delegate, but lets go of it.
/// A property animator, which changes its animations while they run, tells it itself.
final class AnimationEnd: NSObject, CAAnimationDelegate {
    private var watch: AnimationWatch?

    fileprivate init(_ watch: AnimationWatch) { self.watch = watch }

    deinit { watch?.stopped(false) }

    func animationDidStop(_ animation: CAAnimation, finished: Bool) { stop(finished) }

    /// Tells the watch once.
    func stop(_ finished: Bool) {
        let watch = watch
        self.watch = nil
        watch?.stopped(finished)
    }
}
