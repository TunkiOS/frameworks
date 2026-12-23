import Foundation
import SystemConfigurationPrivate

private let statusKey: pthread_key_t = {
    var key = pthread_key_t()
    pthread_key_create(&key, nil)
    return key
}()

/// How the last function that failed on this thread did so.
var lastStatus: Int32 {
    get { Int32(Int(bitPattern: pthread_getspecific(statusKey))) }
    set { pthread_setspecific(statusKey, UnsafeRawPointer(bitPattern: Int(newValue))) }
}

/// Does something, and notes why if it fails.
func attempt<Result>(_ body: () throws -> Result) -> Result? {
    do { return try body() } catch {
        lastStatus = ((error as? Failure)?.status ?? .failed).rawValue
        return nil
    }
}
func succeeds(_ body: () throws -> Void) -> Bool { attempt(body) != nil }

@_cdecl("SCError") public func currentStatus() -> Int32 { lastStatus }

@_cdecl("SCErrorString") public func statusText(_ status: Int32) -> UnsafePointer<CChar> {
    if let status = Status(rawValue: status) { return UnsafeRawPointer(status.text.utf8Start).assumingMemoryBound(to: CChar.self) }
    // Lower numbers are those of the C library.
    if status < 1000, status <= ELAST { return UnsafePointer(strerror(status)) }
    let unknown: StaticString = "unknown error code"
    return UnsafeRawPointer(unknown.utf8Start).assumingMemoryBound(to: CChar.self)
}

@_cdecl("SCCopyLastError") public func copyLastError() -> Unmanaged<CFError> {
    let information = [kCFErrorDescriptionKey as String: String(cString: statusText(lastStatus))]
    return .passRetained(CFErrorCreate(nil, "com.apple.SystemConfiguration" as CFString, CFIndex(lastStatus), information as CFDictionary))
}
