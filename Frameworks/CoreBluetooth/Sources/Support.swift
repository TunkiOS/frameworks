import Foundation
internal import CTKP

// Helpers shared by the framework's classes: errors, identifiers and
// Bluetooth UUID text.

/// Builds an error in the framework's own domain.
func makeError(_ code: CBError.Code, _ message: String? = nil) -> NSError {
    var info: [String: Any] = [:]
    if let message { info[NSLocalizedDescriptionKey] = message }
    return NSError(domain: CBErrorDomain, code: code.rawValue, userInfo: info)
}

/// Turns a platform status into the framework error that best describes it.
func makeError(_ status: TKPStatus, failure: CBError.Code = .unknown) -> NSError {
    switch status {
    case .unsupported: return makeError(.operationNotSupported)
    case .invalid: return makeError(.invalidParameters)
    case .noMemory: return makeError(.outOfSpace)
    default: return makeError(failure)
    }
}

/// A reference that does not keep its target alive.
final class WeakBox<T: AnyObject> {
    weak var value: T?
    init(_ value: T) { self.value = value }
}

/// Runs `body` with C strings for each string, which stay valid for the call.
func withCStrings<R>(_ strings: [String], _ body: (UnsafePointer<UnsafePointer<CChar>?>?, Int) -> R) -> R {
    var pointers: [UnsafePointer<CChar>?] = strings.map { UnsafePointer(strdup($0)) }
    defer { for pointer in pointers { free(UnsafeMutablePointer(mutating: pointer)) } }
    if pointers.isEmpty { return body(nil, 0) }
    return pointers.withUnsafeMutableBufferPointer { buffer in
        body(UnsafePointer(buffer.baseAddress), buffer.count)
    }
}

/// Copies bytes at a pointer into an array.
func bytesOf(_ pointer: UnsafePointer<UInt8>?, _ length: Int) -> [UInt8] {
    guard let pointer, length > 0 else { return [] }
    return Array(UnsafeBufferPointer(start: pointer, count: length))
}
