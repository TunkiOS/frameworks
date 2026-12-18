import Foundation
import CTKP

// Helpers shared by the framework's classes: errors, a weak reference, and
// conversions between the platform's text and the framework's values.

/// Builds an error in the framework's own domain.
func makeError(_ code: Int, _ message: String? = nil) -> NSError {
    var info: [String: Any] = [:]
    if let message { info[NSLocalizedDescriptionKey] = message }
    return NSError(domain: CWErrorDomain, code: code, userInfo: info)
}

/// The framework's error codes by name, so call sites read as the operation they refuse.
enum WLCode {
    static let invalidParameter = -3900
    static let noMemory = -3901
    static let unknown = -3902
    static let notSupported = -3903
    static let timeout = -3905
    static let associationDenied = -3909
    static let notBound = -3928
}

/// Turns a platform status into the framework error that best describes it; `failure` is the answer for a failure the platform does not explain.
func makeError(_ status: TKPStatus, failure: Int = WLCode.unknown) -> NSError {
    switch status {
    case .unsupported: return makeError(WLCode.notSupported)
    case .invalid: return makeError(WLCode.invalidParameter)
    case .noMemory: return makeError(WLCode.noMemory)
    case .unavailable: return makeError(WLCode.notBound)
    default: return makeError(failure)
    }
}

/// Reports an error through an optional out parameter.
func report(_ error: NSError, to pointer: AutoreleasingUnsafeMutablePointer<NSError?>?) {
    pointer?.pointee = error
}

/// A reference that does not keep its target alive.
final class WeakBox<T: AnyObject> {
    weak var value: T?
    init(_ value: T) { self.value = value }
}

/// Hex digits of a byte string, lower case.
func hexText(_ bytes: [UInt8]) -> String {
    let digits = Array("0123456789abcdef")
    var text = ""
    for byte in bytes {
        text.append(digits[Int(byte >> 4)])
        text.append(digits[Int(byte & 15)])
    }
    return text
}

/// The six bytes an address like `00:11:22:33:44:55` names, or nil if it is not one.
func addressBytes(_ text: String) -> [UInt8]? {
    let parts = text.split(separator: ":", omittingEmptySubsequences: false)
    guard parts.count == 6 else { return nil }
    var bytes: [UInt8] = []
    for part in parts {
        guard part.count <= 2, let value = UInt8(part, radix: 16) else { return nil }
        bytes.append(value)
    }
    return bytes
}

/// The platform's bands by number: 1 is 2.4 GHz, 2 is 5 GHz and 3 is 6 GHz; anything else is unknown.
func bandNumber(_ band: TKPWiFiBand) -> Int { Int(band.rawValue) }

/// The CWSecurity a platform security level maps to: 0 open, 1 WEP, 2 WPA personal, 3 WPA2 personal, 4 WPA3 personal, 5 enterprise.
func securityLevel(of level: TKPWiFiSecurity) -> CWSecurity {
    switch level.rawValue {
    case 0: return .none
    case 1: return .WEP
    case 2: return .wpaPersonal
    case 3: return .wpa2Personal
    case 4: return .wpa3Personal
    case 5: return .enterprise
    default: return .unknown
    }
}

/// The first generation's security mode number for a security.
func legacySecurityMode(_ security: CWSecurity) -> Int {
    switch security {
    case .none: return Int(kCWSecurityModeOpen)
    case .WEP: return Int(kCWSecurityModeWEP)
    case .dynamicWEP: return Int(kCWSecurityModeDynamicWEP)
    case .wpaPersonal, .wpaPersonalMixed: return Int(kCWSecurityModeWPA_PSK)
    case .wpaEnterprise, .wpaEnterpriseMixed: return Int(kCWSecurityModeWPA_Enterprise)
    case .wpa2Enterprise, .enterprise, .wpa3Enterprise: return Int(kCWSecurityModeWPA2_Enterprise)
    default: return Int(kCWSecurityModeWPA2_PSK)
    }
}
