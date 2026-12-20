import CoreWLANPrivate
import Foundation

// Helpers shared by the framework's classes: building errors in the
// framework's domain from the private module's codes, and the security a
// network has as the framework's own enumeration.

/// Builds an error in the framework's own domain.
func makeError(_ code: Int, _ message: String? = nil) -> NSError {
    var info: [String: Any] = [:]
    if let message { info[NSLocalizedDescriptionKey] = message }
    return NSError(domain: CWErrorDomain, code: code, userInfo: info)
}

/// Turns a platform status into the framework error that best describes it; `failure` is the answer for a failure the platform does not explain.
func makeError(_ status: WiFiStatus, failure: Int = CoreWLANErrorCode.unknown) -> NSError {
    makeError(status.errorCode(failure: failure))
}

/// Reports an error through an optional out parameter.
func report(_ error: NSError, to pointer: AutoreleasingUnsafeMutablePointer<NSError?>?) {
    pointer?.pointee = error
}

/// The framework's security for a platform level.
func securityLevel(of level: WiFiSecurityLevel) -> CWSecurity {
    CWSecurity(rawValue: NetworkSecurity(level: level).rawValue) ?? .unknown
}

/// The first generation's security mode number for a security.
func legacySecurityMode(_ security: CWSecurity) -> Int {
    (NetworkSecurity(rawValue: security.rawValue) ?? .unknown).legacyMode
}
