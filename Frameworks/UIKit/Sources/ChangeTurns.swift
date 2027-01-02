import Foundation

/// When the later parts of a change of view controllers happen.
///
/// QUIRK: a program that changes what is shown sees part of it at once and the rest in the run loop. A presentation or a
/// dismissal begins as the next pass of the run loop starts, before what the main queue has to do. Controllers hear that
/// they did appear or disappear after that, with the window laid out. Observed on Mac Catalyst 27.0 against blocks given to
/// the main queue before and after the change, pinned by runDeferredChangeTests.
@MainActor
enum ChangeTurn {
    /// Runs work as the next pass of the run loop starts.
    static func begin(_ work: @escaping @MainActor () -> Void) {
        nonisolated(unsafe) let work = work
        RunLoop.main.perform(inModes: [.common]) { MainActor.assumeIsolated { work() } }
    }

    /// Runs work after what the main queue has to do by now and what that adds to it.
    static func end(_ work: @escaping @MainActor () -> Void) {
        nonisolated(unsafe) let work = work
        DispatchQueue.main.async { DispatchQueue.main.async { MainActor.assumeIsolated { work() } } }
    }

    /// Lays a view's window out in the run loop, as nothing else here does.
    static func layOut(_ view: UIView) {
        end { [weak view] in
            guard let view else { return }
            (view.window ?? view).layoutIfNeeded()
        }
    }

    /// Controllers that are still to hear that they did appear or disappear.
    private final class Settling {
        private var controllers: [UIViewController]
        init(_ controllers: [UIViewController]) { self.controllers = controllers }

        func run() {
            let told = controllers
            controllers = []
            for controller in told { controller.viewIfLoaded?.window?.layoutIfNeeded() }
            for controller in told { controller.settleAsOrigin() }
        }
    }

    /// Those a presentation does not overtake.
    private static var first: [Settling] = []

    /// Tells controllers that were told that they will appear or disappear that they did, in order.
    /// - Parameter beforePresenting: whether a presentation that starts meanwhile has them told before.
    static func settle(_ controllers: [UIViewController], beforePresenting: Bool = false) {
        let settling = Settling(controllers)
        if beforePresenting { first.append(settling) }
        end {
            first.removeAll { $0 === settling }
            settling.run()
        }
    }

    /// Does what a presentation or a dismissal that starts in a window comes after.
    ///
    /// QUIRK: the window is laid out first, which shows what a navigation controller's stack has become, and before a
    /// presentation the controllers of a tab change have heard that they did appear and disappear, while those of a new root
    /// controller hear it later; observed on Mac Catalyst 27.0, pinned by runInterruptedChangeTests.
    static func catchUp(in window: UIWindow?, presenting: Bool) {
        window?.layoutIfNeeded()
        guard presenting else { return }
        let waiting = first
        first = []
        for each in waiting { each.run() }
    }
}
