import Foundation
import QTKitPrivate

/// What brings media into a session. `QTCaptureDeviceInput` is the one there is; this alone
/// has no media, and sessions refuse it.
@objc @implementation
extension QTCaptureInput {
    @nonobjc final var model: CaptureInput?
    @nonobjc fileprivate final let made = CaptureConnections()

    /// A connection for each stream of media it brings.
    func connections() -> [Any] { made.objects(for: model?.connections ?? [], of: self) }
}

/// Brings the media of a device into a session.
@objc @implementation
extension QTCaptureDeviceInput {
    @nonobjc fileprivate final var source: QTCaptureDevice?

    public override init() { super.init() }

    /// An input for a device, which must be open.
    @objc(deviceInputWithDevice:)
    class func deviceInput(with device: QTCaptureDevice) -> Any? { self.init(device: device) }

    /// Raises an exception if the device isn't open.
    @objc(initWithDevice:)
    convenience init?(device: QTCaptureDevice) {
        self.init()
        guard let opened = device.model, opened.isOpen else {
            refuseArgument("The device must be open before an input is made for it")
            return nil
        }
        source = device
        model = CaptureInput(opened)
        model?.object = self
    }

    func device() -> QTCaptureDevice? { source }
}
