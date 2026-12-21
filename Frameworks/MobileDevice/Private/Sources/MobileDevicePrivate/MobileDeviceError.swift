/// A failure of a call into libimobiledevice, as the MobileDevice error number
/// (`AMDError`) a program is given for it.
public struct MobileDeviceError: Error, Equatable, Sendable {
    /// The MobileDevice error number.
    public var code: Int32

    /// An error with the given MobileDevice number.
    public init(_ code: Int32) { self.code = code }

    /// The error for a lockdown client status, as `AMDError.error(forLockdownStatus:)` maps it.
    public static func lockdown(_ status: Int32) -> MobileDeviceError { MobileDeviceError(AMDError.error(forLockdownStatus: status)) }
}

/// Calls a body with a C string for the text, or nil for no text.
func withOptionalCString<T>(_ text: String?, _ body: (UnsafePointer<CChar>?) -> T) -> T {
    guard let text else { return body(nil) }
    return text.withCString { body($0) }
}
