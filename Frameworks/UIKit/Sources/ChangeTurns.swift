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

    /// Tells controllers that were told that they will appear or disappear that they did, in order.
    static func settle(_ controllers: [UIViewController]) {
        end {
            for controller in controllers { controller.viewIfLoaded?.window?.layoutIfNeeded() }
            for controller in controllers { controller.settleAsOrigin() }
        }
    }
}
