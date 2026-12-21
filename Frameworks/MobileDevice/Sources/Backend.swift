import Foundation
import MobileDevicePrivate

/// A device event as the multiplexer's library reports it.
struct BackendEvent {
    var event: Int32
    var udid: String
    var connection: Int32
}

/// What the framework needs of libimobiledevice and libplist. Handles are the
/// library's own pointers; property lists cross this boundary as XML bytes, so
/// that nothing above it depends on libplist's types. Statuses are the
/// library's: zero for success, a negative number for an error.
protocol Backend: AnyObject {
    func subscribe(_ handler: @escaping @Sendable (BackendEvent) -> Void) -> Int32
    func unsubscribe() -> Int32

    func deviceNew(udid: String, network: Bool) -> (OpaquePointer?, Int32)
    func deviceFree(_ device: OpaquePointer)

    /// A lockdown client, with the handshake that checks the pairing and starts a session when asked.
    func lockdownNew(device: OpaquePointer, handshake: Bool) -> (OpaquePointer?, Int32)
    func lockdownFree(_ client: OpaquePointer)
    func getValue(client: OpaquePointer, domain: String?, key: String?) -> ([UInt8]?, Int32)
    func setValue(client: OpaquePointer, domain: String?, key: String?, xml: [UInt8]) -> Int32
    func removeValue(client: OpaquePointer, domain: String?, key: String?) -> Int32
    func validatePair(client: OpaquePointer) -> Int32
    func pair(client: OpaquePointer) -> Int32
    func unpair(client: OpaquePointer) -> Int32
    func startService(client: OpaquePointer, name: String) -> (OpaquePointer?, Int32)
    func descriptorWantsSSL(_ descriptor: OpaquePointer) -> Bool
    func descriptorFree(_ descriptor: OpaquePointer)

    func serviceNew(device: OpaquePointer, descriptor: OpaquePointer) -> (OpaquePointer?, Int32)
    func serviceFree(_ service: OpaquePointer)
    func serviceSend(_ service: OpaquePointer, bytes: UnsafeRawPointer, count: UInt32) -> (Int32, UInt32)
    func serviceReceive(_ service: OpaquePointer, into buffer: UnsafeMutableRawPointer, count: UInt32, timeout: UInt32) -> (Int32, UInt32)
    func serviceEnableSSL(_ service: OpaquePointer)

    /// The installed applications as the XML of an array, for a query given as XML.
    func browseApplications(device: OpaquePointer, queryXML: [UInt8]?) -> ([UInt8]?, Int32)
}

/// The status a service receive reports when its time ran out.
let serviceTimeoutStatus: Int32 = -7

/// The libimobiledevice this framework talks to; nil when there is none.
enum Libraries {
#if canImport(CLibimobiledevice)
    static let backend: Backend? = LinkedBackend()
#else
    static let backend: Backend? = LoadedBackend()
#endif
}

/// Calls a body with a C string for the text, or nil for no text.
func withOptionalCString<T>(_ text: String?, _ body: (UnsafePointer<CChar>?) -> T) -> T {
    guard let text else { return body(nil) }
    return text.withCString { body($0) }
}
