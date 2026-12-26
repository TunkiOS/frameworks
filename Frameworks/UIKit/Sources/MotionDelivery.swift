import Foundation

/// Hands shakes and remote control events to responders.
@MainActor
enum MotionDelivery {
    /// The shake whose end no responder has taken yet.
    private static var unhandled: UIEvent?

    /// Tells the first responder that a motion began, ended or was called off. The end of a shake that goes all the
    /// way up the chain offers to undo.
    static func deliver(_ event: UIEvent, in window: UIWindow) {
        let responder = receiver(in: window), motion = event.subtype
        switch event.values.phase {
        case .began: responder.motionBegan(motion, with: event)
        case .ended:
            unhandled = event
            responder.motionEnded(motion, with: event)
            unhandled = nil
        case .cancelled: responder.motionCancelled(motion, with: event)
        default: break
        }
    }

    /// Gives a remote control event to the key window's first responder, or to the application without a window.
    static func deliverRemoteControl(_ event: UIEvent, in application: UIApplication) {
        guard application.takesRemoteControlEvents else { return }
        let responder = application.keyWindow.map(receiver) ?? application
        responder.remoteControlReceived(with: event)
    }

    /// Called where a motion's end leaves the responder chain.
    static func leftChain(_ event: UIEvent?) {
        guard let event, event === unhandled, event.subtype == .motionShake else { return }
        unhandled = nil
        offerUndo()
    }

    private static func receiver(in window: UIWindow) -> UIResponder {
        window.windowRecord.firstResponder ?? KeyDelivery.topController(in: window)?.viewIfLoaded ?? window
    }

    /// Asks whether to undo or redo what the first responder's undo manager has last, when shaking may do that.
    private static func offerUndo() {
        let application = UIApplication.shared
        guard application.applicationSupportsShakeToEdit, UIAccessibility.isShakeToUndoEnabled, let window = application.keyWindow,
              let manager = receiver(in: window).undoManager, manager.canUndo || manager.canRedo,
              let controller = KeyDelivery.topController(in: window), !(controller is UIAlertController) else { return }
        let undo = manager.canUndo
        let alert = UIAlertController(title: undo ? manager.undoMenuItemTitle : manager.redoMenuItemTitle, message: nil, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        if undo { alert.addAction(UIAlertAction(title: "Undo", style: .default) { _ in manager.undo() }) }
        if manager.canRedo {
            alert.addAction(UIAlertAction(title: undo ? manager.redoMenuItemTitle : "Redo", style: .default) { _ in manager.redo() })
        }
        controller.present(alert, animated: true)
    }
}
