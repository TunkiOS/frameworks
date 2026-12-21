#if os(macOS)
import Foundation
import ObjectiveC

@objc(NSResponderAdditions) @implementation
extension NSResponder {
    @objc func flushBufferedKeyEvents() {}

    @objc(showContextHelp:) func showContextHelp(_ sender: Any?) {
        let help = NSHelpManager.shared
        if help.contextHelp(for: self) != nil {
            _ = help.showContextHelp(for: self, locationHint: NSEvent.mouseLocation)
        } else {
            nextResponder?.showContextHelp(sender)
        }
    }

    @objc(beginGestureWithEvent:) func beginGesture(with event: NSEvent) { nextResponder?.beginGesture(with: event) }

    @objc(endGestureWithEvent:) func endGesture(with event: NSEvent) { nextResponder?.endGesture(with: event) }

    @objc(wantsScrollEventsForSwipeTrackingOnAxis:) func wantsScrollEventsForSwipeTracking(on axis: NSEvent.GestureAxis) -> Bool { false }

    @objc(wantsForwardedScrollEventsForAxis:) func wantsForwardedScrollEvents(for axis: NSEvent.GestureAxis) -> Bool { false }

    @objc(supplementalTargetForAction:sender:) func supplementalTarget(forAction action: Selector, sender: Any?) -> Any? { nil }
}

/// Asks the error's recovery attempter to recover with the option the user chose, when the error
/// offers options; whether it recovered.
private func recover(_ error: NSError, response: NSApplication.ModalResponse) -> Bool {
    guard let options = error.localizedRecoveryOptions, !options.isEmpty,
          let attempter = error.recoveryAttempter as? NSObject else { return false }
    let index = response.rawValue - NSApplication.ModalResponse.alertFirstButtonReturn.rawValue
    guard index >= 0, index < options.count else { return false }
    let selector = NSSelectorFromString("attemptRecoveryFromError:optionIndex:")
    guard attempter.responds(to: selector) else { return false }
    typealias Attempt = @convention(c) (AnyObject, Selector, NSError, Int) -> Bool
    return unsafeBitCast(attempter.method(for: selector), to: Attempt.self)(attempter, selector, error, index)
}

/// The error as the application's delegate would have it shown.
private func errorAfterDelegate(_ error: NSError) -> NSError {
    let application = NSApplication.shared
    guard let delegate = application.delegate,
          delegate.responds(to: #selector(NSApplicationDelegate.application(_:willPresentError:))) else { return error }
    return (delegate.application?(application, willPresentError: error) as NSError?) ?? error
}

@objc(NSErrorPresentation) @implementation
extension NSResponder {
    @objc(presentError:modalForWindow:delegate:didPresentSelector:contextInfo:)
    func presentError(_ error: Error, modalFor window: NSWindow, delegate: Any?, didPresent didPresentSelector: Selector?, contextInfo: UnsafeMutableRawPointer?) {
        let shown = willPresentError(error)
        if let next = nextResponder {
            next.presentError(shown, modalFor: window, delegate: delegate, didPresent: didPresentSelector, contextInfo: contextInfo)
            return
        }
        let application = NSApplication.shared
        guard self === application else {
            application.presentError(shown, modalFor: window, delegate: delegate, didPresent: didPresentSelector, contextInfo: contextInfo)
            return
        }
        let final = errorAfterDelegate(shown as NSError)
        let target = delegate as AnyObject?
        NSAlert(error: final).beginSheetModal(for: window) { response in
            let recovered = recover(final, response: response)
            guard let target, let didPresentSelector, target.responds(to: didPresentSelector),
                  let object = target as? NSObject else { return }
            typealias DidPresent = @convention(c) (AnyObject, Selector, Bool, UnsafeMutableRawPointer?) -> Void
            unsafeBitCast(object.method(for: didPresentSelector), to: DidPresent.self)(object, didPresentSelector, recovered, contextInfo)
        }
    }

    @objc(presentError:) func presentError(_ error: Error) -> Bool {
        let shown = willPresentError(error)
        if let next = nextResponder { return next.presentError(shown) }
        let application = NSApplication.shared
        guard self === application else { return application.presentError(shown) }
        let final = errorAfterDelegate(shown as NSError)
        return recover(final, response: NSAlert(error: final).runModal())
    }

    @objc(willPresentError:) func willPresentError(_ error: Error) -> Error { error }
}

@objc(NSRestorableState) @implementation
extension NSResponder {
    /// Writes nothing: the values of the restorable key paths are saved by window restoration,
    /// which does not run here.
    /// QUIRK: the responder's own state is empty, even for a class that names key paths (observed
    /// on macOS 27.0.1); pinned by ApplicationPlaceholderTests.
    @objc(encodeRestorableStateWithCoder:) func encodeRestorableState(with coder: NSCoder) {}

    @objc(encodeRestorableStateWithCoder:backgroundQueue:) func encodeRestorableState(with coder: NSCoder, backgroundQueue queue: OperationQueue) {
        encodeRestorableState(with: coder)
    }

    /// Reads nothing, as encodeRestorableStateWithCoder: writes nothing.
    @objc(restoreStateWithCoder:) func restoreState(with coder: NSCoder) {}

    @objc class var restorableStateKeyPaths: [String] { [] }

    @objc(allowedClassesForRestorableStateKeyPath:) class func allowedClasses(forRestorableStateKeyPath keyPath: String) -> [AnyClass] { [] }
}
#endif
