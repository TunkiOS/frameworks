import Foundation
import QTKitPrivate

/// Sends the media of its inputs to its outputs while it runs. `CaptureSession` does it, and
/// this keeps the objects that programs added.
@objc @implementation
extension QTCaptureSession {
    @nonobjc final let model = CaptureSession()
    @nonobjc fileprivate final let lock = NSRecursiveLock()
    @nonobjc fileprivate final var storedInputs: [QTCaptureInput] = []
    @nonobjc fileprivate final var storedOutputs: [QTCaptureOutput] = []

    public override init() {
        super.init()
        model.didFail = { [weak self] error in
            onMainThread {
                guard let self else { return }
                NotificationCenter.default.post(name: .QTCaptureSessionRuntimeError, object: self,
                                                userInfo: [QTCaptureSessionErrorKey: NSError(error)])
            }
        }
    }

    deinit { model.stop() }

    /// The inputs that were added, in that order.
    func inputs() -> [Any] { lock.withLock { storedInputs } }

    /// Adds an input. It must be one no session has, for a device that is open and that no other
    /// session uses.
    @objc(addInput:error:)
    func addInput(_ input: QTCaptureInput) throws {
        try lock.withLock {
            guard let added = input.model else { throw NSError(CaptureError(.incompatibleInput, subject: input)) }
            do { try model.add(added) } catch { throw NSError(error as? CaptureError ?? CaptureError(.unknown, cause: error)) }
            storedInputs.append(input)
        }
    }

    /// Takes an input out, whose device stops.
    @objc(removeInput:)
    func removeInput(_ input: QTCaptureInput) {
        lock.withLock {
            if let removed = input.model { model.remove(removed) }
            storedInputs.removeAll { $0 === input }
        }
    }

    /// The outputs that were added, in that order. Those that views and layers have of their own
    /// aren't among them.
    func outputs() -> [Any] { lock.withLock { storedOutputs } }

    /// Adds an output that no session has.
    @objc(addOutput:error:)
    func addOutput(_ output: QTCaptureOutput) throws {
        try lock.withLock {
            guard let added = output.model else { throw NSError(CaptureError(.incompatibleOutput, subject: output)) }
            do { try model.add(added) } catch { throw NSError(error as? CaptureError ?? CaptureError(.unknown, cause: error)) }
            storedOutputs.append(output)
        }
    }

    /// Takes an output out. What it records ends.
    @objc(removeOutput:)
    func removeOutput(_ output: QTCaptureOutput) {
        lock.withLock {
            if let removed = output.model { model.remove(removed) }
            storedOutputs.removeAll { $0 === output }
        }
    }

    func isRunning() -> Bool { model.isRunning }

    /// Starts the devices. If one can't be, the session doesn't run, and says why with
    /// `QTCaptureSessionRuntimeErrorNotification`.
    func startRunning() { model.start() }

    /// Stops the devices, and ends what is being recorded.
    func stopRunning() { model.stop() }
}
