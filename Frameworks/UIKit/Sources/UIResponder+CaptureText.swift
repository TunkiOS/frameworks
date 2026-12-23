import Foundation

@objc(UICaptureTextFromCameraSupporting) @implementation
extension UIResponder {
    /// There is no camera to read text from, so nothing is captured and the responder's text is left as
    /// it is. The editing views do not offer the action (`canPerformAction(_:withSender:)` says no).
    @objc(captureTextFromCamera:)
    func captureTextFromCamera(_ sender: Any?) {}
}
