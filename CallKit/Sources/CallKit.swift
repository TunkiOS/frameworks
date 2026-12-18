import Foundation

// Swift API of CallKit: a provider configuration's handle types as a set of
// CXHandle.HandleType, where the header gives a set of NSNumbers.

@available(iOS 10.0, macCatalyst 13.0, macOS 10.12, watchOS 9.0, *)
@available(macOS, unavailable)
extension CXProviderConfiguration {
    /// The kinds of handle (phone number, email address, generic) the
    /// provider can place calls to, as typed values.
    ///
    /// Reading skips any number that is not a known handle type; writing
    /// stores each type's raw value in the underlying set of numbers.
    @nonobjc
    public final var supportedHandleTypes: Set<CXHandle.HandleType> {
        get {
            Set(__supportedHandleTypes.compactMap { CXHandle.HandleType(rawValue: $0.intValue) })
        }
        set {
            __supportedHandleTypes = Set(newValue.map { NSNumber(value: $0.rawValue) })
        }
    }
}
