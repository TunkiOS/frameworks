import Foundation
import QTKitPrivate

extension NSError {
    /// An error of capturing as programs get it, with what it is about.
    convenience init(_ error: CaptureError, _ more: [String: Any] = [:]) {
        var info = more
        info[NSLocalizedDescriptionKey] = NSLocalizedString(error.text, comment: "Why capturing or recording failed or stopped")
        if let cause = error.cause { info[NSUnderlyingErrorKey] = (cause as? MovieError)?.error ?? cause as NSError }
        switch error.subject {
        case let device as QTCaptureDevice: info[QTErrorDeviceKey] = device
        case let input as QTCaptureInput: info[QTErrorCaptureInputKey] = input
        case let output as QTCaptureOutput: info[QTErrorCaptureOutputKey] = output
        default: break
        }
        self.init(domain: QTKitErrorDomain, code: error.code.rawValue, userInfo: info)
    }
}

/// A delegate that isn't retained, and that a capture thread asks while the main thread may
/// change it.
final class CaptureDelegate: @unchecked Sendable {
    private let lock = NSLock()
    private weak var stored: AnyObject?

    var object: AnyObject? {
        get { lock.withLock { stored } }
        set { lock.withLock { stored = newValue } }
    }

    /// The delegate, when it has a method.
    func responder(to selector: Selector) -> NSObject? {
        (object as? NSObject).flatMap { $0.responds(to: selector) ? $0 : nil }
    }
}

/// The objects programs see for the connections of an input or an output: the same one for a
/// connection as long as there is one.
final class CaptureConnections: @unchecked Sendable {
    private let lock = NSLock()
    private var made: [QTCaptureConnection] = []

    func objects(for models: [CaptureConnection], of owner: AnyObject) -> [QTCaptureConnection] {
        lock.withLock {
            made = models.map { model in made.first { $0.model === model } ?? QTCaptureConnection(model, owner: owner) }
            return made
        }
    }
}

/// Does something on the main thread: at once if this is it, or else soon.
func onMainThread(_ body: @escaping () -> Void) {
    if Thread.isMainThread { body() } else { DispatchQueue.main.async(execute: body) }
}

/// Raises an exception for an argument that can't be taken.
func refuseArgument(_ reason: String) {
    NSException(name: .invalidArgumentException, reason: reason).raise()
}
